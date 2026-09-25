import { getDB, jsonResponse } from '$lib/server/d1';

export async function POST({ params, request, platform, locals }: { params: { id: string }; request: Request; platform: any; locals: any }) {
	try {
		const db = getDB(platform);
		const challengeId = params.id;
		const body = await request.json().catch(() => ({}));
		const { code } = body;

		if (!code || typeof code !== 'string') {
			return jsonResponse({ success: false, error: 'Kode submission tidak boleh kosong.' }, 400);
		}

		// User resolution
		let userId = locals?.user?.id || locals?.user?.userId;
		if (!userId) {
			const authHeader = request.headers.get('Authorization');
			if (authHeader && authHeader.startsWith('Bearer ') && db) {
				const token = authHeader.substring(7);
				const sess: any = await db.prepare('SELECT user_id FROM sessions WHERE id = ?').bind(token).first();
				if (sess) userId = sess.user_id;
			}
		}
		if (!userId) {
			userId = 'siswa1'; // Fallback demo user
		}

		// Test Execution Suite
		const testResults: { name: string; passed: boolean; message: string }[] = [];
		let allPassed = false;

		if (challengeId === 'ch-cache-stampede') {
			try {
				// Strip export keywords for in-memory eval
				const cleanCode = code
					.replace(/export\s+async\s+function/g, 'async function')
					.replace(/export\s+function/g, 'function');

				const evalFn = new Function(`
					${cleanCode}
					return fetchWithSingleflight;
				`);
				const runner = evalFn();

				// Test 1: Single request
				const singleRes = await runner('test-k1', async () => 'hello-world');
				if (singleRes === 'hello-world') {
					testResults.push({ name: 'Single call resolves data', passed: true, message: 'Returned expected data.' });
				} else {
					testResults.push({ name: 'Single call resolves data', passed: false, message: `Expected 'hello-world', got '${singleRes}'` });
				}

				// Test 2: Thundering herd 10 concurrent requests
				let fetchCount = 0;
				const mockSlowFetch = async () => {
					fetchCount++;
					await new Promise(r => setTimeout(r, 40));
					return 'cached-result';
				};

				const concurrentPromises = Array.from({ length: 10 }).map(() =>
					runner('stampede-k2', mockSlowFetch)
				);
				const results = await Promise.all(concurrentPromises);
				const allSame = results.every(r => r === 'cached-result');

				if (fetchCount === 1 && allSame) {
					testResults.push({ name: '10 concurrent calls trigger fetchOrigin exactly once', passed: true, message: 'Singleflight shared 1 promise across 10 callers.' });
				} else {
					testResults.push({ name: '10 concurrent calls trigger fetchOrigin exactly once', passed: false, message: `fetchOrigin called ${fetchCount} times instead of 1.` });
				}

				// Test 3: Cleanup registry
				let nextFetchCount = 0;
				await runner('stampede-k2', async () => {
					nextFetchCount++;
					return 'fresh-result';
				});

				if (nextFetchCount === 1) {
					testResults.push({ name: 'Registry cleaned up after resolution', passed: true, message: 'Key removed from inFlight map.' });
				} else {
					testResults.push({ name: 'Registry cleaned up after resolution', passed: false, message: 'Key stayed locked in flight registry.' });
				}
			} catch (e: any) {
				testResults.push({ name: 'Runtime Execution Error', passed: false, message: e.message });
			}
		} else if (challengeId === 'ch-token-bucket') {
			try {
				const cleanCode = code
					.replace(/export\s+async\s+function/g, 'async function')
					.replace(/export\s+function/g, 'function');

				const evalFn = new Function(`
					${cleanCode}
					return allowRequest;
				`);
				const runner = evalFn();

				// Test 1: Rapid 10 requests allowed
				const ip = '192.168.1.50';
				let burstAllowed = 0;
				for (let i = 0; i < 10; i++) {
					const res = runner(ip, 1000);
					if (res.allowed) burstAllowed++;
				}

				if (burstAllowed === 10) {
					testResults.push({ name: 'Burst capacity permits 10 initial tokens', passed: true, message: 'Permitted 10 calls in burst window.' });
				} else {
					testResults.push({ name: 'Burst capacity permits 10 initial tokens', passed: false, message: `Permitted ${burstAllowed}/10 tokens.` });
				}

				// Test 2: 11th request rejected
				const overLimitRes = runner(ip, 1000);
				if (!overLimitRes.allowed) {
					testResults.push({ name: '11th immediate call rejected (429 rate limit)', passed: true, message: 'Correctly returned allowed: false on exhaustion.' });
				} else {
					testResults.push({ name: '11th immediate call rejected (429 rate limit)', passed: false, message: 'Over-limit request was incorrectly allowed.' });
				}

				// Test 3: Refill after 1000ms (2 tokens refilled)
				const refilledRes = runner(ip, 2000);
				if (refilledRes.allowed) {
					testResults.push({ name: 'Tokens refill mathematically after delta time', passed: true, message: 'Refilled 2 tokens after 1000ms elapsed.' });
				} else {
					testResults.push({ name: 'Tokens refill mathematically after delta time', passed: false, message: 'Tokens failed to refill after elapsed time.' });
				}
			} catch (e: any) {
				testResults.push({ name: 'Runtime Execution Error', passed: false, message: e.message });
			}
		} else if (challengeId === 'ch-outbox-batch') {
			try {
				const cleanCode = code
					.replace(/export\s+async\s+function/g, 'async function')
					.replace(/export\s+function/g, 'function');

				const evalFn = new Function(`
					${cleanCode}
					return processEvent;
				`);
				const runner = evalFn();
				const log = new Set<string>();

				const r1 = runner('evt-1', { order: 101 }, log);
				const r2 = runner('evt-1', { order: 101 }, log);
				const r3 = runner('evt-2', { order: 102 }, log);

				if (!r1.duplicate && r1.result === 'PROCESSED') {
					testResults.push({ name: 'Initial event ingested properly', passed: true, message: 'Event marked PROCESSED.' });
				} else {
					testResults.push({ name: 'Initial event ingested properly', passed: false, message: 'Failed initial ingest.' });
				}

				if (r2.duplicate && r2.result === 'SKIPPED') {
					testResults.push({ name: 'Duplicate event ID skipped idempotently', passed: true, message: 'De-duplicated in-flight retry.' });
				} else {
					testResults.push({ name: 'Duplicate event ID skipped idempotently', passed: false, message: 'Duplicate was not detected.' });
				}

				if (!r3.duplicate && r3.result === 'PROCESSED') {
					testResults.push({ name: 'Subsequent new event allowed', passed: true, message: 'Distinct event IDs process cleanly.' });
				} else {
					testResults.push({ name: 'Subsequent new event allowed', passed: false, message: 'Subsequent event was blocked.' });
				}
			} catch (e: any) {
				testResults.push({ name: 'Runtime Execution Error', passed: false, message: e.message });
			}
		} else {
			return jsonResponse({ success: false, error: 'Challenge ID tidak dikenali.' }, 404);
		}

		allPassed = testResults.length > 0 && testResults.every(t => t.passed);
		const score = allPassed ? 100 : Math.round((testResults.filter(t => t.passed).length / testResults.length) * 100);

		// Record submission in D1
		const subId = `sub-${crypto.randomUUID()}`;
		const now = new Date().toISOString();

		if (db) {
			await db
				.prepare(`
					INSERT INTO take_home_submissions (id, challenge_id, user_id, code_submission, status, test_results, score, created_at)
					VALUES (?, ?, ?, ?, ?, ?, ?, ?)
				`)
				.bind(
					subId,
					challengeId,
					userId,
					code,
					allPassed ? 'passed' : 'failed',
					JSON.stringify(testResults),
					score,
					now
				)
				.run();

			// Award XP if passed
			if (allPassed) {
				try {
					const existingXp: any = await db.prepare('SELECT total_xp FROM user_xp WHERE user_id = ?').bind(userId).first();
					if (existingXp) {
						await db.prepare("UPDATE user_xp SET total_xp = total_xp + ?, updated_at = datetime('now') WHERE user_id = ?").bind(100, userId).run();
					} else {
						await db.prepare("INSERT INTO user_xp (id, user_id, total_xp, level, created_at, updated_at) VALUES (?, ?, ?, 1, datetime('now'), datetime('now'))").bind(`xp-${userId}`, userId, 100).run();
					}
				} catch (e) {
					// Continue if XP update fails
				}
			}
		}

		return jsonResponse({
			success: true,
			passed: allPassed,
			score,
			testResults,
			badgeEarned: allPassed ? 'Verified Bug Hunter' : null,
			submittedAt: now
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
