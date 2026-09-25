<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type SagaPattern = 'ORCHESTRATOR' | 'CHOREOGRAPHY';
	type StepStatus = 'PENDING' | 'EXECUTING' | 'SUCCESS' | 'FAILED' | 'COMPENSATING' | 'COMPENSATED';

	interface SagaStep {
		id: string;
		name: string;
		service: string;
		forwardAction: string;
		compensateAction: string;
		status: StepStatus;
		error?: string;
	}

	let patternType = $state<SagaPattern>('ORCHESTRATOR');
	let failAtStep = $state<string>('inventory'); // 'none' | 'payment' | 'inventory' | 'delivery'
	let isRunning = $state(false);
	let currentExecutionStep = $state(0);
	let sagaResult = $state<'IDLE' | 'COMPLETED' | 'ROLLED_BACK'>('IDLE');

	let steps = $state<SagaStep[]>([
		{
			id: 'order',
			name: 'Create Pending Order',
			service: 'Order Service',
			forwardAction: 'INSERT INTO orders (id, status) VALUES (901, "PENDING")',
			compensateAction: 'UPDATE orders SET status = "CANCELLED" WHERE id = 901',
			status: 'PENDING',
		},
		{
			id: 'payment',
			name: 'Charge Customer Card',
			service: 'Payment Gateway',
			forwardAction: 'POST /v1/charges (amount: 150000 IDR, customer: "cust_44")',
			compensateAction: 'POST /v1/refunds (charge_id: "ch_901")',
			status: 'PENDING',
		},
		{
			id: 'inventory',
			name: 'Reserve Warehouse Stock',
			service: 'Inventory Service',
			forwardAction: 'UPDATE inventory SET stock = stock - 1 WHERE sku = "MACBOOK-M3"',
			compensateAction: 'UPDATE inventory SET stock = stock + 1 WHERE sku = "MACBOOK-M3"',
			status: 'PENDING',
		},
		{
			id: 'delivery',
			name: 'Dispatch Fleet Courier',
			service: 'Logistics Service',
			forwardAction: 'POST /v1/courier/book (origin: "WH-JKT", dest: "CUST-BDG")',
			compensateAction: 'DELETE /v1/courier/booking/901',
			status: 'PENDING',
		},
	]);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	function resetSaga() {
		isRunning = false;
		currentExecutionStep = 0;
		sagaResult = 'IDLE';
		steps = steps.map((s: SagaStep) => ({ ...s, status: 'PENDING', error: undefined }));
	}

	async function executeSaga() {
		resetSaga();
		isRunning = true;
		toast.info(`Memulai eksekusi Saga (${patternType}) untuk Order #901...`);

		// Forward execution phase
		let failedIndex = -1;
		for (let i = 0; i < steps.length; i++) {
			currentExecutionStep = i;
			steps[i].status = 'EXECUTING';
			await new Promise((r) => setTimeout(r, 600));

			if (steps[i].id === failAtStep) {
				failedIndex = i;
				steps[i].status = 'FAILED';
				steps[i].error = `Simulated Failure: [${steps[i].service}] Out of resources / Rejected!`;
				toast.error(`Kegagalan di step ${i + 1} (${steps[i].name})! Memulai alur kompensasi rollback.`);
				break;
			} else {
				steps[i].status = 'SUCCESS';
			}
		}

		// Compensation phase if failed
		if (failedIndex !== -1) {
			await new Promise((r) => setTimeout(r, 500));
			for (let i = failedIndex - 1; i >= 0; i--) {
				currentExecutionStep = i;
				steps[i].status = 'COMPENSATING';
				toast.warning(`Rollback kompensasi pada [${steps[i].service}]...`);
				await new Promise((r) => setTimeout(r, 600));
				steps[i].status = 'COMPENSATED';
			}
			sagaResult = 'ROLLED_BACK';
			isRunning = false;
			toast.info('Saga Rollback tuntas: Semua state microservices kembali konsisten (Eventual Consistency).');
		} else {
			sagaResult = 'COMPLETED';
			isRunning = false;
			toast.success('Saga Transaksi Terdistribusi BERHASIL tuntas 100%!');
		}
	}
</script>

<svelte:head>
	<title>Saga Pattern & Distributed Transaction Coordinator | NextWork</title>
</svelte:head>

<div class="saga-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔄 DISTRIBUTED TRANSACTIONS</div>
	</div>

	<header class="header">
		<div class="header-pre">MICROSERVICES RESILIENCE · DUAL-WRITE ELIMINATION · EVENTUAL CONSISTENCY</div>
		<h1 class="page-title">Saga Pattern & Distributed Transaction Coordinator</h1>
		<p class="page-subtitle">
			Visualisasikan alur <strong>Forward Transactions</strong> dan <strong>Compensating Rollback</strong> pada arsitektur microservices terdistribusi tanpa bergantung pada two-phase commit (2PC) yang lambat.
		</p>
	</header>

	<!-- Config Toolbar -->
	<div class="config-card">
		<div class="config-row">
			<div class="config-item">
				<label class="cfg-lbl">Pola Koordinasi Saga:</label>
				<div class="btn-group">
					<button
						type="button"
						class="btn-toggle"
						class:active={patternType === 'ORCHESTRATOR'}
						onclick={() => patternType = 'ORCHESTRATOR'}
					>
						🎭 Orchestrator (Centralized Manager)
					</button>
					<button
						type="button"
						class="btn-toggle"
						class:active={patternType === 'CHOREOGRAPHY'}
						onclick={() => patternType = 'CHOREOGRAPHY'}
					>
						📢 Choreography (Event Bus Pub/Sub)
					</button>
				</div>
			</div>

			<div class="config-item">
				<label class="cfg-lbl">Injeksi Titik Kegagalan (Fault Injection):</label>
				<select class="cfg-select" bind:value={failAtStep} disabled={isRunning}>
					<option value="none">Tidak Ada Error (Happy Path 100%)</option>
					<option value="payment">Gagal di Pembayaran (Payment Declined)</option>
					<option value="inventory">Gagal di Gudang (Out of Stock)</option>
					<option value="delivery">Gagal di Kurir (No Courier Available)</option>
				</select>
			</div>
		</div>

		<div class="action-bar">
			<button
				type="button"
				class="btn-run"
				disabled={isRunning}
				onclick={executeSaga}
			>
				{isRunning ? '⏳ Sedang Mengeksekusi Saga...' : '🚀 Jalankan Simulasi Saga Terdistribusi'}
			</button>
			<button
				type="button"
				class="btn-reset"
				disabled={isRunning}
				onclick={resetSaga}
			>
				↺ Reset
			</button>
		</div>
	</div>

	<!-- Status Ribbon -->
	<div class="status-ribbon">
		<div class="ribbon-col">
			<span class="r-lbl">Global Saga State</span>
			<span class="r-val" class:res-success={sagaResult === 'COMPLETED'} class:res-rollback={sagaResult === 'ROLLED_BACK'}>
				{sagaResult}
			</span>
		</div>
		<div class="ribbon-col">
			<span class="r-lbl">Execution Pattern</span>
			<span class="r-val mono">{patternType}</span>
		</div>
		<div class="ribbon-col">
			<span class="r-lbl">Total Steps</span>
			<span class="r-val mono">{steps.length} Services</span>
		</div>
		<div class="ribbon-col">
			<span class="r-lbl">Data Consistency Mode</span>
			<span class="r-val mono">EVENTUAL CONSISTENCY (BASE)</span>
		</div>
	</div>

	<!-- Step Flow Visualizer -->
	<div class="flow-card">
		<h3 class="card-title">📦 Pipeline Transaksi Terdistribusi (Microservices)</h3>
		<div class="steps-container">
			{#each steps as step, idx}
				<div
					class="step-card"
					class:step-executing={step.status === 'EXECUTING'}
					class:step-success={step.status === 'SUCCESS'}
					class:step-failed={step.status === 'FAILED'}
					class:step-compensating={step.status === 'COMPENSATING'}
					class:step-compensated={step.status === 'COMPENSATED'}
				>
					<div class="step-badge mono">0{idx + 1}</div>
					<div class="step-body">
						<div class="step-header">
							<div>
								<div class="step-svc mono">{step.service}</div>
								<div class="step-name">{step.name}</div>
							</div>
							<span class="status-pill pill-{step.status.toLowerCase()}">
								{step.status}
							</span>
						</div>

						<div class="code-pair">
							<div class="code-box forward">
								<span class="c-tag">FORWARD TX:</span>
								<code class="mono">{step.forwardAction}</code>
							</div>
							<div class="code-box compensate">
								<span class="c-tag">COMPENSATING TX (ROLLBACK):</span>
								<code class="mono">{step.compensateAction}</code>
							</div>
						</div>

						{#if step.error}
							<div class="error-box mono">
								{step.error}
							</div>
						{/if}
					</div>
				</div>
			{/each}
		</div>
	</div>

	<!-- Architecture Comparison -->
	<div class="arch-card">
		<h3 class="card-title">⚖️ Mengapa Saga Menggantikan 2PC (Two-Phase Commit)?</h3>
		<div class="arch-grid">
			<div class="arch-col">
				<h4 class="col-title bad">❌ Two-Phase Commit (2PC / XA)</h4>
				<ul class="arch-list">
					<li><strong>Blocking Lock:</strong> Database menahan resource lock selama fase Prepare -> Commit, membunuh throughput.</li>
					<li><strong>Single Point of Failure:</strong> Jika Coordinator crash di tengah proses, database participant tergantung menunggu (in-doubt state).</li>
					<li><strong>Incompatible with Modern Cloud:</strong> Tidak dapat bekerja di SaaS pihak ketiga (Stripe, Twilio, Sendgrid) yang tidak punya interface 2PC.</li>
				</ul>
			</div>
			<div class="arch-col">
				<h4 class="col-title good">✅ Saga Pattern</h4>
				<ul class="arch-list">
					<li><strong>Non-Blocking:</strong> Setiap local transaction langsung di-commit ke DB lokal masing-masing tanpa mengunci thread sistem lain.</li>
					<li><strong>Compensating Actions:</strong> Kegagalan diselesaikan secara elegan dengan mengeksekusi fungsi pembalik (refund, restock, cancel).</li>
					<li><strong>Cloud-Native:</strong> Dapat mengintegrasikan API pihak ketiga, event bus Kafka, dan database terpisah secara mulus.</li>
				</ul>
			</div>
		</div>
	</div>
</div>

<style>
	.saga-page {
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

	.config-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.config-row {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1.25rem;
		margin-bottom: 1.25rem;
	}

	.config-item {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.cfg-lbl {
		font-size: 0.72rem;
		font-weight: 800;
		color: #718096;
		text-transform: uppercase;
	}

	.btn-group {
		display: flex;
		gap: 0.5rem;
	}

	.btn-toggle {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-toggle.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.cfg-select {
		padding: 0.5rem 0.75rem;
		font-size: 0.8rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #f8f6f1;
		color: #1e3a5f;
		font-weight: 600;
	}

	.action-bar {
		display: flex;
		gap: 0.75rem;
		border-top: 1px solid #edf2f7;
		padding-top: 1rem;
	}

	.btn-run {
		flex: 1;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.85rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-run:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	.btn-reset {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 1rem;
		font-size: 0.85rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.status-ribbon {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
		gap: 0.75rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.ribbon-col {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.r-lbl {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.r-val {
		font-size: 1rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.res-success { color: #2d7a4f; }
	.res-rollback { color: #b8860b; }

	.flow-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.card-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.steps-container {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.step-card {
		display: flex;
		gap: 1rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		transition: all 0.2s;
	}

	.step-card.step-executing {
		border-color: #3b82f6;
		background: #eff6ff;
		box-shadow: 0 0 0 2px #bfdbfe;
	}

	.step-card.step-success {
		border-color: #2d7a4f;
		background: #f0fff4;
	}

	.step-card.step-failed {
		border-color: #a63d40;
		background: #fff5f5;
	}

	.step-card.step-compensating {
		border-color: #b8860b;
		background: #fffbeb;
		box-shadow: 0 0 0 2px #fde68a;
	}

	.step-card.step-compensated {
		border-color: #718096;
		background: #edf2f7;
		opacity: 0.8;
	}

	.step-badge {
		font-size: 1.1rem;
		font-weight: 800;
		color: #718096;
		width: 36px;
		height: 36px;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		flex-shrink: 0;
	}

	.step-body {
		flex: 1;
	}

	.step-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 0.6rem;
	}

	.step-svc {
		font-size: 0.7rem;
		font-weight: 800;
		color: #1e3a5f;
		text-transform: uppercase;
	}

	.step-name {
		font-size: 0.92rem;
		font-weight: 700;
		color: #2d3748;
	}

	.status-pill {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.pill-pending { background: #e2e8f0; color: #4a5568; }
	.pill-executing { background: #bfdbfe; color: #1e40af; }
	.pill-success { background: #bbf7d0; color: #166534; }
	.pill-failed { background: #fecaca; color: #991b1b; }
	.pill-compensating { background: #fef08a; color: #854d0e; }
	.pill-compensated { background: #e2e8f0; color: #475569; }

	.code-pair {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.code-box {
		font-size: 0.72rem;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		display: flex;
		gap: 0.5rem;
		align-items: center;
	}

	.code-box.forward {
		background: #ffffff;
		border: 1px solid #cbd5e0;
	}

	.code-box.compensate {
		background: #fffdf5;
		border: 1px dashed #d69e2e;
	}

	.c-tag {
		font-weight: 800;
		color: #718096;
		font-size: 0.65rem;
	}

	.error-box {
		margin-top: 0.5rem;
		padding: 0.4rem 0.6rem;
		background: #fee2e2;
		color: #991b1b;
		border: 1px solid #f87171;
		border-radius: 4px;
		font-size: 0.72rem;
	}

	.arch-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.arch-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1.25rem;
		margin-top: 0.85rem;
	}

	.arch-col {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.col-title {
		font-size: 0.85rem;
		font-weight: 800;
		margin: 0 0 0.6rem;
	}

	.bad { color: #a63d40; }
	.good { color: #2d7a4f; }

	.arch-list {
		margin: 0;
		padding-left: 1.2rem;
		font-size: 0.78rem;
		color: #4a5568;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		line-height: 1.45;
	}

	.mono { font-family: monospace; }
</style>
