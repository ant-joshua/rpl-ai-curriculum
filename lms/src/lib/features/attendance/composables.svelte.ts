import { api } from '$lib/utils/api';
import { createQuery } from '$lib/composables/query.svelte';
import { createMutation } from '$lib/composables/mutation.svelte';
import { toast } from '$lib/components/ui';

export interface AttendanceSession {
	id: string;
	title: string;
	course_title?: string;
	session_date: string;
	start_time: string;
	end_time: string;
	status: 'active' | 'closed' | 'scheduled';
	qr_code?: string;
	total_attendees?: number;
}

/**
 * Composable for student QR check-in
 */
export function useAttendanceCheckIn() {
	const checkInMutation = createMutation<{ success: boolean; message?: string }, { code: string }>(
		async ({ code }) => {
			const res = await api.post<{ success: boolean; message?: string }>('/api/my/attendance/check-in', {
				code
			});
			if (!res.success) throw new Error(res.error || 'Check-in gagal');
			return res.data || { success: true };
		},
		{
			successToast: (data) => data.message || 'Presensi berhasil dicatat!',
			onError: (err) => {
				toast.error(err.message || 'Presensi gagal. Periksa kembali kode sesi.');
			}
		}
	);

	return {
		get loading() { return checkInMutation.loading; },
		get isSuccess() { return checkInMutation.isSuccess; },
		get error() { return checkInMutation.error; },
		checkIn: (code: string) => checkInMutation.mutate({ code }),
		reset: () => checkInMutation.reset()
	};
}

/**
 * Composable for browsing attendance sessions
 */
export function useAttendanceSessions(status: string = 'all') {
	let currentStatus = $state(status);

	const query = createQuery<AttendanceSession[]>(
		async () => {
			const url = currentStatus === 'all'
				? '/api/admin/attendance/sessions'
				: `/api/admin/attendance/sessions?status=${currentStatus}`;
			const res = await api.get<AttendanceSession[]>(url);
			return res.data || [];
		},
		{ initialData: [] }
	);

	return {
		get sessions() { return query.data || []; },
		get loading() { return query.loading; },
		get status() { return currentStatus; },
		set status(val: string) {
			currentStatus = val;
			query.refetch();
		},
		refetch: () => query.refetch()
	};
}
