import { getDB, jsonResponse } from '$lib/server/d1';

const CHALLENGES = [
	{
		id: 'ch-cache-stampede',
		title: 'Edge Cache Stampede & Singleflight Guard',
		company: 'Cloudflare Partner Edge Infrastructure',
		difficulty: 'Hard',
		track: 'distributed-systems',
		description: `Pada sistem edge ber-traffic tinggi, saat cache key populer kedaluwarsa (misalnya skor live pertandingan), 5000 request masuk bersamaan dalam rentang 10ms. Bila seluruhnya langsung menembus ke origin D1 (thundering herd), koneksi database akan kolaps.

Tugas Anda: Implementasikan fungsi \`fetchWithSingleflight(key: string, fetchOrigin: () => Promise<string>): Promise<string>\`.
Bila ada pemanggilan yang sedang berjalan (in-flight) untuk key yang sama, permintaan berikutnya HARUS menumpang (piggyback) ke Promise yang sama, BUKAN memanggil \`fetchOrigin()\` ulang. Setelah selesai, key dilepaskan dari flight registry.`,
		starterCode: `// In-memory flight registry for active requests
const inFlight = new Map<string, Promise<string>>();

export async function fetchWithSingleflight(
    key: string,
    fetchOrigin: () => Promise<string>
): Promise<string> {
    // TODO: Periksa apakah key sedang in-flight.
    // Jika ya, return Promise yang sedang berjalan.
    // Jika tidak, panggil fetchOrigin(), simpan di map, dan pastikan
    // map dibersihkan (cleanup) setelah promise resolve atau reject.
    
    return fetchOrigin();
}`,
		testCases: [
			{ name: 'Single call resolves correctly', input: 'single', expected: 'data-single' },
			{ name: '10 concurrent calls trigger fetchOrigin exactly once', input: 'concurrent', expected: 'fetchCount=1' },
			{ name: 'Cleanup map after resolve so next tick can re-fetch', input: 'subsequent', expected: 'cleanup=true' }
		]
	},
	{
		id: 'ch-token-bucket',
		title: 'Distributed Token Bucket Rate Limiter',
		company: 'Fintech Core Payment Gate',
		difficulty: 'Medium',
		track: 'security-resilience',
		description: `Implementasikan algoritma Token Bucket untuk rate limiting per-IP pada Cloudflare Workers edge.
Kapasitas bucket: 10 token. Refill rate: 2 token per detik.

Tugas Anda: Lengkapi fungsi \`allowRequest(ip: string, nowMs: number): { allowed: boolean, remainingTokens: number }\`.
Refill token secara matematis berdasarkan delta waktu sejak request terakhir: \`min(capacity, currentTokens + elapsedSec * refillRate)\`.
Jika token >= 1, kurangi 1 token dan return \`allowed: true\`. Jika tidak, return \`allowed: false\`.`,
		starterCode: `interface BucketState {
    tokens: number;
    lastRefillMs: number;
}

const buckets = new Map<string, BucketState>();
const CAPACITY = 10;
const REFILL_RATE_PER_SEC = 2;

export function allowRequest(ip: string, nowMs: number): { allowed: boolean; remainingTokens: number } {
    // TODO: Hitung refill token berdasarkan (nowMs - lastRefillMs) / 1000
    // Pastikan tidak melebihi CAPACITY.
    // Konsumsi 1 token bila tersedia.
    
    return { allowed: true, remainingTokens: 9 };
}`,
		testCases: [
			{ name: 'Burst allows up to 10 requests immediately', input: 'burst', expected: 'pass' },
			{ name: '11th immediate request is rejected (allowed: false)', input: 'over-limit', expected: 'pass' },
			{ name: 'Token refills properly after 1000ms delay', input: 'refill', expected: 'pass' }
		]
	},
	{
		id: 'ch-outbox-batch',
		title: 'Idempotent Event Ingest & De-duplication',
		company: 'Real-time Streaming Network',
		difficulty: 'Medium',
		track: 'cloud-computing',
		description: `Dalam jaringan event streaming terdistribusi, pengiriman pesan bersifat *at-least-once*, sehingga duplikasi event sering terjadi saat network retry.

Tugas Anda: Implementasikan \`processEvent(eventId: string, payload: any, processedLog: Set<string>): { duplicate: boolean, result: string }\`.
Jika \`eventId\` sudah ada di log, return \`{ duplicate: true, result: 'SKIPPED' }\` tanpa mutasi.
Jika baru, simpan ke log dan return \`{ duplicate: false, result: 'PROCESSED' }\`.`,
		starterCode: `export function processEvent(
    eventId: string,
    payload: any,
    processedLog: Set<string>
): { duplicate: boolean; result: string } {
    // TODO: Cek duplikasi via Set dan catat event baru
    return { duplicate: false, result: 'PROCESSED' };
}`,
		testCases: [
			{ name: 'First event is processed normally', input: 'evt-01', expected: 'PROCESSED' },
			{ name: 'Duplicate event ID is safely skipped', input: 'evt-01', expected: 'SKIPPED' },
			{ name: 'New distinct event ID is processed', input: 'evt-02', expected: 'PROCESSED' }
		]
	}
];

export async function GET({ platform, request }: { platform: any; request: Request }) {
	try {
		const db = getDB(platform);
		let submissions: any[] = [];

		if (db) {
			const { results } = await db
				.prepare('SELECT challenge_id, status, score, created_at FROM take_home_submissions ORDER BY created_at DESC')
				.all();
			submissions = results || [];
		}

		return jsonResponse({
			success: true,
			challenges: CHALLENGES,
			submissions
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
}
