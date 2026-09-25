import { getDB, jsonResponse } from '$lib/server/d1';

async function verifyGithubSignature(secret: string, header: string | null, payload: string): Promise<boolean> {
	if (!header || !header.startsWith('sha256=')) return false;
	const signature = header.slice(7);

	const encoder = new TextEncoder();
	const key = await crypto.subtle.importKey(
		'raw',
		encoder.encode(secret),
		{ name: 'HMAC', hash: 'SHA-256' },
		false,
		['sign']
	);

	const signed = await crypto.subtle.sign('HMAC', key, encoder.encode(payload));
	const hashArray = Array.from(new Uint8Array(signed));
	const expected = hashArray.map((b) => b.toString(16).padStart(2, '0')).join('');

	return expected === signature;
}

export async function POST({ request, platform }: { request: Request; platform: any }) {
	try {
		const rawBody = await request.text();
		const secret = platform?.env?.GITHUB_WEBHOOK_SECRET;
		const signatureHeader = request.headers.get('x-hub-signature-256');

		// If secret is set in env, enforce HMAC verification
		if (secret) {
			const isValid = await verifyGithubSignature(secret, signatureHeader, rawBody);
			if (!isValid) {
				return jsonResponse({ success: false, error: 'Invalid HMAC signature.' }, 401);
			}
		}

		const eventType = request.headers.get('x-github-event') || 'push';

		let payload: any = {};
		try {
			payload = JSON.parse(rawBody);
		} catch {
			return jsonResponse({ success: false, error: 'Invalid JSON payload.' }, 400);
		}

		if (eventType === 'ping') {
			return jsonResponse({
				success: true,
				message: 'GitHub Webhook handshake successful.',
				zen: payload?.zen || 'Mind your steps.'
			});
		}

		if (eventType !== 'push') {
			return jsonResponse({
				success: true,
				message: `Event '${eventType}' acknowledged (only 'push' triggers milestone verification).`
			});
		}

		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable.' }, 500);
		}

		const repoUrl = payload?.repository?.html_url || '';
		const repoName = payload?.repository?.full_name || '';
		const commits = payload?.commits || [];
		const headCommit = payload?.head_commit || commits[commits.length - 1];

		if (!headCommit) {
			return jsonResponse({ success: true, message: 'No commits detected in push event.' });
		}

		const authorEmail = headCommit?.author?.email || '';
		const authorUsername = headCommit?.author?.username || payload?.sender?.login || '';

		// Resolve user in NextWork LMS
		let user: any = null;
		if (authorEmail) {
			user = await db.prepare('SELECT id, username, email FROM users WHERE email = ?').bind(authorEmail).first();
		}
		if (!user && authorUsername) {
			user = await db.prepare('SELECT id, username, email FROM users WHERE username = ?').bind(authorUsername).first();
		}

		// Fallback for dev/demo if not registered: match default active student
		if (!user) {
			user = await db.prepare("SELECT id, username, email FROM users WHERE username = 'siswa1' LIMIT 1").first();
		}

		// Collect all modified/added files across commits
		const affectedFiles = new Set<string>();
		for (const c of commits) {
			for (const f of c.added || []) affectedFiles.add(f);
			for (const f of c.modified || []) affectedFiles.add(f);
		}

		const architectureKeywords = ['wrangler.toml', 'migration', 'd1', 'architecture', 'schema', 'docker', 'k8s', 'test', 'vitest'];
		const detectedArchitectureArtifacts = Array.from(affectedFiles).filter((f) =>
			architectureKeywords.some((kw) => f.toLowerCase().includes(kw))
		);

		let xpAwarded = 0;
		if (user) {
			// Award base XP for code push, bonus if architecture artifacts included
			xpAwarded = detectedArchitectureArtifacts.length > 0 ? 50 : 20;

			// Insert XP transaction
			const txId = `tx-gh-${crypto.randomUUID()}`;
			await db
				.prepare(
					`INSERT INTO xp_transactions (id, user_id, amount, reason, reference_type, reference_id, created_at)
					 VALUES (?, ?, ?, ?, 'github_commit', ?, datetime('now'))`
				)
				.bind(
					txId,
					user.id,
					xpAwarded,
					`GitHub Push: ${headCommit.id.substring(0, 7)} (${detectedArchitectureArtifacts.length > 0 ? 'Architecture Artifacts Verified' : 'Standard Commit'})`,
					headCommit.id
				)
				.run()
				.catch(() => {});

			// Update user_xp
			const existingXp: any = await db.prepare('SELECT total_xp, level FROM user_xp WHERE user_id = ?').bind(user.id).first();
			if (existingXp) {
				const newTotal = (existingXp.total_xp || 0) + xpAwarded;
				const newLevel = Math.floor(newTotal / 100) + 1;
				await db
					.prepare("UPDATE user_xp SET total_xp = ?, level = ?, updated_at = datetime('now') WHERE user_id = ?")
					.bind(newTotal, newLevel, user.id)
					.run()
					.catch(() => {});
			}

			// Add in-app notification
			const notifId = `notif-${crypto.randomUUID()}`;
			const notifMsg = `Commit ${headCommit.id.substring(0, 7)} di repo ${repoName} terverifikasi via Webhook! +${xpAwarded} XP ditambahkan.`;
			await db
				.prepare(
					`INSERT INTO notifications (id, user_id, type, title, message, action_url, is_read, created_at)
					 VALUES (?, ?, 'system', 'GitHub Commit Verified', ?, '/my/dashboard', 0, datetime('now'))`
				)
				.bind(notifId, user.id, notifMsg)
				.run()
				.catch(() => {});
		}

		return jsonResponse({
			success: true,
			verified: true,
			commitSha: headCommit.id,
			commitMessage: headCommit.message,
			repository: repoName,
			userMatched: user?.username || 'unregistered',
			xpAwarded,
			architectureArtifacts: detectedArchitectureArtifacts,
			filesCount: affectedFiles.size
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
