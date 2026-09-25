import { getDB, jsonResponse } from '$lib/server/d1';

export async function PATCH({ params, request, platform }: { params: { id: string }; request: Request; platform: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const applicationId = params.id;
		const body = await request.json().catch(() => ({}));
		const { status, recruiterNotes, interviewTime, interviewLink } = body;

		const validStatuses = ['applied', 'reviewing', 'interview', 'hired', 'rejected'];
		if (status && !validStatuses.includes(status)) {
			return jsonResponse({ success: false, error: 'Status tidak valid.' }, 400);
		}

		// Find current application
		const currentApp: any = await db
			.prepare(`
				SELECT a.*, j.title AS job_title, j.company_name
				FROM job_applications a
				JOIN job_postings j ON a.job_id = j.id
				WHERE a.id = ?
			`)
			.bind(applicationId)
			.first();

		if (!currentApp) {
			return jsonResponse({ success: false, error: 'Lamaran tidak ditemukan.' }, 404);
		}

		const newStatus = status || currentApp.status;
		const newNotes = recruiterNotes !== undefined ? recruiterNotes : (currentApp.recruiter_notes || '');
		const newInterviewTime = interviewTime !== undefined ? interviewTime : (currentApp.interview_time || null);
		const newInterviewLink = interviewLink !== undefined ? interviewLink : (currentApp.interview_link || null);
		const now = new Date().toISOString();

		await db
			.prepare(`
				UPDATE job_applications 
				SET status = ?, recruiter_notes = ?, interview_time = ?, interview_link = ?, updated_at = ?
				WHERE id = ?
			`)
			.bind(newStatus, newNotes, newInterviewTime, newInterviewLink, now, applicationId)
			.run();

		// Notify candidate if status changed
		if (status && status !== currentApp.status) {
			let notifTitle = 'Status Lamaran Diperbarui';
			let notifMsg = `Status lamaran Anda untuk ${currentApp.job_title} di ${currentApp.company_name} diubah menjadi: ${newStatus.toUpperCase()}.`;

			if (newStatus === 'interview') {
				notifTitle = '🎉 Undangan Wawancara Kerja';
				notifMsg = `Selamat! Anda diundang wawancara untuk posisi ${currentApp.job_title} di ${currentApp.company_name}.${newInterviewTime ? ` Waktu: ${newInterviewTime}` : ''}${newInterviewLink ? ` Link: ${newInterviewLink}` : ''}`;
			} else if (newStatus === 'hired') {
				notifTitle = '🏆 Penawaran Kerja (Hired)';
				notifMsg = `Luar biasa! Tim rekruter ${currentApp.company_name} telah meloloskan Anda untuk posisi ${currentApp.job_title}.`;
			} else if (newStatus === 'reviewing') {
				notifTitle = '👀 Sedang Direview Tim Rekruter';
				notifMsg = `Bukti PoW dan skor defense Anda sedang ditinjau teknis oleh engineering team ${currentApp.company_name}.`;
			} else if (newStatus === 'rejected') {
				notifTitle = 'Status Lamaran';
				notifMsg = `Terima kasih atas partisipasi Anda untuk posisi ${currentApp.job_title} di ${currentApp.company_name}. Profil PoW Anda tetap aktif di Talent Pool.`;
			}

			const notifId = `notif-${crypto.randomUUID()}`;
			await db
				.prepare(`
					INSERT INTO notifications (id, user_id, type, title, message, body, action_url, link, is_read, created_at)
					VALUES (?, ?, 'system', ?, ?, ?, '/jobs', '/jobs', 0, ?)
				`)
				.bind(notifId, currentApp.candidate_id, notifTitle, notifMsg, notifMsg, now)
				.run();
		}

		return jsonResponse({
			success: true,
			message: 'Status lamaran berhasil diperbarui.',
			data: {
				id: applicationId,
				status: newStatus,
				recruiterNotes: newNotes,
				interviewTime: newInterviewTime,
				interviewLink: newInterviewLink,
				updatedAt: now
			}
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
