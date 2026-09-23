import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({
	params,
	platform,
}: {
	params: { id: string };
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);

		// Increment view count
		await db
			.prepare('UPDATE portfolio_documents SET views_count = views_count + 1 WHERE id = ?')
			.bind(params.id)
			.run()
			.catch(() => {});

		const doc = await db
			.prepare(
				`SELECT pd.*, u.username, u.display_name, u.avatar
				 FROM portfolio_documents pd
				 LEFT JOIN users u ON u.id = pd.user_id
				 WHERE pd.id = ?`
			)
			.bind(params.id)
			.first<any>();

		if (!doc) {
			return jsonResponse({ success: false, error: 'Portfolio document not found' }, 404);
		}

		// Fetch verifications for this project
		const { results: verifs } = await db
			.prepare('SELECT * FROM project_verifications WHERE user_id = ? AND project_slug = ? ORDER BY step_id ASC')
			.bind(doc.user_id, doc.project_slug)
			.all<any>();

		return jsonResponse({
			success: true,
			data: {
				id: doc.id,
				title: doc.title,
				projectSlug: doc.project_slug,
				category: doc.category,
				architectureSummary: doc.architecture_summary,
				skillsGained: JSON.parse(doc.skills_gained || '[]'),
				evidenceUrls: JSON.parse(doc.evidence_urls || '[]'),
				reflection: doc.reflection,
				viewsCount: doc.views_count,
				createdAt: doc.created_at,
				author: {
					id: doc.user_id,
					username: doc.username || 'builder',
					displayName: doc.display_name || 'Verified Builder',
					avatar: doc.avatar || null,
				},
				verifications: (verifs || []).map((v: any) => ({
					stepId: v.step_id,
					type: v.verification_type,
					proofText: v.proof_text,
					proofUrl: v.proof_url,
					status: v.status,
					verifiedAt: v.created_at,
				})),
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
