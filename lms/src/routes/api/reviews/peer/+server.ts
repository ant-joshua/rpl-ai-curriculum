import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export const GET = async ({ request, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const user = await getProjectUser(request, platform);

		// Fetch documents available for peer review
		const { results: docs } = await db
			.prepare(`
				SELECT pd.id, pd.project_slug, pd.title, pd.category, pd.architecture_summary, pd.skills_gained, pd.created_at, pd.user_id
				FROM portfolio_documents pd
				WHERE pd.is_public = 1
				ORDER BY pd.created_at DESC
				LIMIT 20
			`)
			.all<any>();

		// Fetch latest peer reviews
		const { results: reviews } = await db
			.prepare(`
				SELECT pr.*, pd.title as project_title
				FROM project_peer_reviews pr
				LEFT JOIN portfolio_documents pd ON pd.id = pr.document_id
				ORDER BY pr.created_at DESC
				LIMIT 15
			`)
			.all<any>();

		return jsonResponse({
			success: true,
			currentUserId: user.userId,
			documents: docs || [],
			recentReviews: reviews || [],
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};

export const POST = async ({ request, platform }: any) => {
	try {
		const db = getDB(platform);
		if (!db) return jsonResponse({ success: false, error: 'Database unavailable' }, 503);

		const user = await getProjectUser(request, platform);
		const body = await request.json();
		const {
			documentId,
			projectSlug,
			authorId,
			architectureScore = 5,
			securityScore = 5,
			codeQualityScore = 5,
			feedbackMarkdown,
		} = body;

		if (!documentId || !projectSlug || !authorId || !feedbackMarkdown?.trim()) {
			return jsonResponse({ success: false, error: 'Semua rubrik dan feedback markdown wajib diisi.' }, 400);
		}

		if (authorId === user.userId) {
			return jsonResponse({ success: false, error: 'Anda tidak dapat mereview proyek milik sendiri.' }, 400);
		}

		const reviewId = `rev_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;

		await db
			.prepare(`
				INSERT INTO project_peer_reviews (
					id, document_id, project_slug, reviewer_id, author_id,
					architecture_score, security_score, code_quality_score, feedback_markdown, created_at
				) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))
				ON CONFLICT(document_id, reviewer_id) DO UPDATE SET
					architecture_score = excluded.architecture_score,
					security_score = excluded.security_score,
					code_quality_score = excluded.code_quality_score,
					feedback_markdown = excluded.feedback_markdown,
					created_at = datetime('now')
			`)
			.bind(
				reviewId,
				documentId,
				projectSlug,
				user.userId,
				authorId,
				Math.max(1, Math.min(5, architectureScore)),
				Math.max(1, Math.min(5, securityScore)),
				Math.max(1, Math.min(5, codeQualityScore)),
				feedbackMarkdown
			)
			.run();

		// Award +250 XP to reviewer
		const XP_REWARD = 250;
		const existingXp = (await db
			.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
			.bind(user.userId)
			.first()) as any;

		if (existingXp) {
			await db
				.prepare('UPDATE user_xp SET xp = xp + ?, updated_at = datetime("now") WHERE user_id = ?')
				.bind(XP_REWARD, user.userId)
				.run();
		} else {
			await db
				.prepare('INSERT INTO user_xp (user_id, xp, updated_at) VALUES (?, ?, datetime("now"))')
				.bind(user.userId, XP_REWARD)
				.run();
		}

		return jsonResponse({
			success: true,
			reviewId,
			xpAwarded: XP_REWARD,
			message: `🎉 Ulasan arsitektur berhasil disimpan! Anda memperoleh +${XP_REWARD} XP dan badge Staff Reviewer.`,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
