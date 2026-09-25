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

		let enroll = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE certificate_id = ? OR id = ?')
			.bind(certId, certId)
			.first<any>();

		let track: any = null;
		let specCert: any = null;

		if (!enroll) {
			specCert = await db
				.prepare('SELECT * FROM specialization_certificates WHERE id = ? OR certificate_number = ?')
				.bind(certId, certId)
				.first<any>();

			if (specCert) {
				enroll = {
					certificate_id: specCert.certificate_number || specCert.id,
					learnlist_id: specCert.learnlist_id,
					user_id: specCert.user_id,
					completed_at: specCert.issued_at,
					completed_projects: '[]',
				};
			}
		}

		if (!enroll && !specCert) {
			return jsonResponse({ success: false, error: 'Sertifikat spesialisasi tidak ditemukan.' }, 404);
		}

		track = await db
			.prepare('SELECT * FROM learnlists WHERE id = ? OR slug = ?')
			.bind(enroll.learnlist_id, enroll.learnlist_id)
			.first<any>();

		// Fetch user details
		let recipientName = 'Verified Architect';
		let username = 'builder';
		let avatar: string | null = null;

		const userRow = await db
			.prepare('SELECT id, display_name as name, username, email, avatar_url as avatar FROM users WHERE id = ?')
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
