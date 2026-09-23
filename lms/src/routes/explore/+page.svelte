<script lang="ts">
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { fade } from 'svelte/transition';

	interface FeedItem {
		id: string;
		title: string;
		projectSlug: string;
		category: string;
		architectureSummary: string;
		skills: string[];
		evidenceCount: number;
		viewsCount: number;
		createdAt: string;
		author: {
			username: string;
			displayName: string;
			avatar: string | null;
		};
		docUrl: string;
	}

	interface TrackItem {
		id: string;
		slug: string;
		title: string;
		description: string;
		category: string;
		icon: string;
		level: string;
		estimatedHours: number;
		totalProjects: number;
		completedProjects: number;
		progressPercent: number;
	}

	let feed = $state<FeedItem[]>([]);
	let tracks = $state<TrackItem[]>([]);
	let loading = $state(true);

	onMount(async () => {
		if (!browser) return;
		try {
			const [feedRes, tracksRes] = await Promise.all([
				fetch('/api/explore/feed'),
				fetch('/api/explore/tracks'),
			]);

			if (feedRes.ok) {
				const fj = await feedRes.json();
				if (fj.success) feed = fj.data || [];
			}

			if (tracksRes.ok) {
				const tj = await tracksRes.json();
				if (tj.success) tracks = tj.data || [];
			}
		} catch (e) {
			console.error('Failed to load explore data:', e);
		} finally {
			loading = false;
		}
	});

	function formatDate(iso: string) {
		try {
			const d = new Date(iso);
			return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', year: 'numeric' });
		} catch {
			return iso;
		}
	}
</script>

<div class="explore-page">
	<header class="explore-header">
		<div class="header-badge">COMMUNITY PROOF OF WORK</div>
		<h1 class="header-title">NextWork Explore Hub</h1>
		<p class="header-desc">
			Lihat apa yang sedang dibangun komunitas, jelajahi jalur karir (LearnLists), dan pelajari arsitektur nyata dari ribuan proyek terverifikasi.
		</p>
		<div class="header-ctas">
			<a href="/projects" class="btn-primary">Browse All Projects</a>
			<a href="/create" class="btn-secondary">✨ Build with AI</a>
		</div>
	</header>

	<div class="explore-grid-layout">
		<!-- Left: Featured LearnLists / Career Tracks -->
		<section class="tracks-column">
			<h2 class="col-title">🎯 Curated LearnLists</h2>
			<p class="col-subtitle">Jalur kurikulum berjenjang untuk sertifikasi & karir</p>

			<div class="tracks-list">
				{#each tracks as track}
					<div class="track-row-card">
						<div class="track-cat-pill">{track.category.toUpperCase()}</div>
						<h3 class="track-name">{track.title}</h3>
						<p class="track-summary">{track.description}</p>
						<div class="track-stats">
							<span>⏱ {track.estimatedHours}h est.</span>
							<span>📦 {track.totalProjects} projects</span>
							<span class="track-badge-level">{track.level}</span>
						</div>
						<a href="/projects?category={track.category}" class="track-explore-link">
							Explore Track Projects →
						</a>
					</div>
				{/each}
			</div>
		</section>

		<!-- Right: Live Activity Feed of Proof of Works -->
		<section class="feed-column">
			<h2 class="col-title">🔥 Live Proof of Work Feed</h2>
			<p class="col-subtitle">Proyek terbaru yang berhasil diverifikasi dan dipublikasikan</p>

			{#if loading}
				<div class="feed-loading">Memuat aktivitas terbaru...</div>
			{:else if feed.length === 0}
				<div class="empty-feed">
					<span class="empty-icon">🌱</span>
					<p>Belum ada Proof of Work publik. Jadilah yang pertama menyelesaikan proyek!</p>
					<a href="/projects" class="btn-start">Mulai Proyek Pertama</a>
				</div>
			{:else}
				<div class="feed-list" in:fade={{ duration: 150 }}>
					{#each feed as item}
						<article class="feed-card">
							<div class="feed-header">
								<div class="author-info">
									<div class="avatar-placeholder">
										{item.author.displayName.charAt(0).toUpperCase()}
									</div>
									<div>
										<div class="author-name">{item.author.displayName}</div>
										<div class="feed-time">@{item.author.username} • {formatDate(item.createdAt)}</div>
									</div>
								</div>
								<span class="feed-cat-badge">{item.category}</span>
							</div>

							<h3 class="feed-proj-title">
								<a href={item.docUrl}>{item.title}</a>
							</h3>

							{#if item.architectureSummary}
								<div class="arch-preview">
									<span class="arch-title">Architecture:</span>
									<p class="arch-text">{item.architectureSummary}</p>
								</div>
							{/if}

							<div class="feed-skills">
								{#each item.skills.slice(0, 5) as skill}
									<span class="skill-chip">{skill}</span>
								{/each}
							</div>

							<div class="feed-footer">
								<span class="proof-count">📎 {item.evidenceCount} verified artifacts</span>
								<a href={item.docUrl} class="view-doc-link">View Proof of Work →</a>
							</div>
						</article>
					{/each}
				</div>
			{/if}
		</section>
	</div>
</div>

<style>
	.explore-page {
		max-width: 1200px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.explore-header {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2.25rem 2rem;
		margin-bottom: 2.5rem;
	}

	.header-badge {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.4rem;
	}

	.header-title {
		font-size: 2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.header-desc {
		font-size: 0.98rem;
		color: #4a5568;
		max-width: 680px;
		line-height: 1.5;
		margin: 0 0 1.25rem;
	}

	.header-ctas {
		display: flex;
		gap: 0.75rem;
	}

	.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.65rem 1.2rem;
		border-radius: 6px;
		font-weight: 600;
		font-size: 0.88rem;
		text-decoration: none;
	}

	.btn-secondary {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.65rem 1.2rem;
		border-radius: 6px;
		font-weight: 600;
		font-size: 0.88rem;
		text-decoration: none;
	}

	.explore-grid-layout {
		display: grid;
		grid-template-columns: 1fr 1.35fr;
		gap: 2rem;
	}

	.col-title {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.col-subtitle {
		font-size: 0.86rem;
		color: #718096;
		margin: 0 0 1.25rem;
	}

	/* Tracks Column */
	.tracks-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.track-row-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.2rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.track-cat-pill {
		align-self: flex-start;
		font-size: 0.7rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #e9f0f8;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
	}

	.track-name {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.track-summary {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0;
	}

	.track-stats {
		display: flex;
		gap: 0.85rem;
		font-size: 0.78rem;
		color: #718096;
		margin-top: 0.25rem;
	}

	.track-badge-level {
		color: #2d7a4f;
		font-weight: 600;
	}

	.track-explore-link {
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
		margin-top: 0.5rem;
	}

	/* Feed Column */
	.feed-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.feed-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.feed-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.author-info {
		display: flex;
		align-items: center;
		gap: 0.65rem;
	}

	.avatar-placeholder {
		width: 34px;
		height: 34px;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 700;
		font-size: 0.85rem;
	}

	.author-name {
		font-size: 0.88rem;
		font-weight: 600;
		color: #1a202c;
	}

	.feed-time {
		font-size: 0.75rem;
		color: #718096;
	}

	.feed-cat-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		text-transform: uppercase;
	}

	.feed-proj-title {
		font-size: 1.15rem;
		font-weight: 700;
		margin: 0 0 0.5rem;
	}

	.feed-proj-title a {
		color: #1e3a5f;
		text-decoration: none;
	}

	.feed-proj-title a:hover {
		text-decoration: underline;
	}

	.arch-preview {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.5rem 0.75rem;
		border-radius: 0 4px 4px 0;
		margin-bottom: 0.75rem;
	}

	.arch-title {
		font-size: 0.7rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		display: block;
	}

	.arch-text {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0.15rem 0 0;
		line-height: 1.4;
	}

	.feed-skills {
		display: flex;
		gap: 0.35rem;
		flex-wrap: wrap;
		margin-bottom: 0.85rem;
	}

	.skill-chip {
		background: #f0ece3;
		color: #2d3748;
		font-size: 0.74rem;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
		font-weight: 500;
	}

	.feed-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 0.75rem;
		border-top: 1px solid #edf2f7;
		font-size: 0.8rem;
	}

	.proof-count {
		color: #718096;
	}

	.view-doc-link {
		color: #2d7a4f;
		font-weight: 600;
		text-decoration: none;
	}

	.empty-feed {
		background: #f8f6f1;
		border: 1px dashed #ded8cc;
		border-radius: 8px;
		padding: 2.5rem 1.5rem;
		text-align: center;
	}

	.empty-icon {
		font-size: 2rem;
		display: block;
		margin-bottom: 0.5rem;
	}

	.btn-start {
		display: inline-block;
		margin-top: 0.75rem;
		padding: 0.5rem 1rem;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 6px;
		font-weight: 600;
		text-decoration: none;
		font-size: 0.84rem;
	}

	@media (max-width: 860px) {
		.explore-grid-layout {
			grid-template-columns: 1fr;
		}
	}
</style>
