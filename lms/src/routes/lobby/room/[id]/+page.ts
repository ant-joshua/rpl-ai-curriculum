export const load = async ({ params, fetch }: { params: { id: string }; fetch: any }) => {
	try {
		const res = await fetch(`/api/lobby/room/${params.id}`);
		const json = await res.json().catch(() => ({}));
		return {
			room: json.success ? json.room : null
		};
	} catch (e) {
		return {
			room: null
		};
	}
};
