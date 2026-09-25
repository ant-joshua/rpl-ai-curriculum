import { getDB } from '$lib/server/d1';

function corsHeaders() {
	return {
		'Access-Control-Allow-Origin': '*',
		'Access-Control-Allow-Methods': 'GET, OPTIONS',
		'Access-Control-Allow-Headers': 'Content-Type, Authorization',
	};
}

function json(data: unknown, status = 200): Response {
	return new Response(JSON.stringify(data), {
		status,
		headers: { 'Content-Type': 'application/json', ...corsHeaders() },
	});
}

export async function OPTIONS(): Promise<Response> {
	return new Response(null, { headers: corsHeaders() });
}

export async function GET({ params, platform }: { params: { slug: string }; platform: App.Platform }): Promise<Response> {
	try {
		const { slug } = params;
		if (!slug) {
			return json({ error: 'Missing slug' }, 400);
		}

		const db = getDB(platform);
		if (!db) {
			return json({ error: 'Database unavailable' }, 503);
		}

		const block = await db
			.prepare(`
				SELECT id, title, body, body_html, meta, order_index, duration_min, slug
				FROM content_blocks
				WHERE course_id = 'course-ai-complete' AND slug = ?
				LIMIT 1
			`)
			.bind(slug)
			.first<{
				id: string;
				title: string;
				body: string;
				body_html: string | null;
				meta: string | null;
				order_index: number;
				duration_min: number;
				slug: string;
			}>();

		if (!block) {
			return json({ error: 'Module not found in database', slug }, 404);
		}

		return json({
			success: true,
			data: {
				id: block.id,
				slug: block.slug,
				title: block.title,
				content: block.body,
				body_html: block.body_html,
				duration_minutes: block.duration_min,
				order_index: block.order_index,
				meta: block.meta ? JSON.parse(block.meta) : null
			}
		});
	} catch (err: any) {
		return json({ error: err.message || 'Internal server error' }, 500);
	}
}
