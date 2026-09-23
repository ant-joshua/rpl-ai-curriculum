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

		const body = (await request.json().catch(() => ({}))) as {
			reflection?: string;
			repoUrl?: string;
			liveUrl?: string;
			architectureSummary?: string;
		};

		const { reflection, repoUrl, liveUrl, architectureSummary } = body;

		// 1. Fetch project data
		let project: any = null;
		const customProj = await db
			.prepare('SELECT * FROM custom_projects WHERE slug = ?')
			.bind(params.slug)
			.first<any>();

		if (customProj) {
			project = {
				slug: customProj.slug,
				title: customProj.title,
				description: customProj.description,
				category: customProj.category || 'universal',
				techs: JSON.parse(customProj.techs || '[]'),
				skills: JSON.parse(customProj.techs || '[]'),
				architectureDiag: customProj.architecture_diag || '',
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
			return jsonResponse({ success: false, error: 'Project not found' }, 404);
		}

		// 2. Fetch all user verifications for evidence aggregation
		const { results: verifs } = await db
			.prepare('SELECT * FROM project_verifications WHERE user_id = ? AND project_slug = ?')
			.bind(user.userId, params.slug)
			.all<any>();

		const evidenceList: Array<{ type: string; url: string; label: string }> = [];
		if (repoUrl) {
			evidenceList.push({ type: 'repo', url: repoUrl, label: 'Source Repository' });
		}
		if (liveUrl) {
			evidenceList.push({ type: 'live', url: liveUrl, label: 'Live Deployment' });
		}

		for (const v of verifs || []) {
			if (v.proof_url) {
				evidenceList.push({
					type: v.verification_type,
					url: v.proof_url,
					label: `Step ${v.step_id} Proof`,
				});
			}
		}

		// 3. Mark completion in project_completions
		const compId = `comp_${user.userId}_${params.slug}`;
		await db
			.prepare(
				`INSERT INTO project_completions (id, user_id, project_slug, title, completed_at)
				 VALUES (?, ?, ?, ?, ?)
				 ON CONFLICT(id) DO UPDATE SET completed_at = excluded.completed_at`
			)
			.bind(compId, user.userId, params.slug, project.title, now)
			.run();

		// Mark completion in project_progress
		await db
			.prepare(
				`UPDATE project_progress
				 SET completed_at = ?
				 WHERE user_id = ? AND project_slug = ?`
			)
			.bind(now, user.userId, params.slug)
			.run();

		// 4. NextWork Signature: Auto-generate Proof of Work Portfolio Document
		const docId = `doc_${user.userId}_${params.slug}`;
		const skills = project.skills || project.techs || ['Problem Solving', 'Engineering'];
		const archSummary = architectureSummary || project.architectureDiag || project.scenario || project.description;
		const finalReflection =
			reflection ||
			`Successfully built and validated ${project.title} across all milestone checkpoints with real-world architecture.`;

		await db
			.prepare(
				`INSERT INTO portfolio_documents (
				   id, user_id, project_slug, title, category,
				   architecture_summary, skills_gained, evidence_urls,
				   reflection, is_public, created_at, updated_at
				 ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)
				 ON CONFLICT(id) DO UPDATE SET
				   title = excluded.title,
				   category = excluded.category,
				   architecture_summary = excluded.architecture_summary,
				   skills_gained = excluded.skills_gained,
				   evidence_urls = excluded.evidence_urls,
				   reflection = excluded.reflection,
				   updated_at = excluded.updated_at`
			)
			.bind(
				docId,
				user.userId,
				params.slug,
				project.title,
				project.category || 'software',
				archSummary,
				JSON.stringify(skills),
				JSON.stringify(evidenceList),
				finalReflection,
				now,
				now
			)
			.run();

		// 5. Award 200 Completion Bonus XP
		try {
			const existingXp = await db
				.prepare('SELECT xp FROM user_xp WHERE user_id = ?')
				.bind(user.userId)
				.first<{ xp: number }>();

			if (existingXp) {
				await db
					.prepare('UPDATE user_xp SET xp = xp + 200, updated_at = ? WHERE user_id = ?')
					.bind(now, user.userId)
					.run();
			} else {
				await db
					.prepare('INSERT INTO user_xp (id, user_id, xp, level, updated_at) VALUES (?, ?, 200, 1, ?)')
					.bind(`xp_${user.userId}`, user.userId, now)
					.run();
			}
		} catch (e) {
			console.error('Failed to award completion XP:', e);
		}

		const publicDocPath = `/portfolio/${user.username}/docs/${params.slug}`;

		return jsonResponse({
			success: true,
			data: {
				documentId: docId,
				projectSlug: params.slug,
				title: project.title,
				publicUrl: publicDocPath,
				xpAwarded: 200,
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
