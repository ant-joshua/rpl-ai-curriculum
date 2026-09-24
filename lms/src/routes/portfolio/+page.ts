export async function load({ fetch, url }: { fetch: typeof globalThis.fetch; url: URL }) {
	const category = url.searchParams.get('category') || 'all';
	const search = url.searchParams.get('search') || '';

	try {
		const res = await fetch(`/api/portfolio?category=${encodeURIComponent(category)}&search=${encodeURIComponent(search)}`);
		const json = (await res.json()) as any;
		if (json.success && json.data) {
			return {
				documents: json.data.documents || [],
				stats: json.data.stats || { totalDocuments: 0, totalBuilders: 0, categoryCounts: {} },
				activeCategory: category,
				searchQuery: search,
			};
		}
	} catch (e) {
		console.error('Failed to load portfolio directory:', e);
	}

	return {
		documents: [],
		stats: { totalDocuments: 0, totalBuilders: 0, categoryCounts: {} },
		activeCategory: category,
		searchQuery: search,
	};
}
