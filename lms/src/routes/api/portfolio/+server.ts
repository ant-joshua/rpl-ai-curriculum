import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ url, platform }: { url: URL; platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);
		const category = url.searchParams.get('category') || 'all';
		const search = (url.searchParams.get('search') || '').trim();
		const limit = Math.min(Math.max(Number(url.searchParams.get('limit')) || 24, 1), 100);

		let query = `
			SELECT 
				pd.*,
				u.display_name as user_name,
				u.username as user_username,
				u.avatar_url as user_avatar,
				u.role as user_role
			FROM portfolio_documents pd
			LEFT JOIN users u ON u.id = pd.user_id
			WHERE pd.is_public = 1
		`;
		const binds: any[] = [];

		if (category !== 'all') {
			query += ` AND pd.category = ?`;
			binds.push(category);
		}

		if (search) {
			query += ` AND (pd.title LIKE ? OR pd.skills_gained LIKE ? OR pd.architecture_summary LIKE ?)`;
			const term = `%${search}%`;
			binds.push(term, term, term);
		}

		query += ` ORDER BY pd.created_at DESC LIMIT ?`;
		binds.push(limit);

		const { results: rawDocs } = await db.prepare(query).bind(...binds).all<any>();

		// Aggregate categories count
		const { results: catCounts } = await db
			.prepare(`SELECT category, COUNT(*) as count FROM portfolio_documents WHERE is_public = 1 GROUP BY category`)
			.all<{ category: string; count: number }>();

		// Total count & builders count
		const totalRow = await db
			.prepare(`SELECT COUNT(*) as total_docs, COUNT(DISTINCT user_id) as total_builders FROM portfolio_documents WHERE is_public = 1`)
			.first<any>();

		const documents = (rawDocs || []).map((d: any) => {
			const username = d.user_username || d.user_id?.slice(0, 12) || 'builder';
			const displayName = d.user_name || username;
			return {
				id: d.id,
				projectSlug: d.project_slug,
				title: d.title,
				category: d.category || 'software',
				architectureSummary: d.architecture_summary || '',
				skillsGained: JSON.parse(d.skills_gained || '[]'),
				evidenceUrls: JSON.parse(d.evidence_urls || '[]'),
				viewsCount: d.views_count || 0,
				createdAt: d.created_at,
				author: {
					id: d.user_id,
					username,
					displayName,
					avatar: d.user_avatar || null,
					role: d.user_role || 'student',
				},
				documentUrl: `/portfolio/${username}/docs/${d.project_slug}`,
				profileUrl: `/portfolio/${username}`,
			};
		});

		return jsonResponse({
			success: true,
			data: {
				documents,
				stats: {
					totalDocuments: totalRow?.total_docs || documents.length,
					totalBuilders: totalRow?.total_builders || 1,
					categoryCounts: (catCounts || []).reduce((acc: any, c: any) => {
						acc[c.category] = c.count;
						return acc;
					}, {}),
				},
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
