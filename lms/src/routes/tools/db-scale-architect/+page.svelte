<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'id-strategy' | 'replication-ha' | 'pg-proxy' | 'cqrs-matrix';
	let activeTab = $state<ActiveTab>('id-strategy');

	// ==========================================
	// TAB 1: PRIMARY KEY ID STRATEGY
	// ==========================================
	type IdType = 'BIGINT' | 'UUID_V4' | 'UUID_V7' | 'SNOWFLAKE' | 'NANOID';

	interface IdProfile {
		type: IdType;
		name: string;
		bytes: number;
		monotonic: boolean;
		pageSplitRisk: 'ZERO' | 'LOW' | 'EXTREME';
		idorSafe: boolean;
		kSortable: boolean;
		desc: string;
		indexRam10M: string;
	}

	const ID_PROFILES: Record<IdType, IdProfile> = {
		BIGINT: {
			type: 'BIGINT',
			name: 'BIGINT (Auto-Increment)',
			bytes: 8,
			monotonic: true,
			pageSplitRisk: 'ZERO',
			idorSafe: false,
			kSortable: true,
			desc: 'Integer 64-bit strictly sequential. Nilai storage & cache locality paling optimal, namun rawan IDOR di public API.',
			indexRam10M: '~150 MB',
		},
		UUID_V4: {
			type: 'UUID_V4',
			name: 'UUIDv4 (Completely Random)',
			bytes: 16,
			monotonic: false,
			pageSplitRisk: 'EXTREME',
			idorSafe: true,
			kSortable: false,
			desc: '128-bit pseudo-random. Memecah halaman B-Tree (page splits masif) karena insert terjadi di sembarang posisi index.',
			indexRam10M: '~550 MB (Frag. Tinggi)',
		},
		UUID_V7: {
			type: 'UUID_V7',
			name: 'UUIDv7 (RFC 9562 Time-Ordered)',
			bytes: 16,
			monotonic: true,
			pageSplitRisk: 'ZERO',
			idorSafe: true,
			kSortable: true,
			desc: 'Standar modern pengganti UUIDv4. 48-bit timestamp milidetik di awal + random payload. Zero page splits di B-Tree.',
			indexRam10M: '~320 MB',
		},
		SNOWFLAKE: {
			type: 'SNOWFLAKE',
			name: 'Snowflake ID (Twitter / Discord)',
			bytes: 8,
			monotonic: true,
			pageSplitRisk: 'ZERO',
			idorSafe: true,
			kSortable: true,
			desc: '64-bit int: 41-bit time + 10-bit worker node ID + 12-bit sequence. Hemat storage 50% vs UUIDv7, muat di BIGINT.',
			indexRam10M: '~165 MB',
		},
		NANOID: {
			type: 'NANOID',
			name: 'NanoID (URL-Friendly String)',
			bytes: 21,
			monotonic: false,
			pageSplitRisk: 'EXTREME',
			idorSafe: true,
			kSortable: false,
			desc: 'String acak 21 karakter base64. Ideal untuk public shortlinks atau S3 keys, buruk sebagai clustered primary key.',
			indexRam10M: '~650 MB',
		},
	};

	let selectedIdType = $state<IdType>('UUID_V7');
	let generatedSamples = $state<{ type: IdType; id: string; timestampMs?: number }[]>([]);

	// ID Generators
	let autoIncCounter = 1000452;

	function generateSampleId(type: IdType): { id: string; timestampMs?: number } {
		const now = Date.now();
		if (type === 'BIGINT') {
			autoIncCounter++;
			return { id: autoIncCounter.toString() };
		}
		if (type === 'UUID_V4') {
			return { id: crypto.randomUUID() };
		}
		if (type === 'UUID_V7') {
			// RFC 9562 UUIDv7 simulator
			const timeHex = now.toString(16).padStart(12, '0');
			const random1 = Math.floor(Math.random() * 0x0fff).toString(16).padStart(3, '0');
			const random2 = Math.floor(Math.random() * 0x3fff | 0x8000).toString(16).padStart(4, '0');
			const random3 = Math.floor(Math.random() * 0xffffffffffff).toString(16).padStart(12, '0');
			const id = `${timeHex.slice(0, 8)}-${timeHex.slice(8, 12)}-7${random1}-${random2}-${random3}`;
			return { id, timestampMs: now };
		}
		if (type === 'SNOWFLAKE') {
			// Snowflake: 41 bits (time since custom epoch) + 10 bits machine + 12 bits sequence
			const customEpoch = 1704067200000; // 2024-01-01
			const delta = BigInt(now - customEpoch);
			const machineId = BigInt(7);
			const seq = BigInt(Math.floor(Math.random() * 4096));
			const snowflake = (delta << 22n) | (machineId << 12n) | seq;
			return { id: snowflake.toString(), timestampMs: now };
		}
		// NanoID
		const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_abcdefghijklmnopqrstuvwxyz-';
		let nano = '';
		for (let i = 0; i < 21; i++) {
			nano += chars[Math.floor(Math.random() * chars.length)];
		}
		return { id: nano };
	}

	function addSample() {
		const res = generateSampleId(selectedIdType);
		generatedSamples = [{ type: selectedIdType, ...res }, ...generatedSamples.slice(0, 7)];
		addToast(`Berhasil generate ${selectedIdType}: ${res.id}`, 'info');
	}

	// ==========================================
	// TAB 2: REPLICATION & HA FAILOVER
	// ==========================================
	let masterNodeState = $state<'ONLINE' | 'CRASHED'>('ONLINE');
	let currentLeader = $state<'master' | 'replica1' | 'replica2'>('master');
	let masterLsn = $state(12450);
	let replica1Lsn = $state(12445); // Lag ~5 LSN
	let replica2Lsn = $state(11920); // Lag ~530 LSN (High Lag!)
	let stonithActive = $state(true);
	let splitBrainDetected = $state(false);
	let replicaLogs = $state<string[]>([
		'Cluster started: Primary [Master] active at LSN 12450.',
		'Replica 1 streaming async WAL (Lag: 5ms).',
		'Replica 2 streaming async WAL (Lag: 450ms).',
	]);

	function appendReplicaLog(msg: string) {
		replicaLogs = [msg, ...replicaLogs.slice(0, 9)];
	}

	function sendWriteToMaster() {
		if (masterNodeState === 'CRASHED' && currentLeader === 'master') {
			addToast('Gagal! Master sedang offline (Connection Refused).', 'error');
			return;
		}
		masterLsn += 15;
		// Sync replicas
		replica1Lsn = masterLsn - Math.floor(Math.random() * 5);
		replica2Lsn += 8; // Slower sync
		appendReplicaLog(`Write executed on ${currentLeader.toUpperCase()}! Master LSN promoted to ${masterLsn}.`);
		addToast(`Write sukses di ${currentLeader.toUpperCase()}! LSN: ${masterLsn}`, 'success');
	}

	function triggerReadStaleLag() {
		const diff = masterLsn - replica2Lsn;
		appendReplicaLog(`⚠️ Read-Your-Own-Writes Violation! Client query ke Replica 2 ketinggalan ${diff} LSN.`);
		addToast(`User melihat data lama! Replica 2 tertinggal ${diff} LSN dari Primary.`, 'warning');
	}

	function crashMaster() {
		masterNodeState = 'CRASHED';
		appendReplicaLog('🚨 EMERGENCY: Primary [Master] node mengalami Kernel Panic / Hardware Crash!');
		addToast('Primary Master down! Write traffic terhenti.', 'error');
	}

	function executeHaFailover() {
		if (masterNodeState === 'ONLINE' && currentLeader === 'master') {
			addToast('Master masih online sehat! Failover tidak diperlukan.', 'info');
			return;
		}

		appendReplicaLog('DCS (etcd / Consul) mendeteksi Master lease expired.');
		appendReplicaLog(`Evaluasi Kandidat: Replica 1 (LSN ${replica1Lsn}) vs Replica 2 (LSN ${replica2Lsn}).`);

		if (replica1Lsn >= replica2Lsn) {
			currentLeader = 'replica1';
			appendReplicaLog('🏆 Replica 1 memiliki LSN tertinggi! Dipromosikan menjadi NEW PRIMARY MASTER.');
			addToast('Failover Sukses! Replica 1 sekarang menjadi Primary baru.', 'success');
		} else {
			currentLeader = 'replica2';
			appendReplicaLog('🏆 Replica 2 dipromosikan menjadi NEW PRIMARY MASTER.');
		}

		if (!stonithActive) {
			splitBrainDetected = true;
			appendReplicaLog('☠️ SPLIT-BRAIN DETECTED: Master lama bangun kembali tanpa STONITH fencing! Kedua node menerima write independen!');
			addToast('Bahaya Fatal: Split-Brain aktif! Data korup!', 'error');
		} else {
			splitBrainDetected = false;
			appendReplicaLog('🛡️ STONITH Fencing dieksekusi: Port jaringan master lama diputus via IPMI/PDU.');
		}
	}

	function resetCluster() {
		masterNodeState = 'ONLINE';
		currentLeader = 'master';
		masterLsn = 12500;
		replica1Lsn = 12495;
		replica2Lsn = 12010;
		splitBrainDetected = false;
		appendReplicaLog('Cluster di-reset ke kondisi awal.');
		addToast('Cluster state di-reset.', 'info');
	}

	// ==========================================
	// TAB 3: PGBOUNCER & CONNECTION POOLING
	// ==========================================
	type PoolMode = 'DIRECT' | 'PGBOUNCER_TRANSACTION';
	let poolMode = $state<PoolMode>('DIRECT');
	let concurrentClients = $state(800);
	const MAX_PHYSICAL_POSTGRES_CONNS = 200;
	const RAM_PER_POSTGRES_CONN_MB = 10;

	let physicalConnsUsed = $derived(
		poolMode === 'DIRECT'
			? concurrentClients
			: Math.min(MAX_PHYSICAL_POSTGRES_CONNS, Math.ceil(concurrentClients / 40))
	);

	let ramUsageMb = $derived(physicalConnsUsed * RAM_PER_POSTGRES_CONN_MB);
	let isDbExhausted = $derived(poolMode === 'DIRECT' && physicalConnsUsed > MAX_PHYSICAL_POSTGRES_CONNS);
	let dbStatus = $derived(isDbExhausted ? '💥 CRASHED (OOM / Connection Limit)' : '🟢 HEALTHY');
	let errorRatePct = $derived(
		isDbExhausted ? Math.min(100, Math.round(((concurrentClients - MAX_PHYSICAL_POSTGRES_CONNS) / concurrentClients) * 100)) : 0
	);

	// ==========================================
	// TAB 4: CQRS & ARCHITECTURE DECISION MATRIX
	// ==========================================
	let readRatio = $state(90); // 90% read
	let queryComplexity = $state<'simple' | 'heavy_search' | 'event_sourced'>('simple');
	let multiRegion = $state(false);

	let recommendedArch = $derived.by(() => {
		if (queryComplexity === 'event_sourced') {
			return {
				name: 'Full Event Sourcing + CQRS (Kafka + Postgres + Elasticsearch)',
				badge: 'LEVEL: ENTERPRISE LEDGER',
				reason: 'Sangat cocok untuk transaksi keuangan/audit perbankan yang menuntut historical append-only event stream dengan dedicated read projections.',
				tradeoff: 'Kompleksitas tinggi, eventual consistency delay, membutuhkan idempotency handling ketat.',
			};
		}
		if (queryComplexity === 'heavy_search' || readRatio >= 95) {
			return {
				name: 'CQRS Segregation (PostgreSQL Write + Read Replicas / ClickHouse / Elastic)',
				badge: 'LEVEL: HIGH READ AGGREGATION',
				reason: 'Beban query analitik atau pencarian full-text berat dipisahkan dari OLTP Master agar transaksi insert/update tidak terkunci.',
				tradeoff: 'Perlu CDC (Debezium) atau Outbox Pattern untuk sinkronisasi async.',
			};
		}
		if (multiRegion) {
			return {
				name: 'Multi-Region Read Replicas + Write to Primary Region (PgBouncer)',
				badge: 'LEVEL: GLOBAL LOW LATENCY',
				reason: 'Read replika diletakkan dekat dengan user regional (misal Singapore, Frankfurt, Virginia), write diarahkan ke primary master.',
				tradeoff: 'Replication lag lintas benua (150ms-250ms), wajib sticky-session routing.',
			};
		}
		return {
			name: 'Standard PostgreSQL + PgBouncer (Transaction Pooling) + Read Replicas',
			badge: 'LEVEL: OPTIMAL 95% APPLICATIONS',
			reason: 'Arsitektur paling stabil, minim moving parts, mudah di-maintain, dan mampu melayani puluhan ribu RPS tanpa overhead CQRS prematur.',
			tradeoff: 'Replikasi async membutuhkan kewaspadaan pada read-your-own-writes.',
		};
	});
</script>

<svelte:head>
	<title>Database Scale, HA & ID Strategy Architect | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🐘 DISTRIBUTED STORAGE & HIGH AVAILABILITY</div>
	</div>

	<header class="header">
		<div class="header-pre">RFC 9562 · PATRONI HA · PGBOUNCER · REPLICATION TOPOLOGIES</div>
		<h1 class="page-title">Database Scale, HA & ID Strategy Architect</h1>
		<p class="page-subtitle">
			Visualizer interaktif dan panduan arsitektur sistem skala tinggi: perbandingan B-Tree <strong>BigInt vs UUIDv7 vs Snowflake</strong>, failover otomatis <strong>Patroni LSN Quorum & STONITH</strong>, mitigasi koneksi serverless via <strong>PgBouncer Transaction Pooling</strong>, dan evaluasi <strong>CQRS</strong>.
		</p>
	</header>

	<!-- Nav Tabs -->
	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'id-strategy'}
			onclick={() => activeTab = 'id-strategy'}
		>
			🔑 1. PK ID: BigInt vs UUIDv7 vs Snowflake
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'replication-ha'}
			onclick={() => activeTab = 'replication-ha'}
		>
			🔄 2. Replication & Failover (Slave → Master)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'pg-proxy'}
			onclick={() => activeTab = 'pg-proxy'}
		>
			🛡️ 3. PgBouncer & Serverless Connection Pool
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'cqrs-matrix'}
			onclick={() => activeTab = 'cqrs-matrix'}
		>
			🗺️ 4. CQRS & Scale Decision Matrix
		</button>
	</div>

	<!-- TAB 1: ID STRATEGY -->
	{#if activeTab === 'id-strategy'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🔬 Primary Key Architectural Tradeoff Matrix</h3>
					<span class="badge-accent">RFC 9562 & B-TREE EFFICIENCY</span>
				</div>
				<p class="card-desc">
					Pemilihan primary key menentukan performa write database. Kunci yang bersifat acak (non-monotonic) seperti UUIDv4 memicu <strong>B-Tree 50/50 Page Splits</strong> masif yang melipatgandakan Disk I/O dan konsumsi RAM index!
				</p>

				<div class="selector-row">
					{#each Object.keys(ID_PROFILES) as key}
						<button
							type="button"
							class="btn-sel"
							class:active-sel={selectedIdType === key}
							onclick={() => selectedIdType = key as IdType}
						>
							{ID_PROFILES[key as IdType].name}
						</button>
					{/each}
				</div>

				<div class="profile-hero">
					<div class="hero-header">
						<h4 class="hero-name">{ID_PROFILES[selectedIdType].name}</h4>
						<span class="badge-risk risk-{ID_PROFILES[selectedIdType].pageSplitRisk.toLowerCase()}">
							B-Tree Page Split: {ID_PROFILES[selectedIdType].pageSplitRisk}
						</span>
					</div>
					<p class="hero-desc">{ID_PROFILES[selectedIdType].desc}</p>

					<div class="metric-ribbon">
						<div class="m-item">
							<span class="m-lbl">Wire / DB Size</span>
							<strong class="m-val mono">{ID_PROFILES[selectedIdType].bytes} Bytes</strong>
						</div>
						<div class="m-item">
							<span class="m-lbl">K-Sortable / Ordered</span>
							<strong class="m-val mono">{ID_PROFILES[selectedIdType].kSortable ? 'YES (Sequential)' : 'NO (Scattered)'}</strong>
						</div>
						<div class="m-item">
							<span class="m-lbl">Public URL IDOR Safe?</span>
							<strong class="m-val mono">{ID_PROFILES[selectedIdType].idorSafe ? 'SAFE (Unpredictable)' : 'VULNERABLE (Predictable)'}</strong>
						</div>
						<div class="m-item">
							<span class="m-lbl">Index RAM / 10M Rows</span>
							<strong class="m-val mono">{ID_PROFILES[selectedIdType].indexRam10M}</strong>
						</div>
					</div>
				</div>

				<!-- Live Generator -->
				<div class="gen-box">
					<div class="gen-head">
						<span class="gen-lbl">Live ID Generator Sandbox:</span>
						<button type="button" class="btn-gen" onclick={addSample}>
							⚡ Generate {selectedIdType} Baru
						</button>
					</div>

					<div class="samples-list">
						{#if generatedSamples.length === 0}
							<div class="empty-hint">Klik tombol di atas untuk generate ID dan melihat struktur binary / timestamptz.</div>
						{:else}
							{#each generatedSamples as item}
								<div class="sample-item">
									<div class="sample-meta">
										<span class="badge-tag mono">{item.type}</span>
										{#if item.timestampMs}
											<span class="sample-ts mono">Decoded Time: {new Date(item.timestampMs).toISOString()}</span>
										{/if}
									</div>
									<div class="sample-val mono">{item.id}</div>
								</div>
							{/each}
						{/if}
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: REPLICATION & HA -->
	{#if activeTab === 'replication-ha'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🔄 PostgreSQL Master-Slave Cluster & Auto-Failover Simulator</h3>
					<span class="badge-accent">PATRONI / ETCD LEASE DCS</span>
				</div>
				<p class="card-desc">
					Simulasi cluster 1 Primary + 2 Replikasi Asinkron. Pelajari bahaya <strong>Replication Lag</strong>, pemilihan leader berdasarkan <strong>LSN (Log Sequence Number)</strong>, dan proteksi <strong>STONITH Fencing</strong> mencegah Split-Brain.
				</p>

				<!-- Nodes Topology Grid -->
				<div class="cluster-grid">
					<!-- Master Node -->
					<div class="node-box" class:node-crashed={masterNodeState === 'CRASHED'}>
						<div class="node-head">
							<span class="node-badge node-primary">PRIMARY MASTER</span>
							<span class="node-status">{masterNodeState}</span>
						</div>
						<div class="node-body">
							<div class="node-icon">{masterNodeState === 'ONLINE' ? '🐘' : '💥'}</div>
							<div class="node-title">db-master-01</div>
							<div class="node-lsn mono">Current LSN: {masterLsn}</div>
							<div class="node-role-desc">Menerima Write (INSERT/UPDATE/DELETE)</div>
						</div>
					</div>

					<!-- Replica 1 -->
					<div class="node-box" class:node-leader={currentLeader === 'replica1'}>
						<div class="node-head">
							<span class="node-badge node-replica">{currentLeader === 'replica1' ? 'PROMOTED MASTER' : 'REPLICA 1'}</span>
							<span class="node-status">ONLINE (Low Lag)</span>
						</div>
						<div class="node-body">
							<div class="node-icon">📖</div>
							<div class="node-title">db-replica-sg-01</div>
							<div class="node-lsn mono">Replicated LSN: {replica1Lsn}</div>
							<div class="node-lag mono">Lag: {masterLsn - replica1Lsn} LSN (~12ms)</div>
						</div>
					</div>

					<!-- Replica 2 -->
					<div class="node-box" class:node-laggy={true} class:node-leader={currentLeader === 'replica2'}>
						<div class="node-head">
							<span class="node-badge node-replica">{currentLeader === 'replica2' ? 'PROMOTED MASTER' : 'REPLICA 2'}</span>
							<span class="node-status status-lag">HIGH LAG (450ms)</span>
						</div>
						<div class="node-body">
							<div class="node-icon">🐢</div>
							<div class="node-title">db-replica-us-02</div>
							<div class="node-lsn mono">Replicated LSN: {replica2Lsn}</div>
							<div class="node-lag bad mono">Lag: {masterLsn - replica2Lsn} LSN (Bahaya!)</div>
						</div>
					</div>
				</div>

				<!-- Controls -->
				<div class="actions-panel">
					<button type="button" class="btn-action act-write" onclick={sendWriteToMaster}>
						✍️ Send Write Transaction (Increment LSN)
					</button>
					<button type="button" class="btn-action act-lag" onclick={triggerReadStaleLag}>
						⚠️ Query Replica 2 (Simulate Stale Lag Bug)
					</button>
					<button type="button" class="btn-action act-crash" onclick={crashMaster}>
						💥 Crash Primary Master (SIGKILL)
					</button>
					<button type="button" class="btn-action act-failover" onclick={executeHaFailover}>
						⚡ Trigger Patroni HA Failover (Elect Highest LSN)
					</button>
					<button type="button" class="btn-action act-reset" onclick={resetCluster}>
						🔄 Reset Cluster
					</button>
				</div>

				<!-- STONITH Guard Switch -->
				<div class="fence-toggle-bar">
					<label class="toggle-lbl">
						<input type="checkbox" bind:checked={stonithActive} />
						<strong>Aktifkan STONITH (Shoot The Other Node In The Head) Network Fencing</strong>
					</label>
					<span class="fence-sub">
						{stonithActive ? '🛡️ Aman: Master lama akan dimatikan total sebelum promosi agar tidak terjadi Split-Brain.' : '⚠️ Peringatan: Mematikan STONITH dapat menyebabkan 2 node menganggap dirinya master!'}
					</span>
				</div>

				{#if splitBrainDetected}
					<div class="split-brain-alert">
						☠️ <strong>BENCANA SPLIT-BRAIN TERJADI:</strong> Dua server database menerima transaksi write di waktu bersamaan dengan sequence terpisah. Data korup tak dapat diselamatkan tanpa manual dump merge!
					</div>
				{/if}

				<!-- Console Stream -->
				<div class="console-box">
					<div class="console-title mono">PATRONI / RAFT DCS LOG STREAM:</div>
					<div class="console-lines mono">
						{#each replicaLogs as log}
							<div class="c-line">&gt; {log}</div>
						{/each}
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 3: PGBOUNCER -->
	{#if activeTab === 'pg-proxy'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🛡️ PgBouncer vs Direct Serverless Connection Exhaustion</h3>
					<span class="badge-accent">TRANSACTION POOLING MULTIPLEXER</span>
				</div>
				<p class="card-desc">
					Arsitektur PostgreSQL mengalokasikan 1 proses sistem operasi per koneksi (makan 5MB–10MB RAM). Lonjakan 2.000 request bersamaan dari Cloudflare Workers / Lambda akan membunuh PostgreSQL dalam hitungan detik. <strong>PgBouncer Transaction Pooling</strong> meminjamkan koneksi hanya saat query SQL dieksekusi (~2ms).
				</p>

				<div class="controls-row">
					<div class="ctrl-group">
						<label class="lbl">Mode Koneksi Database:</label>
						<div class="btn-switch">
							<button
								type="button"
								class="btn-sw"
								class:sw-active={poolMode === 'DIRECT'}
								onclick={() => poolMode = 'DIRECT'}
							>
								Direct Connection (Tanpa Proxy)
							</button>
							<button
								type="button"
								class="btn-sw"
								class:sw-active={poolMode === 'PGBOUNCER_TRANSACTION'}
								onclick={() => poolMode = 'PGBOUNCER_TRANSACTION'}
							>
								PgBouncer (Transaction Pooling)
							</button>
						</div>
					</div>

					<div class="ctrl-group slider-group">
						<label class="lbl">
							Beban Request Serverless Bersamaan: <strong class="mono">{concurrentClients} Clients</strong>
						</label>
						<input type="range" min="100" max="3000" step="100" class="slider" bind:value={concurrentClients} />
					</div>
				</div>

				<!-- Simulation Dashboard -->
				<div class="telemetry-grid">
					<div class="tel-card" class:tel-bad={isDbExhausted}>
						<span class="tel-lbl">Status Database Engine</span>
						<div class="tel-val">{dbStatus}</div>
						<span class="tel-sub">Batas Aman Postgres: {MAX_PHYSICAL_POSTGRES_CONNS} koneksi fisik</span>
					</div>

					<div class="tel-card">
						<span class="tel-lbl">Koneksi Fisik ke PostgreSQL</span>
						<div class="tel-val mono">{physicalConnsUsed} / {MAX_PHYSICAL_POSTGRES_CONNS}</div>
						<span class="tel-sub">{poolMode === 'DIRECT' ? '1 Client = 1 Postgres Process' : 'Multiplexed via PgBouncer Pool'}</span>
					</div>

					<div class="tel-card" class:tel-bad={ramUsageMb > 2000}>
						<span class="tel-lbl">Estimasi Konsumsi RAM Koneksi</span>
						<div class="tel-val mono">{ramUsageMb} MB</div>
						<span class="tel-sub">10 MB per physical connection process</span>
					</div>

					<div class="tel-card" class:tel-bad={errorRatePct > 0}>
						<span class="tel-lbl">Error Rate (Connection Refused)</span>
						<div class="tel-val mono">{errorRatePct}%</div>
						<span class="tel-sub">Client gagal mendapatkan socket DB</span>
					</div>
				</div>

				<div class="explanation-box">
					<h4 class="exp-title">
						{poolMode === 'PGBOUNCER_TRANSACTION' ? '✅ Mengapa PgBouncer Begitu Efisien?' : '❌ Mengapa Direct Connection Gagal di Skala Serverless?'}
					</h4>
					<p class="exp-text">
						{poolMode === 'PGBOUNCER_TRANSACTION'
							? `Dengan PgBouncer mode transaction pooling, ${concurrentClients} serverless client yang antre dilayani hanya dengan ${physicalConnsUsed} koneksi fisik ke PostgreSQL. Begitu transaksi SQL selesai (~2ms), koneksi langsung diserahkan ke client berikutnya. RAM server tetap stabil di ${ramUsageMb} MB tanpa risiko crash OOM.`
							: `Setiap client serverless mempertahankan koneksi idle. ${concurrentClients} client mencoba membuka ${concurrentClients} proses di PostgreSQL, melampaui max_connections (${MAX_PHYSICAL_POSTGRES_CONNS}) sehingga PostgreSQL menolak transaksi baru dengan error "FATAL: remaining connection slots are reserved for non-replication superuser connections".`}
					</p>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 4: CQRS MATRIX -->
	{#if activeTab === 'cqrs-matrix'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🗺️ CQRS & Storage Scaling Decision Wizard</h3>
					<span class="badge-accent">WHEN TO SEPARATE READ & WRITE</span>
				</div>
				<p class="card-desc">
					CQRS (Command Query Responsibility Segregation) sering diterapkan secara berlebihan (*premature optimization*). Jawab parameter di bawah untuk mengetahui apakah arsitektur Anda benar-benar membutuhkan CQRS atau cukup PostgreSQL standar.
				</p>

				<div class="wizard-inputs">
					<div class="wiz-field">
						<label class="lbl">
							Rasio Read vs Write: <strong class="mono">{readRatio}% Read / {100 - readRatio}% Write</strong>
						</label>
						<input type="range" min="50" max="99" step="1" class="slider" bind:value={readRatio} />
					</div>

					<div class="wiz-field">
						<label class="lbl">Karakteristik & Kompleksitas Query Baca:</label>
						<select class="sel-input" bind:value={queryComplexity}>
							<option value="simple">Query Standar (Lookup by ID, pagination sederhana, filter normal)</option>
							<option value="heavy_search">Heavy Aggregation / Full-Text Search (Search bar, dashboard analitik real-time)</option>
							<option value="event_sourced">Event-Sourced Ledger (Rekam jejak keuangan immutable, saldo dihitung dari event)</option>
						</select>
					</div>

					<div class="wiz-field check-field">
						<label class="chk-lbl">
							<input type="checkbox" bind:checked={multiRegion} />
							<span>Aplikasi dideploy Multi-Region (Latency read global &lt; 50ms di seluruh benua)</span>
						</label>
					</div>
				</div>

				<!-- Recommendation Result -->
				<div class="rec-hero">
					<div class="rec-head">
						<span class="rec-tag mono">{recommendedArch.badge}</span>
						<h3 class="rec-title">{recommendedArch.name}</h3>
					</div>
					<div class="rec-block">
						<span class="rec-sub-lbl">Alasan Teknis:</span>
						<p class="rec-p">{recommendedArch.reason}</p>
					</div>
					<div class="rec-block">
						<span class="rec-sub-lbl">Trade-off & Harga Arsitektur:</span>
						<p class="rec-p rec-tradeoff">{recommendedArch.tradeoff}</p>
					</div>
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
		transition: all 0.15s;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.tab-content {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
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
		margin: 0 0 1rem;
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

	.selector-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.btn-sel {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-sel.active-sel {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.profile-hero {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.25rem;
	}

	.hero-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.hero-name {
		font-size: 1.15rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.badge-risk {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.risk-zero { background: #dcfce7; color: #166534; }
	.risk-low { background: #fef9c3; color: #854d0e; }
	.risk-extreme { background: #fee2e2; color: #991b1b; }

	.hero-desc {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0 0 1rem;
		line-height: 1.45;
	}

	.metric-ribbon {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
		gap: 0.85rem;
	}

	.m-item {
		background: #ffffff;
		border: 1px solid #e2e8f0;
		border-radius: 6px;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.m-lbl {
		font-size: 0.68rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.m-val {
		font-size: 0.95rem;
		color: #1e3a5f;
	}

	.gen-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
	}

	.gen-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.85rem;
	}

	.gen-lbl {
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-gen {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.samples-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.empty-hint {
		font-size: 0.8rem;
		color: #a0aec0;
		text-align: center;
		padding: 1.5rem;
	}

	.sample-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 0.85rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.sample-meta {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.badge-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.sample-ts {
		font-size: 0.72rem;
		color: #718096;
	}

	.sample-val {
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	/* TAB 2: REPLICATION */
	.cluster-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.node-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.node-crashed {
		background: #fff5f5;
		border-color: #fca5a5;
	}

	.node-leader {
		border-color: #2d7a4f;
		box-shadow: 0 0 0 2px #2d7a4f22;
	}

	.node-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.node-badge {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.node-primary { background: #1e3a5f; color: #ffffff; }
	.node-replica { background: #e2e8f0; color: #4a5568; }

	.node-status {
		font-size: 0.7rem;
		font-weight: 700;
		color: #166534;
	}

	.status-lag { color: #b45309; }

	.node-body {
		text-align: center;
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.35rem;
	}

	.node-icon { font-size: 2.2rem; }
	.node-title { font-size: 0.95rem; font-weight: 800; color: #1e3a5f; }
	.node-lsn { font-size: 0.8rem; font-weight: 700; background: #ffffff; padding: 0.25rem 0.5rem; border-radius: 4px; border: 1px solid #cbd5e0; }
	.node-lag { font-size: 0.72rem; color: #2d7a4f; }
	.node-lag.bad { color: #a63d40; font-weight: 700; }
	.node-role-desc { font-size: 0.72rem; color: #718096; }

	.actions-panel {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.btn-action {
		border: none;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.act-write { background: #1e3a5f; color: #ffffff; }
	.act-lag { background: #b8860b; color: #ffffff; }
	.act-crash { background: #a63d40; color: #ffffff; }
	.act-failover { background: #2d7a4f; color: #ffffff; }
	.act-reset { background: #64748b; color: #ffffff; }

	.fence-toggle-bar {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		margin-bottom: 1rem;
	}

	.toggle-lbl {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.82rem;
		cursor: pointer;
	}

	.fence-sub {
		font-size: 0.72rem;
		color: #718096;
	}

	.split-brain-alert {
		background: #fee2e2;
		border: 1px solid #f87171;
		color: #991b1b;
		padding: 0.85rem 1rem;
		border-radius: 6px;
		font-size: 0.82rem;
		margin-bottom: 1rem;
		line-height: 1.45;
	}

	.console-box {
		background: #1e293b;
		color: #f1f5f9;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.console-title {
		font-size: 0.7rem;
		color: #94a3b8;
		margin-bottom: 0.4rem;
	}

	.console-lines {
		font-size: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.c-line { color: #38bdf8; }

	/* TAB 3: PGBOUNCER */
	.controls-row {
		display: flex;
		flex-wrap: wrap;
		gap: 1.5rem;
		margin-bottom: 1.25rem;
	}

	.ctrl-group {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.slider-group { flex: 1; min-width: 280px; }

	.btn-switch {
		display: flex;
		gap: 0.35rem;
	}

	.btn-sw {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-sw.sw-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.slider { width: 100%; cursor: pointer; }

	.telemetry-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.tel-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.tel-bad {
		background: #fff5f5;
		border-color: #fca5a5;
	}

	.tel-lbl {
		font-size: 0.68rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.tel-val {
		font-size: 1.2rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.tel-bad .tel-val { color: #991b1b; }

	.tel-sub {
		font-size: 0.7rem;
		color: #a0aec0;
	}

	.explanation-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.exp-title {
		font-size: 0.9rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.exp-text {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	/* TAB 4: CQRS */
	.wizard-inputs {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.wiz-field {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.sel-input {
		padding: 0.5rem 0.75rem;
		font-size: 0.85rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #f8f6f1;
		color: #1e3a5f;
	}

	.chk-lbl {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.85rem;
		font-weight: 600;
		cursor: pointer;
	}

	.rec-hero {
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.rec-tag {
		font-size: 0.7rem;
		font-weight: 800;
		color: #38bdf8;
		letter-spacing: 0.5px;
	}

	.rec-title {
		font-size: 1.35rem;
		font-weight: 800;
		margin: 0.25rem 0 0;
	}

	.rec-block {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.rec-sub-lbl {
		font-size: 0.72rem;
		font-weight: 700;
		color: #94a3b8;
		text-transform: uppercase;
	}

	.rec-p {
		font-size: 0.85rem;
		line-height: 1.5;
		margin: 0;
		color: #e2e8f0;
	}

	.rec-tradeoff {
		color: #fde047;
	}

	.lbl { font-size: 0.72rem; font-weight: 700; color: #718096; }
	.mono { font-family: monospace; }
</style>
