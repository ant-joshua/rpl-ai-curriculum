export const load = async ({ fetch }: { fetch: any }) => {
	try {
		const res = await fetch('/api/recruiter/applications');
		const json = await res.json().catch(() => ({}));
		return {
			applications: json.success ? json.data : [],
			jobs: json.success ? json.jobs : []
		};
	} catch (e) {
		return {
			applications: [],
			jobs: []
		};
	}
};
