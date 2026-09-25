export async function load({ fetch, url }: { fetch: any; url: URL }) {
	const track = url.searchParams.get('track') || '';
	const minScore = url.searchParams.get('minScore') || '';
	const tag = url.searchParams.get('tag') || '';
	const q = url.searchParams.get('q') || '';

	try {
		const queryParams = new URLSearchParams();
		if (track) queryParams.set('track', track);
		if (minScore) queryParams.set('minScore', minScore);
		if (tag) queryParams.set('tag', tag);
		if (q) queryParams.set('q', q);

		const res = await fetch(`/api/explore/talent?${queryParams.toString()}`);
		if (res.ok) {
			const json = await res.json();
			return {
				candidates: json.data?.candidates || [],
				total: json.data?.total || 0,
				filters: { track, minScore, tag, q }
			};
		}
	} catch (e) {
		console.warn('Failed to load initial talent data:', e);
	}

	return {
		candidates: [],
		total: 0,
		filters: { track, minScore, tag, q }
	};
}
