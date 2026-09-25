export const load = async ({ fetch }: { fetch: any }) => {
	try {
		const res = await fetch('/api/lobby');
		const json = await res.json().catch(() => ({}));
		return {
			rooms: json.success ? json.data : []
		};
	} catch (e) {
		return {
			rooms: []
		};
	}
};
