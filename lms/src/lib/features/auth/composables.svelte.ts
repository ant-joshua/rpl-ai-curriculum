import { auth } from '$lib/stores/auth.svelte';

export type UserRole = 'superadmin' | 'admin' | 'instructor' | 'ta' | 'student' | 'parent';

/**
 * Composable for current authenticated user with role-checking helpers
 */
export function useCurrentUser() {
	const user = $derived(auth.authUser);
	const isLoggedIn = $derived(auth.isLoggedIn);
	const role = $derived(auth.authUser?.role);

	return {
		get user() { return user; },
		get isLoggedIn() { return isLoggedIn; },
		get role() { return role; },
		get isAdmin() { return role === 'admin' || role === 'superadmin'; },
		get isInstructor() { return role === 'instructor'; },
		get isStudent() { return role === 'student'; },
		hasRole: (checkRole: UserRole | UserRole[]) => {
			if (!role) return false;
			if (Array.isArray(checkRole)) {
				return checkRole.includes(role as UserRole);
			}
			return role === checkRole;
		}
	};
}

/**
 * Composable for auth actions (login, logout, session management)
 */
export function useAuth() {
	return {
		loginWithOAuth: (provider: 'google' | 'github') => auth.loginWithOAuth(provider),
		logout: () => auth.logout(),
		validateSession: () => auth.validateSession(),
		setSession: (token: string, user: any) => auth.setSession(token, user)
	};
}
