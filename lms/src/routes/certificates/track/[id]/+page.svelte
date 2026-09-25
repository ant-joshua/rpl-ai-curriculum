<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	let { data } = $props();
	let cert = $derived(data.certificate);

	function formatDate(iso: string) {
		try {
			const d = new Date(iso);
			return d.toLocaleDateString('id-ID', {
				day: 'numeric',
				month: 'long',
				year: 'numeric',
			});
		} catch {
			return iso;
		}
	}

	function handlePrint() {
		window.print();
	}

	function handleShare() {
		if (navigator.share) {
			navigator.share({
				title: `${cert?.trackTitle} - Specialization Certificate`,
				text: `Verified Specialization Certificate earned by ${cert?.recipientName} on NextWork.`,
				url: window.location.href,
			});
		} else {
			navigator.clipboard.writeText(window.location.href);
			toast.success('Tautan sertifikat berhasil disalin!');
		}
	}

	function shareLinkedInFeed() {
		const url = encodeURIComponent(window.location.href);
		window.open(`https://www.linkedin.com/sharing/share-offsite/?url=${url}`, '_blank', 'width=600,height=500');
	}

	function addLinkedInCertification() {
		if (!cert) return;
		const url = encodeURIComponent(window.location.href);
		const issueDate = cert.issuedAt ? new Date(cert.issuedAt) : new Date();
		const year = issueDate.getFullYear();
		const month = issueDate.getMonth() + 1;
		const link = `https://www.linkedin.com/profile/add?startTask=CERTIFICATION_NAME&name=${encodeURIComponent(cert.trackTitle + ' Specialization')}&organizationName=${encodeURIComponent('NextWork RPL AI')}&issueYear=${year}&issueMonth=${month}&certUrl=${url}&certId=${encodeURIComponent(cert.certificateId || '')}`;
		window.open(link, '_blank');
	}

	function shareTwitter() {
		if (!cert) return;
		const url = encodeURIComponent(window.location.href);
		const text = encodeURIComponent(`I earned the ${cert.trackTitle} Specialization Certificate on @NextWork!\n\nVerified Certificate ID: ${cert.certificateId}\n`);
		window.open(`https://twitter.com/intent/tweet?text=${text}&url=${url}`, '_blank', 'width=600,height=400');
	}

	function copyMarkdownBadge() {
		const badgeMarkdown = `[![NextWork Certified: ${cert?.trackTitle || 'Track'}](${window.location.origin}/api/badge/cert/${data.certificateId})](${window.location.href})`;
		navigator.clipboard.writeText(badgeMarkdown);
		toast.success('Markdown badge untuk GitHub README berhasil disalin!');
	}
</script>

<svelte:head>
	<title>{cert ? `${cert.trackTitle} - Certificate` : 'Specialization Certificate'} | NextWork</title>
	{#if cert}
		<meta name="description" content="Verified Specialization Certificate awarded to {cert.recipientName} for completing all milestones on NextWork." />
		<meta property="og:title" content="{cert.trackTitle} - Specialization Certificate" />
		<meta property="og:description" content="Verified Specialization Certificate awarded to {cert.recipientName} on NextWork Technical Authority." />
		<meta property="og:type" content="article" />
		<meta property="og:site_name" content="NextWork RPL AI" />
		<meta property="og:image" content="https://rpl-ai-curriculum.couple-romance.workers.dev/api/og/cert/{data.certificateId}.svg" />
		<meta property="og:image:width" content="1200" />
		<meta property="og:image:height" content="630" />
		<meta property="og:image:type" content="image/svg+xml" />
		<meta name="twitter:card" content="summary_large_image" />
		<meta name="twitter:image" content="https://rpl-ai-curriculum.couple-romance.workers.dev/api/og/cert/{data.certificateId}.svg" />
		<meta name="twitter:title" content="{cert.trackTitle} - Specialization Certificate" />
		<meta name="twitter:description" content="Verified Specialization Certificate awarded to {cert.recipientName}." />
	{/if}
</svelte:head>

<div class="cert-page-container">
	<!-- Top Navigation Actions -->
	<div class="cert-nav-bar no-print">
		<a href="/projects" class="btn-back">
			← Kembali ke Katalog Proyek & Tracks
		</a>
		<div class="cert-actions">
			<button class="btn-action" onclick={copyMarkdownBadge} title="Salin badge markdown untuk ditaruh di README GitHub">
				📋 GitHub Badge
			</button>
			<button class="btn-action" onclick={addLinkedInCertification} title="Add directly to your LinkedIn profile Licenses & Certifications">
				💼 Add to LinkedIn Profile
			</button>
			<button class="btn-action" onclick={shareLinkedInFeed} title="Share certificate to LinkedIn feed">
				🌐 LinkedIn Post
			</button>
			<button class="btn-action" onclick={shareTwitter} title="Share certificate to X">
				𝕏 Share
			</button>
			<button class="btn-action" onclick={handleShare}>
				🔗 Salin Link
			</button>
			<button class="btn-action btn-print" onclick={handlePrint}>
				🖨️ Cetak / PDF
			</button>
		</div>
	</div>

	{#if cert}
		<!-- Physical Certificate Canvas / Sheet -->
		<div class="certificate-sheet">
			<div class="cert-inner-frame">
				<!-- Top Header & Brand -->
				<header class="cert-header">
					<div class="brand-crest">
						<span class="crest-icon">⚡</span>
						<span class="crest-text">NEXTWORK ACADEMY</span>
					</div>
					<div class="cert-type-title">CERTIFICATE OF SPECIALIZATION</div>
					<div class="cert-subtitle">Tamper-Proof Architectural Engineering Credential</div>
				</header>

				<!-- Recipient Statement -->
				<div class="cert-body">
					<p class="cert-intro">This is to officially certify that</p>
					<h1 class="recipient-name">{cert.recipientName}</h1>
					<p class="recipient-handle">@{cert.username}</p>

					<p class="cert-declaration">
						has successfully completed and proven all real-world architectural milestones, system implementations, and verified deliverables for the comprehensive specialization track:
					</p>

					<div class="track-focus-box">
						<div class="track-category-tag">{cert.category.toUpperCase()} SPECIALIZATION</div>
						<h2 class="track-title-text">{cert.trackTitle}</h2>
						<p class="track-desc-text">{cert.trackDescription}</p>
					</div>

					<!-- Completed Proved Projects Badges -->
					<div class="projects-proven-wrap">
						<div class="projects-label">Verified Projects Built & Proven:</div>
						<div class="projects-pills">
							{#each cert.projectSlugs as slug}
								<span class="project-pill">✓ {slug.replace(/-/g, ' ').toUpperCase()}</span>
							{/each}
						</div>
					</div>
				</div>

				<!-- Verification Seal & Signatures Footer -->
				<footer class="cert-footer">
					<div class="footer-col seal-col">
						<div class="golden-seal">
							<span class="seal-star">★</span>
							<span class="seal-legend">VERIFIED<br />NEXTWORK</span>
						</div>
					</div>

					<div class="footer-col meta-col">
						<div class="cert-meta-item">
							<span class="meta-label">Credential ID:</span>
							<span class="meta-val"><code>{cert.certificateId}</code></span>
						</div>
						<div class="cert-meta-item">
							<span class="meta-label">Issued Date:</span>
							<span class="meta-val">{formatDate(cert.completedAt)}</span>
						</div>
						<div class="cert-meta-item">
							<span class="meta-label">Authority:</span>
							<span class="meta-val">NextWork Learning Verification Engine</span>
						</div>
					</div>

					<div class="footer-col sig-col">
						<div class="signature-line">
							<span class="sig-name">Ant Joshua</span>
							<span class="sig-title">Curriculum Director</span>
						</div>
					</div>
				</footer>
			</div>
		</div>
	{:else}
		<div class="not-found-card">
			<h2>Sertifikat Tidak Ditemukan</h2>
			<p>ID sertifikat spesialisasi tidak valid atau belum pernah diterbitkan.</p>
			<a href="/projects" class="btn-return">Lihat Proyek & Tracks Tersedia →</a>
		</div>
	{/if}
</div>

<style>
	.cert-page-container {
		max-width: 960px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.cert-nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.btn-back {
		color: #1e3a5f;
		font-weight: 600;
		font-size: 0.88rem;
		text-decoration: none;
	}

	.cert-actions {
		display: flex;
		gap: 0.5rem;
	}

	.btn-action {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.45rem 0.95rem;
		border-radius: 6px;
		font-size: 0.84rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-action:hover {
		background: #f8f6f1;
	}

	.btn-print {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
	}

	.btn-print:hover {
		background: #142841;
	}

	/* Certificate Canvas */
	.certificate-sheet {
		background: #ffffff;
		border: 4px double #ded8cc;
		border-radius: 12px;
		padding: 18px;
		box-shadow: 0 4px 20px rgba(0, 0, 0, 0.06);
	}

	.cert-inner-frame {
		border: 2px solid #1e3a5f;
		border-radius: 8px;
		padding: 3rem 2.5rem 2.5rem;
		background: #fdfdfc;
		text-align: center;
		display: flex;
		flex-direction: column;
		align-items: center;
	}

	.brand-crest {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		background: #1e3a5f;
		color: #ffffff;
		padding: 4px 14px;
		border-radius: 999px;
		font-size: 0.75rem;
		font-weight: 700;
		letter-spacing: 1.5px;
		margin-bottom: 1.25rem;
	}

	.cert-type-title {
		font-size: 1.6rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 2px;
		margin-bottom: 0.25rem;
	}

	.cert-subtitle {
		font-size: 0.82rem;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 1px;
		margin-bottom: 2rem;
	}

	.cert-body {
		max-width: 680px;
		margin: 0 auto;
	}

	.cert-intro {
		font-size: 0.95rem;
		color: #64748b;
		margin-bottom: 0.5rem;
	}

	.recipient-name {
		font-size: 2.25rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.2rem;
		text-decoration: underline;
		text-decoration-color: #b8860b;
		text-underline-offset: 6px;
	}

	.recipient-handle {
		font-size: 0.88rem;
		color: #64748b;
		font-family: monospace;
		margin-bottom: 1.5rem;
	}

	.cert-declaration {
		font-size: 0.92rem;
		line-height: 1.6;
		color: #334155;
		margin-bottom: 1.5rem;
	}

	.track-focus-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem 1.5rem;
		margin-bottom: 1.5rem;
	}

	.track-category-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		letter-spacing: 1px;
		margin-bottom: 0.25rem;
	}

	.track-title-text {
		font-size: 1.4rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.4rem;
	}

	.track-desc-text {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0;
	}

	.projects-proven-wrap {
		margin-bottom: 2.5rem;
	}

	.projects-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		margin-bottom: 0.5rem;
	}

	.projects-pills {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		justify-content: center;
	}

	.project-pill {
		background: #e2e8f0;
		border: 1px solid #cbd5e1;
		color: #1e293b;
		font-size: 0.72rem;
		font-weight: 600;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	/* Footer Seal & Signatures */
	.cert-footer {
		width: 100%;
		border-top: 1px solid #ded8cc;
		padding-top: 1.75rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		flex-wrap: wrap;
		gap: 1.5rem;
	}

	.golden-seal {
		width: 72px;
		height: 72px;
		border-radius: 50%;
		border: 2px dashed #b8860b;
		background: #fdf6e2;
		color: #b8860b;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		font-size: 0.62rem;
		font-weight: 800;
		text-align: center;
		line-height: 1.1;
	}

	.seal-star {
		font-size: 1rem;
		margin-bottom: 2px;
	}

	.meta-col {
		text-align: left;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.cert-meta-item {
		font-size: 0.75rem;
		color: #64748b;
	}

	.meta-label {
		font-weight: 600;
		margin-right: 4px;
	}

	.meta-val {
		color: #1e3a5f;
		font-weight: 500;
	}

	.signature-line {
		display: flex;
		flex-direction: column;
		align-items: center;
		border-top: 1px solid #334155;
		padding-top: 0.4rem;
		min-width: 140px;
	}

	.sig-name {
		font-weight: 700;
		font-size: 0.88rem;
		color: #1e3a5f;
	}

	.sig-title {
		font-size: 0.72rem;
		color: #64748b;
	}

	.not-found-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 3rem 2rem;
		text-align: center;
	}

	.btn-return {
		display: inline-block;
		margin-top: 1rem;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.6rem 1.2rem;
		border-radius: 6px;
		text-decoration: none;
		font-weight: 600;
	}

	@media print {
		.no-print {
			display: none !important;
		}
		body {
			background: #ffffff !important;
		}
		.cert-page-container {
			padding: 0 !important;
			max-width: 100% !important;
		}
		.certificate-sheet {
			border: 2px solid #000 !important;
			box-shadow: none !important;
			padding: 0 !important;
			page-break-inside: avoid;
		}
	}
</style>
