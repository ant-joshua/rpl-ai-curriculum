import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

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
		const now = new Date().toISOString();

		const body = (await request.json()) as {
			stepId: number | string;
			verificationType?: 'code' | 'text' | 'link' | 'screenshot';
			proofText?: string;
			proofUrl?: string;
			code?: string;
		};

		const { stepId, verificationType = 'code', proofText, proofUrl, code } = body;

		if (stepId === undefined || stepId === null) {
			return jsonResponse({ success: false, message: 'stepId is required' }, 400);
		}

		// Find project (first check custom_projects, then projects.json)
		let project: any = null;
		const customProj = await db
			.prepare('SELECT * FROM custom_projects WHERE slug = ?')
			.bind(params.slug)
			.first<any>();

		if (customProj) {
			project = {
				slug: customProj.slug,
				title: customProj.title,
				steps: JSON.parse(customProj.steps || '[]'),
			};
		} else {
			const baseUrl = new URL(request.url).origin;
			try {
				const projRes = await fetch(`${baseUrl}/content/projects.json`);
				if (projRes.ok) {
					const staticList = (await projRes.json()) as any[];
					project = staticList.find((p: any) => p.slug === params.slug);
				}
			} catch (e) {
				console.error('Error fetching static projects:', e);
			}
		}

		if (!project) {
			return jsonResponse({ success: false, message: 'Project not found' }, 404);
		}

		const stepNum = Number(stepId);
		const step = project.steps.find((s: any) => Number(s.id) === stepNum);
		if (!step) {
			return jsonResponse({ success: false, message: 'Step not found' }, 404);
		}

		let passed = false;
		let message = '';
		let checks: Array<{ element: string; found: boolean }> = [];

		// Validation according to type
		if (verificationType === 'text') {
			if (!proofText || proofText.trim().length < 25) {
				return jsonResponse({
					success: false,
					passed: false,
					message: 'Refleksi/penjelasan teknis minimal 25 karakter.',
				}, 400);
			}
			passed = true;
			message = '✅ Refleksi teknis terverifikasi!';
		} else if (verificationType === 'link') {
			if (!proofUrl || !/^https?:\/\//i.test(proofUrl.trim())) {
				return jsonResponse({
					success: false,
					passed: false,
					message: 'Tautan bukti harus berupa URL valid (https://...).',
				}, 400);
			}
			passed = true;
			message = '✅ Tautan bukti repo/deploy terverifikasi!';
		} else if (verificationType === 'screenshot') {
			if (!proofUrl || proofUrl.trim().length < 5) {
				return jsonResponse({
					success: false,
					passed: false,
					message: 'Screenshot bukti harus dilampirkan.',
				}, 400);
			}
			passed = true;
			message = '✅ Bukti screenshot terverifikasi!';
		} else {
			// Code verification
			const testCode = code || proofText || '';
			if (!testCode.trim()) {
				return jsonResponse({
					success: false,
					passed: false,
					message: 'Kode atau bukti implementasi tidak boleh kosong.',
				}, 400);
			}

			const expected = step.expectedElements || [];
			if (expected.length === 0) {
				passed = true;
				message = '✅ Step selesai dan terverifikasi!';
			} else {
				checks = expected.map((el: string) => ({
					element: el,
					found: testCode.toLowerCase().includes(el.toLowerCase()),
				}));
				passed = checks.every((c) => c.found);
				const foundCount = checks.filter((c) => c.found).length;
				if (passed) {
					message = '✅ Semua kriteria step terpenuhi!';
				} else {
					const missing = checks.filter((c) => !c.found).map((c) => c.element);
					message = `❌ Elemen yang belum ada: ${missing.join(', ')} (${foundCount}/${checks.length} lulus).`;
				}
			}
		}

		if (!passed) {
			return jsonResponse({ success: true, passed: false, checks, message });
		}

		// Store verification in D1
		const verifId = `verif_${user.userId}_${params.slug}_${stepNum}`;
		await db
			.prepare(
				`INSERT INTO project_verifications (id, user_id, project_slug, step_id, verification_type, proof_text, proof_url, status, feedback, xp_awarded, created_at)
				 VALUES (?, ?, ?, ?, ?, ?, ?, 'verified', ?, 50, ?)
				 ON CONFLICT(user_id, project_slug, step_id) DO UPDATE SET
				   verification_type = excluded.verification_type,
				   proof_text = excluded.proof_text,
				   proof_url = excluded.proof_url,
				   status = 'verified',
				   feedback = excluded.feedback,
				   created_at = excluded.created_at`
			)
			.bind(
				verifId,
				user.userId,
				params.slug,
				String(stepNum),
				verificationType,
				proofText || code || null,
				proofUrl || null,
				message,
				now
			)
			.run();

		// Update project_progress
		const prog = await db
			.prepare('SELECT * FROM project_progress WHERE user_id = ? AND project_slug = ?')
			.bind(user.userId, params.slug)
			.first<any>();

		let completedSteps: number[] = prog ? JSON.parse(prog.completed_steps || '[]') : [];
		if (!completedSteps.includes(stepNum)) {
			completedSteps.push(stepNum);
		}

		const totalSteps = project.steps.length;
		const isLastStep = completedSteps.length >= totalSteps;
		const nextStep = isLastStep ? totalSteps : stepNum + 1;

		if (prog) {
			await db
				.prepare(
					`UPDATE project_progress
					 SET current_step = ?, completed_steps = ?, completed_at = ?
					 WHERE user_id = ? AND project_slug = ?`
				)
				.bind(nextStep, JSON.stringify(completedSteps), isLastStep ? now : null, user.userId, params.slug)
				.run();
		} else {
			await db
				.prepare(
					`INSERT INTO project_progress (id, user_id, project_slug, current_step, completed_steps, started_at, completed_at)
					 VALUES (?, ?, ?, ?, ?, ?, ?)`
				)
				.bind(
					`prog_${user.userId}_${params.slug}`,
					user.userId,
					params.slug,
					nextStep,
					JSON.stringify(completedSteps),
					now,
					isLastStep ? now : null
				)
				.run();
		}

		// Award 50 XP
		try {
			const existingXp = await db
				.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
				.bind(user.userId)
				.first<{ xp: number }>();

			if (existingXp) {
				await db
					.prepare('UPDATE user_xp SET xp = xp + 50, updated_at = ? WHERE user_id = ?')
					.bind(now, user.userId)
					.run();
			} else {
				await db
					.prepare('INSERT INTO user_xp (id, user_id, xp, level, updated_at) VALUES (?, ?, 50, 1, ?)')
					.bind(`xp_${user.userId}`, user.userId, now)
					.run();
			}
		} catch (xpErr) {
			console.error('Failed to update XP:', xpErr);
		}

		return jsonResponse({
			success: true,
			passed: true,
			message,
			data: {
				stepId: stepNum,
				nextStep: isLastStep ? null : nextStep,
				completedSteps,
				isCompleted: isLastStep,
				xpAwarded: 50,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
