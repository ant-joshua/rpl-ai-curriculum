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

export async function POST({
	request,
	params,
	locals,
	platform
}: {
	request: Request;
	params: { id: string };
	locals?: any;
	platform?: any;
}) {
	try {
		const userId = await resolveUserId(request, locals, platform);
		if (!userId) {
			return jsonResponse({ success: false, error: 'Silakan login terlebih dahulu.' }, 401);
		}

		const inquiryId = params.id;
		if (!inquiryId) {
			return jsonResponse({ success: false, error: 'ID inquiry tidak valid.' }, 400);
		}

		const body = await request.json().catch(() => ({}));
		const { replyMessage } = body;

		if (!replyMessage || typeof replyMessage !== 'string' || replyMessage.trim().length < 5) {
			return jsonResponse(
				{ success: false, error: 'Pesan balasan minimal 5 karakter.' },
				400
			);
		}

		const db = getDB(platform);

		// Verify that this inquiry belongs to the candidate
		const inquiry = await db
			.prepare('SELECT id, recruiter_name, recruiter_email, company_name FROM recruiter_inquiries WHERE id = ? AND candidate_id = ?')
			.bind(inquiryId, userId)
			.first<any>();

		if (!inquiry) {
			return jsonResponse(
				{ success: false, error: 'Undangan rekruter tidak ditemukan atau Anda tidak memiliki akses.' },
				404
			);
		}

		const now = new Date().toISOString();

		// Update inquiry record
		await db
			.prepare(
				`UPDATE recruiter_inquiries
				 SET reply_message = ?, replied_at = ?, status = 'contacted'
				 WHERE id = ?`
			)
			.bind(replyMessage.trim(), now, inquiryId)
			.run();

		return jsonResponse({
			success: true,
			message: `Balasan berhasil dikirimkan ke ${inquiry.recruiter_name} (${inquiry.company_name}).`,
			repliedAt: now,
			status: 'contacted'
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
