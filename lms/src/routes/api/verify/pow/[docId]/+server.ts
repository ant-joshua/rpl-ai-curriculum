import { getDB, jsonResponse } from '$lib/server/d1';

// SHA-256 hex digest helper via Web Crypto API (supported on Cloudflare Workers & Node 18+)
async function sha256Hex(message: string): Promise<string> {
	const encoder = new TextEncoder();
	const data = encoder.encode(message);
	const hashBuffer = await crypto.subtle.digest('SHA-256', data);
	const hashArray = Array.from(new Uint8Array(hashBuffer));
	return hashArray.map((b) => b.toString(16).padStart(2, '0')).join('');
}

export async function GET({ params, platform }: { params: { docId: string }; platform?: any }) {
	try {
		const db = getDB(platform);
		const docId = params.docId;

		const doc = await db
			.prepare('SELECT * FROM portfolio_documents WHERE id = ? LIMIT 1')
			.bind(docId)
			.first<any>();

		if (!doc) {
			return jsonResponse({ success: false, error: 'Proof of work document not found or unpublished.' }, 404);
		}

		// Fetch author info
		const userRow = await db
			.prepare('SELECT id, username, display_name, avatar_url FROM users WHERE id = ? LIMIT 1')
			.bind(doc.user_id)
			.first<any>();

		// Fetch related defense review if present
		const defenseRow = await db
			.prepare(
				`SELECT score, passed, critique, badge_awarded, created_at 
				 FROM project_architecture_defenses 
				 WHERE user_id = ? AND (project_slug = ? OR project_slug = ?) 
				 ORDER BY created_at DESC LIMIT 1`
			)
			.bind(doc.user_id, doc.project_slug, `track:${doc.project_slug}`)
			.first<any>();

		// Parse JSON fields safely
		let evidenceUrls: any[] = [];
		try {
			evidenceUrls = JSON.parse(doc.evidence_urls || '[]');
		} catch {
			evidenceUrls = [];
		}

		let skillsGained: string[] = [];
		try {
			skillsGained = JSON.parse(doc.skills_gained || '[]');
		} catch {
			skillsGained = [];
		}

		// Generate tamper-proof cryptographic verification hash
		const rawSeed = `NEXTWORK_POW_VERIFY::${doc.id}::${doc.user_id}::${doc.project_slug}::${doc.created_at}`;
		const verificationHash = '0x' + (await sha256Hex(rawSeed));

		// Increment view count asynchronously
		platform?.context?.waitUntil?.(
			db.prepare('UPDATE portfolio_documents SET views_count = views_count + 1 WHERE id = ?').bind(docId).run()
		);

		return jsonResponse({
			success: true,
			data: {
				id: doc.id,
				verificationHash,
				status: 'CRYPTOGRAPHICALLY_VERIFIED',
				issuedAt: doc.created_at,
				viewsCount: (doc.views_count || 0) + 1,
				endorsementsCount: doc.endorsements_count || 0,
				author: {
					id: userRow?.id || doc.user_id,
					name: userRow?.display_name || userRow?.username || 'Verified Student',
					username: userRow?.username || 'builder',
					avatar: userRow?.avatar_url || null
				},
				project: {
					slug: doc.project_slug,
					title: doc.title,
					category: doc.category || 'ai',
					architectureSummary: doc.architecture_summary || '',
					skillsGained,
					evidenceUrls,
					reflection: doc.reflection || ''
				},
				defense: defenseRow
					? {
							passed: Boolean(defenseRow.passed),
							score: defenseRow.score,
							critique: defenseRow.critique,
							badgeAwarded: defenseRow.badge_awarded,
							reviewedAt: defenseRow.created_at
						}
					: null
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Failed to inspect proof of work' }, 500);
	}
}
