import { getDB, jsonResponse } from '$lib/server/d1';

export const GET = async ({ params, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const { binId } = params;
		if (!binId) return jsonResponse({ success: false, error: 'binId required' }, 400);

		const rows = (await db
			.prepare('SELECT id, bin_id, method, headers, query_params, body, ip_address, created_at FROM webhook_events WHERE bin_id = ? ORDER BY created_at DESC LIMIT 50')
			.bind(binId)
			.all()) as any;

		const events = (rows.results || []).map((r: any) => ({
			...r,
			headers: JSON.parse(r.headers || '{}'),
			query_params: JSON.parse(r.query_params || '{}'),
		}));

		return jsonResponse({
			success: true,
			binId,
			events,
			count: events.length,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};

export const DELETE = async ({ params, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const { binId } = params;
		if (!binId) return jsonResponse({ success: false, error: 'binId required' }, 400);

		await db
			.prepare('DELETE FROM webhook_events WHERE bin_id = ?')
			.bind(binId)
			.run();

		return jsonResponse({
			success: true,
			message: `Events for bin ${binId} successfully cleared.`,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
