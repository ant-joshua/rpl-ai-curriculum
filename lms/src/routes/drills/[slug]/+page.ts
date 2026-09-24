import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	try {
		const res = await fetch(`/api/drills/${params.slug}`);
		if (res.ok) {
			const json = await res.json();
			return {
				drillData: json,
				slug: params.slug,
			};
		}
	} catch (e) {
		// return fallback
	}
	return {
		drillData: null,
		slug: params.slug,
	};
};
