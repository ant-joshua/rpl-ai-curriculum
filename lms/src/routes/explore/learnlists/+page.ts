export async function load({ fetch, url }: { fetch: typeof globalThis.fetch; url: URL }) {
	const cat = url.searchParams.get('category') || 'all';
	const q = url.searchParams.get('q') || '';
	try {
		const res = await fetch(`/api/learnlists?category=${encodeURIComponent(cat)}&q=${encodeURIComponent(q)}`);
		if (res.ok) {
			const json = await res.json();
			return {
				learnlists: json.data?.learnlists || [],
				total: json.data?.total || 0,
				user: json.data?.user || null,
				category: cat,
				search: q,
			};
		}
	} catch (e) {
		console.error('Failed to load learnlists:', e);
	}

	return {
		learnlists: [],
		total: 0,
		user: null,
		category: cat,
		search: q,
	};
}
