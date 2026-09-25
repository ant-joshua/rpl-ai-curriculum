import { jsonResponse } from '$lib/server/d1';

export async function GET({ request, url }: { request: Request; url: URL }) {
	const startTime = Date.now();

	// Check if throughput test requested with specific payload size (capped at 500KB)
	const requestedBytes = Math.min(500 * 1024, Math.max(0, parseInt(url.searchParams.get('bytes') || '0', 10)));

	let dummyPayload = '';
	if (requestedBytes > 0) {
		dummyPayload = 'X'.repeat(requestedBytes);
	}

	const cf = (request as any).cf || {};
	const rayId = request.headers.get('cf-ray') || `ray-${crypto.randomUUID().substring(0, 16)}`;

	const responseData = {
		success: true,
		serverTime: new Date().toISOString(),
		serverTimestampMs: startTime,
		colo: cf.colo || 'SIN',
		country: cf.country || 'ID',
		city: cf.city || 'Singapore',
		httpProtocol: cf.httpProtocol || request.headers.get('cf-visitor') ? 'HTTP/3' : 'HTTP/2',
		asn: cf.asn || 13335,
		asOrganization: cf.asOrganization || 'Cloudflare',
		rayId,
		payloadSize: requestedBytes,
		payload: dummyPayload || undefined
	};

	return new Response(JSON.stringify(responseData), {
		status: 200,
		headers: {
			'Content-Type': 'application/json',
			'Cache-Control': 'no-store, no-cache, must-revalidate',
			'X-Edge-Colo': responseData.colo,
			'X-Edge-Ray': rayId
		}
	});
}
