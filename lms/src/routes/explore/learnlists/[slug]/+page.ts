export async function load({ fetch, params }: { fetch: typeof globalThis.fetch; params: { slug: string } }) {
	try {
		const res = await fetch(`/api/learnlists/${params.slug}`);
		if (res.ok) {
			const json = await res.json();
			if (json.success && json.data) {
				return {
					learnlist: json.data,
				};
			}
		}
	} catch (e) {
		console.error('Failed to load learnlist detail:', e);
	}

	return {
		learnlist: null,
	};
}
