export const load = async ({ fetch, url }: { fetch: any; url: URL }) => {
	try {
		const res = await fetch(`/api/recruiter/search?${url.searchParams.toString()}`);
		const json = await res.json().catch(() => ({}));
		return {
			initialData: json.success ? json.data : { candidates: [], total: 0, shortlistedCount: 0 },
			query: url.searchParams.get('q') || '',
			minDefense: parseInt(url.searchParams.get('minDefense') || '0', 10),
			skills: url.searchParams.get('skills') || ''
		};
	} catch (e) {
		return {
			initialData: { candidates: [], total: 0, shortlistedCount: 0 },
			query: '',
			minDefense: 0,
			skills: ''
		};
	}
};
