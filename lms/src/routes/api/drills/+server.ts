import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export const GET = async ({ request, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const user = await getProjectUser(request, platform);

		const drills = (await db
			.prepare('SELECT id, slug, title, severity, system_context, xp_reward, created_at FROM sre_incident_drills ORDER BY created_at ASC')
			.all()) as any;

		const userAttempts = (await db
			.prepare('SELECT drill_slug, status, score, created_at FROM user_drill_attempts WHERE user_id = ?')
			.bind(user.userId)
			.all()) as any;

		const attemptsMap = new Map((userAttempts.results || []).map((a: any) => [a.drill_slug, a]));

		const enriched = (drills.results || []).map((d: any) => {
			const attempt = attemptsMap.get(d.slug) as any;
			return {
				...d,
				userStatus: attempt ? attempt.status : 'unattempted',
				userScore: attempt ? attempt.score : 0,
			};
		});

		return jsonResponse({
			success: true,
			drills: enriched,
			userId: user.userId,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
