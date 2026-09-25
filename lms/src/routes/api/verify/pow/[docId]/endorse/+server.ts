import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';
import { NotificationRepository } from '$lib/repositories/notification.repository';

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
	try {
		const db = getDB(platform);
		const docId = params.docId;

		let currentUserId = locals?.user?.id;
		if (!currentUserId) {
			const token = getTokenFromRequest(request);
			if (token && platform) {
				const sessionData = await getSession(platform, token);
				currentUserId = sessionData?.user?.id || sessionData?.session?.user_id;
			}
		}

		if (!currentUserId) {
			return jsonResponse({ success: false, error: 'Silakan login untuk memberikan endorsement.' }, 401);
		}

		// Ensure document exists
		const doc = await db
			.prepare('SELECT id, user_id, endorsements_count FROM portfolio_documents WHERE id = ? LIMIT 1')
			.bind(docId)
			.first<any>();

		if (!doc) {
			return jsonResponse({ success: false, error: 'Document not found.' }, 404);
		}

		// Check if already endorsed
		const existing = await db
			.prepare('SELECT id FROM portfolio_document_endorsements WHERE document_id = ? AND user_id = ? LIMIT 1')
			.bind(docId, currentUserId)
			.first<any>();

		let isEndorsed = false;
		let newCount = doc.endorsements_count || 0;

		if (existing) {
			// Toggle off (un-endorse)
			await db
				.prepare('DELETE FROM portfolio_document_endorsements WHERE id = ?')
				.bind(existing.id)
				.run();
			newCount = Math.max(0, newCount - 1);
			await db
				.prepare('UPDATE portfolio_documents SET endorsements_count = ? WHERE id = ?')
				.bind(newCount, docId)
				.run();
			isEndorsed = false;
		} else {
			// Add endorsement
			const endorseId = crypto.randomUUID();
			const now = new Date().toISOString();
			await db
				.prepare('INSERT INTO portfolio_document_endorsements (id, document_id, user_id, comment, created_at) VALUES (?, ?, ?, ?, ?)')
				.bind(endorseId, docId, currentUserId, 'Peer verified architecture & code proof', now)
				.run();
			newCount = newCount + 1;
			await db
				.prepare('UPDATE portfolio_documents SET endorsements_count = ? WHERE id = ?')
				.bind(newCount, docId)
				.run();
			isEndorsed = true;

			// Trigger in-app notification if endorser is not the document owner
			if (doc.user_id && doc.user_id !== currentUserId) {
				try {
					await NotificationRepository.createNotification(platform as any, {
						tenant_id: 'default',
						user_id: doc.user_id,
						type: 'pow_endorsement',
						title: '🎉 Rekan mendukung Proof of Work Anda',
						body: `Seorang rekan pengembang telah memberikan endorsement pada dokumen teknis #${docId}.`,
						reference_type: 'pow_document',
						reference_id: docId,
						channel: 'in_app',
						status: 'sent'
					});
				} catch (notifErr) {
					console.warn('[Endorse Notification failed]', notifErr);
				}
			}
		}

		return jsonResponse({
			success: true,
			data: {
				documentId: docId,
				endorsed: isEndorsed,
				endorsementsCount: newCount
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Failed to toggle endorsement' }, 500);
	}
}
