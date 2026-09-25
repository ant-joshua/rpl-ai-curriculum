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
		const { id } = params;

		const cert = await db
			.prepare(
				`SELECT sc.*, u.display_name as user_name, u.username, u.avatar_url as avatar
				 FROM specialization_certificates sc
				 LEFT JOIN users u ON u.id = sc.user_id
				 WHERE sc.id = ? OR sc.certificate_number = ?`
			)
			.bind(id, id)
			.first<any>();

		if (!cert) {
			return jsonResponse({ success: false, error: 'Sertifikat spesialisasi tidak ditemukan.' }, 404);
		}

		let metadata: any = {};
		try {
			metadata = JSON.parse(cert.metadata || '{}');
		} catch {
			metadata = {};
		}

		return jsonResponse({
			success: true,
			data: {
				id: cert.id,
				certificateNumber: cert.certificate_number,
				title: cert.title,
				trackTitle: cert.track_title,
				issuedAt: cert.issued_at,
				recipient: {
					name: cert.user_name || metadata.recipientName || 'NextWork Learner',
					username: cert.username || metadata.recipientUsername || 'builder',
					avatar: cert.avatar || null,
				},
				metadata,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
