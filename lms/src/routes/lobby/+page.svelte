<script lang="ts">
	let { data } = $props<{ data: { rooms: any[] } }>();

	let filterTrack = $state('all');
	let searchQuery = $state('');
	let rooms = $state(data?.rooms || []);

	let filteredRooms = $derived(
		rooms.filter((r: any) => {
			if (filterTrack !== 'all' && r.track_slug !== filterTrack) return false;
			if (searchQuery.trim()) {
				const q = searchQuery.toLowerCase();
				const matchTitle = r.title?.toLowerCase().includes(q);
				const matchDesc = r.description?.toLowerCase().includes(q);
				const matchCreator = (r.creator_name || r.creator_username || '').toLowerCase().includes(q);
				if (!matchTitle && !matchDesc && !matchCreator) return false;
			}
			return true;
		})
	);

	// Modal State: Create Room
	let showCreateModal = $state(false);
	let newTitle = $state('');
	let newDesc = $state('');
	let newTrack = $state('claude-ai-second-brain');
	let newLevel = $state('Intermediate');
	let newMeetingLink = $state('');
	let creating = $state(false);
	let createError = $state('');

	// Joining state
	let joiningId = $state<string | null>(null);
	let joinMsg = $state('');
	let joinError = $state('');

	async function handleJoinRoom(room: any) {
		joiningId = room.id;
		joinMsg = '';
		joinError = '';

		try {
			const res = await fetch(`/api/lobby/${room.id}/join`, {
				method: 'POST'
			});
			const json = await res.json().catch(() => ({}));

			if (!res.ok || !json.success) {
				joinError = json.error || 'Gagal bergabung ke room.';
			} else {
				joinMsg = json.message || 'Berhasil bergabung!';
				room.status = 'paired';
				if (json.meetingLink) {
					setTimeout(() => {
						window.location.href = json.meetingLink;
					}, 1200);
				}
			}
		} catch (err: any) {
			joinError = err.message || 'Kendala jaringan saat bergabung.';
		} finally {
			joiningId = null;
		}
	}

	async function handleCreateRoom() {
		if (!newTitle.trim() || !newDesc.trim()) {
			createError = 'Judul dan rincian target belajar wajib diisi.';
			return;
		}

		creating = true;
		createError = '';

		try {
			const res = await fetch('/api/lobby', {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json'
				},
				body: JSON.stringify({
					title: newTitle.trim(),
					description: newDesc.trim(),
					trackSlug: newTrack,
					level: newLevel,
					meetingLink: newMeetingLink.trim() || undefined
				})
			});
			const json = await res.json().catch(() => ({}));

			if (!res.ok || !json.success) {
				createError = json.error || 'Gagal mempublikasikan room.';
			} else {
				// Refresh list
				const refRes = await fetch('/api/lobby');
				const refJson = await refRes.json();
				if (refJson.success) {
					rooms = refJson.data || [];
				}
				showCreateModal = false;
				newTitle = '';
				newDesc = '';
			}
		} catch (err: any) {
			createError = err.message || 'Kendala jaringan.';
		} finally {
			creating = false;
		}
	}
</script>

<svelte:head>
	<title>Pair Programming Lobby & Study Buddy — NextWork LMS</title>
	<meta name="description" content="Temukan partner pair programming untuk menuntaskan milestone arsitektur sistem terdistribusi & AI co-pilot bersama." />
</svelte:head>

<div class="lobby-page-root">
	<header class="lobby-hero">
		<div class="lh-top">
			<span class="lh-tag">🤝 PEER COLLABORATION & STUDY SESSIONS</span>
			<span class="lh-status">ACTIVE LOBBY</span>
		</div>
		<div class="lh-content-row">
			<div>
				<h1 class="lh-title">Engineering Team & Pair Programming Lobby</h1>
				<p class="lh-desc">
					Tackle milestone sulit lebih cepat bersama rekan builder. Buat atau masuki room pair programming untuk bedah code, debriefing oral defense, atau live whiteboard architecture design.
				</p>
			</div>
			<div class="lh-cta">
				<button type="button" class="btn-create-room" onclick={() => (showCreateModal = true)}>
					➕ Buat Room Pair
				</button>
			</div>
		</div>

		<!-- Filter Bar -->
		<div class="lobby-filter-bar">
			<input
				type="text"
				bind:value={searchQuery}
				placeholder="Cari topik diskusi atau nama builder..."
				class="search-input"
			/>
			<div class="tracks-chips">
				{#each [
					{ id: 'all', label: 'Semua Track' },
					{ id: 'claude-ai-second-brain', label: '🧠 Claude Second Brain' },
					{ id: 'distributed-database-engine', label: '💾 Distributed DB' },
					{ id: 'general-edge', label: '🌐 Edge Systems' }
				] as t}
					<button
						type="button"
						class="filter-chip"
						class:active={filterTrack === t.id}
						onclick={() => (filterTrack = t.id)}
					>
						{t.label}
					</button>
				{/each}
			</div>
		</div>
	</header>

	{#if joinMsg}
		<div class="alert-banner success">
			✓ {joinMsg} Mengalihkan ke ruang kerja bersama...
		</div>
	{/if}
	{#if joinError}
		<div class="alert-banner error">
			⚠️ {joinError}
		</div>
	{/if}

	<!-- Rooms Grid -->
	<main class="rooms-container">
		<div class="rc-header">
			<span class="rc-count"><strong>{filteredRooms.length}</strong> Room Terbuka</span>
			<span class="rc-hint">💡 Kolaborasi otomatis mengaktifkan fitur live whiteboard interaktif</span>
		</div>

		{#if filteredRooms.length === 0}
			<div class="empty-lobby">
				<p class="el-text">Belum ada room pair programming untuk kriteria ini.</p>
				<button type="button" class="btn-create-sub" onclick={() => (showCreateModal = true)}>
					Mulai Sesi Pertama
				</button>
			</div>
		{:else}
			<div class="rooms-grid">
				{#each filteredRooms as room}
					<article class="room-card">
						<div class="rm-header">
							<div class="rm-tags">
								<span class="track-tag">{room.track_slug}</span>
								<span class="level-tag">{room.level}</span>
							</div>
							<span class="status-pill {room.status}">
								{room.status === 'open' ? '🟢 Terbuka' : '🔵 Sedang Paired'}
							</span>
						</div>

						<h3 class="rm-title">{room.title}</h3>
						<p class="rm-desc">{room.description}</p>

						<div class="rm-footer">
							<div class="creator-info">
								<div class="avatar-circle">
									{room.creator_avatar ? '' : (room.creator_name || room.creator_username || 'U')[0].toUpperCase()}
								</div>
								<div class="creator-meta">
									<span class="c-name">{room.creator_name || room.creator_username || 'Builder'}</span>
									<span class="c-xp">⚡ {room.creator_xp || 0} XP</span>
								</div>
							</div>

							<div class="rm-actions">
								{#if room.status === 'open'}
									<button
										type="button"
										class="btn-join-room"
										onclick={() => handleJoinRoom(room)}
										disabled={joiningId === room.id}
									>
										{joiningId === room.id ? 'Bergabung...' : '🤝 Join Sesi'}
									</button>
								{:else}
									<a href={room.meeting_link || '/whiteboard'} class="btn-enter-room">
										🚀 Buka Room ({room.partner_name || 'Partner'})
									</a>
								{/if}
							</div>
						</div>
					</article>
				{/each}
			</div>
		{/if}
	</main>

	<!-- Create Room Modal -->
	{#if showCreateModal}
		<div class="modal-backdrop" onclick={() => (showCreateModal = false)}>
			<div class="modal-card" onclick={(e) => e.stopPropagation()}>
				<div class="mc-header">
					<div>
						<span class="mc-sub">PEER COLLABORATION DISPATCH</span>
						<h3 class="mc-title">Buat Room Pair Programming</h3>
					</div>
					<button type="button" class="btn-close" onclick={() => (showCreateModal = false)}>✕</button>
				</div>

				<div class="mc-body">
					{#if createError}
						<div class="error-box">⚠️ {createError}</div>
					{/if}

					<div class="form-group">
						<label for="room-title" class="form-label">Judul Milestone / Fokus Belajar:</label>
						<input
							id="room-title"
							type="text"
							bind:value={newTitle}
							placeholder="Contoh: Implementasi Raft Consensus State Machine"
							class="text-input"
						/>
					</div>

					<div class="form-group">
						<label for="room-desc" class="form-label">Rincian Agenda / Target Diskusi:</label>
						<textarea
							id="room-desc"
							bind:value={newDesc}
							rows="3"
							placeholder="Tuliskan kendala teknis atau milestone yang ingin diselesaikan..."
							class="text-input"
						></textarea>
					</div>

					<div class="form-row-2">
						<div class="form-group">
							<label for="room-track" class="form-label">Pilih Track:</label>
							<select id="room-track" bind:value={newTrack} class="select-input">
								<option value="claude-ai-second-brain">Claude AI Second Brain</option>
								<option value="distributed-database-engine">Distributed Database Engine</option>
								<option value="general-edge">General Edge Engineering</option>
							</select>
						</div>

						<div class="form-group">
							<label for="room-level" class="form-label">Tingkat Kesulitan:</label>
							<select id="room-level" bind:value={newLevel} class="select-input">
								<option value="Beginner">Beginner</option>
								<option value="Intermediate">Intermediate</option>
								<option value="Advanced">Advanced</option>
							</select>
						</div>
					</div>

					<div class="form-group">
						<label for="room-link" class="form-label">Link Ruang Kolaborasi (Opsional):</label>
						<input
							id="room-link"
							type="text"
							bind:value={newMeetingLink}
							placeholder="Default: /whiteboard?room=..."
							class="text-input"
						/>
					</div>

					<div class="mc-actions">
						<button type="button" class="btn-cancel" onclick={() => (showCreateModal = false)}>
							Batal
						</button>
						<button type="button" class="btn-publish" onclick={handleCreateRoom} disabled={creating}>
							{creating ? 'Mempublikasikan...' : '🚀 Publikasikan ke Lobby'}
						</button>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.lobby-page-root {
		max-width: 1050px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem 1.5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #0f172a;
	}

	.lobby-hero {
		background: #f8f6f1;
		border: 2px solid #0f172a;
		padding: 2rem;
		margin-bottom: 2rem;
	}

	.lh-top {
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

	.lh-content-row {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1.5rem;
		flex-wrap: wrap;
	}

	.lh-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		font-weight: 800;
		margin: 0 0 0.5rem 0;
	}

	.lh-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0 0 1.25rem 0;
		line-height: 1.5;
		max-width: 720px;
	}

	.btn-create-room {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.65rem 1.25rem;
		cursor: pointer;
		white-space: nowrap;
	}

	.btn-create-room:hover {
		background: #0f172a;
	}

	.lobby-filter-bar {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		border-top: 1px solid #cbd5e1;
		padding-top: 1.25rem;
	}

	.search-input {
		width: 100%;
		padding: 0.65rem 0.85rem;
		border: 1.5px solid #0f172a;
		background: #ffffff;
		font-size: 0.875rem;
		box-sizing: border-box;
	}

	.tracks-chips {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.filter-chip {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.3rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
	}

	.filter-chip.active {
		background: #1e3a5f;
		color: #ffffff;
	}

	.alert-banner {
		padding: 0.75rem 1rem;
		font-size: 0.8125rem;
		margin-bottom: 1.5rem;
		border: 1px solid transparent;
	}

	.alert-banner.success {
		background: #ecfdf5;
		color: #065f46;
		border-color: #059669;
	}

	.alert-banner.error {
		background: #fef2f2;
		color: #b91c1c;
		border-color: #f87171;
	}

	.rc-header {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.75rem;
		color: #64748b;
		margin-bottom: 1rem;
		padding-bottom: 0.4rem;
		border-bottom: 1px solid #e2e8f0;
	}

	.rooms-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(320px, 1fr));
		gap: 1.25rem;
	}

	.room-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.rm-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.rm-tags {
		display: flex;
		gap: 0.4rem;
	}

	.track-tag {
		font-family: monospace;
		font-size: 0.6875rem;
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 0.15rem 0.45rem;
		font-weight: 700;
	}

	.level-tag {
		font-family: monospace;
		font-size: 0.6875rem;
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
		padding: 0.15rem 0.45rem;
	}

	.status-pill {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.15rem 0.45rem;
		border: 1px solid #0f172a;
	}

	.status-pill.open {
		background: #ecfdf5;
		color: #065f46;
	}

	.status-pill.paired {
		background: #eff6ff;
		color: #1e40af;
	}

	.rm-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 800;
		margin: 0;
		color: #0f172a;
	}

	.rm-desc {
		font-size: 0.875rem;
		color: #334155;
		line-height: 1.45;
		margin: 0;
		flex: 1;
	}

	.rm-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 1px dashed #cbd5e1;
		padding-top: 0.85rem;
		margin-top: 0.5rem;
	}

	.creator-info {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.avatar-circle {
		width: 32px;
		height: 32px;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.875rem;
		font-weight: 800;
		border: 1px solid #0f172a;
	}

	.creator-meta {
		display: flex;
		flex-direction: column;
	}

	.c-name {
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
	}

	.c-xp {
		font-family: monospace;
		font-size: 0.6875rem;
		color: #64748b;
	}

	.btn-join-room {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.45rem 0.95rem;
		cursor: pointer;
	}

	.btn-join-room:hover:not(:disabled) {
		background: #0f172a;
	}

	.btn-enter-room {
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1.5px solid #1e3a5f;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.45rem 0.85rem;
		text-decoration: none;
	}

	.empty-lobby {
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 3rem 2rem;
		text-align: center;
	}

	.btn-create-sub {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.45rem 0.95rem;
		font-size: 0.8125rem;
		cursor: pointer;
		margin-top: 0.5rem;
	}

	/* Modal */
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
		max-width: 580px;
		width: 100%;
		display: flex;
		flex-direction: column;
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
		margin: 0.25rem 0 0 0;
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

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.form-row-2 {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	.form-label {
		font-family: monospace;
		font-size: 0.75rem;
		font-weight: 700;
		color: #334155;
	}

	.text-input,
	.select-input {
		width: 100%;
		border: 1.5px solid #0f172a;
		padding: 0.65rem 0.85rem;
		font-family: inherit;
		font-size: 0.8125rem;
		box-sizing: border-box;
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

	.btn-publish {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		padding: 0.5rem 1.25rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.error-box {
		background: #fef2f2;
		border: 1px solid #f87171;
		color: #b91c1c;
		padding: 0.75rem 1rem;
		font-size: 0.8125rem;
	}
</style>
