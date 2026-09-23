import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	const res = await fetch(`/api/portfolio/${params.username}`);
	if (!res.ok) {
		throw new Error('Portfolio tidak ditemukan');
	}
	const json = await res.json();
	return {
		portfolio: json.data,
	};
};
