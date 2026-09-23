import { api } from '$lib/utils/api';
import { createQuery } from '$lib/composables/query.svelte';
import { createMutation } from '$lib/composables/mutation.svelte';
import { useConfirmDialog } from '$lib/composables/confirm.svelte';
import { toast } from '$lib/components/ui';

export interface AdminUser {
	id: string;
	username: string;
	email: string;
	role: string;
	display_name: string;
	is_active: number | boolean;
	created_at: string;
}

export interface AdminTenant {
	id: string;
	name: string;
	slug: string;
	status: string;
	plan: string;
	created_at: string;
}

/**
 * Composable for admin users management
 */
export function useAdminUsers() {
	let searchQuery = $state('');

	const query = createQuery<AdminUser[]>(
		async () => {
			const res = await api.get<AdminUser[]>('/api/admin/users');
			return res.data || [];
		},
		{ initialData: [] }
	);

	const deleteConfirm = useConfirmDialog<AdminUser>({
		title: (u) => `Hapus User?`,
		message: (u) => `Hapus user "${u.username}"? Tindakan ini tidak bisa dibatalkan.`,
		confirmText: '🗑️ Hapus User',
		variant: 'danger',
		onConfirm: async (u) => {
			const res = await api.delete(`/api/admin/users/${u.id}`);
			if (!res.success) throw new Error(res.error || 'Failed to delete user');
			query.mutate((prev) => (prev || []).filter((user) => user.id !== u.id));
		},
		successMessage: 'User berhasil dihapus'
	});

	const filteredUsers = $derived.by(() => {
		const list = query.data || [];
		if (!searchQuery) return list;
		const q = searchQuery.toLowerCase();
		return list.filter(u => u.username?.toLowerCase().includes(q) || u.email?.toLowerCase().includes(q) || u.display_name?.toLowerCase().includes(q));
	});

	return {
		get users() { return filteredUsers; },
		get allUsers() { return query.data || []; },
		get loading() { return query.loading; },
		get search() { return searchQuery; },
		set search(val: string) { searchQuery = val; },
		deleteUser: (user: AdminUser) => deleteConfirm.ask(user),
		get deleteDialogProps() { return deleteConfirm.dialogProps; },
		refetch: () => query.refetch()
	};
}

/**
 * Composable for admin tenants management
 */
export function useAdminTenants() {
	const query = createQuery<AdminTenant[]>(
		async () => {
			const res = await api.get<AdminTenant[]>('/api/admin/tenants');
			return res.data || [];
		},
		{ initialData: [] }
	);

	const deleteConfirm = useConfirmDialog<AdminTenant>({
		title: (t) => `Hapus Tenant?`,
		message: (t) => `Hapus tenant "${t.name}"? Semua data organisasi terkait akan ikut terhapus.`,
		confirmText: '🗑️ Hapus Tenant',
		variant: 'danger',
		onConfirm: async (t) => {
			const res = await api.delete(`/api/admin/tenants/${t.id}`);
			if (!res.success) throw new Error(res.error || 'Failed to delete tenant');
			query.mutate((prev) => (prev || []).filter((tenant) => tenant.id !== t.id));
		},
		successMessage: 'Tenant berhasil dihapus'
	});

	return {
		get tenants() { return query.data || []; },
		get loading() { return query.loading; },
		deleteTenant: (tenant: AdminTenant) => deleteConfirm.ask(tenant),
		get deleteDialogProps() { return deleteConfirm.dialogProps; },
		refetch: () => query.refetch()
	};
}
