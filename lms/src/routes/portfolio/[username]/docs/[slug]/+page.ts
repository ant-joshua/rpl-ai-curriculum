import type { PageLoad } from './$types';

export const load: PageLoad = async ({ params, fetch }) => {
	// 1. Fetch user portfolio to find document ID
	const portRes = await fetch(`/api/portfolio/${params.username}`);
	if (!portRes.ok) {
		throw new Error('User portfolio tidak ditemukan');
	}
	const portJson = await portRes.json();
	const docSummary = (portJson.data?.documents || []).find((d: any) => d.projectSlug === params.slug);

	let documentDetail = null;
	if (docSummary?.id) {
		const docRes = await fetch(`/api/portfolio/document/${docSummary.id}`);
		if (docRes.ok) {
			const dj = await docRes.json();
			documentDetail = dj.data;
		}
	}

	// 2. Fetch project metadata
	let project = null;
	try {
		const projRes = await fetch('/api/projects/universal');
		if (projRes.ok) {
			const pj = await projRes.json();
			project = (pj.data?.projects || []).find((p: any) => p.slug === params.slug);
		}
	} catch (e) {
		console.error('Error fetching project:', e);
	}

	if (!documentDetail && !project) {
		throw new Error('Dokumen Proof of Work tidak ditemukan');
	}

	return {
		username: params.username,
		slug: params.slug,
		document: documentDetail || {
			id: `doc_${params.slug}`,
			title: project?.title || params.slug,
			projectSlug: params.slug,
			category: project?.category || 'software',
			architectureSummary: project?.architectureDiag || project?.scenario || '',
			skillsGained: project?.skills || project?.techs || [],
			evidenceUrls: [],
			reflection: 'Proyek diselesaikan dan diverifikasi di platform NextWork.',
			createdAt: new Date().toISOString(),
			author: {
				username: params.username,
				displayName: portJson.data?.user?.displayName || params.username,
				avatar: portJson.data?.user?.avatar || null,
			},
			verifications: [],
		},
		project,
	};
};
