<script lang="ts">
	import { browser } from '$app/environment';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			candidates: any[];
			total: number;
			filters: {
				track: string;
				minScore: string;
				tag: string;
				q: string;
			};
		};
	}>();

	let candidates = $state(data.candidates);
	let total = $state(data.total);
	let searchQuery = $state(data.filters.q || '');
	let selectedTrack = $state(data.filters.track || '');
	let selectedMinScore = $state(data.filters.minScore || '');
	let selectedTag = $state(data.filters.tag || '');
	let isLoading = $state(false);

	const availableTags = [
		'TypeScript',
		'Cloudflare Workers',
		'D1 SQLite',
		'Model Context Protocol (MCP)',
		'Anthropic Claude',
		'Docker',
		'System Design',
		'Edge Caching'
	];

	let modalCandidate = $state<any>(null);
	let recruiterName = $state('');
	let companyName = $state('');
	let recruiterEmail = $state('');
	let targetRole = $state('');
	let recruitMessage = $state('');
	let isSubmittingInquiry = $state(false);
	let inquirySent = $state(false);

	function openInquireModal(candidate: any) {
		modalCandidate = candidate;
		targetRole = `Software Engineer (${candidate.skills?.[0] || 'Full-Stack'})`;
		recruitMessage = `Halo ${candidate.name}, kami sangat terkesan dengan Proof of Work dan hasil evaluasi arsitektur Anda di NextWork. Kami ingin mengundang Anda untuk berdiskusi terkait peluang tim engineering kami.`;
		inquirySent = false;
	}

	function closeInquireModal() {
		modalCandidate = null;
		inquirySent = false;
	}

	async function submitInquiry(e: Event) {
		e.preventDefault();
		if (!modalCandidate) return;
		isSubmittingInquiry = true;
		try {
			const res = await fetch(`/api/explore/talent/${modalCandidate.id}/inquire`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					recruiterName,
					companyName,
					recruiterEmail,
					targetRole,
					message: recruitMessage
				})
			});
			const json = await res.json();
			if (json.success) {
				inquirySent = true;
				addToast('Undangan wawancara berhasil dikirim!', 'success');
			} else {
				addToast(json.error || 'Gagal mengirim undangan.', 'error');
			}
		} catch {
			addToast('Terjadi kesalahan jaringan.', 'error');
		} finally {
			isSubmittingInquiry = false;
		}
	}

	async function applyFilters() {
		isLoading = true;
		try {
			const params = new URLSearchParams();
			if (searchQuery.trim()) params.set('q', searchQuery.trim());
			if (selectedTrack) params.set('track', selectedTrack);
			if (selectedMinScore) params.set('minScore', selectedMinScore);
			if (selectedTag) params.set('tag', selectedTag);

			const res = await fetch(`/api/explore/talent?${params.toString()}`);
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.data) {
					candidates = json.data.candidates;
					total = json.data.total;
				}
			} else {
				addToast('Gagal memuat kandidat.', 'error');
			}
		} catch {
			addToast('Network error memuat data talent.', 'error');
		} finally {
			isLoading = false;
		}
	}

	function resetFilters() {
		searchQuery = '';
		selectedTrack = '';
		selectedMinScore = '';
		selectedTag = '';
		applyFilters();
	}

	function handleTagClick(tag: string) {
		selectedTag = selectedTag === tag ? '' : tag;
		applyFilters();
	}
</script>

<svelte:head>
	<title>Verified Talent Directory · NextWork</title>
	<meta name="description" content="Discover verified software engineering talent with cryptographically verified Proof of Work and oral architecture defense scores." />
	<meta property="og:title" content="Verified Talent Directory · NextWork" />
	<meta property="og:description" content="Discover verified software engineering talent with cryptographically verified Proof of Work and oral architecture defense scores." />
	<link rel="alternate" type="application/feed+json" title="Verified Talent JSON Feed" href="/api/explore/talent/feed.json" />
	<link rel="alternate" type="application/rss+xml" title="Verified Talent RSS Feed" href="/api/explore/talent/feed.xml" />
</svelte:head>

<div class="talent-page">
	<!-- Hero Section -->
	<header class="talent-header">
		<div class="header-inner">
			<div class="header-breadcrumb">
				<a href="/explore/learnlists" class="bc-link">← Kembali ke LearnLists</a>
				<span class="bc-sep">/</span>
				<span class="bc-current">Talent Directory</span>
			</div>

			<div class="header-badge">RECRUITER & LEAD ENGINEER ACCESS</div>
			<h1 class="header-title">Verified Engineering Builders</h1>
			<p class="header-desc">
				Kandidat software engineer dengan portofolio terverifikasi secara kriptografis, lulus uji lisan AI Architecture Defense, dan memiliki artefak implementasi riil.
			</p>
		</div>
	</header>

	<!-- Filter Panel -->
	<section class="filter-panel">
		<div class="filter-top-row">
			<div class="search-box">
				<span class="search-icon">🔍</span>
				<input
					type="text"
					bind:value={searchQuery}
					onkeydown={(e) => e.key === 'Enter' && applyFilters()}
					placeholder="Cari nama, role, keahlian, atau tech stack..."
					class="search-input"
				/>
				{#if searchQuery}
					<button type="button" class="btn-clear-search" onclick={() => { searchQuery = ''; applyFilters(); }}>✕</button>
				{/if}
			</div>

			<div class="select-group">
				<select bind:value={selectedTrack} onchange={applyFilters} class="filter-select">
					<option value="">Semua Track Spesialisasi</option>
					<option value="claude-ai-second-brain">Claude AI Second Brain</option>
					<option value="cloudflare-distributed-systems">Cloudflare Distributed Systems</option>
				</select>

				<select bind:value={selectedMinScore} onchange={applyFilters} class="filter-select">
					<option value="">Semua Skor Defense</option>
					<option value="75">Passing Defense (>= 75)</option>
					<option value="85">Elite Architect (>= 85)</option>
					<option value="90">Master Architect (>= 90)</option>
				</select>

				<button type="button" class="btn-filter-action" onclick={applyFilters} disabled={isLoading}>
					{isLoading ? 'Memuat...' : 'Terapkan Filter'}
				</button>

				{#if searchQuery || selectedTrack || selectedMinScore || selectedTag}
					<button type="button" class="btn-reset" onclick={resetFilters}>Reset</button>
				{/if}
			</div>
		</div>

		<!-- Popular Tags -->
		<div class="tags-row">
			<span class="tags-label">Filter Cepat:</span>
			{#each availableTags as tag}
				<button
					type="button"
					class="tag-pill {selectedTag === tag ? 'active' : ''}"
					onclick={() => handleTagClick(tag)}
				>
					{tag}
				</button>
			{/each}
		</div>
	</section>

	<!-- Talent Grid -->
	<section class="talent-content">
		<div class="results-meta">
			<span class="results-count">Menampilkan <strong>{candidates.length}</strong> kandidat builder</span>
			<div class="feed-links">
				<a href="/recruiter/search" class="feed-pill" style="background: #1e3a5f; color: #ffffff; border-color: #0f172a;" title="Recruiter Search & Shortlist">
					⭐ Advanced Shortlist
				</a>
				<a href="/api/explore/talent/feed.json" target="_blank" class="feed-pill json" title="JSON Feed v1.1 untuk ATS Crawler">
					<span class="feed-dot"></span> JSON Feed
				</a>
				<a href="/api/explore/talent/feed.xml" target="_blank" class="feed-pill rss" title="RSS 2.0 Feed untuk Headhunter & Reader">
					<span class="feed-dot"></span> RSS Feed
				</a>
			</div>
		</div>

		{#if candidates.length === 0}
			<div class="empty-state">
				<div class="empty-icon">👥</div>
				<h3 class="empty-title">Tidak ada kandidat yang cocok</h3>
				<p class="empty-desc">Coba sesuaikan kata kunci pencarian atau turunkan batas minimal skor defense.</p>
				<button type="button" class="btn-empty-reset" onclick={resetFilters}>Reset Semua Filter</button>
			</div>
		{:else}
			<div class="candidates-grid">
				{#each candidates as candidate (candidate.id)}
					<div class="candidate-card">
						<!-- Card Header -->
						<div class="card-head">
							<div class="avatar-wrap">
								{#if candidate.avatar}
									<img src={candidate.avatar} alt={candidate.name} class="avatar-img" />
								{:else}
									<div class="avatar-fallback">
										{candidate.name?.charAt(0) || 'B'}
									</div>
								{/if}
							</div>

							<div class="meta-wrap">
								<h2 class="candidate-name">
									<a href={`/portfolio/${candidate.username}`} class="name-link">{candidate.name}</a>
								</h2>
								<div class="username-row">
									<span class="candidate-handle">@{candidate.username}</span>
									<span class="candidate-role-pill">{candidate.role}</span>
								</div>
								<p class="candidate-headline">{candidate.headline}</p>
							</div>
						</div>

						<!-- Score & Proof Metric Strip -->
						<div class="metric-strip">
							<div class="metric-item">
								<span class="m-val {candidate.maxDefenseScore >= 85 ? 'high' : ''}">
									{candidate.maxDefenseScore > 0 ? `${candidate.maxDefenseScore}/100` : '—'}
								</span>
								<span class="m-lbl">Defense Score</span>
							</div>
							<div class="metric-item">
								<span class="m-val">{candidate.proofsCount}</span>
								<span class="m-lbl">Verified Artifacts</span>
							</div>
							<div class="metric-item">
								<span class="m-val">▲ {candidate.totalEndorsements}</span>
								<span class="m-lbl">Endorsements</span>
							</div>
						</div>

						<!-- Skills Chips -->
						{#if candidate.skills && candidate.skills.length > 0}
							<div class="skills-box">
								<div class="box-title">VERIFIED CAPABILITIES</div>
								<div class="skills-wrap">
									{#each candidate.skills.slice(0, 5) as skill}
										<span class="skill-chip">{skill}</span>
									{/each}
									{#if candidate.skills.length > 5}
										<span class="skill-chip more">+{candidate.skills.length - 5} lainnya</span>
									{/if}
								</div>
							</div>
						{/if}

						<!-- Top Proofs List -->
						{#if candidate.topProofs && candidate.topProofs.length > 0}
							<div class="proofs-box">
								<div class="box-title">TOP PROOF OF WORK</div>
								<div class="proofs-list">
									{#each candidate.topProofs as proof}
										<div class="proof-row">
											<div class="proof-info">
												<span class="proof-title">{proof.title}</span>
												<span class="proof-views">👁️ {proof.viewsCount} views · ▲ {proof.endorsementsCount}</span>
											</div>
											<a href={`/verify/pow/${proof.id}`} class="btn-inspect-link">
												🔍 Inspect PoW ➔
											</a>
										</div>
									{/each}
								</div>
							</div>
						{/if}

						<!-- Card Actions -->
						<div class="card-footer">
							<button type="button" class="btn-card recruit" onclick={() => openInquireModal(candidate)}>
								💼 Rekrut / Hubungi
							</button>
							<a href={`/portfolio/${candidate.username}/resume`} class="btn-card secondary">
								📄 ATS Resume
							</a>
							<a href={`/portfolio/${candidate.username}`} class="btn-card primary">
								👤 Profil ➔
							</a>
						</div>
					</div>
				{/each}
			</div>
		{/if}
	</section>

	<!-- Recruiter Inquiry Modal -->
	{#if modalCandidate}
		<div class="modal-backdrop" onclick={closeInquireModal} role="button" tabindex="0" onkeydown={(e) => e.key === 'Escape' && closeInquireModal()}>
			<div class="modal-dialog" onclick={(e) => e.stopPropagation()} role="document">
				<div class="modal-header">
					<div class="modal-title-group">
						<span class="modal-badge">RECRUITER OUTREACH</span>
						<h3 class="modal-title">Hubungi {modalCandidate.name}</h3>
					</div>
					<button type="button" class="btn-close" onclick={closeInquireModal}>✕</button>
				</div>

				{#if inquirySent}
					<div class="inquiry-success">
						<div class="success-icon">✓</div>
						<h4>Undangan Berhasil Terkirim!</h4>
						<p>Pemberitahuan in-app dan detail kontak Anda telah diteruskan ke profil <strong>{modalCandidate.name}</strong> (@{modalCandidate.username}).</p>
						<button type="button" class="btn-card primary" onclick={closeInquireModal}>Tutup</button>
					</div>
				{:else}
					<form onsubmit={submitInquiry} class="inquiry-form">
						<div class="form-row two-col">
							<div class="form-group">
								<label for="rec-name">Nama Rekruter / Hiring Manager *</label>
								<input id="rec-name" type="text" bind:value={recruiterName} required placeholder="Mis. Jonathan Lee" class="form-input" />
							</div>
							<div class="form-group">
								<label for="rec-company">Nama Perusahaan / Startup *</label>
								<input id="rec-company" type="text" bind:value={companyName} required placeholder="Mis. CloudScale AI" class="form-input" />
							</div>
						</div>

						<div class="form-row two-col">
							<div class="form-group">
								<label for="rec-email">Email Kerja Resmi *</label>
								<input id="rec-email" type="email" bind:value={recruiterEmail} required placeholder="recruiter@company.com" class="form-input" />
							</div>
							<div class="form-group">
								<label for="rec-role">Target Posisi / Role *</label>
								<input id="rec-role" type="text" bind:value={targetRole} required placeholder="Mis. Backend Engineer (Cloudflare)" class="form-input" />
							</div>
						</div>

						<div class="form-group">
							<label for="rec-msg">Pesan / Undangan Wawancara / Deskripsi Pekerjaan *</label>
							<textarea id="rec-msg" rows="4" bind:value={recruitMessage} required class="form-textarea" placeholder="Tuliskan gambaran tantangan teknis, kompensasi estimasi, atau link jadwal interview..."></textarea>
						</div>

						<div class="modal-footer">
							<button type="button" class="btn-cancel" onclick={closeInquireModal}>Batal</button>
							<button type="submit" class="btn-submit" disabled={isSubmittingInquiry}>
								{isSubmittingInquiry ? 'Mengirim...' : '🚀 Kirim Undangan Wawancara'}
							</button>
						</div>
					</form>
				{/if}
			</div>
		</div>
	{/if}
</div>

<style>
	:global(body) {
		background-color: #f8f6f1;
		color: #0f172a;
		font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif;
	}

	.talent-page {
		max-width: 1200px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
	}

	/* Header */
	.talent-header {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem;
		margin-bottom: 2rem;
	}

	.header-breadcrumb {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8125rem;
		margin-bottom: 1.25rem;
	}

	.bc-link {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}
	.bc-link:hover {
		text-decoration: underline;
	}

	.bc-sep {
		color: #94a3b8;
	}

	.bc-current {
		color: #64748b;
	}

	.header-badge {
		display: inline-block;
		font-size: 0.6875rem;
		font-weight: 800;
		letter-spacing: 0.08em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.25rem 0.5rem;
		margin-bottom: 0.75rem;
	}

	.header-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.25rem;
		font-weight: 700;
		color: #0f172a;
		line-height: 1.2;
		margin: 0 0 0.75rem 0;
	}

	.header-desc {
		font-size: 1rem;
		color: #475569;
		line-height: 1.6;
		margin: 0;
		max-width: 800px;
	}

	/* Filter Panel */
	.filter-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.5rem;
		margin-bottom: 2rem;
	}

	.filter-top-row {
		display: flex;
		flex-wrap: wrap;
		gap: 1rem;
		align-items: center;
		margin-bottom: 1rem;
	}

	.search-box {
		flex: 1;
		min-width: 280px;
		display: flex;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 0.5rem 0.75rem;
	}

	.search-icon {
		margin-right: 0.5rem;
		font-size: 0.875rem;
	}

	.search-input {
		flex: 1;
		border: none;
		background: transparent;
		font-size: 0.875rem;
		color: #0f172a;
		outline: none;
	}

	.btn-clear-search {
		background: none;
		border: none;
		cursor: pointer;
		font-size: 0.875rem;
		color: #64748b;
	}

	.select-group {
		display: flex;
		flex-wrap: wrap;
		gap: 0.75rem;
		align-items: center;
	}

	.filter-select {
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 0.5rem 0.75rem;
		font-size: 0.8125rem;
		color: #0f172a;
		outline: none;
		cursor: pointer;
	}

	.btn-filter-action {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.5rem 1rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}
	.btn-filter-action:hover:not(:disabled) {
		background: #152943;
	}

	.btn-reset {
		background: #ffffff;
		color: #a63d40;
		border: 1px solid #a63d40;
		padding: 0.5rem 0.75rem;
		font-size: 0.8125rem;
		font-weight: 600;
		cursor: pointer;
	}
	.btn-reset:hover {
		background: #a63d40;
		color: #ffffff;
	}

	/* Tags row */
	.tags-row {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.5rem;
		padding-top: 0.75rem;
		border-top: 1px solid #f1f5f9;
	}

	.tags-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #64748b;
		margin-right: 0.25rem;
	}

	.tag-pill {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		font-size: 0.6875rem;
		padding: 0.25rem 0.625rem;
		color: #334155;
		cursor: pointer;
		font-weight: 600;
		transition: background 0.15s, border-color 0.15s;
	}
	.tag-pill:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
	}
	.tag-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	/* Talent Content */
	.results-meta {
		margin-bottom: 1rem;
		font-size: 0.875rem;
		color: #64748b;
		display: flex;
		justify-content: space-between;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.75rem;
	}

	.feed-links {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.feed-pill {
		display: inline-flex;
		align-items: center;
		gap: 0.375rem;
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.25rem 0.5rem;
		border: 1px solid #0f172a;
		text-decoration: none;
		color: #0f172a;
		background: #ffffff;
	}

	.feed-pill.json {
		background: #f8fafc;
	}

	.feed-pill.rss {
		background: #fffbeb;
		border-color: #d97706;
		color: #92400e;
	}

	.feed-dot {
		width: 6px;
		height: 6px;
		background: #22c55e;
		display: inline-block;
	}

	.feed-pill.rss .feed-dot {
		background: #f59e0b;
	}

	.candidates-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(360px, 1fr));
		gap: 1.5rem;
	}

	.candidate-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		display: flex;
		flex-direction: column;
		padding: 1.5rem;
		transition: transform 0.15s ease, border-color 0.15s ease;
	}
	.candidate-card:hover {
		transform: translateY(-2px);
		border-color: #0f172a;
	}

	.card-head {
		display: flex;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.avatar-wrap {
		flex-shrink: 0;
	}

	.avatar-img {
		width: 52px;
		height: 52px;
		border: 1px solid #0f172a;
		object-fit: cover;
	}

	.avatar-fallback {
		width: 52px;
		height: 52px;
		background: #1e3a5f;
		color: #ffffff;
		font-weight: 700;
		font-size: 1.25rem;
		display: flex;
		align-items: center;
		justify-content: center;
		border: 1px solid #0f172a;
	}

	.meta-wrap {
		flex: 1;
		min-width: 0;
	}

	.candidate-name {
		font-size: 1.125rem;
		font-weight: 700;
		margin: 0 0 0.25rem 0;
		line-height: 1.3;
	}

	.name-link {
		color: #0f172a;
		text-decoration: none;
	}
	.name-link:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}

	.username-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.candidate-handle {
		font-size: 0.75rem;
		color: #64748b;
		font-family: monospace;
	}

	.candidate-role-pill {
		font-size: 0.625rem;
		text-transform: uppercase;
		font-weight: 700;
		background: #f1f5f9;
		color: #475569;
		padding: 0.1rem 0.35rem;
		border: 1px solid #cbd5e1;
	}

	.candidate-headline {
		font-size: 0.8125rem;
		color: #475569;
		line-height: 1.4;
		margin: 0;
		display: -webkit-box;
		-webkit-line-clamp: 2;
		-webkit-box-orient: vertical;
		overflow: hidden;
	}

	/* Metric Strip */
	.metric-strip {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.75rem 0.5rem;
		margin-bottom: 1.25rem;
		text-align: center;
	}

	.metric-item {
		border-right: 1px solid #ded8cc;
	}
	.metric-item:last-child {
		border-right: none;
	}

	.m-val {
		display: block;
		font-size: 1rem;
		font-weight: 800;
		color: #0f172a;
	}
	.m-val.high {
		color: #2d7a4f;
	}

	.m-lbl {
		display: block;
		font-size: 0.625rem;
		font-weight: 700;
		text-transform: uppercase;
		color: #64748b;
		margin-top: 0.15rem;
	}

	/* Boxes */
	.box-title {
		font-size: 0.625rem;
		font-weight: 800;
		letter-spacing: 0.05em;
		color: #64748b;
		margin-bottom: 0.5rem;
	}

	.skills-box {
		margin-bottom: 1.25rem;
	}

	.skills-wrap {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.skill-chip {
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
		font-size: 0.6875rem;
		padding: 0.15rem 0.45rem;
		color: #1e293b;
		font-weight: 600;
	}
	.skill-chip.more {
		background: transparent;
		border: none;
		color: #64748b;
		font-size: 0.6875rem;
	}

	.proofs-box {
		margin-bottom: 1.5rem;
		flex: 1;
	}

	.proofs-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.proof-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.5rem 0.75rem;
	}

	.proof-info {
		min-width: 0;
		flex: 1;
	}

	.proof-title {
		display: block;
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.proof-views {
		display: block;
		font-size: 0.625rem;
		color: #64748b;
		margin-top: 0.15rem;
	}

	.btn-inspect-link {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.25rem 0.5rem;
		text-decoration: none;
		flex-shrink: 0;
	}
	.btn-inspect-link:hover {
		background: #152943;
	}

	/* Card Footer */
	.card-footer {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.5rem;
		padding-top: 1rem;
		border-top: 1px solid #f1f5f9;
		margin-top: auto;
	}

	.btn-card {
		text-align: center;
		padding: 0.5rem;
		font-size: 0.75rem;
		font-weight: 700;
		text-decoration: none;
		display: block;
	}
	.btn-card.primary {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
	}
	.btn-card.primary:hover {
		background: #152943;
	}

	.btn-card.recruit {
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
	}
	.btn-card.recruit:hover {
		background: #236340;
	}

	.btn-card.secondary {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
	}
	.btn-card.secondary:hover {
		background: #f8f6f1;
	}

	/* Modal Backdrop & Dialog */
	.modal-backdrop {
		position: fixed;
		top: 0;
		left: 0;
		width: 100vw;
		height: 100vh;
		background: rgba(15, 23, 42, 0.7);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 9999;
		padding: 1rem;
	}

	.modal-dialog {
		background: #ffffff;
		border: 2px solid #0f172a;
		max-width: 620px;
		width: 100%;
		max-height: 90vh;
		overflow-y: auto;
		padding: 1.5rem;
		box-sizing: border-box;
	}

	.modal-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 2px solid #0f172a;
		padding-bottom: 1rem;
		margin-bottom: 1.25rem;
	}

	.modal-badge {
		font-size: 0.6875rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		text-transform: uppercase;
	}

	.modal-title {
		font-size: 1.25rem;
		font-weight: 800;
		margin: 0.25rem 0 0 0;
		color: #0f172a;
	}

	.btn-close {
		background: none;
		border: 1px solid #cbd5e1;
		font-size: 1rem;
		width: 2rem;
		height: 2rem;
		cursor: pointer;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.inquiry-form {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.form-row.two-col {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.form-group label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #334155;
		text-transform: uppercase;
	}

	.form-input, .form-textarea {
		border: 1px solid #0f172a;
		padding: 0.6rem 0.75rem;
		font-size: 0.875rem;
		font-family: inherit;
		background: #ffffff;
		border-radius: 0;
		outline: none;
	}

	.form-input:focus, .form-textarea:focus {
		border-color: #1e3a5f;
		outline: 2px solid #1e3a5f;
	}

	.modal-footer {
		display: flex;
		justify-content: flex-end;
		gap: 0.75rem;
		margin-top: 1rem;
		padding-top: 1rem;
		border-top: 1px solid #e2e8f0;
	}

	.btn-cancel {
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
		padding: 0.6rem 1.2rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-submit {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.6rem 1.25rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-submit:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.inquiry-success {
		text-align: center;
		padding: 2rem 1rem;
	}

	.success-icon {
		font-size: 2.5rem;
		color: #2d7a4f;
		font-weight: 900;
		margin-bottom: 0.5rem;
	}

	.inquiry-success h4 {
		font-size: 1.25rem;
		margin: 0 0 0.5rem 0;
	}

	.inquiry-success p {
		font-size: 0.875rem;
		color: #475569;
		margin-bottom: 1.5rem;
	}

	/* Empty state */
	.empty-state {
		background: #ffffff;
		border: 2px dashed #cbd5e1;
		padding: 3rem 2rem;
		text-align: center;
	}

	.empty-icon {
		font-size: 3rem;
		margin-bottom: 1rem;
	}

	.empty-title {
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0 0 0.5rem 0;
	}

	.empty-desc {
		font-size: 0.875rem;
		color: #64748b;
		margin: 0 0 1.5rem 0;
	}

	.btn-empty-reset {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.5rem 1.25rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	@media (max-width: 768px) {
		.filter-top-row {
			flex-direction: column;
			align-items: stretch;
		}
		.select-group {
			flex-direction: column;
			align-items: stretch;
		}
		.candidates-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
