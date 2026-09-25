import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';
import { NotificationRepository } from '$lib/repositories/notification.repository';
import { rateLimit, getClientIp, rateLimitResponse } from '$lib/server/rate-limit';

export async function POST({
	params,
	request,
	platform
}: {
	params: { userId: string };
	request: Request;
	platform: App.Platform;
}) {
	try {
		const ip = getClientIp(request);
		const limiter = rateLimit(`recruiter-inquire:${ip}`, 5); // Max 5 inquiries per minute per IP
		if (!limiter.allowed) {
			return rateLimitResponse(limiter.retryAfter);
		}

		const candidateId = params.userId;
		const db = getDB(platform);

		// Verify candidate exists (by id or username)
		const candidate = await db
			.prepare('SELECT id, display_name, username, email FROM users WHERE id = ? OR username = ?')
			.bind(candidateId, candidateId)
			.first<any>();

		if (!candidate) {
			return jsonResponse({ success: false, error: 'Kandidat tidak ditemukan' }, 404);
		}

		const body = await request.json().catch(() => ({}));
		const { recruiterName, companyName, recruiterEmail, targetRole, message } = body;

		if (!recruiterName?.trim() || !companyName?.trim() || !recruiterEmail?.trim() || !targetRole?.trim() || !message?.trim()) {
			return jsonResponse(
				{ success: false, error: 'Semua kolom wajib diisi (nama, perusahaan, email, role, dan pesan).' },
				400
			);
		}

		// Simple email validation regex
		const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
		if (!emailRegex.test(recruiterEmail.trim())) {
			return jsonResponse({ success: false, error: 'Format email rekruter tidak valid.' }, 400);
		}

		const id = `inq-${crypto.randomUUID()}`;
		const now = new Date().toISOString();

		await db
			.prepare(
				`INSERT INTO recruiter_inquiries 
				(id, candidate_id, recruiter_name, company_name, recruiter_email, target_role, message, status, created_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', ?)`
			)
			.bind(
				id,
				candidate.id,
				recruiterName.trim(),
				companyName.trim(),
				recruiterEmail.trim(),
				targetRole.trim(),
				message.trim(),
				now
			)
			.run();

		// Trigger in-app notification to candidate
		try {
			await NotificationRepository.createNotification(platform as any, {
				tenant_id: 'default',
				user_id: candidate.id,
				type: 'recruiter_inquiry',
				title: `💼 Peluang Baru: ${companyName.trim()} (${targetRole.trim()})`,
				body: `${recruiterName.trim()} dari ${companyName.trim()} mengundang Anda untuk diskusi peluang posisi ${targetRole.trim()}. Hubungi: ${recruiterEmail.trim()}`,
				reference_type: 'recruiter_inquiry',
				reference_id: id,
				channel: 'in_app',
				status: 'sent'
			});
		} catch (notifErr) {
			console.warn('[Talent Inquire] Gagal kirim notifikasi in-app:', notifErr);
		}

		return jsonResponse({
			success: true,
			inquiryId: id,
			message: `Undangan wawancara dan pesan berhasil dikirim ke ${candidate.display_name || candidate.username}.`
		});
	} catch (err: any) {
		console.error('[Talent Inquire Error]', err);
		return jsonResponse({ success: false, error: err.message || 'Gagal mengirim pesan rekruter' }, 500);
	}
}

export async function GET({
	params,
	request,
	platform
}: {
	params: { userId: string };
	request: Request;
	platform: App.Platform;
}) {
	try {
		const candidateId = params.userId;
		const user = await getProjectUser(request, platform);

		// Only the candidate themselves can inspect their inquiries
		if (!user || user.userId !== candidateId) {
			return jsonResponse({ success: false, error: 'Unauthorized' }, 403);
		}

		const db = getDB(platform);
		const { results } = await db
			.prepare(
				`SELECT id, recruiter_name, company_name, recruiter_email, target_role, message, status, created_at
				 FROM recruiter_inquiries
				 WHERE candidate_id = ?
				 ORDER BY created_at DESC
				 LIMIT 50`
			)
			.bind(candidateId)
			.all();

		return jsonResponse({
			success: true,
			inquiries: results || []
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
