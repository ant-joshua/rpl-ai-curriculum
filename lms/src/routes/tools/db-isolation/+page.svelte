<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type IsolationLevel = 'READ_UNCOMMITTED' | 'READ_COMMITTED' | 'REPEATABLE_READ' | 'SERIALIZABLE';
	type AnomalyType = 'DIRTY_READ' | 'NON_REPEATABLE_READ' | 'PHANTOM_READ' | 'WRITE_SKEW';

	let currentLevel = $state<IsolationLevel>('READ_COMMITTED');
	let selectedAnomaly = $state<AnomalyType>('DIRTY_READ');
	let currentStep = $state(0);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	interface StepTimeline {
		step: number;
		tx: 'Tx 1' | 'Tx 2';
		sql: string;
		description: string;
		outcome: string;
	}

	interface AnomalyScenario {
		title: string;
		description: string;
		initialState: string;
		steps: StepTimeline[];
		permittedIn: IsolationLevel[];
		preventionMechanism: string;
	}

	const SCENARIOS: Record<AnomalyType, AnomalyScenario> = {
		DIRTY_READ: {
			title: 'Dirty Read (Membaca Data Belum Di-commit)',
			description: 'Transaksi 1 membaca perubahan baris yang ditulis Transaksi 2, sebelum Transaksi 2 di-commit. Jika Transaksi 2 ROLLBACK, Transaksi 1 telah memproses data palsu/fiktif.',
			initialState: 'Tabel accounts: id=1, balance=1000',
			steps: [
				{
					step: 1,
					tx: 'Tx 2',
					sql: 'BEGIN;\nUPDATE accounts SET balance = 500 WHERE id = 1;',
					description: 'Tx 2 mengurangi saldo dari 1000 ke 500 (belum di-commit).',
					outcome: 'Row modified in Tx2 private buffer.',
				},
				{
					step: 2,
					tx: 'Tx 1',
					sql: 'BEGIN;\nSELECT balance FROM accounts WHERE id = 1;',
					description: 'Tx 1 membaca saldo akun id 1.',
					outcome: 'BACA DIRTY: Membaca 500 (pada READ UNCOMMITTED) atau 1000 (pada level lain via MVCC snapshot).',
				},
				{
					step: 3,
					tx: 'Tx 2',
					sql: 'ROLLBACK;',
					description: 'Tx 2 gagal/batal dan melakukan rollback. Saldo resmi tetap 1000.',
					outcome: 'Perubahan saldo 500 hangus.',
				},
				{
					step: 4,
					tx: 'Tx 1',
					sql: 'COMMIT;',
					description: 'Tx 1 selesai dengan kesimpulan saldo akun adalah 500 (Data Corruption jika dirty read diizinkan).',
					outcome: 'Tx 1 commit.',
				},
			],
			permittedIn: ['READ_UNCOMMITTED'],
			preventionMechanism: 'Read Committed ke atas menggunakan MVCC Snapshot atau Shared Lock (S-Lock) yang mencegah pembacaan uncommitted dirty pages.',
		},
		NON_REPEATABLE_READ: {
			title: 'Non-Repeatable Read / Fuzzy Read',
			description: 'Transaksi 1 membaca baris yang sama dua kali dalam satu transaksi, namun mendapatkan nilai berbeda karena Transaksi 2 melakukan UPDATE dan COMMIT di sela-selanya.',
			initialState: 'Tabel products: id=44, price=20000',
			steps: [
				{
					step: 1,
					tx: 'Tx 1',
					sql: 'BEGIN;\nSELECT price FROM products WHERE id = 44;',
					description: 'Tx 1 membaca harga produk.',
					outcome: 'Tx 1 membaca price = 20000.',
				},
				{
					step: 2,
					tx: 'Tx 2',
					sql: 'BEGIN;\nUPDATE products SET price = 25000 WHERE id = 44;\nCOMMIT;',
					description: 'Tx 2 mengubah harga dan langsung commit.',
					outcome: 'Database commit price baru = 25000.',
				},
				{
					step: 3,
					tx: 'Tx 1',
					sql: 'SELECT price FROM products WHERE id = 44;',
					description: 'Tx 1 membaca ulang baris yang sama untuk kalkulasi diskon.',
					outcome: 'Jika READ COMMITTED: membaca 25000 (Non-repeatable!). Jika REPEATABLE READ: tetap membaca 20000 (konsisten snapshot awal).',
				},
				{
					step: 4,
					tx: 'Tx 1',
					sql: 'COMMIT;',
					description: 'Tx 1 commit.',
					outcome: 'Transaksi selesai.',
				},
			],
			permittedIn: ['READ_UNCOMMITTED', 'READ_COMMITTED'],
			preventionMechanism: 'Repeatable Read membuat MVCC Read View persisten saat query pertama dimulai, sehingga pembacaan ulang selalu melihat snapshot point-in-time yang identik.',
		},
		PHANTOM_READ: {
			title: 'Phantom Read (Kemunculan Baris Baru Fiktif)',
			description: 'Transaksi 1 mengeksekusi range query (contoh: WHERE age > 30). Transaksi 2 meng-INSERT baris baru yang memenuhi kriteria tersebut. Saat Tx 1 mengulang query, baris baru ("phantom") tiba-tiba muncul.',
			initialState: 'Tabel users: 2 user dengan status "VIP" (Alice, Bob)',
			steps: [
				{
					step: 1,
					tx: 'Tx 1',
					sql: 'BEGIN;\nSELECT count(*) FROM users WHERE status = "VIP";',
					description: 'Tx 1 menghitung jumlah akun VIP.',
					outcome: 'Tx 1 mendapatkan hasil count = 2.',
				},
				{
					step: 2,
					tx: 'Tx 2',
					sql: 'BEGIN;\nINSERT INTO users (name, status) VALUES ("Charlie", "VIP");\nCOMMIT;',
					description: 'Tx 2 mendaftarkan user baru VIP dan commit.',
					outcome: 'Row Charlie masuk ke tabel.',
				},
				{
					step: 3,
					tx: 'Tx 1',
					sql: 'SELECT count(*) FROM users WHERE status = "VIP";',
					description: 'Tx 1 menjalankan query count ulang sebelum membagi kuota reward.',
					outcome: 'Pada SERIALIZABLE: count tetap 2 (atau Tx2 terblokir Predicate/Gap Lock). Pada level lain: count berubah jadi 3 (Phantom Row!).',
				},
				{
					step: 4,
					tx: 'Tx 1',
					sql: 'COMMIT;',
					description: 'Tx 1 selesai.',
					outcome: 'Tx 1 commit.',
				},
			],
			permittedIn: ['READ_UNCOMMITTED', 'READ_COMMITTED', 'REPEATABLE_READ'],
			preventionMechanism: 'Serializable menerapkan Gap Locks / Next-Key Locks atau Serializable Snapshot Isolation (SSI) untuk mengunci rentang indeks agar baris baru tidak bisa disisipkan.',
		},
		WRITE_SKEW: {
			title: 'Write Skew (Pelanggaran Invarian Konkurensi)',
			description: 'Dua transaksi membaca dataset yang sama, masing-masing membuat update pada baris berbeda yang disjoint namun secara kolektif melanggar business constraint (misal: "Minimal 1 dokter harus jaga on-call malam ini").',
			initialState: 'Tabel doctors: Dr. Smith (on_call=true), Dr. Jones (on_call=true). Invarian: SUM(on_call) >= 1.',
			steps: [
				{
					step: 1,
					tx: 'Tx 1',
					sql: 'BEGIN; -- Dr. Smith ingin cuti\nSELECT count(*) FROM doctors WHERE on_call = true; -- Hasil: 2',
					description: 'Tx 1 memeriksa apakah ada >= 2 dokter on-call.',
					outcome: 'Validasi lolos (ada 2 dokter jaga).',
				},
				{
					step: 2,
					tx: 'Tx 2',
					sql: 'BEGIN; -- Dr. Jones ingin cuti\nSELECT count(*) FROM doctors WHERE on_call = true; -- Hasil: 2',
					description: 'Tx 2 bersamaan memeriksa apakah ada >= 2 dokter on-call.',
					outcome: 'Validasi lolos (ada 2 dokter jaga).',
				},
				{
					step: 3,
					tx: 'Tx 1',
					sql: 'UPDATE doctors SET on_call = false WHERE name = "Smith";\nCOMMIT;',
					description: 'Tx 1 mematikan status on-call Dr. Smith.',
					outcome: 'Smith cuti. Sisa Jones (1 dokter on-call).',
				},
				{
					step: 4,
					tx: 'Tx 2',
					sql: 'UPDATE doctors SET on_call = false WHERE name = "Jones";\nCOMMIT;',
					description: 'Tx 2 mematikan status on-call Dr. Jones.',
					outcome: 'Jones cuti. Sisa 0 dokter! INVARIAN HOSPITAL HANCUR.',
				},
			],
			permittedIn: ['READ_UNCOMMITTED', 'READ_COMMITTED', 'REPEATABLE_READ'],
			preventionMechanism: 'Hanya SERIALIZABLE (atau SELECT ... FOR UPDATE manual) yang dapat mendeteksi rw-anti-dependency cycle dan membatalkan salah satu transaksi dengan error 40001 (Serialization Failure).',
		},
	};

	let activeScenario = $derived(SCENARIOS[selectedAnomaly]);
	let isAnomalyPermitted = $derived(activeScenario.permittedIn.includes(currentLevel));

	function nextStep() {
		if (currentStep < activeScenario.steps.length - 1) {
			currentStep++;
		}
	}

	function prevStep() {
		if (currentStep > 0) {
			currentStep--;
		}
	}

	function resetStepper() {
		currentStep = 0;
	}
</script>

<svelte:head>
	<title>Database Isolation Levels & Anomaly Sandbox | NextWork</title>
</svelte:head>

<div class="db-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🛡️ ACID CONCURRENCY CONTROL</div>
	</div>

	<header class="header">
		<div class="header-pre">ANSI SQL-92 · SERIALIZABLE SNAPSHOT ISOLATION · MVCC</div>
		<h1 class="page-title">Database Isolation Levels & Anomaly Sandbox</h1>
		<p class="page-subtitle">
			Uji coba secara interaktif bagaimana 4 level isolasi transaksi database (<strong>Read Uncommitted</strong>, <strong>Read Committed</strong>, <strong>Repeatable Read</strong>, dan <strong>Serializable</strong>) memblokir atau membiarkan bug data seperti <strong>Dirty Read</strong>, <strong>Fuzzy Read</strong>, <strong>Phantom Read</strong>, dan <strong>Write Skew</strong>.
		</p>
	</header>

	<!-- Selector Toolbar -->
	<div class="selector-card">
		<div class="selector-group">
			<label class="group-label">PILIH ISOLATION LEVEL:</label>
			<div class="level-pills">
				<button
					type="button"
					class="pill-btn"
					class:active-pill={currentLevel === 'READ_UNCOMMITTED'}
					onclick={() => { currentLevel = 'READ_UNCOMMITTED'; resetStepper(); }}
				>
					Read Uncommitted
				</button>
				<button
					type="button"
					class="pill-btn"
					class:active-pill={currentLevel === 'READ_COMMITTED'}
					onclick={() => { currentLevel = 'READ_COMMITTED'; resetStepper(); }}
				>
					Read Committed
				</button>
				<button
					type="button"
					class="pill-btn"
					class:active-pill={currentLevel === 'REPEATABLE_READ'}
					onclick={() => { currentLevel = 'REPEATABLE_READ'; resetStepper(); }}
				>
					Repeatable Read
				</button>
				<button
					type="button"
					class="pill-btn"
					class:active-pill={currentLevel === 'SERIALIZABLE'}
					onclick={() => { currentLevel = 'SERIALIZABLE'; resetStepper(); }}
				>
					Serializable
				</button>
			</div>
		</div>

		<div class="selector-group">
			<label class="group-label">PILIH ANOMALI KONKURENSI:</label>
			<div class="level-pills">
				<button
					type="button"
					class="pill-btn pill-anomaly"
					class:active-pill={selectedAnomaly === 'DIRTY_READ'}
					onclick={() => { selectedAnomaly = 'DIRTY_READ'; resetStepper(); }}
				>
					Dirty Read
				</button>
				<button
					type="button"
					class="pill-btn pill-anomaly"
					class:active-pill={selectedAnomaly === 'NON_REPEATABLE_READ'}
					onclick={() => { selectedAnomaly = 'NON_REPEATABLE_READ'; resetStepper(); }}
				>
					Non-Repeatable Read
				</button>
				<button
					type="button"
					class="pill-btn pill-anomaly"
					class:active-pill={selectedAnomaly === 'PHANTOM_READ'}
					onclick={() => { selectedAnomaly = 'PHANTOM_READ'; resetStepper(); }}
				>
					Phantom Read
				</button>
				<button
					type="button"
					class="pill-btn pill-anomaly"
					class:active-pill={selectedAnomaly === 'WRITE_SKEW'}
					onclick={() => { selectedAnomaly = 'WRITE_SKEW'; resetStepper(); }}
				>
					Write Skew
				</button>
			</div>
		</div>
	</div>

	<!-- Verdict Banner -->
	<div
		class="verdict-banner"
		class:banner-vulnerable={isAnomalyPermitted}
		class:banner-safe={!isAnomalyPermitted}
	>
		<div class="verdict-icon">
			{isAnomalyPermitted ? '⚠️' : '🛡️'}
		</div>
		<div class="verdict-content">
			<div class="verdict-title">
				{isAnomalyPermitted
					? `ANOMALI TERJADI: ${currentLevel} mengizinkan ${selectedAnomaly.replace('_', ' ')}!`
					: `TERLINDUNGI: ${currentLevel} berhasil mencegah ${selectedAnomaly.replace('_', ' ')}!`}
			</div>
			<div class="verdict-desc">
				{activeScenario.preventionMechanism}
			</div>
		</div>
	</div>

	<!-- Interactive Stepper Timeline -->
	<div class="stepper-card">
		<div class="stepper-header">
			<div>
				<h3 class="card-title">{activeScenario.title}</h3>
				<span class="initial-state mono">{activeScenario.initialState}</span>
			</div>
			<div class="stepper-controls">
				<button
					type="button"
					class="btn-step"
					disabled={currentStep === 0}
					onclick={prevStep}
				>
					◀ Step Sebelumnya
				</button>
				<span class="step-counter mono">Step {currentStep + 1} / {activeScenario.steps.length}</span>
				<button
					type="button"
					class="btn-step"
					disabled={currentStep === activeScenario.steps.length - 1}
					onclick={nextStep}
				>
					Step Berikutnya ▶
				</button>
			</div>
		</div>

		<div class="timeline-container">
			{#each activeScenario.steps as s, idx}
				<div
					class="step-item"
					class:step-active={idx === currentStep}
					class:step-past={idx < currentStep}
				>
					<div class="step-badge mono">T{s.step}</div>
					<div class="step-card">
						<div class="step-top">
							<span class="step-tx tx-{s.tx.toLowerCase().replace(' ', '')}">{s.tx}</span>
							<span class="step-desc">{s.description}</span>
						</div>
						<pre class="sql-box mono">{s.sql}</pre>
						{#if idx <= currentStep}
							<div class="outcome-box">
								<span class="outcome-label">Engine Evaluation:</span> {s.outcome}
							</div>
						{/if}
					</div>
				</div>
			{/each}
		</div>
	</div>

	<!-- ANSI SQL Matrix Comparison -->
	<div class="matrix-card">
		<h3 class="card-title">📊 ANSI SQL-92 Standard Anomaly Matrix</h3>
		<table class="matrix-table">
			<thead>
				<tr>
					<th>Isolation Level</th>
					<th>Dirty Read</th>
					<th>Non-Repeatable Read</th>
					<th>Phantom Read</th>
					<th>Write Skew</th>
				</tr>
			</thead>
			<tbody>
				<tr class:row-active={currentLevel === 'READ_UNCOMMITTED'}>
					<td class="bold">Read Uncommitted</td>
					<td class="bad">BISA TERJADI</td>
					<td class="bad">BISA TERJADI</td>
					<td class="bad">BISA TERJADI</td>
					<td class="bad">BISA TERJADI</td>
				</tr>
				<tr class:row-active={currentLevel === 'READ_COMMITTED'}>
					<td class="bold">Read Committed (Default PG/Oracle)</td>
					<td class="good">Dicegah</td>
					<td class="bad">BISA TERJADI</td>
					<td class="bad">BISA TERJADI</td>
					<td class="bad">BISA TERJADI</td>
				</tr>
				<tr class:row-active={currentLevel === 'REPEATABLE_READ'}>
					<td class="bold">Repeatable Read (Default MySQL InnoDB)</td>
					<td class="good">Dicegah</td>
					<td class="good">Dicegah</td>
					<td class="bad">BISA TERJADI*</td>
					<td class="bad">BISA TERJADI</td>
				</tr>
				<tr class:row-active={currentLevel === 'SERIALIZABLE'}>
					<td class="bold">Serializable (Full Isolation / SSI)</td>
					<td class="good">Dicegah</td>
					<td class="good">Dicegah</td>
					<td class="good">Dicegah</td>
					<td class="good">Dicegah</td>
				</tr>
			</tbody>
		</table>
		<div class="matrix-footnote">
			* Catatan: MySQL InnoDB Repeatable Read mencegah sebagian besar Phantom Read pada non-locking read via MVCC Read View, namun ANSI standard tetap mengklasifikasikannya sebagai rentan kecuali menggunakan Locking Read atau Serializable.
		</div>
	</div>
</div>

<style>
	.db-page {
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

	.selector-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.selector-group {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.group-label {
		font-size: 0.7rem;
		font-weight: 800;
		color: #718096;
		letter-spacing: 0.5px;
	}

	.level-pills {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.pill-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
		transition: all 0.15s;
	}

	.pill-btn.active-pill {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.pill-anomaly.active-pill {
		background: #b8860b;
		border-color: #b8860b;
	}

	.verdict-banner {
		display: flex;
		align-items: flex-start;
		gap: 1rem;
		padding: 1rem 1.25rem;
		border-radius: 8px;
		margin-bottom: 1.5rem;
		border: 1px solid;
	}

	.banner-vulnerable {
		background: #fff5f5;
		border-color: #feb2b2;
	}

	.banner-safe {
		background: #f0fff4;
		border-color: #9ae6b4;
	}

	.verdict-icon {
		font-size: 1.6rem;
		line-height: 1;
	}

	.verdict-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.banner-vulnerable .verdict-title {
		color: #c53030;
	}

	.banner-safe .verdict-title {
		color: #276749;
	}

	.verdict-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.45;
	}

	.stepper-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.stepper-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #edf2f7;
		padding-bottom: 0.85rem;
		margin-bottom: 1.25rem;
	}

	.card-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.initial-state {
		font-size: 0.75rem;
		color: #718096;
		background: #f7fafc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		border: 1px solid #e2e8f0;
	}

	.stepper-controls {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.btn-step {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-step:disabled {
		opacity: 0.4;
		cursor: not-allowed;
	}

	.step-counter {
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
	}

	.timeline-container {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.step-item {
		display: flex;
		gap: 0.85rem;
		opacity: 0.5;
		transition: all 0.2s;
	}

	.step-item.step-active {
		opacity: 1;
	}

	.step-item.step-past {
		opacity: 0.85;
	}

	.step-badge {
		width: 32px;
		height: 32px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		flex-shrink: 0;
	}

	.step-active .step-badge {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.step-card {
		flex: 1;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.step-active .step-card {
		background: #ffffff;
		border-color: #1e3a5f;
		box-shadow: 0 0 0 1px #1e3a5f;
	}

	.step-top {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		margin-bottom: 0.5rem;
	}

	.step-tx {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.tx-tx1 { background: #e0f2fe; color: #0369a1; }
	.tx-tx2 { background: #fef3c7; color: #92400e; }

	.step-desc {
		font-size: 0.8rem;
		font-weight: 600;
		color: #2d3748;
	}

	.sql-box {
		margin: 0 0 0.5rem;
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.6rem 0.8rem;
		border-radius: 4px;
		font-size: 0.75rem;
		line-height: 1.4;
	}

	.outcome-box {
		font-size: 0.75rem;
		color: #4a5568;
		background: #edf2f7;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		border-left: 3px solid #1e3a5f;
	}

	.outcome-label {
		font-weight: 700;
		color: #1e3a5f;
	}

	.matrix-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.matrix-table {
		width: 100%;
		border-collapse: collapse;
		margin-top: 0.75rem;
		font-size: 0.78rem;
	}

	.matrix-table th {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.6rem;
		text-align: left;
		font-weight: 700;
		color: #1e3a5f;
	}

	.matrix-table td {
		border: 1px solid #ded8cc;
		padding: 0.6rem;
	}

	.matrix-table tr.row-active {
		background: #f0f7ff;
		font-weight: 700;
	}

	.bold { font-weight: 700; color: #1e3a5f; }
	.bad { color: #c53030; font-weight: 700; }
	.good { color: #276749; font-weight: 700; }

	.matrix-footnote {
		font-size: 0.7rem;
		color: #718096;
		margin-top: 0.75rem;
		line-height: 1.4;
	}

	.mono { font-family: monospace; }
</style>
