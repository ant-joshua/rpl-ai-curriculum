<script lang="ts">
	import { goto } from '$app/navigation';
	import { browser } from '$app/environment';

	let { data } = $props();
	let documents = $derived(data.documents);
	let stats = $derived(data.stats);
	let activeCategory = $state(data.activeCategory || 'all');
	let searchVal = $state(data.searchQuery || '');

	const categories = [
		{ id: 'all', label: 'All Domains', icon: '🌐' },
		{ id: 'cloud', label: 'Cloud Architecture', icon: '☁️' },
		{ id: 'cybersecurity', label: 'Cybersecurity', icon: '🛡️' },
		{ id: 'ai', label: 'AI & Agents', icon: '🤖' },
		{ id: 'devops', label: 'DevOps & SRE', icon: '⚙️' },
		{ id: 'software', label: 'Software & Systems', icon: '💻' },
		{ id: 'data', label: 'Data Engineering', icon: '📊' },
	];

	function formatDate(iso: string) {
		try {
			const d = new Date(iso);
			return d.toLocaleDateString('id-ID', {
				day: 'numeric',
				month: 'short',
				year: 'numeric',
			});
		} catch {
			return iso;
		}
	}

	function handleFilter(catId: string) {
		activeCategory = catId;
		applyQuery();
	}

	function handleSearch(e: SubmitEvent | KeyboardEvent) {
		if (e instanceof KeyboardEvent && e.key !== 'Enter') return;
		e.preventDefault();
		applyQuery();
	}

	function applyQuery() {
		if (!browser) return;
		const params = new URLSearchParams();
		if (activeCategory !== 'all') params.set('category', activeCategory);
		if (searchVal.trim()) params.set('search', searchVal.trim());
		goto(`/portfolio?${params.toString()}`, { keepFocus: true, noScroll: true });
	}
</script>

<svelte:head>
	<title>Verified Proof of Work Directory | NextWork Showcase</title>
</svelte:head>

<div class="showcase-page">
	<!-- Top Bar -->
	<header class="showcase-header">
		<div class="header-content">
			<div class="header-badge">
				<span class="badge-dot">●</span>
				<span>NEXTWORK VERIFIED DIRECTORY</span>
			</div>
			<h1 class="header-title">Proof of Work Showcase</h1>
			<p class="header-subtitle">
				Explore production-ready architectures and hands-on artifacts built, tested, and verified by NextWork engineers.
			</p>
		</div>

		<!-- Global Metrics Shelf -->
		<div class="metrics-shelf">
			<div class="metric-card">
				<span class="metric-val">{stats.totalDocuments || documents.length}</span>
				<span class="metric-label">Verified Artifacts</span>
			</div>
			<div class="metric-card">
				<span class="metric-val">{stats.totalBuilders || 1}</span>
				<span class="metric-label">Engineers & Builders</span>
			</div>
			<div class="metric-card highlight">
				<span class="metric-val">100%</span>
				<span class="metric-label">Deliverable Audited</span>
			</div>
		</div>
	</header>

	<!-- Search & Filter Controls -->
	<section class="controls-section">
		<div class="search-form-row">
			<form onsubmit={handleSearch} class="search-form">
				<span class="search-icon">🔍</span>
				<input
					type="text"
					bind:value={searchVal}
					placeholder="Search artifacts, skills (AWS, Docker, RAG, Terraform), or architecture..."
					class="search-input"
				/>
				<button type="submit" class="btn-search">Search</button>
			</form>
			<a href="/projects" class="btn-build-cta">
				⚡ Build a Project
			</a>
		</div>

		<!-- Category Filter Pills -->
		<div class="category-pills-bar">
			{#each categories as cat}
				{@const count = cat.id === 'all' ? (stats.totalDocuments || documents.length) : (stats.categoryCounts?.[cat.id] || 0)}
				<button
					type="button"
					class="pill-btn"
					class:active={activeCategory === cat.id}
					onclick={() => handleFilter(cat.id)}
				>
					<span class="pill-icon">{cat.icon}</span>
					<span class="pill-label">{cat.label}</span>
					{#if count > 0}
						<span class="pill-count">{count}</span>
					{/if}
				</button>
			{/each}
		</div>
	</section>

	<!-- Artifacts Grid -->
	<section class="artifacts-section">
		{#if documents.length > 0}
			<div class="artifacts-grid">
				{#each documents as doc}
					<article class="artifact-card">
						<div class="card-top">
							<span class="cat-tag">{doc.category.toUpperCase()}</span>
							<div class="verified-seal">
								<span class="seal-icon">✓</span>
								<span class="seal-text">VERIFIED</span>
							</div>
						</div>

						<h2 class="card-title">
							<a href={doc.documentUrl} class="title-link">{doc.title}</a>
						</h2>

						<p class="card-summary">
							{doc.architectureSummary || 'Verified engineering solution implementing core architecture requirements.'}
						</p>

						<!-- Skills Gained Badges -->
						<div class="skills-list">
							{#each (doc.skillsGained || []).slice(0, 3) as skill}
								<span class="skill-tag">✓ {skill}</span>
							{/each}
							{#if (doc.skillsGained || []).length > 3}
								<span class="skill-tag more">+{doc.skillsGained.length - 3}</span>
							{/if}
						</div>

						<!-- Card Footer with Author and CTA -->
						<div class="card-footer">
							<a href={doc.profileUrl} class="author-block">
								<div class="author-avatar">
									{#if doc.author?.avatar}
										<img src={doc.author.avatar} alt={doc.author.displayName} />
									{:else}
										<span>{(doc.author?.displayName || 'B').charAt(0).toUpperCase()}</span>
									{/if}
								</div>
								<div class="author-meta">
									<div class="author-name">{doc.author?.displayName}</div>
									<div class="author-date">@{doc.author?.username} • {formatDate(doc.createdAt)}</div>
								</div>
							</a>

							<a href={doc.documentUrl} class="btn-view-doc">
								View Case Study →
							</a>
						</div>
					</article>
				{/each}
			</div>
		{:else}
			<div class="empty-showcase">
				<div class="empty-icon">📁</div>
				<h3 class="empty-title">Belum Ada Dokumen Portofolio yang Cocok</h3>
				<p class="empty-desc">
					Tidak ada bukti proyek yang sesuai dengan filter pencarian ini. Jadilah yang pertama membangun dan mempublikasikan solusinya!
				</p>
				<a href="/projects" class="btn-primary-build">
					Mulai Proyek Pertama Anda →
				</a>
			</div>
		{/if}
	</section>
</div>

<style>
	.showcase-page {
		max-width: 1200px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	/* Header */
	.showcase-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		gap: 2rem;
		margin-bottom: 2.5rem;
		flex-wrap: wrap;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 2rem;
	}

	.header-content {
		max-width: 640px;
	}

	.header-badge {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 3px 10px;
		border-radius: 999px;
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.8px;
		margin-bottom: 0.75rem;
	}

	.badge-dot {
		color: #2d7a4f;
		font-size: 0.8rem;
	}

	.header-title {
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		letter-spacing: -0.5px;
	}

	.header-subtitle {
		font-size: 0.95rem;
		line-height: 1.55;
		color: #4a5568;
		margin: 0;
	}

	.metrics-shelf {
		display: flex;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.metric-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem 1.25rem;
		display: flex;
		flex-direction: column;
		min-width: 120px;
	}

	.metric-card.highlight {
		border-color: #2d7a4f;
		background: #f0fdf4;
	}

	.metric-val {
		font-size: 1.5rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.metric-card.highlight .metric-val {
		color: #2d7a4f;
	}

	.metric-label {
		font-size: 0.72rem;
		font-weight: 600;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		margin-top: 2px;
	}

	/* Controls */
	.controls-section {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
		margin-bottom: 2.5rem;
	}

	.search-form-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.search-form {
		flex: 1;
		max-width: 720px;
		display: flex;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 4px 6px 4px 14px;
	}

	.search-icon {
		font-size: 0.95rem;
		margin-right: 8px;
	}

	.search-input {
		flex: 1;
		border: none;
		outline: none;
		font-size: 0.9rem;
		color: #1a202c;
		font-family: inherit;
	}

	.btn-search {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1.1rem;
		font-size: 0.82rem;
		font-weight: 600;
		cursor: pointer;
	}

	.btn-search:hover {
		background: #142841;
	}

	.btn-build-cta {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #24633f;
		border-radius: 8px;
		padding: 0.65rem 1.25rem;
		font-size: 0.86rem;
		font-weight: 700;
		text-decoration: none;
		transition: background 0.15s ease;
	}

	.btn-build-cta:hover {
		background: #24633f;
	}

	/* Category Pills Bar */
	.category-pills-bar {
		display: flex;
		gap: 0.5rem;
		overflow-x: auto;
		padding-bottom: 4px;
	}

	.pill-btn {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 999px;
		padding: 0.45rem 0.95rem;
		font-size: 0.82rem;
		font-weight: 600;
		color: #4a5568;
		cursor: pointer;
		white-space: nowrap;
		transition: all 0.15s ease;
	}

	.pill-btn:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
		background: #f8f6f1;
	}

	.pill-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.pill-count {
		font-size: 0.72rem;
		background: rgba(0, 0, 0, 0.08);
		padding: 1px 6px;
		border-radius: 10px;
	}

	.pill-btn.active .pill-count {
		background: rgba(255, 255, 255, 0.25);
		color: #ffffff;
	}

	/* Artifacts Grid */
	.artifacts-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
		gap: 1.5rem;
	}

	.artifact-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 10px;
		padding: 1.4rem;
		display: flex;
		flex-direction: column;
		box-shadow: 0 2px 6px rgba(0, 0, 0, 0.03);
		transition: transform 0.15s ease, border-color 0.15s ease;
	}

	.artifact-card:hover {
		border-color: #1e3a5f;
		transform: translateY(-2px);
	}

	.card-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.cat-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 2px 8px;
		border-radius: 4px;
		letter-spacing: 0.5px;
	}

	.verified-seal {
		display: inline-flex;
		align-items: center;
		gap: 4px;
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		padding: 2px 7px;
		border-radius: 4px;
		border: 1px solid #b8e2c8;
	}

	.card-title {
		font-size: 1.15rem;
		font-weight: 700;
		margin: 0 0 0.5rem;
		line-height: 1.35;
	}

	.title-link {
		color: #1e3a5f;
		text-decoration: none;
	}

	.title-link:hover {
		text-decoration: underline;
	}

	.card-summary {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1rem;
		flex: 1;
		display: -webkit-box;
		-webkit-line-clamp: 3;
		-webkit-box-orient: vertical;
		overflow: hidden;
	}

	.skills-list {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		margin-bottom: 1.25rem;
	}

	.skill-tag {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.72rem;
		font-weight: 600;
		padding: 2px 7px;
		border-radius: 4px;
	}

	.skill-tag.more {
		background: #ded8cc;
		color: #4a5568;
	}

	.card-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 1px solid #f1eee7;
		padding-top: 0.85rem;
		gap: 0.75rem;
	}

	.author-block {
		display: flex;
		align-items: center;
		gap: 8px;
		text-decoration: none;
	}

	.author-avatar {
		width: 32px;
		height: 32px;
		border-radius: 50%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.85rem;
		font-weight: 700;
		overflow: hidden;
		flex-shrink: 0;
	}

	.author-avatar img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}

	.author-name {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		line-height: 1.1;
	}

	.author-date {
		font-size: 0.7rem;
		color: #718096;
		margin-top: 1px;
	}

	.btn-view-doc {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
		white-space: nowrap;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.75rem;
		border-radius: 5px;
		transition: all 0.15s ease;
	}

	.btn-view-doc:hover {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.empty-showcase {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 10px;
		padding: 3.5rem 2rem;
		text-align: center;
		max-width: 540px;
		margin: 2rem auto;
	}

	.empty-icon {
		font-size: 2.5rem;
		margin-bottom: 0.75rem;
	}

	.empty-title {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.empty-desc {
		font-size: 0.88rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1.5rem;
	}

	.btn-primary-build {
		display: inline-block;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.65rem 1.4rem;
		border-radius: 6px;
		text-decoration: none;
		font-weight: 600;
		font-size: 0.88rem;
	}
</style>
