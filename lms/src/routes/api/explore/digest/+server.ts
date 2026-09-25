import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform, url }: { platform: any; url: URL }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const issueParam = url.searchParams.get('issue');

		// Fetch all issue archives
		const { results: issuesList } = await db
			.prepare('SELECT id, issue_number, title, summary, published_at FROM weekly_pow_digests ORDER BY issue_number DESC')
			.all();

		let currentIssue: any = null;
		if (issueParam) {
			currentIssue = await db
				.prepare('SELECT * FROM weekly_pow_digests WHERE issue_number = ?')
				.bind(parseInt(issueParam, 10))
				.first();
		}

		if (!currentIssue && issuesList && issuesList.length > 0) {
			currentIssue = await db
				.prepare('SELECT * FROM weekly_pow_digests WHERE id = ?')
				.bind(issuesList[0].id)
				.first();
		}

		// If no digest exists yet in DB, trigger auto-generate issue #42
		if (!currentIssue) {
			// Query D1 directly to produce issue 42
			const { results: topPowsRaw } = await db
				.prepare(`
					SELECT 
						p.id, p.title, p.project_slug, p.sha256_hash, p.endorsements_count, p.created_at,
						u.display_name AS author_name, u.username AS author_username, u.avatar_url AS author_avatar
					FROM portfolio_documents p
					LEFT JOIN users u ON p.user_id = u.id
					ORDER BY p.endorsements_count DESC, p.created_at DESC
					LIMIT 5
				`)
				.all();

			const { results: topDefendersRaw } = await db
				.prepare(`
					SELECT 
						d.id, d.score, d.critique, d.created_at,
						u.display_name AS defender_name, u.username AS defender_username, u.avatar_url AS defender_avatar
					FROM project_architecture_defenses d
					LEFT JOIN users u ON d.user_id = u.id
					WHERE d.score >= 80
					ORDER BY d.score DESC, d.created_at DESC
					LIMIT 5
				`)
				.all();

			const { results: jobsRaw } = await db
				.prepare(`
					SELECT id, title, company_name, slug, location_type, salary_range, min_defense_score
					FROM job_postings
					WHERE status = 'active'
					ORDER BY created_at DESC
					LIMIT 4
				`)
				.all();

			const totalPows: any = await db.prepare('SELECT count(*) as count FROM portfolio_documents').first();
			const totalEndorsements: any = await db.prepare('SELECT sum(endorsements_count) as total FROM portfolio_documents').first();
			const totalJobs: any = await db.prepare("SELECT count(*) as count FROM job_postings WHERE status = 'active'").first();

			const issueNum = 42;
			const digestId = `digest-issue-${issueNum}`;
			const now = new Date().toISOString();
			const stats = {
				totalPows: totalPows?.count || 0,
				totalEndorsements: totalEndorsements?.total || 0,
				activeJobs: totalJobs?.count || 0,
				weekNumber: issueNum
			};

			const title = `NextWork Community PoW & Edge Systems Digest #${issueNum}`;
			const summary = `Sorotan kurasi mingguan arsitektur sistem terdistribusi: ${topPowsRaw?.length || 0} Proof of Work teratas, ${topDefendersRaw?.length || 0} arsitek lulus defense, dan ${jobsRaw?.length || 0} lowongan edge engineering aktif.`;

			await db
				.prepare(`
					INSERT OR REPLACE INTO weekly_pow_digests (id, issue_number, title, summary, top_pows, top_defenders, featured_jobs, stats_json, published_at, created_at)
					VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
				`)
				.bind(
					digestId,
					issueNum,
					title,
					summary,
					JSON.stringify(topPowsRaw || []),
					JSON.stringify(topDefendersRaw || []),
					JSON.stringify(jobsRaw || []),
					JSON.stringify(stats),
					now,
					now
				)
				.run();

			currentIssue = {
				id: digestId,
				issue_number: issueNum,
				title,
				summary,
				top_pows: JSON.stringify(topPowsRaw || []),
				top_defenders: JSON.stringify(topDefendersRaw || []),
				featured_jobs: JSON.stringify(jobsRaw || []),
				stats_json: JSON.stringify(stats),
				published_at: now
			};
		}

		return jsonResponse({
			success: true,
			currentIssue: {
				...currentIssue,
				top_pows: JSON.parse(currentIssue.top_pows || '[]'),
				top_defenders: JSON.parse(currentIssue.top_defenders || '[]'),
				featured_jobs: JSON.parse(currentIssue.featured_jobs || '[]'),
				stats: JSON.parse(currentIssue.stats_json || '{}')
			},
			archive: issuesList || []
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
