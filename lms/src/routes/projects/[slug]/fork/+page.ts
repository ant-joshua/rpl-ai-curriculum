import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	try {
		const res = await fetch(`/api/projects/${params.slug}/fork`);
		if (res.ok) {
			const json = (await res.json()) as any;
			if (json.success && json.data) {
				return {
					slug: params.slug,
					forkData: json.data,
				};
			}
		}
	} catch (e) {
		console.error('Failed to load project fork info:', e);
	}

	return {
		slug: params.slug,
		forkData: null,
	};
};
