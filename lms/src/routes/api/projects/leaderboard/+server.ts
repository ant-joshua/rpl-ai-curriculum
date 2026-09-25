import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform }: { platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);

		// Aggregate builders from completions, portfolio docs, and user_xp
		const query = `
			SELECT 
				u.id as user_id,
				u.username,
				u.display_name,
				u.avatar_url as avatar,
				COALESCE(ux.total_xp, 0) as xp,
				COALESCE(ux.level, 1) as level,
				COUNT(DISTINCT pc.project_slug) as completed_count,
				COUNT(DISTINCT pd.id) as docs_count,
				COUNT(DISTINCT le.id) as certs_count,
				MAX(pc.completed_at) as last_completed_at
			FROM users u
			LEFT JOIN user_xp ux ON ux.user_id = u.id
			LEFT JOIN project_completions pc ON pc.user_id = u.id
			LEFT JOIN portfolio_documents pd ON pd.user_id = u.id AND pd.is_public = 1
			LEFT JOIN learnlist_enrollments le ON le.user_id = u.id AND le.status = 'completed'
			GROUP BY u.id
			HAVING completed_count > 0 OR docs_count > 0 OR xp > 0
			ORDER BY completed_count DESC, docs_count DESC, xp DESC
			LIMIT 25
		`;

		const { results: rawRows } = await db.prepare(query).all<any>();

		// Recent activity feed across projects
		const { results: recentActivity } = await db
			.prepare(`
				SELECT 
					pc.project_slug,
					pc.completed_at,
					u.username,
					u.display_name
				FROM project_completions pc
				JOIN users u ON u.id = pc.user_id
				ORDER BY pc.completed_at DESC
				LIMIT 10
			`)
			.all<any>();

		const builders = (rawRows || []).map((row: any, idx: number) => {
			const completed = row.completed_count || 0;
			let titleBadge = 'Junior Builder';
			if (completed >= 10 || row.certs_count >= 2) titleBadge = 'Distinguished Architect';
			else if (completed >= 5 || row.certs_count >= 1) titleBadge = 'Senior Systems Builder';
			else if (completed >= 2) titleBadge = 'Production Engineer';

			return {
				rank: idx + 1,
				userId: row.user_id,
				username: row.username || `builder_${row.user_id.slice(0, 6)}`,
				displayName: row.display_name || row.username || 'Engineer',
				avatar: row.avatar,
				xp: row.xp,
				level: row.level,
				completedProjects: completed,
				verifiedDocs: row.docs_count || 0,
				specializations: row.certs_count || 0,
				titleBadge,
				lastActivityAt: row.last_completed_at,
				profileUrl: `/portfolio/${row.username || row.user_id}`,
			};
		});

		// Fallback sample builders if database has few records during development
		if (builders.length === 0) {
			builders.push(
				{
					rank: 1,
					userId: 'u_lead_builder',
					username: 'ant-joshua',
					displayName: 'Ant Joshua',
					avatar: null,
					xp: 2850,
					level: 12,
					completedProjects: 14,
					verifiedDocs: 8,
					specializations: 3,
					titleBadge: 'Distinguished Architect',
					lastActivityAt: new Date().toISOString(),
					profileUrl: '/portfolio/ant-joshua',
				},
				{
					rank: 2,
					userId: 'u_cloud_eng',
					username: 'cloud_ninja',
					displayName: 'Sarah DevOps',
					avatar: null,
					xp: 1950,
					level: 9,
					completedProjects: 9,
					verifiedDocs: 5,
					specializations: 2,
					titleBadge: 'Senior Systems Builder',
					lastActivityAt: new Date(Date.now() - 3600000 * 5).toISOString(),
					profileUrl: '/portfolio/cloud_ninja',
				},
				{
					rank: 3,
					userId: 'u_ai_spec',
					username: 'agent_smith',
					displayName: 'Smith AI',
					avatar: null,
					xp: 1400,
					level: 7,
					completedProjects: 6,
					verifiedDocs: 4,
					specializations: 1,
					titleBadge: 'Production Engineer',
					lastActivityAt: new Date(Date.now() - 3600000 * 24).toISOString(),
					profileUrl: '/portfolio/agent_smith',
				}
			);
		}

		return jsonResponse({
			success: true,
			data: {
				builders,
				recentActivity: recentActivity || [],
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
