<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let cpuCores = $state(4);
	let diskCount = $state(1); // 1 NVMe SSD
	let maxPoolSize = $state(10);
	let incomingThreads = $state(30);
	let queryDurationMs = $state(120);
	let timeoutMs = $state(500); // Acquisition timeout in ms for fast visual demo
	let isSimulating = $state(false);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// HikariCP official sizing recommendation
	let recommendedPoolSize = $derived((cpuCores * 2) + diskCount);

	interface ConnectionSlot {
		id: number;
		status: 'idle' | 'active' | 'leaked';
		currentThreadId: number | null;
		busyUntil: number;
	}

	let slots = $state<ConnectionSlot[]>([]);

	// Initialize slots
	$effect(() => {
		const newSlots: ConnectionSlot[] = [];
		for (let i = 1; i <= maxPoolSize; i++) {
			newSlots.push({
				id: i,
				status: 'idle',
				currentThreadId: null,
				busyUntil: 0,
			});
		}
		slots = newSlots;
	});

	let activeConnectionsCount = $derived(slots.filter((s) => s.status !== 'idle').length);
	let waitingQueue = $state<number[]>([]);
	let completedQueries = $state(0);
	let timedOutQueries = $state(0);
	let maxLatencyObserved = $state(0);

	function runSimulation(simulateLeak: boolean = false) {
		if (isSimulating) return;
		isSimulating = true;
		waitingQueue = [];
		completedQueries = 0;
		timedOutQueries = 0;
		maxLatencyObserved = 0;

		// Reset non-leaked slots
		slots = slots.map((s) => ({
			...s,
			status: s.status === 'leaked' ? 'leaked' : 'idle',
			currentThreadId: null,
			busyUntil: 0,
		}));

		// Spawn incoming threads
		const threads = Array.from({ length: incomingThreads }, (_, i) => i + 1);
		toast.info(`Memulai simulasi: ${incomingThreads} worker threads meminta koneksi pool.`);

		threads.forEach((threadId) => {
			const waitStart = Date.now();

			// Try to acquire slot immediately
			const availableSlot = slots.find((s) => s.status === 'idle');
			if (availableSlot) {
				availableSlot.status = 'active';
				availableSlot.currentThreadId = threadId;

				setTimeout(() => {
					if (simulateLeak && threadId === 1) {
						availableSlot.status = 'leaked';
						toast.warning('Leak terdeteksi! Koneksi slot-1 tidak ditutup dalam try-with-resources.');
					} else {
						availableSlot.status = 'idle';
						availableSlot.currentThreadId = null;
					}
					completedQueries++;
					processNextQueueItem();
				}, queryDurationMs);
			} else {
				// Queue wait
				waitingQueue.push(threadId);

				setTimeout(() => {
					// Check if still waiting
					const idx = waitingQueue.indexOf(threadId);
					if (idx !== -1) {
						waitingQueue.splice(idx, 1);
						timedOutQueries++;
						toast.error(`Thread #${threadId} ConnectionTimeoutException!`);
					}
				}, timeoutMs);
			}
		});

		setTimeout(() => {
			isSimulating = false;
		}, queryDurationMs * 4);
	}

	function processNextQueueItem() {
		if (waitingQueue.length === 0) return;
		const nextThread = waitingQueue.shift();
		if (!nextThread) return;

		const availableSlot = slots.find((s) => s.status === 'idle');
		if (availableSlot) {
			availableSlot.status = 'active';
			availableSlot.currentThreadId = nextThread;

			setTimeout(() => {
				availableSlot.status = 'idle';
				availableSlot.currentThreadId = null;
				completedQueries++;
				processNextQueueItem();
			}, queryDurationMs);
		}
	}

	function resetPool() {
		slots = slots.map((s) => ({ ...s, status: 'idle', currentThreadId: null, busyUntil: 0 }));
		waitingQueue = [];
		completedQueries = 0;
		timedOutQueries = 0;
		isSimulating = false;
		toast.info('Connection pool di-reset.');
	}
</script>

<svelte:head>
	<title>Database Connection Pool & Saturation Simulator | NextWork</title>
</svelte:head>

<div class="db-pool-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">💾 HIGH-THROUGHPUT DATABASE PERSISTENCE</div>
	</div>

	<header class="header">
		<div class="header-pre">HIKARICP & PGBOUNCER SATURATION DYNAMICS</div>
		<h1 class="page-title">Database Connection Pool & Saturation Simulator</h1>
		<p class="page-subtitle">
			Kalkulasi ukuran optimal connection pool berbasis <strong>HikariCP Core Formula</strong>, amati perilaku thread waiting queue, dan deteksi bahaya <em>Connection Leak</em> & <em>Timeout Exception</em>.
		</p>
	</header>

	<!-- Main Grid: Pool Sizing & Live Visual Pool Grid -->
	<div class="main-grid">
		<!-- Left: Pool Sizing Formula -->
		<div class="config-card">
			<h3 class="card-title">📐 HikariCP Pool Sizing Formula</h3>

			<div class="formula-box">
				<div class="formula-title">FORMULA: ((CPU Cores * 2) + Effective Spindles)</div>
				<p class="formula-desc">
					Menambah connection pool hingga ratusan pada PostgreSQL / MySQL justru <em>menurunkan throughput</em> karena context-switching CPU dan disk spindle contention. Ukuran pool kecil yang stabil jauh lebih cepat!
				</p>
			</div>

			<div class="inputs-grp">
				<div class="input-row">
					<label for="cpu-cores">Server CPU Cores: <strong>{cpuCores} Cores</strong></label>
					<input id="cpu-cores" type="range" min="2" max="64" step="2" bind:value={cpuCores} />
				</div>

				<div class="input-row">
					<label for="max-pool">Max Pool Size: <strong>{maxPoolSize} Connections</strong></label>
					<input id="max-pool" type="range" min="5" max="30" bind:value={maxPoolSize} />
				</div>

				<div class="recom-banner">
					<span>Rekomendasi Pool Size:</span>
					<strong class="recom-val mono">{recommendedPoolSize} Connections</strong>
				</div>

				<div class="input-row">
					<label for="threads-cnt">Incoming Worker Threads: <strong>{incomingThreads} Threads</strong></label>
					<input id="threads-cnt" type="range" min="10" max="60" bind:value={incomingThreads} />
				</div>

				<div class="input-row">
					<label for="query-dur">Average Query Latency: <strong>{queryDurationMs} ms</strong></label>
					<input id="query-dur" type="range" min="30" max="500" step="10" bind:value={queryDurationMs} />
				</div>
			</div>

			<div class="action-btns">
				<button type="button" class="btn-run" onclick={() => runSimulation(false)} disabled={isSimulating}>
					⚡ Simulasi Lonjakan Trafik
				</button>
				<button type="button" class="btn-leak" onclick={() => runSimulation(true)} disabled={isSimulating}>
					⚠️ Simulasikan Connection Leak
				</button>
				<button type="button" class="btn-reset" onclick={resetPool}>
					Reset
				</button>
			</div>
		</div>

		<!-- Right: Visual Connection Pool Grid & Queue -->
		<div class="pool-view-card">
			<div class="view-head">
				<h3 class="card-title">Active Connection Pool Slots</h3>
				<span class="active-badge mono">
					{activeConnectionsCount} / {maxPoolSize} In-Use
				</span>
			</div>

			<!-- Slots Visualizer -->
			<div class="slots-grid">
				{#each slots as slot}
					<div
						class="slot-card"
						class:active={slot.status === 'active'}
						class:leaked={slot.status === 'leaked'}
						class:idle={slot.status === 'idle'}
					>
						<div class="slot-id mono">Conn #{slot.id}</div>
						<div class="slot-status">
							{#if slot.status === 'active'}
								<span class="status-dot green"></span> Worker #{slot.currentThreadId}
							{:else if slot.status === 'leaked'}
								<span class="status-dot red"></span> LEAKED (Unclosed)
							{:else}
								<span class="status-dot gray"></span> IDLE
							{/if}
						</div>
					</div>
				{/each}
			</div>

			<!-- Waiting Queue Tracker -->
			<div class="queue-card">
				<div class="queue-head">
					<span>Threads di Antrean (Wait Queue):</span>
					<strong class="queue-cnt mono">{waitingQueue.length} Waiting</strong>
				</div>
				{#if waitingQueue.length > 0}
					<div class="queue-pills">
						{#each waitingQueue.slice(0, 15) as tid}
							<span class="wait-pill mono">Thread #{tid}</span>
						{/each}
						{#if waitingQueue.length > 15}
							<span class="wait-pill more mono">+{waitingQueue.length - 15} more...</span>
						{/if}
					</div>
				{:else}
					<div class="queue-empty">Tidak ada antrean thread. Seluruh koneksi terakomodasi.</div>
				{/if}
			</div>

			<!-- Metrics Counters -->
			<div class="metrics-row">
				<div class="metric-box success">
					<span class="m-lbl">Queries Selesai</span>
					<strong class="m-val mono">{completedQueries}</strong>
				</div>
				<div class="metric-box timeout">
					<span class="m-lbl">Timed Out (TimeoutException)</span>
					<strong class="m-val mono">{timedOutQueries}</strong>
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.db-pool-page {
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

	.main-grid {
		display: grid;
		grid-template-columns: 460px 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.config-card, .pool-view-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.formula-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin: 1rem 0 1.25rem;
	}

	.formula-title {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.3rem;
	}

	.formula-desc {
		font-size: 0.75rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0;
	}

	.inputs-grp {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.input-row {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.78rem;
		color: #4a5568;
	}

	.recom-banner {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #e6f4ea;
		border: 1px solid #a3d9b5;
		padding: 0.65rem 0.85rem;
		border-radius: 6px;
		font-size: 0.78rem;
		color: #2d7a4f;
	}

	.recom-val {
		font-size: 1rem;
		font-weight: 800;
	}

	.action-btns {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.btn-run {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.6rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-leak {
		background: #fffaf0;
		border: 1px solid #fbd38d;
		color: #c05621;
		border-radius: 6px;
		padding: 0.55rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-reset {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #4a5568;
		border-radius: 6px;
		padding: 0.5rem;
		font-size: 0.8rem;
		cursor: pointer;
	}

	.view-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
	}

	.active-badge {
		font-size: 0.75rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.slots-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(130px, 1fr));
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.slot-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		transition: all 0.2s ease;
	}

	.slot-card.active {
		border-color: #2d7a4f;
		background: #e6f4ea;
	}

	.slot-card.leaked {
		border-color: #a63d40;
		background: #fee2e2;
	}

	.slot-id {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.slot-status {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-size: 0.7rem;
		color: #4a5568;
	}

	.status-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
	}

	.status-dot.green { background: #2d7a4f; }
	.status-dot.red { background: #a63d40; }
	.status-dot.gray { background: #cbd5e0; }

	.queue-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.25rem;
	}

	.queue-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		margin-bottom: 0.5rem;
	}

	.queue-cnt {
		font-size: 0.82rem;
		color: #c05621;
	}

	.queue-pills {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.wait-pill {
		font-size: 0.68rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.45rem;
		border-radius: 4px;
	}

	.queue-empty {
		font-size: 0.75rem;
		color: #718096;
		font-style: italic;
	}

	.metrics-row {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.75rem;
	}

	.metric-box {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		text-align: center;
	}

	.metric-box.success { background: #f0fff4; border-color: #9ae6b4; }
	.metric-box.timeout { background: #fff5f5; border-color: #feb2b2; }

	.m-lbl {
		display: block;
		font-size: 0.72rem;
		color: #718096;
		margin-bottom: 0.25rem;
	}

	.m-val {
		font-size: 1.25rem;
		font-weight: 800;
	}

	.metric-box.success .m-val { color: #2d7a4f; }
	.metric-box.timeout .m-val { color: #a63d40; }

	.mono { font-family: monospace; }
</style>
