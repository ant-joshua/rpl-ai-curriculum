<script lang="ts">
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { fade } from 'svelte/transition';
	import { Button, Card, Badge, toast } from '$lib/components/ui';

	interface ProjectStep {
		id: number | string;
		title: string;
		instruction: string;
	}

	interface UserProgress {
		currentStep: number;
		completedSteps: number[];
		isCompleted: boolean;
		progressPercent: number;
		completedAt: string | null;
		portfolioDocId: string | null;
	}

	interface ProjectItem {
		slug: string;
		title: string;
		description: string;
		category: string;
		difficulty: 'beginner' | 'intermediate' | 'advanced';
		timeEstimate: string;
		techs: string[];
		skills?: string[];
		scenario?: string;
		steps: ProjectStep[];
		isGenerated?: boolean;
		userProgress: UserProgress;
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
		isFeatured: boolean;
		totalProjects: number;
		completedProjects: number;
		progressPercent: number;
		isCompleted: boolean;
		isEnrolled?: boolean;
		certificateId?: string | null;
	}

	let projects = $state<ProjectItem[]>([]);
	let tracks = $state<TrackItem[]>([]);
	let loading = $state(true);
	let activeCategory = $state('all');
	let activeDifficulty = $state('all');
	let searchQuery = $state('');
	let username = $state('builder');
	let claimingTrackSlug = $state<string | null>(null);
	let enrollingTrackSlug = $state<string | null>(null);
	let activeMainTab = $state<'projects' | 'leaderboard'>('projects');
	let leaderboardBuilders = $state<any[]>([]);
	let recentActivityFeed = $state<any[]>([]);
	let loadingLeaderboard = $state(false);

	async function loadLeaderboard() {
		loadingLeaderboard = true;
		try {
			const res = await fetch('/api/projects/leaderboard');
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.data) {
					leaderboardBuilders = json.data.builders || [];
					recentActivityFeed = json.data.recentActivity || [];
				}
			}
		} catch (e) {
			console.error('Failed to load leaderboard:', e);
		} finally {
			loadingLeaderboard = false;
		}
	}

	const categoryMap: Record<string, { label: string; icon: string }> = {
		all: { label: 'Semua Bidang', icon: '🌐' },
		cloud: { label: 'Cloud Architecture', icon: '☁️' },
		cybersecurity: { label: 'Cybersecurity', icon: '🛡️' },
		ai: { label: 'AI & Agents', icon: '🤖' },
		devops: { label: 'DevOps & SRE', icon: '⚙️' },
		software: { label: 'Software & Systems', icon: '💻' },
		data: { label: 'Data Engineering', icon: '📊' },
	};

	onMount(async () => {
		await loadData();
	});

	async function loadData() {
		if (!browser) return;
		loading = true;
		try {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			const res = await fetch('/api/projects/universal', {
				headers: { 'x-device-id': deviceId },
			});
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.data) {
					projects = json.data.projects || [];
					tracks = json.data.tracks || [];
					if (json.data.user?.username) {
						username = json.data.user.username;
					}
				}
			}

			// Also enrich track enrollments
			try {
				const trackRes = await fetch('/api/tracks');
				if (trackRes.ok) {
					const tj = await trackRes.json();
					if (tj.success && tj.data?.tracks) {
						tracks = tj.data.tracks;
					}
				}
			} catch (e) {
				console.warn('Tracks endpoint query note:', e);
			}

			// Preload leaderboard
			loadLeaderboard();
		} catch (e) {
			console.error('Failed to load universal projects:', e);
		} finally {
			loading = false;
		}
	}

	async function enrollTrack(track: TrackItem) {
		enrollingTrackSlug = track.slug;
		try {
			const res = await fetch(`/api/tracks/${track.slug}/enroll`, { method: 'POST' });
			const json = (await res.json()) as any;
			if (json.success) {
				toast.success(json.message || `Berhasil enroll ke track: ${track.title}`);
				track.isEnrolled = true;
			} else {
				throw new Error(json.error || 'Gagal enroll ke track.');
			}
		} catch (err: any) {
			toast.error(err.message || 'Gagal enroll');
		} finally {
			enrollingTrackSlug = null;
		}
	}

	async function claimTrackCertificate(track: TrackItem) {
		claimingTrackSlug = track.slug;
		try {
			const res = await fetch(`/api/tracks/${track.slug}/claim-certificate`, { method: 'POST' });
			const json = (await res.json()) as any;
			if (json.success && json.data?.certificateId) {
				toast.success(json.message || 'Sertifikat spesialisasi berhasil diterbitkan!');
				track.certificateId = json.data.certificateId;
				track.isCompleted = true;
				window.location.href = `/certificates/track/${json.data.certificateId}`;
			} else {
				throw new Error(json.error || 'Belum memenuhi syarat sertifikat.');
			}
		} catch (err: any) {
			toast.error(err.message || 'Gagal klaim sertifikat');
		} finally {
			claimingTrackSlug = null;
		}
	}

	let filteredProjects = $derived(
		projects.filter((p) => {
			const matchCategory = activeCategory === 'all' || p.category === activeCategory;
			const matchDifficulty = activeDifficulty === 'all' || p.difficulty === activeDifficulty;
			const matchSearch =
				!searchQuery.trim() ||
				p.title.toLowerCase().includes(searchQuery.toLowerCase()) ||
				p.description.toLowerCase().includes(searchQuery.toLowerCase()) ||
				p.techs.some((t) => t.toLowerCase().includes(searchQuery.toLowerCase()));
			return matchCategory && matchDifficulty && matchSearch;
		})
	);
</script>

<div class="nextwork-explorer">
	<!-- Hero Section -->
	<header class="explorer-hero">
		<div class="hero-left">
			<div class="hero-tag">⚡ NextWork Hands-on Platform</div>
			<h1 class="hero-title">Learn Anything by Building</h1>
			<p class="hero-desc">
				Kuasai Cloud, AI Agents, Cybersecurity, DevOps, dan Software Engineering melalui proyek dunia nyata dengan verifikasi bukti karya (Proof of Work).
			</p>
		</div>
		<div class="hero-actions">
			<a href="/create" class="action-btn primary-btn">
				<span class="btn-icon">✨</span>
				<span>Build with AI</span>
			</a>
			<a href="/portfolio/{username}" class="action-btn secondary-btn">
				<span class="btn-icon">📜</span>
				<span>My Portfolio</span>
			</a>
			<a href="/portfolio" class="action-btn showcase-btn">
				<span class="btn-icon">🌐</span>
				<span>Showcase Hub</span>
			</a>
		</div>
	</header>

	<!-- Main View Switcher -->
	<div class="main-tabs-bar">
		<button
			type="button"
			class="main-tab-btn"
			class:active={activeMainTab === 'projects'}
			onclick={() => (activeMainTab = 'projects')}
		>
			📦 Hands-on Projects & Tracks
		</button>
		<button
			type="button"
			class="main-tab-btn"
			class:active={activeMainTab === 'leaderboard'}
			onclick={() => {
				activeMainTab = 'leaderboard';
				if (leaderboardBuilders.length === 0) loadLeaderboard();
			}}
		>
			🏆 Builders Hall of Fame
			{#if leaderboardBuilders.length > 0}
				<span class="tab-count-pill">{leaderboardBuilders.length}</span>
			{/if}
		</button>
	</div>

	{#if activeMainTab === 'projects'}
		<!-- LearnLists / Tracks Shelf -->
		{#if tracks.length > 0}
		<section class="tracks-section">
			<div class="section-header">
				<div>
					<h2 class="section-title">Role Tracks & LearnLists</h2>
					<p class="section-subtitle">Jalur pembelajaran terstruktur dari nol hingga portfolio siap kerja</p>
				</div>
			</div>
			<div class="tracks-grid">
				{#each tracks as track}
					<div class="track-card">
						<div class="track-top">
							<span class="track-badge">{track.category.toUpperCase()}</span>
							<span class="track-level">{track.level}</span>
						</div>
						<h3 class="track-title">{track.title}</h3>
						<p class="track-desc">{track.description}</p>
						<div class="track-meta">
							<span>⏱ {track.estimatedHours} Jam Belajar</span>
							<span>📦 {track.completedProjects}/{track.totalProjects} Proyek</span>
						</div>
						<div class="progress-container">
							<div class="progress-bar" style="width: {track.progressPercent}%"></div>
						</div>
						<div class="track-actions-row">
							{#if track.certificateId}
								<a href="/certificates/track/{track.certificateId}" class="btn-track-action btn-view-cert">
									🏆 Lihat Sertifikat
								</a>
							{:else if track.progressPercent === 100}
								<button
									class="btn-track-action btn-claim-cert"
									disabled={claimingTrackSlug === track.slug}
									onclick={() => claimTrackCertificate(track)}
								>
									{claimingTrackSlug === track.slug ? 'Menerbitkan...' : '🎓 Klaim Sertifikat'}
								</button>
							{:else if track.isEnrolled}
								<span class="enrolled-status-pill">
									✓ Sedang Diikuti ({track.progressPercent}%)
								</span>
							{:else}
								<button
									class="btn-track-action btn-enroll-track"
									disabled={enrollingTrackSlug === track.slug}
									onclick={() => enrollTrack(track)}
								>
									{enrollingTrackSlug === track.slug ? 'Mendaftarkan...' : '⚡ Enroll Track'}
								</button>
							{/if}
						</div>
					</div>
				{/each}
			</div>
		</section>
	{/if}

	<!-- Projects Section -->
	<section class="projects-section">
		<div class="section-header">
			<div>
				<h2 class="section-title">Explore Real-World Projects</h2>
				<p class="section-subtitle">Pilih proyek hands-on dan hasilkan Proof of Work terverifikasi</p>
			</div>
			<div class="search-box">
				<input
					type="text"
					placeholder="Cari proyek, teknologi (AWS, Docker, RAG)..."
					bind:value={searchQuery}
					class="search-input"
				/>
			</div>
		</div>

		<!-- Category Filter Pills -->
		<div class="filter-pills">
			{#each Object.entries(categoryMap) as [key, cat]}
				<button
					class="category-pill"
					class:active={activeCategory === key}
					onclick={() => (activeCategory = key)}
				>
					<span class="pill-icon">{cat.icon}</span>
					<span class="pill-label">{cat.label}</span>
				</button>
			{/each}
		</div>

		<!-- Difficulty Filter -->
		<div class="difficulty-bar">
			<span class="difficulty-label">Tingkat Kesulitan:</span>
			{#each ['all', 'beginner', 'intermediate', 'advanced'] as diff}
				<button
					class="diff-btn"
					class:active={activeDifficulty === diff}
					onclick={() => (activeDifficulty = diff)}
				>
					{diff === 'all' ? 'Semua' : diff.charAt(0).toUpperCase() + diff.slice(1)}
				</button>
			{/each}
		</div>

		<!-- Grid of Projects -->
		{#if loading}
			<div class="projects-grid">
				{#each [1, 2, 3, 4, 5, 6] as _}
					<div class="skeleton-card">
						<div class="skeleton skeleton-tag"></div>
						<div class="skeleton skeleton-title"></div>
						<div class="skeleton skeleton-text"></div>
						<div class="skeleton skeleton-text-short"></div>
					</div>
				{/each}
			</div>
		{:else if filteredProjects.length === 0}
			<div class="empty-state">
				<span class="empty-icon">🔍</span>
				<h3>Tidak ada proyek yang sesuai</h3>
				<p>Coba ganti filter kategori atau buat proyek khusus menggunakan AI Builder.</p>
				<a href="/create" class="empty-action">Buat Proyek dengan AI Sekarang</a>
			</div>
		{:else}
			<div class="projects-grid" in:fade={{ duration: 150 }}>
				{#each filteredProjects as project}
					<div class="project-item-card">
						<div class="item-header">
							<span class="project-category-tag">{project.category}</span>
							<span class="diff-badge diff-{project.difficulty}">{project.difficulty}</span>
						</div>

						<h3 class="item-title">{project.title}</h3>

						{#if project.scenario}
							<div class="scenario-box">
								<span class="scenario-label">Business Context:</span>
								<p class="scenario-text">{project.scenario}</p>
							</div>
						{:else}
							<p class="item-desc">{project.description}</p>
						{/if}

						<div class="tech-tag-row">
							{#each project.techs.slice(0, 4) as tech}
								<span class="tech-tag">{tech}</span>
							{/each}
						</div>

						<div class="item-footer">
							<div class="footer-meta">
								<span>⏱ {project.timeEstimate}</span>
								<span>🎯 {project.steps.length} Steps</span>
							</div>

							{#if project.userProgress?.isCompleted}
								<div class="status-actions">
									<a href="/projects/{project.slug}" class="btn-lab review">Lab Review</a>
									<a href="/portfolio/{username}/docs/{project.slug}" class="btn-proof">View Proof</a>
								</div>
							{:else if (project.userProgress?.completedSteps?.length || 0) > 0}
								<div class="status-actions">
									<a href="/projects/{project.slug}" class="btn-lab continue">
										Continue ({project.userProgress.progressPercent}%)
									</a>
								</div>
							{:else}
								<a href="/projects/{project.slug}" class="btn-lab start">Start Building →</a>
							{/if}
						</div>
					</div>
				{/each}
			</div>
		{/if}
	</section>
	{:else}
		<!-- Builders Hall of Fame Section -->
		<section class="hall-of-fame-section">
			<div class="section-header">
				<div>
					<div class="hof-badge">🏆 TOP ENGINEERS & BUILDERS</div>
					<h2 class="section-title">Hall of Fame & Rankings</h2>
					<p class="section-subtitle">
						Peringkat developer berdasar bukti proyek nyata (Proof of Work), spesialisasi track, dan kontribusi rekayasa sistem.
					</p>
				</div>
				{#if recentActivityFeed.length > 0}
					<div class="live-ticker">
						<span class="ticker-pulse">●</span>
						<span class="ticker-text">
							Aktivitas: <strong>@{recentActivityFeed[0].username}</strong> menyelesaikan <code>{recentActivityFeed[0].project_slug}</code>
						</span>
					</div>
				{/if}
			</div>

			{#if loadingLeaderboard}
				<div class="loading-state">
					<div class="spinner"></div>
					<p>Memuat peringkat builder...</p>
				</div>
			{:else if leaderboardBuilders.length === 0}
				<div class="empty-state">
					<p>Belum ada aktivitas builder tercatat. Jadilah yang pertama!</p>
				</div>
			{:else}
				<!-- Top 3 Podium -->
				{#if leaderboardBuilders.length >= 3}
					<div class="podium-grid">
						<!-- Silver (2nd) -->
						<div class="podium-card rank-2">
							<div class="podium-medal">🥈 #2</div>
							<div class="podium-avatar">
								{leaderboardBuilders[1].displayName[0].toUpperCase()}
							</div>
							<h3 class="podium-name">{leaderboardBuilders[1].displayName}</h3>
							<div class="podium-handle">@{leaderboardBuilders[1].username}</div>
							<span class="podium-badge">{leaderboardBuilders[1].titleBadge}</span>
							<div class="podium-stats">
								<div class="pstat">
									<strong>{leaderboardBuilders[1].completedProjects}</strong>
									<span>Proyek</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[1].verifiedDocs}</strong>
									<span>Artifacts</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[1].xp}</strong>
									<span>XP</span>
								</div>
							</div>
							<a href={leaderboardBuilders[1].profileUrl} class="podium-link">Lihat Portofolio →</a>
						</div>

						<!-- Gold (1st) -->
						<div class="podium-card rank-1">
							<div class="crown-icon">👑</div>
							<div class="podium-medal">🥇 #1 CHAMPION</div>
							<div class="podium-avatar gold-avatar">
								{leaderboardBuilders[0].displayName[0].toUpperCase()}
							</div>
							<h3 class="podium-name">{leaderboardBuilders[0].displayName}</h3>
							<div class="podium-handle">@{leaderboardBuilders[0].username}</div>
							<span class="podium-badge gold-badge">{leaderboardBuilders[0].titleBadge}</span>
							<div class="podium-stats">
								<div class="pstat">
									<strong>{leaderboardBuilders[0].completedProjects}</strong>
									<span>Proyek</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[0].verifiedDocs}</strong>
									<span>Artifacts</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[0].xp}</strong>
									<span>XP</span>
								</div>
							</div>
							<a href={leaderboardBuilders[0].profileUrl} class="podium-link gold-link">Lihat Portofolio →</a>
						</div>

						<!-- Bronze (3rd) -->
						<div class="podium-card rank-3">
							<div class="podium-medal">🥉 #3</div>
							<div class="podium-avatar">
								{leaderboardBuilders[2].displayName[0].toUpperCase()}
							</div>
							<h3 class="podium-name">{leaderboardBuilders[2].displayName}</h3>
							<div class="podium-handle">@{leaderboardBuilders[2].username}</div>
							<span class="podium-badge">{leaderboardBuilders[2].titleBadge}</span>
							<div class="podium-stats">
								<div class="pstat">
									<strong>{leaderboardBuilders[2].completedProjects}</strong>
									<span>Proyek</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[2].verifiedDocs}</strong>
									<span>Artifacts</span>
								</div>
								<div class="pstat">
									<strong>{leaderboardBuilders[2].xp}</strong>
									<span>XP</span>
								</div>
							</div>
							<a href={leaderboardBuilders[2].profileUrl} class="podium-link">Lihat Portofolio →</a>
						</div>
					</div>
				{/if}

				<!-- Full Leaderboard Table -->
				<div class="table-container">
					<table class="hof-table">
						<thead>
							<tr>
								<th style="width: 70px;">Rank</th>
								<th>Builder</th>
								<th>Title Badge</th>
								<th style="text-align: center;">Verified Projects</th>
								<th style="text-align: center;">Public Artifacts</th>
								<th style="text-align: center;">Tracks</th>
								<th style="text-align: right;">Total XP</th>
								<th style="text-align: right;">Action</th>
							</tr>
						</thead>
						<tbody>
							{#each leaderboardBuilders as b}
								<tr class:top-row={b.rank <= 3}>
									<td class="rank-cell">
										{#if b.rank === 1}🥇 1
										{:else if b.rank === 2}🥈 2
										{:else if b.rank === 3}🥉 3
										{:else}#{b.rank}
										{/if}
									</td>
									<td class="builder-cell">
										<div class="b-avatar">{b.displayName[0].toUpperCase()}</div>
										<div>
											<div class="b-name">{b.displayName}</div>
											<div class="b-user">@{b.username}</div>
										</div>
									</td>
									<td>
										<span class="title-pill">{b.titleBadge}</span>
									</td>
									<td style="text-align: center; font-weight: 700; color: #1e3a5f;">
										{b.completedProjects}
									</td>
									<td style="text-align: center; font-weight: 700; color: #2d7a4f;">
										{b.verifiedDocs}
									</td>
									<td style="text-align: center; font-weight: 600;">
										{b.specializations}
									</td>
									<td style="text-align: right; font-weight: 800; color: #1e3a5f;">
										{b.xp.toLocaleString()} XP
									</td>
									<td style="text-align: right;">
										<a href={b.profileUrl} class="btn-table-profile">Profile →</a>
									</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			{/if}
		</section>
	{/if}
</div>

<style>
	.nextwork-explorer {
		max-width: 1200px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	/* Hero */
	.explorer-hero {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2.25rem 2rem;
		margin-bottom: 2.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.hero-tag {
		font-size: 0.8rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.hero-title {
		font-size: 2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		line-height: 1.2;
	}

	.hero-desc {
		font-size: 0.98rem;
		color: #4a5568;
		max-width: 620px;
		line-height: 1.55;
		margin: 0;
	}

	.hero-actions {
		display: flex;
		gap: 0.75rem;
		flex-wrap: wrap;
	}

	.action-btn {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		padding: 0.7rem 1.2rem;
		border-radius: 6px;
		font-size: 0.9rem;
		font-weight: 600;
		text-decoration: none;
		transition: all 0.15s ease;
	}

	.primary-btn {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
	}

	.primary-btn:hover {
		background: #152942;
	}

	.secondary-btn {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
	}

	.secondary-btn:hover {
		background: #f0ece3;
	}

	.showcase-btn {
		background: #f8f6f1;
		color: #2d7a4f;
		border: 1px solid #c6dfd0;
	}

	.showcase-btn:hover {
		background: #2d7a4f;
		color: #ffffff;
	}

	/* Main Tabs Bar */
	.main-tabs-bar {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 2rem;
		border-bottom: 2px solid #ded8cc;
		padding-bottom: 0.5rem;
	}

	.main-tab-btn {
		background: none;
		border: none;
		padding: 0.65rem 1.25rem;
		font-size: 0.95rem;
		font-weight: 700;
		color: #718096;
		cursor: pointer;
		border-radius: 6px;
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		transition: all 0.15s ease;
	}

	.main-tab-btn:hover {
		color: #1e3a5f;
		background: #f8f6f1;
	}

	.main-tab-btn.active {
		color: #1e3a5f;
		background: #f0ece3;
		border-bottom: 3px solid #1e3a5f;
		border-radius: 6px 6px 0 0;
	}

	.tab-count-pill {
		font-size: 0.72rem;
		background: #1e3a5f;
		color: #ffffff;
		padding: 2px 7px;
		border-radius: 10px;
	}

	/* Hall of Fame */
	.hall-of-fame-section {
		margin-top: 1rem;
	}

	.hof-badge {
		font-size: 0.72rem;
		font-weight: 800;
		color: #b8860b;
		letter-spacing: 0.05em;
		margin-bottom: 0.35rem;
	}

	.live-ticker {
		display: inline-flex;
		align-items: center;
		gap: 8px;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.4rem 0.85rem;
		border-radius: 6px;
		font-size: 0.78rem;
		color: #166534;
	}

	.ticker-pulse {
		color: #22c55e;
		font-size: 0.8rem;
	}

	.podium-grid {
		display: grid;
		grid-template-columns: 1fr 1.15fr 1fr;
		gap: 1.25rem;
		align-items: end;
		margin: 2rem 0 3rem;
	}

	@media (max-width: 820px) {
		.podium-grid {
			grid-template-columns: 1fr;
		}
	}

	.podium-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem 1.25rem;
		text-align: center;
		display: flex;
		flex-direction: column;
		align-items: center;
		position: relative;
	}

	.podium-card.rank-1 {
		border: 2px solid #b8860b;
		background: #fffdf7;
		padding: 2rem 1.25rem;
	}

	.crown-icon {
		font-size: 1.75rem;
		margin-bottom: -4px;
	}

	.podium-medal {
		font-size: 0.78rem;
		font-weight: 800;
		text-transform: uppercase;
		margin-bottom: 0.75rem;
		color: #718096;
	}

	.rank-1 .podium-medal {
		color: #b8860b;
	}

	.podium-avatar {
		width: 56px;
		height: 56px;
		border-radius: 50%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 1.35rem;
		font-weight: 800;
		margin-bottom: 0.65rem;
	}

	.gold-avatar {
		width: 68px;
		height: 68px;
		background: #b8860b;
		font-size: 1.6rem;
	}

	.podium-name {
		font-size: 1.05rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.podium-handle {
		font-size: 0.78rem;
		color: #718096;
		margin-bottom: 0.5rem;
	}

	.podium-badge {
		font-size: 0.7rem;
		font-weight: 700;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 2px 8px;
		border-radius: 4px;
		color: #1e3a5f;
		margin-bottom: 1rem;
	}

	.gold-badge {
		background: #fef9c3;
		border-color: #fde047;
		color: #854d0e;
	}

	.podium-stats {
		display: flex;
		justify-content: space-around;
		width: 100%;
		background: #f8f6f1;
		border-radius: 6px;
		padding: 0.65rem 0.5rem;
		margin-bottom: 1rem;
	}

	.pstat {
		display: flex;
		flex-direction: column;
		align-items: center;
	}

	.pstat strong {
		font-size: 0.92rem;
		color: #1e3a5f;
	}

	.pstat span {
		font-size: 0.68rem;
		color: #718096;
	}

	.podium-link {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
	}

	.podium-link:hover {
		text-decoration: underline;
	}

	/* Full Leaderboard Table */
	.table-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow-x: auto;
	}

	.hof-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.85rem;
	}

	.hof-table th {
		background: #f8f6f1;
		padding: 0.75rem 1rem;
		border-bottom: 1px solid #ded8cc;
		color: #4a5568;
		font-weight: 700;
		text-align: left;
		font-size: 0.78rem;
		text-transform: uppercase;
		letter-spacing: 0.04em;
	}

	.hof-table td {
		padding: 0.85rem 1rem;
		border-bottom: 1px solid #edf2f7;
		vertical-align: middle;
	}

	.hof-table tr:last-child td {
		border-bottom: none;
	}

	.hof-table tr:hover {
		background: #fafaf9;
	}

	.rank-cell {
		font-weight: 800;
		color: #1e3a5f;
	}

	.builder-cell {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.b-avatar {
		width: 32px;
		height: 32px;
		border-radius: 50%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.82rem;
		font-weight: 700;
		flex-shrink: 0;
	}

	.b-name {
		font-weight: 700;
		color: #1e3a5f;
	}

	.b-user {
		font-size: 0.72rem;
		color: #718096;
	}

	.title-pill {
		font-size: 0.72rem;
		font-weight: 600;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 2px 7px;
		border-radius: 4px;
		color: #4a5568;
	}

	.btn-table-profile {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
		border: 1px solid #ded8cc;
		padding: 4px 9px;
		border-radius: 4px;
		background: #f8f6f1;
	}

	.btn-table-profile:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Tracks Shelf */
	.tracks-section {
		margin-bottom: 3rem;
	}

	.section-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		margin-bottom: 1.25rem;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.section-title {
		font-size: 1.35rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.section-subtitle {
		font-size: 0.9rem;
		color: #718096;
		margin: 0;
	}

	.tracks-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
		gap: 1.25rem;
	}

	.track-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.track-top {
		display: flex;
		justify-content: space-between;
		margin-bottom: 0.5rem;
	}

	.track-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #e9f0f8;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.track-level {
		font-size: 0.75rem;
		color: #718096;
		font-weight: 500;
	}

	.track-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.4rem;
	}

	.track-desc {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 1rem;
		flex-grow: 1;
	}

	.track-meta {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		color: #718096;
		margin-bottom: 0.5rem;
	}

	.progress-container {
		height: 6px;
		background: #e2e8f0;
		border-radius: 3px;
		overflow: hidden;
	}

	.progress-bar {
		height: 100%;
		background: #2d7a4f;
		border-radius: 3px;
		transition: width 0.3s ease;
	}

	.track-actions-row {
		margin-top: 0.85rem;
		display: flex;
		align-items: center;
		justify-content: flex-end;
	}

	.btn-track-action {
		font-size: 0.78rem;
		font-weight: 600;
		padding: 0.35rem 0.85rem;
		border-radius: 5px;
		cursor: pointer;
		text-decoration: none;
		border: 1px solid transparent;
		transition: all 0.15s ease;
	}

	.btn-enroll-track {
		background: #f8f6f1;
		color: #1e3a5f;
		border-color: #ded8cc;
	}

	.btn-enroll-track:hover:not(:disabled) {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
	}

	.btn-claim-cert {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #24633f;
	}

	.btn-claim-cert:hover:not(:disabled) {
		background: #24633f;
	}

	.btn-view-cert {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
		display: inline-flex;
		align-items: center;
		gap: 4px;
	}

	.btn-view-cert:hover {
		background: #142841;
	}

	.enrolled-status-pill {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		border: 1px solid #b8e2c8;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.3px;
	}

	/* Filters */
	.search-input {
		padding: 0.6rem 1rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		font-size: 0.9rem;
		width: 320px;
		background: #ffffff;
	}

	.search-input:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.filter-pills {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1rem;
		flex-wrap: wrap;
	}

	.category-pill {
		display: inline-flex;
		align-items: center;
		gap: 0.35rem;
		padding: 0.45rem 0.85rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 20px;
		font-size: 0.84rem;
		font-weight: 500;
		color: #4a5568;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.category-pill:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
	}

	.category-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.difficulty-bar {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
		font-size: 0.85rem;
	}

	.difficulty-label {
		color: #718096;
		font-weight: 500;
	}

	.diff-btn {
		background: transparent;
		border: none;
		color: #4a5568;
		cursor: pointer;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		font-size: 0.82rem;
		font-weight: 500;
	}

	.diff-btn:hover {
		color: #1e3a5f;
	}

	.diff-btn.active {
		background: #ded8cc;
		color: #1e3a5f;
		font-weight: 600;
	}

	/* Projects Grid */
	.projects-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
		gap: 1.5rem;
	}

	.project-item-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.35rem;
		display: flex;
		flex-direction: column;
		transition: transform 0.15s ease, border-color 0.15s ease;
	}

	.project-item-card:hover {
		transform: translateY(-2px);
		border-color: #1e3a5f;
	}

	.item-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.project-category-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}

	.diff-badge {
		font-size: 0.72rem;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
		font-weight: 600;
		text-transform: capitalize;
	}

	.diff-beginner {
		background: #e6f4ea;
		color: #2d7a4f;
	}

	.diff-intermediate {
		background: #fef7e0;
		color: #b8860b;
	}

	.diff-advanced {
		background: #fce8e6;
		color: #a63d40;
	}

	.item-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		line-height: 1.35;
	}

	.scenario-box {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.6rem 0.75rem;
		margin-bottom: 0.85rem;
		border-radius: 0 4px 4px 0;
	}

	.scenario-label {
		display: block;
		font-size: 0.7rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		margin-bottom: 0.2rem;
	}

	.scenario-text {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0;
		line-height: 1.4;
	}

	.item-desc {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 0.85rem;
	}

	.tech-tag-row {
		display: flex;
		gap: 0.35rem;
		flex-wrap: wrap;
		margin-bottom: 1.15rem;
	}

	.tech-tag {
		background: #f0ece3;
		color: #2d3748;
		font-size: 0.74rem;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
		font-weight: 500;
	}

	.item-footer {
		margin-top: auto;
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 0.75rem;
		border-top: 1px solid #edf2f7;
	}

	.footer-meta {
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
		font-size: 0.75rem;
		color: #718096;
	}

	.status-actions {
		display: flex;
		gap: 0.5rem;
	}

	.btn-lab {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 0.85rem;
		border-radius: 5px;
		text-decoration: none;
		transition: background 0.15s ease;
	}

	.btn-lab.start {
		background: #1e3a5f;
		color: #ffffff;
	}

	.btn-lab.start:hover {
		background: #152942;
	}

	.btn-lab.continue {
		background: #b8860b;
		color: #ffffff;
	}

	.btn-lab.review {
		background: #edf2f7;
		color: #2d3748;
	}

	.btn-proof {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 0.85rem;
		border-radius: 5px;
		text-decoration: none;
		background: #2d7a4f;
		color: #ffffff;
	}

	.empty-state {
		text-align: center;
		padding: 3rem 1rem;
		background: #f8f6f1;
		border: 1px dashed #ded8cc;
		border-radius: 8px;
	}

	.empty-icon {
		font-size: 2.5rem;
		display: block;
		margin-bottom: 0.5rem;
	}

	.empty-action {
		display: inline-block;
		margin-top: 1rem;
		padding: 0.5rem 1rem;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 6px;
		font-weight: 600;
		text-decoration: none;
		font-size: 0.88rem;
	}

	/* Skeletons */
	.skeleton-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		height: 240px;
	}

	.skeleton {
		background: #e2e8f0;
		border-radius: 4px;
		animation: pulse 1.5s infinite;
	}

	.skeleton-tag {
		width: 80px;
		height: 16px;
		margin-bottom: 1rem;
	}

	.skeleton-title {
		width: 70%;
		height: 24px;
		margin-bottom: 1rem;
	}

	.skeleton-text {
		width: 100%;
		height: 16px;
		margin-bottom: 0.5rem;
	}

	.skeleton-text-short {
		width: 60%;
		height: 16px;
	}

	@keyframes pulse {
		0%, 100% { opacity: 0.6; }
		50% { opacity: 0.3; }
	}

	@media (max-width: 768px) {
		.explorer-hero {
			flex-direction: column;
			align-items: flex-start;
			padding: 1.5rem;
		}
		.search-input {
			width: 100%;
		}
		.projects-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
