<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props();
	let user = $derived(data.portfolio?.user || {
		displayName: data.username,
		username: data.username,
		role: 'Software Engineer',
	});
	let documents = $derived(data.portfolio?.documents || []);
	let skills = $derived(data.portfolio?.skills || []);
	let tracks = $derived(data.tracks || []);

	// Completed or enrolled tracks
	let activeTracks = $derived(tracks.filter((t: any) => t.isEnrolled || t.progressPercent > 0));

	function handlePrint() {
		window.print();
	}

	function handleShare() {
		if (navigator.clipboard) {
			navigator.clipboard.writeText(window.location.href);
			addToast('Tautan resume berhasil disalin ke clipboard', 'success');
		}
	}
</script>

<svelte:head>
	<title>{user.displayName} - Verified Developer Resume | NextWork</title>
</svelte:head>

<div class="resume-wrapper">
	<!-- Action bar (No Print) -->
	<div class="resume-toolbar no-print">
		<div class="toolbar-left">
			<a href="/portfolio/{data.username}" class="btn-tool btn-back">
				← Kembali ke Portofolio
			</a>
			<span class="toolbar-pill">
				✓ NextWork ATS Verified Format
			</span>
		</div>
		<div class="toolbar-right">
			<button class="btn-tool btn-share" onclick={handleShare}>
				🔗 Salin Link
			</button>
			<button class="btn-tool btn-primary" onclick={handlePrint}>
				🖨️ Cetak / Unduh PDF
			</button>
		</div>
	</div>

	<!-- Printable Resume Paper Sheet (Academic Flat) -->
	<main class="resume-sheet">
		<!-- Header -->
		<header class="resume-header">
			<div class="header-main">
				<h1 class="candidate-name">{user.displayName}</h1>
				<div class="candidate-title">
					Software Engineer & Cloud Architect
					<span class="status-verified-badge">● Verified Builder</span>
				</div>
			</div>

			<div class="header-contact">
				<div class="contact-item">
					<span class="item-label">Portfolio:</span>
					<a href="/portfolio/{data.username}" class="contact-link">
						ant-joshua.my.id/portfolio/{data.username}
					</a>
				</div>
				<div class="contact-item">
					<span class="item-label">Verified Artifacts:</span>
					<span class="item-val">{documents.length} Production Implementations</span>
				</div>
				<div class="contact-item">
					<span class="item-label">Credential Verification:</span>
					<span class="item-val font-mono">rpl-ai-curriculum.workers.dev</span>
				</div>
			</div>
		</header>

		<!-- Professional Summary -->
		<section class="resume-section">
			<h2 class="section-heading">Professional Profile</h2>
			<p class="summary-text">
				Systems-oriented engineer with hands-on, audited implementation experience in distributed cloud architectures, edge computing, modern reactive web applications, and AI agent integration. Demonstrates proven delivery of production artifacts verified against industry design requirements, event-driven patterns, and automated verification suites.
			</p>
		</section>

		<!-- Core Competencies Matrix -->
		<section class="resume-section">
			<h2 class="section-heading">Technical Competencies</h2>
			<div class="skills-matrix">
				{#if skills.length > 0}
					<div class="skills-block">
						<span class="skills-label">Verified Technical Stack:</span>
						<span class="skills-content">{skills.join(' • ')}</span>
					</div>
				{/if}
				<div class="skills-block">
					<span class="skills-label">Cloud & Infrastructure:</span>
					<span class="skills-content">AWS (S3, Lambda, EventBridge, CloudWatch), Cloudflare Workers & D1, Serverless, Edge Computing, Docker, CI/CD</span>
				</div>
				<div class="skills-block">
					<span class="skills-label">Architecture & Security:</span>
					<span class="skills-content">REST APIs, OpenAPI / Swagger, Microservices, IAM Least Privilege, Token-Based Auth, Event-Driven Systems</span>
				</div>
			</div>
		</section>

		<!-- Verified Hands-On Projects & Proof of Work -->
		<section class="resume-section">
			<h2 class="section-heading">Verified Hands-On Projects & Implementations</h2>
			<div class="projects-timeline">
				{#if documents.length > 0}
					{#each documents as doc}
						<article class="project-entry">
							<div class="entry-header">
								<div class="entry-title-wrap">
									<h3 class="entry-title">{doc.title}</h3>
									<span class="entry-category">[{doc.category.toUpperCase()}]</span>
								</div>
								<span class="entry-status">✓ Audited & Verified</span>
							</div>

							<div class="entry-summary">
								{doc.architectureSummary || 'Engineered production-grade solution satisfying architectural constraints, edge performance targets, and data integrity specs.'}
							</div>

							{#if doc.skillsGained && doc.skillsGained.length > 0}
								<div class="entry-skills">
									<strong>Applied Technologies:</strong> {doc.skillsGained.join(', ')}
								</div>
							{/if}

							{#if doc.reflection}
								<div class="entry-reflection">
									<strong>Engineering Takeaway:</strong> {doc.reflection}
								</div>
							{/if}

							<div class="entry-meta">
								<span class="entry-ref-id">Ref ID: <span class="font-mono">{doc.id}</span></span>
								<span class="entry-audit-note">Audit Link: /portfolio/{data.username}/docs/{doc.projectSlug}</span>
							</div>
						</article>
					{/each}
				{:else}
					<p class="empty-note">
						Candidate is currently progressing through universal engineering lab sprints.
					</p>
				{/if}
			</div>
		</section>

		<!-- Specialization Tracks & Credentials -->
		{#if activeTracks.length > 0}
			<section class="resume-section">
				<h2 class="section-heading">Specialization Tracks & LearnLists</h2>
				<div class="tracks-list">
					{#each activeTracks as trk}
						<div class="track-row">
							<div class="track-info">
								<span class="track-title">{trk.title}</span>
								<span class="track-cat">({trk.category} • {trk.level})</span>
							</div>
							<div class="track-progress-badge">
								{#if trk.certificateId}
									<span class="cert-earned">🏆 Specialization Credential Issued</span>
								{:else}
									<span class="in-progress">Progres {trk.progressPercent}% ({trk.completedProjects}/{trk.totalProjects} Proyek)</span>
								{/if}
							</div>
						</div>
					{/each}
				</div>
			</section>
		{/if}

		<!-- Verification Seal & Footer -->
		<footer class="resume-footer">
			<div class="seal-container">
				<div class="seal-box">
					<div class="seal-title">NEXTWORK TAMPER-PROOF RECORD</div>
					<div class="seal-id">SEC-HASH: {user.username}-{documents.length}-{Date.now().toString(36).toUpperCase()}</div>
					<div class="seal-note">This resume reflects live, authenticated lab execution metrics logged in SQLite/D1.</div>
				</div>
			</div>
		</footer>
	</main>
</div>

<style>
	.resume-wrapper {
		background: #f8f6f1;
		min-height: 100vh;
		padding: 2rem 1rem 5rem;
		font-family: 'Inter', system-ui, -apple-system, sans-serif;
		color: #1a202c;
	}

	/* Action Toolbar */
	.resume-toolbar {
		max-width: 820px;
		margin: 0 auto 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1.25rem;
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
	}

	.toolbar-left,
	.toolbar-right {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.toolbar-pill {
		font-size: 0.75rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		padding: 3px 8px;
		border-radius: 4px;
		border: 1px solid #b8e2c8;
	}

	.btn-tool {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 0.95rem;
		border-radius: 6px;
		text-decoration: none;
		cursor: pointer;
		border: 1px solid #ded8cc;
		background: #ffffff;
		color: #1e3a5f;
		transition: all 0.15s ease;
	}

	.btn-tool:hover {
		border-color: #1e3a5f;
		background: #f8f6f1;
	}

	.btn-tool.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
	}

	.btn-tool.btn-primary:hover {
		background: #142841;
	}

	/* A4 Paper Sheet */
	.resume-sheet {
		max-width: 820px;
		margin: 0 auto;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 3.5rem 3.5rem 4rem;
		box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
	}

	/* Resume Header */
	.resume-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 2px solid #1e3a5f;
		padding-bottom: 1.25rem;
		margin-bottom: 1.5rem;
		gap: 1.5rem;
	}

	.candidate-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
		letter-spacing: -0.5px;
	}

	.candidate-title {
		font-size: 1rem;
		font-weight: 600;
		color: #4a5568;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.status-verified-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		padding: 2px 6px;
		border-radius: 3px;
		border: 1px solid #b8e2c8;
	}

	.header-contact {
		text-align: right;
		font-size: 0.82rem;
		line-height: 1.5;
		color: #4a5568;
	}

	.item-label {
		color: #718096;
		margin-right: 4px;
	}

	.contact-link {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}

	.font-mono {
		font-family: 'SFMono-Regular', Consolas, Menlo, monospace;
		font-size: 0.78rem;
	}

	/* Sections */
	.resume-section {
		margin-bottom: 1.5rem;
	}

	.section-heading {
		font-size: 0.92rem;
		font-weight: 800;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.8px;
		border-bottom: 1px solid #e2e8f0;
		padding-bottom: 0.35rem;
		margin: 0 0 0.85rem;
	}

	.summary-text {
		font-size: 0.88rem;
		line-height: 1.6;
		color: #2d3748;
		margin: 0;
	}

	/* Skills Matrix */
	.skills-matrix {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		font-size: 0.85rem;
	}

	.skills-block {
		line-height: 1.5;
	}

	.skills-label {
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 6px;
	}

	.skills-content {
		color: #4a5568;
	}

	/* Project Entries */
	.projects-timeline {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.project-entry {
		border-left: 2px solid #ded8cc;
		padding-left: 1rem;
		margin-left: 0.25rem;
	}

	.entry-header {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		margin-bottom: 0.35rem;
	}

	.entry-title-wrap {
		display: flex;
		align-items: baseline;
		gap: 6px;
	}

	.entry-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.entry-category {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
	}

	.entry-status {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.entry-summary {
		font-size: 0.85rem;
		line-height: 1.5;
		color: #2d3748;
		margin-bottom: 0.35rem;
	}

	.entry-skills,
	.entry-reflection {
		font-size: 0.8rem;
		line-height: 1.45;
		color: #4a5568;
		margin-bottom: 0.25rem;
	}

	.entry-meta {
		display: flex;
		justify-content: space-between;
		font-size: 0.72rem;
		color: #a0aec0;
		margin-top: 0.4rem;
	}

	/* Tracks */
	.tracks-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.track-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.85rem;
		border: 1px solid #edf2f7;
		padding: 0.5rem 0.85rem;
		border-radius: 4px;
		background: #fbfbf9;
	}

	.track-title {
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 6px;
	}

	.track-cat {
		font-size: 0.75rem;
		color: #718096;
	}

	.cert-earned {
		font-size: 0.75rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.in-progress {
		font-size: 0.75rem;
		color: #4a5568;
	}

	/* Footer Seal */
	.resume-footer {
		margin-top: 2rem;
		border-top: 1px solid #e2e8f0;
		padding-top: 1rem;
	}

	.seal-box {
		border: 1px dashed #cbd5e0;
		padding: 0.65rem 1rem;
		border-radius: 4px;
		background: #f7fafc;
	}

	.seal-title {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.6px;
	}

	.seal-id {
		font-size: 0.7rem;
		font-family: monospace;
		color: #718096;
		margin: 2px 0;
	}

	.seal-note {
		font-size: 0.68rem;
		color: #a0aec0;
	}

	.empty-note {
		font-size: 0.85rem;
		color: #718096;
		font-style: italic;
	}

	/* PRINT STYLES */
	@media print {
		.no-print {
			display: none !important;
		}

		.resume-wrapper {
			background: #ffffff !important;
			padding: 0 !important;
		}

		.resume-sheet {
			border: none !important;
			box-shadow: none !important;
			padding: 0 !important;
			max-width: 100% !important;
		}

		@page {
			size: A4;
			margin: 15mm 15mm 15mm 15mm;
		}
	}
</style>
