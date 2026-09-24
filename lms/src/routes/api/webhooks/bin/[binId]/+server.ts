import { getDB, jsonResponse } from '$lib/server/d1';

async function handleWebhook(event: any) {
	try {
		const { params, request, platform } = event;
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const { binId } = params;
		if (!binId) return jsonResponse({ success: false, error: 'binId required' }, 400);

		const method = request.method;
		const url = new URL(request.url);
		const queryParams: Record<string, string> = {};
		url.searchParams.forEach((v, k) => {
			queryParams[k] = v;
		});

		const headers: Record<string, string> = {};
		request.headers.forEach((v: string, k: string) => {
			headers[k] = v;
		});

		let bodyText = '';
		try {
			bodyText = await request.text();
		} catch (e) {
			bodyText = '';
		}

		const eventId = `ev_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;
		const ip = request.headers.get('cf-connecting-ip') || request.headers.get('x-forwarded-for') || '127.0.0.1';

		await db
			.prepare(`
				INSERT INTO webhook_events (id, bin_id, method, headers, query_params, body, ip_address, created_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, datetime('now'))
			`)
			.bind(eventId, binId, method, JSON.stringify(headers), JSON.stringify(queryParams), bodyText, ip)
			.run();

		return jsonResponse({
			success: true,
			eventId,
			binId,
			method,
			bytesReceived: bodyText.length,
			timestamp: new Date().toISOString(),
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}

export const POST = handleWebhook;
export const GET = handleWebhook;
export const PUT = handleWebhook;
export const PATCH = handleWebhook;
export const DELETE = handleWebhook;
