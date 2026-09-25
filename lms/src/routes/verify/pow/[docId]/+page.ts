export async function load({ params, fetch }: { params: { docId: string }; fetch: typeof globalThis.fetch }) {
	try {
		const [docRes, reviewsRes] = await Promise.all([
			fetch(`/api/verify/pow/${params.docId}`),
			fetch(`/api/verify/pow/${params.docId}/reviews`).catch(() => null)
		]);

		let reviewsData = { reviews: [], stats: { total: 0, overall: 5, avgArch: 5, avgCode: 5, avgDocs: 5 } };
		if (reviewsRes && reviewsRes.ok) {
			const revJson = await reviewsRes.json().catch(() => ({}));
			if (revJson.success && revJson.data) {
				reviewsData = revJson.data;
			}
		}

		if (docRes.ok) {
			const json = await docRes.json();
			return {
				docId: params.docId,
				record: json.data || null,
				reviewsData,
				error: null
			};
		}
		const errJson = await docRes.json().catch(() => ({}));
		return {
			docId: params.docId,
			record: null,
			reviewsData,
			error: errJson.error || 'Proof of work tidak ditemukan.'
		};
	} catch (e: any) {
		return {
			docId: params.docId,
			record: null,
			reviewsData: { reviews: [], stats: { total: 0, overall: 5, avgArch: 5, avgCode: 5, avgDocs: 5 } },
			error: e.message || 'Gagal memuat dokumen verifikasi.'
		};
	}
}
