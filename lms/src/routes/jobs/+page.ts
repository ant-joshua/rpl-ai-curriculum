export const load = async ({ fetch }: { fetch: any }) => {
	try {
		const res = await fetch('/api/jobs');
		const json = await res.json().catch(() => ({}));
		return {
			jobs: json.success ? json.data : []
		};
	} catch (e) {
		return {
			jobs: []
		};
	}
};
