import { getDB, jsonResponse } from '$lib/server/d1';
import { getProjectUser } from '$lib/server/project-auth';

export async function GET({ request, platform }: { request: Request; platform: App.Platform }): Promise<Response> {
	try {
		const db = getDB(platform);
		const user = await getProjectUser(request, platform);

		const { results: tracks } = await db
			.prepare('SELECT * FROM learnlists ORDER BY is_featured DESC, title ASC')
			.all<any>();

		const { results: enrollments } = await db
			.prepare('SELECT * FROM learnlist_enrollments WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const enrollMap = new Map<string, any>();
		for (const e of enrollments || []) {
			enrollMap.set(e.learnlist_id, e);
		}

		// Also check user's completed projects
		const { results: completions } = await db
			.prepare('SELECT project_slug FROM project_completions WHERE user_id = ?')
			.bind(user.userId)
			.all<any>();

		const completedSlugs = new Set((completions || []).map((c: { project_slug: string }) => c.project_slug));

		const enriched = (tracks || []).map((t: any) => {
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
				isEnrolled: Boolean(enroll),
				isCompleted: Boolean(enroll?.status === 'completed' || (slugs.length > 0 && completedCount === slugs.length)),
				certificateId: enroll?.certificate_id || null,
				completedAt: enroll?.completed_at || null,
			};
		});

		return jsonResponse({
			success: true,
			data: {
				tracks: enriched,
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
