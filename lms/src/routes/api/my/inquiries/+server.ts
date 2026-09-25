import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveUserId(request: Request, locals: any, platform: any): Promise<string | null> {
	if (locals?.user?.id) return locals.user.id;
	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		return sessionData?.user?.id || sessionData?.session?.user_id || null;
	}
	return null;
}

export async function GET({ request, locals, platform }: { request: Request; locals?: any; platform?: any }) {
	try {
		const userId = await resolveUserId(request, locals, platform);
		if (!userId) {
			return jsonResponse({ success: false, error: 'Silakan login terlebih dahulu.' }, 401);
		}

		const db = getDB(platform);
		const { results } = await db
			.prepare(
				`SELECT id, recruiter_name, company_name, recruiter_email, target_role, message, status, reply_message, replied_at, created_at
				 FROM recruiter_inquiries
				 WHERE candidate_id = ?
				 ORDER BY created_at DESC`
			)
			.bind(userId)
			.all();

		return jsonResponse({
			success: true,
			data: results || []
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}

export async function PATCH({ request, locals, platform }: { request: Request; locals?: any; platform?: any }) {
	try {
		const userId = await resolveUserId(request, locals, platform);
		if (!userId) {
			return jsonResponse({ success: false, error: 'Silakan login terlebih dahulu.' }, 401);
		}

		const body = await request.json().catch(() => ({}));
		const { inquiryId, status } = body;

		if (!inquiryId || !status || !['pending', 'contacted', 'archived'].includes(status)) {
			return jsonResponse({ success: false, error: 'Parameter inquiryId atau status tidak valid.' }, 400);
		}

		const db = getDB(platform);
		const result = await db
			.prepare('UPDATE recruiter_inquiries SET status = ? WHERE id = ? AND candidate_id = ?')
			.bind(status, inquiryId, userId)
			.run();

		if (result.meta.changes === 0) {
			return jsonResponse({ success: false, error: 'Peluang tidak ditemukan atau bukan milik Anda.' }, 404);
		}

		return jsonResponse({
			success: true,
			message: `Status berhasil diubah menjadi ${status}.`
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
