import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export async function POST({
	params,
	request,
	platform,
}: {
	params: { slug: string };
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const trackSlug = params.slug;

		// Find track by slug or id
		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ? OR id = ?')
			.bind(trackSlug, trackSlug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'Track tidak ditemukan.' }, 404);
		}

		const trackId = track.id;
		const id = `enroll_${user.userId}_${trackId}`.slice(0, 64);
		const now = new Date().toISOString();

		await db
			.prepare(
				`INSERT INTO learnlist_enrollments (id, user_id, learnlist_id, status, progress_percent, created_at, updated_at)
				 VALUES (?, ?, ?, 'in_progress', 0, ?, ?)
				 ON CONFLICT(user_id, learnlist_id) DO UPDATE SET updated_at = excluded.updated_at`
			)
			.bind(id, user.userId, trackId, now, now)
			.run();

		return jsonResponse({
			success: true,
			message: `Berhasil enroll ke track: ${track.title}`,
			data: {
				trackId,
				trackSlug: track.slug,
				title: track.title,
				status: 'in_progress',
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
