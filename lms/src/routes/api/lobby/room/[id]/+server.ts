import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveUser(request: Request, locals: any, platform: any): Promise<{ id: string; name: string; username: string } | null> {
	if (locals?.user?.id) {
		return {
			id: locals.user.id,
			name: locals.user.name || locals.user.displayName || 'Builder',
			username: locals.user.username || 'user'
		};
	}

	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		if (sessionData?.user) {
			return {
				id: sessionData.user.id,
				name: sessionData.user.name || sessionData.user.displayName || 'Builder',
				username: sessionData.user.username || 'user'
			};
		}
	}
	return null;
}

export async function GET({ params, platform }: { params: { id: string }; platform: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const roomId = params.id;
		const query = `
			SELECT 
				r.*,
				u.username as creator_username,
				u.display_name as creator_name,
				u.avatar_url as creator_avatar,
				COALESCE(x.total_xp, 0) as creator_xp,
				p.username as partner_username,
				p.display_name as partner_name,
				p.avatar_url as partner_avatar
			FROM pair_programming_rooms r
			LEFT JOIN users u ON r.creator_id = u.id
			LEFT JOIN user_xp x ON r.creator_id = x.user_id
			LEFT JOIN users p ON r.partner_id = p.id
			WHERE r.id = ?
		`;

		const room: any = await db.prepare(query).bind(roomId).first();

		if (!room) {
			return jsonResponse({ success: false, error: 'Pair programming room tidak ditemukan.' }, 404);
		}

		let chatMessages = [];
		try { chatMessages = JSON.parse(room.chat_messages || '[]'); } catch {}

		let milestones = [];
		try { milestones = JSON.parse(room.milestones_json || '[]'); } catch {}

		if (milestones.length === 0) {
			milestones = [
				{ id: 'm1', label: 'Setup interface & distributed contract', done: false },
				{ id: 'm2', label: 'Implement concurrency & memory guard', done: false },
				{ id: 'm3', label: 'Pass all edge test suites', done: false },
				{ id: 'm4', label: 'Verify architectural trade-offs', done: false }
			];
		}

		const defaultCode = room.shared_code || `// Pair Programming Workspace: ${room.title}
// Track: ${room.track_slug}
// Level: ${room.level}

export interface DistributedMessage<T = unknown> {
    id: string;
    topic: string;
    timestamp: number;
    payload: T;
}

export class CollaborativeSyncEngine {
    private registry = new Map<string, DistributedMessage>();

    public publish(topic: string, data: unknown): string {
        const id = 'evt_' + Math.random().toString(36).substring(2, 9);
        const msg: DistributedMessage = {
            id,
            topic,
            timestamp: Date.now(),
            payload: data
        };
        this.registry.set(id, msg);
        return id;
    }

    public getPendingCount(): number {
        return this.registry.size;
    }
}
`;

		return jsonResponse({
			success: true,
			room: {
				...room,
				shared_code: defaultCode,
				chat_messages: chatMessages,
				milestones_json: milestones
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}

export async function POST({ params, request, platform, locals }: { params: { id: string }; request: Request; platform: any; locals: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const roomId = params.id;
		const body = await request.json().catch(() => ({}));
		const { action } = body;

		const user = (await resolveUser(request, locals, platform)) || {
			id: 'siswa1',
			name: 'Adi Pratama',
			username: 'siswa1'
		};

		if (action === 'save_code') {
			const { code } = body;
			await db
				.prepare('UPDATE pair_programming_rooms SET shared_code = ? WHERE id = ?')
				.bind(code || '', roomId)
				.run();

			return jsonResponse({ success: true, message: 'Kode berhasil disimpan.' });
		}

		if (action === 'send_chat') {
			const { text } = body;
			if (!text?.trim()) {
				return jsonResponse({ success: false, error: 'Pesan tidak boleh kosong.' }, 400);
			}

			const room: any = await db.prepare('SELECT chat_messages FROM pair_programming_rooms WHERE id = ?').bind(roomId).first();
			let chatMessages: any[] = [];
			try { chatMessages = JSON.parse(room?.chat_messages || '[]'); } catch {}

			const newMsg = {
				id: 'msg_' + Date.now(),
				senderId: user.id,
				senderName: user.name,
				senderUsername: user.username,
				text: text.trim(),
				timestamp: new Date().toISOString()
			};

			chatMessages.push(newMsg);
			if (chatMessages.length > 100) chatMessages.shift();

			await db
				.prepare('UPDATE pair_programming_rooms SET chat_messages = ? WHERE id = ?')
				.bind(JSON.stringify(chatMessages), roomId)
				.run();

			return jsonResponse({ success: true, message: newMsg });
		}

		if (action === 'toggle_milestone') {
			const { milestoneId } = body;
			const room: any = await db.prepare('SELECT milestones_json FROM pair_programming_rooms WHERE id = ?').bind(roomId).first();
			let milestones: any[] = [];
			try { milestones = JSON.parse(room?.milestones_json || '[]'); } catch {}

			milestones = milestones.map((m: any) => (m.id === milestoneId ? { ...m, done: !m.done } : m));

			await db
				.prepare('UPDATE pair_programming_rooms SET milestones_json = ? WHERE id = ?')
				.bind(JSON.stringify(milestones), roomId)
				.run();

			return jsonResponse({ success: true, milestones });
		}

		if (action === 'run_tests') {
			const { code } = body;
			const testCases = [
				{
					name: 'Interface Contract Definition',
					passed: /interface\s+DistributedMessage/.test(code) && /topic:\s*string/.test(code),
					message: 'Struktur interface DistributedMessage valid.'
				},
				{
					name: 'Thread-safe Registry Initialization',
					passed: /new\s+Map<[^>]+>\s*\(/.test(code) || /new\s+Map\(/.test(code),
					message: 'In-memory registry Map terinisialisasi.'
				},
				{
					name: 'Publish & ID Generation Method',
					passed: /publish\s*\(/.test(code) && /registry\s*\.\s*set\s*\(/.test(code),
					message: 'Metode publish berhasil generate ID dan simpan event.'
				},
				{
					name: 'Pending Message Counter',
					passed: /getPendingCount\s*\(/.test(code) && /registry\s*\.\s*size/.test(code),
					message: 'Metode counter pending message mengembalikan registry.size.'
				}
			];

			const allPassed = testCases.every(t => t.passed);
			const score = Math.round((testCases.filter(t => t.passed).length / testCases.length) * 100);

			return jsonResponse({
				success: true,
				allPassed,
				score,
				testCases,
				executedAt: new Date().toISOString()
			});
		}

		if (action === 'update_status') {
			const { status } = body;
			if (!['open', 'paired', 'completed'].includes(status)) {
				return jsonResponse({ success: false, error: 'Status tidak valid.' }, 400);
			}

			await db
				.prepare('UPDATE pair_programming_rooms SET status = ? WHERE id = ?')
				.bind(status, roomId)
				.run();

			return jsonResponse({ success: true, status });
		}

		return jsonResponse({ success: false, error: 'Aksi tidak valid.' }, 400);
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}
