import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export async function GET({ request, platform, url }: { request: Request; platform: App.Platform; url: URL }): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);
		const categoryFilter = url.searchParams.get('category') || '';
		const searchFilter = (url.searchParams.get('q') || '').trim().toLowerCase();

		let query = 'SELECT * FROM learnlists';
		const params: any[] = [];
		if (categoryFilter && categoryFilter !== 'all') {
			query += ' WHERE category = ?';
			params.push(categoryFilter);
		}
		query += ' ORDER BY is_featured DESC, title ASC';

		const { results: tracks } = await db.prepare(query).bind(...params).all<any>();

		// Fetch user enrollments
		const { results: enrollments } = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const enrollMap = new Map<string, any>();
		for (const e of enrollments || []) {
			enrollMap.set(e.learnlist_id, e);
		}

		// Fetch user bookmarks
		const { results: bookmarks } = await db
			.prepare('SELECT learnlist_id FROM learnlist_bookmarks WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();
		const bookmarkedIds = new Set((bookmarks || []).map((b: any) => b.learnlist_id));

		// Check user's completed projects
		const { results: completions } = await db
			.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedSlugs = new Set((completions || []).map((c: { project_slug: string }) => c.project_slug));

		let enriched = (tracks || []).map((t: any) => {
			const slugs: string[] = JSON.parse(t.project_slugs || '[]');
			const completedCount = slugs.filter((s) => completedSlugs.has(s)).length;
			const progressPercent = slugs.length > 0 ? Math.round((completedCount / slugs.length) * 100) : 0;
			const enroll = enrollMap.get(t.id) || enrollMap.get(t.slug);

			return {
				id: t.id,
				slug: t.slug,
				title: t.title,
				description: t.description,
				category: t.category,
				icon: t.icon,
				level: t.level,
				projectSlugs: slugs,
				totalProjects: slugs.length,
				completedProjects: completedCount,
				progressPercent,
				estimatedHours: t.estimated_hours || 10,
				isFeatured: Boolean(t.is_featured),
				isEnrolled: Boolean(enroll),
				isCompleted: Boolean(enroll?.status === 'completed' || (slugs.length > 0 && completedCount === slugs.length)),
				isBookmarked: bookmarkedIds.has(t.id) || bookmarkedIds.has(t.slug),
				certificateId: enroll?.certificate_id || null,
				completedAt: enroll?.completed_at || null,
			};
		});

		if (searchFilter) {
			enriched = enriched.filter(
				(item: any) =>
					item.title.toLowerCase().includes(searchFilter) ||
					item.description.toLowerCase().includes(searchFilter) ||
					item.category.toLowerCase().includes(searchFilter)
			);
		}

		return jsonResponse({
			success: true,
			data: {
				learnlists: enriched,
				total: enriched.length,
				user: {
					userId: user.userId,
					userName: user.userName,
					username: user.username,
				},
			},
		});
	} catch (e: unknown) {
		const msg = e instanceof Error ? e.message : 'Unknown error';
		return jsonResponse({ success: false, error: msg }, 500);
	}
}
