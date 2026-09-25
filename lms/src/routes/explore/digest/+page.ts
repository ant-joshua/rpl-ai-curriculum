export const load = async ({ fetch, url }: { fetch: any; url: URL }) => {
	try {
		const issue = url.searchParams.get('issue');
		const res = await fetch(`/api/explore/digest${issue ? `?issue=${issue}` : ''}`);
		const json = await res.json().catch(() => ({}));
		return {
			currentIssue: json.success ? json.currentIssue : null,
			archive: json.success ? json.archive : []
		};
	} catch (e) {
		return {
			currentIssue: null,
			archive: []
		};
	}
};
