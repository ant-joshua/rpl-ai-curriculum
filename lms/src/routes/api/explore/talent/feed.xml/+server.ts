import { getDB } from '$lib/server/d1';

function escapeXml(unsafe: string): string {
	return unsafe.replace(/[<>&'"]/g, (c) => {
		switch (c) {
			case '<': return '&lt;';
			case '>': return '&gt;';
			case '&': return '&amp;';
			case '\'': return '&apos;';
			case '"': return '&quot;';
			default: return c;
		}
	});
}

export async function GET({ url, platform }: { url: URL; platform?: any }) {
	try {
		const db = getDB(platform);
		const baseUrl = url.origin;

		// Fetch candidates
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

		const xmlItems: string[] = [];
		for (const u of users || []) {
			const uDocs = docsByUser.get(u.id) || [];
			const uDefs = defensesByUser.get(u.id) || [];

			if (uDocs.length === 0 && uDefs.length === 0) continue;

			const bestScore = uDefs.length > 0 ? Math.max(...uDefs.map((x) => x.score)) : 0;
			const allSkills = Array.from(new Set(uDocs.flatMap((d) => d.skills)));

			const candidateUrl = `${baseUrl}/portfolio/${u.username}`;
			const pubDate = uDocs[0]?.created_at ? new Date(uDocs[0].created_at).toUTCString() : new Date().toUTCString();
			const desc = `${u.headline || 'Verified Engineer'} · Architecture Defense Score: ${bestScore}/100 · ${uDocs.length} Verified PoW · Skills: ${allSkills.join(', ')}`;

			xmlItems.push(`
		<item>
			<title>${escapeXml(`${u.display_name} (@${u.username}) — ${u.headline || 'Verified Architect'}`)}</title>
			<link>${candidateUrl}</link>
			<guid isPermaLink="true">${candidateUrl}</guid>
			<pubDate>${pubDate}</pubDate>
			<description><![CDATA[${desc}]]></description>
			${allSkills.map(s => `<category>${escapeXml(s)}</category>`).join('\n\t\t\t')}
		</item>`);
		}

		const rssXml = `<?xml version="1.0" encoding="UTF-8"?>
<rss version="2.0" xmlns:atom="http://www.w3.org/2005/Atom">
	<channel>
		<title>NextWork LMS — Verified Systems &amp; AI Talent Feed</title>
		<link>${baseUrl}/explore/talent</link>
		<description>Real-time RSS feed of software engineers, edge architects, and students with verified Proof of Work and AI architecture defense scores.</description>
		<language>id-ID</language>
		<atom:link href="${baseUrl}/api/explore/talent/feed.xml" rel="self" type="application/rss+xml" />
		${xmlItems.join('\n')}
	</channel>
</rss>`;

		return new Response(rssXml.trim(), {
			headers: {
				'Content-Type': 'application/rss+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=60, s-maxage=300'
			}
		});
	} catch (err: any) {
		return new Response(`<?xml version="1.0" encoding="UTF-8"?><error>${escapeXml(err.message)}</error>`, {
			status: 500,
			headers: { 'Content-Type': 'application/xml; charset=utf-8' }
		});
	}
}
