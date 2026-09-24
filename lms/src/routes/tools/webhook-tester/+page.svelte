<script lang="ts">
	import { onMount, onDestroy } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface WebhookEvent {
		id: string;
		bin_id: string;
		method: string;
		headers: Record<string, string>;
		query_params: Record<string, string>;
		body: string;
		ip_address: string;
		created_at: string;
	}

	let binId = $state('');
	let events = $state<WebhookEvent[]>([]);
	let selectedEvent = $state<WebhookEvent | null>(null);
	let isLoading = $state(false);
	let isAutoRefresh = $state(true);
	let activeDetailTab = $state<'body' | 'headers' | 'query'>('body');
	let pollInterval: any = null;

	let origin = $state('https://rpl-ai-curriculum.couple-romance.workers.dev');

	let webhookUrl = $derived(binId ? `${origin}/api/webhooks/bin/${binId}` : '');

	let sampleCurl = $derived(
		`curl -X POST "${webhookUrl}" \\
  -H "Content-Type: application/json" \\
  -H "X-Custom-Event: user.registered" \\
  -d '{"event":"user.registered","userId":"u_99182","timestamp":${Date.now()}}'`
	);

	function generateBinId() {
		return `bin_${Math.random().toString(36).slice(2, 10)}`;
	}

	async function fetchEvents(silent = false) {
		if (!binId) return;
		if (!silent) isLoading = true;
		try {
			const res = await fetch(`/api/webhooks/bin/${binId}/events`);
			if (res.ok) {
				const json = await res.json();
				if (json.success) {
					events = json.events || [];
					if (events.length > 0 && !selectedEvent) {
						selectedEvent = events[0];
					} else if (selectedEvent) {
						// refresh selected
						const stillExists = events.find((e) => e.id === selectedEvent!.id);
						if (stillExists) selectedEvent = stillExists;
					}
				}
			}
		} catch (e) {
			// silent fail on poll
		} finally {
			if (!silent) isLoading = false;
		}
	}

	async function clearEvents() {
		if (!binId) return;
		try {
			const res = await fetch(`/api/webhooks/bin/${binId}/events`, { method: 'DELETE' });
			if (res.ok) {
				events = [];
				selectedEvent = null;
				addToast('Semua event webhook berhasil dibersihkan.', 'success');
			}
		} catch (e) {
			addToast('Gagal membersihkan event.', 'error');
		}
	}

	function resetBin() {
		const newId = generateBinId();
		binId = newId;
		localStorage.setItem('nw_webhook_bin', newId);
		events = [];
		selectedEvent = null;
		fetchEvents();
		addToast(`Bin baru dibuat: ${newId}`, 'info');
	}

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}

	let replayCurl = $derived.by(() => {
		if (!selectedEvent) return '';
		let hStr = '';
		Object.entries(selectedEvent.headers).forEach(([k, v]) => {
			if (!k.startsWith('cf-') && !k.startsWith('x-forwarded')) {
				hStr += ` \\\n  -H "${k}: ${v}"`;
			}
		});
		let bodyArg = selectedEvent.body ? ` \\\n  -d '${selectedEvent.body}'` : '';
		return `curl -X ${selectedEvent.method} "${origin}/api/webhooks/bin/${binId}"${hStr}${bodyArg}`;
	});

	let formattedBody = $derived.by(() => {
		if (!selectedEvent || !selectedEvent.body) return '(Empty Body)';
		try {
			const parsed = JSON.parse(selectedEvent.body);
			return JSON.stringify(parsed, null, 2);
		} catch (e) {
			return selectedEvent.body;
		}
	});

	onMount(() => {
		if (typeof window !== 'undefined') {
			origin = window.location.origin;
			const params = new URLSearchParams(window.location.search);
			const urlBin = params.get('bin');
			const savedBin = localStorage.getItem('nw_webhook_bin');
			binId = urlBin || savedBin || generateBinId();
			localStorage.setItem('nw_webhook_bin', binId);
			fetchEvents();

			pollInterval = setInterval(() => {
				if (isAutoRefresh) {
					fetchEvents(true);
				}
			}, 3000);
		}
	});

	onDestroy(() => {
		if (pollInterval) clearInterval(pollInterval);
	});
</script>

<svelte:head>
	<title>Webhook & Event-Driven Sandbox | NextWork Tools</title>
</svelte:head>

<div class="webhook-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ EVENT-DRIVEN SANDBOX</div>
	</div>

	<header class="header">
		<div class="header-pre">REAL-TIME HTTP & EVENT INSPECTOR</div>
		<h1 class="page-title">Webhook Sandbox</h1>
		<p class="page-subtitle">
			Generate endpoint webhook sementara untuk menguji payload HTTP (Stripe, GitHub, AWS EventBridge, Midtrans). Tangkap header, raw body, dan generate curl replay secara instan.
		</p>
	</header>

	<!-- Webhook Endpoint Configuration Banner -->
	<div class="endpoint-card">
		<div class="endpoint-top">
			<span class="ep-label">URL WEBHOOK ANDA (READY TO RECEIVE):</span>
			<div class="bin-actions">
				<button type="button" class="btn-subtle" onclick={resetBin}>
					🔄 Generate Bin Baru
				</button>
			</div>
		</div>

		<div class="url-copy-row">
			<input type="text" readonly value={webhookUrl} class="url-input" />
			<button
				type="button"
				class="btn-copy"
				onclick={() => copyText(webhookUrl, 'URL Webhook')}
			>
				📋 Salin URL
			</button>
		</div>

		<div class="curl-sample-box">
			<div class="curl-header">
				<span>Uji Cepat via Terminal (cURL Sample):</span>
				<button
					type="button"
					class="btn-copy-small"
					onclick={() => copyText(sampleCurl, 'Perintah cURL')}
				>
					Salin cURL
				</button>
			</div>
			<pre class="curl-code"><code>{sampleCurl}</code></pre>
		</div>
	</div>

	<!-- Controls & Toolbar -->
	<div class="toolbar">
		<div class="toolbar-left">
			<span class="events-count">
				Total Permintaan Ditangkap: <strong>{events.length}</strong>
			</span>
			<label class="auto-refresh-toggle">
				<input type="checkbox" bind:checked={isAutoRefresh} />
				<span class="toggle-text">Auto Refresh (3s)</span>
			</label>
		</div>

		<div class="toolbar-right">
			<button
				type="button"
				class="btn-tool"
				disabled={isLoading}
				onclick={() => fetchEvents()}
			>
				{isLoading ? '⏳' : '🔄'} Refresh Manual
			</button>
			<button
				type="button"
				class="btn-tool danger"
				disabled={events.length === 0}
				onclick={clearEvents}
			>
				🗑️ Bersihkan Semua
			</button>
		</div>
	</div>

	<!-- Split Screen: Events List & Event Detail Inspector -->
	<div class="split-view">
		<!-- Left: Event Requests List -->
		<div class="events-list-pane">
			{#if events.length === 0}
				<div class="empty-events">
					<div class="pulsing-radar">📡</div>
					<h3>Menunggu Request Masuk...</h3>
					<p>Kirimkan HTTP POST/GET ke URL di atas untuk melihat payload secara real-time.</p>
				</div>
			{:else}
				<div class="events-list">
					{#each events as ev}
						<button
							type="button"
							class="event-item"
							class:selected={selectedEvent?.id === ev.id}
							onclick={() => (selectedEvent = ev)}
						>
							<div class="ev-top">
								<span class="method-tag method-{ev.method.toLowerCase()}">{ev.method}</span>
								<span class="ev-time">{ev.created_at.slice(11, 19)}</span>
							</div>
							<div class="ev-body-preview">
								{ev.body ? ev.body.slice(0, 75) : '(No body)'}
							</div>
							<div class="ev-meta">
								<span>IP: {ev.ip_address}</span>
							</div>
						</button>
					{/each}
				</div>
			{/if}
		</div>

		<!-- Right: Detail Inspector -->
		<div class="detail-inspector-pane">
			{#if !selectedEvent}
				<div class="no-selection">
					<p>Pilih request di sebelah kiri untuk menginspeksi payload dan header.</p>
				</div>
			{:else}
				<div class="inspector-card">
					<div class="inspector-header">
						<div class="insp-title-row">
							<span class="method-tag method-{selectedEvent.method.toLowerCase()}">
								{selectedEvent.method}
							</span>
							<span class="insp-id">{selectedEvent.id}</span>
							<span class="insp-ts">{selectedEvent.created_at}</span>
						</div>
						<button
							type="button"
							class="btn-replay"
							onclick={() => copyText(replayCurl, 'cURL Replay')}
						>
							🔁 Salin cURL Replay
						</button>
					</div>

					<!-- Inspector Tabs -->
					<div class="inspector-tabs">
						<button
							class="tab-btn"
							class:active={activeDetailTab === 'body'}
							onclick={() => (activeDetailTab = 'body')}
						>
							Payload Body
						</button>
						<button
							class="tab-btn"
							class:active={activeDetailTab === 'headers'}
							onclick={() => (activeDetailTab = 'headers')}
						>
							Headers ({Object.keys(selectedEvent.headers).length})
						</button>
						<button
							class="tab-btn"
							class:active={activeDetailTab === 'query'}
							onclick={() => (activeDetailTab = 'query')}
						>
							Query Params ({Object.keys(selectedEvent.query_params).length})
						</button>
					</div>

					<!-- Tab Content -->
					<div class="inspector-content">
						{#if activeDetailTab === 'body'}
							<pre class="body-pre"><code>{formattedBody}</code></pre>
						{:else if activeDetailTab === 'headers'}
							<div class="kv-table-wrap">
								<table class="kv-table">
									<thead>
										<tr>
											<th>Header Name</th>
											<th>Header Value</th>
										</tr>
									</thead>
									<tbody>
										{#each Object.entries(selectedEvent.headers) as [key, val]}
											<tr>
												<td class="kv-key">{key}</td>
												<td class="kv-val">{val}</td>
											</tr>
										{/each}
									</tbody>
								</table>
							</div>
						{:else}
							<div class="kv-table-wrap">
								{#if Object.keys(selectedEvent.query_params).length === 0}
									<p class="empty-hint">Tidak ada query parameter pada request ini.</p>
								{:else}
									<table class="kv-table">
										<thead>
											<tr>
												<th>Param Name</th>
												<th>Param Value</th>
											</tr>
										</thead>
										<tbody>
											{#each Object.entries(selectedEvent.query_params) as [key, val]}
												<tr>
													<td class="kv-key">{key}</td>
													<td class="kv-val">{val}</td>
												</tr>
											{/each}
										</tbody>
									</table>
								{/if}
							</div>
						{/if}
					</div>
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.webhook-page {
		max-width: 1200px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.85rem;
	}

	.btn-back {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.brand-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 1.5rem;
	}

	.header-pre {
		font-size: 0.72rem;
		font-weight: 700;
		color: #b8860b;
		letter-spacing: 1px;
		text-transform: uppercase;
		margin-bottom: 0.35rem;
	}

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		font-weight: 700;
	}

	.page-subtitle {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	/* Endpoint Card */
	.endpoint-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}

	.endpoint-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.ep-label {
		font-size: 0.75rem;
		font-weight: 800;
		color: #2d7a4f;
		letter-spacing: 0.5px;
	}

	.btn-subtle {
		background: none;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		border-radius: 4px;
		cursor: pointer;
	}

	.url-copy-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.url-input {
		flex: 1;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		font-family: monospace;
		font-size: 0.88rem;
		color: #1a202c;
	}

	.btn-copy {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.85rem;
		font-weight: 600;
		cursor: pointer;
	}

	.curl-sample-box {
		background: #0f172a;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.curl-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.75rem;
		color: #94a3b8;
		margin-bottom: 0.4rem;
	}

	.btn-copy-small {
		background: #1e293b;
		border: 1px solid #334155;
		color: #f8fafc;
		border-radius: 3px;
		font-size: 0.7rem;
		padding: 0.15rem 0.45rem;
		cursor: pointer;
	}

	.curl-code {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
		color: #38bdf8;
		white-space: pre-wrap;
	}

	/* Toolbar */
	.toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.65rem 1rem;
		border-radius: 6px;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.toolbar-left, .toolbar-right {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.events-count {
		font-size: 0.82rem;
		color: #4a5568;
	}

	.auto-refresh-toggle {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-size: 0.78rem;
		color: #2d7a4f;
		cursor: pointer;
	}

	.btn-tool {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-tool.danger {
		color: #a63d40;
	}

	/* Split View */
	.split-view {
		display: grid;
		grid-template-columns: 360px 1fr;
		gap: 1.25rem;
		min-height: 480px;
	}

	@media (max-width: 900px) {
		.split-view {
			grid-template-columns: 1fr;
		}
	}

	.events-list-pane {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow-y: auto;
		max-height: 600px;
	}

	.empty-events {
		padding: 4rem 1.5rem;
		text-align: center;
		color: #718096;
	}

	.pulsing-radar {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.events-list {
		display: flex;
		flex-direction: column;
	}

	.event-item {
		text-align: left;
		background: none;
		border: none;
		border-bottom: 1px solid #f1eee7;
		padding: 0.85rem 1rem;
		cursor: pointer;
		transition: background 0.1s;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.event-item:hover {
		background: #faf9f6;
	}

	.event-item.selected {
		background: #e9f0f8;
		border-left: 3px solid #1e3a5f;
	}

	.ev-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.method-tag {
		font-size: 0.7rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.method-post { background: #dcfce7; color: #166534; }
	.method-get { background: #e0f2fe; color: #075985; }
	.method-put { background: #fef9c3; color: #854d0e; }
	.method-delete { background: #fee2e2; color: #991b1b; }

	.ev-time {
		font-size: 0.72rem;
		color: #718096;
		font-family: monospace;
	}

	.ev-body-preview {
		font-size: 0.78rem;
		color: #4a5568;
		font-family: monospace;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.ev-meta {
		font-size: 0.7rem;
		color: #a0aec0;
	}

	/* Detail Inspector */
	.detail-inspector-pane {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
		display: flex;
		flex-direction: column;
	}

	.no-selection {
		padding: 5rem 2rem;
		text-align: center;
		color: #718096;
	}

	.inspector-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.85rem 1.25rem;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
	}

	.insp-title-row {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.insp-id {
		font-size: 0.78rem;
		font-family: monospace;
		color: #4a5568;
	}

	.insp-ts {
		font-size: 0.72rem;
		color: #718096;
	}

	.btn-replay {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.7rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.inspector-tabs {
		display: flex;
		background: #faf9f6;
		border-bottom: 1px solid #ded8cc;
	}

	.tab-btn {
		background: none;
		border: none;
		border-bottom: 2px solid transparent;
		padding: 0.6rem 1.25rem;
		font-size: 0.82rem;
		font-weight: 600;
		color: #718096;
		cursor: pointer;
	}

	.tab-btn.active {
		color: #1e3a5f;
		border-bottom-color: #1e3a5f;
		background: #ffffff;
	}

	.inspector-content {
		padding: 1.25rem;
		flex: 1;
		overflow-y: auto;
	}

	.body-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		line-height: 1.5;
		background: #0f172a;
		color: #38bdf8;
		padding: 1rem;
		border-radius: 6px;
		overflow-x: auto;
		max-height: 400px;
	}

	.kv-table-wrap {
		overflow-x: auto;
	}

	.kv-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.kv-table th {
		text-align: left;
		padding: 0.5rem 0.75rem;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		color: #4a5568;
		font-weight: 700;
	}

	.kv-table td {
		padding: 0.5rem 0.75rem;
		border-bottom: 1px solid #f1eee7;
	}

	.kv-key {
		font-family: monospace;
		font-weight: 600;
		color: #1e3a5f;
		width: 35%;
	}

	.kv-val {
		font-family: monospace;
		color: #2d3748;
		word-break: break-all;
	}

	.empty-hint {
		color: #718096;
		text-align: center;
		padding: 2rem;
		font-size: 0.85rem;
	}
</style>
