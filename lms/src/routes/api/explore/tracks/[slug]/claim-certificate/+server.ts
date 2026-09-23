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
		const now = new Date().toISOString();
		const { slug } = params;

		const track = await db
			.prepare('SELECT * FROM learnlists WHERE slug = ?')
			.bind(slug)
			.first<any>();

		if (!track) {
			return jsonResponse({ success: false, error: 'Learning track tidak ditemukan.' }, 404);
		}

		const projectSlugs: string[] = JSON.parse(track.project_slugs || '[]');
		if (projectSlugs.length === 0) {
			return jsonResponse({ success: false, error: 'Track belum memiliki proyek yang terdaftar.' }, 400);
		}

		// Verify completions
		const { results: completions } = await db
			.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedSet = new Set<string>((completions || []).map((c: any) => String(c.project_slug)));
		const missingProjects = projectSlugs.filter((pSlug) => !completedSet.has(pSlug));

		if (missingProjects.length > 0) {
			return jsonResponse(
				{
					success: false,
					error: `Masih ada ${missingProjects.length} proyek yang belum diselesaikan pada track ini.`,
					missingProjects,
				},
				400
			);
		}

		// Certificate ID & Number
		const certId = `spec_${user.userId}_${track.slug}`;
		const hashSuffix = Math.random().toString(36).substring(2, 8).toUpperCase();
		const certNumber = `NW-SPEC-${track.slug.toUpperCase().replace(/-/g, '')}-${hashSuffix}`;

		const certTitle = `${track.title} Specialization Credential`;

		const certMetadata = JSON.stringify({
			recipientName: user.userName || user.username,
			recipientUsername: user.username,
			trackTitle: track.title,
			trackCategory: track.category,
			completedProjects: projectSlugs,
			issuedAt: now,
		});

		// Insert or ignore / update specialization_certificates
		await db
			.prepare(
				`INSERT INTO specialization_certificates (
				   id, user_id, learnlist_id, certificate_number, title, track_title, issued_at, metadata
				 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
				 ON CONFLICT(id) DO UPDATE SET
				   certificate_number = excluded.certificate_number,
				   issued_at = excluded.issued_at,
				   metadata = excluded.metadata`
			)
			.bind(
				certId,
				user.userId,
				track.id,
				certNumber,
				certTitle,
				track.title,
				now,
				certMetadata
			)
			.run();

		// Update or insert learnlist_enrollments
		const enrollmentId = `lle_${user.userId}_${track.id}`;
		await db
			.prepare(
				`INSERT INTO learnlist_enrollments (
				   id, user_id, learnlist_id, status, completed_projects, progress_percent,
				   certificate_id, completed_at, created_at, updated_at
				 ) VALUES (?, ?, ?, 'completed', ?, 100, ?, ?, ?, ?)
				 ON CONFLICT(user_id, learnlist_id) DO UPDATE SET
				   status = 'completed',
				   completed_projects = excluded.completed_projects,
				   progress_percent = 100,
				   certificate_id = excluded.certificate_id,
				   completed_at = excluded.completed_at,
				   updated_at = excluded.updated_at`
			)
			.bind(
				enrollmentId,
				user.userId,
				track.id,
				JSON.stringify(projectSlugs),
				certId,
				now,
				now,
				now
			)
			.run();

		// Award 500 XP Specialization Bonus
		try {
			const existingXp = await db
				.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
				.bind(user.userId)
				.first<{ xp: number }>();

			if (existingXp) {
				await db
					.prepare('UPDATE user_xp SET xp = xp + 500, updated_at = ? WHERE user_id = ?')
					.bind(now, user.userId)
					.run();
			} else {
				await db
					.prepare('INSERT INTO user_xp (id, user_id, xp, level, updated_at) VALUES (?, ?, 500, 1, ?)')
					.bind(`xp_${user.userId}`, user.userId, now)
					.run();
			}
		} catch (e) {
			console.error('Failed to award track XP:', e);
		}

		return jsonResponse({
			success: true,
			data: {
				certificateId: certId,
				certificateNumber: certNumber,
				title: certTitle,
				trackTitle: track.title,
				verificationUrl: `/certificate/track/${certId}`,
				xpAwarded: 500,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
