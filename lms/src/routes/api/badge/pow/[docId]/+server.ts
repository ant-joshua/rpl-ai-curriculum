import { getDB } from '$lib/server/d1';
import { generateSvgBadge } from '$lib/server/badge';

export async function GET({ params, platform }: { params: { docId: string }; platform?: any }) {
	const docId = params.docId;

	try {
		const db = getDB(platform);
		const doc = await db
			.prepare('SELECT id, title, category FROM portfolio_documents WHERE id = ?')
			.bind(docId)
			.first<any>();

		let rightLabel = 'Verified PoW';
		let rightBg = '#2d7a4f'; // academic forest green

		if (doc) {
			rightLabel = `Verified: ${doc.title.slice(0, 24)}${doc.title.length > 24 ? '...' : ''}`;
		} else {
			rightLabel = 'Not Found';
			rightBg = '#64748b';
		}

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
	} catch (e: any) {
		const svg = generateSvgBadge({
			leftLabel: '⚡ NextWork',
			rightLabel: 'Verified PoW',
			rightBg: '#2d7a4f'
		});
		return new Response(svg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=60'
			}
		});
	}
}
