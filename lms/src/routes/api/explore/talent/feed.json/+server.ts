import { getDB } from '$lib/server/d1';

export async function GET({ url, platform }: { url: URL; platform?: any }) {
	try {
		const db = getDB(platform);
		const baseUrl = url.origin;

		// Fetch candidates with verified documents or defenses
		const { results: users } = await db
			.prepare(`
				SELECT DISTINCT 
					u.id, u.username, u.display_name, u.avatar_url, u.headline, u.bio, u.role
				FROM users u
				WHERE u.role IN ('student', 'siswa', 'builder', 'admin')
				ORDER BY u.created_at ASC
			`)
			.all<any>();

		const { results: docs } = await db
			.prepare(`
				SELECT id, user_id, project_slug, title, category, skills_gained, endorsements_count, created_at
				FROM portfolio_documents
				WHERE is_public = 1
				ORDER BY created_at DESC
			`)
			.all<any>();

		const { results: defenses } = await db
			.prepare(`
				SELECT id, user_id, project_slug, score, badge_awarded, created_at
				FROM project_architecture_defenses
				WHERE passed = 1
				ORDER BY score DESC
			`)
			.all<any>();

		const docsByUser = new Map<string, any[]>();
		for (const d of docs || []) {
			const arr = docsByUser.get(d.user_id) || [];
			let skills: string[] = [];
			try { skills = JSON.parse(d.skills_gained || '[]'); } catch {}
			arr.push({ ...d, skills });
			docsByUser.set(d.user_id, arr);
		}

		const defensesByUser = new Map<string, any[]>();
		for (const def of defenses || []) {
			const arr = defensesByUser.get(def.user_id) || [];
			arr.push(def);
			defensesByUser.set(def.user_id, arr);
		}

		const items = [];
		for (const u of users || []) {
			const uDocs = docsByUser.get(u.id) || [];
			const uDefs = defensesByUser.get(u.id) || [];

			if (uDocs.length === 0 && uDefs.length === 0) continue;

			const bestScore = uDefs.length > 0 ? Math.max(...uDefs.map((x) => x.score)) : 0;
			const allSkills = Array.from(new Set(uDocs.flatMap((d) => d.skills)));

			const candidateUrl = `${baseUrl}/portfolio/${u.username}`;
			const summary = `${u.headline || 'Software Engineer'}. Verified Architecture Defense: ${bestScore}/100. ${uDocs.length} Verified Proof of Work artifacts. Skills: ${allSkills.slice(0, 5).join(', ')}.`;

			items.push({
				id: `talent-${u.id}`,
				url: candidateUrl,
				title: `${u.display_name} (@${u.username}) — ${u.headline || 'Verified Architect'}`,
				content_text: summary,
				summary,
				image: u.avatar_url || `${baseUrl}/api/og/portfolio/${u.username}`,
				date_modified: uDocs[0]?.created_at ? new Date(uDocs[0].created_at).toISOString() : new Date().toISOString(),
				author: {
					name: u.display_name,
					url: candidateUrl
				},
				tags: allSkills,
				_nextwork_meta: {
					username: u.username,
					highest_defense_score: bestScore,
					proof_of_work_count: uDocs.length,
					badges: uDefs.map((d) => d.badge_awarded).filter(Boolean)
				}
			});
		}

		const feed = {
			version: 'https://jsonfeed.org/version/1.1',
			title: 'NextWork LMS — Verified Systems & AI Talent Feed',
			home_page_url: `${baseUrl}/explore/talent`,
			feed_url: `${baseUrl}/api/explore/talent/feed.json`,
			description: 'Real-time JSON feed of engineers and builders with verified Proof of Work and AI architecture defense evaluations.',
			items
		};

		return new Response(JSON.stringify(feed, null, 2), {
			headers: {
				'Content-Type': 'application/feed+json; charset=utf-8',
				'Cache-Control': 'public, max-age=60, s-maxage=300'
			}
		});
	} catch (err: any) {
		return new Response(JSON.stringify({ error: err.message }), {
			status: 500,
			headers: { 'Content-Type': 'application/json' }
		});
	}
}
