<script lang="ts">
	import { page } from '$app/state';
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			learnlists: any[];
			total: number;
			user: any;
			category: string;
			search: string;
		};
	}>();

	let searchQuery = $state(data.search || '');
	let activeCategory = $state(data.category || 'all');
	let bookmarkingSlug = $state<string | null>(null);

	const categories = [
		{ id: 'all', label: 'All LearnLists', icon: '⚡' },
		{ id: 'ai', label: 'AI & Machine Learning', icon: '🤖' },
		{ id: 'cloud', label: 'Cloud & Edge', icon: '☁️' },
		{ id: 'devops', label: 'DevOps & SRE', icon: '🛠️' },
		{ id: 'cybersecurity', label: 'Cyber Defense', icon: '🛡️' },
		{ id: 'software', label: 'Full-Stack Systems', icon: '💻' },
		{ id: 'data', label: 'Data Lakehouse', icon: '📊' },
	];

	function applyFilters(cat = activeCategory, q = searchQuery) {
		const params = new URLSearchParams();
		if (cat && cat !== 'all') params.set('category', cat);
		if (q && q.trim()) params.set('q', q.trim());
		goto(`/explore/learnlists?${params.toString()}`, { keepFocus: true, noScroll: true });
	}

	async function toggleBookmark(e: MouseEvent, slug: string) {
		e.stopPropagation();
		e.preventDefault();
		bookmarkingSlug = slug;
		try {
			const res = await fetch(`/api/learnlists/${slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'bookmark' }),
			});
			const json = await res.json();
			if (json.success) {
				const item = data.learnlists.find((l: any) => l.slug === slug);
				if (item) {
					item.isBookmarked = json.isBookmarked;
				}
				addToast(json.message, 'success');
			} else {
				addToast(json.error || 'Failed to update bookmark.', 'error');
			}
		} catch (err) {
			addToast('Network error updating bookmark.', 'error');
		} finally {
			bookmarkingSlug = null;
		}
	}
</script>

<svelte:head>
	<title>Explore LearnLists — Learn Anything by Building | NextWork</title>
	<meta name="description" content="Browse curated role-oriented LearnLists. Master AI, Cloud, SRE, and Fullstack engineering by building real-world projects." />
</svelte:head>

<div class="learnlists-page">
	<!-- Hero Section -->
	<header class="hero-section">
		<div class="hero-inner">
			<div class="hero-badge">
				<span class="badge-dot"></span>
				CURATED ROLE ROADMAPS
			</div>
			<h1 class="hero-title">Learn Anything by Building</h1>
			<p class="hero-desc">
				Step-by-step project playlists designed for modern software engineers. Build hands-on, generate verified portfolio evidence, and earn specialization credentials.
			</p>

			<!-- Search Bar -->
			<div class="search-box">
				<span class="search-icon">🔍</span>
				<input
					type="text"
					placeholder="Search tracks (e.g. Claude, AWS, Docker, Vector Search, OWASP)..."
					bind:value={searchQuery}
					oninput={() => applyFilters(activeCategory, searchQuery)}
				/>
				{#if searchQuery}
					<button class="clear-btn" onclick={() => { searchQuery = ''; applyFilters(activeCategory, ''); }}>✕</button>
				{/if}
			</div>

			<!-- Categories Horizontal Filter -->
			<div class="categories-bar">
				{#each categories as cat}
					<button
						class="cat-chip"
						class:active={activeCategory === cat.id}
						onclick={() => { activeCategory = cat.id; applyFilters(cat.id, searchQuery); }}
					>
						<span>{cat.icon}</span>
						<span>{cat.label}</span>
					</button>
				{/each}
			</div>
		</div>
	</header>

	<!-- Main Content Area -->
	<main class="content-wrapper">
		<div class="results-header">
			<div class="results-count">
				Showing <strong>{data.learnlists.length}</strong> LearnLists
			</div>
			<div class="links-quick">
				<a href="/explore/learnlists/create" class="btn-create-track">
					✨ Create Track with AI / Curate ➔
				</a>
				<a href="/explore/talent" class="btn-talent-directory">
					👥 Talent Directory
				</a>
				<a href="/projects" class="quick-link">📁 Browse Raw Projects</a>
				<a href="/portfolio" class="quick-link">🏆 Hall of Fame</a>
			</div>
		</div>

		{#if data.learnlists.length === 0}
			<div class="empty-state">
				<div class="empty-icon">📂</div>
				<h3>No LearnLists Found</h3>
				<p>Tidak ada LearnList yang cocok dengan pencarian "{searchQuery}". Coba kata kunci lain atau reset filter kategori.</p>
				<button class="btn-reset" onclick={() => { searchQuery = ''; activeCategory = 'all'; applyFilters('all', ''); }}>
					Reset All Filters
				</button>
			</div>
		{:else}
			<div class="learnlists-grid">
				{#each data.learnlists as item}
					<div class="learnlist-card" class:featured={item.isFeatured}>
						<!-- Top Card Header -->
						<div class="card-top">
							<div class="tags-row">
								<span class="tag-category">{item.category.toUpperCase()}</span>
								<span class="tag-level">{item.level}</span>
								{#if item.isFeatured}
									<span class="tag-featured">★ FEATURED</span>
								{/if}
							</div>
							<button
								class="bookmark-btn"
								class:bookmarked={item.isBookmarked}
								aria-label="Bookmark LearnList"
								disabled={bookmarkingSlug === item.slug}
								onclick={(e) => toggleBookmark(e, item.slug)}
							>
								{item.isBookmarked ? '❤️' : '🤍'}
							</button>
						</div>

						<!-- Title & Description -->
						<div class="card-body">
							<h2 class="card-title">
								<a href={`/explore/learnlists/${item.slug}`}>{item.title}</a>
							</h2>
							<p class="card-desc">{item.description}</p>
						</div>

						<!-- Meta Info Bar -->
						<div class="card-meta">
							<div class="meta-item">
								<span class="meta-icon">⏱️</span>
								<span>{item.estimatedHours} Hours</span>
							</div>
							<div class="meta-dot">·</div>
							<div class="meta-item">
								<span class="meta-icon">📦</span>
								<span>{item.totalProjects} Projects</span>
							</div>
							<div class="meta-dot">·</div>
							<div class="meta-item">
								<span class="meta-icon">🎓</span>
								<span>Certificate</span>
							</div>
						</div>

						<!-- Progress Bar if Enrolled -->
						{#if item.isEnrolled || item.completedProjects > 0}
							<div class="progress-container">
								<div class="progress-labels">
									<span class="progress-text">Progress: {item.completedProjects} of {item.totalProjects} completed</span>
									<span class="progress-percent">{item.progressPercent}%</span>
								</div>
								<div class="progress-bar-bg">
									<div class="progress-bar-fill" style={`width: ${item.progressPercent}%`}></div>
								</div>
							</div>
						{/if}

						<!-- Card Footer Action -->
						<div class="card-footer">
							<a href={`/explore/learnlists/${item.slug}`} class="btn-open-learnlist">
								{#if item.isCompleted}
									<span>View Verified Track</span>
									<span>✓</span>
								{:else if item.isEnrolled}
									<span>Continue Roadmap</span>
									<span>➔</span>
								{:else}
									<span>Start LearnList</span>
									<span>➔</span>
								{/if}
							</a>
						</div>
					</div>
				{/each}
			</div>
		{/if}
	</main>
</div>

<style>
	.learnlists-page {
		min-height: 100vh;
		background: #f8f6f1;
		color: #0f172a;
		padding-bottom: 5rem;
		font-family: 'Inter', -apple-system, sans-serif;
	}

	.hero-section {
		background: #ffffff;
		border-bottom: 2px solid #ded8cc;
		padding: 3.5rem 1.5rem 2.5rem;
	}

	.hero-inner {
		max-width: 960px;
		margin: 0 auto;
		text-align: center;
	}

	.hero-badge {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 999px;
		padding: 0.35rem 0.85rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 1.25rem;
	}

	.badge-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.75rem;
		line-height: 1.15;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 1rem;
		letter-spacing: -0.02em;
	}

	.hero-desc {
		font-size: 1.125rem;
		line-height: 1.6;
		color: #475569;
		max-width: 680px;
		margin: 0 auto 2rem;
	}

	.search-box {
		display: flex;
		align-items: center;
		background: #ffffff;
		border: 2px solid #0f172a;
		border-radius: 8px;
		padding: 0.6rem 1rem;
		max-width: 680px;
		margin: 0 auto 1.5rem;
	}

	.search-icon {
		margin-right: 0.75rem;
		font-size: 1.1rem;
		opacity: 0.6;
	}

	.search-box input {
		flex: 1;
		border: none;
		outline: none;
		font-size: 0.95rem;
		background: transparent;
		color: #0f172a;
	}

	.clear-btn {
		background: none;
		border: none;
		cursor: pointer;
		color: #64748b;
		font-weight: bold;
		padding: 0 0.25rem;
	}

	.categories-bar {
		display: flex;
		flex-wrap: wrap;
		justify-content: center;
		gap: 0.5rem;
		margin-top: 1rem;
	}

	.cat-chip {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.85rem;
		font-weight: 600;
		color: #334155;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.cat-chip:hover {
		border-color: #0f172a;
		background: #f1ede4;
	}

	.cat-chip.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.content-wrapper {
		max-width: 1140px;
		margin: 2.5rem auto 0;
		padding: 0 1.5rem;
	}

	.results-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		padding-bottom: 0.75rem;
		border-bottom: 1px solid #ded8cc;
	}

	.results-count {
		font-size: 0.9rem;
		color: #64748b;
	}

	.results-count strong {
		color: #0f172a;
	}

	.links-quick {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.btn-create-track {
		font-size: 0.8125rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.35rem 0.75rem;
		border: 1px solid #0f172a;
		text-decoration: none;
	}
	.btn-create-track:hover {
		background: #152943;
	}

	.btn-talent-directory {
		font-size: 0.8125rem;
		font-weight: 700;
		background: #ffffff;
		color: #1e3a5f;
		padding: 0.35rem 0.75rem;
		border: 1px solid #1e3a5f;
		text-decoration: none;
	}
	.btn-talent-directory:hover {
		background: #f8f6f1;
	}

	.quick-link {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.quick-link:hover {
		text-decoration: underline;
	}

	.learnlists-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
		gap: 1.5rem;
	}

	.learnlist-card {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		transition: transform 0.15s ease, border-color 0.15s ease;
	}

	.learnlist-card:hover {
		border-color: #0f172a;
		transform: translateY(-2px);
	}

	.learnlist-card.featured {
		border-top: 4px solid #1e3a5f;
	}

	.card-top {
		padding: 1.25rem 1.25rem 0.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.tags-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.tag-category {
		background: #f1ede4;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.7rem;
		font-weight: 700;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.tag-level {
		background: #f8f6f1;
		border: 1px solid #e2e8f0;
		color: #475569;
		font-size: 0.7rem;
		font-weight: 600;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.tag-featured {
		background: #fef3c7;
		border: 1px solid #fde68a;
		color: #b45309;
		font-size: 0.7rem;
		font-weight: 700;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.bookmark-btn {
		background: none;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.25rem 0.5rem;
		font-size: 1rem;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.bookmark-btn:hover {
		background: #f8f6f1;
	}

	.card-body {
		padding: 0.5rem 1.25rem 1rem;
		flex: 1;
	}

	.card-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		line-height: 1.3;
		margin: 0 0 0.5rem;
	}

	.card-title a {
		color: #0f172a;
		text-decoration: none;
	}

	.card-title a:hover {
		color: #1e3a5f;
	}

	.card-desc {
		font-size: 0.875rem;
		line-height: 1.5;
		color: #475569;
		margin: 0;
	}

	.card-meta {
		padding: 0 1.25rem 1rem;
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8rem;
		color: #64748b;
	}

	.meta-item {
		display: inline-flex;
		align-items: center;
		gap: 0.3rem;
	}

	.meta-dot {
		opacity: 0.5;
	}

	.progress-container {
		padding: 0 1.25rem 1rem;
	}

	.progress-labels {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		color: #64748b;
		margin-bottom: 0.35rem;
	}

	.progress-percent {
		font-weight: 700;
		color: #2d7a4f;
	}

	.progress-bar-bg {
		height: 6px;
		background: #e2e8f0;
		border-radius: 999px;
		overflow: hidden;
	}

	.progress-bar-fill {
		height: 100%;
		background: #2d7a4f;
		border-radius: 999px;
		transition: width 0.3s ease;
	}

	.card-footer {
		padding: 1rem 1.25rem;
		border-top: 1px solid #ded8cc;
		background: #faf9f6;
		border-radius: 0 0 6px 6px;
	}

	.btn-open-learnlist {
		display: flex;
		justify-content: space-between;
		align-items: center;
		width: 100%;
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		padding: 0.6rem 1rem;
		border-radius: 6px;
		font-size: 0.875rem;
		font-weight: 600;
		text-decoration: none;
		transition: background 0.15s ease;
	}

	.btn-open-learnlist:hover {
		background: #152943;
	}

	.empty-state {
		text-align: center;
		padding: 4rem 1.5rem;
		background: #ffffff;
		border: 2px dashed #ded8cc;
		border-radius: 8px;
		max-width: 600px;
		margin: 2rem auto;
	}

	.empty-icon {
		font-size: 2.5rem;
		margin-bottom: 1rem;
	}

	.btn-reset {
		margin-top: 1.25rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		padding: 0.6rem 1.25rem;
		border-radius: 6px;
		font-size: 0.875rem;
		font-weight: 600;
		cursor: pointer;
	}

	@media (max-width: 640px) {
		.hero-title {
			font-size: 2rem;
		}
		.learnlists-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
