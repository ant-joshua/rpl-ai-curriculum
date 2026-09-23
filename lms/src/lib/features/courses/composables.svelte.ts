import { api } from '$lib/utils/api';
import { createQuery } from '$lib/composables/query.svelte';
import { createMutation } from '$lib/composables/mutation.svelte';
import { toast } from '$lib/components/ui';

export interface Course {
	id: string;
	title: string;
	slug: string;
	description?: string;
	category?: string;
	is_published?: number | boolean;
	thumbnail?: string;
	total_lessons?: number;
}

export interface CourseProgress {
	offeringId: string;
	completedLessonIds: string[];
	totalLessons: number;
	progressPercent: number;
}

/**
 * Hook for browsing and searching courses catalog
 */
export function useCourses() {
	let searchQuery = $state('');
	let categoryFilter = $state('all');

	const query = createQuery<Course[]>(
		async () => {
			const res = await api.get<Course[]>('/api/courses');
			return res.data || [];
		},
		{ initialData: [] }
	);

	const filteredCourses = $derived.by(() => {
		const list = query.data || [];
		return list.filter((c) => {
			const matchSearch =
				!searchQuery ||
				c.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
				(c.description?.toLowerCase().includes(searchQuery.toLowerCase()) ?? false);
			const matchCategory = categoryFilter === 'all' || c.category === categoryFilter;
			return matchSearch && matchCategory;
		});
	});

	return {
		get data() { return query.data; },
		get courses() { return filteredCourses; },
		get loading() { return query.loading; },
		get error() { return query.error; },
		get search() { return searchQuery; },
		set search(v: string) { searchQuery = v; },
		get category() { return categoryFilter; },
		set category(v: string) { categoryFilter = v; },
		refetch: () => query.refetch()
	};
}

/**
 * Hook for tracking student course progress with optimistic updates
 */
export function useCourseProgress(offeringId: string) {
	let completedIds = $state<string[]>([]);
	let total = $state(0);

	const query = createQuery<{ completedLessons: string[]; totalLessons: number }>(
		async () => {
			if (!offeringId) return { completedLessons: [], totalLessons: 0 };
			const res = await api.get<{ completedLessons: string[]; totalLessons: number }>(
				`/api/my/progress/${offeringId}`
			);
			if (res.data) {
				completedIds = [...res.data.completedLessons];
				total = res.data.totalLessons;
			}
			return res.data || { completedLessons: [], totalLessons: 0 };
		},
		{ autoFetch: !!offeringId }
	);

	const percent = $derived(total > 0 ? Math.round((completedIds.length / total) * 100) : 0);

	const toggleLesson = createMutation<{ success: boolean }, { lessonId: string; completed: boolean }>(
		async ({ lessonId, completed }) => {
			// Optimistic update
			if (completed && !completedIds.includes(lessonId)) {
				completedIds = [...completedIds, lessonId];
			} else if (!completed) {
				completedIds = completedIds.filter(id => id !== lessonId);
			}

			const res = await api.post<{ success: boolean }>(
				`/api/my/progress/${offeringId}/lesson/${lessonId}`,
				{ completed }
			);
			if (!res.success) throw new Error(res.error || 'Failed to update progress');
			return res.data || { success: true };
		},
		{
			onError: (_err, { lessonId, completed }) => {
				// Rollback optimistic update
				if (completed) {
					completedIds = completedIds.filter(id => id !== lessonId);
				} else {
					completedIds = [...completedIds, lessonId];
				}
				toast.error('Gagal memperbarui progres materi');
			}
		}
	);

	return {
		get loading() { return query.loading; },
		get completedIds() { return completedIds; },
		get total() { return total; },
		get percent() { return percent; },
		isCompleted: (lessonId: string) => completedIds.includes(lessonId),
		markCompleted: (lessonId: string) => toggleLesson.mutate({ lessonId, completed: true }),
		markIncomplete: (lessonId: string) => toggleLesson.mutate({ lessonId, completed: false }),
		refetch: () => query.refetch()
	};
}
