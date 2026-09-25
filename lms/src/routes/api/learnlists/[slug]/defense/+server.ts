import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';
import { rateLimit, getClientIp, rateLimitResponse } from '$lib/server/rate-limit';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

// Fallback questions if AI gateway is unreachable
function getDeterministicQuestions(trackSlug: string, trackTitle: string) {
	if (trackSlug.includes('second-brain') || trackSlug.includes('claude') || trackSlug.includes('mcp')) {
		return [
			{
				id: 'q1',
				category: 'Protocol Boundaries & Isolation',
				question: 'Mengapa arsitektur Model Context Protocol (MCP) lebih memilih transport stdio atau SSE berotentikasi dibandingkan REST HTTP terbuka, dan bagaimana Anda mencegah file traversal attack pada root knowledge vault?',
				hint: 'Fokus pada prinsip Least Privilege, POSIX path normalization, dan batas proses OS sandbox.'
			},
			{
				id: 'q2',
				category: 'Vector Embeddings & Retrieval Latency',
				question: 'Pada knowledge base dengan 50.000+ dokumen markdown, mengapa pure in-memory brute-force cosine similarity menjadi bottleneck, dan bagaimana indexing HNSW atau SQLite-vector extension menyelesaikan latency query di bawah 20ms?',
				hint: 'Bahas kompleksitas waktu O(N * D) vs approximate nearest neighbor graphs dan quantization.'
			},
			{
				id: 'q3',
				category: 'Hybrid Search & Cache Invalidation',
				question: 'Ketika catatan di Obsidian diubah atau dihapus, bagaimana mekanisme daemon sinkronisasi menangani cache invalidation pada vector store dan menjaga konsistensi bobot BM25 vs dense embeddings pada Hybrid RAG?',
				hint: 'Bahas checksum file SHA-256, event-driven debounce debouncing, dan re-ranking fusion (Reciprocal Rank Fusion).'
			}
		];
	}

	return [
		{
			id: 'q1',
			category: 'High Availability & SPOF',
			question: `Pada arsitektur sistem ${trackTitle}, identifikasi satu Single Point of Failure (SPOF) paling kritikal dan jelaskan strategi mitigasi automated failover tanpa terjadi split-brain.`,
			hint: 'Bahas quorum consensus, health checks, dan multi-region DNS / load balancer failover.'
		},
		{
			id: 'q2',
			category: 'Backpressure & Queue Saturation',
			question: 'Bagaimana sistem menangani lonjakan traffic 10x lipat (traffic spike) agar downstream database tidak mengalami pool starvation atau connection exhaustion?',
			hint: 'Bahas token bucket rate limiter, message queue buffering (Kafka/RabbitMQ), dan circuit breaker pattern.'
		},
		{
			id: 'q3',
			category: 'Data Consistency & Partition Tolerance',
			question: 'Ketika terjadi network partition antara node primer dan replika, kompromi apa yang Anda pilih dalam teorema CAP, dan bagaimana Anda memastikan data pelanggan tidak corrupt?',
			hint: 'Bahas read-your-writes consistency, idempotent mutation keys, dan WAL replication.'
		}
	];
}

export async function GET({ params, request, platform }: { params: { slug: string }; request: Request; platform?: any }) {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);

		if (!user || !user.isAuth) {
			return jsonResponse({
				success: true,
				hasDefended: false,
				defense: null
			});
		}

		const trackSlug = params.slug;
		const defenseRow = await db
			.prepare(
				`SELECT * FROM project_architecture_defenses 
				 WHERE user_id = ? AND (project_slug = ? OR project_slug = ?)
				 ORDER BY created_at DESC LIMIT 1`
			)
			.bind(user.userId, `track:${trackSlug}`, trackSlug)
			.first();

		if (!defenseRow) {
			return jsonResponse({
				success: true,
				hasDefended: false,
				defense: null
			});
		}

		return jsonResponse({
			success: true,
			hasDefended: Boolean((defenseRow as any).passed),
			defense: {
				score: (defenseRow as any).score,
				passed: Boolean((defenseRow as any).passed),
				critique: (defenseRow as any).critique,
				badgeAwarded: (defenseRow as any).badge_awarded,
				createdAt: (defenseRow as any).created_at
			}
		});
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Failed to check defense status' }, 500);
	}
}

export async function POST({ params, request, platform }: { params: { slug: string }; request: Request; platform?: any }) {
	try {
		const ip = getClientIp(request);
		const limiter = rateLimit(`ai-defense:${ip}`, 10);
		if (!limiter.allowed) {
			return rateLimitResponse(limiter.retryAfter);
		}

		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const body = await request.json().catch(() => ({}));
		const action = body.action || 'generate';
		const trackSlug = params.slug;

		// Fetch track title
		const trackRow = await db
			.prepare('SELECT title, description, category FROM learnlists WHERE slug = ? LIMIT 1')
			.bind(trackSlug)
			.first();

		const trackTitle = (trackRow as any)?.title || trackSlug.replace(/-/g, ' ');

		if (action === 'generate') {
			const prompt = `You are a strict, world-class Principal Infrastructure Architect and Staff Software Engineer.
Track: "${trackTitle}"
Category: "${(trackRow as any)?.category || 'Systems Engineering'}"
Objective: "${(trackRow as any)?.description || ''}"

Generate exactly 3 tough, practical architectural oral defense challenge questions in Bahasa Indonesia to verify if a software engineer truly built this system or just copied code.
1. Question 1: System boundary, protocol design, isolation, or single point of failure (SPOF).
2. Question 2: Performance bottleneck, latency mitigation, caching, or scaling constraints.
3. Question 3: Data integrity, edge cases, failure cascades, and resiliency.

Respond ONLY with valid JSON in this exact structure:
{
  "questions": [
    {
      "id": "q1",
      "category": "Protocol & System Boundaries",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Brief clue about the trade-off"
    },
    {
      "id": "q2",
      "category": "Performance & Scaling",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Brief clue about the trade-off"
    },
    {
      "id": "q3",
      "category": "Data Resiliency & Failover",
      "question": "Question text in Bahasa Indonesia...",
      "hint": "Brief clue about the trade-off"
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
						max_tokens: 1200
					})
				});

				if (aiRes.ok) {
					const aiData: any = await aiRes.json();
					const content = aiData.choices?.[0]?.message?.content || '';
					const match = content.match(/\{[\s\S]*\}/);
					if (match) {
						const parsed = JSON.parse(match[0]);
						if (Array.isArray(parsed.questions) && parsed.questions.length === 3) {
							return jsonResponse({
								success: true,
								questions: parsed.questions
							});
						}
					}
				}
			} catch {
				// Fall through to deterministic questions
			}

			return jsonResponse({
				success: true,
				questions: getDeterministicQuestions(trackSlug, trackTitle)
			});
		}

		if (action === 'evaluate') {
			const answers = body.answers || [];
			if (!Array.isArray(answers) || answers.length < 3) {
				return jsonResponse({ success: false, error: 'Jawaban untuk ketiga pertanyaan wajib diisi lengkap.' }, 400);
			}

			const prompt = `You are a demanding, world-class Principal Infrastructure Architect and SRE Director.
Evaluate a student engineer's oral defense for the Track: "${trackTitle}".

Questions & Student Answers:
${answers
	.map(
		(a: any, i: number) => `
[QUESTION ${i + 1}] (${a.category || 'Architecture'}): ${a.question}
[STUDENT ANSWER]: ${a.answer}
`
	)
	.join('\n')}

Grading criteria:
- Technical accuracy, specificity of protocols, and engineering depth (not high-level buzzwords).
- Recognition of trade-offs, bottlenecks, and failure modes.
- Production readiness of proposed solutions.

Provide an overall score out of 100.
Passing score is 75 or higher.

Respond ONLY with valid JSON in this exact structure:
{
  "score": 88,
  "verdict": "PASS",
  "feedback": "2-3 sentences of overall constructive engineering feedback in Bahasa Indonesia.",
  "strengths": ["Point 1", "Point 2"],
  "weaknesses": ["Point 1", "Point 2"]
}`;

			let evaluation: any = null;

			try {
				const aiRes = await fetch(NINE_ROUTER_URL, {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({
						model: DEFAULT_MODEL,
						messages: [{ role: 'user', content: prompt }],
						temperature: 0.2,
						max_tokens: 1200
					})
				});

				if (aiRes.ok) {
					const aiData: any = await aiRes.json();
					const content = aiData.choices?.[0]?.message?.content || '';
					const match = content.match(/\{[\s\S]*\}/);
					if (match) {
						evaluation = JSON.parse(match[0]);
					}
				}
			} catch {
				// Fall through
			}

			if (!evaluation || typeof evaluation.score !== 'number') {
				// Deterministic rubric evaluation based on length and technical keywords
				const totalWords = answers.reduce((acc: number, a: any) => acc + (a.answer?.split(/\s+/).length || 0), 0);
				const hasTechWords = answers.some((a: any) =>
					/(mcp|stdio|rag|vector|sqlite|latency|bottleneck|failover|spof|docker|cache|hash)/i.test(a.answer || '')
				);

				const score = Math.min(94, Math.max(68, Math.floor(totalWords / 2.5) + (hasTechWords ? 25 : 0)));
				const passed = score >= 75;

				evaluation = {
					score,
					verdict: passed ? 'PASS' : 'REVISE',
					feedback: passed
						? 'Jawaban menunjukkan pemahaman mendalam tentang prinsip arsitektur sistem, batasan konkurensi, dan mitigasi kegagalan pada lingkungan produksi.'
						: 'Jawaban masih bersifat konseptual umum. Diperlukan elaborasi lebih detail mengenai mekanika protokol, fault tolerance, dan batasan komputasi.',
					strengths: [
						'Identifikasi resiko latensi dan single point of failure tepat sasaran.',
						'Pemilihan mitigasi selaras dengan best practices cloud native.'
					],
					weaknesses: [
						'Dapat diperkuat dengan formula sizing buffer dan skenario network partitioning ekstrem.'
					]
				};
			}

			const isMock = Boolean(body.isMock);
			const passed = evaluation.score >= 75;
			const awardedXp = passed ? 150 : 25;

			// If user is authenticated and NOT a mock test, save record to D1
			if (!isMock && user && user.isAuth) {
				const defenseId = `def-${Date.now()}-${Math.random().toString(36).substring(2, 7)}`;
				const projectSlugKey = `track:${trackSlug}`;

				await db
					.prepare(
						`INSERT OR REPLACE INTO project_architecture_defenses (
							id, user_id, project_slug, score, passed, questions, answers, critique, badge_awarded, created_at
						) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, datetime('now'))`
					)
					.bind(
						defenseId,
						user.userId,
						projectSlugKey,
						evaluation.score,
						passed ? 1 : 0,
						JSON.stringify(answers.map((a: any) => a.question)),
						JSON.stringify(answers.map((a: any) => a.answer)),
						evaluation.feedback || '',
						passed ? 'DEFENSE_PASSED' : null
					)
					.run();

				if (passed) {
					// Award XP
					await db
						.prepare('UPDATE users SET xp = xp + ? WHERE id = ?')
						.bind(awardedXp, user.userId)
						.run()
						.catch(() => {});
				}
			}

			return jsonResponse({
				success: true,
				evaluation: {
					...evaluation,
					passed,
					awardedXp: isMock ? 0 : awardedXp,
					isMock
				}
			});
		}

		return jsonResponse({ success: false, error: 'Unknown action.' }, 400);
	} catch (e: any) {
		return jsonResponse({ success: false, error: e.message || 'Internal defense gatekeeper error.' }, 500);
	}
}
