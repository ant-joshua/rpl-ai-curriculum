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
		const certId = params.id;

		const enroll = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE certificate_id = ?')
			.bind(certId)
			.first<any>();

		if (!enroll) {
			return jsonResponse({ success: false, error: 'Sertifikat spesialisasi tidak ditemukan.' }, 404);
		}

		const track = await db
			.prepare('SELECT * FROM learnlists WHERE id = ? OR slug = ?')
			.bind(enroll.learnlist_id, enroll.learnlist_id)
			.first<any>();

		// Fetch user details
		let recipientName = 'Verified Architect';
		let username = 'builder';
		let avatar: string | null = null;

		const userRow = await db
			.prepare('SELECT id, name, username, email, avatar FROM users WHERE id = ?')
			.bind(enroll.user_id)
			.first<any>();

		if (userRow) {
			recipientName = userRow.name || userRow.username || userRow.email?.split('@')[0] || 'Verified Architect';
			username = userRow.username || userRow.email?.split('@')[0] || 'builder';
			avatar = userRow.avatar || null;
		}

		const projectSlugs: string[] = JSON.parse(enroll.completed_projects || track?.project_slugs || '[]');

		return jsonResponse({
			success: true,
			data: {
				certificateId: enroll.certificate_id,
				trackTitle: track?.title || 'NextWork Specialization Track',
				trackDescription: track?.description || '',
				category: track?.category || 'cloud',
				level: track?.level || 'Specialist',
				completedAt: enroll.completed_at || enroll.created_at,
				recipientName,
				username,
				avatar,
				projectSlugs,
				totalProjects: projectSlugs.length,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
