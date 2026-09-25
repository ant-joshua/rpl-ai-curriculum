import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ url, platform }: { url: URL; platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);
		const tableName = url.searchParams.get('table');

		if (tableName) {
			// Get schema info for specific table
			const sanitizedTable = tableName.replace(/[^a-zA-Z0-9_]/g, '');
			const info = await db.prepare(`PRAGMA table_info(${sanitizedTable})`).all();
			const count = await db.prepare(`SELECT COUNT(*) as count FROM ${sanitizedTable}`).first<{ count: number }>();

			return jsonResponse({
				success: true,
				data: {
					table: sanitizedTable,
					rowCount: count?.count ?? 0,
					columns: info.results ?? [],
				},
			});
		}

		// List all tables
		const tables = await db
			.prepare("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE '_cf_%' ORDER BY name ASC")
			.all();

		return jsonResponse({
			success: true,
			data: {
				tables: (tables.results || []).map((r: any) => r.name),
				total: (tables.results || []).length,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Database schema error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
