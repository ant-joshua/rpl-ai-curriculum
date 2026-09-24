import { jsonResponse } from '$lib/server/d1';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

interface Issue {
	severity: 'CRITICAL' | 'WARNING' | 'INFO';
	rule: string;
	message: string;
	recommendation: string;
}

export const POST = async ({ request }: any) => {
	try {
		const { schemaSql, querySql } = await request.json();

		if (!querySql?.trim()) {
			return jsonResponse({ success: false, error: 'Query SQL wajib diisi' }, 400);
		}

		const issues: Issue[] = [];
		const qLower = querySql.toLowerCase();

		// Rule 1: SELECT *
		if (/\bselect\s+\*/i.test(querySql)) {
			issues.push({
				severity: 'WARNING',
				rule: 'Avoid SELECT *',
				message: 'Query membaca seluruh kolom tabel termasuk kolom teks/BLOB besar, membebani I/O dan memory.',
				recommendation: 'Sebutkan kolom spesifik yang dibutuhkan (misal: SELECT id, name, created_at).',
			});
		}

		// Rule 2: Leading wildcard in LIKE
		if (/like\s+['"]%.*?['"]/i.test(querySql)) {
			issues.push({
				severity: 'CRITICAL',
				rule: 'Full Table Scan (Leading Wildcard LIKE)',
				message: 'Penggunaan `%` di awal string LIKE mencegah database memanfaatkan B-Tree index, memicu full table scan O(N).',
				recommendation: 'Gunakan prefix search `abc%` atau manfaatkan SQLite FTS5 (Full Text Search) virtual table.',
			});
		}

		// Rule 3: Missing LIMIT on large query
		if (!/\blimit\b/i.test(querySql) && /\bfrom\b/i.test(querySql)) {
			issues.push({
				severity: 'WARNING',
				rule: 'Unbounded Query Result',
				message: 'Query tidak memiliki klausa LIMIT. Berpotensi mengembalikan ratusan ribu baris ke memory aplikasi.',
				recommendation: 'Tambahkan klausa `LIMIT 50` atau implementasikan pagination menggunakan keyset pagination (WHERE id > ? LIMIT ?).',
			});
		}

		// Rule 4: Implicit Cross Join / Cartesian product
		if (/from\s+\w+\s*,\s*\w+/i.test(querySql)) {
			issues.push({
				severity: 'CRITICAL',
				rule: 'Implicit Cartesian Join',
				message: 'Join tabel menggunakan pemisah koma tanpa klausa ON yang eksplisit rawan menghasilkan Cartesian product.',
				recommendation: 'Gunakan sintaks eksplisit `INNER JOIN ... ON ...`.',
			});
		}

		// Rule 5: Non-SARGable WHERE clause (e.g. UPPER(name) = 'FOO' or strftime('%Y', created_at) = '2026')
		if (/\b(upper|lower|strftime|date|substr)\s*\([a-z0-9_.]+\)\s*=/i.test(querySql)) {
			issues.push({
				severity: 'WARNING',
				rule: 'Non-SARGable Expression in WHERE',
				message: 'Fungsi yang membungkus kolom dalam klausa WHERE menyebabkan index kolom tersebut tidak dapat dipakai secara langsung.',
				recommendation: 'Gunakan generated column atau functional index (misal: CREATE INDEX idx_users_lower_email ON users(lower(email))).',
			});
		}

		// AI Optimization & Indexing Advisor
		let optimizedQuery = querySql;
		let recommendedIndexes: string[] = [];
		let explainSummary = 'Query berpotensi memicu SCAN TABLE jika tidak didukung composite index yang tepat.';
		let performanceGainEst = '30% - 60% P99 latency reduction';

		try {
			const prompt = `Sebagai Database Administrator & SQL Performance Tuning Expert, evaluasi skema dan query berikut:

Skema Tabel:
${schemaSql || '(Tidak diberikan, asumsikan struktur standar)'}

Query SQL Pengguna:
${querySql}

Berikan:
1. Rekomendasi query SQL yang sudah dioptimasi.
2. DDL Index yang disarankan (misal: CREATE INDEX ...).
3. Ringkasan EXPLAIN / analisis eksekusi.
4. Estimasi persentase peningkatan performa.

Jawab dengan format JSON persis:
{
  "optimizedQuery": "SELECT ...",
  "recommendedIndexes": ["CREATE INDEX idx_... ON ... (...)"],
  "explainSummary": "Penjelasan eksekusi...",
  "performanceGainEst": "4x - 10x lebih cepat (P99 < 5ms)"
}`;

			const aiRes = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					Authorization: 'Bearer [REDACTED]',
				},
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [{ role: 'user', content: prompt }],
					temperature: 0.1,
					max_tokens: 750,
				}),
			});

			if (aiRes.ok) {
				const aiData = (await aiRes.json()) as any;
				const rawContent = aiData.choices?.[0]?.message?.content || '';
				const jsonMatch = rawContent.match(/\{[\s\S]*\}/);
				if (jsonMatch) {
					const parsed = JSON.parse(jsonMatch[0]);
					if (parsed.optimizedQuery) optimizedQuery = parsed.optimizedQuery;
					if (Array.isArray(parsed.recommendedIndexes)) recommendedIndexes = parsed.recommendedIndexes;
					if (parsed.explainSummary) explainSummary = parsed.explainSummary;
					if (parsed.performanceGainEst) performanceGainEst = parsed.performanceGainEst;
				}
			}
		} catch (e) {
			// Fallback recommendations if AI unreachable
			if (issues.length > 0) {
				recommendedIndexes = ['CREATE INDEX IF NOT EXISTS idx_perf ON table_name (column_name DESC);'];
			}
		}

		return jsonResponse({
			success: true,
			issues,
			optimizedQuery,
			recommendedIndexes,
			explainSummary,
			performanceGainEst,
		});
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message }, 500);
	}
};
