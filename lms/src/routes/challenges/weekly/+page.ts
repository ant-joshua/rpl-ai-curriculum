import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch }) => {
	try {
		const res = await fetch('/api/challenges/weekly');
		if (res.ok) {
			const json = await res.json();
			return { challengeData: json };
		}
	} catch (e) {
		// fallback
	}
	return { challengeData: null };
};
