export async function load({ fetch }: { fetch: typeof globalThis.fetch }) {
	try {
		const res = await fetch('/content/projects.json');
		let projects: any[] = [];
		if (res.ok) {
			projects = await res.json();
		}
		return {
			projects,
		};
	} catch (e) {
		console.warn('Failed to load projects in create page:', e);
		return {
			projects: [],
		};
	}
}
