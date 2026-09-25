<script lang="ts">
	import { onMount, onDestroy } from 'svelte';

	let { data } = $props<{
		data: {
			room: any;
		};
	}>();

	let room = $state(data.room);
	let sharedCode = $state(room?.shared_code || '');
	let chatMessages = $state<any[]>(room?.chat_messages || []);
	let milestones = $state<any[]>(room?.milestones_json || []);
	let currentStatus = $state(room?.status || 'open');

	let chatInput = $state('');
	let isSaving = $state(false);
	let isRunningTests = $state(false);
	let testResults = $state<any>(null);
	let saveFeedback = $state<string | null>(null);

	let pollInterval: any = null;

	async function refreshRoomData() {
		if (!room?.id) return;
		try {
			const res = await fetch(`/api/lobby/room/${room.id}`);
			const json = await res.json();
			if (json.success && json.room) {
				chatMessages = json.room.chat_messages || [];
				milestones = json.room.milestones_json || [];
				currentStatus = json.room.status || 'open';
			}
		} catch {}
	}

	onMount(() => {
		pollInterval = setInterval(refreshRoomData, 5000);
	});

	onDestroy(() => {
		if (pollInterval) clearInterval(pollInterval);
	});

	async function handleSaveCode() {
		if (!room?.id) return;
		isSaving = true;
		saveFeedback = null;
		try {
			const res = await fetch(`/api/lobby/room/${room.id}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'save_code',
					code: sharedCode
				})
			});
			const json = await res.json();
			if (json.success) {
				saveFeedback = '✅ Tersimpan!';
				setTimeout(() => (saveFeedback = null), 2000);
			}
		} catch {
			saveFeedback = '⚠️ Gagal simpan';
		} finally {
			isSaving = false;
		}
	}

	async function handleRunTests() {
		if (!room?.id) return;
		isRunningTests = true;
		testResults = null;
		try {
			const res = await fetch(`/api/lobby/room/${room.id}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'run_tests',
					code: sharedCode
				})
			});
			const json = await res.json();
			if (json.success) {
				testResults = json;
			}
		} catch (e: any) {
			testResults = {
				success: false,
				error: e.message
			};
		} finally {
			isRunningTests = false;
		}
	}

	async function handleSendChat() {
		if (!room?.id || !chatInput.trim()) return;
		const text = chatInput.trim();
		chatInput = '';
		try {
			const res = await fetch(`/api/lobby/room/${room.id}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'send_chat',
					text
				})
			});
			const json = await res.json();
			if (json.success && json.message) {
				chatMessages.push(json.message);
			}
		} catch {}
	}

	async function handleToggleMilestone(mid: string) {
		if (!room?.id) return;
		try {
			const res = await fetch(`/api/lobby/room/${room.id}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'toggle_milestone',
					milestoneId: mid
				})
			});
			const json = await res.json();
			if (json.success && json.milestones) {
				milestones = json.milestones;
			}
		} catch {}
	}

	async function handleStatusChange(status: string) {
		if (!room?.id) return;
		currentStatus = status;
		try {
			await fetch(`/api/lobby/room/${room.id}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'update_status',
					status
				})
			});
		} catch {}
	}
</script>

<svelte:head>
	<title>{room?.title || 'Pair Workspace'} — NextWork Pair Room</title>
</svelte:head>

<div class="pair-room-page">
	{#if !room}
		<div class="empty-room-state">
			<h2>Room Tidak Ditemukan</h2>
			<p>Ruang pair programming ini tidak ada atau telah diarsipkan.</p>
			<a href="/lobby" class="btn-primary">← Kembali ke Lobby</a>
		</div>
	{:else}
		<!-- Room Header -->
		<header class="room-header">
			<div class="header-left">
				<a href="/lobby" class="btn-back">← Lobby</a>
				<div class="room-meta">
					<h1 class="room-title">{room.title}</h1>
					<div class="room-tags">
						<span class="tag track-tag">{room.track_slug}</span>
						<span class="tag level-tag">{room.level}</span>
						<span class="status-pill status-{currentStatus}">
							● {currentStatus.toUpperCase()}
						</span>
					</div>
				</div>
			</div>

			<div class="header-right">
				<div class="participants-box">
					<div class="participant">
						<span class="role-badge">Host</span>
						<strong>{room.creator_name || room.creator_username || 'Host'}</strong>
					</div>
					<span class="collab-icon">🤝</span>
					<div class="participant">
						<span class="role-badge">Partner</span>
						<strong>{room.partner_name || room.partner_username || 'Menunggu partner...'}</strong>
					</div>
				</div>

				<div class="status-actions">
					<select value={currentStatus} onchange={(e) => handleStatusChange((e.target as HTMLSelectElement).value)}>
						<option value="open">Open (Mencari Partner)</option>
						<option value="paired">Paired (Sedang Coding)</option>
						<option value="completed">Completed (Selesai)</option>
					</select>
				</div>
			</div>
		</header>

		<!-- Workspace Layout -->
		<main class="workspace-main">
			<!-- Left Column: Code Editor & Milestones -->
			<section class="left-col">
				<div class="editor-panel">
					<div class="panel-bar">
						<div class="file-name">
							<span class="file-icon">📄</span> engine.ts (Cloudflare Workers Distributed Sync)
						</div>
						<div class="bar-actions">
							{#if saveFeedback}
								<span class="save-status">{saveFeedback}</span>
							{/if}
							<button class="btn-save" onclick={handleSaveCode} disabled={isSaving}>
								💾 Simpan
							</button>
							<button class="btn-run" onclick={handleRunTests} disabled={isRunningTests}>
								{isRunningTests ? '⏳ Running...' : '⚡ Run Edge Tests'}
							</button>
						</div>
					</div>

					<textarea class="code-editor" bind:value={sharedCode} spellcheck="false" rows="18"></textarea>
				</div>

				<!-- Milestones Checklist -->
				<div class="milestones-card">
					<div class="card-head">
						<h3>🎯 Shared Milestone Checklist</h3>
						<span class="progress-badge">
							{milestones.filter(m => m.done).length} / {milestones.length} Selesai
						</span>
					</div>

					<div class="milestones-list">
						{#each milestones as m}
							<label class="milestone-item" class:done={m.done}>
								<input type="checkbox" checked={m.done} onchange={() => handleToggleMilestone(m.id)} />
								<span>{m.label}</span>
							</label>
						{/each}
					</div>
				</div>
			</section>

			<!-- Right Column: Test Runner & Peer Chat -->
			<section class="right-col">
				<!-- Test Runner Output -->
				<div class="test-panel">
					<div class="panel-bar">
						<div class="file-name">🧪 Edge Automated Test Suite</div>
						{#if testResults}
							<span class="score-badge" class:passed={testResults.allPassed}>
								Skor: {testResults.score}/100
							</span>
						{/if}
					</div>

					<div class="test-body">
						{#if !testResults}
							<div class="test-idle">
								<p>Klik tombol <strong>"⚡ Run Edge Tests"</strong> untuk memvalidasi implementasi kontrak & concurrency code secara instan.</p>
							</div>
						{:else}
							<div class="test-results-list">
								{#each testResults.testCases || [] as t}
									<div class="test-case-row" class:pass={t.passed} class:fail={!t.passed}>
										<span class="test-icon">{t.passed ? '✅' : '❌'}</span>
										<div class="test-info">
											<div class="test-name">{t.name}</div>
											<div class="test-msg">{t.message}</div>
										</div>
									</div>
								{/each}
							</div>
						{/if}
					</div>
				</div>

				<!-- Live Peer Chat -->
				<div class="chat-panel">
					<div class="panel-bar">
						<div class="file-name">💬 Peer Activity & Chat Stream</div>
					</div>

					<div class="chat-stream">
						{#if chatMessages.length === 0}
							<div class="chat-empty">Belum ada obrolan. Sapa partner koding Anda di bawah ini!</div>
						{:else}
							{#each chatMessages as msg}
								<div class="chat-msg">
									<div class="msg-meta">
										<strong>{msg.senderName}</strong>
										<span class="msg-time">{new Date(msg.timestamp).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}</span>
									</div>
									<div class="msg-text">{msg.text}</div>
								</div>
							{/each}
						{/if}
					</div>

					<form class="chat-input-bar" onsubmit={(e) => { e.preventDefault(); handleSendChat(); }}>
						<input type="text" placeholder="Ketik pesan atau catatan pair debugging..." bind:value={chatInput} />
						<button type="submit" disabled={!chatInput.trim()}>Kirim</button>
					</form>
				</div>
			</section>
		</main>
	{/if}
</div>

<style>
	.pair-room-page {
		min-height: 100vh;
		background: #f8f6f1;
		color: #0f172a;
		font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif;
		display: flex;
		flex-direction: column;
	}

	.room-header {
		background: #ffffff;
		border-bottom: 2px solid #0f172a;
		padding: 12px 24px;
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

	.room-title {
		margin: 0 0 4px;
		font-size: 18px;
		font-weight: 800;
	}

	.room-tags {
		display: flex;
		align-items: center;
		gap: 8px;
	}

	.tag {
		font-size: 11px;
		font-weight: 700;
		padding: 2px 6px;
		border: 1px solid #0f172a;
	}

	.track-tag {
		background: #ded8cc;
	}

	.level-tag {
		background: #ffffff;
	}

	.status-pill {
		font-size: 11px;
		font-weight: 800;
		padding: 2px 8px;
		border: 1px solid #0f172a;
	}

	.status-open {
		background: #fef08a;
		color: #854d0e;
	}

	.status-paired {
		background: #dbeafe;
		color: #1e40af;
	}

	.status-completed {
		background: #dcfce7;
		color: #166534;
	}

	.header-right {
		display: flex;
		align-items: center;
		gap: 16px;
	}

	.participants-box {
		display: flex;
		align-items: center;
		gap: 10px;
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 6px 14px;
		font-size: 12px;
	}

	.participant {
		display: flex;
		flex-direction: column;
	}

	.role-badge {
		font-size: 9px;
		font-weight: 800;
		text-transform: uppercase;
		color: #64748b;
	}

	.status-actions select {
		padding: 6px 10px;
		border: 1px solid #0f172a;
		font-size: 12px;
		font-weight: 700;
		background: #ffffff;
	}

	/* Main Workspace */
	.workspace-main {
		display: grid;
		grid-template-columns: 1.15fr 0.85fr;
		gap: 20px;
		padding: 20px;
		flex: 1;
		max-width: 1440px;
		margin: 0 auto;
		width: 100%;
		box-sizing: border-box;
	}

	.left-col, .right-col {
		display: flex;
		flex-direction: column;
		gap: 20px;
	}

	.editor-panel, .test-panel, .chat-panel, .milestones-card {
		background: #ffffff;
		border: 1px solid #0f172a;
		display: flex;
		flex-direction: column;
	}

	.panel-bar {
		background: #ded8cc;
		border-bottom: 1px solid #0f172a;
		padding: 8px 14px;
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 12px;
		font-weight: 700;
	}

	.bar-actions {
		display: flex;
		align-items: center;
		gap: 8px;
	}

	.save-status {
		font-size: 11px;
		font-weight: 700;
		color: #2d7a4f;
	}

	.btn-save {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 4px 10px;
		font-size: 11px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-run {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 4px 12px;
		font-size: 11px;
		font-weight: 800;
		cursor: pointer;
	}

	.btn-run:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.code-editor {
		width: 100%;
		box-sizing: border-box;
		border: none;
		padding: 14px;
		font-family: 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace;
		font-size: 13px;
		line-height: 1.5;
		background: #fafaf9;
		color: #0f172a;
		resize: vertical;
		outline: none;
	}

	/* Milestones Card */
	.card-head {
		background: #f8f6f1;
		border-bottom: 1px solid #0f172a;
		padding: 10px 14px;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.card-head h3 {
		margin: 0;
		font-size: 13px;
		font-weight: 800;
	}

	.progress-badge {
		font-size: 11px;
		font-weight: 800;
		background: #0f172a;
		color: #ffffff;
		padding: 2px 6px;
	}

	.milestones-list {
		padding: 12px 14px;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.milestone-item {
		display: flex;
		align-items: center;
		gap: 10px;
		font-size: 13px;
		cursor: pointer;
	}

	.milestone-item.done span {
		text-decoration: line-through;
		color: #64748b;
	}

	/* Test Panel */
	.test-body {
		padding: 14px;
		min-height: 160px;
	}

	.test-idle {
		font-size: 13px;
		color: #64748b;
		padding: 20px;
		text-align: center;
	}

	.test-results-list {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.test-case-row {
		display: flex;
		align-items: flex-start;
		gap: 10px;
		padding: 8px 12px;
		border: 1px solid #0f172a;
		background: #f8f6f1;
		font-size: 12px;
	}

	.test-case-row.pass {
		background: #f0fdf4;
		border-color: #2d7a4f;
	}

	.test-case-row.fail {
		background: #fff1f2;
		border-color: #a63d40;
	}

	.test-name {
		font-weight: 800;
	}

	.test-msg {
		color: #475569;
		margin-top: 2px;
	}

	.score-badge {
		font-size: 11px;
		font-weight: 800;
		padding: 2px 8px;
		background: #a63d40;
		color: #ffffff;
	}

	.score-badge.passed {
		background: #2d7a4f;
	}

	/* Chat Panel */
	.chat-stream {
		height: 240px;
		overflow-y: auto;
		padding: 14px;
		display: flex;
		flex-direction: column;
		gap: 10px;
		background: #fafaf9;
	}

	.chat-empty {
		font-size: 12px;
		color: #94a3b8;
		text-align: center;
		margin-top: 80px;
	}

	.chat-msg {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 8px 10px;
		font-size: 12px;
	}

	.msg-meta {
		display: flex;
		justify-content: space-between;
		font-size: 11px;
		color: #64748b;
		margin-bottom: 4px;
	}

	.msg-text {
		color: #0f172a;
		word-break: break-word;
	}

	.chat-input-bar {
		display: flex;
		border-top: 1px solid #0f172a;
	}

	.chat-input-bar input {
		flex: 1;
		border: none;
		padding: 10px 14px;
		font-size: 12px;
		outline: none;
	}

	.chat-input-bar button {
		background: #0f172a;
		color: #ffffff;
		border: none;
		padding: 0 16px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	.chat-input-bar button:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	.empty-room-state {
		text-align: center;
		padding: 80px 20px;
	}

	.btn-primary {
		display: inline-block;
		background: #0f172a;
		color: #ffffff;
		text-decoration: none;
		padding: 10px 18px;
		font-weight: 700;
		font-size: 13px;
		margin-top: 16px;
	}

	@media (max-width: 900px) {
		.workspace-main {
			grid-template-columns: 1fr;
		}
		.room-header {
			flex-direction: column;
			align-items: flex-start;
		}
	}
</style>
