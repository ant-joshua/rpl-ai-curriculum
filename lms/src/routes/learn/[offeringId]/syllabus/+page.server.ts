import { getDB } from '$lib/server/d1';
import { getSession, getTokenFromRequest } from '$lib/server/auth';
import { cachedDbFirst } from '$lib/server/cache';
import { error, redirect } from '@sveltejs/kit';

export async function load({ params, platform, request, locals }: { params: { offeringId: string }; platform: App.Platform; request: Request; locals: App.Locals }) {
	const user = locals.user || (await (async () => {
		const token = getTokenFromRequest(request);
		if (!token) return null;
		const s = await getSession(platform, token);
		return s?.user || null;
	})());

	if (!user) throw redirect(307, '/login?redirect=/learn/' + params.offeringId + '/syllabus');

	const db = getDB(platform);

	// Fetch offering + course
	const offering = await cachedDbFirst<any>(
		db,
		`SELECT co.*, c.title AS course_title, c.description AS course_description,
		        c.icon AS course_icon, c.category, c.level
		 FROM course_offerings co
		 JOIN courses c ON c.id = co.course_id
		 WHERE co.id = ?`,
		[params.offeringId],
		60_000
	);

	if (!offering) throw error(404, 'Course offering not found');

	// Fetch published lessons from the lessons table.
	// This is the source of truth for all offerings — content_blocks.type is
	// CHECK-constrained to content kinds ('text','video',...) and cannot hold
	// 'lesson'/'section', so the old type='lesson' filter matched ~0 rows for
	// most offerings (progress bar stuck at 0/0, lesson list blank).
	const { results: lessonRows } = await db
		.prepare(
			`SELECT l.id, l.title, l.slug, l.order_index, l.duration_minutes,
			        l.is_optional, l.unlock_days, l.content_block_id,
			        cb.type AS block_type
			 FROM lessons l
			 LEFT JOIN content_blocks cb ON cb.id = l.content_block_id
			 WHERE l.course_offering_id = ? AND l.status = 'published'
			 ORDER BY l.order_index ASC`
		)
		.bind(params.offeringId)
		.all<any>();

	// Completed lessons for this user (progress keyed by offering + lesson slug)
	const { results: completed } = await db
		.prepare(
			`SELECT session_id, completed
			 FROM progress
			 WHERE user_id = ? AND module_slug = ? AND completed = 1`
		)
		.bind(user.id, params.offeringId)
		.all<{ session_id: string; completed: number }>();

	const completedSlugs = new Set((completed || []).map((c: any) => c.session_id));

	// Day counter for unlock_days gating
	const startDate = offering.start_date ? new Date(offering.start_date) : null;
	const daysSinceStart = startDate
		? Math.floor((Date.now() - startDate.getTime()) / (1000 * 60 * 60 * 24))
		: 999;

	// Build the flat lesson list directly from the lessons table.
	const lessons = (lessonRows || []).map((l: any) => {
		const isCompleted = completedSlugs.has(l.slug);
		let isLocked = false;
		let lockedReason = '';
		if (l.unlock_days && daysSinceStart < l.unlock_days) {
			isLocked = true;
			lockedReason = `Terbuka pada hari ke-${l.unlock_days} (${Math.ceil(l.unlock_days - daysSinceStart)} hari lagi)`;
		}
		return {
			id: l.id,
			title: l.title,
			slug: l.slug,
			orderIndex: l.order_index,
			durationMinutes: l.duration_minutes || 30,
			isOptional: l.is_optional === 1,
			contentType: l.block_type || 'text',
			isCompleted,
			isLocked,
			lockedReason,
			sectionTitle: null as string | null
		};
	});

	const completedCount = lessons.filter((l: any) => l.isCompleted).length;
	const totalCount = lessons.length;
	const progress = totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0;

	// No section blocks exist in current data (type CHECK blocks 'section'),
	// so tree stays empty and the page renders the weeklyLessons list.
	const tree: any[] = [];

	// Group into weeks (~4 lessons per week)
	const weeklyLessons: { week: number; lessons: any[] }[] = [];
	let currentWeek: any[] = [];
	let weekNum = 1;
	for (const l of lessons) {
		currentWeek.push(l);
		if (currentWeek.length >= 4) {
			weeklyLessons.push({ week: weekNum++, lessons: [...currentWeek] });
			currentWeek = [];
		}
	}
	if (currentWeek.length > 0) {
		weeklyLessons.push({ week: weekNum, lessons: currentWeek });
	}

	return {
		offering: {
			id: offering.id,
			name: offering.name,
			code: offering.code,
			courseTitle: offering.course_title,
			courseDescription: offering.course_description,
			courseIcon: offering.course_icon || '📚',
			category: offering.category,
			level: offering.level,
			status: offering.status
		},
		tree,
		lessons,
		weeklyLessons,
		progress: { completed: completedCount, total: totalCount, percentage: progress },
		userName: user.name || (user as any).email?.split('@')[0] || 'Student',
		userId: user.id
	};
}
