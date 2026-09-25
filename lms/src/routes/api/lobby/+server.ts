import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveUserId(request: Request, locals: any, platform: any): Promise<string | null> {
	if (locals?.user?.id) return locals.user.id;
	if (locals?.user?.userId) return locals.user.userId;

	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		return sessionData?.user?.id || sessionData?.session?.user_id || null;
	}
	return null;
}

export async function GET({ platform, url }: { platform: any; url: URL }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const track = url.searchParams.get('track');
		let query = `
			SELECT 
				r.*,
				u.username as creator_username,
				u.display_name as creator_name,
				u.avatar_url as creator_avatar,
				COALESCE(x.total_xp, 0) as creator_xp,
				p.username as partner_username,
				p.display_name as partner_name
			FROM pair_programming_rooms r
			LEFT JOIN users u ON r.creator_id = u.id
			LEFT JOIN user_xp x ON r.creator_id = x.user_id
			LEFT JOIN users p ON r.partner_id = p.id
			WHERE r.status != 'archived'
		`;
		const params: any[] = [];

		if (track) {
			query += ` AND r.track_slug = ?`;
			params.push(track);
		}

		query += ` ORDER BY (r.status = 'open') DESC, r.created_at DESC`;

		const stmt = db.prepare(query);
		const { results } = params.length > 0 ? await stmt.bind(...params).all() : await stmt.all();

		return jsonResponse({
			success: true,
			data: results || [],
			count: (results || []).length
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}

export async function POST({ request, locals, platform }: { request: Request; locals: any; platform: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const userId = await resolveUserId(request, locals, platform);
		if (!userId) {
			return jsonResponse({ success: false, error: 'Silakan login untuk membuat room pair programming.' }, 401);
		}

		const body = await request.json().catch(() => ({}));
		const { title, description, trackSlug, level, meetingLink } = body;

		if (!title?.trim() || !description?.trim()) {
			return jsonResponse({ success: false, error: 'Judul dan deskripsi target coding wajib diisi.' }, 400);
		}

		const roomId = `room-${crypto.randomUUID()}`;
		const track = trackSlug || 'general-edge';
		const lvl = level || 'Intermediate';
		const link = meetingLink || `/whiteboard?room=${encodeURIComponent(title.toLowerCase().replace(/[^a-z0-9]+/g, '-'))}`;
		const now = new Date().toISOString();

		await db
			.prepare(
				`INSERT INTO pair_programming_rooms (id, creator_id, track_slug, title, description, level, meeting_link, status, created_at)
				 VALUES (?, ?, ?, ?, ?, ?, ?, 'open', ?)`
			)
			.bind(roomId, userId, track, title.trim(), description.trim(), lvl, link, now)
			.run();

		return jsonResponse({
			success: true,
			roomId,
			message: 'Room pair programming berhasil dipublikasikan ke lobby!'
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
