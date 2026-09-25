import { getDB, jsonResponse } from '$lib/server/d1';

export async function POST({ request, platform, locals }: { request: Request; platform: App.Platform; locals: App.Locals }): Promise<Response> {
	try {
		const db = getDB(platform);
		const body = await request.json();
		const rawSql = (body.sql || '').trim();

		if (!rawSql) {
			return jsonResponse({ success: false, error: 'SQL query cannot be empty' }, 400);
		}

		// Disallow destructive statements unless explicit superadmin confirmation
		const normalized = rawSql.toUpperCase();
		const isDestructive = normalized.startsWith('DROP ') || normalized.startsWith('DELETE ') || normalized.startsWith('UPDATE ') || normalized.startsWith('ALTER ');
		const isSuperadmin = (locals as any)?.user?.role === 'superadmin';

		if (isDestructive && !isSuperadmin) {
			return jsonResponse({
				success: false,
				error: 'Destructive DDL/DML statements (DROP, DELETE, UPDATE, ALTER) require superadmin privileges.',
			}, 403);
		}

		const startTime = performance.now();
		const result = await db.prepare(rawSql).all();
		const durationMs = Math.round((performance.now() - startTime) * 100) / 100;

		const rows = result.results || [];
		const columns = rows.length > 0 ? Object.keys(rows[0]) : [];

		return jsonResponse({
			success: true,
			data: {
				sql: rawSql,
				columns,
				rows: rows.slice(0, 200), // Cap at 200 rows for UI safety
				totalReturned: rows.length,
				durationMs,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'SQL Execution error';
		return jsonResponse({ success: false, error: msg }, 400);
	}
}
