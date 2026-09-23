import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export async function GET({ request, platform }: { request: Request; platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const baseUrl = new URL(request.url).origin;

		// 1. Fetch static projects
		let staticProjects: any[] = [];
		try {
			const res = await fetch(`${baseUrl}/content/projects.json`);
			if (res.ok) {
				staticProjects = (await res.json()) as any[];
			}
		} catch (e) {
			console.error('Failed to load static projects:', e);
		}

		// 2. Fetch custom/generated projects from D1
		const { results: customProjects } = await db
			.prepare('SELECT * FROM custom_projects WHERE user_id = ? OR is_public = 1 ORDER BY created_at DESC')
			.bind(user.userId)
			.all<any>();

		const formattedCustom = (customProjects || []).map((cp: any) => ({
			slug: cp.slug,
			title: cp.title,
			description: cp.description,
			category: cp.category || 'universal',
			difficulty: cp.difficulty || 'intermediate',
			timeEstimate: cp.time_estimate || '2-3 hours',
			techs: JSON.parse(cp.techs || '[]'),
			skills: JSON.parse(cp.techs || '[]'),
			scenario: cp.description,
			architectureDiag: cp.architecture_diag || '',
			steps: JSON.parse(cp.steps || '[]'),
			isGenerated: Boolean(cp.is_generated),
			isCustom: true,
		}));

		const allProjects = [...staticProjects, ...formattedCustom];

		// 3. Fetch user progress
		const { results: progressRows } = await db
			.prepare(
				`SELECT pp.*, pc.completed_at as project_completed_at, pd.id as portfolio_doc_id
				 FROM project_progress pp
				 LEFT JOIN project_completions pc ON pc.user_id = pp.user_id AND pc.project_slug = pp.project_slug
				 LEFT JOIN portfolio_documents pd ON pd.user_id = pp.user_id AND pd.project_slug = pp.project_slug
				 WHERE pp.user_id = ?`
			)
			.bind(user.userId)
			.all<any>();

		const progressMap = new Map<string, any>();
		for (const r of progressRows || []) {
			progressMap.set(r.project_slug, {
				current_step: r.current_step,
				completed_steps: JSON.parse(r.completed_steps || '[]'),
				completed_at: r.project_completed_at || r.completed_at || null,
				portfolio_doc_id: r.portfolio_doc_id || null,
			});
		}

		// 4. Enrich projects with user progress
		const enrichedProjects = allProjects.map((p: any) => {
			const prog = progressMap.get(p.slug) || {
				current_step: 0,
				completed_steps: [],
				completed_at: null,
				portfolio_doc_id: null,
			};
			const totalSteps = p.steps?.length || 1;
			const isCompleted = Boolean(prog.completed_at) || prog.completed_steps.length >= totalSteps;
			const progressPercent = Math.min(100, Math.round((prog.completed_steps.length / totalSteps) * 100));

			return {
				...p,
				userProgress: {
					currentStep: prog.current_step,
					completedSteps: prog.completed_steps,
					isCompleted,
					progressPercent,
					completedAt: prog.completed_at,
					portfolioDocId: prog.portfolio_doc_id,
				},
			};
		});

		// 5. Fetch learnlists
		const { results: learnlists } = await db
			.prepare('SELECT * FROM learnlists ORDER BY is_featured DESC, title ASC')
			.all<any>();

		const enrichedTracks = (learnlists || []).map((track: any) => {
			const projectSlugs: string[] = JSON.parse(track.project_slugs || '[]');
			const completedCount = projectSlugs.filter((slug) => {
				const prog = progressMap.get(slug);
				return prog && prog.completed_at;
			}).length;

			return {
				...track,
				project_slugs: projectSlugs,
				totalProjects: projectSlugs.length,
				completedProjects: completedCount,
				progressPercent:
					projectSlugs.length > 0 ? Math.round((completedCount / projectSlugs.length) * 100) : 0,
			};
		});

		return jsonResponse({
			success: true,
			data: {
				projects: enrichedProjects,
				tracks: enrichedTracks,
				user: {
					userId: user.userId,
					userName: user.userName,
					username: user.username,
					isAuth: user.isAuth,
				},
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
