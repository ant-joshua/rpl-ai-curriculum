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

export async function POST({ params, request, locals, platform }: { params: { id: string }; request: Request; locals: any; platform: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const userId = await resolveUserId(request, locals, platform);
		if (!userId) {
			return jsonResponse({ success: false, error: 'Silakan login terlebih dahulu untuk bergabung ke room.' }, 401);
		}

		const roomId = params.id;
		const room: any = await db.prepare('SELECT * FROM pair_programming_rooms WHERE id = ?').bind(roomId).first();

		if (!room) {
			return jsonResponse({ success: false, error: 'Room pair programming tidak ditemukan.' }, 404);
		}

		if (room.creator_id === userId) {
			return jsonResponse({ success: false, error: 'Anda adalah pembuat room ini.' }, 400);
		}

		if (room.status !== 'open') {
			return jsonResponse({ success: false, error: 'Room ini sudah memiliki partner atau sedang berlangsung.' }, 400);
		}

		// Get joining user's profile
		const joiningUser: any = await db.prepare('SELECT username, display_name FROM users WHERE id = ?').bind(userId).first();
		const partnerName = joiningUser?.display_name || joiningUser?.username || 'Builder NextWork';

		// Update room to paired
		await db
			.prepare("UPDATE pair_programming_rooms SET partner_id = ?, status = 'paired' WHERE id = ?")
			.bind(userId, roomId)
			.run();

		// Notify room creator
		const notifId = `notif-${crypto.randomUUID()}`;
		const notifMsg = `${partnerName} bergabung di sesi pair programming '${room.title}'. Buka Whiteboard/Meeting untuk mulai!`;
		await db
			.prepare(
				`INSERT INTO notifications (id, user_id, type, title, message, action_url, is_read, created_at)
				 VALUES (?, ?, 'system', 'Partner Ditemukan!', ?, ?, 0, datetime('now'))`
			)
			.bind(notifId, room.creator_id, notifMsg, room.meeting_link || '/whiteboard')
			.run()
			.catch(() => {});

		return jsonResponse({
			success: true,
			message: `Berhasil bergabung dengan partner! Silakan buka link ruang kolaborasi.`,
			meetingLink: room.meeting_link || '/whiteboard',
			status: 'paired'
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
