<script lang="ts">
	let { data } = $props<{ data: { applications: any[]; jobs: any[] } }>();

	let applications = $state(data?.applications || []);
	let jobs = $state(data?.jobs || []);
	let selectedJobId = $state('all');
	let searchQuery = $state('');

	// Modal / Inspector state
	let activeApp = $state<any | null>(null);
	let editNotes = $state('');
	let editInterviewTime = $state('');
	let editInterviewLink = $state('');
	let isSaving = $state(false);
	let saveMessage = $state('');

	let filteredApps = $derived(
		applications.filter((a: any) => {
			if (selectedJobId !== 'all' && a.job_id !== selectedJobId) return false;
			if (searchQuery.trim()) {
				const q = searchQuery.toLowerCase();
				const matchName = (a.candidate_name || '').toLowerCase().includes(q);
				const matchUsername = (a.candidate_username || '').toLowerCase().includes(q);
				const matchJob = (a.job_title || '').toLowerCase().includes(q);
				const matchNotes = (a.cover_note || '').toLowerCase().includes(q);
				if (!matchName && !matchUsername && !matchJob && !matchNotes) return false;
			}
			return true;
		})
	);

	let appliedList = $derived(filteredApps.filter((a: any) => a.status === 'applied'));
	let reviewingList = $derived(filteredApps.filter((a: any) => a.status === 'reviewing'));
	let interviewList = $derived(filteredApps.filter((a: any) => a.status === 'interview'));
	let hiredList = $derived(filteredApps.filter((a: any) => a.status === 'hired'));
	let rejectedList = $derived(filteredApps.filter((a: any) => a.status === 'rejected'));

	let showRejected = $state(false);

	function openInspector(app: any) {
		activeApp = app;
		editNotes = app.recruiter_notes || '';
		editInterviewTime = app.interview_time || '';
		editInterviewLink = app.interview_link || '';
		saveMessage = '';
	}

	function closeInspector() {
		activeApp = null;
		saveMessage = '';
	}

	async function updateAppStatus(appId: string, newStatus: string, options?: { notes?: string; time?: string; link?: string }) {
		isSaving = true;
		try {
			const payload: any = { status: newStatus };
			if (options?.notes !== undefined) payload.recruiterNotes = options.notes;
			if (options?.time !== undefined) payload.interviewTime = options.time;
			if (options?.link !== undefined) payload.interviewLink = options.link;

			const res = await fetch(`/api/recruiter/applications/${appId}/status`, {
				method: 'PATCH',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify(payload)
			});
			const json = await res.json();
			if (json.success) {
				applications = applications.map((item: any) => {
					if (item.id === appId) {
						return {
							...item,
							status: newStatus,
							recruiter_notes: payload.recruiterNotes !== undefined ? payload.recruiterNotes : item.recruiter_notes,
							interview_time: payload.interviewTime !== undefined ? payload.interviewTime : item.interview_time,
							interview_link: payload.interviewLink !== undefined ? payload.interviewLink : item.interview_link,
							updated_at: json.data?.updatedAt || new Date().toISOString()
						};
					}
					return item;
				});

				if (activeApp && activeApp.id === appId) {
					activeApp.status = newStatus;
					if (payload.recruiterNotes !== undefined) activeApp.recruiter_notes = payload.recruiterNotes;
					if (payload.interviewTime !== undefined) activeApp.interview_time = payload.interviewTime;
					if (payload.interviewLink !== undefined) activeApp.interview_link = payload.interviewLink;
				}

				saveMessage = 'Status & catatan berhasil disimpan!';
				setTimeout(() => { saveMessage = ''; }, 3000);
			} else {
				alert(json.error || 'Gagal mengubah status');
			}
		} catch (e: any) {
			alert('Network error: ' + e.message);
		} finally {
			isSaving = false;
		}
	}

	async function saveNotesOnly() {
		if (!activeApp) return;
		await updateAppStatus(activeApp.id, activeApp.status, {
			notes: editNotes,
			time: editInterviewTime,
			link: editInterviewLink
		});
	}
</script>

<svelte:head>
	<title>Recruiter Kanban Pipeline & ATS — NextWork</title>
</svelte:head>

<div class="ats-page">
	<!-- Top Navigation Banner -->
	<header class="ats-header">
		<div class="ats-container">
			<div class="breadcrumb">
				<a href="/jobs">← Bursa Kerja</a>
				<span>/</span>
				<span>Recruiter Portal</span>
				<span>/</span>
				<span class="active">Kanban ATS</span>
			</div>

			<div class="header-main">
				<div>
					<h1>Kanban ATS & Candidate Pipeline</h1>
					<p class="subtitle">
						Tinjau lamaran teknis berbasis Proof of Work (PoW) terverifikasi, skor oral defense, dan jadwalkan sesi wawancara.
					</p>
				</div>
				<div class="header-actions">
					<a href="/recruiter/search" class="btn btn-primary" style="background: #1e3a5f; color: #ffffff; border: 1px solid #0f172a;">
						<span>⭐</span> Advanced Search & Shortlist
					</a>
					<a href="/jobs" class="btn btn-secondary">
						<span>📋</span> Lihat Lowongan
					</a>
					<a href="/explore/talent" class="btn btn-secondary">
						<span>🔍</span> Talent Pool
					</a>
				</div>
			</div>

			<!-- Filter Bar -->
			<div class="filter-bar">
				<div class="filter-item">
					<label for="job-select">Posisi Lowongan:</label>
					<select id="job-select" bind:value={selectedJobId}>
						<option value="all">Semua Lowongan ({applications.length})</option>
						{#each jobs as job}
							<option value={job.id}>{job.title} — {job.company_name}</option>
						{/each}
					</select>
				</div>

				<div class="filter-item search-box">
					<label for="search-input">Cari Kandidat:</label>
					<input
						id="search-input"
						type="text"
						placeholder="Nama, username, skill..."
						bind:value={searchQuery}
					/>
				</div>

				<div class="stats-pills">
					<span class="stat-pill applied">Masuk: {appliedList.length}</span>
					<span class="stat-pill reviewing">Review: {reviewingList.length}</span>
					<span class="stat-pill interview">Interview: {interviewList.length}</span>
					<span class="stat-pill hired">Hired: {hiredList.length}</span>
				</div>
			</div>
		</div>
	</header>

	<main class="ats-container kanban-wrapper">
		<!-- Kanban Columns Grid -->
		<div class="kanban-grid">
			<!-- Column 1: Applied -->
			<div class="kanban-col">
				<div class="col-header applied-header">
					<div class="col-title">
						<span class="dot applied-dot"></span>
						<h3>Lamaran Masuk</h3>
					</div>
					<span class="col-badge">{appliedList.length}</span>
				</div>

				<div class="col-body">
					{#if appliedList.length === 0}
						<div class="empty-col">Belum ada lamaran baru</div>
					{:else}
						{#each appliedList as app}
							<!-- Card -->
							<div class="candidate-card" onclick={() => openInspector(app)} role="button" tabindex="0" onkeydown={(e) => e.key === 'Enter' && openInspector(app)}>
								<div class="card-top">
									<div class="candidate-avatar">
										{#if app.candidate_avatar}
											<img src={app.candidate_avatar} alt={app.candidate_name} />
										{:else}
											<div class="avatar-fallback">{(app.candidate_name || 'U').charAt(0)}</div>
										{/if}
									</div>
									<div class="candidate-meta">
										<h4 class="name">{app.candidate_name || app.candidate_username}</h4>
										<span class="username">@{app.candidate_username}</span>
									</div>
								</div>

								<div class="job-tag">{app.job_title}</div>

								{#if app.candidate_headline}
									<p class="headline">{app.candidate_headline}</p>
								{/if}

								<div class="card-proof-row">
									<div class="score-badge" class:high={app.defense_score >= 85} class:medium={app.defense_score >= 70 && app.defense_score < 85}>
										<span class="score-lbl">Oral Defense</span>
										<span class="score-val">{app.defense_score}/100</span>
									</div>
									{#if app.pow_sha256}
										<span class="pow-badge" title="SHA-256 Verified PoW">
											🔒 SHA-256
										</span>
									{/if}
								</div>

								<div class="card-footer-actions">
									<button
										type="button"
										class="btn-col-action"
										onclick={(e) => { e.stopPropagation(); updateAppStatus(app.id, 'reviewing'); }}
									>
										Mulai Review →
									</button>
								</div>
							</div>
						{/each}
					{/if}
				</div>
			</div>

			<!-- Column 2: Reviewing -->
			<div class="kanban-col">
				<div class="col-header reviewing-header">
					<div class="col-title">
						<span class="dot reviewing-dot"></span>
						<h3>Sedang Direview</h3>
					</div>
					<span class="col-badge">{reviewingList.length}</span>
				</div>

				<div class="col-body">
					{#if reviewingList.length === 0}
						<div class="empty-col">Tidak ada kandidat sedang direview</div>
					{:else}
						{#each reviewingList as app}
							<div class="candidate-card" onclick={() => openInspector(app)} role="button" tabindex="0" onkeydown={(e) => e.key === 'Enter' && openInspector(app)}>
								<div class="card-top">
									<div class="candidate-avatar">
										{#if app.candidate_avatar}
											<img src={app.candidate_avatar} alt={app.candidate_name} />
										{:else}
											<div class="avatar-fallback">{(app.candidate_name || 'U').charAt(0)}</div>
										{/if}
									</div>
									<div class="candidate-meta">
										<h4 class="name">{app.candidate_name || app.candidate_username}</h4>
										<span class="username">@{app.candidate_username}</span>
									</div>
								</div>

								<div class="job-tag">{app.job_title}</div>

								<div class="card-proof-row">
									<div class="score-badge" class:high={app.defense_score >= 85}>
										<span class="score-lbl">Defense</span>
										<span class="score-val">{app.defense_score}/100</span>
									</div>
									{#if app.pow_title}
										<span class="pow-title-tag">{app.pow_title}</span>
									{/if}
								</div>

								{#if app.recruiter_notes}
									<p class="recruiter-note-preview">📝 {app.recruiter_notes}</p>
								{/if}

								<div class="card-footer-actions">
									<button
										type="button"
										class="btn-col-action btn-invite"
										onclick={(e) => { e.stopPropagation(); openInspector(app); }}
									>
										Jadwalkan Wawancara →
									</button>
								</div>
							</div>
						{/each}
					{/if}
				</div>
			</div>

			<!-- Column 3: Interview -->
			<div class="kanban-col">
				<div class="col-header interview-header">
					<div class="col-title">
						<span class="dot interview-dot"></span>
						<h3>Jadwal Wawancara</h3>
					</div>
					<span class="col-badge">{interviewList.length}</span>
				</div>

				<div class="col-body">
					{#if interviewList.length === 0}
						<div class="empty-col">Belum ada wawancara dijadwalkan</div>
					{:else}
						{#each interviewList as app}
							<div class="candidate-card" onclick={() => openInspector(app)} role="button" tabindex="0" onkeydown={(e) => e.key === 'Enter' && openInspector(app)}>
								<div class="card-top">
									<div class="candidate-avatar">
										{#if app.candidate_avatar}
											<img src={app.candidate_avatar} alt={app.candidate_name} />
										{:else}
											<div class="avatar-fallback">{(app.candidate_name || 'U').charAt(0)}</div>
										{/if}
									</div>
									<div class="candidate-meta">
										<h4 class="name">{app.candidate_name || app.candidate_username}</h4>
										<span class="username">@{app.candidate_username}</span>
									</div>
								</div>

								<div class="job-tag">{app.job_title}</div>

								{#if app.interview_time}
									<div class="interview-time-box">
										🕒 {app.interview_time}
									</div>
								{/if}

								<div class="card-proof-row">
									<div class="score-badge high">
										<span class="score-lbl">Defense</span>
										<span class="score-val">{app.defense_score}/100</span>
									</div>
									{#if app.interview_link}
										<a href={app.interview_link} target="_blank" rel="noreferrer" class="meet-link" onclick={(e) => e.stopPropagation()}>
											🔗 Buka Meet
										</a>
									{/if}
								</div>

								<div class="card-footer-actions dual">
									<button
										type="button"
										class="btn-col-action btn-hire"
										onclick={(e) => { e.stopPropagation(); updateAppStatus(app.id, 'hired'); }}
									>
										✓ Hired
									</button>
									<button
										type="button"
										class="btn-col-action btn-reject"
										onclick={(e) => { e.stopPropagation(); updateAppStatus(app.id, 'rejected'); }}
									>
										Tolak
									</button>
								</div>
							</div>
						{/each}
					{/if}
				</div>
			</div>

			<!-- Column 4: Hired -->
			<div class="kanban-col">
				<div class="col-header hired-header">
					<div class="col-title">
						<span class="dot hired-dot"></span>
						<h3>Lolos / Hired</h3>
					</div>
					<span class="col-badge">{hiredList.length}</span>
				</div>

				<div class="col-body">
					{#if hiredList.length === 0}
						<div class="empty-col">Belum ada kandidat di-hire</div>
					{:else}
						{#each hiredList as app}
							<div class="candidate-card hired-card" onclick={() => openInspector(app)} role="button" tabindex="0" onkeydown={(e) => e.key === 'Enter' && openInspector(app)}>
								<div class="card-top">
									<div class="candidate-avatar">
										{#if app.candidate_avatar}
											<img src={app.candidate_avatar} alt={app.candidate_name} />
										{:else}
											<div class="avatar-fallback">{(app.candidate_name || 'U').charAt(0)}</div>
										{/if}
									</div>
									<div class="candidate-meta">
										<h4 class="name">{app.candidate_name || app.candidate_username}</h4>
										<span class="username">@{app.candidate_username}</span>
									</div>
								</div>

								<div class="job-tag">{app.job_title}</div>

								<div class="hired-badge-row">
									<span>🏆 Offer Accepted</span>
									<span class="hired-score">{app.defense_score}/100</span>
								</div>
							</div>
						{/each}
					{/if}
				</div>
			</div>
		</div>

		<!-- Optional Rejected/Archived Drawer -->
		<div class="archived-section">
			<button type="button" class="btn-toggle-archived" onclick={() => showRejected = !showRejected}>
				{showRejected ? '▼ Sembunyikan Arsip Ditolak' : `▶ Lihat Berkas Ditolak / Arsip (${rejectedList.length})`}
			</button>

			{#if showRejected}
				<div class="rejected-grid">
					{#if rejectedList.length === 0}
						<p class="empty-msg">Tidak ada kandidat di arsip ditolak.</p>
					{:else}
						{#each rejectedList as app}
							<div class="rejected-card">
								<span class="name">{app.candidate_name}</span>
								<span class="pos">({app.job_title})</span>
								<span class="score">Skor: {app.defense_score}</span>
								<button type="button" class="btn-restore" onclick={() => updateAppStatus(app.id, 'applied')}>
									Pulihkan ke Masuk ↺
								</button>
							</div>
						{/each}
					{/if}
				</div>
			{/if}
		</div>
	</main>

	<!-- Quick-View PoW Inspector Modal -->
	{#if activeApp}
		<div class="modal-backdrop" onclick={closeInspector} role="button" tabindex="-1" onkeydown={(e) => e.key === 'Escape' && closeInspector()}>
			<div class="inspector-drawer" onclick={(e) => e.stopPropagation()} role="dialog" aria-modal="true" tabindex="0">
				<div class="drawer-header">
					<div class="drawer-title-meta">
						<span class="drawer-status-pill {activeApp.status}">{activeApp.status.toUpperCase()}</span>
						<h2>{activeApp.candidate_name || activeApp.candidate_username}</h2>
						<p class="drawer-job">{activeApp.job_title} &bull; {activeApp.company_name}</p>
					</div>
					<button type="button" class="btn-close" onclick={closeInspector}>✕</button>
				</div>

				<div class="drawer-content">
					<!-- Proof of Work Verification Box -->
					<div class="proof-verification-box">
						<div class="box-head">
							<h3>Bukti Proof of Work & Oral Defense</h3>
							{#if activeApp.pow_document_id}
								<a href="/verify/pow/{activeApp.pow_document_id}" target="_blank" class="btn-inspect-pow">
									Buka Inspektor PoW ↗
								</a>
							{/if}
						</div>

						<div class="proof-details-grid">
							<div class="detail-cell">
								<span class="lbl">Skor AI Oral Defense</span>
								<strong class="val score">{activeApp.defense_score}/100</strong>
							</div>
							<div class="detail-cell">
								<span class="lbl">Dokumen PoW</span>
								<strong class="val">{activeApp.pow_title || 'Arsitektur Proyek LMS'}</strong>
							</div>
							<div class="detail-cell">
								<span class="lbl">SHA-256 Digest</span>
								<code class="val hash">{activeApp.pow_sha256 ? activeApp.pow_sha256.substring(0, 16) + '...' : 'Verified Valid'}</code>
							</div>
							<div class="detail-cell">
								<span class="lbl">Profil Kandidat</span>
								<a href="/portfolio/{activeApp.candidate_username}" target="_blank" class="val profile-link">
									@{activeApp.candidate_username} ↗
								</a>
							</div>
						</div>
					</div>

					<!-- Candidate Cover Pitch -->
					<div class="pitch-box">
						<h4>Pitch / Catatan Pelamar:</h4>
						<p class="pitch-text">
							{activeApp.cover_note || 'Tidak ada catatan pelamar.'}
						</p>
					</div>

					<!-- Recruiter Workspace & Notes -->
					<div class="recruiter-notes-box">
						<h4>Catatan Evaluasi Internal Rekruter</h4>
						<textarea
							placeholder="Tuliskan catatan teknis hasil wawancara, kelebihan arsitektur, kesesuaian tim..."
							bind:value={editNotes}
							rows="3"
						></textarea>

						<div class="interview-scheduling-row">
							<div class="schedule-field">
								<label for="sched-time">Jadwal Sesi Wawancara:</label>
								<input
									id="sched-time"
									type="text"
									placeholder="Contoh: 28 Sep 2026, 14:00 WIB"
									bind:value={editInterviewTime}
								/>
							</div>
							<div class="schedule-field">
								<label for="sched-link">Meeting URL / Google Meet:</label>
								<input
									id="sched-link"
									type="url"
									placeholder="https://meet.google.com/..."
									bind:value={editInterviewLink}
								/>
							</div>
						</div>

						<div class="save-actions-row">
							<button type="button" class="btn btn-save" onclick={saveNotesOnly} disabled={isSaving}>
								{isSaving ? 'Menyimpan...' : '💾 Simpan Catatan & Jadwal'}
							</button>
							{#if saveMessage}
								<span class="save-success-msg">✓ {saveMessage}</span>
							{/if}
						</div>
					</div>

					<!-- Status Transition Pipeline Controls -->
					<div class="pipeline-actions-box">
						<h4>Pindahkan Status Lamaran</h4>
						<div class="pipeline-buttons">
							<button
								type="button"
								class="btn-flow"
								class:current={activeApp.status === 'applied'}
								onclick={() => updateAppStatus(activeApp.id, 'applied')}
							>
								1. Masuk
							</button>
							<button
								type="button"
								class="btn-flow"
								class:current={activeApp.status === 'reviewing'}
								onclick={() => updateAppStatus(activeApp.id, 'reviewing')}
							>
								2. Review
							</button>
							<button
								type="button"
								class="btn-flow"
								class:current={activeApp.status === 'interview'}
								onclick={() => updateAppStatus(activeApp.id, 'interview')}
							>
								3. Wawancara
							</button>
							<button
								type="button"
								class="btn-flow btn-flow-hire"
								class:current={activeApp.status === 'hired'}
								onclick={() => updateAppStatus(activeApp.id, 'hired')}
							>
								4. Hired ✓
							</button>
							<button
								type="button"
								class="btn-flow btn-flow-reject"
								class:current={activeApp.status === 'rejected'}
								onclick={() => updateAppStatus(activeApp.id, 'rejected')}
							>
								✕ Tolak
							</button>
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	:global(:root) {
		--academic-blue: #1E3A5F;
		--academic-cream: #F8F6F1;
		--academic-khaki: #DED8CC;
		--academic-green: #2D7A4F;
		--academic-warning: #B8860B;
		--academic-brick: #A63D40;
		--academic-border: #0F172A;
		--academic-text: #0F172A;
		--academic-muted: #556270;
	}

	.ats-page {
		background-color: var(--academic-cream);
		min-height: 100vh;
		color: var(--academic-text);
		font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
		padding-bottom: 60px;
	}

	.ats-container {
		max-width: 1400px;
		margin: 0 auto;
		padding: 0 24px;
	}

	.ats-header {
		background: #ffffff;
		border-bottom: 2px solid var(--academic-border);
		padding: 24px 0 16px;
	}

	.breadcrumb {
		font-size: 13px;
		color: var(--academic-muted);
		display: flex;
		gap: 8px;
		margin-bottom: 12px;
	}

	.breadcrumb a {
		color: var(--academic-blue);
		text-decoration: none;
		font-weight: 600;
	}

	.breadcrumb .active {
		font-weight: 700;
		color: var(--academic-text);
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 20px;
		flex-wrap: wrap;
		margin-bottom: 20px;
	}

	.header-main h1 {
		font-size: 26px;
		font-weight: 800;
		color: var(--academic-blue);
		margin: 0 0 6px 0;
		letter-spacing: -0.5px;
	}

	.subtitle {
		font-size: 14px;
		color: var(--academic-muted);
		margin: 0;
		max-width: 760px;
		line-height: 1.4;
	}

	.header-actions {
		display: flex;
		gap: 10px;
	}

	.btn {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		padding: 8px 14px;
		font-size: 13px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		color: var(--academic-text);
		text-decoration: none;
		cursor: pointer;
		border-radius: 0;
	}

	.btn:hover {
		background: #ece7dc;
	}

	.filter-bar {
		display: flex;
		gap: 16px;
		align-items: center;
		flex-wrap: wrap;
		padding-top: 14px;
		border-top: 1px solid var(--academic-khaki);
	}

	.filter-item {
		display: flex;
		align-items: center;
		gap: 8px;
		font-size: 13px;
	}

	.filter-item label {
		font-weight: 700;
		color: var(--academic-blue);
	}

	.filter-item select,
	.filter-item input {
		padding: 6px 10px;
		font-size: 13px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		border-radius: 0;
	}

	.search-box input {
		width: 220px;
	}

	.stats-pills {
		display: flex;
		gap: 6px;
		margin-left: auto;
	}

	.stat-pill {
		font-size: 11px;
		font-weight: 700;
		padding: 4px 8px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
	}

	.stat-pill.applied { border-left: 4px solid var(--academic-blue); }
	.stat-pill.reviewing { border-left: 4px solid var(--academic-warning); }
	.stat-pill.interview { border-left: 4px solid #7c3aed; }
	.stat-pill.hired { border-left: 4px solid var(--academic-green); }

	/* Kanban Columns */
	.kanban-wrapper {
		margin-top: 24px;
	}

	.kanban-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 16px;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.kanban-grid {
			grid-template-columns: 1fr 1fr;
		}
	}

	@media (max-width: 640px) {
		.kanban-grid {
			grid-template-columns: 1fr;
		}
	}

	.kanban-col {
		background: #ffffff;
		border: 2px solid var(--academic-border);
		min-height: 480px;
		display: flex;
		flex-direction: column;
	}

	.col-header {
		padding: 12px 14px;
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 2px solid var(--academic-border);
		background: #fdfcf9;
	}

	.col-title {
		display: flex;
		align-items: center;
		gap: 8px;
	}

	.col-title h3 {
		font-size: 14px;
		font-weight: 800;
		margin: 0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.dot {
		width: 10px;
		height: 10px;
		display: inline-block;
		border: 1px solid var(--academic-border);
	}

	.applied-dot { background: var(--academic-blue); }
	.reviewing-dot { background: var(--academic-warning); }
	.interview-dot { background: #7c3aed; }
	.hired-dot { background: var(--academic-green); }

	.col-badge {
		font-size: 12px;
		font-weight: 800;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 2px 7px;
	}

	.col-body {
		padding: 12px;
		display: flex;
		flex-direction: column;
		gap: 12px;
		flex: 1;
	}

	.empty-col {
		text-align: center;
		padding: 40px 10px;
		font-size: 13px;
		color: var(--academic-muted);
		border: 1px dashed var(--academic-khaki);
		margin-top: 10px;
	}

	/* Candidate Card */
	.candidate-card {
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 12px;
		cursor: pointer;
		display: flex;
		flex-direction: column;
		gap: 8px;
		position: relative;
	}

	.candidate-card:hover {
		background: #ffffff;
		outline: 2px solid var(--academic-blue);
	}

	.candidate-card.hired-card {
		border-left: 4px solid var(--academic-green);
	}

	.card-top {
		display: flex;
		gap: 8px;
		align-items: center;
	}

	.candidate-avatar {
		width: 34px;
		height: 34px;
		flex-shrink: 0;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		overflow: hidden;
	}

	.candidate-avatar img {
		width: 100%;
		height: 100%;
		object-fit: cover;
	}

	.avatar-fallback {
		width: 100%;
		height: 100%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 800;
		color: var(--academic-blue);
		background: #ded8cc;
	}

	.candidate-meta {
		overflow: hidden;
	}

	.candidate-meta .name {
		font-size: 13px;
		font-weight: 700;
		margin: 0;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.candidate-meta .username {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.job-tag {
		font-size: 11px;
		font-weight: 700;
		color: var(--academic-blue);
		background: #ffffff;
		border: 1px solid var(--academic-khaki);
		padding: 2px 6px;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.headline {
		font-size: 12px;
		color: var(--academic-muted);
		margin: 0;
		line-height: 1.3;
		display: -webkit-box;
		-webkit-line-clamp: 2;
		-webkit-box-orient: vertical;
		overflow: hidden;
	}

	.card-proof-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 6px;
		padding-top: 4px;
		border-top: 1px dashed var(--academic-khaki);
	}

	.score-badge {
		font-size: 11px;
		font-weight: 700;
		padding: 2px 6px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
	}

	.score-badge.high {
		background: #e8f5e9;
		color: var(--academic-green);
		border-color: var(--academic-green);
	}

	.score-val {
		font-weight: 800;
	}

	.pow-badge {
		font-size: 10px;
		font-weight: 700;
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 2px 5px;
	}

	.pow-title-tag {
		font-size: 10px;
		color: var(--academic-muted);
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
		max-width: 130px;
	}

	.recruiter-note-preview {
		font-size: 11px;
		color: var(--academic-muted);
		margin: 0;
		font-style: italic;
		background: #ffffff;
		padding: 4px;
		border: 1px solid var(--academic-khaki);
	}

	.interview-time-box {
		font-size: 11px;
		font-weight: 700;
		color: #7c3aed;
		background: #f5f3ff;
		border: 1px solid #7c3aed;
		padding: 4px 6px;
	}

	.meet-link {
		font-size: 11px;
		font-weight: 700;
		color: #7c3aed;
		text-decoration: underline;
	}

	.card-footer-actions {
		margin-top: 4px;
	}

	.btn-col-action {
		width: 100%;
		padding: 6px;
		font-size: 11px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		cursor: pointer;
	}

	.btn-col-action:hover {
		background: var(--academic-blue);
		color: #ffffff;
	}

	.card-footer-actions.dual {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 6px;
	}

	.btn-hire {
		background: var(--academic-green);
		color: #ffffff;
		border-color: var(--academic-green);
	}

	.btn-hire:hover {
		background: #235f3d;
	}

	.btn-reject {
		background: #ffffff;
		color: var(--academic-brick);
		border-color: var(--academic-brick);
	}

	.btn-reject:hover {
		background: #fee2e2;
	}

	.hired-badge-row {
		display: flex;
		justify-content: space-between;
		font-size: 12px;
		font-weight: 800;
		color: var(--academic-green);
		padding: 4px;
		background: #e8f5e9;
		border: 1px solid var(--academic-green);
	}

	/* Archived Section */
	.archived-section {
		margin-top: 24px;
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 12px;
	}

	.btn-toggle-archived {
		background: none;
		border: none;
		font-size: 13px;
		font-weight: 700;
		color: var(--academic-muted);
		cursor: pointer;
	}

	.btn-toggle-archived:hover {
		color: var(--academic-text);
	}

	.rejected-grid {
		margin-top: 12px;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.rejected-card {
		display: flex;
		align-items: center;
		gap: 12px;
		font-size: 13px;
		padding: 8px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-khaki);
	}

	.rejected-card .name { font-weight: 700; }
	.rejected-card .pos { color: var(--academic-muted); }
	.rejected-card .score { margin-left: auto; font-weight: 600; }

	.btn-restore {
		font-size: 11px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		padding: 4px 8px;
		cursor: pointer;
	}

	/* Modal Drawer */
	.modal-backdrop {
		position: fixed;
		top: 0;
		left: 0;
		width: 100vw;
		height: 100vh;
		background: rgba(15, 23, 42, 0.4);
		display: flex;
		justify-content: flex-end;
		z-index: 9999;
	}

	.inspector-drawer {
		width: 580px;
		max-width: 90vw;
		background: #ffffff;
		border-left: 3px solid var(--academic-border);
		height: 100%;
		display: flex;
		flex-direction: column;
		overflow-y: auto;
	}

	.drawer-header {
		padding: 20px;
		border-bottom: 2px solid var(--academic-border);
		background: #fdfcf9;
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
	}

	.drawer-status-pill {
		font-size: 11px;
		font-weight: 800;
		padding: 2px 8px;
		border: 1px solid var(--academic-border);
		display: inline-block;
		margin-bottom: 6px;
	}

	.drawer-status-pill.applied { background: #dbeafe; color: #1e40af; }
	.drawer-status-pill.reviewing { background: #fef3c7; color: #92400e; }
	.drawer-status-pill.interview { background: #ede9fe; color: #6d28d9; }
	.drawer-status-pill.hired { background: #dcfce7; color: #166534; }
	.drawer-status-pill.rejected { background: #fee2e2; color: #991b1b; }

	.drawer-title-meta h2 {
		margin: 0;
		font-size: 20px;
		font-weight: 800;
		color: var(--academic-blue);
	}

	.drawer-job {
		margin: 4px 0 0 0;
		font-size: 13px;
		color: var(--academic-muted);
	}

	.btn-close {
		border: 1px solid var(--academic-border);
		background: #ffffff;
		font-size: 16px;
		width: 32px;
		height: 32px;
		cursor: pointer;
		font-weight: 700;
	}

	.drawer-content {
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 20px;
	}

	.proof-verification-box {
		background: var(--academic-cream);
		border: 2px solid var(--academic-border);
		padding: 16px;
	}

	.box-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 12px;
	}

	.box-head h3 {
		margin: 0;
		font-size: 14px;
		font-weight: 800;
		color: var(--academic-blue);
	}

	.btn-inspect-pow {
		font-size: 12px;
		font-weight: 700;
		color: var(--academic-blue);
		text-decoration: underline;
	}

	.proof-details-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 10px;
	}

	.detail-cell {
		display: flex;
		flex-direction: column;
		background: #ffffff;
		border: 1px solid var(--academic-khaki);
		padding: 8px 10px;
	}

	.detail-cell .lbl {
		font-size: 11px;
		color: var(--academic-muted);
		font-weight: 600;
	}

	.detail-cell .val {
		font-size: 13px;
		font-weight: 700;
		margin-top: 2px;
	}

	.detail-cell .score {
		color: var(--academic-green);
		font-size: 15px;
	}

	.detail-cell .hash {
		font-family: monospace;
		font-size: 11px;
		color: var(--academic-muted);
	}

	.profile-link {
		color: var(--academic-blue);
		text-decoration: none;
	}

	.pitch-box {
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 14px;
	}

	.pitch-box h4 {
		margin: 0 0 8px 0;
		font-size: 13px;
		font-weight: 700;
	}

	.pitch-text {
		font-size: 13px;
		line-height: 1.5;
		margin: 0;
		white-space: pre-line;
	}

	.recruiter-notes-box {
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 14px;
		display: flex;
		flex-direction: column;
		gap: 12px;
	}

	.recruiter-notes-box h4 {
		margin: 0;
		font-size: 13px;
		font-weight: 700;
	}

	.recruiter-notes-box textarea {
		width: 100%;
		border: 1px solid var(--academic-border);
		padding: 10px;
		font-size: 13px;
		font-family: inherit;
		box-sizing: border-box;
	}

	.interview-scheduling-row {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 10px;
	}

	.schedule-field {
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	.schedule-field label {
		font-size: 11px;
		font-weight: 700;
		color: var(--academic-blue);
	}

	.schedule-field input {
		padding: 6px 10px;
		font-size: 12px;
		border: 1px solid var(--academic-border);
	}

	.save-actions-row {
		display: flex;
		align-items: center;
		gap: 12px;
	}

	.btn-save {
		background: var(--academic-blue);
		color: #ffffff;
		border: 1px solid var(--academic-border);
	}

	.save-success-msg {
		font-size: 12px;
		font-weight: 700;
		color: var(--academic-green);
	}

	.pipeline-actions-box {
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 14px;
	}

	.pipeline-actions-box h4 {
		margin: 0 0 10px 0;
		font-size: 13px;
		font-weight: 700;
	}

	.pipeline-buttons {
		display: flex;
		gap: 6px;
		flex-wrap: wrap;
	}

	.btn-flow {
		flex: 1;
		min-width: 90px;
		padding: 8px 6px;
		font-size: 12px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		cursor: pointer;
	}

	.btn-flow.current {
		background: var(--academic-blue);
		color: #ffffff;
	}

	.btn-flow-hire.current {
		background: var(--academic-green);
		color: #ffffff;
	}

	.btn-flow-reject.current {
		background: var(--academic-brick);
		color: #ffffff;
	}
</style>
