<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface CacheEntry {
		key: string;
		value: string;
		hits: number;
		lastAccessed: number;
		ttlSec: number;
		created: number;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let evictionPolicy = $state<'lru' | 'lfu'>('lru');
	let cachingPattern = $state<'cache_aside' | 'write_through' | 'write_behind'>('cache_aside');
	let maxCapacity = $state(6);
	let cacheEntries = $state<CacheEntry[]>([
		{ key: 'user:101', value: '{"name":"Josh","role":"Staff"}', hits: 14, lastAccessed: Date.now() - 5000, ttlSec: 60, created: Date.now() - 10000 },
		{ key: 'course:rpl', value: '{"title":"Systems Design"}', hits: 45, lastAccessed: Date.now() - 2000, ttlSec: 120, created: Date.now() - 25000 },
		{ key: 'token:auth', value: '{"valid":true,"sub":"josh"}', hits: 8, lastAccessed: Date.now() - 8000, ttlSec: 30, created: Date.now() - 5000 },
	]);

	let dbHits = $state(0);
	let cacheHits = $state(0);

	// Stampede Simulation State
	let stampedeActive = $state(false);
	let stampedeMode = $state<'naive' | 'singleflight'>('naive');
	let stampedeDbQueries = $state(0);
	let stampedeLatencyMs = $state(0);
	let stampedeLog = $state<string[]>([]);

	function accessKey(key: string) {
		const entry = cacheEntries.find((e) => e.key === key);
		if (entry) {
			cacheHits++;
			entry.hits++;
			entry.lastAccessed = Date.now();
			toast.success(`Cache HIT: ${key} (0.8ms)`);
		} else {
			dbHits++;
			toast.warning(`Cache MISS: ${key} -> Database queried (48ms)`);
			// Insert with eviction if full
			insertKey(key, `{"data":"Fetched from DB at ${new Date().toLocaleTimeString()}"}`);
		}
	}

	function insertKey(key: string, value: string) {
		const existing = cacheEntries.find((e) => e.key === key);
		if (existing) {
			existing.value = value;
			existing.hits++;
			existing.lastAccessed = Date.now();
			return;
		}

		if (cacheEntries.length >= maxCapacity) {
			evictOne();
		}

		cacheEntries = [
			...cacheEntries,
			{
				key,
				value,
				hits: 1,
				lastAccessed: Date.now(),
				ttlSec: 60,
				created: Date.now(),
			},
		];
	}

	function evictOne() {
		if (cacheEntries.length === 0) return;

		if (evictionPolicy === 'lru') {
			// Evict lowest lastAccessed
			let oldestIdx = 0;
			for (let i = 1; i < cacheEntries.length; i++) {
				if (cacheEntries[i].lastAccessed < cacheEntries[oldestIdx].lastAccessed) {
					oldestIdx = i;
				}
			}
			const evicted = cacheEntries[oldestIdx];
			cacheEntries = cacheEntries.filter((_, idx) => idx !== oldestIdx);
			toast.info(`LRU Eviction: Key '${evicted.key}' dihapus (paling jarang diakses akhir-akhir ini)`);
		} else {
			// Evict lowest hits
			let lowestHitsIdx = 0;
			for (let i = 1; i < cacheEntries.length; i++) {
				if (cacheEntries[i].hits < cacheEntries[lowestHitsIdx].hits) {
					lowestHitsIdx = i;
				}
			}
			const evicted = cacheEntries[lowestHitsIdx];
			cacheEntries = cacheEntries.filter((_, idx) => idx !== lowestHitsIdx);
			toast.info(`LFU Eviction: Key '${evicted.key}' dihapus (total frekuensi hit paling rendah: ${evicted.hits})`);
		}
	}

	function runStampedeSimulation() {
		stampedeActive = true;
		stampedeLog = [];
		const totalRequests = 300;

		if (stampedeMode === 'naive') {
			// All 300 hit DB
			stampedeDbQueries = totalRequests;
			stampedeLatencyMs = 1850;
			stampedeLog = [
				'💥 [ALERT] Key "product:flash_sale" baru saja EXPIRED!',
				`⚠️ 300 concurrent requests masuk serentak ke gateway.`,
				`❌ NAIVE CACHE-ASIDE: Semua 300 request melihat Cache MISS.`,
				`🔥 DATABASE OVERLOAD: 300 koneksi PostgreSQL dibuka bersamaan!`,
				`⏱️ P99 Latency melonjak menjadi 1,850ms (DB Connection Pool Exhausted).`,
			];
			toast.error('Cache Stampede terjadi! Database overload dengan 300 queries.');
		} else {
			// Singleflight / Mutex
			stampedeDbQueries = 1;
			stampedeLatencyMs = 42;
			stampedeLog = [
				'💥 [INFO] Key "product:flash_sale" baru saja EXPIRED!',
				`⚡ 300 concurrent requests masuk serentak ke gateway.`,
				`🛡️ SINGLEFLIGHT MUTEX: Request #1 mengambil distributed lock (XFetch).`,
				`🔒 Request #2 s.d #300 menunggu promise resolving milik Request #1.`,
				`✅ Database HANYA menerima 1 SQL query (P99 Latency: 42ms).`,
				`💾 Cache direfresh; 299 request lainnya langsung membaca hasil cache baru!`,
			];
			toast.success('Mitigasi Singleflight berhasil! Database terlindungi.');
		}
	}

	let totalQueries = $derived(cacheHits + dbHits);
	let hitRate = $derived.by(() => {
		if (totalQueries === 0) return 0;
		return Math.round((cacheHits / totalQueries) * 100);
	});
</script>

<svelte:head>
	<title>Cache Invalidation & Stampede Simulator | NextWork</title>
</svelte:head>

<div class="cache-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ DISTRIBUTED CACHING & FINOPS</div>
	</div>

	<header class="header">
		<div class="header-pre">CACHE CONCURRENCY & THUNDERING HERD MITIGATION</div>
		<h1 class="page-title">Cache Invalidation & Stampede Simulator</h1>
		<p class="page-subtitle">
			Pelajari algoritma eviksi <strong>LRU vs LFU</strong>, strategi <strong>Cache-Aside / Write-Through</strong>, dan simulasi penanganan <strong>Cache Stampede (Dog-piling)</strong> via distributed mutex locking.
		</p>
	</header>

	<!-- Main Grid: Cache Memory Table vs Stampede Simulation -->
	<div class="main-grid">
		<!-- Left: Cache State & Eviction Table -->
		<div class="cache-card">
			<div class="card-head">
				<h3 class="card-title">In-Memory Redis Ring ({cacheEntries.length} / {maxCapacity} slots)</h3>
				<div class="policy-picker">
					<button
						type="button"
						class="btn-policy"
						class:active={evictionPolicy === 'lru'}
						onclick={() => (evictionPolicy = 'lru')}
					>
						LRU
					</button>
					<button
						type="button"
						class="btn-policy"
						class:active={evictionPolicy === 'lfu'}
						onclick={() => (evictionPolicy = 'lfu')}
					>
						LFU
					</button>
				</div>
			</div>

			<!-- Quick Keys to Query -->
			<div class="keys-bar">
				<span class="keys-lbl">Query Key:</span>
				<button type="button" class="btn-key" onclick={() => accessKey('user:101')}>user:101</button>
				<button type="button" class="btn-key" onclick={() => accessKey('course:rpl')}>course:rpl</button>
				<button type="button" class="btn-key" onclick={() => accessKey('token:auth')}>token:auth</button>
				<button type="button" class="btn-key new" onclick={() => accessKey(`item:${Math.floor(Math.random() * 900) + 100}`)}>
					+ Random Key (Trigger Eviction)
				</button>
			</div>

			<!-- Memory Table -->
			<div class="table-wrap">
				<table class="cache-table mono">
					<thead>
						<tr>
							<th>Key</th>
							<th>Value</th>
							<th>Hits</th>
							<th>Last Accessed</th>
						</tr>
					</thead>
					<tbody>
						{#each cacheEntries as item}
							<tr>
								<td class="col-key">{item.key}</td>
								<td class="col-val">{item.value}</td>
								<td class="col-hits">{item.hits}</td>
								<td class="col-time">{new Date(item.lastAccessed).toLocaleTimeString()}</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>

			<!-- Metrics Bar -->
			<div class="metrics-row">
				<div class="metric-box">
					<span class="m-lbl">Cache Hit Rate</span>
					<span class="m-val hit">{hitRate}%</span>
				</div>
				<div class="metric-box">
					<span class="m-lbl">Cache Hits (RAM)</span>
					<span class="m-val">{cacheHits}</span>
				</div>
				<div class="metric-box">
					<span class="m-lbl">DB Queries (Disk)</span>
					<span class="m-val miss">{dbHits}</span>
				</div>
			</div>
		</div>

		<!-- Right: Cache Stampede (Dog-Piling) Lab -->
		<div class="stampede-card">
			<div class="card-head">
				<h3 class="card-title">💥 Cache Stampede (Thundering Herd) Sandbox</h3>
			</div>
			<p class="st-desc">
				Apa yang terjadi saat key populer kadaluarsa (TTL = 0) dan 300 pengguna bersamaan merefresh halaman?
			</p>

			<div class="mode-toggles">
				<label class="toggle-card" class:selected={stampedeMode === 'naive'}>
					<input type="radio" name="stampede_mode" value="naive" bind:group={stampedeMode} />
					<div>
						<strong>❌ Naive Cache-Aside</strong>
						<span>Tanpa proteksi locking, semua 300 request menghantam database SQL secara serentak.</span>
					</div>
				</label>

				<label class="toggle-card" class:selected={stampedeMode === 'singleflight'}>
					<input type="radio" name="stampede_mode" value="singleflight" bind:group={stampedeMode} />
					<div>
						<strong>🛡️ Singleflight / Mutex (XFetch)</strong>
						<span>Hanya 1 request yang mengeksekusi query database, 299 lainnya menunggu hasil cache.</span>
					</div>
				</label>
			</div>

			<button type="button" class="btn-trigger" onclick={runStampedeSimulation}>
				⚡ Simulasikan Lonjakan 300 Request Sekarang
			</button>

			{#if stampedeActive}
				<div class="stampede-results">
					<div class="res-grid">
						<div class="res-item" class:danger={stampedeDbQueries > 1} class:safe={stampedeDbQueries === 1}>
							<span class="res-lbl">Beban Query Database</span>
							<span class="res-val">{stampedeDbQueries} SQL Queries</span>
						</div>
						<div class="res-item" class:danger={stampedeLatencyMs > 500} class:safe={stampedeLatencyMs < 100}>
							<span class="res-lbl">P99 Latency</span>
							<span class="res-val">{stampedeLatencyMs} ms</span>
						</div>
					</div>

					<div class="log-terminal mono">
						{#each stampedeLog as line}
							<div class="log-line">{line}</div>
						{/each}
					</div>
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.cache-page {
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
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.cache-card, .stampede-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.policy-picker {
		display: flex;
		gap: 0.25rem;
	}

	.btn-policy {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		cursor: pointer;
	}

	.btn-policy.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.keys-bar {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.keys-lbl {
		font-size: 0.78rem;
		font-weight: 700;
		color: #718096;
	}

	.btn-key {
		font-size: 0.75rem;
		font-family: monospace;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-key.new {
		background: #e6f4ea;
		color: #2d7a4f;
		border-color: #a3d9b5;
	}

	.table-wrap {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
		margin-bottom: 1.25rem;
	}

	.cache-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.72rem;
	}

	.cache-table th {
		background: #f8f6f1;
		padding: 0.6rem 0.75rem;
		text-align: left;
		color: #718096;
		border-bottom: 1px solid #ded8cc;
	}

	.cache-table td {
		padding: 0.6rem 0.75rem;
		border-bottom: 1px solid #f0eee6;
	}

	.col-key { font-weight: 700; color: #0284c7; }
	.col-val { max-width: 160px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; color: #4a5568; }
	.col-hits { font-weight: 700; color: #2d7a4f; }
	.col-time { color: #718096; }

	.metrics-row {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.75rem;
	}

	.metric-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem;
		text-align: center;
	}

	.m-lbl { font-size: 0.68rem; color: #718096; display: block; margin-bottom: 0.2rem; }
	.m-val { font-size: 1.1rem; font-weight: 800; color: #1e3a5f; }
	.m-val.hit { color: #2d7a4f; }
	.m-val.miss { color: #a63d40; }

	.st-desc {
		font-size: 0.8rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0 0 1rem;
	}

	.mode-toggles {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-bottom: 1.25rem;
	}

	.toggle-card {
		display: flex;
		align-items: flex-start;
		gap: 0.6rem;
		padding: 0.75rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		cursor: pointer;
		font-size: 0.78rem;
	}

	.toggle-card.selected {
		border-color: #1e3a5f;
		background: #ffffff;
	}

	.toggle-card strong { display: block; color: #1e3a5f; margin-bottom: 0.15rem; }
	.toggle-card span { font-size: 0.7rem; color: #718096; line-height: 1.3; }

	.btn-trigger {
		width: 100%;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.65rem;
		font-size: 0.85rem;
		font-weight: 700;
		cursor: pointer;
		margin-bottom: 1.25rem;
	}

	.res-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.75rem;
		margin-bottom: 1rem;
	}

	.res-item {
		padding: 0.6rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
		text-align: center;
	}

	.res-item.danger { background: #fee2e2; border-color: #fca5a5; }
	.res-item.safe { background: #e6f4ea; border-color: #a3d9b5; }

	.res-lbl { font-size: 0.68rem; color: #718096; display: block; }
	.res-val { font-size: 1rem; font-weight: 800; color: #1e3a5f; }

	.log-terminal {
		background: #1e1e1e;
		color: #d4d4d4;
		border-radius: 6px;
		padding: 0.85rem;
		font-size: 0.72rem;
		line-height: 1.5;
	}

	.mono { font-family: monospace; }
</style>
