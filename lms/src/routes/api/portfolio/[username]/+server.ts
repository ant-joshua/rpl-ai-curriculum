import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({
	params,
	platform,
}: {
	params: { username: string };
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const target = params.username;

		// Find user by username or id
		let user = await db
			.prepare('SELECT id, username, display_name, email, avatar_url as avatar, role, created_at FROM users WHERE username = ? OR id = ?')
			.bind(target, target)
			.first<any>();

		if (!user) {
			user = await db
				.prepare('SELECT id, name as display_name, email, avatar, created_at FROM oauth_users WHERE id = ?')
				.bind(target)
				.first<any>();
			if (user) {
				user.username = target;
				user.role = 'student';
			}
		}

		if (!user) {
			// Virtual profile for anonymous/guest builders
			user = {
				id: target,
				username: target,
				display_name: `Builder ${target.slice(0, 6)}`,
				avatar: null,
				role: 'learner',
				created_at: new Date().toISOString(),
			};
		}

		// Fetch user's public portfolio documents
		const { results: docs } = await db
			.prepare(
				`SELECT * FROM portfolio_documents
				 WHERE (user_id = ? OR user_id = ?) AND is_public = 1
				 ORDER BY created_at DESC`
			)
			.bind(user.id, target)
			.all<any>();

		// Fetch XP & Level
		const xpRow = await db
			.prepare('SELECT total_xp as xp, level FROM user_xp WHERE user_id = ?')
			.bind(user.id)
			.first<any>();

		// Fetch specialization certificates
		const { results: certRows } = await db
			.prepare('SELECT id, learnlist_id as track_slug, track_title, certificate_number as certificate_id, issued_at FROM specialization_certificates WHERE user_id = ?')
			.bind(user.id)
			.all<any>();

		// Fetch architecture defenses
		const { results: defenseRows } = await db
			.prepare('SELECT project_slug, score, badge_awarded as badge, passed, created_at FROM project_architecture_defenses WHERE user_id = ? AND passed = 1')
			.bind(user.id)
			.all<any>();

		// Fetch SRE drills
		const { results: drillRows } = await db
			.prepare('SELECT drill_slug, score, status, created_at FROM user_drill_attempts WHERE user_id = ? AND status = "resolved"')
			.bind(user.id)
			.all<any>();

		// Aggregate unique skills gained across all projects
		const skillsSet = new Set<string>();
		const formattedDocs = (docs || []).map((d: any) => {
			const skills: string[] = JSON.parse(d.skills_gained || '[]');
			for (const s of skills) skillsSet.add(s);

			return {
				id: d.id,
				projectSlug: d.project_slug,
				title: d.title,
				category: d.category,
				architectureSummary: d.architecture_summary,
				skillsGained: skills,
				evidenceUrls: JSON.parse(d.evidence_urls || '[]'),
				reflection: d.reflection,
				viewsCount: d.views_count,
				createdAt: d.created_at,
				documentUrl: `/portfolio/${user.username}/docs/${d.project_slug}`,
			};
		});

		return jsonResponse({
			success: true,
			data: {
				user: {
					id: user.id,
					username: user.username,
					displayName: user.display_name,
					avatar: user.avatar,
					role: user.role,
					joinedAt: user.created_at,
					xp: xpRow?.xp || 0,
					level: xpRow?.level || 1,
				},
				skills: Array.from(skillsSet),
				documents: formattedDocs,
				certificates: certRows || [],
				defenses: defenseRows || [],
				drills: drillRows || [],
				totalCompleted: formattedDocs.length,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
