import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

function generateCertId(category: string): string {
	const prefix = (category || 'spec').toUpperCase().slice(0, 5);
	const rand = Math.random().toString(36).substring(2, 8).toUpperCase();
	const time = Date.now().toString(36).slice(-4).toUpperCase();
	return `NW-${prefix}-${rand}-${time}`;
}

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

		// 1. Find track
		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ? OR id = ?')
			.bind(trackSlug, trackSlug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'Track tidak ditemukan.' }, 404);
		}

		const projectSlugs: string[] = JSON.parse(track.project_slugs || '[]');
		if (projectSlugs.length === 0) {
			return jsonResponse({ success: false, error: 'Track ini belum memiliki proyek.' }, 400);
		}

		// 2. Check user's completed projects
		const { results: completions } = await db
			.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedSlugs = new Set((completions || []).map((c: { project_slug: string }) => c.project_slug));
		const missingSlugs = projectSlugs.filter((slug) => !completedSlugs.has(slug));

		if (missingSlugs.length > 0) {
			return jsonResponse(
				{
					success: false,
					error: `Belum semua proyek tuntas. Sisa proyek: ${missingSlugs.join(', ')}`,
					missingProjects: missingSlugs,
				},
				400
			);
		}

		// 3. Check existing enrollment & certificate
		const existingEnroll = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ? AND learnlist_id = ?')
			.bind(user.userId, track.id)
			.first<any>();

		if (existingEnroll?.certificate_id) {
			return jsonResponse({
				success: true,
				message: 'Sertifikat spesialisasi sudah pernah diterbitkan.',
				data: {
					certificateId: existingEnroll.certificate_id,
					trackTitle: track.title,
					completedAt: existingEnroll.completed_at,
					alreadyIssued: true,
				},
			});
		}

		// 4. Generate new certificate
		const certId = generateCertId(track.category);
		const now = new Date().toISOString();
		const enrollId = existingEnroll?.id || `enroll_${user.userId}_${track.id}`.slice(0, 64);

		await db
			.prepare(
				`INSERT INTO learnlist_enrollments (id, user_id, learnlist_id, status, completed_projects, progress_percent, certificate_id, completed_at, updated_at)
				 VALUES (?, ?, ?, 'completed', ?, 100, ?, ?, ?)
				 ON CONFLICT(user_id, learnlist_id) DO UPDATE SET
				   status = 'completed',
				   completed_projects = excluded.completed_projects,
				   progress_percent = 100,
				   certificate_id = excluded.certificate_id,
				   completed_at = excluded.completed_at,
				   updated_at = excluded.updated_at`
			)
			.bind(enrollId, user.userId, track.id, JSON.stringify(projectSlugs), certId, now, now)
			.run();

		// Award 500 XP if auth user
		if (user.isAuth) {
			try {
				await db
					.prepare('UPDATE user_gamification SET xp = xp + 500, updated_at = datetime("now") WHERE user_id = ?')
					.bind(user.userId)
					.run();
			} catch (e) {
				console.error('Failed to award track XP:', e);
			}
		}

		return jsonResponse({
			success: true,
			message: `🎉 Selamat! Sertifikat Spesialisasi "${track.title}" berhasil diterbitkan!`,
			data: {
				certificateId: certId,
				trackTitle: track.title,
				category: track.category,
				level: track.level,
				completedAt: now,
				recipientName: user.userName,
				username: user.username,
				totalProjects: projectSlugs.length,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
