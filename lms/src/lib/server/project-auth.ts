import { getDeviceId } from './d1';
import { getTokenFromRequest, getSession } from './auth';

export interface ProjectUser {
	userId: string;
	userName: string;
	username: string;
	userAvatar: string | null;
	isAuth: boolean;
}

export async function getProjectUser(request: Request, platform: App.Platform): Promise<ProjectUser> {
	const token = getTokenFromRequest(request);
	const deviceId = getDeviceId(request);

	if (token) {
		const sessionData = await getSession(platform, token);
		if (sessionData?.user) {
			const u = sessionData.user;
			const username = u.username || u.email?.split('@')[0] || `user_${u.id.slice(0, 8)}`;
			return {
				userId: u.id,
				userName: u.display_name || u.name || username,
				username,
				userAvatar: u.avatar || null,
				isAuth: true,
			};
		}
	}

	return {
		userId: deviceId,
		userName: 'Anonymous Builder',
		username: deviceId.replace(/[^a-zA-Z0-9_-]/g, '').slice(0, 16) || 'builder',
		userAvatar: null,
		isAuth: false,
	};
}
