<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type RelayMechanism = 'POLLING_PUBLISHER' | 'CDC_DEBEZIUM';
	let selectedRelay = $state<RelayMechanism>('CDC_DEBEZIUM');

	// Simulation states
	interface OutboxRecord {
		id: string;
		aggregateId: string;
		eventType: string;
		payload: string;
		status: 'PENDING' | 'PUBLISHED' | 'PROCESSED';
		createdAt: string;
	}

	interface OrderRecord {
		id: string;
		customer: string;
		totalAmount: number;
		status: 'PENDING_PAYMENT' | 'CONFIRMED';
	}

	let orders = $state<OrderRecord[]>([
		{ id: 'ord_101', customer: 'Ant Joshua', totalAmount: 1500000, status: 'CONFIRMED' },
		{ id: 'ord_102', customer: 'Budi Santoso', totalAmount: 450000, status: 'CONFIRMED' },
	]);

	let outbox = $state<OutboxRecord[]>([
		{
			id: 'evt_901',
			aggregateId: 'ord_101',
			eventType: 'OrderCreated',
			payload: '{"order_id":"ord_101","amount":1500000}',
			status: 'PROCESSED',
			createdAt: '10:00:01',
		},
		{
			id: 'evt_902',
			aggregateId: 'ord_102',
			eventType: 'OrderCreated',
			payload: '{"order_id":"ord_102","amount":450000}',
			status: 'PROCESSED',
			createdAt: '10:00:15',
		},
	]);

	let kafkaTopic = $state<string[]>([
		'[Kafka] Event ord_101 published -> consumer notification sent',
		'[Kafka] Event ord_102 published -> consumer notification sent',
	]);

	let processedEventIds = $state<Set<string>>(new Set(['evt_901', 'evt_902']));

	let isDualWriteBroken = $state(false);
	let dbCpuLoad = $state(4); // percentage

	// Add order via Transactional Outbox
	function createOrderWithOutbox() {
		const newId = 'ord_' + (100 + orders.length + 1);
		const newEvtId = 'evt_' + (900 + outbox.length + 1);
		const now = new Date().toTimeString().split(' ')[0];

		// Atomic ACID Transaction in DB:
		orders.push({
			id: newId,
			customer: 'Pelanggan #' + (orders.length + 1),
			totalAmount: 750000,
			status: 'CONFIRMED',
		});

		const newEvent: OutboxRecord = {
			id: newEvtId,
			aggregateId: newId,
			eventType: 'OrderCreated',
			payload: JSON.stringify({ order_id: newId, amount: 750000 }),
			status: 'PENDING',
			createdAt: now,
		};
		outbox.push(newEvent);

		addToast(`ACID Commit: Order ${newId} dan Outbox Event ${newEvtId} tersimpan aman di PostgreSQL!`, 'success');

		// Trigger relay
		if (selectedRelay === 'CDC_DEBEZIUM') {
			relayViaCDC(newEvent);
		} else {
			simulatePollingPublisher();
		}
	}

	// Simulation: Naive Dual Write Failure (Anti-Pattern)
	function simulateDualWriteDisaster() {
		isDualWriteBroken = true;
		const newId = 'ord_HAZARD_' + Math.floor(Math.random() * 1000);
		// Step 1: Write DB success
		orders.push({
			id: newId,
			customer: 'Korban Dual-Write',
			totalAmount: 990000,
			status: 'CONFIRMED',
		});

		// Step 2: Crash before Kafka publish!
		setTimeout(() => {
			addToast(`🚨 CRASH: Database commit berhasil (${newId}), tapi koneksi ke Kafka drop! Event HILANG selamanya. Data tidak konsisten.`, 'error');
		}, 300);
	}

	function relayViaCDC(event: OutboxRecord) {
		setTimeout(() => {
			event.status = 'PUBLISHED';
			kafkaTopic.push(`[CDC Debezium] Read WAL LSN offset -> Published ${event.id} (${event.aggregateId}) to topic orders.v1`);
			addToast(`Debezium CDC streaming event ${event.id} ke Kafka dalam 12ms (0 DB load)!`, 'info');

			// Consumer processing with idempotency
			setTimeout(() => {
				consumeEvent(event);
			}, 300);
		}, 200);
	}

	function simulatePollingPublisher() {
		dbCpuLoad = 48; // Spike in DB query load
		setTimeout(() => {
			const pending = outbox.filter((e) => e.status === 'PENDING');
			pending.forEach((evt) => {
				evt.status = 'PUBLISHED';
				kafkaTopic.push(`[Polling Publisher] SELECT ... FOR UPDATE SKIP LOCKED -> Published ${evt.id}`);
			});
			dbCpuLoad = 8;
			addToast('Polling worker memproses batch outbox (DB query spike 48%).', 'warning');

			pending.forEach((evt) => {
				setTimeout(() => consumeEvent(evt), 300);
			});
		}, 500);
	}

	function consumeEvent(event: OutboxRecord) {
		if (processedEventIds.has(event.id)) {
			kafkaTopic.push(`[Idempotent Consumer] SKIP DUPLICATE: Event ${event.id} sudah pernah diproses.`);
			addToast(`Consumer mendeteksi duplicate ${event.id}, diabaikan via Idempotency Key!`, 'info');
			return;
		}

		processedEventIds.add(event.id);
		event.status = 'PROCESSED';
		kafkaTopic.push(`[Consumer Service] Order ${event.aggregateId} diterima -> Kirim Faktur & Invoice.`);
	}

	function triggerDuplicateDelivery() {
		if (outbox.length === 0) return;
		const last = outbox[outbox.length - 1];
		addToast(`Mensimulasikan Kafka network retry: Mengirim ulang event ${last.id}...`, 'warning');
		consumeEvent(last);
	}
</script>

<svelte:head>
	<title>Transactional Outbox & CDC (Debezium / WAL) | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">📬 DUAL-WRITE HAZARD · TRANSACTIONAL OUTBOX · CDC DEBEZIUM</div>
	</div>

	<header class="header">
		<div class="header-pre">EVENT-DRIVEN ARCHITECTURE · EXACTLY-ONCE GUARANTEE · WAL TAILING</div>
		<h1 class="page-title">Transactional Outbox & CDC (Debezium)</h1>
		<p class="page-subtitle">
			Eliminasi <strong>Dual-Write Hazard</strong> pada sistem microservices: simpan event ke dalam tabel outbox lokal dalam 1 transaksi ACID database, lalu stream ke Kafka secara realtime via <strong>Debezium Change Data Capture (Postgres WAL)</strong>.
		</p>
	</header>

	<!-- Strategy Selection & Action Controls -->
	<div class="action-bar">
		<div class="left-group">
			<button
				type="button"
				class="btn-sel"
				class:btn-sel-active={selectedRelay === 'CDC_DEBEZIUM'}
				onclick={() => selectedRelay = 'CDC_DEBEZIUM'}
			>
				⚡ 1. CDC (Debezium + Postgres WAL) [Rekomendasi]
			</button>
			<button
				type="button"
				class="btn-sel"
				class:btn-sel-active={selectedRelay === 'POLLING_PUBLISHER'}
				onclick={() => selectedRelay = 'POLLING_PUBLISHER'}
			>
				🕒 2. Polling Publisher (SKIP LOCKED)
			</button>
		</div>

		<div class="right-group">
			<button type="button" class="btn-action btn-green" onclick={createOrderWithOutbox}>
				➕ Buat Order + Outbox (ACID)
			</button>
			<button type="button" class="btn-action btn-danger" onclick={simulateDualWriteDisaster}>
				💣 Simulasikan Bahaya Dual-Write
			</button>
			<button type="button" class="btn-action btn-blue" onclick={triggerDuplicateDelivery}>
				🔁 Uji Idempotency Consumer
			</button>
		</div>
	</div>

	<!-- System Architecture Dashboard -->
	<div class="grid-three">
		<!-- Column 1: PostgreSQL ACID Tables -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">🗄️ PostgreSQL Database</h3>
				<span class="badge-accent">ACID TRANSACTIONS</span>
			</div>
			<p class="card-desc">
				Tabel <code>orders</code> dan <code>outbox_events</code> di-insert dalam single <code>BEGIN...COMMIT</code>. Jika database crash, keduanya rollback bersamaan.
			</p>

			<div class="metric-row">
				<span class="mono lbl-sm">DB CPU Overhead:</span>
				<span class="mono val-sm" class:val-warn={dbCpuLoad > 30}>{dbCpuLoad}%</span>
			</div>

			<!-- Orders Table Preview -->
			<div class="mini-table-title mono">TABLE: orders</div>
			<div class="table-scroll">
				<table class="data-table mono">
					<thead>
						<tr>
							<th>ID</th>
							<th>Customer</th>
							<th>Total</th>
							<th>Status</th>
						</tr>
					</thead>
					<tbody>
						{#each orders as ord}
							<tr>
								<td>{ord.id}</td>
								<td>{ord.customer}</td>
								<td>Rp {ord.totalAmount.toLocaleString('id-ID')}</td>
								<td><span class="tag-status tag-pass">{ord.status}</span></td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>

			<!-- Outbox Table Preview -->
			<div class="mini-table-title mono" style="margin-top: 1rem;">TABLE: outbox_events</div>
			<div class="table-scroll">
				<table class="data-table mono">
					<thead>
						<tr>
							<th>Event ID</th>
							<th>Ref ID</th>
							<th>Status</th>
						</tr>
					</thead>
					<tbody>
						{#each outbox as evt}
							<tr>
								<td>{evt.id}</td>
								<td>{evt.aggregateId}</td>
								<td>
									<span class="tag-status" class:tag-pass={evt.status === 'PROCESSED'} class:tag-warn={evt.status === 'PENDING'} class:tag-pub={evt.status === 'PUBLISHED'}>
										{evt.status}
									</span>
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</div>

		<!-- Column 2: Event Relay / CDC Pipeline -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">🔄 Outbox Relay Engine</h3>
				<span class="badge-accent">{selectedRelay}</span>
			</div>
			<p class="card-desc">
				{#if selectedRelay === 'CDC_DEBEZIUM'}
					<strong>Debezium CDC Engine</strong>: Membaca Postgres Write-Ahead Log (WAL) menggunakan <code>pgoutput</code> plugin. 0 query overhead, latency &lt;15ms.
				{:else}
					<strong>Polling Publisher</strong>: Melakukan query berkala <code>SELECT ... FOR UPDATE SKIP LOCKED</code>. Menyebabkan beban I/O tinggi saat jutaan baris.
				{/if}
			</p>

			<div class="code-explain mono">
				{#if selectedRelay === 'CDC_DEBEZIUM'}
					-- Debezium streaming directly from WAL:<br />
					SLOT: debezium_outbox_slot<br />
					PLUGIN: pgoutput<br />
					STATUS: ACTIVE (LSN 0/1A98C40)<br />
					LAG: 0.8ms
				{:else}
					-- Polling loop executed every 2000ms:<br />
					SELECT * FROM outbox_events<br />
					WHERE status = 'PENDING'<br />
					ORDER BY id ASC<br />
					FOR UPDATE SKIP LOCKED<br />
					LIMIT 100;
				{/if}
			</div>

			<div class="flow-step-box">
				<div class="flow-item">
					<span class="flow-num mono">1</span>
					<span class="flow-txt">Order Service menulis pesanan & event dalam 1 transaksi DB.</span>
				</div>
				<div class="flow-item">
					<span class="flow-num mono">2</span>
					<span class="flow-txt">{selectedRelay === 'CDC_DEBEZIUM' ? 'Debezium menangkap mutasi WAL tanpa query.' : 'Worker polling tabel outbox secara terjadwal.'}</span>
				</div>
				<div class="flow-item">
					<span class="flow-num mono">3</span>
					<span class="flow-txt">Pesan dikirim ke Kafka topic dengan ordering terjamin per partition key.</span>
				</div>
			</div>
		</div>

		<!-- Column 3: Kafka & Idempotent Consumer -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">⚡ Kafka & Idempotent Consumer</h3>
				<span class="badge-accent">DEDUPLICATION</span>
			</div>
			<p class="card-desc">
				Consumer membaca event dan memvalidasi <code>event.id</code> terhadap cache/tabel deduplikasi untuk mencegah double execution jika Kafka melakukan at-least-once retry.
			</p>

			<div class="kafka-stream mono">
				{#each kafkaTopic as log}
					<div class="log-line">{log}</div>
				{/each}
			</div>

			<div class="idempotency-box">
				<div class="idemp-head mono">CONSUMER DEDUP STORE (Processed Events):</div>
				<div class="idemp-tags">
					{#each Array.from(processedEventIds) as id}
						<span class="idemp-badge mono">✓ {id}</span>
					{/each}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.lab-page {
		max-width: 1280px;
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

	.action-bar {
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		align-items: center;
		gap: 0.75rem;
		margin-bottom: 1.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1rem;
	}

	.left-group, .right-group {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.btn-sel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-sel-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.btn-action {
		border: none;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-green { background: #2d7a4f; }
	.btn-danger { background: #a63d40; }
	.btn-blue { background: #0284c7; }

	.grid-three {
		display: grid;
		grid-template-columns: 1.1fr 1fr 1.1fr;
		gap: 1.25rem;
	}

	@media (max-width: 990px) {
		.grid-three { grid-template-columns: 1fr; }
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.card-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.card-desc {
		font-size: 0.8rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 1rem;
	}

	.badge-accent {
		font-size: 0.65rem;
		font-weight: 800;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.metric-row {
		display: flex;
		justify-content: space-between;
		background: #f8f6f1;
		padding: 0.4rem 0.75rem;
		border-radius: 4px;
		margin-bottom: 0.75rem;
	}

	.lbl-sm { font-size: 0.72rem; color: #64748b; font-weight: 700; }
	.val-sm { font-size: 0.78rem; font-weight: 800; color: #1e3a5f; }
	.val-warn { color: #dc2626; }

	.mini-table-title {
		font-size: 0.7rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.3rem;
	}

	.table-scroll {
		overflow-x: auto;
		border: 1px solid #ded8cc;
		border-radius: 4px;
	}

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.72rem;
	}

	.data-table th, .data-table td {
		padding: 0.4rem 0.6rem;
		border-bottom: 1px solid #e2e8f0;
		text-align: left;
	}

	.data-table th { background: #f8f6f1; color: #1e3a5f; }

	.tag-status {
		font-size: 0.62rem;
		font-weight: 800;
		padding: 0.15rem 0.35rem;
		border-radius: 3px;
	}

	.tag-pass { background: #dcfce7; color: #166534; }
	.tag-warn { background: #fef3c7; color: #92400e; }
	.tag-pub { background: #e0f2fe; color: #0369a1; }

	.code-explain {
		background: #1e293b;
		color: #38bdf8;
		border-radius: 6px;
		padding: 0.75rem;
		font-size: 0.72rem;
		line-height: 1.45;
		margin-bottom: 1rem;
	}

	.flow-step-box {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.flow-item {
		display: flex;
		gap: 0.6rem;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem 0.75rem;
	}

	.flow-num {
		background: #1e3a5f;
		color: #ffffff;
		font-size: 0.7rem;
		font-weight: 800;
		width: 20px;
		height: 20px;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		flex-shrink: 0;
	}

	.flow-txt {
		font-size: 0.75rem;
		color: #2d3748;
		line-height: 1.35;
	}

	.kafka-stream {
		background: #1e293b;
		color: #f1f5f9;
		border-radius: 6px;
		padding: 0.75rem;
		font-size: 0.72rem;
		height: 200px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		margin-bottom: 1rem;
	}

	.log-line {
		border-left: 2px solid #38bdf8;
		padding-left: 0.4rem;
		word-break: break-all;
	}

	.idempotency-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
	}

	.idemp-head {
		font-size: 0.68rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.4rem;
	}

	.idemp-tags {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.idemp-badge {
		font-size: 0.68rem;
		background: #dcfce7;
		color: #166534;
		border: 1px solid #86efac;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
	}

	.mono { font-family: monospace; }
</style>
