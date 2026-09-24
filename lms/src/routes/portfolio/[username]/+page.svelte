<script lang="ts">
	import { toast } from '$lib/components/ui';
	let { data } = $props();
	let portfolio = $derived(data.portfolio);

	function formatDate(iso: string) {
		try {
			const d = new Date(iso);
			return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
		} catch {
			return iso;
		}
	}

	function copyProfileLink() {
		navigator.clipboard.writeText(window.location.href);
		toast.success('Tautan portfolio berhasil disalin ke clipboard!');
	}

	function copyBadgeSnippet() {
		const origin = window.location.origin;
		const userHandle = portfolio?.user?.username || 'builder';
		const md = `[![NextWork Verified](${origin}/api/portfolio/${userHandle}/badge.svg)](${origin}/portfolio/${userHandle})`;
		navigator.clipboard.writeText(md);
		toast.success('Badge Markdown disalin! Tempelkan ke README GitHub Anda.');
	}
</script>

<svelte:head>
	<title>{portfolio?.user?.displayName || 'Learner'} - NextWork Portfolio</title>
</svelte:head>

<div class="portfolio-page">
	<!-- Learner Profile Header -->
	<header class="portfolio-header">
		<div class="header-left">
			<div class="avatar-large">
				{#if portfolio?.user?.avatar}
					<img src={portfolio.user.avatar} alt={portfolio.user.displayName} class="avatar-img" />
				{:else}
					<span>{(portfolio?.user?.displayName || 'B').charAt(0).toUpperCase()}</span>
				{/if}
			</div>
			<div class="user-meta">
				<div class="role-badge">VERIFIED BUILDER</div>
				<h1 class="user-name">{portfolio?.user?.displayName}</h1>
				<div class="user-handle">@{portfolio?.user?.username} • Bergabung sejak {formatDate(portfolio?.user?.joinedAt)}</div>
			</div>
		</div>

		<div class="header-right">
			<div class="stat-box">
				<span class="stat-number">{portfolio?.totalCompleted || 0}</span>
				<span class="stat-label">Projects Proved</span>
			</div>
			<div class="stat-box">
				<span class="stat-number">{portfolio?.skills?.length || 0}</span>
				<span class="stat-label">Verified Skills</span>
			</div>
			<button class="btn-share" onclick={copyProfileLink}>
				🔗 Share Portfolio
			</button>
			<button class="btn-badge" onclick={copyBadgeSnippet} title="Salin kode Markdown badge untuk README GitHub Anda">
				🛡️ GitHub Badge
			</button>
			<a href="/portfolio/{portfolio?.user?.username}/resume" class="btn-resume">
				📄 Dev Resume
			</a>
			<a href="/portfolio/{portfolio?.user?.username}/dossier" class="btn-dossier">
				🏛️ Recruiter Dossier
			</a>
		</div>
	</header>

	<!-- Verified Skills Matrix -->
	{#if portfolio?.skills && portfolio.skills.length > 0}
		<section class="skills-section">
			<h2 class="section-title">Verified Competencies & Skills</h2>
			<div class="skills-grid">
				{#each portfolio.skills as skill}
					<div class="skill-badge">
						<span class="skill-check">✓</span>
						<span>{skill}</span>
					</div>
				{/each}
			</div>
		</section>
	{/if}

	<!-- Proof of Work Documents -->
	<section class="docs-section">
		<div class="docs-header">
			<h2 class="section-title">Published Proof of Work Documents ({portfolio?.documents?.length || 0})</h2>
			<p class="section-subtitle">
				Setiap proyek divalidasi dengan arsitektur teknis nyata, cuplikan kode, dan artefak verifikasi.
			</p>
		</div>

		{#if !portfolio?.documents || portfolio.documents.length === 0}
			<div class="empty-docs">
				<span class="empty-icon">📂</span>
				<h3>Belum ada proyek yang diselesaikan</h3>
				<p>Mulai bangun proyek sekarang untuk menghasilkan Proof of Work terverifikasi pertama Anda.</p>
				<a href="/projects" class="btn-explore">Jelajahi Proyek Hands-on →</a>
			</div>
		{:else}
			<div class="docs-grid">
				{#each portfolio.documents as doc}
					<article class="doc-card">
						<div class="doc-header">
							<span class="doc-cat">{doc.category.toUpperCase()}</span>
							<span class="doc-date">{formatDate(doc.createdAt)}</span>
						</div>

						<h3 class="doc-title">
							<a href={doc.documentUrl}>{doc.title}</a>
						</h3>

						{#if doc.architectureSummary}
							<div class="doc-arch">
								<span class="arch-label">Architecture Blueprint:</span>
								<p class="arch-text">{doc.architectureSummary}</p>
							</div>
						{/if}

						<div class="doc-skills">
							{#each (doc.skillsGained || []).slice(0, 4) as sk}
								<span class="doc-skill-chip">{sk}</span>
							{/each}
						</div>

						<div class="doc-footer">
							<span class="evidence-pill">
								📎 {(doc.evidenceUrls || []).length} Verified Proofs
							</span>
							<a href={doc.documentUrl} class="btn-view-doc">
								Read Case Study →
							</a>
						</div>
					</article>
				{/each}
			</div>
		{/if}
	</section>
</div>

<style>
	.portfolio-page {
		max-width: 1100px;
		margin: 0 auto;
		padding: 2.5rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	/* Header */
	.portfolio-header {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2.25rem 2rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 2rem;
		margin-bottom: 2.5rem;
		flex-wrap: wrap;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 1.5rem;
	}

	.avatar-large {
		width: 72px;
		height: 72px;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 2rem;
		font-weight: 700;
		overflow: hidden;
		flex-shrink: 0;
	}

	.avatar-img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}

	.role-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #e6f4ea;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
		display: inline-block;
		margin-bottom: 0.35rem;
	}

	.user-name {
		font-size: 1.75rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.user-handle {
		font-size: 0.88rem;
		color: #718096;
	}

	.header-right {
		display: flex;
		align-items: center;
		gap: 1.5rem;
	}

	.stat-box {
		display: flex;
		flex-direction: column;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.6rem 1rem;
		border-radius: 6px;
	}

	.stat-number {
		font-size: 1.4rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.stat-label {
		font-size: 0.75rem;
		color: #718096;
		font-weight: 500;
	}

	.btn-share {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		padding: 0.7rem 1.1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 600;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-share:hover {
		background: #152942;
	}

	.btn-badge {
		background: #ffffff;
		color: #2d7a4f;
		border: 1px solid #2d7a4f;
		padding: 0.7rem 1.1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 600;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.btn-badge:hover {
		background: #f0fdf4;
	}

	.btn-resume {
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.7rem 1.1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 600;
		text-decoration: none;
		display: inline-flex;
		align-items: center;
		transition: all 0.15s ease;
	}

	.btn-resume:hover {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #152942;
	}

	.btn-dossier {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		padding: 0.7rem 1.1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 700;
		text-decoration: none;
		display: inline-flex;
		align-items: center;
		transition: all 0.15s ease;
	}

	.btn-dossier:hover {
		background: #142841;
	}

	/* Skills Section */
	.skills-section {
		margin-bottom: 2.5rem;
	}

	.section-title {
		font-size: 1.35rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.skills-grid {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.skill-badge {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.85rem;
		font-weight: 600;
		color: #2d3748;
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
	}

	.skill-check {
		color: #2d7a4f;
		font-weight: 800;
	}

	/* Docs Section */
	.docs-header {
		margin-bottom: 1.25rem;
	}

	.section-subtitle {
		font-size: 0.9rem;
		color: #718096;
		margin: 0.25rem 0 0;
	}

	.docs-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
		gap: 1.5rem;
	}

	.doc-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		transition: transform 0.15s ease, border-color 0.15s ease;
	}

	.doc-card:hover {
		transform: translateY(-2px);
		border-color: #1e3a5f;
	}

	.doc-header {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		margin-bottom: 0.5rem;
	}

	.doc-cat {
		font-weight: 700;
		color: #1e3a5f;
	}

	.doc-date {
		color: #718096;
	}

	.doc-title {
		font-size: 1.2rem;
		font-weight: 700;
		margin: 0 0 0.65rem;
		line-height: 1.35;
	}

	.doc-title a {
		color: #1e3a5f;
		text-decoration: none;
	}

	.doc-title a:hover {
		text-decoration: underline;
	}

	.doc-arch {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.5rem 0.75rem;
		border-radius: 0 4px 4px 0;
		margin-bottom: 0.85rem;
	}

	.arch-label {
		display: block;
		font-size: 0.7rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
	}

	.arch-text {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0.2rem 0 0;
		line-height: 1.4;
	}

	.doc-skills {
		display: flex;
		gap: 0.35rem;
		flex-wrap: wrap;
		margin-bottom: 1.25rem;
	}

	.doc-skill-chip {
		background: #f0ece3;
		color: #2d3748;
		font-size: 0.74rem;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
		font-weight: 500;
	}

	.doc-footer {
		margin-top: auto;
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 0.75rem;
		border-top: 1px solid #edf2f7;
	}

	.evidence-pill {
		font-size: 0.78rem;
		color: #718096;
		font-weight: 500;
	}

	.btn-view-doc {
		font-size: 0.82rem;
		font-weight: 600;
		color: #2d7a4f;
		text-decoration: none;
	}

	.empty-docs {
		background: #f8f6f1;
		border: 1px dashed #ded8cc;
		border-radius: 8px;
		padding: 3rem 1.5rem;
		text-align: center;
	}

	.empty-icon {
		font-size: 2.5rem;
		display: block;
		margin-bottom: 0.5rem;
	}

	.btn-explore {
		display: inline-block;
		margin-top: 1rem;
		padding: 0.6rem 1.2rem;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 6px;
		font-weight: 600;
		text-decoration: none;
		font-size: 0.88rem;
	}

	@media (max-width: 768px) {
		.portfolio-header {
			flex-direction: column;
			align-items: flex-start;
		}
		.header-right {
			width: 100%;
			justify-content: space-between;
		}
	}
</style>
