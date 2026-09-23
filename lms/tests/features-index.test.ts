import { describe, it, expect, vi } from 'vitest';

vi.mock('$app/environment', () => ({
	browser: true,
}));

import * as coursesServer from '../src/lib/features/courses/server';
import * as authClient from '../src/lib/features/auth';
import * as authServer from '../src/lib/features/auth/server';
import * as notificationsClient from '../src/lib/features/notifications';
import * as notificationsServer from '../src/lib/features/notifications/server';
import * as features from '../src/lib/features';

describe('Features Index Modules', () => {
	it('courses server exports classes properly', () => {
		expect(coursesServer.CourseRepository).toBeDefined();
		expect(coursesServer.ProgressRepository).toBeDefined();
		expect(coursesServer.CourseService).toBeDefined();
		expect(coursesServer.ProgressService).toBeDefined();
	});

	it('auth feature cleanly separates client and server', () => {
		expect(authClient.auth).toBeDefined();
		expect(authServer.UserRepository).toBeDefined();
		expect(authServer.UserService).toBeDefined();
	});

	it('notifications feature cleanly separates client and server', () => {
		expect(notificationsClient.NotificationToast).toBeDefined();
		expect(typeof notificationsClient.startPolling).toBe('function');
		expect(notificationsServer.NotificationRepository).toBeDefined();
	});

	it('exports composables cleanly across all domain features', () => {
		expect(typeof features.courses.useCourses).toBe('function');
		expect(typeof features.courses.useCourseProgress).toBe('function');
		expect(typeof features.gamification.useQuests).toBe('function');
		expect(typeof features.gamification.useLeaderboard).toBe('function');
		expect(typeof features.auth.useCurrentUser).toBe('function');
		expect(typeof features.notifications.useNotifications).toBe('function');
		expect(typeof features.attendance.useAttendanceCheckIn).toBe('function');
		expect(typeof features.admin.useAdminUsers).toBe('function');
	});
});
