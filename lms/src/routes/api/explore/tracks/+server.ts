import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export async function GET({
	request,
	platform,
}: {
	request: Request;
	platform: App.Platform;
}): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);

		const { results: tracks } = await db
			.prepare('SELECT * FROM learnlists ORDER BY is_featured DESC, title ASC')
			.all<any>();

		const { results: completions } = await db
			.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedSet = new Set<string>((completions || []).map((c: any) => String(c.project_slug)));

		const baseUrl = new URL(request.url).origin;
		let allProjects: any[] = [];
		try {
			const res = await fetch(`${baseUrl}/content/projects.json`);
			if (res.ok) allProjects = (await res.json()) as any[];
		} catch (e) {
			console.error('Failed to load projects for tracks:', e);
		}

		const projectLookup = new Map<string, any>(allProjects.map((p: any) => [p.slug, p]));

		const data = (tracks || []).map((t: any) => {
			const slugs: string[] = JSON.parse(t.project_slugs || '[]');
			const items = slugs.map((slug) => {
				const p = projectLookup.get(slug);
				return {
					slug,
					title: p?.title || slug,
					difficulty: p?.difficulty || 'intermediate',
					timeEstimate: p?.timeEstimate || '1 jam',
					category: p?.category || t.category,
					isCompleted: completedSet.has(slug),
				};
			});

			const completedCount = items.filter((i) => i.isCompleted).length;
			const progressPercent = items.length > 0 ? Math.round((completedCount / items.length) * 100) : 0;

			return {
				id: t.id,
				slug: t.slug,
				title: t.title,
				description: t.description,
				category: t.category,
				icon: t.icon,
				level: t.level,
				estimatedHours: t.estimated_hours,
				isFeatured: Boolean(t.is_featured),
				projects: items,
				totalProjects: items.length,
				completedProjects: completedCount,
				progressPercent,
				isCompleted: completedCount === items.length && items.length > 0,
			};
		});

		return jsonResponse({ success: true, data });
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
