export async function load({ params, fetch }: { params: { id: string }; fetch: typeof globalThis.fetch }) {
	try {
		const res = await fetch(`/api/certificates/track/${params.id}`);
		const json = (await res.json()) as any;
		if (json.success && json.data) {
			return {
				certificate: json.data,
				certificateId: params.id,
			};
		}
	} catch (e) {
		console.error('Failed to load track certificate:', e);
	}

	return {
		certificate: null,
		certificateId: params.id,
	};
}
