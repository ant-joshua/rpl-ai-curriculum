import type { PageLoad } from './$types';

export const load: PageLoad = async ({ fetch }) => {
	try {
		const res = await fetch('/api/reviews/peer');
		if (res.ok) {
			const json = await res.json();
			return { peerData: json };
		}
	} catch (e) {
		// fallback
	}
	return { peerData: null };
};
