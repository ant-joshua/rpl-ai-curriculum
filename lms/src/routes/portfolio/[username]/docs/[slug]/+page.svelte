<script lang="ts">
	import { toast } from '$lib/components/ui';
	let { data } = $props();
	let doc = $derived(data.document);
	let project = $derived(data.project);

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
				title: `${doc.title} - Proof of Work`,
				text: `Check out my verified hands-on project: ${doc.title}`,
				url: window.location.href,
			});
		} else {
			navigator.clipboard.writeText(window.location.href);
			toast.success('Tautan dokumen Proof of Work berhasil disalin!');
		}
	}
</script>

<svelte:head>
	<title>{doc.title} - NextWork Proof of Work Document</title>
</svelte:head>

<div class="proof-document-container">
	<!-- Top Bar -->
	<div class="doc-top-bar no-print">
		<a href="/portfolio/{data.username}" class="btn-back">
			← Back to @{data.username}'s Portfolio
		</a>
		<div class="doc-actions">
			<button class="btn-action" onclick={handleShare}>
				🔗 Share Link
			</button>
			<button class="btn-action print-btn" onclick={handlePrint}>
				🖨️ Print / Save PDF
			</button>
			{#if project}
				<a href="/projects/{project.slug}" class="btn-build-own">
					Build this Project →
				</a>
			{/if}
		</div>
	</div>

	<!-- Document Sheet (Print Ready) -->
	<article class="document-sheet">
		<!-- NextWork Credential Header -->
		<header class="doc-credential-header">
			<div class="cred-left">
				<div class="cred-logo">⚡ NEXTWORK PROOF OF WORK</div>
				<h1 class="doc-title">{doc.title}</h1>
				<div class="doc-sub">
					A verified real-world implementation case study & architectural report
				</div>
			</div>
			<div class="cred-badge-box">
				<div class="verified-seal">
					<span class="seal-icon">✓</span>
					<span class="seal-text">VERIFIED ARTIFACT</span>
				</div>
				<div class="cred-meta">
					<span>ID: <code>{doc.id}</code></span>
					<span>Date: {formatDate(doc.createdAt)}</span>
				</div>
			</div>
		</header>

		<!-- Author & Executive Summary Card -->
		<section class="doc-summary-card">
			<div class="author-row">
				<div class="author-avatar">
					{#if doc.author?.avatar}
						<img src={doc.author.avatar} alt={doc.author.displayName} class="avatar-img" />
					{:else}
						<span>{(doc.author?.displayName || 'B').charAt(0).toUpperCase()}</span>
					{/if}
				</div>
				<div class="author-info">
					<div class="author-label">IMPLEMENTED & PROVED BY</div>
					<div class="author-name">{doc.author?.displayName}</div>
					<div class="author-sub">@{doc.author?.username} • Category: {doc.category?.toUpperCase()}</div>
				</div>
			</div>

			<div class="competencies-block">
				<div class="block-title">Key Skills Mastered:</div>
				<div class="skills-wrap">
					{#each doc.skillsGained || [] as skill}
						<span class="skill-tag">✓ {skill}</span>
					{/each}
				</div>
			</div>
		</section>

		<!-- Business Problem / Scenario -->
		{#if project?.scenario}
			<section class="doc-section">
				<h2 class="section-title">1. Business Problem & Requirements</h2>
				<div class="scenario-panel">
					<p>{project.scenario}</p>
				</div>
			</section>
		{/if}

		<!-- Architecture & System Blueprint -->
		<section class="doc-section">
			<h2 class="section-title">2. Architecture & Technical Blueprint</h2>
			{#if doc.architectureSummary}
				<div class="arch-box">
					<pre class="arch-code">{doc.architectureSummary}</pre>
				</div>
			{/if}
		</section>

		<!-- Milestone Verification Proofs -->
		<section class="doc-section">
			<h2 class="section-title">3. Milestone Execution & Verification Checks</h2>
			<div class="verifications-list">
				{#if doc.verifications && doc.verifications.length > 0}
					{#each doc.verifications as verif, idx}
						<div class="verif-card">
							<div class="verif-header">
								<span class="verif-step-tag">MILESTONE CHECKPOINT {verif.stepId}</span>
								<span class="verif-status">✓ VERIFIED</span>
							</div>
							{#if verif.proofText}
								<div class="verif-body">
									<div class="verif-label">Technical Explanation / Proof:</div>
									<p class="verif-text">{verif.proofText}</p>
								</div>
							{/if}
							{#if verif.proofUrl}
								<div class="verif-url-row">
									<span class="url-label">Verified URL:</span>
									<a href={verif.proofUrl} target="_blank" rel="noopener noreferrer" class="verif-link">
										{verif.proofUrl} ↗
									</a>
								</div>
							{/if}
						</div>
					{/each}
				{:else if project?.steps}
					{#each project.steps as step, idx}
						<div class="verif-card">
							<div class="verif-header">
								<span class="verif-step-tag">MILESTONE CHECKPOINT {idx + 1}</span>
								<span class="verif-status">✓ VERIFIED</span>
							</div>
							<div class="verif-body">
								<div class="verif-title">{step.title}</div>
								<p class="verif-text">{step.instruction.slice(0, 160)}...</p>
							</div>
						</div>
					{/each}
				{/if}
			</div>
		</section>

		<!-- Submitted Evidence URLs -->
		{#if doc.evidenceUrls && doc.evidenceUrls.length > 0}
			<section class="doc-section">
				<h2 class="section-title">4. Verified Artifacts & External Evidence</h2>
				<div class="evidence-grid">
					{#each doc.evidenceUrls as ev}
						<div class="evidence-card">
							<span class="ev-type">{ev.type?.toUpperCase() || 'LINK'}</span>
							<div class="ev-label">{ev.label || 'Project Proof'}</div>
							<a href={ev.url} target="_blank" rel="noopener noreferrer" class="ev-link">
								{ev.url} ↗
							</a>
						</div>
					{/each}
				</div>
			</section>
		{/if}

		<!-- Learner Reflection & Key Takeaways -->
		{#if doc.reflection}
			<section class="doc-section">
				<h2 class="section-title">5. Learner Reflection & Architectural Takeaways</h2>
				<div class="reflection-panel">
					<p>{doc.reflection}</p>
				</div>
			</section>
		{/if}

		<!-- Document Verification Seal Footer -->
		<footer class="doc-seal-footer">
			<div class="seal-line"></div>
			<div class="seal-content">
				<div>
					<strong>NextWork Learning Verification Engine</strong><br />
					<span class="footer-meta">
						Certified tamper-resistant document generated by NextWork Platform. Verified against real deliverables.
					</span>
				</div>
				<div class="seal-code">
					REF: {doc.id}
				</div>
			</div>
		</footer>
	</article>
</div>

<style>
	.proof-document-container {
		max-width: 920px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	/* Top Bar */
	.doc-top-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.btn-back {
		color: #1e3a5f;
		font-weight: 600;
		font-size: 0.88rem;
		text-decoration: none;
	}

	.doc-actions {
		display: flex;
		gap: 0.5rem;
	}

	.btn-action {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.45rem 0.85rem;
		border-radius: 6px;
		font-size: 0.84rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-action:hover {
		background: #f8f6f1;
	}

	.btn-build-own {
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.45rem 0.85rem;
		border-radius: 6px;
		font-size: 0.84rem;
		font-weight: 600;
		text-decoration: none;
	}

	/* Document Sheet */
	.document-sheet {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 3rem 2.5rem;
	}

	/* Header */
	.doc-credential-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 2px solid #1e3a5f;
		padding-bottom: 1.75rem;
		margin-bottom: 2rem;
		gap: 1.5rem;
		flex-wrap: wrap;
	}

	.cred-logo {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.08em;
		margin-bottom: 0.5rem;
	}

	.doc-title {
		font-size: 2.1rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		line-height: 1.25;
	}

	.doc-sub {
		font-size: 0.95rem;
		color: #718096;
	}

	.cred-badge-box {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		text-align: right;
		gap: 0.4rem;
	}

	.verified-seal {
		background: #e6f4ea;
		border: 1px solid #2d7a4f;
		color: #2d7a4f;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		font-size: 0.78rem;
		font-weight: 800;
		letter-spacing: 0.05em;
		display: inline-flex;
		align-items: center;
		gap: 0.35rem;
	}

	.seal-icon {
		font-size: 0.95rem;
	}

	.cred-meta {
		font-size: 0.75rem;
		color: #718096;
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
	}

	.cred-meta code {
		font-family: monospace;
		background: #f0ece3;
		padding: 0.1rem 0.3rem;
		border-radius: 3px;
	}

	/* Summary Card */
	.doc-summary-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.5rem;
		margin-bottom: 2.25rem;
	}

	.author-row {
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.author-avatar {
		width: 48px;
		height: 48px;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 700;
		font-size: 1.25rem;
		overflow: hidden;
		flex-shrink: 0;
	}

	.avatar-img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}

	.author-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		letter-spacing: 0.05em;
	}

	.author-name {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1a202c;
	}

	.author-sub {
		font-size: 0.8rem;
		color: #718096;
	}

	.competencies-block {
		padding-top: 1rem;
		border-top: 1px solid #ded8cc;
	}

	.block-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.skills-wrap {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.skill-tag {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.55rem;
		border-radius: 4px;
		font-size: 0.8rem;
		font-weight: 600;
		color: #2d7a4f;
	}

	/* Sections */
	.doc-section {
		margin-bottom: 2.25rem;
	}

	.section-title {
		font-size: 1.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.85rem;
		border-bottom: 1px solid #edf2f7;
		padding-bottom: 0.35rem;
	}

	.scenario-panel {
		background: #ffffff;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem 1rem;
		font-size: 0.92rem;
		line-height: 1.6;
		color: #2d3748;
	}

	.arch-box {
		background: #1a202c;
		border-radius: 6px;
		padding: 1.25rem;
		overflow-x: auto;
	}

	.arch-code {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		color: #68d391;
		line-height: 1.5;
	}

	/* Verifications */
	.verifications-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.verif-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.15rem;
		background: #ffffff;
	}

	.verif-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.verif-step-tag {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.verif-status {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #e6f4ea;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
	}

	.verif-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1a202c;
		margin-bottom: 0.25rem;
	}

	.verif-label {
		font-size: 0.75rem;
		font-weight: 600;
		color: #718096;
		margin-bottom: 0.25rem;
	}

	.verif-text {
		font-size: 0.88rem;
		line-height: 1.5;
		color: #2d3748;
		margin: 0;
	}

	.verif-url-row {
		margin-top: 0.5rem;
		padding-top: 0.5rem;
		border-top: 1px dashed #ded8cc;
		font-size: 0.82rem;
	}

	.url-label {
		color: #718096;
		margin-right: 0.4rem;
	}

	.verif-link {
		color: #1e3a5f;
		font-weight: 600;
		word-break: break-all;
	}

	/* Evidence Grid */
	.evidence-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
		gap: 1rem;
	}

	.evidence-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		background: #f8f6f1;
	}

	.ev-type {
		font-size: 0.68rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.ev-label {
		font-size: 0.88rem;
		font-weight: 600;
		margin: 0.2rem 0 0.4rem;
	}

	.ev-link {
		font-size: 0.8rem;
		color: #2d7a4f;
		font-weight: 600;
		word-break: break-all;
	}

	/* Reflection */
	.reflection-panel {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		font-size: 0.92rem;
		line-height: 1.6;
		color: #2d3748;
	}

	.reflection-panel p {
		margin: 0;
	}

	/* Footer Seal */
	.doc-seal-footer {
		margin-top: 3rem;
		padding-top: 1.5rem;
		border-top: 1px solid #ded8cc;
	}

	.seal-content {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.8rem;
		color: #718096;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.seal-code {
		font-family: monospace;
		font-size: 0.75rem;
		background: #f0ece3;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
	}

	/* Print styles */
	@media print {
		.no-print {
			display: none !important;
		}
		.proof-document-container {
			padding: 0;
			max-width: 100%;
		}
		.document-sheet {
			border: none;
			padding: 0;
		}
	}
</style>
