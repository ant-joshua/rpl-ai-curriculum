<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type MigrationPattern = 'NAIVE_LOCKING' | 'EXPAND_CONTRACT';
	let selectedPattern = $state<MigrationPattern>('EXPAND_CONTRACT');

	// Simulation State
	type ExpandContractPhase =
		| 'PHASE_0_ORIGINAL'
		| 'PHASE_1_EXPAND_COLUMN'
		| 'PHASE_2_DUAL_WRITE'
		| 'PHASE_3_BACKFILL_DATA'
		| 'PHASE_4_SWITCH_READS'
		| 'PHASE_5_CONTRACT_DROP_OLD';

	let currentPhase = $state<ExpandContractPhase>('PHASE_0_ORIGINAL');

	interface UserRow {
		id: number;
		full_name: string; // Old column
		first_name: string | null; // New column A
		last_name: string | null; // New column B
		syncStatus: 'SYNCED' | 'UNMIGRATED' | 'DUAL_WRITTEN';
	}

	let sampleRows = $state<UserRow[]>([
		{ id: 101, full_name: 'Ant Joshua', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
		{ id: 102, full_name: 'Budi Santoso', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
		{ id: 103, full_name: 'Citra Dewi', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
		{ id: 104, full_name: 'Dimas Pratama', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
		{ id: 105, full_name: 'Eka Lestari', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
	]);

	let isSimulating = $state(false);
	let backfillProgressPct = $state(0);
	let outageSeconds = $state(0);
	let appAvailabilityPct = $state(100);

	function advancePhase(phase: ExpandContractPhase) {
		currentPhase = phase;
		if (phase === 'PHASE_1_EXPAND_COLUMN') {
			sampleRows = sampleRows.map((r) => ({ ...r, first_name: null, last_name: null }));
			addToast('Phase 1: ALTER TABLE ADD COLUMN first_name, last_name NULLABLE dieksekusi (0ms table lock).', 'success');
		} else if (phase === 'PHASE_2_DUAL_WRITE') {
			addToast('Phase 2: App v2 dideploy! Setiap INSERT/UPDATE baru otomatis menulis ke old & new columns.', 'info');
		} else if (phase === 'PHASE_3_BACKFILL_DATA') {
			isSimulating = true;
			backfillProgressPct = 0;
			const interval = setInterval(() => {
				backfillProgressPct += 25;
				const unmigrated = sampleRows.filter((r) => r.syncStatus === 'UNMIGRATED');
				if (unmigrated.length > 0) {
					const target = unmigrated[0];
					const parts = target.full_name.split(' ');
					target.first_name = parts[0];
					target.last_name = parts.slice(1).join(' ') || '';
					target.syncStatus = 'SYNCED';
				}
				if (backfillProgressPct >= 100) {
					clearInterval(interval);
					isSimulating = false;
					addToast('Phase 3: Backfill 100% tuntas tanpa blocking transaksi live!', 'success');
				}
			}, 400);
		} else if (phase === 'PHASE_4_SWITCH_READS') {
			addToast('Phase 4: App v3 dideploy! Query SELECT membaca langsung dari first_name & last_name.', 'success');
		} else if (phase === 'PHASE_5_CONTRACT_DROP_OLD') {
			addToast('Phase 5: Contract selesai! Kolom full_name di-drop dengan aman.', 'success');
		}
	}

	function simulateNaiveOutage() {
		isSimulating = true;
		appAvailabilityPct = 0;
		outageSeconds = 48;
		setTimeout(() => {
			isSimulating = false;
			addToast('BENCANA: Database terkunci selama 48 detik! 10.000 request user timeout 504 Gateway Error.', 'error');
		}, 1500);
	}

	function resetMigration() {
		currentPhase = 'PHASE_0_ORIGINAL';
		backfillProgressPct = 0;
		outageSeconds = 0;
		appAvailabilityPct = 100;
		sampleRows = [
			{ id: 101, full_name: 'Ant Joshua', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
			{ id: 102, full_name: 'Budi Santoso', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
			{ id: 103, full_name: 'Citra Dewi', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
			{ id: 104, full_name: 'Dimas Pratama', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
			{ id: 105, full_name: 'Eka Lestari', first_name: null, last_name: null, syncStatus: 'UNMIGRATED' },
		];
		addToast('Simulator di-reset.', 'info');
	}
</script>

<svelte:head>
	<title>Zero-Downtime Database Migration Lab | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">📦 ZERO-DOWNTIME · EXPAND & CONTRACT · POSTGRES DDL</div>
	</div>

	<header class="header">
		<div class="header-pre">DATABASE REFACTORING · HIGH TRAFFIC MIGRATION · NO LOCKING</div>
		<h1 class="page-title">Zero-Downtime Database Migration Lab</h1>
		<p class="page-subtitle">
			Simulasi refaktor skema database tabel 50 juta baris: membedakan <strong>Naive DDL Lock Outage</strong> vs metodologi <strong>Expand & Contract (Parallel Run)</strong> dengan dual-writing dan throttled asynchronous backfill.
		</p>
	</header>

	<!-- Pattern Choice -->
	<div class="pattern-selector">
		<button
			type="button"
			class="btn-pat"
			class:pat-active={selectedPattern === 'EXPAND_CONTRACT'}
			onclick={() => selectedPattern = 'EXPAND_CONTRACT'}
		>
			🛡️ Expand & Contract Pattern (Zero Downtime)
		</button>
		<button
			type="button"
			class="btn-pat"
			class:pat-active={selectedPattern === 'NAIVE_LOCKING'}
			onclick={() => selectedPattern = 'NAIVE_LOCKING'}
		>
			💥 Naive Direct ALTER TABLE (Exclusive Lock)
		</button>
	</div>

	{#if selectedPattern === 'NAIVE_LOCKING'}
		<div class="card card-danger">
			<div class="card-head">
				<h3 class="card-title">💥 Naive Anti-Pattern: Direct Column Rename / Non-Null Backfill</h3>
				<span class="badge-danger">ACCESS EXCLUSIVE LOCK</span>
			</div>
			<p class="card-desc">
				Mengeksekusi perintah <code>ALTER TABLE users RENAME COLUMN full_name TO first_name;</code> atau menambahkan kolom baru bertipe <code>NOT NULL DEFAULT complex_calc()</code> di PostgreSQL menuntut <strong>AccessExclusiveLock</strong>. Semua transaksi live `SELECT`, `INSERT`, `UPDATE` terhenti total!
			</p>

			<div class="ddl-box mono">
				-- ☠️ ANTI-PATTERN MENGUNCI DATABASE:<br />
				ALTER TABLE users ADD COLUMN first_name VARCHAR(100) NOT NULL;<br />
				UPDATE users SET first_name = split_part(full_name, ' ', 1); -- SCAN SELURUH 50M BARIS!
			</div>

			<div class="action-row">
				<button type="button" class="btn-lock" onclick={simulateNaiveOutage}>
					💣 Jalankan Naive DDL di Produksi
				</button>
			</div>

			{#if outageSeconds > 0}
				<div class="outage-report">
					<div class="outage-title mono">🚨 PRODUCTION OUTAGE REPORT:</div>
					<div class="outage-stat">
						<span>Total Downtime: <strong>{outageSeconds} Detik</strong></span>
						<span>API Error Rate: <strong class="val-bad">100% (504 Gateway Timeout)</strong></span>
					</div>
					<p class="outage-p">Koneksi PostgreSQL habis (Connection Pool Exhaustion) karena ratusan web worker mengantre menunggu lock tabel dilepaskan.</p>
				</div>
			{/if}
		</div>
	{:else}
		<!-- Expand & Contract Flow -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">🛡️ Expand & Contract 5-Phase Zero-Downtime Pipeline</h3>
				<span class="badge-accent">RECOMMENDED INDUSTRY STANDARD</span>
			</div>
			<p class="card-desc">
				Teknik memecah migrasi breaking-change menjadi 5 tahapan yang kompatibel dengan versi aplikasi sebelum dan sesudah deploy.
			</p>

			<!-- 5 Phase Stepper -->
			<div class="stepper-pipeline">
				<button
					type="button"
					class="p-step"
					class:p-active={currentPhase === 'PHASE_1_EXPAND_COLUMN'}
					onclick={() => advancePhase('PHASE_1_EXPAND_COLUMN')}
				>
					<span class="p-num mono">1. EXPAND</span>
					<span class="p-txt">Add Column NULLABLE</span>
				</button>

				<button
					type="button"
					class="p-step"
					class:p-active={currentPhase === 'PHASE_2_DUAL_WRITE'}
					onclick={() => advancePhase('PHASE_2_DUAL_WRITE')}
				>
					<span class="p-num mono">2. DUAL WRITE</span>
					<span class="p-txt">Deploy App v2</span>
				</button>

				<button
					type="button"
					class="p-step"
					class:p-active={currentPhase === 'PHASE_3_BACKFILL_DATA'}
					onclick={() => advancePhase('PHASE_3_BACKFILL_DATA')}
				>
					<span class="p-num mono">3. BACKFILL</span>
					<span class="p-txt">Async Throttled Worker</span>
				</button>

				<button
					type="button"
					class="p-step"
					class:p-active={currentPhase === 'PHASE_4_SWITCH_READS'}
					onclick={() => advancePhase('PHASE_4_SWITCH_READS')}
				>
					<span class="p-num mono">4. SWITCH READS</span>
					<span class="p-txt">Deploy App v3</span>
				</button>

				<button
					type="button"
					class="p-step"
					class:p-active={currentPhase === 'PHASE_5_CONTRACT_DROP_OLD'}
					onclick={() => advancePhase('PHASE_5_CONTRACT_DROP_OLD')}
				>
					<span class="p-num mono">5. CONTRACT</span>
					<span class="p-txt">Drop Old Column</span>
				</button>
			</div>

			<!-- Backfill progress bar -->
			{#if currentPhase === 'PHASE_3_BACKFILL_DATA' || backfillProgressPct > 0}
				<div class="progress-bar-wrap">
					<div class="prog-meta">
						<span class="prog-lbl mono">ASYNCHRONOUS BACKFILL WORKER (Chunk Size: 1000 rows):</span>
						<span class="prog-val mono">{backfillProgressPct}%</span>
					</div>
					<div class="prog-track">
						<div class="prog-fill" style="width: {backfillProgressPct}%;"></div>
					</div>
				</div>
			{/if}

			<!-- Live Table Schema Preview -->
			<div class="table-preview-wrap">
				<div class="preview-head">
					<span class="preview-title mono">DATABASE LIVE ROWS PREVIEW:</span>
					<button type="button" class="btn-reset" onclick={resetMigration}>🔄 Reset Table</button>
				</div>

				<table class="db-table mono">
					<thead>
						<tr>
							<th>id</th>
							<th>full_name (Old)</th>
							<th>first_name (New A)</th>
							<th>last_name (New B)</th>
							<th>Status</th>
						</tr>
					</thead>
					<tbody>
						{#each sampleRows as row}
							<tr>
								<td>{row.id}</td>
								<td class:col-faded={currentPhase === 'PHASE_5_CONTRACT_DROP_OLD'}>
									{currentPhase === 'PHASE_5_CONTRACT_DROP_OLD' ? '[DROPPED]' : row.full_name}
								</td>
								<td class:col-highlight={row.first_name !== null}>
									{row.first_name ?? 'NULL'}
								</td>
								<td class:col-highlight={row.last_name !== null}>
									{row.last_name ?? 'NULL'}
								</td>
								<td>
									<span class="row-status stat-{row.syncStatus.toLowerCase()}">{row.syncStatus}</span>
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

	.pattern-selector {
		display: flex;
		gap: 0.6rem;
		margin-bottom: 1.5rem;
	}

	.btn-pat {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 1.1rem;
		font-size: 0.85rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-pat.pat-active {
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

	.card-danger {
		border-color: #fca5a5;
		background: #fff5f5;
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

	.badge-danger {
		font-size: 0.68rem;
		font-weight: 800;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.ddl-box {
		background: #1e293b;
		color: #f1f5f9;
		padding: 1rem;
		border-radius: 6px;
		font-size: 0.8rem;
		line-height: 1.5;
		margin-bottom: 1rem;
	}

	.btn-lock {
		background: #a63d40;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.6rem 1.25rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.outage-report {
		margin-top: 1.25rem;
		background: #fee2e2;
		border: 1px solid #f87171;
		border-radius: 6px;
		padding: 1rem;
	}

	.outage-title { font-size: 0.78rem; font-weight: 800; color: #991b1b; margin-bottom: 0.5rem; }
	.outage-stat { display: flex; gap: 1.5rem; font-size: 0.85rem; margin-bottom: 0.5rem; }
	.val-bad { color: #dc2626; font-weight: 800; }
	.outage-p { font-size: 0.8rem; margin: 0; color: #7f1d1d; }

	/* Stepper Pipeline */
	.stepper-pipeline {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
		gap: 0.6rem;
		margin-bottom: 1.5rem;
	}

	.p-step {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
		text-align: left;
		cursor: pointer;
	}

	.p-active {
		border-color: #1e3a5f;
		background: #1e3a5f;
		color: #ffffff;
	}

	.p-active .p-num { color: #38bdf8; }
	.p-active .p-txt { color: #ffffff; }

	.p-num { font-size: 0.68rem; font-weight: 800; color: #1e3a5f; }
	.p-txt { font-size: 0.78rem; font-weight: 700; color: #4a5568; }

	/* Progress */
	.progress-bar-wrap {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.5rem;
	}

	.prog-meta {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		font-weight: 700;
		margin-bottom: 0.35rem;
	}

	.prog-track {
		height: 8px;
		background: #e2e8f0;
		border-radius: 4px;
		overflow: hidden;
	}

	.prog-fill {
		height: 100%;
		background: #2d7a4f;
		transition: width 0.3s;
	}

	/* Table Preview */
	.table-preview-wrap {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.preview-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.preview-title { font-size: 0.72rem; font-weight: 800; color: #718096; }

	.btn-reset {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.25rem 0.6rem;
		font-size: 0.72rem;
		font-weight: 700;
		cursor: pointer;
	}

	.db-table {
		width: 100%;
		border-collapse: collapse;
		background: #ffffff;
		font-size: 0.8rem;
	}

	.db-table th, .db-table td {
		border: 1px solid #ded8cc;
		padding: 0.5rem 0.75rem;
		text-align: left;
	}

	.db-table th { background: #f1f5f9; color: #1e3a5f; font-weight: 700; }
	.col-highlight { color: #2d7a4f; font-weight: 700; }
	.col-faded { color: #a0aec0; text-decoration: line-through; }

	.row-status {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.stat-unmigrated { background: #fee2e2; color: #991b1b; }
	.stat-synced { background: #dcfce7; color: #166534; }

	.mono { font-family: monospace; }
</style>
