import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';
import { NotificationRepository } from '$lib/repositories/notification.repository';

export async function GET({ params, platform }: { params: { docId: string }; platform?: any }) {
	const docId = params.docId;
	try {
		const db = getDB(platform);
		const rows = await db
			.prepare(
				`SELECT id, user_id, reviewer_name, architecture_rating, code_quality_rating, documentation_rating, feedback, created_at
				 FROM portfolio_document_reviews
				 WHERE document_id = ?
				 ORDER BY created_at DESC
				 LIMIT 50`
			)
			.bind(docId)
			.all<any>();

		const reviews = (rows.results || []).map((r: any) => ({
			id: r.id,
			userId: r.user_id,
			reviewerName: r.reviewer_name,
			architectureRating: r.architecture_rating,
			codeQualityRating: r.code_quality_rating,
			documentationRating: r.documentation_rating,
			averageRating: Number(((r.architecture_rating + r.code_quality_rating + r.documentation_rating) / 3).toFixed(1)),
			feedback: r.feedback,
			createdAt: r.created_at
		}));

		// Summary stats
		const total = reviews.length;
		const avgArch = total ? reviews.reduce((acc: number, r: any) => acc + r.architectureRating, 0) / total : 5;
		const avgCode = total ? reviews.reduce((acc: number, r: any) => acc + r.codeQualityRating, 0) / total : 5;
		const avgDocs = total ? reviews.reduce((acc: number, r: any) => acc + r.documentationRating, 0) / total : 5;
		const overall = total ? Number(((avgArch + avgCode + avgDocs) / 3).toFixed(1)) : 5.0;

		return jsonResponse({
			success: true,
			data: {
				reviews,
				stats: {
					total,
					overall,
					avgArch: Number(avgArch.toFixed(1)),
					avgCode: Number(avgCode.toFixed(1)),
					avgDocs: Number(avgDocs.toFixed(1))
				}
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e?.message || 'DB Error' }, 500);
	}
}

export async function POST({
	params,
	request,
	locals,
	platform
}: {
	params: { docId: string };
	request: Request;
	locals?: any;
	platform?: any;
}) {
	const docId = params.docId;

	try {
		const db = getDB(platform);

		let user = locals?.user;
		if (!user) {
			const token = getTokenFromRequest(request);
			if (token) {
				const session = await getSession(db, token);
				if (session?.user) {
					user = session.user;
				}
			}
		}

		if (!user) {
			return jsonResponse({ success: false, error: 'Silakan login untuk memberikan peer review.' }, 401);
		}

		const body = await request.json().catch(() => ({}));
		const {
			architectureRating = 5,
			codeQualityRating = 5,
			documentationRating = 5,
			feedback = ''
		} = body;

		if (!feedback || feedback.trim().length < 5) {
			return jsonResponse({ success: false, error: 'Feedback review minimal 5 karakter.' }, 400);
		}

		const clamp = (val: number) => Math.min(5, Math.max(1, Math.round(Number(val) || 5)));
		const arch = clamp(architectureRating);
		const code = clamp(codeQualityRating);
		const docs = clamp(documentationRating);

		const reviewId = `rev-${Date.now()}-${Math.random().toString(36).substring(2, 7)}`;
		const reviewerName = user.display_name || user.username || 'Anonymous Builder';

		await db
			.prepare(
				`INSERT INTO portfolio_document_reviews 
				 (id, document_id, user_id, reviewer_name, architecture_rating, code_quality_rating, documentation_rating, feedback)
				 VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
			)
			.bind(reviewId, docId, user.id, reviewerName, arch, code, docs, feedback.trim())
			.run();

		// Add XP to author if doc found and send in-app notification
		try {
			const doc = await db.prepare('SELECT user_id FROM portfolio_documents WHERE id = ?').bind(docId).first<any>();
			if (doc?.user_id && doc.user_id !== user.id) {
				await db.prepare('UPDATE users SET xp = xp + 15 WHERE id = ?').bind(doc.user_id).run();

				const avgRating = ((arch + code + docs) / 3).toFixed(1);
				await NotificationRepository.createNotification(platform as any, {
					tenant_id: 'default',
					user_id: doc.user_id,
					type: 'system',
					title: `⭐ Review Rubrik Baru Masuk (${avgScore}★)`,
					body: `${reviewerName} memberikan evaluasi 3-sumbu pada Proof of Work #${docId}: "${feedback.trim().slice(0, 90)}..."`,
					reference_type: 'pow_review',
					reference_id: docId,
					channel: 'in_app',
					status: 'sent'
				});
			}
		} catch {
			// ignore XP/notification update errors
		}

		return jsonResponse({
			success: true,
			data: {
				id: reviewId,
				reviewerName,
				architectureRating: arch,
				codeQualityRating: code,
				documentationRating: docs,
				averageRating: Number(((arch + code + docs) / 3).toFixed(1)),
				feedback: feedback.trim(),
				createdAt: new Date().toISOString()
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e?.message || 'Server error' }, 500);
	}
}
