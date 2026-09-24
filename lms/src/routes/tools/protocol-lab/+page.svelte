<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface Asset {
		id: string;
		name: string;
		sizeKb: number;
		h1Duration: number;
		h2Duration: number;
		h3Duration: number;
		color: string;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let activeView = $state<'protocols' | 'streaming'>('protocols');
	let networkProfile = $state<'fiber' | '4g' | 'satellite'>('4g');
	let packetLossEnabled = $state(false);
	let isSimulating = $state(false);
	let progress = $state(0);

	const ASSETS: Asset[] = [
		{ id: 'a1', name: 'index.html', sizeKb: 15, h1Duration: 80, h2Duration: 45, h3Duration: 25, color: '#e06c75' },
		{ id: 'a2', name: 'theme.css', sizeKb: 45, h1Duration: 120, h2Duration: 60, h3Duration: 35, color: '#61afef' },
		{ id: 'a3', name: 'bundle.js', sizeKb: 180, h1Duration: 280, h2Duration: 110, h3Duration: 70, color: '#e5c07b' },
		{ id: 'a4', name: 'hero.webp', sizeKb: 350, h1Duration: 450, h2Duration: 190, h3Duration: 120, color: '#98c379' },
		{ id: 'a5', name: 'inter.woff2', sizeKb: 90, h1Duration: 210, h2Duration: 95, h3Duration: 55, color: '#c678dd' },
		{ id: 'a6', name: 'analytics.js', sizeKb: 30, h1Duration: 160, h2Duration: 50, h3Duration: 30, color: '#56b6c2' },
	];

	// Latency multiplier based on network profile
	let rttMultiplier = $derived.by(() => {
		if (networkProfile === 'fiber') return 0.5;
		if (networkProfile === '4g') return 1.0;
		return 3.2; // Satellite high latency
	});

	// Calculated total times
	let h1Total = $derived.by(() => {
		// HTTP/1.1 max 6 parallel sockets, HoL blocking
		const maxTime = Math.max(...ASSETS.map((a) => a.h1Duration));
		const lossPenalty = packetLossEnabled ? 350 : 0;
		return Math.round((maxTime * 1.5 + lossPenalty) * rttMultiplier);
	});

	let h2Total = $derived.by(() => {
		// HTTP/2 single TCP, multiplexed, but TCP HoL blocking when packet lost
		const maxTime = Math.max(...ASSETS.map((a) => a.h2Duration));
		const lossPenalty = packetLossEnabled ? 520 : 0; // TCP stall waits for retransmit
		return Math.round((maxTime + lossPenalty) * rttMultiplier);
	});

	let h3Total = $derived.by(() => {
		// HTTP/3 QUIC UDP, zero HoL blocking across streams
		const maxTime = Math.max(...ASSETS.map((a) => a.h3Duration));
		const lossPenalty = packetLossEnabled ? 45 : 0; // only lost stream affected, others finish!
		return Math.round((maxTime + lossPenalty) * rttMultiplier);
	});

	function runSimulation() {
		if (isSimulating) return;
		isSimulating = true;
		progress = 0;

		const interval = setInterval(() => {
			progress += 5;
			if (progress >= 100) {
				clearInterval(interval);
				isSimulating = false;
				toast.success('Simulasi pemuatan protokol selesai!');
			}
		}, 60);
	}

	// SSE & WebSocket states
	let sseMessages = $state<string[]>([
		'id: 1\nevent: ticker\ndata: {"symbol":"BTC/USDT", "price":67420.50, "time":"10:30:01"}',
		'id: 2\nevent: ticker\ndata: {"symbol":"ETH/USDT", "price":3510.20, "time":"10:30:02"}',
	]);
	let wsFrames = $state<string[]>([
		'CLIENT → [FRAME: TEXT, FIN=1, MASK=1, PAYLOAD="SUBSCRIBE:depth@100ms"]',
		'SERVER ← [FRAME: TEXT, FIN=1, MASK=0, PAYLOAD="ACK_SUB:depth"]',
		'SERVER ← [FRAME: BINARY, FIN=1, MASK=0, BYTES=64]',
	]);
</script>

<svelte:head>
	<title>HTTP/1.1 vs HTTP/2 vs HTTP/3 QUIC Protocol Lab | NextWork</title>
</svelte:head>

<div class="protocol-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🌐 HIGH-PERFORMANCE NETWORKING</div>
	</div>

	<header class="header">
		<div class="header-pre">TRANSPORT LAYER & MULTIPLEXING EXPERIMENT</div>
		<h1 class="page-title">HTTP/1.1 vs HTTP/2 vs HTTP/3 QUIC Protocol Lab</h1>
		<p class="page-subtitle">
			Uji komparasi latensi pemuatan 6 aset, pelajari fenomena <strong>Head-of-Line (HoL) Blocking</strong> pada TCP vs <strong>QUIC UDP</strong>, dan bandingkan <strong>WebSocket</strong> vs <strong>SSE</strong>.
		</p>
	</header>

	<!-- Mode Switcher -->
	<div class="tabs-bar">
		<button
			type="button"
			class="tab-btn"
			class:active={activeView === 'protocols'}
			onclick={() => (activeView = 'protocols')}
		>
			🚀 Protocol Performance Shootout (H1 vs H2 vs H3)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeView === 'streaming'}
			onclick={() => (activeView = 'streaming')}
		>
			📡 Streaming Deep Dive: WebSocket vs SSE
		</button>
	</div>

	{#if activeView === 'protocols'}
		<!-- Controls Bar -->
		<div class="controls-bar">
			<div class="ctrl-grp">
				<span class="ctrl-lbl">Kondisi Jaringan:</span>
				<button
					type="button"
					class="btn-pill"
					class:active={networkProfile === 'fiber'}
					onclick={() => (networkProfile = 'fiber')}
				>
					⚡ Fiber (5ms)
				</button>
				<button
					type="button"
					class="btn-pill"
					class:active={networkProfile === '4g'}
					onclick={() => (networkProfile = '4g')}
				>
					📱 4G Mobile (45ms)
				</button>
				<button
					type="button"
					class="btn-pill"
					class:active={networkProfile === 'satellite'}
					onclick={() => (networkProfile = 'satellite')}
				>
					🛰️ Satellite Starlink (250ms)
				</button>
			</div>

			<div class="ctrl-grp">
				<label class="toggle-lbl">
					<input type="checkbox" bind:checked={packetLossEnabled} />
					<span>⚠️ Injeksi 10% Packet Loss (TCP Stall Test)</span>
				</label>
			</div>

			<button type="button" class="btn-run" onclick={runSimulation} disabled={isSimulating}>
				{isSimulating ? `Mensimulasikan (${progress}%)...` : 'Jalankan Benchmark →'}
			</button>
		</div>

		{#if packetLossEnabled}
			<div class="loss-alert">
				<strong>💥 Packet Loss Aktif:</strong> Pada HTTP/2, jika 1 segmen TCP hilang, kernel OS memblokir seluruh multiplexed stream sampai paket di-retransmit (TCP HoL Blocking). Pada HTTP/3 QUIC, stream berjalan independen di atas UDP!
			</div>
		{/if}

		<!-- Protocol Shootout Cards -->
		<div class="protocols-grid">
			<!-- HTTP/1.1 -->
			<div class="proto-card">
				<div class="proto-head">
					<span class="proto-badge h1">HTTP/1.1</span>
					<span class="proto-time mono">{h1Total} ms</span>
				</div>
				<p class="proto-desc">
					Maksimal 6 TCP connection pool per domain. Terkena <strong>Head-of-Line Blocking</strong> di level aplikasi HTTP.
				</p>
				<div class="streams-list">
					{#each ASSETS as asset}
						{@const pct = isSimulating ? Math.min(100, (progress / (asset.h1Duration * rttMultiplier)) * 100) : 100}
						<div class="stream-row">
							<span class="asset-name mono">{asset.name}</span>
							<div class="track">
								<div class="bar bar-h1" style="width: {pct}%"></div>
							</div>
						</div>
					{/each}
				</div>
			</div>

			<!-- HTTP/2 -->
			<div class="proto-card" class:highlighted={!packetLossEnabled}>
				<div class="proto-head">
					<span class="proto-badge h2">HTTP/2</span>
					<span class="proto-time mono">{h2Total} ms</span>
				</div>
				<p class="proto-desc">
					Single TCP socket, Binary Framing & Multiplexing paralel. Rentan terhadap <strong>TCP Packet Loss Stall</strong>.
				</p>
				<div class="streams-list">
					{#each ASSETS as asset}
						{@const pct = isSimulating ? Math.min(100, (progress / (asset.h2Duration * rttMultiplier)) * 100) : 100}
						<div class="stream-row">
							<span class="asset-name mono">{asset.name}</span>
							<div class="track">
								<div class="bar bar-h2" style="width: {pct}%"></div>
							</div>
						</div>
					{/each}
				</div>
			</div>

			<!-- HTTP/3 QUIC -->
			<div class="proto-card winner">
				<div class="proto-head">
					<span class="proto-badge h3">HTTP/3 (QUIC)</span>
					<span class="proto-time mono champion">{h3Total} ms</span>
				</div>
				<p class="proto-desc">
					Transport UDP dengan QUIC crypto native. <strong>Zero HoL Blocking</strong> antar stream independen.
				</p>
				<div class="streams-list">
					{#each ASSETS as asset}
						{@const pct = isSimulating ? Math.min(100, (progress / (asset.h3Duration * rttMultiplier)) * 100) : 100}
						<div class="stream-row">
							<span class="asset-name mono">{asset.name}</span>
							<div class="track">
								<div class="bar bar-h3" style="width: {pct}%"></div>
							</div>
						</div>
					{/each}
				</div>
			</div>
		</div>

		<!-- Protocol Specs Comparison Table -->
		<div class="specs-card">
			<h3 class="specs-title">📊 Architectural Comparison Matrix</h3>
			<table class="specs-table">
				<thead>
					<tr>
						<th>Karakteristik Arsitektur</th>
						<th>HTTP/1.1</th>
						<th>HTTP/2</th>
						<th>HTTP/3 (QUIC)</th>
					</tr>
				</thead>
				<tbody>
					<tr>
						<td><strong>Transport Layer</strong></td>
						<td>TCP</td>
						<td>TCP</td>
						<td><span class="badge-win">UDP (QUIC)</span></td>
					</tr>
					<tr>
						<td><strong>Multiplexing Streams</strong></td>
						<td>❌ No (Serial / Max 6 conns)</td>
						<td>✅ Yes (Binary Framing)</td>
						<td>✅ Yes (Native QUIC Streams)</td>
					</tr>
					<tr>
						<td><strong>Head-of-Line Blocking</strong></td>
						<td>⚠️ HTTP Application level</td>
						<td>⚠️ TCP Transport level</td>
						<td><span class="badge-win">🛡️ None (Independent)</span></td>
					</tr>
					<tr>
						<td><strong>Connection Handshake</strong></td>
						<td>2-3 RTT (TCP + TLS 1.2/1.3)</td>
						<td>2-3 RTT</td>
						<td><span class="badge-win">⚡ 0-RTT / 1-RTT (Merged TLS)</span></td>
					</tr>
					<tr>
						<td><strong>Connection Migration (WiFi → 4G)</strong></td>
						<td>❌ Putus (Socket reset)</td>
						<td>❌ Putus (Socket reset)</td>
						<td><span class="badge-win">✅ Seamless (Connection ID)</span></td>
					</tr>
				</tbody>
			</table>
		</div>
	{:else}
		<!-- Streaming Deep Dive: WebSocket vs Server-Sent Events -->
		<div class="streaming-grid">
			<!-- SSE Card -->
			<div class="stream-deep-card">
				<div class="stream-card-head">
					<h3 class="st-title">📡 Server-Sent Events (SSE)</h3>
					<span class="st-tag">Unidirectional (Server → Client)</span>
				</div>
				<p class="st-desc">
					Berjalan di atas HTTP standar (`text/event-stream`). Memiliki fitur bawaan auto-reconnect, ID event tracking, dan sangat efisien untuk feed harga, live AI streaming completion, dan notifikasi.
				</p>
				<div class="terminal-box mono">
					{#each sseMessages as msg}
						<div class="term-line">{msg}</div>
					{/each}
				</div>
			</div>

			<!-- WebSocket Card -->
			<div class="stream-deep-card">
				<div class="stream-card-head">
					<h3 class="st-title">🔌 WebSocket (RFC 6455)</h3>
					<span class="st-tag ws">Full-Duplex (Bidirectional)</span>
				</div>
				<p class="st-desc">
					Dimulai dari HTTP Upgrade (`101 Switching Protocols`), lalu menjadi socket TCP persisten murni dua arah dengan binary/text framing. Ideal untuk multiplayer game, audio calling, dan chat real-time.
				</p>
				<div class="terminal-box mono ws">
					{#each wsFrames as frame}
						<div class="term-line">{frame}</div>
					{/each}
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.protocol-page {
		max-width: 1240px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.top-nav {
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

	.tabs-bar {
		display: flex;
		gap: 0.5rem;
		border-bottom: 2px solid #ded8cc;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		font-size: 0.85rem;
		font-weight: 700;
		padding: 0.6rem 1.25rem;
		border: none;
		background: transparent;
		color: #718096;
		cursor: pointer;
		position: relative;
		bottom: -2px;
	}

	.tab-btn.active {
		color: #1e3a5f;
		border-bottom: 3px solid #1e3a5f;
	}

	.controls-bar {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 1rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem 1.25rem;
		margin-bottom: 1.25rem;
	}

	.ctrl-grp {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.ctrl-lbl {
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-pill {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		cursor: pointer;
		color: #1e3a5f;
	}

	.btn-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.toggle-lbl {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #a63d40;
		cursor: pointer;
	}

	.btn-run {
		margin-left: auto;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.5rem 1.25rem;
		font-weight: 700;
		font-size: 0.85rem;
		cursor: pointer;
	}

	.btn-run:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.loss-alert {
		background: #fffbeb;
		border: 1px solid #fde68a;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		font-size: 0.8rem;
		color: #92400e;
		margin-bottom: 1.5rem;
	}

	.protocols-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1.25rem;
		margin-bottom: 2rem;
	}

	@media (max-width: 900px) {
		.protocols-grid {
			grid-template-columns: 1fr;
		}
	}

	.proto-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.proto-card.winner {
		border: 2px solid #2d7a4f;
		background: #fbfdfc;
	}

	.proto-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.proto-badge {
		font-size: 0.75rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		font-family: monospace;
	}

	.proto-badge.h1 { background: #fee2e2; color: #a63d40; }
	.proto-badge.h2 { background: #e0f2fe; color: #0284c7; }
	.proto-badge.h3 { background: #e6f4ea; color: #2d7a4f; }

	.proto-time {
		font-size: 1.1rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.proto-time.champion {
		color: #2d7a4f;
	}

	.proto-desc {
		font-size: 0.75rem;
		color: #718096;
		margin: 0 0 1rem;
		line-height: 1.4;
	}

	.streams-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.stream-row {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.asset-name {
		font-size: 0.68rem;
		color: #4a5568;
	}

	.track {
		height: 8px;
		background: #f8f6f1;
		border-radius: 4px;
		overflow: hidden;
	}

	.bar {
		height: 100%;
		border-radius: 4px;
		transition: width 0.15s ease-out;
	}

	.bar-h1 { background: #e06c75; }
	.bar-h2 { background: #61afef; }
	.bar-h3 { background: #98c379; }

	.specs-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.specs-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.specs-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.specs-table th {
		text-align: left;
		padding: 0.6rem;
		color: #718096;
		border-bottom: 2px solid #ded8cc;
	}

	.specs-table td {
		padding: 0.65rem 0.6rem;
		border-bottom: 1px solid #f0eee6;
	}

	.badge-win {
		color: #2d7a4f;
		font-weight: 700;
	}

	.streaming-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.streaming-grid {
			grid-template-columns: 1fr;
		}
	}

	.stream-deep-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.stream-card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.st-title { font-size: 0.95rem; font-weight: 700; color: #1e3a5f; margin: 0; }
	.st-tag { font-size: 0.68rem; font-weight: 700; background: #e6f4ea; color: #2d7a4f; padding: 0.15rem 0.4rem; border-radius: 4px; }
	.st-tag.ws { background: #e0f2fe; color: #0284c7; }
	.st-desc { font-size: 0.78rem; color: #4a5568; line-height: 1.4; margin: 0 0 1rem; }

	.terminal-box {
		background: #1e1e1e;
		color: #98c379;
		padding: 0.75rem;
		border-radius: 6px;
		font-size: 0.72rem;
		line-height: 1.5;
		white-space: pre-wrap;
	}

	.terminal-box.ws {
		color: #61afef;
	}

	.mono { font-family: monospace; }
</style>
