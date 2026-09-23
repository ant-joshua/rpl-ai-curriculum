import { onMount } from 'svelte';
import { browser } from '$app/environment';
import {
	subscribe,
	getSnapshot,
	startPolling,
	stopPolling,
	fetchUnreadCount,
	clearNewNotifications,
	resetUnreadCount,
	type NewNotification
} from '$lib/stores/notifications.svelte';
import { api } from '$lib/utils/api';
import { createQuery } from '$lib/composables/query.svelte';
import { createMutation } from '$lib/composables/mutation.svelte';
import { toast } from '$lib/components/ui';

/**
 * Hook for managing student notifications and unread counters
 */
export function useNotifications(options: { autoPoll?: boolean; intervalMs?: number } = {}) {
	const { autoPoll = true, intervalMs = 30000 } = options;

	let snapshot = $state<{ unreadCount: number; latestNotifications: NewNotification[] }>(getSnapshot());

	onMount(() => {
		if (!browser) return;
		const unsubscribe = subscribe(() => {
			snapshot = getSnapshot();
		});

		if (autoPoll) {
			startPolling(intervalMs);
		}

		return () => {
			unsubscribe();
		};
	});

	const markAllAsRead = createMutation<{ success: boolean }, void>(
		async () => {
			const res = await api.post<{ success: boolean }>('/api/notifications/read-all', {});
			if (!res.success) throw new Error(res.error || 'Failed to mark notifications as read');
			return res.data || { success: true };
		},
		{
			onSuccess: () => {
				resetUnreadCount();
				toast.info('Semua notifikasi ditandai telah dibaca');
			}
		}
	);

	return {
		get unreadCount() { return snapshot.unreadCount; },
		get latest() { return snapshot.latestNotifications; },
		refresh: () => fetchUnreadCount(),
		clearLatest: () => clearNewNotifications(),
		markAllAsRead: () => markAllAsRead.mutate()
	};
}

export interface NotificationQueueItem {
	id: string;
	recipient_id: string;
	title: string;
	status: 'pending' | 'sent' | 'failed';
	retry_count: number;
	created_at: string;
}

/**
 * Hook for admin notifications queue management
 */
export function useNotificationQueue() {
	const query = createQuery<NotificationQueueItem[]>(
		async () => {
			const res = await api.get<NotificationQueueItem[]>('/api/admin/notifications/queue');
			return res.data || [];
		},
		{ initialData: [] }
	);

	const retryMutation = createMutation<{ success: boolean }, string>(
		async (id: string) => {
			const res = await api.post<{ success: boolean }>(`/api/admin/notifications/queue/${id}/retry`, {});
			if (!res.success) throw new Error(res.error || 'Failed to retry notification');
			return res.data || { success: true };
		},
		{
			successToast: 'Notifikasi dijadwalkan ulang',
			onSuccess: () => {
				query.refetch();
			}
		}
	);

	return {
		get items() { return query.data || []; },
		get loading() { return query.loading; },
		retry: (id: string) => retryMutation.mutate(id),
		refetch: () => query.refetch()
	};
}
