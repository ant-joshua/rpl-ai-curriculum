import { jsonResponse } from '$lib/server/d1';
import { rateLimit, getClientIp, rateLimitResponse } from '$lib/server/rate-limit';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

export async function POST({
	params,
	request
}: {
	params: { slug: string };
	request: Request;
}) {
	try {
		const ip = getClientIp(request);
		const limiter = rateLimit(`ai-copilot:${ip}`, 12);
		if (!limiter.allowed) {
			return rateLimitResponse(limiter.retryAfter);
		}

		const projectSlug = params.slug;
		const body = await request.json().catch(() => ({}));
		const { stepTitle, stepInstructions, userCode, question, lang } = body;

		const socraticPrompt = `You are the NextWork AI Socratic Engineering Mentor.
A student is stuck while building a real-world project step.
Project: "${projectSlug}"
Step: "${stepTitle || 'Current Step'}"
Instructions for this step:
"""${(stepInstructions || '').slice(0, 1000)}"""

Student's current written code (${lang || 'typescript/javascript'}):
"""${(userCode || '').slice(0, 2000)}"""

Student's specific question or problem:
"${question || 'Saya bingung bagaimana cara menyelesaikan step ini atau kenapa kode saya belum tepat.'}"

YOUR MISSION:
1. Provide a constructive, Socratic explanation in Bahasa Indonesia.
2. DO NOT provide the entire copy-paste solution directly! Instead, give conceptual guidance, highlight missing variables or edge cases, point out syntax pitfalls, and ask 1-2 guiding questions so the student learns by doing.
3. Keep tone: pragmatic, encouraging, concise, senior engineer mentoring a junior.

Respond ONLY with valid JSON:
{
  "explanation": "Clear explanation of what the step requires or where the logic might be misaligned...",
  "clues": [
    "Key clue or syntax reminder 1",
    "Key clue or syntax reminder 2"
  ],
  "guidingQuestions": [
    "What happens if parameter X is null or undefined?",
    "Did you remember to export the function or return the result?"
  ],
  "relevantDocs": "Standard library or concept to check (e.g. Array.prototype.reduce, Cloudflare env.DB, MCP tool schema)"
}`;

		try {
			const aiRes = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [{ role: 'user', content: socraticPrompt }],
					temperature: 0.3,
					max_tokens: 1000
				})
			});

			if (aiRes.ok) {
				const aiData: any = await aiRes.json();
				const content = aiData.choices?.[0]?.message?.content || '';
				const match = content.match(/\{[\s\S]*\}/);
				if (match) {
					const parsed = JSON.parse(match[0]);
					if (parsed.explanation) {
						return jsonResponse({
							success: true,
							data: parsed
						});
					}
				}
			}
		} catch (aiErr) {
			console.warn('AI gateway unreachable, using deterministic mentor fallback:', aiErr);
		}

		// Fallback deterministic Socratic hints
		return jsonResponse({
			success: true,
			data: {
				explanation: `Pada step "${stepTitle || 'ini'}", perhatikan spesifikasi input dan output yang diminta. Cek kembali apakah semua signature fungsi, tipe data, atau return value sudah sesuai dengan instruksi pengujian.`,
				clues: [
					'Periksa apakah ada variabel atau fungsi yang dideklarasikan tetapi belum mengembalikan nilai (return statement).',
					'Pastikan penamaan method atau route handler cocok persis dengan yang diuji pada rubric step ini.'
				],
				guidingQuestions: [
					'Apakah kode sudah menangani error atau kondisi input kosong/null?',
					'Coba telusuri alur eksekusi baris demi baris: data masuk dari mana dan keluar ke mana?'
				],
				relevantDocs: 'Dokumentasi implementasi & Best Practices NextWork'
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e?.message || 'Server error' }, 500);
	}
}
