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
		const { slug } = params;

		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ?')
			.bind(slug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'Learning track tidak ditemukan.' }, 404);
		}

		const existing = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ? AND learnlist_id = ?')
			.bind(user.userId, track.id)
			.first<any>();

		if (existing) {
			return jsonResponse({
				success: true,
				message: 'Sudah terdaftar pada track ini.',
				data: existing,
			});
		}

		const enrollmentId = `lle_${user.userId}_${track.id}`;
		await db
			.prepare(
				`INSERT INTO learnlist_enrollments (
				   id, user_id, learnlist_id, status, progress_percent, created_at, updated_at
				 ) VALUES (?, ?, ?, 'in_progress', 0, datetime('now'), datetime('now'))`
			)
			.bind(enrollmentId, user.userId, track.id)
			.run();

		return jsonResponse({
			success: true,
			message: `Berhasil terdaftar ke track ${track.title}!`,
			data: { id: enrollmentId, trackId: track.id, status: 'in_progress' },
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
