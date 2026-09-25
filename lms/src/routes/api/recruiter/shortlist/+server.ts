import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveRecruiterId(request: Request, locals: any, platform: any): Promise<string> {
	if (locals?.user?.id) return locals.user.id;
	if (locals?.user?.userId) return locals.user.userId;

	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		const uid = sessionData?.user?.id || sessionData?.session?.user_id;
		if (uid) return uid;
	}
	return 'recruiter-admin';
}

export async function GET({ request, platform, locals }: { request: Request; platform?: any; locals?: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const recruiterId = await resolveRecruiterId(request, locals, platform);

		const { results } = await db
			.prepare(`
				SELECT s.*, u.username, u.name, u.email, u.headline, u.avatar
				FROM recruiter_shortlists s
				LEFT JOIN users u ON s.candidate_id = u.id
				WHERE s.recruiter_id = ?
				ORDER BY s.created_at DESC
			`)
			.bind(recruiterId)
			.all();

		return jsonResponse({
			success: true,
			shortlists: results || [],
			count: (results || []).length
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Gagal memuat shortlist' }, 500);
	}
}

export async function POST({ request, platform, locals }: { request: Request; platform?: any; locals?: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const recruiterId = await resolveRecruiterId(request, locals, platform);
		const body = await request.json().catch(() => ({}));
		const { candidateId, notes, rating } = body;

		if (!candidateId) {
			return jsonResponse({ success: false, error: 'candidateId diperlukan.' }, 400);
		}

		const shortlistId = `sl-${recruiterId}-${candidateId}`;

		await db
			.prepare(`
				INSERT INTO recruiter_shortlists (id, recruiter_id, candidate_id, notes, rating, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, datetime('now'), datetime('now'))
				ON CONFLICT(recruiter_id, candidate_id) DO UPDATE SET
					notes = excluded.notes,
					rating = excluded.rating,
					updated_at = datetime('now')
			`)
			.bind(shortlistId, recruiterId, candidateId, notes || '', rating || 5)
			.run();

		return jsonResponse({
			success: true,
			message: 'Kandidat berhasil ditambahkan ke shortlist!',
			shortlistId
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}

export async function DELETE({ request, platform, locals }: { request: Request; platform?: any; locals?: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const recruiterId = await resolveRecruiterId(request, locals, platform);
		const body = await request.json().catch(() => ({}));
		const { candidateId } = body;

		if (!candidateId) {
			return jsonResponse({ success: false, error: 'candidateId diperlukan.' }, 400);
		}

		await db
			.prepare('DELETE FROM recruiter_shortlists WHERE recruiter_id = ? AND candidate_id = ?')
			.bind(recruiterId, candidateId)
			.run();

		return jsonResponse({
			success: true,
			message: 'Kandidat dihapus dari shortlist.'
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}
