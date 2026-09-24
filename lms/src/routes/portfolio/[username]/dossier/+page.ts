import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	try {
		const res = await fetch(`/api/portfolio/${params.username}`);
		if (res.ok) {
			const json = await res.json();
			return {
				portfolioData: json.data || null,
				username: params.username,
			};
		}
	} catch (e) {
		// return fallback
	}
	return {
		portfolioData: null,
		username: params.username,
	};
};
