import QRCode from 'qrcode';

export async function GET({ params }: { params: { username: string } }) {
	try {
		const username = params.username;
		const targetUrl = `https://rpl-ai-curriculum.couple-romance.workers.dev/portfolio/${encodeURIComponent(username)}`;

		const svg = await QRCode.toString(targetUrl, {
			type: 'svg',
			margin: 1,
			width: 140,
			color: {
				dark: '#0f172a',
				light: '#ffffff'
			}
		});

		return new Response(svg, {
			status: 200,
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=86400, s-maxage=86400'
			}
		});
	} catch (e: any) {
		const fallbackSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="140" height="140" viewBox="0 0 140 140"><rect width="140" height="140" fill="#f8f6f1" stroke="#0f172a"/><text x="70" y="70" font-family="monospace" font-size="10" text-anchor="middle" fill="#0f172a">QR Unavailable</text></svg>`;
		return new Response(fallbackSvg, {
			status: 200,
			headers: { 'Content-Type': 'image/svg+xml' }
		});
	}
}
