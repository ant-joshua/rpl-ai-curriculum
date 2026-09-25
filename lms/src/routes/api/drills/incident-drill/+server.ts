import { getDB, jsonResponse } from '$lib/server/d1';
import { getTokenFromRequest, getSession } from '$lib/server/auth';

async function resolveUserId(request: Request, locals: any, platform: any): Promise<string> {
	if (locals?.user?.id) return locals.user.id;
	if (locals?.user?.userId) return locals.user.userId;

	const token = getTokenFromRequest(request);
	if (token && platform) {
		const sessionData = await getSession(platform, token);
		const uid = sessionData?.user?.id || sessionData?.session?.user_id;
		if (uid) return uid;
	}
	return 'siswa1'; // Default fallback for practice drills
}

const SCENARIOS: Record<string, any> = {
	'inc-d1-exhaustion': {
		id: 'inc-d1-exhaustion',
		title: 'INC-8091: Cloudflare D1 Connection Storm & Read Exhaustion',
		service: 'Storage Engine / D1 Edge',
		severity: 'SEV-1 (CRITICAL)',
		targetMttrSeconds: 600, // 10 minutes
		initialMetrics: {
			p99LatencyMs: 4850,
			errorRatePercent: 52.4,
			activeConnections: 980,
			status: 'firing'
		},
		healthyMetrics: {
			p99LatencyMs: 18,
			errorRatePercent: 0.1,
			activeConnections: 45,
			status: 'resolved'
		},
		symptoms: [
			'HTTP 504 Gateway Timeout pada rute /api/projects dan /api/portfolio',
			'Cloudflare Ray IDs melaporkan SQLITE_BUSY dan connection pool timeout',
			'P99 response time melonjak dari 15ms ke 4,850ms dalam 3 menit'
		],
		triageActions: [
			{
				command: 'd1-top-queries',
				label: 'Analisis Slow Queries via D1 Telemetry',
				effect: 'Menemukan query unindexed SELECT * FROM portfolio_documents WHERE is_public = 1 ORDER BY created_at memicu full table scan pada 100k baris.',
				metricDelta: { p99LatencyMs: -650, errorRatePercent: -4.2 },
				isCorrectSequence: 1
			},
			{
				command: 'cf-enable-microcache',
				label: 'Aktifkan In-Memory Edge Micro-Cache (TTL 5s)',
				effect: 'Mencegah 85% read requests menembus langsung ke primary D1 engine.',
				metricDelta: { p99LatencyMs: -2600, errorRatePercent: -36.0 },
				isCorrectSequence: 2
			},
			{
				command: 'd1-apply-index',
				label: 'Migrasi D1 Index: idx_port_docs_pub_created',
				effect: 'Query optimizer beralih ke Index Scan B-Tree. P99 turun ke 18ms, error rate 0.1%.',
				metricDelta: { p99LatencyMs: -1582, errorRatePercent: -12.1 },
				isCorrectSequence: 3
			},
			{
				command: 'cf-drain-worker',
				label: 'Drain Worker Traffic ke Backup Datacenter (Cold)',
				effect: 'Trafik dialihkan namun datacenter cadangan belum memiliki warm cache (P99 tetap tinggi).',
				metricDelta: { p99LatencyMs: 250, errorRatePercent: 5.0 },
				isCorrectSequence: 0
			},
			{
				command: 'kill-hung-workers',
				label: 'Force Terminate Worker Instances',
				effect: 'Koneksi terputus mendadak memicu spike 502 Bad Gateway bagi 2,000 active users.',
				metricDelta: { p99LatencyMs: 500, errorRatePercent: 15.0 },
				isCorrectSequence: 0
			}
		],
		fiveWhys: [
			'Mengapa sistem 504? D1 database overload dan kehabisan connection slot.',
			'Mengapa D1 overload? Full table scan pada tabel portfolio_documents saat listing eksplorasi.',
			'Mengapa terjadi full table scan? Kolom is_public dan created_at belum memiliki composite index.',
			'Mengapa tidak terdeteksi di staging? Volume data testing hanya puluhan baris sehingga seq scan instan.',
			'Root Cause: Kurangnya automated index verification dan load testing volume produksi pada query D1.'
		],
		standardPostMortem: `# Post-Mortem: INC-8091 Cloudflare D1 Connection Storm

## Executive Summary
Pada 25 September 2026, terjadi degradasi performa SEV-1 pada sistem penyimpanan edge NextWork D1. P99 latency melonjak hingga 4,850ms dengan tingkat error 52.4%. Total durasi insiden hingga mitigasi penuh tercapai adalah 8 menit 20 detik.

## Root Cause
Query \`SELECT * FROM portfolio_documents WHERE is_public = 1 ORDER BY created_at DESC\` tidak memiliki composite index pada D1, menyebabkan full table scan pada volume data produksi saat lonjakan trafik pengunjung.

## Mitigation Sequence
1. Telemetry analysis mengidentifikasi slow query scan via \`d1-top-queries\`.
2. Penerapan in-memory edge micro-cache (5s TTL) berhasil menyerap 85% read bursts.
3. Pembuatan composite index \`idx_portfolio_documents_pub_created\` menormalkan P99 ke 18ms.

## Action Items
- [x] Tambahkan composite index ke migrasi skema D1 (SLA: Selesai).
- [ ] Implementasikan linter CI/CD untuk mendeteksi ketiadaan index pada ORDER BY clauses.
- [ ] Pasang auto-alert Prometheus/Cloudflare Metrics untuk P99 latency > 200ms.`
	},
	'inc-kv-stampede': {
		id: 'inc-kv-stampede',
		title: 'INC-8092: KV Cache Invalidation Cascade & Stale State Storm',
		service: 'Edge Cache / Cloudflare KV',
		severity: 'SEV-2 (HIGH)',
		targetMttrSeconds: 480, // 8 minutes
		initialMetrics: {
			p99LatencyMs: 3200,
			errorRatePercent: 38.6,
			activeConnections: 640,
			status: 'firing'
		},
		healthyMetrics: {
			p99LatencyMs: 12,
			errorRatePercent: 0.05,
			activeConnections: 30,
			status: 'resolved'
		},
		symptoms: [
			'Cache Hit Ratio kolaps dari 96% menjadi 11% secara tiba-tiba',
			'Thundering herd 8,000 concurrent requests menembus origin secara bersamaan',
			'Origin database throttled dengan HTTP 429 Too Many Requests'
		],
		triageActions: [
			{
				command: 'cf-inspect-cache-headers',
				label: 'Periksa Header Cache-Control & TTL Edge',
				effect: 'Terdeteksi cache TTL diset expired serempak pada jam 08:00:00 tanpa jitter.',
				metricDelta: { p99LatencyMs: -200, errorRatePercent: -1.5 },
				isCorrectSequence: 1
			},
			{
				command: 'cf-enable-singleflight',
				label: 'Aktifkan Singleflight Request Coalescing Guard',
				effect: '8,000 permintaan identik digabung menjadi 1 in-flight origin fetch. Origin load turun 98%.',
				metricDelta: { p99LatencyMs: -2100, errorRatePercent: -28.0 },
				isCorrectSequence: 2
			},
			{
				command: 'cf-jitter-ttl',
				label: 'Injeksi Probabilistic Early Expiration (Jitter 15%)',
				effect: 'Mencegah kedaluwarsa serempak di masa mendatang. P99 normal di 12ms.',
				metricDelta: { p99LatencyMs: -888, errorRatePercent: -9.05 },
				isCorrectSequence: 3
			},
			{
				command: 'flush-all-kv',
				label: 'Flush All KV Cache Keys',
				effect: 'Semua cache kosong total! Memperparah thundering herd ke origin database.',
				metricDelta: { p99LatencyMs: 1200, errorRatePercent: 25.0 },
				isCorrectSequence: 0
			}
		],
		fiveWhys: [
			'Mengapa origin database 429? Semua request cache miss dan serentak memukul database.',
			'Mengapa semua cache miss? Seluruh cache key kedaluwarsa tepat pada timestamp yang sama.',
			'Mengapa kedaluwarsa bersamaan? Cache TTL diset static integer tanpa random jitter.',
			'Mengapa tidak ada coalescing? Belum ada guard singleflight pada fungsi edge fetch.',
			'Root Cause: Ketiadaan jitter expiration dan ketiadaan singleflight request deduplication.'
		],
		standardPostMortem: `# Post-Mortem: INC-8092 KV Cache Invalidation Cascade

## Executive Summary
Insiden SEV-2 akibat cache stampede pada katalog tracks menyebabkan origin throttling dengan error rate 38.6%. Mitigasi berhasil diterapkan dalam 6 menit 15 detik.

## Root Cause
Pemberian TTL statis tanpa jitter menyebabkan expiry serempak, diperparah tanpa adanya singleflight deduplication guard.

## Mitigation Sequence
1. Verifikasi header cache miss massal via \`cf-inspect-cache-headers\`.
2. Penerapan \`Singleflight\` pattern menahan thundering herd.
3. Penambahan exponential jitter (±15%) pada kunci cache edge.

## Action Items
- [x] Wajibkan pembungkus singleflight untuk semua dynamic public read endpoints.
- [ ] Audit seluruh TTL konstanta agar menggunakan utility \`withJitter(ttlSeconds)\`.`
	},
	'inc-gateway-cascade': {
		id: 'inc-gateway-cascade',
		title: 'INC-8093: Recursive LLM Agent Loop & Gateway Quota Exhaustion',
		service: 'AI Gateway / 9router Co-Pilot',
		severity: 'SEV-1 (CRITICAL)',
		targetMttrSeconds: 420, // 7 minutes
		initialMetrics: {
			p99LatencyMs: 6500,
			errorRatePercent: 64.0,
			activeConnections: 1200,
			status: 'firing'
		},
		healthyMetrics: {
			p99LatencyMs: 45,
			errorRatePercent: 0.2,
			activeConnections: 50,
			status: 'resolved'
		},
		symptoms: [
			'Endpoint /api/projects/ask-ai dan /defense mengembalikan HTTP 429 & 500',
			'Konsumsi token melonjak dari 15k req/menit ke 420k req/menit',
			'Cloudflare Workers CPU limits terlampaui karena script hanging menunggu respons LLM'
		],
		triageActions: [
			{
				command: 'cf-inspect-gateway-logs',
				label: 'Periksa Gateway Log & Caller IP Distribution',
				effect: 'Ditemukan script rogue loop dari 2 user session yang mengirim rekursif task tanpa stop condition.',
				metricDelta: { p99LatencyMs: -500, errorRatePercent: -3.0 },
				isCorrectSequence: 1
			},
			{
				command: 'cf-apply-sliding-limiter',
				label: 'Terapkan Edge Sliding Window Rate Limiter (12 req/min)',
				effect: 'Trafik abnormal langsung diblokir di Cloudflare edge layer dengan status 429 instan.',
				metricDelta: { p99LatencyMs: -4200, errorRatePercent: -45.0 },
				isCorrectSequence: 2
			},
			{
				command: 'cf-switch-deterministic-fallback',
				label: 'Aktifkan Heuristic Deterministic Fallback Mode',
				effect: 'Pertanyaan umum langsung dijawab via cached guidance tanpa membebani LLM gateway.',
				metricDelta: { p99LatencyMs: -1755, errorRatePercent: -15.8 },
				isCorrectSequence: 3
			},
			{
				command: 'reboot-ai-gateway',
				label: 'Restart Gateway Service Node',
				effect: 'Restart tidak menghentikan banjir traffic dari client; antrean request baru menumpuk kembali.',
				metricDelta: { p99LatencyMs: 300, errorRatePercent: 8.0 },
				isCorrectSequence: 0
			}
		],
		fiveWhys: [
			'Mengapa endpoint AI lumpuh? Quota upstream provider habis dan rate limit 429 tercapai.',
			'Mengapa quota habis mendadak? Terjadi spike 420,000 token request dalam 1 menit.',
			'Mengapa request begitu masif? Subagent script client mengalami recursive infinite loop tanpa timeout.',
			'Mengapa server melayani semua loop? Endpoint publik belum dibatasi sliding window rate limiter.',
			'Root Cause: Ketiadaan edge-level rate limiter per session dan tidak adanya breaker token budget.'
		],
		standardPostMortem: `# Post-Mortem: INC-8093 Recursive LLM Agent Loop

## Executive Summary
Insiden SEV-1 pada AI Gateway mengakibatkan kegagalan layanan evaluasi oral defense dan co-pilot dengan error rate 64%. Pemulihan tuntas dalam 5 menit 40 detik.

## Root Cause
Loop tanpa batas dari automated client script mengeksekusi LLM calls tanpa rate limiter per session.

## Mitigation Sequence
1. Identifikasi IP & session abuse via log filter.
2. Pengaktifan Cloudflare edge sliding window rate limiter (12 req/menit).
3. Pengaktifan deterministic heuristic fallback untuk menyerap beban kueri standar.

## Action Items
- [x] Terapkan sliding window rate limiter di seluruh /api/*/ask-ai endpoints.
- [ ] Pasang strict timeout (15s) pada seluruh upstream AI fetch calls.`
	}
};

export async function GET({ url, platform }: { url: URL; platform?: any }) {
	try {
		const scenarioId = url.searchParams.get('scenario') || 'inc-d1-exhaustion';
		const scenario = SCENARIOS[scenarioId] || SCENARIOS['inc-d1-exhaustion'];

		return jsonResponse({
			success: true,
			scenario,
			availableScenarios: Object.values(SCENARIOS).map((s: any) => ({
				id: s.id,
				title: s.title,
				service: s.service,
				severity: s.severity,
				targetMttrSeconds: s.targetMttrSeconds
			}))
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}

export async function POST({ request, platform, locals }: { request: Request; platform?: any; locals?: any }) {
	try {
		const db = getDB(platform);
		if (!db) {
			return jsonResponse({ success: false, error: 'Database binding unavailable' }, 500);
		}

		const body = await request.json().catch(() => ({}));
		const { action, scenarioId, triageCommand, actionsTaken, elapsedSeconds, customPostMortem } = body;

		const scenario = SCENARIOS[scenarioId || 'inc-d1-exhaustion'];
		if (!scenario) {
			return jsonResponse({ success: false, error: 'Skenario insiden tidak valid.' }, 404);
		}

		const userId = await resolveUserId(request, locals, platform);

		if (action === 'triage') {
			const actionDef = scenario.triageActions.find((a: any) => a.command === triageCommand);
			if (!actionDef) {
				return jsonResponse({ success: false, error: 'Perintah mitigasi tidak dikenali.' }, 400);
			}

			return jsonResponse({
				success: true,
				actionDef,
				message: `Perintah '${actionDef.command}' berhasil dieksekusi di edge node.`
			});
		}

		if (action === 'resolve' || action === 'submit_postmortem') {
			const actions: string[] = Array.isArray(actionsTaken) ? actionsTaken : [];
			const requiredActions = scenario.triageActions
				.filter((a: any) => a.isCorrectSequence > 0)
				.map((a: any) => a.command);

			const executedRequired = requiredActions.filter((cmd: string) => actions.includes(cmd));
			const isFullyResolved = executedRequired.length === requiredActions.length;

			const mttrSec = Math.max(10, parseInt(elapsedSeconds || '300', 10));
			let score = 0;
			if (isFullyResolved) {
				score = 80;
				if (mttrSec <= scenario.targetMttrSeconds) {
					score += 20; // MTTR target met bonus
				} else {
					score += Math.max(5, Math.round(20 * (scenario.targetMttrSeconds / mttrSec)));
				}
			} else {
				score = Math.round((executedRequired.length / requiredActions.length) * 60);
			}

			const postMortemContent = customPostMortem?.trim() || scenario.standardPostMortem;
			const attemptId = `drill-${Date.now()}-${Math.random().toString(36).substring(2, 7)}`;

			try {
				await db
					.prepare(
						`INSERT INTO incident_drill_attempts 
						 (id, drill_slug, user_id, status, mttr_seconds, score, actions_taken, post_mortem, created_at, resolved_at)
						 VALUES (?, ?, ?, ?, ?, ?, ?, ?, datetime('now'), datetime('now'))`
					)
					.bind(
						attemptId,
						scenario.id,
						userId,
						isFullyResolved ? 'resolved' : 'failed',
						mttrSec,
						score,
						JSON.stringify(actions),
						postMortemContent
					)
					.run();

				// Award XP if resolved
				if (isFullyResolved) {
					try {
						const existingXp: any = await db.prepare('SELECT total_xp FROM user_xp WHERE user_id = ?').bind(userId).first();
						if (existingXp) {
							await db.prepare("UPDATE user_xp SET total_xp = total_xp + ?, updated_at = datetime('now') WHERE user_id = ?").bind(150, userId).run();
						} else {
							await db.prepare("INSERT INTO user_xp (id, user_id, total_xp, level, created_at, updated_at) VALUES (?, ?, ?, 1, datetime('now'), datetime('now'))").bind(`xp-${userId}`, userId, 150).run();
						}
					} catch {}
				}
			} catch (e: any) {
				console.error('Failed to log drill attempt:', e.message);
			}

			return jsonResponse({
				success: true,
				resolved: isFullyResolved,
				score,
				mttrSeconds: mttrSec,
				targetMttrSeconds: scenario.targetMttrSeconds,
				postMortem: postMortemContent,
				message: isFullyResolved
					? `🎉 Insiden berhasil dimitigasi penuh! MTTR: ${Math.floor(mttrSec / 60)}m ${mttrSec % 60}s. (+150 XP)`
					: 'Insiden belum tertangani tuntas. Beberapa mitigasi kritis masih terlewat.'
			});
		}

		return jsonResponse({ success: false, error: 'Aksi tidak valid.' }, 400);
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message }, 500);
	}
}
