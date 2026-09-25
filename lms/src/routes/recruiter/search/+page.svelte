<script lang="ts">
	let { data } = $props<{
		data: {
			initialData: {
				candidates: any[];
				total: number;
				shortlistedCount: number;
			};
			query: string;
			minDefense: number;
			skills: string;
		};
	}>();

	let searchQuery = $state(data.query || '');
	let minDefenseScore = $state(data.minDefense || 0);
	let selectedSkills = $state<string[]>(
		data.skills
			? data.skills.split(',').filter(Boolean)
			: []
	);
	let onlyShortlisted = $state(false);

	let candidates = $state<any[]>(data.initialData?.candidates || []);
	let totalCount = $state(data.initialData?.total || 0);
	let shortlistedCount = $state(data.initialData?.shortlistedCount || 0);
	let isLoading = $state(false);

	// Shortlist notes modal
	let showNotesModal = $state(false);
	let selectedCandidate = $state<any>(null);
	let candidateNotes = $state('');
	let candidateRating = $state(5);
	let isSavingNotes = $state(false);

	const availableSkillTags = [
		'D1',
		'Workers',
		'Singleflight',
		'Vectorize',
		'Raft',
		'Kafka',
		'Rate Limiter',
		'Cache Stampede',
		'Circuit Breaker'
	];

	async function fetchFilteredCandidates() {
		isLoading = true;
		try {
			const params = new URLSearchParams();
			if (searchQuery.trim()) params.set('q', searchQuery.trim());
			if (minDefenseScore > 0) params.set('minDefense', String(minDefenseScore));
			if (selectedSkills.length > 0) params.set('skills', selectedSkills.join(','));
			if (onlyShortlisted) params.set('onlyShortlisted', 'true');

			const res = await fetch(`/api/recruiter/search?${params.toString()}`);
			const json = await res.json();
			if (json.success && json.data) {
				candidates = json.data.candidates || [];
				totalCount = json.data.total || 0;
				shortlistedCount = json.data.shortlistedCount || 0;
			}
		} catch {
		} finally {
			isLoading = false;
		}
	}

	function toggleSkill(skill: string) {
		if (selectedSkills.includes(skill)) {
			selectedSkills = selectedSkills.filter(s => s !== skill);
		} else {
			selectedSkills = [...selectedSkills, skill];
		}
		fetchFilteredCandidates();
	}

	async function toggleShortlist(c: any) {
		if (c.isShortlisted) {
			// Remove
			try {
				const res = await fetch('/api/recruiter/shortlist', {
					method: 'DELETE',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ candidateId: c.id })
				});
				const json = await res.json();
				if (json.success) {
					c.isShortlisted = false;
					shortlistedCount = Math.max(0, shortlistedCount - 1);
					if (onlyShortlisted) {
						candidates = candidates.filter(cand => cand.id !== c.id);
					}
				}
			} catch {}
		} else {
			// Open modal to add with notes
			selectedCandidate = c;
			candidateNotes = c.shortlistNotes || '';
			candidateRating = c.shortlistRating || 5;
			showNotesModal = true;
		}
	}

	async function saveShortlistNotes() {
		if (!selectedCandidate) return;
		isSavingNotes = true;
		try {
			const res = await fetch('/api/recruiter/shortlist', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					candidateId: selectedCandidate.id,
					notes: candidateNotes,
					rating: candidateRating
				})
			});
			const json = await res.json();
			if (json.success) {
				selectedCandidate.isShortlisted = true;
				selectedCandidate.shortlistNotes = candidateNotes;
				selectedCandidate.shortlistRating = candidateRating;
				shortlistedCount++;
				showNotesModal = false;
			}
		} catch {
		} finally {
			isSavingNotes = false;
		}
	}

	function exportShortlistCSV() {
		const shortlisted = candidates.filter(c => c.isShortlisted);
		const listToExport = shortlisted.length > 0 ? shortlisted : candidates;

		const headers = ['Name', 'Username', 'Headline', 'Defense Score', 'Endorsements', 'PoWs Count', 'Match Score', 'Shortlist Notes', 'Profile URL'];
		const rows = listToExport.map(c => [
			`"${(c.name || '').replace(/"/g, '""')}"`,
			`"${(c.username || '').replace(/"/g, '""')}"`,
			`"${(c.headline || '').replace(/"/g, '""')}"`,
			c.topDefenseScore || 0,
			c.totalEndorsements || 0,
			c.powsCount || 0,
			`${c.matchScore}%`,
			`"${(c.shortlistNotes || '').replace(/"/g, '""')}"`,
			`"https://rpl-ai-curriculum.couple-romance.workers.dev/portfolio/${c.username}"`
		]);

		const csvContent = 'data:text/csv;charset=utf-8,' + [headers.join(','), ...rows.map(r => r.join(','))].join('\n');
		const encodedUri = encodeURI(csvContent);
		const link = document.createElement('a');
		link.setAttribute('href', encodedUri);
		link.setAttribute('download', `NextWork_Talent_Shortlist_${new Date().toISOString().split('T')[0]}.csv`);
		document.body.appendChild(link);
		link.click();
		document.body.removeChild(link);
	}

	function exportShortlistJSON() {
		const shortlisted = candidates.filter(c => c.isShortlisted);
		const listToExport = shortlisted.length > 0 ? shortlisted : candidates;
		const dataStr = 'data:text/json;charset=utf-8,' + encodeURIComponent(JSON.stringify(listToExport, null, 2));
		const dlAnchorElem = document.createElement('a');
		dlAnchorElem.setAttribute('href', dataStr);
		dlAnchorElem.setAttribute('download', `NextWork_Talent_Shortlist_${new Date().toISOString().split('T')[0]}.json`);
		dlAnchorElem.click();
	}
</script>

<svelte:head>
	<title>Recruiter Talent Search & Shortlist — NextWork</title>
</svelte:head>

<div class="search-page">
	<!-- Header Bar -->
	<header class="page-header">
		<div class="header-left">
			<a href="/recruiter/pipeline" class="btn-back">← Recruiter Kanban ATS</a>
			<div>
				<h1 class="page-title">Verified Edge Talent Search & Shortlist</h1>
				<p class="page-subtitle">Pencarian kandidat tervalidasi Proof of Work, Defense Score, dan SHA-256 hash.</p>
			</div>
		</div>

		<div class="header-actions">
			<button class="btn-export" onclick={exportShortlistCSV}>
				📥 Export CSV
			</button>
			<button class="btn-export" onclick={exportShortlistJSON}>
				📋 Export JSON
			</button>
		</div>
	</header>

	<main class="page-content">
		<!-- Search & Filter Controls -->
		<div class="filter-panel">
			<div class="search-row">
				<div class="search-input-box">
					<span class="search-icon">🔍</span>
					<input
						type="text"
						placeholder="Cari nama, headline, skill (misal: Cloudflare, D1, Singleflight)..."
						bind:value={searchQuery}
						oninput={fetchFilteredCandidates}
					/>
				</div>

				<label class="shortlist-toggle" class:active={onlyShortlisted}>
					<input
						type="checkbox"
						bind:checked={onlyShortlisted}
						onchange={fetchFilteredCandidates}
					/>
					<span>★ Hanya Shortlist ({shortlistedCount})</span>
				</label>
			</div>

			<div class="filter-options-grid">
				<!-- Min Defense Score Slider -->
				<div class="filter-box">
					<div class="filter-label">
						<span>MIN ORAL DEFENSE SCORE:</span>
						<strong>{minDefenseScore > 0 ? `${minDefenseScore}/100` : 'Semua Skor'}</strong>
					</div>
					<input
						type="range"
						min="0"
						max="95"
						step="5"
						bind:value={minDefenseScore}
						onchange={fetchFilteredCandidates}
						class="defense-slider"
					/>
					<div class="slider-marks">
						<span>0</span>
						<span>75 (Pass)</span>
						<span>85 (Senior)</span>
						<span>95 (Expert)</span>
					</div>
				</div>

				<!-- Skill Tags Selector -->
				<div class="filter-box">
					<div class="filter-label">
						<span>FILTER SPESIFIK SKILL:</span>
						{#if selectedSkills.length > 0}
							<button class="btn-clear-skills" onclick={() => { selectedSkills = []; fetchFilteredCandidates(); }}>Clear</button>
						{/if}
					</div>
					<div class="skills-pill-group">
						{#each availableSkillTags as tag}
							{@const isSelected = selectedSkills.includes(tag)}
							<button
								type="button"
								class="skill-pill"
								class:selected={isSelected}
								onclick={() => toggleSkill(tag)}
							>
								{tag}
							</button>
						{/each}
					</div>
				</div>
			</div>
		</div>

		<!-- Status & Summary Bar -->
		<div class="summary-bar">
			<div class="summary-text">
				Menampilkan <strong>{candidates.length}</strong> dari <strong>{totalCount}</strong> kandidat tervalidasi
			</div>
			{#if isLoading}
				<div class="loading-tag">⏳ Memfilter data...</div>
			{/if}
		</div>

		<!-- Candidates Grid -->
		<div class="candidates-grid">
			{#if candidates.length === 0}
				<div class="empty-state">
					<h3>Tidak ada kandidat yang cocok</h3>
					<p>Coba turunkan ambang batas skor defense atau hapus beberapa filter skill.</p>
					<button class="btn-reset" onclick={() => { searchQuery = ''; minDefenseScore = 0; selectedSkills = []; onlyShortlisted = false; fetchFilteredCandidates(); }}>
						Reset Semua Filter
					</button>
				</div>
			{:else}
				{#each candidates as c}
					<div class="candidate-card" class:shortlisted-card={c.isShortlisted}>
						<!-- Card Top -->
						<div class="card-head">
							<div class="match-badge">
								🎯 {c.matchScore}% MATCH
							</div>
							<button
								class="btn-shortlist"
								class:starred={c.isShortlisted}
								onclick={() => toggleShortlist(c)}
								title={c.isShortlisted ? 'Klik untuk menghapus dari shortlist' : 'Tambahkan ke shortlist recruiter'}
							>
								{c.isShortlisted ? '★ Shortlisted' : '☆ Shortlist'}
							</button>
						</div>

						<!-- Profile Info -->
						<div class="card-profile">
							<div class="avatar-box">
								{#if c.avatar}
									<img src={c.avatar} alt={c.name} class="avatar-img" />
								{:else}
									<div class="avatar-fallback">{c.name.slice(0, 2).toUpperCase()}</div>
								{/if}
							</div>
							<div class="profile-details">
								<h3 class="cand-name">{c.name}</h3>
								<div class="cand-username">@{c.username}</div>
								<div class="cand-headline">{c.headline}</div>
							</div>
						</div>

						<!-- Defense & PoW Metrics -->
						<div class="metrics-row">
							<div class="metric-pill defense-pill">
								<span class="m-icon">🛡️</span>
								<span class="m-val">{c.topDefenseScore > 0 ? `${c.topDefenseScore}/100` : 'Belum Sidang'}</span>
								<span class="m-lbl">Oral Defense</span>
							</div>
							<div class="metric-pill pow-pill">
								<span class="m-icon">📜</span>
								<span class="m-val">{c.powsCount} PoW</span>
								<span class="m-lbl">Artifacts</span>
							</div>
							<div class="metric-pill endorse-pill">
								<span class="m-icon">👍</span>
								<span class="m-val">{c.totalEndorsements}</span>
								<span class="m-lbl">Endorsements</span>
							</div>
						</div>

						<!-- Top PoW Artifacts -->
						{#if c.topPows && c.topPows.length > 0}
							<div class="pows-section">
								<div class="pows-title">TOP PROOF OF WORK:</div>
								<div class="pows-list">
									{#each c.topPows as pow}
										<a href={`/verify/pow/${pow.id}`} class="pow-item" target="_blank">
											<span class="pow-name">{pow.title}</span>
											{#if pow.sha256Hash}
												<span class="pow-hash">{pow.sha256Hash.slice(0, 8)}...</span>
											{/if}
										</a>
									{/each}
								</div>
							</div>
						{/if}

						<!-- Skills List -->
						{#if c.skills && c.skills.length > 0}
							<div class="skills-row">
								{#each c.skills.slice(0, 5) as s}
									<span class="skill-tag">{s}</span>
								{/each}
								{#if c.skills.length > 5}
									<span class="skill-tag more">+{c.skills.length - 5}</span>
								{/if}
							</div>
						{/if}

						<!-- Shortlist Notes if any -->
						{#if c.isShortlisted && c.shortlistNotes}
							<div class="notes-preview">
								<strong>Catatan Recruiter:</strong> {c.shortlistNotes}
							</div>
						{/if}

						<!-- Card Actions -->
						<div class="card-footer">
							<a href={`/portfolio/${c.username}`} class="btn-profile" target="_blank">
								Lihat Profil →
							</a>
							<a href={`/recruiter/pipeline`} class="btn-hire">
								💼 Pipeline ATS
							</a>
						</div>
					</div>
				{/each}
			{/if}
		</div>
	</main>

	<!-- Shortlist Notes Modal -->
	{#if showNotesModal}
		<div class="modal-backdrop">
			<div class="modal-card">
				<div class="modal-header">
					<h2>⭐ Tambah ke Shortlist: {selectedCandidate?.name}</h2>
					<button class="btn-close" onclick={() => (showNotesModal = false)}>✕</button>
				</div>
				<div class="modal-body">
					<div class="form-group">
						<label for="rating-sel">Prioritas Rating (1 - 5 Bintang):</label>
						<select id="rating-sel" bind:value={candidateRating}>
							<option value={5}>⭐⭐⭐⭐⭐ (Prioritas Utama / Strong Hire)</option>
							<option value={4}>⭐⭐⭐⭐ (Potensial / Good Match)</option>
							<option value={3}>⭐⭐⭐ (Cadangan / Need More Proof)</option>
						</select>
					</div>

					<div class="form-group">
						<label for="notes-area">Catatan Internal Recruiter:</label>
						<textarea id="notes-area" rows="4" placeholder="Misal: Sudah lolos defense skor 92, cocok untuk posisi Edge Systems Engineer..." bind:value={candidateNotes}></textarea>
					</div>

					<div class="modal-actions">
						<button class="btn-cancel" onclick={() => (showNotesModal = false)}>Batal</button>
						<button class="btn-submit" onclick={saveShortlistNotes} disabled={isSavingNotes}>
							{isSavingNotes ? 'Menyimpan...' : 'Simpan ke Shortlist'}
						</button>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.search-page {
		min-height: 100vh;
		background: #f8f6f1;
		color: #0f172a;
		font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif;
		padding-bottom: 60px;
	}

	.page-header {
		background: #ffffff;
		border-bottom: 2px solid #0f172a;
		padding: 16px 24px;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 16px;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 16px;
	}

	.btn-back {
		font-size: 13px;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
		border: 1px solid #0f172a;
		padding: 6px 12px;
		background: #f8f6f1;
	}

	.page-title {
		margin: 0;
		font-size: 20px;
		font-weight: 800;
	}

	.page-subtitle {
		margin: 2px 0 0;
		font-size: 13px;
		color: #64748b;
	}

	.header-actions {
		display: flex;
		gap: 10px;
	}

	.btn-export {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 8px 14px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-export:hover {
		background: #ded8cc;
	}

	.page-content {
		max-width: 1320px;
		margin: 24px auto;
		padding: 0 20px;
		display: flex;
		flex-direction: column;
		gap: 20px;
	}

	/* Filter Panel */
	.filter-panel {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.search-row {
		display: flex;
		align-items: center;
		gap: 16px;
	}

	.search-input-box {
		flex: 1;
		display: flex;
		align-items: center;
		border: 1px solid #0f172a;
		padding: 0 12px;
		background: #fafaf9;
	}

	.search-icon {
		font-size: 14px;
		margin-right: 8px;
	}

	.search-input-box input {
		width: 100%;
		border: none;
		padding: 10px 0;
		font-size: 14px;
		background: transparent;
		outline: none;
	}

	.shortlist-toggle {
		display: flex;
		align-items: center;
		gap: 8px;
		border: 1px solid #0f172a;
		padding: 9px 16px;
		font-size: 13px;
		font-weight: 700;
		background: #f8f6f1;
		cursor: pointer;
	}

	.shortlist-toggle.active {
		background: #fef08a;
		border-color: #854d0e;
	}

	.filter-options-grid {
		display: grid;
		grid-template-columns: 1fr 1.5fr;
		gap: 20px;
		border-top: 1px solid #e2e8f0;
		padding-top: 16px;
	}

	.filter-box {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.filter-label {
		display: flex;
		justify-content: space-between;
		font-size: 11px;
		font-weight: 800;
		letter-spacing: 0.05em;
		color: #64748b;
	}

	.btn-clear-skills {
		background: none;
		border: none;
		color: #a63d40;
		font-size: 11px;
		font-weight: 700;
		cursor: pointer;
		text-decoration: underline;
	}

	.defense-slider {
		width: 100%;
		accent-color: #1e3a5f;
	}

	.slider-marks {
		display: flex;
		justify-content: space-between;
		font-size: 10px;
		color: #94a3b8;
		font-weight: 600;
	}

	.skills-pill-group {
		display: flex;
		flex-wrap: wrap;
		gap: 8px;
	}

	.skill-pill {
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 4px 10px;
		font-size: 11px;
		font-weight: 700;
		cursor: pointer;
	}

	.skill-pill.selected {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Summary Bar */
	.summary-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 13px;
		color: #475569;
	}

	.loading-tag {
		font-weight: 700;
		color: #1e3a5f;
	}

	/* Candidates Grid */
	.candidates-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(380px, 1fr));
		gap: 20px;
	}

	.candidate-card {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 14px;
	}

	.candidate-card.shortlisted-card {
		border-top: 4px solid #b8860b;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.match-badge {
		font-size: 11px;
		font-weight: 800;
		background: #dcfce7;
		color: #166534;
		border: 1px solid #2d7a4f;
		padding: 2px 8px;
	}

	.btn-shortlist {
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 4px 10px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-shortlist.starred {
		background: #fef08a;
		color: #854d0e;
		border-color: #854d0e;
	}

	.card-profile {
		display: flex;
		gap: 14px;
		align-items: flex-start;
	}

	.avatar-box {
		width: 48px;
		height: 48px;
		flex-shrink: 0;
	}

	.avatar-img {
		width: 100%;
		height: 100%;
		object-fit: cover;
		border: 1px solid #0f172a;
	}

	.avatar-fallback {
		width: 100%;
		height: 100%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 16px;
		font-weight: 800;
		border: 1px solid #0f172a;
	}

	.profile-details {
		display: flex;
		flex-direction: column;
		gap: 2px;
	}

	.cand-name {
		margin: 0;
		font-size: 16px;
		font-weight: 800;
	}

	.cand-username {
		font-size: 12px;
		color: #64748b;
	}

	.cand-headline {
		font-size: 13px;
		color: #334155;
		margin-top: 4px;
		line-height: 1.3;
	}

	.metrics-row {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 8px;
	}

	.metric-pill {
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 8px 10px;
		display: flex;
		flex-direction: column;
		align-items: center;
		text-align: center;
	}

	.defense-pill {
		border-color: #0f172a;
		background: #fffbeb;
	}

	.m-icon {
		font-size: 14px;
	}

	.m-val {
		font-size: 13px;
		font-weight: 800;
		font-family: monospace;
	}

	.m-lbl {
		font-size: 10px;
		color: #64748b;
		text-transform: uppercase;
		font-weight: 700;
	}

	/* PoWs */
	.pows-section {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.pows-title {
		font-size: 10px;
		font-weight: 800;
		letter-spacing: 0.05em;
		color: #64748b;
	}

	.pows-list {
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	.pow-item {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 4px 8px;
		font-size: 11px;
		text-decoration: none;
		color: #0f172a;
	}

	.pow-item:hover {
		border-color: #0f172a;
	}

	.pow-hash {
		font-family: monospace;
		font-size: 10px;
		color: #64748b;
	}

	.skills-row {
		display: flex;
		flex-wrap: wrap;
		gap: 6px;
	}

	.skill-tag {
		font-size: 10px;
		font-weight: 700;
		padding: 2px 6px;
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
	}

	.notes-preview {
		font-size: 11px;
		background: #fefce8;
		border: 1px solid #fef08a;
		padding: 6px 10px;
		color: #854d0e;
	}

	.card-footer {
		display: flex;
		gap: 10px;
		margin-top: auto;
		border-top: 1px solid #e2e8f0;
		padding-top: 12px;
	}

	.btn-profile {
		flex: 1;
		text-align: center;
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 8px 12px;
		font-size: 12px;
		font-weight: 700;
		color: #0f172a;
		text-decoration: none;
	}

	.btn-hire {
		flex: 1;
		text-align: center;
		background: #0f172a;
		border: 1px solid #0f172a;
		padding: 8px 12px;
		font-size: 12px;
		font-weight: 700;
		color: #ffffff;
		text-decoration: none;
	}

	.empty-state {
		grid-column: 1 / -1;
		text-align: center;
		padding: 60px 20px;
		background: #ffffff;
		border: 1px solid #0f172a;
	}

	.btn-reset {
		background: #0f172a;
		color: #ffffff;
		border: none;
		padding: 8px 16px;
		font-size: 13px;
		font-weight: 700;
		margin-top: 12px;
		cursor: pointer;
	}

	/* Modal */
	.modal-backdrop {
		position: fixed;
		inset: 0;
		background: rgba(15, 23, 42, 0.6);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
		padding: 20px;
	}

	.modal-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		max-width: 540px;
		width: 100%;
		display: flex;
		flex-direction: column;
	}

	.modal-header {
		background: #ded8cc;
		border-bottom: 2px solid #0f172a;
		padding: 12px 18px;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.modal-header h2 {
		margin: 0;
		font-size: 15px;
		font-weight: 800;
	}

	.btn-close {
		background: none;
		border: none;
		font-size: 18px;
		font-weight: 800;
		cursor: pointer;
	}

	.modal-body {
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.form-group label {
		font-size: 12px;
		font-weight: 700;
	}

	.form-group select, .form-group textarea {
		border: 1px solid #0f172a;
		padding: 8px 10px;
		font-size: 13px;
		outline: none;
	}

	.modal-actions {
		display: flex;
		justify-content: flex-end;
		gap: 10px;
		margin-top: 8px;
	}

	.btn-cancel {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 8px 16px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-submit {
		background: #0f172a;
		color: #ffffff;
		border: none;
		padding: 8px 16px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	@media (max-width: 800px) {
		.filter-options-grid {
			grid-template-columns: 1fr;
		}
		.search-row {
			flex-direction: column;
			align-items: stretch;
		}
	}
</style>
