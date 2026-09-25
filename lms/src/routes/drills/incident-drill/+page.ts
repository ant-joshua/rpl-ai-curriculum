export const load = async ({ fetch, url }: { fetch: any; url: URL }) => {
	try {
		const scenario = url.searchParams.get('scenario') || 'inc-d1-exhaustion';
		const res = await fetch(`/api/drills/incident-drill?scenario=${scenario}`);
		const json = await res.json().catch(() => ({}));

		return {
			scenario: json.success ? json.scenario : null,
			availableScenarios: json.success ? json.availableScenarios : []
		};
	} catch (e) {
		return {
			scenario: null,
			availableScenarios: []
		};
	}
};
