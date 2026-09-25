<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'calculator' | 'cluster-pubsub' | 'zombie-reaper';
	let activeTab = $state<ActiveTab>('calculator');

	// ==========================================
	// TAB 1: C10K / C1M CALCULATOR
	// ==========================================
	let concurrentConnections = $state(50000); // 50k default
	type RuntimeType = 'NODE_JS' | 'GO_GOROUTINE' | 'RUST_EPOLL';
	let selectedRuntime = $state<RuntimeType>('GO_GOROUTINE');

	type BufferTuning = 'DEFAULT_LINUX' | 'LOW_LATENCY_TUNED' | 'HEAVY_BUFFER';
	let bufferTuning = $state<BufferTuning>('LOW_LATENCY_TUNED');

	// Math derivations
	let bufferSizeKb = $derived(
		bufferTuning === 'DEFAULT_LINUX' ? 16 : bufferTuning === 'LOW_LATENCY_TUNED' ? 4 : 64
	);

	let runtimeOverheadKb = $derived(
		selectedRuntime === 'NODE_JS' ? 12 : selectedRuntime === 'GO_GOROUTINE' ? 2.5 : 0.8
	);

	let totalRamGb = $derived(
		((concurrentConnections * (bufferSizeKb + runtimeOverheadKb)) / (1024 * 1024)).toFixed(2)
	);

	let requiredUlimit = $derived(Math.ceil(concurrentConnections * 1.15));

	// ==========================================
	// TAB 2: MULTI-NODE REDIS PUB/SUB
	// ==========================================
	interface GatewayNode {
		id: string;
		name: string;
		activeClients: number;
		receivedMessages: string[];
	}

	let nodes = $state<GatewayNode[]>([
		{ id: 'node-sg-1', name: 'Gateway A (Singapore)', activeClients: 35000, receivedMessages: [] },
		{ id: 'node-sg-2', name: 'Gateway B (Singapore)', activeClients: 42000, receivedMessages: [] },
		{ id: 'node-tokyo', name: 'Gateway C (Tokyo)', activeClients: 23000, receivedMessages: [] },
	]);

	let chatInput = $state('Halo teman-teman! Scaled with Redis Pub/Sub');
	let publishingNode = $state('node-sg-1');

	function broadcastMessage() {
		if (!chatInput.trim()) return;
		const msg = `[${publishingNode}] ${chatInput} (t=${new Date().toLocaleTimeString()})`;
		// Broadcast through Redis Pub/Sub adapter to all nodes
		nodes.forEach((n) => {
			n.receivedMessages = [msg, ...n.receivedMessages.slice(0, 4)];
		});
		addToast(`Pesan di-publish ke Redis Pub/Sub channel 'chat:all' -> Didistribusikan ke 3 gateway!`, 'success');
	}

	// ==========================================
	// TAB 3: ZOMBIE REAPER & HEARTBEAT
	// ==========================================
	interface SocketConnection {
		id: string;
		ip: string;
		lastPongSecondsAgo: number;
		status: 'ALIVE' | 'ZOMBIE_PENDING' | 'REAPED';
	}

	let sockets = $state<SocketConnection[]>([
		{ id: 'sock_101', ip: '192.168.1.12', lastPongSecondsAgo: 5, status: 'ALIVE' },
		{ id: 'sock_102', ip: '10.0.4.88', lastPongSecondsAgo: 18, status: 'ALIVE' },
		{ id: 'sock_103', ip: '172.16.2.99', lastPongSecondsAgo: 55, status: 'ZOMBIE_PENDING' },
		{ id: 'sock_104', ip: '114.122.9.1', lastPongSecondsAgo: 82, status: 'ZOMBIE_PENDING' },
	]);

	let pingIntervalSec = $state(30);
	let pongTimeoutSec = $state(15);

	function runReaperSweep() {
		let reapedCount = 0;
		sockets.forEach((s) => {
			if (s.lastPongSecondsAgo > pingIntervalSec + pongTimeoutSec && s.status !== 'REAPED') {
				s.status = 'REAPED';
				reapedCount++;
			}
		});
		if (reapedCount > 0) {
			addToast(`Reaper Sweep: ${reapedCount} half-open zombie socket dibersihkan (FD & kernel RAM direclaim)!`, 'success');
		} else {
			addToast('Semua koneksi aktif merespons heartbeat ping/pong.', 'info');
		}
	}

	function simulateMobileDrop() {
		const target = sockets.find((s) => s.status === 'ALIVE');
		if (target) {
			target.lastPongSecondsAgo = 60;
			target.status = 'ZOMBIE_PENDING';
			addToast(`Koneksi ${target.id} kehilangan sinyal 4G (Half-Open TCP connection tanpa FIN packet)!`, 'warning');
		}
	}
</script>

<svelte:head>
	<title>Real-Time C10K/C1M Socket & Pub/Sub Scaler | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ C10K / C1M · KERNEL BUFFER · REDIS PUB/SUB · HEARTBEAT</div>
	</div>

	<header class="header">
		<div class="header-pre">HIGH CONCURRENCY WEBSOCKET · EPOLL EVENT LOOP · MEMORY OPTIMIZATION</div>
		<h1 class="page-title">Real-Time C10K/C1M Socket Scaler</h1>
		<p class="page-subtitle">
			Arsitektur skalabilitas 10.000 hingga 1.000.000 koneksi WebSocket konkuren: tuning TCP buffer kernel Linux, eliminasi batas <code>ulimit -n</code>, multi-node sync via <strong>Redis Pub/Sub</strong>, dan pembersihan half-open socket via <strong>Zombie Reaper</strong>.
		</p>
	</header>

	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'calculator'}
			onclick={() => activeTab = 'calculator'}
		>
			📊 1. Memory & OS Footprint (C10K/C1M)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'cluster-pubsub'}
			onclick={() => activeTab = 'cluster-pubsub'}
		>
			🌐 2. Multi-Node Cluster (Redis Pub/Sub)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'zombie-reaper'}
			onclick={() => activeTab = 'zombie-reaper'}
		>
			💀 3. Half-Open Zombie Socket Reaper
		</button>
	</div>

	<!-- TAB 1: C10K CALCULATOR -->
	{#if activeTab === 'calculator'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🧮 Hardware & Kernel Capacity Planner</h3>
					<span class="badge-accent">LINUX TCP_RMEM & TCP_WMEM</span>
				</div>
				<p class="card-desc">
					Tantangan utama C10K dan C1M bukan CPU, melainkan <strong>RAM exhaustion</strong> dan <strong>File Descriptors limit</strong>. Setiap koneksi TCP mengalokasikan receive/send buffer di kernel space dan state object di userspace runtime.
				</p>

				<div class="calc-grid">
					<!-- Left controls -->
					<div class="ctrl-col">
						<label class="lbl">
							Target Concurrent Sockets: <strong>{concurrentConnections.toLocaleString('id-ID')} connections</strong>
						</label>
						<input
							type="range"
							min="5000"
							max="1000000"
							step="5000"
							class="slider"
							bind:value={concurrentConnections}
						/>
						<div class="slider-ticks mono">
							<span>5k</span>
							<span>100k</span>
							<span>500k</span>
							<span>1M</span>
						</div>

						<label class="lbl" style="margin-top: 1rem;">Runtime & Concurrency Model:</label>
						<div class="btn-group">
							<button
								type="button"
								class="btn-choice"
								class:choice-active={selectedRuntime === 'GO_GOROUTINE'}
								onclick={() => selectedRuntime = 'GO_GOROUTINE'}
							>
								Go (2.5 KB goroutine)
							</button>
							<button
								type="button"
								class="btn-choice"
								class:choice-active={selectedRuntime === 'RUST_EPOLL'}
								onclick={() => selectedRuntime = 'RUST_EPOLL'}
							>
								Rust / Epoll (0.8 KB)
							</button>
							<button
								type="button"
								class="btn-choice"
								class:choice-active={selectedRuntime === 'NODE_JS'}
								onclick={() => selectedRuntime = 'NODE_JS'}
							>
								Node.js / V8 (12 KB)
							</button>
						</div>

						<label class="lbl" style="margin-top: 1rem;">TCP Kernel Buffer Tuning (rmem/wmem):</label>
						<div class="btn-group">
							<button
								type="button"
								class="btn-choice"
								class:choice-active={bufferTuning === 'LOW_LATENCY_TUNED'}
								onclick={() => bufferTuning = 'LOW_LATENCY_TUNED'}
							>
								Tuned Minimal (4 KB)
							</button>
							<button
								type="button"
								class="btn-choice"
								class:choice-active={bufferTuning === 'DEFAULT_LINUX'}
								onclick={() => bufferTuning = 'DEFAULT_LINUX'}
							>
								Default Linux (16 KB)
							</button>
							<button
								type="button"
								class="btn-choice"
								class:choice-active={bufferTuning === 'HEAVY_BUFFER'}
								onclick={() => bufferTuning = 'HEAVY_BUFFER'}
							>
								Heavy High-Bandwidth (64 KB)
							</button>
						</div>
					</div>

					<!-- Right results -->
					<div class="res-col">
						<div class="res-card">
							<span class="res-lbl mono">ESTIMATED RAM USAGE:</span>
							<div class="res-val mono">{totalRamGb} GB</div>
							<p class="res-p">
								Tiap socket mengonsumsi <strong>{bufferSizeKb + runtimeOverheadKb} KB</strong> (Buffer Kernel: {bufferSizeKb} KB + Userspace: {runtimeOverheadKb} KB).
							</p>
						</div>

						<div class="res-card">
							<span class="res-lbl mono">MINIMUM OS FILE DESCRIPTORS (ulimit -n):</span>
							<div class="res-val mono">{requiredUlimit.toLocaleString('id-ID')} FDs</div>
							<p class="res-p">
								Linux default <code>ulimit -n</code> adalah 1024. Wajib dinaikkan di <code>/etc/security/limits.conf</code> agar tidak terkena <em>"Too many open files"</em>.
							</p>
						</div>

						<div class="sysctl-box mono">
							# Linux Kernel /etc/sysctl.conf tuning:<br />
							fs.file-max = 2097152<br />
							net.ipv4.tcp_rmem = 2048 4096 8192<br />
							net.ipv4.tcp_wmem = 2048 4096 8192<br />
							net.core.somaxconn = 65535
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: MULTI-NODE REDIS PUB/SUB -->
	{#if activeTab === 'cluster-pubsub'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🌐 Multi-Instance Broadcast via Redis Pub/Sub Adapter</h3>
					<span class="badge-accent">STATELESS GATEWAY CLUSTER</span>
				</div>
				<p class="card-desc">
					Satu instance server mustahil menampung 1M user sendirian. Klien dibagi ke beberapa gateway. Saat user di Gateway A mengirim pesan, gateway me-relay ke <strong>Redis Pub/Sub</strong> agar semua gateway lain dapat meneruskan ke koneksi lokalnya.
				</p>

				<div class="pubsub-controls">
					<div class="input-row">
						<label class="lbl">Kirim dari Node:</label>
						<select class="select-box mono" bind:value={publishingNode}>
							{#each nodes as n}
								<option value={n.id}>{n.name}</option>
							{/each}
						</select>

						<input type="text" class="input-text" bind:value={chatInput} placeholder="Ketik pesan broadcast..." />
						<button type="button" class="btn-send" onclick={broadcastMessage}>🚀 Publish Message</button>
					</div>
				</div>

				<!-- Visual Gateway Nodes Grid -->
				<div class="cluster-grid">
					{#each nodes as node}
						<div class="node-card" class:node-pub={publishingNode === node.id}>
							<div class="node-head">
								<span class="node-name">{node.name}</span>
								<span class="node-clients mono">{node.activeClients.toLocaleString('id-ID')} Sockets</span>
							</div>

							<div class="node-feed mono">
								<div class="feed-title">Local WebSocket Feed:</div>
								{#if node.receivedMessages.length === 0}
									<div class="empty-feed">Menunggu broadcast...</div>
								{:else}
									{#each node.receivedMessages as m}
										<div class="feed-item">{m}</div>
									{/each}
								{/if}
							</div>
						</div>
					{/each}
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 3: ZOMBIE REAPER -->
	{#if activeTab === 'zombie-reaper'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">💀 Half-Open TCP Socket & Zombie Reaper</h3>
					<span class="badge-accent">PING/PONG PROTOCOL</span>
				</div>
				<p class="card-desc">
					Klien mobile sering kehilangan sinyal mendadak (masuk terowongan/pesawat). TCP stack server tidak tahu klien sudah mati (tanpa paket TCP FIN/RST) dan tetap menahan RAM & File Descriptor selamanya. <strong>Zombie Reaper</strong> mendeteksi ketiadaan Pong dan memutus socket secara paksa.
				</p>

				<div class="action-btn-row">
					<button type="button" class="btn-tool btn-warn" onclick={simulateMobileDrop}>
						📡 Simulasikan Klien Mobile Putus Mendadak
					</button>
					<button type="button" class="btn-tool btn-green" onclick={runReaperSweep}>
						🧹 Jalankan Reaper Sweep
					</button>
				</div>

				<div class="socket-table-wrap">
					<table class="data-table mono">
						<thead>
							<tr>
								<th>Socket ID</th>
								<th>IP Address</th>
								<th>Last Pong Received</th>
								<th>Status</th>
							</tr>
						</thead>
						<tbody>
							{#each sockets as s}
								<tr>
									<td>{s.id}</td>
									<td>{s.ip}</td>
									<td>{s.lastPongSecondsAgo} detik yang lalu</td>
									<td>
										<span class="stat-pill" class:stat-alive={s.status === 'ALIVE'} class:stat-pending={s.status === 'ZOMBIE_PENDING'} class:stat-reaped={s.status === 'REAPED'}>
											{s.status}
										</span>
									</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.lab-page {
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

	.tabs-nav {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.85rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.card-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.card-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1.25rem;
	}

	.badge-accent {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	/* TAB 1 */
	.calc-grid {
		display: grid;
		grid-template-columns: 1.2fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 800px) {
		.calc-grid { grid-template-columns: 1fr; }
	}

	.ctrl-col {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.slider {
		width: 100%;
		cursor: pointer;
	}

	.slider-ticks {
		display: flex;
		justify-content: space-between;
		font-size: 0.68rem;
		color: #718096;
	}

	.btn-group {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.btn-choice {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.choice-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.res-col {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.res-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.res-lbl { font-size: 0.68rem; font-weight: 800; color: #1e3a5f; }
	.res-val { font-size: 1.5rem; font-weight: 800; color: #2d7a4f; margin: 0.3rem 0; }
	.res-p { font-size: 0.78rem; color: #4a5568; margin: 0; line-height: 1.4; }

	.sysctl-box {
		background: #1e293b;
		color: #38bdf8;
		padding: 0.75rem;
		border-radius: 6px;
		font-size: 0.72rem;
		line-height: 1.45;
	}

	/* TAB 2 */
	.pubsub-controls {
		margin-bottom: 1.25rem;
	}

	.input-row {
		display: flex;
		gap: 0.5rem;
		align-items: center;
		flex-wrap: wrap;
	}

	.select-box {
		padding: 0.45rem 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #f8f6f1;
		font-size: 0.8rem;
	}

	.input-text {
		flex: 1;
		min-width: 250px;
		padding: 0.45rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #ffffff;
		font-size: 0.82rem;
	}

	.btn-send {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.5rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.cluster-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
	}

	.node-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.node-pub { border-color: #1e3a5f; box-shadow: 0 0 0 2px #1e3a5f22; }

	.node-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.node-name { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; }
	.node-clients { font-size: 0.72rem; font-weight: 700; color: #2d7a4f; }

	.node-feed {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem;
		border-radius: 4px;
		font-size: 0.72rem;
		min-height: 120px;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.feed-title { font-size: 0.65rem; color: #94a3b8; font-weight: 700; }
	.empty-feed { color: #64748b; font-style: italic; }
	.feed-item { border-left: 2px solid #38bdf8; padding-left: 0.35rem; }

	/* TAB 3 */
	.action-btn-row {
		display: flex;
		gap: 0.6rem;
		margin-bottom: 1.25rem;
	}

	.btn-tool {
		border: none;
		border-radius: 4px;
		padding: 0.5rem 1rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-warn { background: #d97706; }
	.btn-green { background: #2d7a4f; }

	.socket-table-wrap {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow-x: auto;
	}

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.data-table th, .data-table td {
		padding: 0.6rem 0.85rem;
		border-bottom: 1px solid #ded8cc;
		text-align: left;
	}

	.data-table th { background: #f8f6f1; color: #1e3a5f; }

	.stat-pill {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
	}

	.stat-alive { background: #dcfce7; color: #166534; }
	.stat-pending { background: #fee2e2; color: #991b1b; }
	.stat-reaped { background: #e2e8f0; color: #64748b; text-decoration: line-through; }

	.lbl { font-size: 0.72rem; font-weight: 700; color: #718096; display: block; }
	.mono { font-family: monospace; }
</style>
