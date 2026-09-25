import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveRecruiterId(request: Request, locals: any, platform: any): Promise<string> {
	if (locals?.user?.id) return locals.user.id;
	if (locals?.user?.userId) return locals.user.userId;

	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		const uid = sessionData?.user?.id || sessionData?.session?.user_id;
		if (uid) return uid;
	}
	return 'recruiter-admin';
}

export async function GET({ url, platform, request, locals }: { url: URL; platform?: any; request: Request; locals?: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const recruiterId = await resolveRecruiterId(request, locals, platform);

		const q = url.searchParams.get('q')?.trim().toLowerCase() || '';
		const minDefense = parseInt(url.searchParams.get('minDefense') || '0', 10);
		const minEndorsements = parseInt(url.searchParams.get('minEndorsements') || '0', 10);
		const skillsFilter = url.searchParams
			.get('skills')
			?.split(',')
			.map(s => s.trim().toLowerCase())
			.filter(Boolean) || [];
		const onlyShortlisted = url.searchParams.get('onlyShortlisted') === 'true';

		// 1. Fetch Candidates (students/builders)
		const { results: users } = await db
			.prepare(`
				SELECT DISTINCT 
					u.id, u.username, u.display_name, u.avatar_url, u.headline, u.bio, u.role,
					COALESCE(x.total_xp, 0) as xp
				FROM users u
				LEFT JOIN user_xp x ON u.id = x.user_id
				WHERE u.role IN ('student', 'siswa', 'builder', 'admin')
				ORDER BY u.created_at ASC
			`)
			.all<any>();

		if (!users || users.length === 0) {
			return jsonResponse({ success: true, data: { candidates: [], total: 0 } });
		}

		// 2. Fetch Public PoW Documents
		const { results: docs } = await db
			.prepare(`
				SELECT 
					id, user_id, project_slug, title, category, skills_gained, 
					evidence_urls, views_count, COALESCE(endorsements_count, 0) as endorsements_count,
					COALESCE(sha256_hash, '') as sha256_hash, created_at
				FROM portfolio_documents
				WHERE is_public = 1
				ORDER BY endorsements_count DESC, created_at DESC
			`)
			.all<any>();

		// 3. Fetch Oral Defenses
		const { results: defenses } = await db
			.prepare(`
				SELECT 
					id, user_id, project_slug, score, passed, badge_awarded, created_at
				FROM project_architecture_defenses
				WHERE passed = 1
				ORDER BY score DESC
			`)
			.all<any>();

		// 4. Fetch Shortlist entries for this recruiter
		const { results: shortlists } = await db
			.prepare(`
				SELECT candidate_id, notes, rating, created_at
				FROM recruiter_shortlists
				WHERE recruiter_id = ?
			`)
			.bind(recruiterId)
			.all<any>();

		const shortlistMap = new Map<string, any>();
		for (const s of shortlists || []) {
			shortlistMap.set(s.candidate_id, s);
		}

		// Map docs and defenses by user
		const docsByUser = new Map<string, any[]>();
		for (const d of docs || []) {
			const arr = docsByUser.get(d.user_id) || [];
			let skillsGained: string[] = [];
			try { skillsGained = JSON.parse(d.skills_gained || '[]'); } catch {}
			arr.push({
				...d,
				skillsGained
			});
			docsByUser.set(d.user_id, arr);
		}

		const defensesByUser = new Map<string, any[]>();
		for (const def of defenses || []) {
			const arr = defensesByUser.get(def.user_id) || [];
			arr.push(def);
			defensesByUser.set(def.user_id, arr);
		}

		// 5. Aggregate candidate profiles
		const candidates: any[] = [];

		for (const u of users) {
			const userDocs = docsByUser.get(u.id) || [];
			const userDefs = defensesByUser.get(u.id) || [];

			// Max defense score
			const topDefenseScore = userDefs.length > 0 ? Math.max(...userDefs.map((d: any) => d.score || 0)) : 0;
			const totalEndorsements = userDocs.reduce((acc, d) => acc + (d.endorsements_count || 0), 0);

			// Aggregate all skills
			const allSkillsSet = new Set<string>();
			userDocs.forEach(d => d.skillsGained?.forEach((s: string) => allSkillsSet.add(s.trim())));
			const candidateSkills = Array.from(allSkillsSet);

			const isShortlisted = shortlistMap.has(u.id);
			const shortlistData = shortlistMap.get(u.id);

			// Filter checks
			if (onlyShortlisted && !isShortlisted) continue;
			if (minDefense > 0 && topDefenseScore < minDefense) continue;
			if (minEndorsements > 0 && totalEndorsements < minEndorsements) continue;

			// Skills filter check
			if (skillsFilter.length > 0) {
				const hasAllSkills = skillsFilter.every(reqSkill =>
					candidateSkills.some(cs => cs.toLowerCase().includes(reqSkill))
				);
				if (!hasAllSkills) continue;
			}

			// Text search query check
			if (q) {
				const corpus = [
					u.display_name,
					u.username,
					u.headline || '',
					u.bio || '',
					...candidateSkills,
					...userDocs.map(d => d.title)
				]
					.join(' ')
					.toLowerCase();

				if (!corpus.includes(q)) continue;
			}

			// Match Score calculation (heuristic relevance)
			let matchScore = 60;
			if (topDefenseScore >= 90) matchScore += 25;
			else if (topDefenseScore >= 80) matchScore += 15;
			else if (topDefenseScore >= 70) matchScore += 5;

			if (totalEndorsements >= 5) matchScore += 10;
			else if (totalEndorsements >= 1) matchScore += 5;

			if (skillsFilter.length > 0) {
				matchScore = Math.min(100, matchScore + 5);
			}

			matchScore = Math.min(100, Math.max(20, matchScore));

			candidates.push({
				id: u.id,
				username: u.username,
				name: u.display_name || u.username,
				avatar: u.avatar_url,
				headline: u.headline || 'Full-Stack Edge Systems Engineer',
				bio: u.bio || '',
				xp: u.xp,
				topDefenseScore,
				defensesCount: userDefs.length,
				totalEndorsements,
				powsCount: userDocs.length,
				topPows: userDocs.slice(0, 3).map(d => ({
					id: d.id,
					title: d.title,
					projectSlug: d.project_slug,
					endorsementsCount: d.endorsements_count,
					sha256Hash: d.sha256_hash
				})),
				skills: candidateSkills,
				matchScore,
				isShortlisted,
				shortlistNotes: shortlistData?.notes || '',
				shortlistRating: shortlistData?.rating || 5
			});
		}

		// Sort by match score descending, then defense score descending
		candidates.sort((a, b) => b.matchScore - a.matchScore || b.topDefenseScore - a.topDefenseScore);

		return jsonResponse({
			success: true,
			data: {
				candidates,
				total: candidates.length,
				shortlistedCount: shortlistMap.size
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}
