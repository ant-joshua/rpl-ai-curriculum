import { getDB } from '$lib/server/d1';

function escapeXml(unsafe: string): string {
	return unsafe
		.replace(/&/g, '&amp;')
		.replace(/</g, '&lt;')
		.replace(/>/g, '&gt;')
		.replace(/"/g, '&quot;')
		.replace(/'/g, '&apos;');
}

export async function GET({
	params,
	platform,
}: {
	params: { username: string };
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const target = params.username;

		// Find user
		let user = await db
			.prepare('SELECT id, username, display_name FROM users WHERE username = ? OR id = ?')
			.bind(target, target)
			.first<any>();

		if (!user) {
			user = await db
				.prepare('SELECT id, name as display_name FROM oauth_users WHERE id = ?')
				.bind(target)
				.first<any>();
			if (user) {
				user.username = target;
			}
		}

		if (!user) {
			user = {
				id: target,
				username: target,
				display_name: target,
			};
		}

		const displayName = user.display_name || user.username || target;
		const userId = user.id || target;

		// Fetch documents count
		const docCount = (await db
			.prepare('SELECT COUNT(*) as cnt FROM portfolio_documents WHERE user_id = ? AND is_public = 1')
			.bind(userId)
			.first<any>())?.cnt || 0;

		// Fetch XP & Level
		const xpRow = await db
			.prepare('SELECT total_xp, level FROM user_xp WHERE user_id = ?')
			.bind(userId)
			.first<any>();

		const level = xpRow?.level || 1;
		const xp = xpRow?.total_xp || 0;

		// Fetch certificates count
		const certCount = (await db
			.prepare('SELECT COUNT(*) as cnt FROM specialization_certificates WHERE user_id = ?')
			.bind(userId)
			.first<any>())?.cnt || 0;

		const safeName = escapeXml(displayName.length > 20 ? displayName.slice(0, 18) + '...' : displayName);
		const safeHandle = escapeXml(target);

		// Academic Flat SVG Badge (360x64)
		const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="360" height="64" viewBox="0 0 360 64" fill="none">
	<defs>
		<style>
			@import url('https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&amp;display=swap');
			.font-title { font-family: 'Inter', system-ui, -apple-system, sans-serif; font-size: 13px; font-weight: 700; fill: #1e3a5f; }
			.font-sub { font-family: 'Inter', system-ui, -apple-system, sans-serif; font-size: 10px; font-weight: 400; fill: #64748b; }
			.font-badge { font-family: 'Inter', system-ui, -apple-system, sans-serif; font-size: 9px; font-weight: 700; fill: #2d7a4f; }
			.font-stat { font-family: 'Inter', system-ui, -apple-system, sans-serif; font-size: 10px; font-weight: 600; fill: #0f172a; }
		</style>
	</defs>

	<!-- Outer Card: Academic Flat border and cream fill -->
	<rect x="0.5" y="0.5" width="359" height="63" rx="6" fill="#f8f6f1" stroke="#ded8cc" stroke-width="1"/>

	<!-- Left Color Accent Stripe -->
	<path d="M1 6C1 3.23858 3.23858 1 6 1H8V63H6C3.23858 63 1 60.7614 1 58V6Z" fill="#1e3a5f"/>

	<!-- NextWork Icon / Emblem -->
	<g transform="translate(18, 14)">
		<rect x="0" y="0" width="36" height="36" rx="4" fill="#1e3a5f" />
		<text x="18" y="24" text-anchor="middle" font-family="'Inter', sans-serif" font-size="18" font-weight="700" fill="#ffffff">⚡</text>
	</g>

	<!-- User Info -->
	<text x="64" y="25" class="font-title">${safeName}</text>
	<text x="64" y="40" class="font-sub">@${safeHandle}</text>

	<!-- Verified Badge -->
	<g transform="translate(64, 46)">
		<rect x="0" y="0" width="108" height="14" rx="2" fill="#dcfce7" stroke="#86efac" stroke-width="0.5"/>
		<text x="54" y="10.5" text-anchor="middle" class="font-badge">✓ VERIFIED BUILDER</text>
	</g>

	<!-- Stats Divider -->
	<line x1="220" y1="12" x2="220" y2="52" stroke="#ded8cc" stroke-width="1"/>

	<!-- Metrics Panel -->
	<g transform="translate(232, 16)">
		<!-- Level & XP -->
		<g transform="translate(0, 8)">
			<circle cx="4" cy="-3" r="3" fill="#d97706"/>
			<text x="12" y="0" class="font-stat">Lv.${level} · ${xp.toLocaleString()} XP</text>
		</g>

		<!-- Projects & Certs -->
		<g transform="translate(0, 26)">
			<circle cx="4" cy="-3" r="3" fill="#2d7a4f"/>
			<text x="12" y="0" class="font-stat">${docCount} Labs · ${certCount} Track</text>
		</g>
	</g>

	<!-- NextWork Watermark -->
	<text x="350" y="58" text-anchor="end" font-family="'Inter', sans-serif" font-size="8" font-weight="600" fill="#94a3b8">NEXTWORK</text>
</svg>`;

		return new Response(svg, {
			headers: {
				'Content-Type': 'image/svg+xml; charset=utf-8',
				'Cache-Control': 'public, max-age=60, s-maxage=300',
			},
		});
	} catch (err: any) {
		console.error('Badge SVG generation error:', err);
		const errorSvg = `<svg xmlns="http://www.w3.org/2000/svg" width="360" height="40" viewBox="0 0 360 40">
			<rect width="360" height="40" rx="4" fill="#fee2e2" stroke="#fca5a5"/>
			<text x="180" y="24" text-anchor="middle" font-family="sans-serif" font-size="11" fill="#991b1b">Error: ${escapeXml(err?.message || 'Unknown')}</text>
		</svg>`;
		return new Response(errorSvg, {
			headers: { 'Content-Type': 'image/svg+xml; charset=utf-8' },
			status: 200,
		});
	}
}
