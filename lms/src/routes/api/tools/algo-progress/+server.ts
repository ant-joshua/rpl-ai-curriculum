import type { RequestHandler } from './$types';
import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export const GET: RequestHandler = async ({ request, platform }) => {
	if (!platform?.env?.DB) {
		return jsonResponse({ error: 'DB not available' }, 503);
	}

	const user = await getProjectUser(request, platform);
	const db = getDB(platform);

	try {
		const progressResults = await db
			.prepare('SELECT problem_slug, status, best_runtime_ms, solved_at, updated_at FROM algo_progress WHERE user_id = ?')
			.bind(user.userId)
			.all();

		const recentSubmissions = await db
			.prepare('SELECT id, problem_slug, language, status, runtime_ms, tests_passed, total_tests, created_at FROM algo_submissions WHERE user_id = ? ORDER BY created_at DESC LIMIT 15')
			.bind(user.userId)
			.all();

		const solvedSlugs = ((progressResults.results as any[]) || [])
			.filter((p) => p.status === 'SOLVED')
			.map((p) => p.problem_slug);

		return jsonResponse({
			userId: user.userId,
			userName: user.userName,
			isAuth: user.isAuth,
			solvedSlugs,
			progress: progressResults.results || [],
			recentSubmissions: recentSubmissions.results || [],
		});
	} catch (err: any) {
		return jsonResponse({ error: err.message || 'Database query error' }, 500);
	}
};

export const POST: RequestHandler = async ({ request, platform }) => {
	if (!platform?.env?.DB) {
		return jsonResponse({ error: 'DB not available' }, 503);
	}

	const user = await getProjectUser(request, platform);
	const db = getDB(platform);

	try {
		const body = await request.json().catch(() => ({}));
		const {
			problem_slug,
			language = 'javascript',
			code = '',
			status = 'FAILED', // 'PASSED' | 'FAILED' | 'ERROR'
			runtime_ms = 0,
			tests_passed = 0,
			total_tests = 0,
		} = body;

		if (!problem_slug) {
			return jsonResponse({ error: 'problem_slug is required' }, 400);
		}

		const submissionId = `sub_${Date.now()}_${Math.random().toString(36).slice(2, 7)}`;
		const nowIso = new Date().toISOString();

		// Record submission
		await db
			.prepare(
				`INSERT INTO algo_submissions (id, user_id, problem_slug, language, code, status, runtime_ms, tests_passed, total_tests, created_at)
				 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
			)
			.bind(
				submissionId,
				user.userId,
				problem_slug,
				language,
				code,
				status,
				runtime_ms,
				tests_passed,
				total_tests,
				nowIso
			)
			.run();

		// Update or insert algo_progress
		const existingProg: any = await db
			.prepare('SELECT id, status, best_runtime_ms FROM algo_progress WHERE user_id = ? AND problem_slug = ?')
			.bind(user.userId, problem_slug)
			.first();

		let currentStatus = existingProg?.status || (status === 'PASSED' ? 'SOLVED' : 'ATTEMPTED');
		if (status === 'PASSED') {
			currentStatus = 'SOLVED';
		}

		let bestRuntime = runtime_ms;
		if (existingProg?.best_runtime_ms && existingProg.best_runtime_ms > 0) {
			bestRuntime = status === 'PASSED' ? Math.min(existingProg.best_runtime_ms, runtime_ms) : existingProg.best_runtime_ms;
		}

		const progId = `${user.userId}_${problem_slug}`;
		await db
			.prepare(
				`INSERT INTO algo_progress (id, user_id, problem_slug, status, best_runtime_ms, solved_at, updated_at)
				 VALUES (?, ?, ?, ?, ?, ?, ?)
				 ON CONFLICT(user_id, problem_slug) DO UPDATE SET
				 status = excluded.status,
				 best_runtime_ms = excluded.best_runtime_ms,
				 solved_at = CASE WHEN excluded.status = 'SOLVED' AND algo_progress.solved_at IS NULL THEN excluded.solved_at ELSE algo_progress.solved_at END,
				 updated_at = excluded.updated_at`
			)
			.bind(
				progId,
				user.userId,
				problem_slug,
				currentStatus,
				bestRuntime,
				currentStatus === 'SOLVED' ? nowIso : null,
				nowIso
			)
			.run();

		return jsonResponse({
			success: true,
			submissionId,
			status: currentStatus,
			bestRuntime,
		});
	} catch (err: any) {
		return jsonResponse({ error: err.message || 'Failed to save progress' }, 500);
	}
};
