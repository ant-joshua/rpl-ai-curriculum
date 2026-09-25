import { getDB } from '$lib/server/d1';
import { generateSvgBadge } from '$lib/server/badge';

export async function GET({ params, platform }: { params: { id: string }; platform?: any }) {
	const certId = params.id;

	try {
		const db = getDB(platform);

		// Check learnlist_enrollments or specialization_certificates or course certificates
		let trackTitle = 'Certified Specialization';
		let found = false;

		const enroll = await db
			.prepare('SELECT learnlist_id FROM learnlist_enrollments WHERE certificate_id = ? OR id = ?')
			.bind(certId, certId)
			.first<any>();

		if (enroll) {
			const track = await db
				.prepare('SELECT title FROM learnlists WHERE id = ? OR slug = ?')
				.bind(enroll.learnlist_id, enroll.learnlist_id)
				.first<any>();
			if (track?.title) {
				trackTitle = track.title;
				found = true;
			}
		}

		if (!found) {
			const specCert = await db
				.prepare('SELECT learnlist_id FROM specialization_certificates WHERE id = ? OR certificate_number = ?')
				.bind(certId, certId)
				.first<any>();
			if (specCert) {
				const track = await db
					.prepare('SELECT title FROM learnlists WHERE id = ? OR slug = ?')
					.bind(specCert.learnlist_id, specCert.learnlist_id)
					.first<any>();
				if (track?.title) {
					trackTitle = track.title;
					found = true;
				}
			}
		}

		if (!found) {
			const courseCert = await db
				.prepare('SELECT co.name FROM certificates c JOIN course_offerings co ON co.id = c.course_offering_id WHERE c.id = ? OR c.cert_number = ?')
				.bind(certId, certId)
				.first<any>();
			if (courseCert?.name) {
				trackTitle = courseCert.name;
				found = true;
			}
		}

		let rightLabel = found ? `Certified: ${trackTitle.slice(0, 24)}${trackTitle.length > 24 ? '...' : ''}` : 'Verified NextWork';
		let rightBg = found ? '#1e3a5f' : '#64748b'; // navy academic

		const svg = generateSvgBadge({
			leftLabel: '⚡ NextWork',
			rightLabel,
			leftBg: '#0f172a',
			rightBg
		});

		return new Response(svg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=600, s-maxage=3600'
			}
		});
	} catch {
		const svg = generateSvgBadge({
			leftLabel: '⚡ NextWork',
			rightLabel: 'Verified Certificate',
			rightBg: '#1e3a5f'
		});
		return new Response(svg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=60'
			}
		});
	}
}
