import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export const GET = async ({ params, request, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const user = await getProjectUser(request, platform);
		const { slug } = params;

		const drill = (await db
			.prepare('SELECT * FROM sre_incident_drills WHERE slug = ?')
			.bind(slug)
			.first()) as any;

		if (!drill) {
			return jsonResponse({ success: false, error: 'Drill incident not found' }, 404);
		}

		const attempt = (await db
			.prepare('SELECT * FROM user_drill_attempts WHERE user_id = ? AND drill_slug = ?')
			.bind(user.userId, slug)
			.first()) as any;

		return jsonResponse({
			success: true,
			drill: {
				...drill,
				logs_stream: JSON.parse(drill.logs_stream || '[]'),
				metrics_data: JSON.parse(drill.metrics_data || '[]'),
				root_cause_options: JSON.parse(drill.root_cause_options || '[]').map((o: any) => ({
					id: o.id,
					label: o.label,
					// Only reveal correctness if user already resolved it
					...(attempt?.status === 'resolved' ? { correct: o.correct } : {}),
				})),
			},
			attempt: attempt || null,
			userId: user.userId,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
