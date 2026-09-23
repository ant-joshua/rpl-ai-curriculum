import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform }: { platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);

		const { results: docs } = await db
			.prepare(
				`SELECT pd.*, u.username, u.display_name, u.avatar
				 FROM portfolio_documents pd
				 LEFT JOIN users u ON u.id = pd.user_id
				 WHERE pd.is_public = 1
				 ORDER BY pd.created_at DESC
				 LIMIT 30`
			)
			.all<any>();

		const feed = (docs || []).map((d: any) => ({
			id: d.id,
			title: d.title,
			projectSlug: d.project_slug,
			category: d.category,
			architectureSummary: d.architecture_summary,
			skills: JSON.parse(d.skills_gained || '[]'),
			evidenceCount: JSON.parse(d.evidence_urls || '[]').length,
			viewsCount: d.views_count,
			createdAt: d.created_at,
			author: {
				username: d.username || 'builder',
				displayName: d.display_name || 'Verified Builder',
				avatar: d.avatar || null,
			},
			docUrl: `/portfolio/${d.username || 'builder'}/docs/${d.project_slug}`,
		}));

		return jsonResponse({ success: true, data: feed });
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
