import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ url, platform }: { url: URL; platform?: any }) {
	try {
		const db = getDB(platform);

		const trackFilter = url.searchParams.get('track')?.trim() || '';
		const minScore = parseInt(url.searchParams.get('minScore') || '0', 10);
		const tagFilter = url.searchParams.get('tag')?.trim().toLowerCase() || '';
		const q = url.searchParams.get('q')?.trim().toLowerCase() || '';

		// 1. Fetch all students who have portfolio documents or defenses
		const { results: users } = await db
			.prepare(`
				SELECT DISTINCT 
					u.id, u.username, u.display_name, u.avatar_url, u.headline, u.bio, u.role
				FROM users u
				WHERE u.role IN ('student', 'siswa', 'builder', 'admin')
				ORDER BY u.created_at ASC
			`)
			.all<any>();

		if (!users || users.length === 0) {
			return jsonResponse({ success: true, data: { candidates: [], total: 0 } });
		}

		// 2. Fetch all public portfolio documents
		const { results: docs } = await db
			.prepare(`
				SELECT 
					id, user_id, project_slug, title, category, skills_gained, 
					evidence_urls, views_count, endorsements_count, created_at
				FROM portfolio_documents
				WHERE is_public = 1
				ORDER BY endorsements_count DESC, created_at DESC
			`)
			.all<any>();

		// 3. Fetch all architecture defenses
		const { results: defenses } = await db
			.prepare(`
				SELECT 
					id, user_id, project_slug, score, passed, badge_awarded, created_at
				FROM project_architecture_defenses
				WHERE passed = 1
				ORDER BY score DESC
			`)
			.all<any>();

		// 4. Map user records with their proofs, defenses, and aggregated metrics
		const docsByUser = new Map<string, any[]>();
		for (const d of docs || []) {
			const arr = docsByUser.get(d.user_id) || [];
			let skills: string[] = [];
			let evidence: any[] = [];
			try { skills = JSON.parse(d.skills_gained || '[]'); } catch {}
			try { evidence = JSON.parse(d.evidence_urls || '[]'); } catch {}
			arr.push({
				id: d.id,
				projectSlug: d.project_slug,
				title: d.title,
				category: d.category,
				skills,
				evidence,
				viewsCount: d.views_count || 0,
				endorsementsCount: d.endorsements_count || 0,
				createdAt: d.created_at
			});
			docsByUser.set(d.user_id, arr);
		}

		const defensesByUser = new Map<string, any[]>();
		for (const def of defenses || []) {
			const arr = defensesByUser.get(def.user_id) || [];
			arr.push(def);
			defensesByUser.set(def.user_id, arr);
		}

		let candidates = (users || []).map((u: any) => {
			const userDocs = docsByUser.get(u.id) || [];
			const userDefs = defensesByUser.get(u.id) || [];

			// Calculate highest defense score
			const maxScore = userDefs.reduce((max, d) => Math.max(max, d.score || 0), 0);
			const totalEndorsements = userDocs.reduce((acc, d) => acc + (d.endorsementsCount || 0), 0);

			// Aggregate all skills
			const allSkillsSet = new Set<string>();
			for (const d of userDocs) {
				for (const s of d.skills) {
					allSkillsSet.add(s);
				}
			}
			const skills = Array.from(allSkillsSet);

			return {
				id: u.id,
				username: u.username,
				name: u.display_name || u.username,
				headline: u.headline || 'Software Engineering Builder & System Architect',
				avatar: u.avatar_url,
				role: u.role,
				proofsCount: userDocs.length,
				defensesPassed: userDefs.length,
				maxDefenseScore: maxScore,
				totalEndorsements,
				topProofs: userDocs.slice(0, 3),
				skills,
				verifiedTracks: userDefs.map((d) => d.project_slug)
			};
		});

		// Filter out builders with 0 proofs and 0 defenses unless searched specifically
		if (!q) {
			candidates = candidates.filter((c: any) => c.proofsCount > 0 || c.defensesPassed > 0);
		}

		// Apply filters
		if (minScore > 0) {
			candidates = candidates.filter((c: any) => c.maxDefenseScore >= minScore);
		}

		if (trackFilter && trackFilter !== 'all') {
			candidates = candidates.filter((c: any) =>
				c.verifiedTracks.some((t: string) => t.includes(trackFilter)) ||
				c.topProofs.some((p: any) => p.projectSlug.includes(trackFilter))
			);
		}

		if (tagFilter) {
			candidates = candidates.filter((c: any) =>
				c.skills.some((s: string) => s.toLowerCase().includes(tagFilter))
			);
		}

		if (q) {
			candidates = candidates.filter((c: any) =>
				c.name.toLowerCase().includes(q) ||
				c.username.toLowerCase().includes(q) ||
				c.headline.toLowerCase().includes(q) ||
				c.skills.some((s: string) => s.toLowerCase().includes(q))
			);
		}

		// Sort by defense score and endorsements
		candidates.sort((a: any, b: any) => {
			if (b.maxDefenseScore !== a.maxDefenseScore) {
				return b.maxDefenseScore - a.maxDefenseScore;
			}
			return b.totalEndorsements - a.totalEndorsements;
		});

		return jsonResponse({
			success: true,
			data: {
				candidates,
				total: candidates.length,
				filters: { trackFilter, minScore, tagFilter, q }
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Failed to query talent directory' }, 500);
	}
}
