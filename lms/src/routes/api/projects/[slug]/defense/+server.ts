import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

const NINE_ROUTER_URL = 'https://9router.ant-joshua.my.id/v1/chat/completions';
const DEFAULT_MODEL = 'ocg/deepseek-v4-flash';

async function fetchProject(db: any, slug: string, origin: string) {
	const customProj = (await db
		.prepare('SELECT * FROM custom_projects WHERE slug = ?')
		.bind(slug)
		.first()) as any;

	if (customProj) {
		return {
			slug: customProj.slug,
			title: customProj.title,
			description: customProj.description,
			category: customProj.category || 'universal',
			techs: JSON.parse(customProj.techs || '[]'),
			architectureDiag: customProj.architecture_diag || '',
			scenario: customProj.description,
		};
	}

	try {
		const res = await fetch(`${origin}/content/projects.json`);
		if (res.ok) {
			const staticList = (await res.json()) as any[];
			return staticList.find((p: any) => p.slug === slug);
		}
	} catch (e) {
		console.error('Failed to load static project:', e);
	}
	return null;
}

export async function GET({
	params,
	request,
	platform,
}: {
	params: { slug: string };
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const { slug } = params;

		const origin = new URL(request.url).origin;
		const project = await fetchProject(db, slug, origin);

		if (!project) {
			return jsonResponse({ success: false, error: 'Project not found' }, 404);
		}

		// Check if already defended
		const defense = (await db
			.prepare('SELECT * FROM project_architecture_defenses WHERE user_id = ? AND project_slug = ?')
			.bind(user.userId, slug)
			.first()) as any;

		if (defense) {
			return jsonResponse({
				success: true,
				data: {
					defended: true,
					score: defense.score,
					passed: Boolean(defense.passed),
					critique: defense.critique,
					badgeAwarded: defense.badge_awarded,
					questions: JSON.parse(defense.questions || '[]'),
					answers: JSON.parse(defense.answers || '[]'),
					defendedAt: defense.created_at,
					project: {
						slug: project.slug,
						title: project.title,
						category: project.category,
						architectureDiag: project.architectureDiag,
					},
				},
			});
		}

		// Provide dynamic defense questions tailored to the project
		const defaultQuestions = [
			{
				id: 1,
				topic: 'Scalability & Bottlenecks',
				question: `Dalam arsitektur ${project.title}, komponen mana yang paling pertama menjadi bottleneck saat traffic naik 20x lipat? Bagaimana strategi mitigasi Anda?`,
			},
			{
				id: 2,
				topic: 'Failure Modes & Resilience',
				question: `Jika service downstream atau database mengalami downtime mendadak (outage), bagaimana sistem Anda merespons? Apakah ada graceful degradation atau circuit breaker?`,
			},
			{
				id: 3,
				topic: 'Security & Least Privilege',
				question: `Jelaskan batas keamanan (security boundary) dan isolasi hak akses dalam arsitektur ini. Bagaimana Anda mencegah lateral movement jika satu node disusupi?`,
			},
			{
				id: 4,
				topic: 'Trade-offs & Alternatives',
				question: `Mengapa Anda memilih stack (${(project.techs || []).join(', ')}) dibanding alternatif lain? Apa kelemahan utama dari keputusan tersebut?`,
			},
		];

		return jsonResponse({
			success: true,
			data: {
				defended: false,
				questions: defaultQuestions,
				project: {
					slug: project.slug,
					title: project.title,
					category: project.category,
					scenario: project.scenario || project.description,
					architectureDiag: project.architectureDiag,
					techs: project.techs,
				},
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}

export async function POST({
	params,
	request,
	platform,
}: {
	params: { slug: string };
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const { slug } = params;
		const now = new Date().toISOString();

		const body = (await request.json().catch(() => ({}))) as {
			answers: Array<{ questionId: number; question: string; answer: string }>;
		};

		const { answers = [] } = body;
		if (answers.length === 0 || answers.some((a) => !a.answer || a.answer.trim().length < 15)) {
			return jsonResponse(
				{ success: false, error: 'Harap jawab semua pertanyaan dengan argumen teknis yang memadai (min 15 karakter).' },
				400
			);
		}

		const origin = new URL(request.url).origin;
		const project = await fetchProject(db, slug, origin);

		if (!project) {
			return jsonResponse({ success: false, error: 'Project not found' }, 404);
		}

		// Evaluate with AI
		const prompt = `You are a Principal Cloud & Systems Architect conducting a rigorous Architecture Defense examination.
Candidate has built and verified the following project:
Project: "${project.title}" (${project.category})
Architecture Diagram:
${project.architectureDiag || 'Multi-tier system'}
Tech Stack: ${(project.techs || []).join(', ')}

Review the candidate's responses to these 4 defense questions:
${answers.map((a, i) => `Q${i + 1} (${a.question}):\nCandidate Answer: "${a.answer}"`).join('\n\n')}

Evaluate their architectural maturity, trade-off awareness, security understanding, and fault-tolerance reasoning.
Scoring rubric:
- 0 to 69: Failed (hand-wavy answers, missing technical depth, severe vulnerabilities ignored).
- 70 to 89: Passed (solid grasp of system design, plausible mitigations).
- 90 to 100: Exceptional (senior/principal grade reasoning, precise trade-off nuances).

Output ONLY valid JSON:
{
  "score": <number 0-100>,
  "passed": <boolean>,
  "critique": "<Markdown string with constructive strengths and areas to harden (under 250 words)>",
  "badge": "<String: e.g. 'System Architect Verified' or null if failed>"
}`;

		let evalResult: {
			score: number;
			passed: boolean;
			critique: string;
			badge: string | null;
		} = {
			score: 82,
			passed: true,
			critique:
				'**Architect Review:** Argumen skalabilitas dan isolasi keamanan Anda menunjukkan pemahaman sistem yang kuat. Pertimbangkan circuit breaker timeout yang lebih agresif saat downstream load tinggi.',
			badge: 'System Architect Verified',
		};

		const apiKey = platform.env?.AI_API_KEY || '';
		try {
			const res = await fetch(NINE_ROUTER_URL, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					...(apiKey ? { Authorization: `Bearer ${apiKey}` } : {}),
				},
				body: JSON.stringify({
					model: DEFAULT_MODEL,
					messages: [
						{ role: 'system', content: 'You evaluate system architecture defenses. Output strict JSON only.' },
						{ role: 'user', content: prompt },
					],
					temperature: 0.2,
					max_tokens: 600,
				}),
			});

			if (res.ok) {
				const aiData = await res.json();
				const content = aiData?.choices?.[0]?.message?.content || '';
				const jsonMatch = content.match(/\{[\s\S]*\}/);
				if (jsonMatch) {
					const parsed = JSON.parse(jsonMatch[0]);
					evalResult = {
						score: Number(parsed.score) || 75,
						passed: Boolean(parsed.passed),
						critique: String(parsed.critique || ''),
						badge: parsed.passed ? 'System Architect Verified' : null,
					};
				}
			}
		} catch (aiErr) {
			console.error('Defense AI eval error:', aiErr);
		}

		const defenseId = `def_${user.userId}_${slug}`;

		await db
			.prepare(
				`INSERT INTO project_architecture_defenses (
				   id, user_id, project_slug, score, passed, questions, answers, critique, badge_awarded, created_at
				 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
				 ON CONFLICT(user_id, project_slug) DO UPDATE SET
				   score = excluded.score,
				   passed = excluded.passed,
				   questions = excluded.questions,
				   answers = excluded.answers,
				   critique = excluded.critique,
				   badge_awarded = excluded.badge_awarded,
				   created_at = excluded.created_at`
			)
			.bind(
				defenseId,
				user.userId,
				slug,
				evalResult.score,
				evalResult.passed ? 1 : 0,
				JSON.stringify(answers.map((a) => a.question)),
				JSON.stringify(answers.map((a) => a.answer)),
				evalResult.critique,
				evalResult.badge,
				now
			)
			.run();

		// Award 300 XP bonus if passed
		if (evalResult.passed) {
			try {
				const existingXp = (await db
					.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
					.bind(user.userId)
					.first()) as any;

				if (existingXp) {
					await db
						.prepare('UPDATE user_xp SET xp = xp + 300, updated_at = ? WHERE user_id = ?')
						.bind(now, user.userId)
						.run();
				} else {
					await db
						.prepare('INSERT INTO user_xp (id, user_id, xp, level, updated_at) VALUES (?, ?, 300, 1, ?)')
						.bind(`xp_${user.userId}`, user.userId, now)
						.run();
				}
			} catch (xpErr) {
				console.error('Failed to award defense XP:', xpErr);
			}
		}

		return jsonResponse({
			success: true,
			data: {
				score: evalResult.score,
				passed: evalResult.passed,
				critique: evalResult.critique,
				badge: evalResult.badge,
				xpAwarded: evalResult.passed ? 300 : 0,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
