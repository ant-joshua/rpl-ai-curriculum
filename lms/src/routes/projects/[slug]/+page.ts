import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	let project: any = null;

	// 1. Try static projects first
	try {
		const res = await fetch('/content/projects.json');
		if (res.ok) {
			const data = await res.json();
			project = data.find((p: any) => p.slug === params.slug);
		}
	} catch (e) {
		console.error('Error fetching static projects:', e);
	}

	// 2. If not found, try universal project API (which checks custom_projects in D1)
	if (!project) {
		try {
			const res = await fetch('/api/projects/universal');
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.data?.projects) {
					project = json.data.projects.find((p: any) => p.slug === params.slug);
				}
			}
		} catch (e) {
			console.error('Error fetching universal projects:', e);
		}
	}

	if (!project) {
		throw new Error(`Project "${params.slug}" tidak ditemukan`);
	}

	return { project };
};
