import { api } from '$lib/utils/api';
import { createQuery } from '$lib/composables/query.svelte';
import { createMutation } from '$lib/composables/mutation.svelte';
import { toast } from '$lib/components/ui';

export interface GamificationStats {
	xp: number;
	level: number;
	streak: number;
	freeze_count: number;
	rank?: number;
}

export interface Quest {
	id: string;
	title: string;
	description: string;
	reward_xp: number;
	progress: number;
	target: number;
	completed: boolean;
	claimed: boolean;
}

export interface LeaderboardEntry {
	rank: number;
	user_id: string;
	display_name: string;
	xp: number;
	level: number;
	avatar_url?: string;
}

/**
 * Hook for student gamification stats (XP, level, streak)
 */
export function useGamificationStats() {
	const query = createQuery<GamificationStats>(
		async () => {
			const res = await api.get<GamificationStats>('/api/gamification/my-stats');
			return res.data || { xp: 0, level: 1, streak: 0, freeze_count: 0 };
		},
		{
			initialData: { xp: 0, level: 1, streak: 0, freeze_count: 0 }
		}
	);

	return {
		get stats() { return query.data; },
		get xp() { return query.data?.xp ?? 0; },
		get level() { return query.data?.level ?? 1; },
		get streak() { return query.data?.streak ?? 0; },
		get loading() { return query.loading; },
		refetch: () => query.refetch()
	};
}

/**
 * Hook for quests management with optimistic claim updates
 */
export function useQuests() {
	let questsList = $state<Quest[]>([]);

	const query = createQuery<Quest[]>(
		async () => {
			const res = await api.get<Quest[]>('/api/gamification/quests');
			const list = res.data || [];
			questsList = list;
			return list;
		},
		{ initialData: [] }
	);

	const claimMutation = createMutation<{ success: boolean; xpEarned: number }, string>(
		async (questId: string) => {
			// Optimistically set claimed
			questsList = questsList.map((q) => (q.id === questId ? { ...q, claimed: true } : q));

			const res = await api.post<{ success: boolean; xpEarned: number }>(
				`/api/gamification/quests/${questId}/claim`,
				{}
			);
			if (!res.success) throw new Error(res.error || 'Failed to claim quest reward');
			return res.data || { success: true, xpEarned: 0 };
		},
		{
			onSuccess: (data) => {
				toast.success(`🎉 Quest reward claimed! +${data.xpEarned || ''} XP`);
			},
			onError: (_err, questId) => {
				// Rollback
				questsList = questsList.map((q) => (q.id === questId ? { ...q, claimed: false } : q));
				toast.error('Gagal klaim reward quest');
			}
		}
	);

	const activeQuests = $derived(questsList.filter((q) => !q.claimed));
	const completedQuests = $derived(questsList.filter((q) => q.claimed));

	return {
		get quests() { return questsList; },
		get activeQuests() { return activeQuests; },
		get completedQuests() { return completedQuests; },
		get loading() { return query.loading; },
		claim: (questId: string) => claimMutation.mutate(questId),
		refetch: () => query.refetch()
	};
}

/**
 * Hook for gamification leaderboard
 */
export function useLeaderboard(scope: 'weekly' | 'all-time' = 'weekly') {
	let currentScope = $state<'weekly' | 'all-time'>(scope);

	const query = createQuery<LeaderboardEntry[]>(
		async () => {
			const res = await api.get<LeaderboardEntry[]>(`/api/gamification/leaderboard?scope=${currentScope}`);
			return res.data || [];
		},
		{ initialData: [] }
	);

	return {
		get rankings() { return query.data || []; },
		get loading() { return query.loading; },
		get scope() { return currentScope; },
		set scope(s: 'weekly' | 'all-time') {
			currentScope = s;
			query.refetch();
		},
		refetch: () => query.refetch()
	};
}
