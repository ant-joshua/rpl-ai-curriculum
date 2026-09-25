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

		const candidateId = await resolveUserId(request, locals, platform);
		if (!candidateId) {
			return jsonResponse({ success: false, error: 'Silakan login terlebih dahulu untuk melamar pekerjaan.' }, 401);
		}

		const jobId = params.id;
		const job: any = await db
			.prepare('SELECT * FROM job_postings WHERE id = ? OR slug = ?')
			.bind(jobId, jobId)
			.first();

		if (!job) {
			return jsonResponse({ success: false, error: 'Lowongan pekerjaan tidak ditemukan.' }, 404);
		}

		if (job.status !== 'active') {
			return jsonResponse({ success: false, error: 'Lowongan pekerjaan ini sudah ditutup.' }, 400);
		}

		// Check if already applied
		const existingApp = await db
			.prepare('SELECT id FROM job_applications WHERE job_id = ? AND candidate_id = ?')
			.bind(job.id, candidateId)
			.first();

		if (existingApp) {
			return jsonResponse({ success: false, error: 'Anda sudah melamar ke lowongan ini sebelumnya.' }, 400);
		}

		const body = await request.json().catch(() => ({}));
		const { powDocumentId, coverNote } = body;

		// Lookup PoW doc and defense score
		let defenseScore = 0;
		let validPowId = powDocumentId || null;

		if (validPowId) {
			const powDoc: any = await db
				.prepare('SELECT id, user_id FROM portfolio_documents WHERE id = ?')
				.bind(validPowId)
				.first();

			if (!powDoc || powDoc.user_id !== candidateId) {
				return jsonResponse({ success: false, error: 'Dokumen Proof of Work tidak valid atau bukan milik Anda.' }, 400);
			}

			// Get defense score if any
			const defenseEval: any = await db
				.prepare('SELECT score FROM project_architecture_defenses WHERE user_id = ? ORDER BY score DESC LIMIT 1')
				.bind(candidateId)
				.first();

			if (defenseEval?.score) {
				defenseScore = Number(defenseEval.score);
			}
		} else {
			// Auto find candidate's highest defense score or first PoW
			const candidatePow: any = await db
				.prepare('SELECT id FROM portfolio_documents WHERE user_id = ? ORDER BY created_at DESC LIMIT 1')
				.bind(candidateId)
				.first();
			if (candidatePow?.id) {
				validPowId = candidatePow.id;
			}
			if (defenseScore === 0) {
				const defenseRecord: any = await db
					.prepare('SELECT score FROM project_architecture_defenses WHERE user_id = ? ORDER BY score DESC LIMIT 1')
					.bind(candidateId)
					.first();
				if (defenseRecord?.score) {
					defenseScore = Number(defenseRecord.score);
				}
			}
		}

		// Enforce min score if configured
		if (job.min_defense_score > 0 && defenseScore > 0 && defenseScore < job.min_defense_score) {
			return jsonResponse({
				success: false,
				error: `Skor AI Defense Anda (${defenseScore}/100) belum memenuhi kriteria minimum lowongan ini (${job.min_defense_score}/100). Silakan ikuti sesi Oral Defense untuk meningkatkan skor Anda!`
			}, 400);
		}

		const applicationId = `app-${crypto.randomUUID()}`;
		const now = new Date().toISOString();

		await db
			.prepare(
				`INSERT INTO job_applications (id, job_id, candidate_id, pow_document_id, defense_score, cover_note, status, created_at)
				 VALUES (?, ?, ?, ?, ?, ?, 'applied', ?)`
			)
			.bind(applicationId, job.id, candidateId, validPowId, defenseScore, coverNote || '', now)
			.run();

		// Notify candidate
		const notifId = `notif-${crypto.randomUUID()}`;
		await db
			.prepare(
				`INSERT INTO notifications (id, user_id, type, title, message, action_url, is_read, created_at)
				 VALUES (?, ?, 'system', 'Lamaran Terkirim', ?, '/jobs', 0, ?)`
			)
			.bind(
				notifId,
				candidateId,
				`Lamaran 1-Click PoW Anda untuk posisi ${job.title} di ${job.company_name} berhasil dikirim!`,
				now
			)
			.run();

		return jsonResponse({
			success: true,
			applicationId,
			message: `Lamaran berhasil dikirim ke ${job.company_name}. Bukti PoW dan skor defense Anda telah dilampirkan.`,
			defenseScore,
			appliedAt: now
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
