<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'dag-orchestrator' | 'stream-window' | 'schema-registry' | 'quality-gate';
	let activeTab = $state<ActiveTab>('dag-orchestrator');

	// ==========================================
	// TAB 1: DAG WORKFLOW ORCHESTRATOR (Airflow)
	// ==========================================
	type TaskStatus = 'PENDING' | 'RUNNING' | 'SUCCESS' | 'FAILED' | 'UPSTREAM_FAILED';

	interface DagTask {
		id: string;
		name: string;
		operator: string;
		status: TaskStatus;
		deps: string[]; // upstream task IDs
		retriesLeft: number;
	}

	let dagTasks = $state<DagTask[]>([
		{ id: 'extract_db', name: 'Extract Postgres OLTP', operator: 'PostgresToS3Operator', status: 'PENDING', deps: [], retriesLeft: 2 },
		{ id: 'extract_s3', name: 'Extract Clickstream Logs', operator: 'S3PrefixSensor', status: 'PENDING', deps: [], retriesLeft: 2 },
		{ id: 'cleanse_dedup', name: 'Cleanse & Deduplicate', operator: 'SparkSubmitOperator', status: 'PENDING', deps: ['extract_db', 'extract_s3'], retriesLeft: 2 },
		{ id: 'dbt_transform', name: 'dbt Model Aggregations', operator: 'DbtRunOperator', status: 'PENDING', deps: ['cleanse_dedup'], retriesLeft: 2 },
		{ id: 'load_warehouse', name: 'Load into Snowflake', operator: 'SnowflakeCopyOperator', status: 'PENDING', deps: ['dbt_transform'], retriesLeft: 2 },
	]);

	let isDagRunning = $state(false);
	let injectFailCleanse = $state(false);

	async function runDagPipeline() {
		if (isDagRunning) return;
		isDagRunning = true;

		// Reset all
		dagTasks.forEach((t) => (t.status = 'PENDING'));
		addToast('🚀 Airflow DAG execution dimulai!', 'info');

		// Phase 1: Source extraction in parallel
		dagTasks[0].status = 'RUNNING';
		dagTasks[1].status = 'RUNNING';
		await new Promise((r) => setTimeout(r, 700));
		dagTasks[0].status = 'SUCCESS';
		dagTasks[1].status = 'SUCCESS';

		// Phase 2: Cleanse & Dedup
		dagTasks[2].status = 'RUNNING';
		await new Promise((r) => setTimeout(r, 800));

		if (injectFailCleanse) {
			dagTasks[2].status = 'FAILED';
			// Upstream failures propagate
			dagTasks[3].status = 'UPSTREAM_FAILED';
			dagTasks[4].status = 'UPSTREAM_FAILED';
			addToast('❌ Task cleanse_dedup gagal (Out of Memory)! Downstream tasks ditandai UPSTREAM_FAILED.', 'error');
			isDagRunning = false;
			return;
		}

		dagTasks[2].status = 'SUCCESS';

		// Phase 3: dbt Transform
		dagTasks[3].status = 'RUNNING';
		await new Promise((r) => setTimeout(r, 700));
		dagTasks[3].status = 'SUCCESS';

		// Phase 4: Snowflake Load
		dagTasks[4].status = 'RUNNING';
		await new Promise((r) => setTimeout(r, 700));
		dagTasks[4].status = 'SUCCESS';

		isDagRunning = false;
		addToast('🎉 DAG Pipeline selesai 100% dengan status SUCCESS!', 'success');
	}

	function resetDag() {
		isDagRunning = false;
		injectFailCleanse = false;
		dagTasks.forEach((t) => (t.status = 'PENDING'));
		addToast('Status DAG di-reset ke kondisi awal.', 'info');
	}

	// ==========================================
	// TAB 2: STREAMING WINDOW & WATERMARK (Flink)
	// ==========================================
	interface StreamEvent {
		id: string;
		eventTime: number; // relative second
		watermarkAtArrival: number;
		value: number;
		status: 'PROCESSED' | 'LATE_DROPPED' | 'LATE_QUARANTINE';
	}

	let currentWatermarkLag = $state(10); // 10s lag
	let streamClock = $state(45); // simulated clock in seconds
	let calculatedWatermark = $derived(Math.max(0, streamClock - currentWatermarkLag));

	let streamEvents = $state<StreamEvent[]>([
		{ id: 'evt_1', eventTime: 42, watermarkAtArrival: 32, value: 120, status: 'PROCESSED' },
		{ id: 'evt_2', eventTime: 38, watermarkAtArrival: 32, value: 250, status: 'PROCESSED' },
		{ id: 'evt_3', eventTime: 18, watermarkAtArrival: 32, value: 95, status: 'LATE_QUARANTINE' },
	]);

	function emitStreamEvent(isLate = false) {
		streamClock += 5;
		const eventTime = isLate ? streamClock - 25 : streamClock - 2;
		const wm = calculatedWatermark;
		const isDropped = eventTime < wm;

		const newEvt: StreamEvent = {
			id: `evt_${Date.now().toString().slice(-4)}`,
			eventTime,
			watermarkAtArrival: wm,
			value: Math.floor(Math.random() * 500) + 50,
			status: isDropped ? 'LATE_QUARANTINE' : 'PROCESSED',
		};

		streamEvents = [newEvt, ...streamEvents.slice(0, 7)];
		if (isDropped) {
			addToast(`⚠️ Late Event terdeteksi (T=${eventTime}s < WM=${wm}s)! Dialihkan ke Dead Letter Quarantine.`, 'warning');
		} else {
			addToast(`Event streaming diterima tepat waktu (T=${eventTime}s ≥ WM=${wm}s).`, 'success');
		}
	}

	// ==========================================
	// TAB 3: SCHEMA REGISTRY & EVOLUTION (Avro)
	// ==========================================
	type CompatibilityMode = 'BACKWARD' | 'FORWARD' | 'FULL';
	let selectedCompat = $state<CompatibilityMode>('BACKWARD');

	interface SchemaField {
		name: string;
		type: string;
		hasDefault: boolean;
		defaultVal?: string;
	}

	let proposedChanges = $state([
		{ name: 'discount_code', type: 'string', hasDefault: true, defaultVal: 'NONE', breaking: false, desc: 'Optional field dengan default value' },
		{ name: 'merchant_uuid', type: 'string', hasDefault: false, defaultVal: '', breaking: true, desc: 'Required field tanpa default value (Breaking Old Readers!)' },
	]);

	// ==========================================
	// TAB 4: DATA QUALITY GATES (dbt / Great Expectations)
	// ==========================================
	interface RawRecord {
		id: number;
		userId: string | null;
		amount: number;
		country: string;
		validationErrors: string[];
	}

	let rawBatch = $state<RawRecord[]>([
		{ id: 101, userId: 'usr_alpha', amount: 250000, country: 'ID', validationErrors: [] },
		{ id: 102, userId: null, amount: 150000, country: 'SG', validationErrors: ['User ID NULL (not_null failed)'] },
		{ id: 103, userId: 'usr_beta', amount: -45000, country: 'MY', validationErrors: ['Negative amount (positive_amount failed)'] },
		{ id: 104, userId: 'usr_gamma', amount: 80000, country: 'XX', validationErrors: ['Invalid ISO-3166 code (valid_country failed)'] },
		{ id: 105, userId: 'usr_delta', amount: 320000, country: 'ID', validationErrors: [] },
	]);

	let cleanRecords = $derived(rawBatch.filter((r) => r.validationErrors.length === 0));
	let quarantineRecords = $derived(rawBatch.filter((r) => r.validationErrors.length > 0));
</script>

<svelte:head>
	<title>Data Pipeline & Stream Processing Studio | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🏗️ DATA ENGINEERING · AIRFLOW DAG · FLINK STREAMING · DBT QUALITY</div>
	</div>

	<header class="header">
		<div class="header-pre">DATA PLATFORM · STREAMING ARCHITECTURE · ETL ORCHESTRATION</div>
		<h1 class="page-title">Data Pipeline & Stream Studio</h1>
		<p class="page-subtitle">
			Simulasi komprehensif arsitektur Data Engineering modern: orkestrasi <strong>DAG Workflow (Apache Airflow / Dagster)</strong>, windowing & toleransi keterlambatan data via <strong>Flink Watermarking</strong>, kompatibilitas <strong>Schema Evolution (Avro)</strong>, dan filter data kotor via <strong>dbt Data Quality Gates</strong>.
		</p>
	</header>

	<!-- Tab Navigation -->
	<div class="tabs-bar">
		<button
			type="button"
			class="tab-btn"
			class:tab-active={activeTab === 'dag-orchestrator'}
			onclick={() => activeTab = 'dag-orchestrator'}
		>
			🔄 1. DAG Orchestrator (Airflow)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:tab-active={activeTab === 'stream-window'}
			onclick={() => activeTab = 'stream-window'}
		>
			🌊 2. Streaming & Watermark (Flink)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:tab-active={activeTab === 'schema-registry'}
			onclick={() => activeTab = 'schema-registry'}
		>
			📐 3. Schema Registry (Avro)
		</button>
		<button
			type="button"
			class="tab-btn"
			class:tab-active={activeTab === 'quality-gate'}
			onclick={() => activeTab = 'quality-gate'}
		>
			🛡️ 4. Data Quality Gate (dbt)
		</button>
	</div>

	<!-- TAB 1: AIRFLOW DAG ORCHESTRATOR -->
	{#if activeTab === 'dag-orchestrator'}
		<div class="card">
			<div class="card-head">
				<div>
					<h3 class="card-title">Directed Acyclic Graph (DAG) Execution Matrix</h3>
					<p class="card-desc">Visualisasi dependensi task ETL. Task hilir hanya akan berjalan bila seluruh upstream dependencies berstatus <code>SUCCESS</code>.</p>
				</div>
				<div class="ctrl-group">
					<label class="toggle-lbl">
						<input type="checkbox" bind:checked={injectFailCleanse} />
						Injeksi Kegagalan Cleanse (OOM)
					</label>
					<button type="button" class="btn-primary" onclick={runDagPipeline} disabled={isDagRunning}>
						{isDagRunning ? '⏳ Menjalankan DAG...' : '▶️ Trigger DAG Run'}
					</button>
					<button type="button" class="btn-secondary" onclick={resetDag} disabled={isDagRunning}>
						🔄 Reset
					</button>
				</div>
			</div>

			<!-- DAG Graph Visualizer -->
			<div class="dag-pipeline">
				{#each dagTasks as task, idx}
					<div class="dag-node" class:node-running={task.status === 'RUNNING'} class:node-success={task.status === 'SUCCESS'} class:node-failed={task.status === 'FAILED'} class:node-upstream-failed={task.status === 'UPSTREAM_FAILED'}>
						<div class="node-hdr">
							<span class="node-id mono">#{idx + 1} {task.id}</span>
							<span class="status-badge mono">{task.status}</span>
						</div>
						<div class="node-name">{task.name}</div>
						<div class="node-op mono">{task.operator}</div>
						{#if task.deps.length > 0}
							<div class="node-deps mono">deps: [{task.deps.join(', ')}]</div>
						{/if}
					</div>
					{#if idx < dagTasks.length - 1}
						<div class="dag-arrow">↓</div>
					{/if}
				{/each}
			</div>
		</div>
	{/if}

	<!-- TAB 2: STREAMING WINDOW & WATERMARK -->
	{#if activeTab === 'stream-window'}
		<div class="grid-2">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">Watermark & Event-Time Engine</h3>
					<span class="badge-accent">APACHE FLINK</span>
				</div>
				<p class="card-desc">
					Watermark ($W = \max(T_{'{'}event{'}'}) - \Delta t$) menentukan kapan window ditutup untuk kalkulasi agregasi. Data yang tiba setelah watermark dilempar ke Dead Letter Queue (DLQ).
				</p>

				<div class="watermark-metrics mono">
					<div class="metric-card">
						<span class="m-lbl">SIMULATED STREAM CLOCK:</span>
						<strong class="m-val">{streamClock}s</strong>
					</div>
					<div class="metric-card">
						<span class="m-lbl">ALLOWED LATENESS LAG:</span>
						<strong class="m-val">{currentWatermarkLag}s</strong>
					</div>
					<div class="metric-card">
						<span class="m-lbl">CURRENT WATERMARK (WM):</span>
						<strong class="m-val val-wm">{calculatedWatermark}s</strong>
					</div>
				</div>

				<div class="stream-actions">
					<button type="button" class="btn-primary" onclick={() => emitStreamEvent(false)}>
						⏱️ Kirim Event Tepat Waktu (In-Time)
					</button>
					<button type="button" class="btn-action-warn" onclick={() => emitStreamEvent(true)}>
						🐢 Kirim Late Event (Lagging 25s)
					</button>
				</div>
			</div>

			<!-- Stream Events Log -->
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">Event Ingestion Feed</h3>
					<span class="badge-accent">{streamEvents.length} Recent Events</span>
				</div>
				<div class="table-wrap">
					<table class="data-table mono">
						<thead>
							<tr>
								<th>Event ID</th>
								<th>Event Time</th>
								<th>WM at Arrival</th>
								<th>Action Taken</th>
							</tr>
						</thead>
						<tbody>
							{#each streamEvents as evt}
								<tr>
									<td><strong>{evt.id}</strong></td>
									<td>{evt.eventTime}s</td>
									<td>{evt.watermarkAtArrival}s</td>
									<td>
										<span class="action-pill" class:act-pass={evt.status === 'PROCESSED'} class:act-quarantine={evt.status === 'LATE_QUARANTINE'}>
											{evt.status}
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

	<!-- TAB 3: SCHEMA REGISTRY -->
	{#if activeTab === 'schema-registry'}
		<div class="card">
			<div class="card-head">
				<div>
					<h3 class="card-title">Avro / Protobuf Schema Compatibility Checker</h3>
					<p class="card-desc">Uji kompatibilitas evolusi skema data lake. Backward compatibility menjamin konsumen dengan skema lama tetap mampu membaca payload baru.</p>
				</div>
				<div class="compat-selector">
					<label class="lbl">Compatibility Mode:</label>
					<span class="badge-accent mono">{selectedCompat}</span>
				</div>
			</div>

			<div class="grid-2">
				<div class="schema-box">
					<h4 class="schema-title">Base Schema v1 (Production)</h4>
					<pre class="code-pre mono">{`{
  "type": "record",
  "name": "OrderEvent",
  "fields": [
    { "name": "order_id", "type": "long" },
    { "name": "user_id", "type": "string" },
    { "name": "amount", "type": "double" }
  ]
}`}</pre>
				</div>

				<div class="schema-box">
					<h4 class="schema-title">Proposed Evolutions (v2 Candidates)</h4>
					<div class="evolutions-list">
						{#each proposedChanges as prop}
							<div class="evol-item" class:evol-breaking={prop.breaking}>
								<div class="evol-top">
									<span class="evol-name mono">+{prop.name}: {prop.type}</span>
									<span class="evol-tag" class:tag-breaking={prop.breaking} class:tag-safe={!prop.breaking}>
										{prop.breaking ? 'BREAKING (REJECTED)' : 'COMPATIBLE (APPROVED)'}
									</span>
								</div>
								<p class="evol-desc">{prop.desc}</p>
								<div class="evol-detail mono">
									Default: {prop.hasDefault ? `"${prop.defaultVal}"` : 'NONE (Missing)'}
								</div>
							</div>
						{/each}
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 4: DATA QUALITY GATE (dbt) -->
	{#if activeTab === 'quality-gate'}
		<div class="grid-2">
			<!-- Clean Records -->
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">✅ Target Warehouse (Clean Data)</h3>
					<span class="badge-accent">{cleanRecords.length} Rows</span>
				</div>
				<p class="card-desc">Baris data yang lolos seluruh test assertif (<code>not_null</code>, <code>positive_amount</code>, <code>iso_country</code>) siap dianalisis tim BI.</p>

				<table class="data-table mono">
					<thead>
						<tr>
							<th>ID</th>
							<th>User ID</th>
							<th>Amount (IDR)</th>
							<th>Country</th>
						</tr>
					</thead>
					<tbody>
						{#each cleanRecords as row}
							<tr>
								<td>{row.id}</td>
								<td>{row.userId}</td>
								<td>{row.amount.toLocaleString('id-ID')}</td>
								<td><span class="tag-country">{row.country}</span></td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>

			<!-- Quarantine Bucket -->
			<div class="card card-quarantine">
				<div class="card-head">
					<h3 class="card-title title-quarantine">🚨 S3 Error Quarantine / DLQ</h3>
					<span class="badge-quarantine">{quarantineRecords.length} Diverted Rows</span>
				</div>
				<p class="card-desc">Baris rusak yang dibelokkan secara otomatis untuk diinvestigasi oleh Data Engineer tanpa menghentikan pipeline produksi.</p>

				<table class="data-table mono">
					<thead>
						<tr>
							<th>ID</th>
							<th>Payload</th>
							<th>Failed Quality Assertion</th>
						</tr>
					</thead>
					<tbody>
						{#each quarantineRecords as row}
							<tr>
								<td>{row.id}</td>
								<td>{row.userId ?? 'null'} · {row.amount}</td>
								<td>
									{#each row.validationErrors as err}
										<span class="err-pill">{err}</span>
									{/each}
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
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

	.tabs-bar {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.tab-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1rem;
		margin-bottom: 1rem;
		flex-wrap: wrap;
	}

	.card-title {
		font-size: 1.1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.card-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0;
	}

	.ctrl-group {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		flex-wrap: wrap;
	}

	.toggle-lbl {
		font-size: 0.75rem;
		font-weight: 700;
		color: #991b1b;
		display: flex;
		align-items: center;
		gap: 0.35rem;
		cursor: pointer;
	}

	.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-secondary {
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-action-warn {
		background: #d97706;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	/* DAG visualizer */
	.dag-pipeline {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.5rem;
		padding: 1rem 0;
	}

	.dag-node {
		width: 100%;
		max-width: 600px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		transition: all 0.2s ease;
	}

	.node-running {
		border-color: #3b82f6;
		background: #eff6ff;
		box-shadow: 0 0 0 2px rgba(59, 130, 246, 0.2);
	}

	.node-success {
		border-color: #22c55e;
		background: #f0fdf4;
	}

	.node-failed {
		border-color: #ef4444;
		background: #fef2f2;
	}

	.node-upstream-failed {
		border-color: #f97316;
		background: #fff7ed;
		opacity: 0.75;
	}

	.node-hdr {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.25rem;
	}

	.node-id { font-size: 0.72rem; color: #718096; font-weight: 700; }
	.status-badge { font-size: 0.65rem; font-weight: 800; padding: 0.15rem 0.4rem; border-radius: 3px; background: #e2e8f0; color: #475569; }
	.node-running .status-badge { background: #bfdbfe; color: #1e40af; }
	.node-success .status-badge { background: #bbf7d0; color: #166534; }
	.node-failed .status-badge { background: #fecaca; color: #991b1b; }
	.node-upstream-failed .status-badge { background: #fed7aa; color: #9a3412; }

	.node-name { font-size: 0.9rem; font-weight: 700; color: #1e3a5f; }
	.node-op { font-size: 0.7rem; color: #64748b; margin-top: 0.15rem; }
	.node-deps { font-size: 0.68rem; color: #b8860b; margin-top: 0.2rem; }

	.dag-arrow { font-size: 1.1rem; color: #94a3b8; font-weight: bold; }

	/* Grid & Metrics */
	.grid-2 {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 850px) {
		.grid-2 { grid-template-columns: 1fr; }
	}

	.watermark-metrics {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.5rem;
		margin: 1rem 0;
	}

	.metric-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.m-lbl { font-size: 0.6rem; color: #718096; font-weight: 700; }
	.m-val { font-size: 1.1rem; color: #1e3a5f; }
	.val-wm { color: #d97706; }

	.stream-actions {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.table-wrap { overflow-x: auto; }

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.75rem;
	}

	.data-table th, .data-table td {
		padding: 0.55rem 0.65rem;
		border-bottom: 1px solid #ded8cc;
		text-align: left;
	}

	.data-table th { background: #f8f6f1; color: #1e3a5f; }

	.action-pill { font-size: 0.65rem; font-weight: 800; padding: 0.15rem 0.4rem; border-radius: 3px; }
	.act-pass { background: #dcfce7; color: #166534; }
	.act-quarantine { background: #fee2e2; color: #991b1b; }

	.tag-country { background: #f1f5f9; border: 1px solid #cbd5e1; padding: 0.1rem 0.35rem; border-radius: 3px; font-weight: 700; }

	.card-quarantine { border-color: #fca5a5; background: #fffdfd; }
	.title-quarantine { color: #991b1b; }
	.badge-quarantine { font-size: 0.68rem; font-weight: 800; background: #fee2e2; color: #991b1b; padding: 0.2rem 0.5rem; border-radius: 4px; }
	.err-pill { background: #fee2e2; color: #991b1b; font-size: 0.65rem; padding: 0.15rem 0.35rem; border-radius: 3px; display: inline-block; }

	/* Schema styles */
	.schema-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.schema-title { font-size: 0.85rem; font-weight: 700; color: #1e3a5f; margin: 0 0 0.5rem; }
	.code-pre { background: #1e293b; color: #f1f5f9; padding: 0.75rem; border-radius: 4px; font-size: 0.75rem; margin: 0; line-height: 1.4; }

	.evolutions-list { display: flex; flex-direction: column; gap: 0.75rem; }
	.evol-item {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem;
	}
	.evol-breaking { border-color: #f87171; }
	.evol-top { display: flex; justify-content: space-between; align-items: center; margin-bottom: 0.2rem; }
	.evol-name { font-size: 0.78rem; font-weight: 800; color: #1e3a5f; }
	.evol-tag { font-size: 0.65rem; font-weight: 800; padding: 0.1rem 0.35rem; border-radius: 3px; }
	.tag-safe { background: #dcfce7; color: #166534; }
	.tag-breaking { background: #fee2e2; color: #991b1b; }
	.evol-desc { font-size: 0.75rem; color: #4a5568; margin: 0 0 0.25rem; }
	.evol-detail { font-size: 0.68rem; color: #718096; }

	.badge-accent {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.mono { font-family: monospace; }
</style>
