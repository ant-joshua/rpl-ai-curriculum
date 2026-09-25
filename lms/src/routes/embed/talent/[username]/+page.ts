export const load = async ({ params, fetch }: { params: { username: string }; fetch: any }) => {
	try {
		const res = await fetch(`/api/portfolio/${params.username}`);
		if (!res.ok) {
			return {
				portfolio: null,
				error: 'Talent profil tidak ditemukan'
			};
		}
		const json = await res.json();
		return {
			portfolio: json.data || null,
			error: null
		};
	} catch (err: any) {
		return {
			portfolio: null,
			error: err.message || 'Gagal memuat profil talent'
		};
	}
};
