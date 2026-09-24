export async function load({ params, fetch }: { params: { docId: string }; fetch: typeof globalThis.fetch }) {
	try {
		const res = await fetch(`/api/verify/pow/${params.docId}`);
		if (res.ok) {
			const json = await res.json();
			return {
				docId: params.docId,
				record: json.data || null,
				error: null
			};
		}
		const errJson = await res.json().catch(() => ({}));
		return {
			docId: params.docId,
			record: null,
			error: errJson.error || 'Proof of work tidak ditemukan.'
		};
	} catch (e: any) {
		return {
			docId: params.docId,
			record: null,
			error: e.message || 'Gagal memuat dokumen verifikasi.'
		};
	}
}
