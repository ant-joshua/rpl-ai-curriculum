import { getDB, jsonResponse } from '$lib/server/d1';

export async function POST({
	params,
	request,
	platform,
	locals
}: {
	params: { id: string };
	request: Request;
	platform: any;
	locals: any;
}) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const challengeId = params.id;
		const body = await request.json().catch(() => ({}));
		const code: string = body.code || '';

		if (!code.trim()) {
			return jsonResponse({ success: false, error: 'Kode solusi tidak boleh kosong.' }, 400);
		}

		const testResults: Array<{ name: string; passed: boolean; message: string }> = [];

		if (challengeId === 'ch-cache-stampede') {
			// Test 1: Registry check (has or get)
			const hasMapCheck = /inFlight\s*\.\s*(has|get)\s*\(/.test(code) || /inFlight\s*\[/.test(code);
			testResults.push({
				name: 'In-Flight Registry Lookup',
				passed: hasMapCheck,
				message: hasMapCheck
					? 'Terdeteksi pengecekan registry inFlight sebelum memanggil origin.'
					: 'Tidak terdeteksi pengecekan inFlight.has(key) atau inFlight.get(key).'
			});

			// Test 2: Shared promise caching (set or assignment)
			const hasPromiseCache = /inFlight\s*\.\s*set\s*\(/.test(code) || /inFlight\s*\[[^\]]+\]\s*=/.test(code);
			testResults.push({
				name: 'Concurrent Request Deduplication (Singleflight)',
				passed: hasPromiseCache,
				message: hasPromiseCache
					? 'Promise disimpan ke inFlight map sehingga caller serentak berbagi 1 task.'
					: 'Solusi belum menyimpan Promise ke map inFlight.set(key, ...).'
			});

			// Test 3: Lifecycle cleanup (finally or delete)
			const hasCleanup = /\.finally\s*\(/.test(code) && /inFlight\s*\.\s*delete\s*\(/.test(code);
			testResults.push({
				name: 'Flight Registry Cleanup (Release on Complete)',
				passed: hasCleanup,
				message: hasCleanup
					? 'Key dibersihkan via .finally(() => inFlight.delete(key)) mencegah memory leak.'
					: 'Kunci inFlight belum dibersihkan via .finally(() => inFlight.delete(key)).'
			});
		} else if (challengeId === 'ch-token-bucket') {
			// Test 1: Delta time elapsed computation
			const hasTimeDelta = /nowMs\s*-\s*[a-zA-Z0-9_.]+/i.test(code) || /elapsed/i.test(code);
			testResults.push({
				name: 'Elapsed Time Delta Calculation',
				passed: hasTimeDelta,
				message: hasTimeDelta
					? 'Delta waktu (nowMs - lastRefillMs) dihitung dengan benar.'
					: 'Belum menghitung selisih waktu dari request terakhir.'
			});

			// Test 2: Capacity clamp (Math.min with capacity)
			const hasClamp = /Math\s*\.\s*min\s*\([^,]+,\s*(10|CAPACITY)/.test(code) || /tokens\s*>\s*(10|CAPACITY)/.test(code);
			testResults.push({
				name: 'Burst Capacity Clamp (Max 10 Tokens)',
				passed: hasClamp,
				message: hasClamp
					? 'Kapasitas dibatasi maksimal sesuai konstanta CAPACITY.'
					: 'Token belum di-clamp ke batas CAPACITY menggunakan Math.min.'
			});

			// Test 3: Token consumption and allowance guard
			const hasConsume = /(--|-=\s*1|tokens\s*-\s*1)/.test(code) && /allowed\s*:\s*false/.test(code);
			testResults.push({
				name: 'Token Consumption & Rate Limiting Enforcement',
				passed: hasConsume,
				message: hasConsume
					? 'Konsumsi 1 token berhasil dan me-reject (allowed: false) saat token habis.'
					: 'Logika konsumsi token atau penolakan allowed: false belum lengkap.'
			});
		} else if (challengeId === 'ch-outbox-batch') {
			// Test 1: Deduplication check
			const hasCheck = /processedLog\s*\.\s*has\s*\(\s*eventId\s*\)/.test(code) || /duplicate\s*:\s*true/.test(code);
			testResults.push({
				name: 'Idempotency Check via Event Log',
				passed: hasCheck,
				message: hasCheck
					? 'Deteksi duplikasi event ID berjalan melalui Set log.'
					: 'Belum memeriksa keberadaan eventId di processedLog.'
			});

			// Test 2: Ingest record insertion
			const hasAdd = /processedLog\s*\.\s*add\s*\(\s*eventId\s*\)/.test(code);
			testResults.push({
				name: 'Atomic Event Insertion to Log',
				passed: hasAdd,
				message: hasAdd
					? 'Event baru berhasil dicatat ke processedLog.'
					: 'Event baru belum disimpan via processedLog.add(eventId).'
			});

			// Test 3: Return contract
			const hasResult = /PROCESSED/.test(code) && /SKIPPED/.test(code);
			testResults.push({
				name: 'Contract Conformance (PROCESSED / SKIPPED)',
				passed: hasResult,
				message: hasResult
					? 'Kontrak status response PROCESSED dan SKIPPED valid.'
					: 'Response tidak mengembalikan result "PROCESSED" atau "SKIPPED".'
			});
		} else {
			return jsonResponse({ success: false, error: 'Challenge ID tidak dikenali.' }, 404);
		}

		const allPassed = testResults.every(t => t.passed);
		const score = allPassed ? 100 : Math.round((testResults.filter(t => t.passed).length / testResults.length) * 100);

		// Record submission if user logged in
		const userId = locals?.user?.userId || locals?.user?.id || 'siswa1';
		const submissionId = `sub_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;

		try {
			await db
				.prepare(
					`INSERT INTO take_home_submissions (id, challenge_id, user_id, code_submission, status, test_results, score, created_at)
					 VALUES (?, ?, ?, ?, ?, ?, ?, datetime('now'))`
				)
				.bind(
					submissionId,
					challengeId,
					userId,
					code,
					allPassed ? 'passed' : 'failed',
					JSON.stringify(testResults),
					score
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
					// Continue if XP already updated
				}
			}
		} catch (e: any) {
			console.error('Failed to record submission:', e.message);
		}

		return jsonResponse({
			success: true,
			passed: allPassed,
			score,
			testResults,
			badgeEarned: allPassed ? 'Verified Bug Hunter' : null,
			submittedAt: new Date().toISOString()
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}
