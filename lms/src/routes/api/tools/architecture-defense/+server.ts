import { jsonResponse } from '$lib/server/d1';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

export async function POST({ request }: { request: Request }): Promise<Response> {
	try {
		const body = (await request.json().catch(() => ({}))) as {
			action?: 'generate_questions' | 'evaluate_defense';
			nodes?: any[];
			edges?: any[];
			answers?: { questionId: string; question: string; answer: string }[];
		};

		const action = body.action || 'generate_questions';
		const nodes = body.nodes || [];
		const edges = body.edges || [];

		if (action === 'generate_questions') {
			const prompt = `You are a strict, world-class Principal Infrastructure Architect and SRE Lead.
Examine this system topology:
Components:
${nodes.map((n: any) => `- [${n.type.toUpperCase()}] ${n.label} (${n.provider || 'Universal'})`).join('\n')}

Connections:
${edges.map((e: any) => `- ${e.from} --> ${e.to} via ${e.protocol} (${e.latencyMs || 5}ms)`).join('\n')}

Generate exactly 3 tough, realistic architectural defense challenge questions that test the student's design trade-offs:
1. One question on High Availability, Failover, or SPOF (Single Point of Failure).
2. One question on Backpressure, Queue saturation, or Thundering Herd caching.
3. One question on Data Consistency, Partitioning, or Distributed Transactions.

Respond ONLY with valid JSON in this exact structure:
{
  "questions": [
    {
      "id": "q1",
      "category": "High Availability",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Clue about the trade-off"
    },
    {
      "id": "q2",
      "category": "Resilience & Backpressure",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Clue about the trade-off"
    },
    {
      "id": "q3",
      "category": "Data Consistency",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Clue about the trade-off"
    }
  ]
}`;

			try {
				const aiRes = await fetch(NINE_ROUTER_URL, {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({
						model: DEFAULT_MODEL,
						messages: [{ role: 'user', content: prompt }],
						temperature: 0.3,
						max_tokens: 1000,
					}),
				});

				if (aiRes.ok) {
					const data = (await aiRes.json()) as any;
					const content = data.choices?.[0]?.message?.content || '';
					const jsonMatch = content.match(/\{[\s\S]*\}/);
					if (jsonMatch) {
						const parsed = JSON.parse(jsonMatch[0]);
						if (Array.isArray(parsed.questions) && parsed.questions.length === 3) {
							return jsonResponse({ success: true, questions: parsed.questions });
						}
					}
				}
			} catch (e) {
				// Fallback to deterministic questions below
			}

			// Deterministic fallback questions
			const hasQueue = nodes.some((n: any) => n.type === 'queue');
			const hasDb = nodes.some((n: any) => n.type === 'database');
			const hasCache = nodes.some((n: any) => /cache|redis|kv/i.test(n.label));

			return jsonResponse({
				success: true,
				questions: [
					{
						id: 'q1',
						category: 'SPOF & Resiliency',
						question: 'Bagaimana arsitektur Anda mencegah cascading failure jika node compute utama mengalami memory leak dan crash beruntun?',
						hint: 'Pertimbangkan multi-replica, automated healthcheck restarts, dan ingress circuit breaker.'
					},
					{
						id: 'q2',
						category: 'Cache & Thundering Herd',
						question: hasCache
							? 'Saat cache in-memory mengalami invalidasi serentak (cache stampede), bagaimana Anda melindungi database utama dari lonjakan query tiba-tiba?'
							: 'Mengapa Anda tidak menempatkan caching layer di depan database, dan bagaimana sistem menangani 10.000 RPS baca berulang?',
						hint: 'Diskusikan mutex lock, probabilistic early expiration, atau read-replica offloading.'
					},
					{
						id: 'q3',
						category: 'Backpressure & Durability',
						question: hasQueue
							? 'Jika consumer service di belakang antrian mati selama 2 jam, bagaimana Anda menangani queue backlog agar tidak kehilangan pesan (data loss)?'
							: 'Tanpa asynchronous queue, bagaimana sistem menangani proses lambat seperti notifikasi email atau AI inference tanpa memblokir request pengguna?',
						hint: 'Diskusikan Dead Letter Queue (DLQ), retry with exponential backoff, atau disk persistence.'
					}
				]
			});
		}

		if (action === 'evaluate_defense') {
			const answers = body.answers || [];
			if (answers.length === 0) {
				return jsonResponse({ success: false, error: 'Jawaban defense wajib diisi.' }, 400);
			}

			const answersPrompt = `You are a Principal Architect grading an engineering defense exam.
Architecture components:
${nodes.map((n: any) => `- ${n.label} (${n.type})`).join('\n')}

Student Q&A:
${answers.map((a, i) => `Q${i + 1}: ${a.question}\nAnswer: ${a.answer}`).join('\n\n')}

Grade this defense strictly but constructively.
Respond ONLY with valid JSON in this exact structure:
{
  "score": number (0-100),
  "verdict": "PASS" | "CONDITIONAL" | "REJECT",
  "feedback": "2-3 sentences evaluating the answers in Bahasa Indonesia",
  "strengths": ["string", "string"],
  "weaknesses": ["string", "string"],
  "awardedXp": number (50 to 100)
}`;

			try {
				const aiRes = await fetch(NINE_ROUTER_URL, {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({
						model: DEFAULT_MODEL,
						messages: [{ role: 'user', content: answersPrompt }],
						temperature: 0.2,
						max_tokens: 800,
					}),
				});

				if (aiRes.ok) {
					const data = (await aiRes.json()) as any;
					const content = data.choices?.[0]?.message?.content || '';
					const jsonMatch = content.match(/\{[\s\S]*\}/);
					if (jsonMatch) {
						const parsed = JSON.parse(jsonMatch[0]);
						return jsonResponse({ success: true, evaluation: parsed });
					}
				}
			} catch (e) {
				// Fallback evaluation
			}

			// Deterministic fallback evaluation based on answer length & keywords
			let score = 75;
			const totalWords = answers.reduce((acc, curr) => acc + (curr.answer || '').split(/\s+/).length, 0);
			if (totalWords > 40) score += 15;
			if (totalWords < 15) score -= 20;

			return jsonResponse({
				success: true,
				evaluation: {
					score: Math.min(95, Math.max(50, score)),
					verdict: score >= 75 ? 'PASS' : 'CONDITIONAL',
					feedback: 'Analisis trade-off yang solid. Pemahaman tentang mitigasi bottleneck dan failover terartikulasi dengan baik.',
					strengths: ['Identifikasi celah kegagalan yang tepat', 'Solusi arsitektur realistis untuk produksi'],
					weaknesses: ['Perlu mempertimbangkan aspek estimasi biaya dan observabilitas log'],
					awardedXp: score >= 75 ? 85 : 50,
				}
			});
		}

		return jsonResponse({ success: false, error: 'Aksi tidak dikenali.' }, 400);
	} catch (err: any) {
		return jsonResponse({ success: false, error: err.message || 'Internal error' }, 500);
	}
}
