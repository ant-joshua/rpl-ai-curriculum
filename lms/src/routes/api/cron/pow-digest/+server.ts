import { getDB, jsonResponse } from '$lib/server/d1';

export async function GET({ platform, url }: { platform: any; url: URL }) {
	return handleDigest(platform, url);
}

export async function POST({ platform, url }: { platform: any; url: URL }) {
	return handleDigest(platform, url);
}

async function handleDigest(platform: any, url: URL) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const forceGenerate = url.searchParams.get('force') === 'true';

		// 1. Fetch latest issue
		const latestDigest: any = await db
			.prepare('SELECT * FROM weekly_pow_digests ORDER BY issue_number DESC LIMIT 1')
			.first();

		// If exists and not force, return existing
		if (latestDigest && !forceGenerate) {
			return jsonResponse({
				success: true,
				isNew: false,
				digest: {
					...latestDigest,
					top_pows: JSON.parse(latestDigest.top_pows || '[]'),
					top_defenders: JSON.parse(latestDigest.top_defenders || '[]'),
					featured_jobs: JSON.parse(latestDigest.featured_jobs || '[]'),
					stats: JSON.parse(latestDigest.stats_json || '{}')
				}
			});
		}

		// 2. Aggregate Data from D1
		// A. Top 5 PoWs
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

		// B. Top Defenders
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

		// C. Active Jobs
		const { results: jobsRaw } = await db
			.prepare(`
				SELECT id, title, company_name, slug, location_type, salary_range, min_defense_score
				FROM job_postings
				WHERE status = 'active'
				ORDER BY created_at DESC
				LIMIT 4
			`)
			.all();

		// D. Community Stats
		const totalPows: any = await db.prepare('SELECT count(*) as count FROM portfolio_documents').first();
		const totalEndorsements: any = await db.prepare('SELECT sum(endorsements_count) as total FROM portfolio_documents').first();
		const totalJobs: any = await db.prepare("SELECT count(*) as count FROM job_postings WHERE status = 'active'").first();

		const nextIssueNum = (latestDigest?.issue_number || 41) + 1;
		const digestId = `digest-issue-${nextIssueNum}`;
		const now = new Date().toISOString();

		const stats = {
			totalPows: totalPows?.count || 0,
			totalEndorsements: totalEndorsements?.total || 0,
			activeJobs: totalJobs?.count || 0,
			weekNumber: nextIssueNum
		};

		const title = `NextWork Community PoW & Edge Systems Digest #${nextIssueNum}`;
		const summary = `Sorotan kurasi mingguan arsitektur sistem terdistribusi: ${topPowsRaw?.length || 0} Proof of Work teratas, ${topDefendersRaw?.length || 0} arsitek lulus defense, dan ${jobsRaw?.length || 0} lowongan edge engineering aktif.`;

		// Save to D1
		await db
			.prepare(`
				INSERT INTO weekly_pow_digests (id, issue_number, title, summary, top_pows, top_defenders, featured_jobs, stats_json, published_at, created_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
			`)
			.bind(
				digestId,
				nextIssueNum,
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

		// Format Discord Markdown Announcement
		const discordMessage = `📢 **${title}**\n\n${summary}\n\n🏆 **Top Proof of Work Mingguan:**\n` +
			(topPowsRaw || []).slice(0, 3).map((p: any, i: number) => `${i + 1}. **${p.title}** oleh @${p.author_username} (${p.endorsements_count} upvotes)`).join('\n') +
			`\n\n🛡️ **Top Oral Defense Architects:**\n` +
			(topDefendersRaw || []).slice(0, 3).map((d: any, i: number) => `⭐ **${d.defender_name}** (@${d.defender_username}) — Skor ${d.score}/100`).join('\n') +
			`\n\n💼 **Lowongan Aktif Terpopuler:**\n` +
			(jobsRaw || []).slice(0, 2).map((j: any) => `• ${j.title} di **${j.company_name}** (${j.location_type})`).join('\n') +
			`\n\n👉 Baca edisi lengkap di: https://rpl-ai-curriculum.couple-romance.workers.dev/explore/digest`;

		return jsonResponse({
			success: true,
			isNew: true,
			digest: {
				id: digestId,
				issue_number: nextIssueNum,
				title,
				summary,
				top_pows: topPowsRaw || [],
				top_defenders: topDefendersRaw || [],
				featured_jobs: jobsRaw || [],
				stats,
				published_at: now
			},
			discordAnnouncement: discordMessage
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
