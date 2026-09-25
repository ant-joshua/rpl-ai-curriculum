export const load = async ({ fetch }: { fetch: any }) => {
	try {
		const res = await fetch('/api/challenges/take-home');
		const json = await res.json().catch(() => ({}));
		return {
			challenges: json.success ? json.challenges : [],
			submissions: json.success ? json.submissions : []
		};
	} catch (e) {
		return {
			challenges: [],
			submissions: []
		};
	}
};
