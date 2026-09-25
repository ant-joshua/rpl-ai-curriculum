<script lang="ts">
	let { data } = $props<{ data: { jobs: any[] } }>();

	let filterLocation = $state('all');
	let filterMinScore = $state(0);
	let searchQuery = $state('');

	let jobs = $derived(data?.jobs || []);

	let filteredJobs = $derived(
		jobs.filter((j: any) => {
			if (filterLocation !== 'all' && j.location_type !== filterLocation) return false;
			if (filterMinScore > 0 && (j.min_defense_score || 0) > filterMinScore) return false;
			if (searchQuery.trim()) {
				const q = searchQuery.toLowerCase();
				const matchTitle = j.title?.toLowerCase().includes(q);
				const matchCompany = j.company_name?.toLowerCase().includes(q);
				const matchSkills = (j.required_skills || []).some((s: string) => s.toLowerCase().includes(q));
				if (!matchTitle && !matchCompany && !matchSkills) return false;
			}
			return true;
		})
	);

	// Application modal state
	let selectedJob = $state<any>(null);
	let coverNote = $state('');
	let applying = $state(false);
	let applySuccess = $state('');
	let applyError = $state('');

	function openApplyModal(job: any) {
		selectedJob = job;
		applySuccess = '';
		applyError = '';
		coverNote = 'Halo Tim Recruiter, saya melampirkan portofolio teknis verified PoW dan skor AI Defense saya untuk posisi ini.';
	}

	function closeApplyModal() {
		selectedJob = null;
		applying = false;
		applySuccess = '';
		applyError = '';
	}

	async function submitApplication() {
		if (!selectedJob) return;
		applying = true;
		applySuccess = '';
		applyError = '';

		try {
			const res = await fetch(`/api/jobs/${selectedJob.id}/apply`, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json'
				},
				body: JSON.stringify({
					coverNote
				})
			});
			const json = await res.json().catch(() => ({}));

			if (!res.ok || !json.success) {
				applyError = json.error || 'Gagal mengirimkan lamaran pekerjaan.';
			} else {
				applySuccess = json.message || 'Lamaran berhasil terkirim!';
				// Increment application count locally
				selectedJob.applications_count = (selectedJob.applications_count || 0) + 1;
				setTimeout(() => {
					closeApplyModal();
				}, 2200);
			}
		} catch (err: any) {
			applyError = err.message || 'Terjadi kesalahan jaringan saat melamar.';
		} finally {
			applying = false;
		}
	}
</script>

<svelte:head>
	<title>Bursa Kerja Engineering Verified PoW — NextWork LMS</title>
	<meta name="description" content="Temukan lowongan kerja remote & edge systems engineering. Lamar dalam 1-klik menggunakan Proof of Work & AI Defense verified credentials." />
</svelte:head>

<div class="jobs-page-root">
	<!-- Hero Section -->
	<header class="jobs-hero">
		<div class="hero-top">
			<span class="hero-tag">💼 TALENT PIPELINE & OPPORTUNITIES</span>
			<span class="hero-meta">NEXTWORK VERIFIED JOB BOARD</span>
		</div>
		<h1 class="hero-title">Bursa Kerja & Rekrutmen Berbasis Bukti Kerja</h1>
		<p class="hero-desc">
			Lamar posisi engineering impian dalam <strong>1-Click</strong>. Rekruter meninjau langsung bukti kode nyata, verifikasi SHA-256 Cloudflare D1, dan skor Oral Defense AI Anda tanpa seleksi berkas konvensional.
		</p>

		<!-- Search & Filter Bar -->
		<div class="filter-bar">
			<div class="search-box">
				<input
					type="text"
					bind:value={searchQuery}
					placeholder="Cari posisi, perusahaan, atau skill (e.g. Cloudflare, Svelte, D1, Distributed)..."
					class="search-input"
				/>
			</div>
			<div class="chips-row">
				<span class="chips-label">Lokasi:</span>
				{#each [
					{ id: 'all', label: 'Semua' },
					{ id: 'remote', label: '🌐 Remote' },
					{ id: 'hybrid', label: '🏢 Hybrid' },
					{ id: 'onsite', label: '📍 Onsite' }
				] as loc}
					<button
						type="button"
						class="filter-chip"
						class:active={filterLocation === loc.id}
						onclick={() => (filterLocation = loc.id)}
					>
						{loc.label}
					</button>
				{/each}

				<span class="chips-label ml-4">Min Defense:</span>
				{#each [
					{ score: 0, label: 'Bebas' },
					{ score: 75, label: '≥ 75' },
					{ score: 85, label: '≥ 85 (Master)' }
				] as sc}
					<button
						type="button"
						class="filter-chip"
						class:active={filterMinScore === sc.score}
						onclick={() => (filterMinScore = sc.score)}
					>
						{sc.label}
					</button>
				{/each}
			</div>
		</div>
	</header>

	<!-- Job List Grid -->
	<main class="jobs-container">
		<div class="section-meta-header">
			<span class="meta-count">Menampilkan <strong>{filteredJobs.length}</strong> Lowongan Aktif</span>
			<span class="meta-edge-hint">⚡ 100% Direct Recruiter Response via Edge D1</span>
		</div>

		{#if filteredJobs.length === 0}
			<div class="empty-jobs">
				<p class="empty-title">Tidak ada lowongan yang sesuai kriteria filter.</p>
				<button type="button" class="btn-reset" onclick={() => { filterLocation = 'all'; filterMinScore = 0; searchQuery = ''; }}>
					Reset Filter
				</button>
			</div>
		{:else}
			<div class="jobs-grid">
				{#each filteredJobs as job}
					<article class="job-card">
						<div class="jc-header">
							<div class="jc-brand">
								<span class="company-name">{job.company_name}</span>
								<span class="loc-badge {job.location_type}">{job.location_name}</span>
							</div>
							<div class="jc-salary-tag">{job.salary_range || 'Kompetitif'}</div>
						</div>

						<h2 class="jc-title">{job.title}</h2>
						<p class="jc-desc">{job.description}</p>

						{#if job.requirements}
							<div class="jc-reqs">
								<span class="req-label">Kriteria:</span>
								<p class="req-text">{job.requirements}</p>
							</div>
						{/if}

						<div class="jc-skills-row">
							{#each (job.required_skills || []) as skill}
								<span class="skill-tag">#{skill}</span>
							{/each}
						</div>

						<div class="jc-footer">
							<div class="defense-threshold-badge">
								<span class="dt-icon">🛡️</span>
								<span class="dt-text">Min AI Defense: <strong>{job.min_defense_score || 75}/100</strong></span>
							</div>

							<div class="jc-actions">
								<span class="applicants-count">👥 {job.applications_count || 0} pelamar</span>
								<button type="button" class="btn-apply-pow" onclick={() => openApplyModal(job)}>
									🚀 1-Click PoW Apply
								</button>
							</div>
						</div>
					</article>
				{/each}
			</div>
		{/if}
	</main>

	<!-- 1-Click PoW Apply Modal -->
	{#if selectedJob}
		<div class="modal-backdrop" onclick={closeApplyModal}>
			<div class="modal-card" onclick={(e) => e.stopPropagation()}>
				<div class="mc-header">
					<div class="mc-title-box">
						<span class="mc-sub">1-CLICK PROOF OF WORK APPLICATION</span>
						<h3 class="mc-title">{selectedJob.title}</h3>
						<span class="mc-company">{selectedJob.company_name} · {selectedJob.location_name}</span>
					</div>
					<button type="button" class="btn-close" onclick={closeApplyModal}>✕</button>
				</div>

				<div class="mc-body">
					{#if applySuccess}
						<div class="apply-success-box">
							<span class="as-icon">✅</span>
							<h4>{applySuccess}</h4>
							<p>Recruiter akan menerima profil verified PoW Anda di dashboard mereka.</p>
						</div>
					{:else}
						{#if applyError}
							<div class="apply-error-box">
								⚠️ {applyError}
							</div>
						{/if}

						<div class="pow-attachment-callout">
							<span class="pac-icon">📎</span>
							<div class="pac-content">
								<strong>Bukti Otomatis yang Dilampirkan:</strong>
								<ul class="pac-list">
									<li>✓ Ringkasan Submission Proof of Work (PoW) & Dokumen Arsitektur</li>
									<li>✓ Skor Resmi Oral Defense AI ({selectedJob.min_defense_score}+ disyaratkan)</li>
									<li>✓ Hash Kriptografis SHA-256 Integritas Kode & D1 Ledger</li>
								</ul>
							</div>
						</div>

						<div class="form-group">
							<label for="cover-note" class="form-label">Catatan Singkat untuk Recruiter (Cover Note):</label>
							<textarea
								id="cover-note"
								bind:value={coverNote}
								rows="4"
								class="cover-textarea"
								placeholder="Tuliskan pengalaman atau motivasi singkat Anda..."
							></textarea>
						</div>

						<div class="mc-actions">
							<button type="button" class="btn-cancel" onclick={closeApplyModal} disabled={applying}>
								Batal
							</button>
							<button type="button" class="btn-submit-apply" onclick={submitApplication} disabled={applying}>
								{applying ? 'Mengirimkan Lamaran...' : '🚀 Kirim Lamaran (1-Click PoW)'}
							</button>
						</div>
					{/if}
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.jobs-page-root {
		max-width: 1100px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem 1.5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #0f172a;
	}

	.jobs-hero {
		background: #f8f6f1;
		border: 2px solid #0f172a;
		padding: 2rem;
		margin-bottom: 2rem;
	}

	.hero-top {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.75rem;
		border-bottom: 1px dashed #ded8cc;
		padding-bottom: 0.5rem;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		font-weight: 800;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
	}

	.hero-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0 0 1.5rem 0;
		line-height: 1.5;
	}

	.filter-bar {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		border-top: 1px solid #cbd5e1;
		padding-top: 1.25rem;
	}

	.search-input {
		width: 100%;
		padding: 0.65rem 0.85rem;
		font-size: 0.875rem;
		border: 1.5px solid #0f172a;
		background: #ffffff;
		box-sizing: border-box;
	}

	.chips-row {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.chips-label {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		color: #64748b;
		margin-right: 0.2rem;
	}

	.filter-chip {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.3rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.filter-chip.active {
		background: #1e3a5f;
		color: #ffffff;
	}

	.section-meta-header {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.75rem;
		color: #64748b;
		margin-bottom: 1rem;
		padding-bottom: 0.4rem;
		border-bottom: 1px solid #e2e8f0;
	}

	.jobs-grid {
		display: grid;
		grid-template-columns: 1fr;
		gap: 1.25rem;
	}

	.job-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		transition: transform 0.15s ease;
	}

	.job-card:hover {
		transform: translateY(-2px);
	}

	.jc-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 0.75rem;
		flex-wrap: wrap;
	}

	.jc-brand {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.company-name {
		font-family: monospace;
		font-size: 0.8125rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.loc-badge {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.15rem 0.45rem;
		border: 1px solid #0f172a;
		background: #f8f6f1;
	}

	.loc-badge.remote {
		background: #ecfdf5;
		color: #065f46;
		border-color: #059669;
	}

	.jc-salary-tag {
		font-family: monospace;
		font-size: 0.8125rem;
		font-weight: 800;
		color: #0f172a;
		background: #fef08a;
		border: 1px solid #0f172a;
		padding: 0.2rem 0.5rem;
	}

	.jc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 800;
		margin: 0;
		color: #0f172a;
	}

	.jc-desc {
		font-size: 0.875rem;
		color: #334155;
		line-height: 1.45;
		margin: 0;
	}

	.jc-reqs {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.5rem 0.75rem;
		font-size: 0.75rem;
	}

	.req-label {
		font-weight: 700;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.2rem;
	}

	.req-text {
		color: #475569;
		margin: 0;
	}

	.jc-skills-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.skill-tag {
		font-family: monospace;
		font-size: 0.6875rem;
		background: #f1f5f9;
		color: #334155;
		padding: 0.15rem 0.4rem;
		border: 1px solid #cbd5e1;
	}

	.jc-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-top: 0.5rem;
		border-top: 1px dashed #cbd5e1;
		padding-top: 0.85rem;
		flex-wrap: wrap;
		gap: 0.75rem;
	}

	.defense-threshold-badge {
		font-family: monospace;
		font-size: 0.75rem;
		color: #1e3a5f;
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}

	.jc-actions {
		display: flex;
		align-items: center;
		gap: 0.85rem;
	}

	.applicants-count {
		font-family: monospace;
		font-size: 0.75rem;
		color: #64748b;
	}

	.btn-apply-pow {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.5rem 1rem;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-apply-pow:hover {
		background: #0f172a;
	}

	.empty-jobs {
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 3rem 2rem;
		text-align: center;
	}

	.btn-reset {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.4rem 0.85rem;
		cursor: pointer;
	}

	/* Modal Styles */
	.modal-backdrop {
		position: fixed;
		inset: 0;
		background: rgba(15, 23, 42, 0.65);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 9999;
		padding: 1rem;
	}

	.modal-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		max-width: 620px;
		width: 100%;
		display: flex;
		flex-direction: column;
		box-sizing: border-box;
	}

	.mc-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		padding: 1.25rem 1.5rem;
		background: #f8f6f1;
		border-bottom: 2px solid #0f172a;
	}

	.mc-sub {
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 800;
		color: #1e3a5f;
		display: block;
	}

	.mc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 800;
		margin: 0.25rem 0;
		color: #0f172a;
	}

	.mc-company {
		font-size: 0.75rem;
		color: #475569;
		font-family: monospace;
	}

	.btn-close {
		background: transparent;
		border: none;
		font-size: 1.25rem;
		cursor: pointer;
		font-weight: 700;
	}

	.mc-body {
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.pow-attachment-callout {
		background: #f0fdf4;
		border: 1px solid #86efac;
		padding: 0.85rem 1rem;
		display: flex;
		gap: 0.75rem;
	}

	.pac-list {
		margin: 0.35rem 0 0 0;
		padding-left: 0;
		list-style: none;
		font-size: 0.75rem;
		color: #166534;
		line-height: 1.45;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.form-label {
		font-family: monospace;
		font-size: 0.75rem;
		font-weight: 700;
		color: #334155;
	}

	.cover-textarea {
		width: 100%;
		border: 1.5px solid #0f172a;
		padding: 0.65rem 0.85rem;
		font-family: inherit;
		font-size: 0.8125rem;
		box-sizing: border-box;
		resize: vertical;
	}

	.mc-actions {
		display: flex;
		justify-content: flex-end;
		gap: 0.65rem;
		margin-top: 0.5rem;
	}

	.btn-cancel {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.5rem 1rem;
		font-size: 0.8125rem;
		cursor: pointer;
	}

	.btn-submit-apply {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		padding: 0.5rem 1.25rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.apply-success-box {
		text-align: center;
		padding: 2rem 1rem;
	}

	.as-icon {
		font-size: 2.5rem;
	}

	.apply-error-box {
		background: #fef2f2;
		border: 1px solid #f87171;
		color: #b91c1c;
		padding: 0.75rem 1rem;
		font-size: 0.8125rem;
	}
</style>
