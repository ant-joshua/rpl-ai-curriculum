export async function load({ params, fetch }: { params: { username: string }; fetch: typeof globalThis.fetch }) {
	const username = params.username;
	let portfolio: any = null;
	let tracks: any[] = [];

	try {
		const res = await fetch(`/api/portfolio/${username}`);
		if (res.ok) {
			const json = (await res.json()) as any;
			if (json.success && json.data) {
				portfolio = json.data;
			}
		}
	} catch (e) {
		console.error('Failed to load portfolio for resume:', e);
	}

	try {
		const trackRes = await fetch(`/api/tracks`);
		if (trackRes.ok) {
			const tj = (await trackRes.json()) as any;
			if (tj.success && tj.data?.tracks) {
				tracks = tj.data.tracks;
			}
		}
	} catch (e) {
		console.warn('Track query note:', e);
	}

	return {
		username,
		portfolio,
		tracks,
	};
}
