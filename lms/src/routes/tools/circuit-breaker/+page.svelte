<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type CircuitState = 'CLOSED' | 'OPEN' | 'HALF_OPEN';

	let breakerState = $state<CircuitState>('CLOSED');
	let failureThresholdPct = $state(50); // Trip if >= 50% errors
	let windowSize = $state(10); // Last 10 calls
	let resetTimeoutSec = $state(5); // Stay open for 5s before half-open
	let cooldownRemaining = $state(0);
	let bulkheadEnabled = $state(true);
	let bulkheadMaxConcurrent = $state(5);
	let activeConcurrentCalls = $state(0);

	interface CallRecord {
		id: number;
		success: boolean;
		latencyMs: number;
		time: string;
		state: CircuitState;
	}

	let callHistory = $state<CallRecord[]>([]);
	let cooldownTimer: any = null;

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let recentCalls = $derived(callHistory.slice(-windowSize));
	let failedCallsCount = $derived(recentCalls.filter((c: CallRecord) => !c.success).length);
	let currentFailureRate = $derived(
		recentCalls.length > 0 ? Math.round((failedCallsCount / recentCalls.length) * 100) : 0
	);

	function checkBreakerTrip() {
		if (breakerState === 'CLOSED') {
			if (recentCalls.length >= 5 && currentFailureRate >= failureThresholdPct) {
				tripBreaker();
			}
		} else if (breakerState === 'HALF_OPEN') {
			const lastCall = callHistory[callHistory.length - 1];
			if (lastCall && !lastCall.success) {
				tripBreaker();
				toast.error('Canary probe gagal! Circuit breaker kembali ke OPEN.');
			} else {
				const recentProbes = callHistory.slice(-3);
				if (recentProbes.length >= 3 && recentProbes.every((c: CallRecord) => c.success)) {
					breakerState = 'CLOSED';
					toast.success('Canary probes berhasil (3/3). Circuit breaker ditutup kembali (CLOSED).');
				}
			}
		}
	}

	function tripBreaker() {
		breakerState = 'OPEN';
		cooldownRemaining = resetTimeoutSec;
		toast.error(`Error threshold ${failureThresholdPct}% tercapai! Circuit Breaker TRIPPED -> OPEN.`);

		if (cooldownTimer) clearInterval(cooldownTimer);
		cooldownTimer = setInterval(() => {
			if (cooldownRemaining > 1) {
				cooldownRemaining -= 1;
			} else {
				clearInterval(cooldownTimer);
				cooldownRemaining = 0;
				breakerState = 'HALF_OPEN';
				toast.info('Cooldown selesai. Circuit beralih ke HALF-OPEN untuk uji coba (Canary Probe).');
			}
		}, 1000);
	}

	function manualReset() {
		if (cooldownTimer) clearInterval(cooldownTimer);
		cooldownRemaining = 0;
		breakerState = 'CLOSED';
		callHistory = [];
		toast.success('Circuit breaker berhasil di-reset manual ke CLOSED.');
	}

	function sendCall(simulateFailure: boolean, simulatedLatency: number = 80) {
		const newId = callHistory.length + 1;
		const nowStr = new Date().toLocaleTimeString();

		// Bulkhead check
		if (bulkheadEnabled && activeConcurrentCalls >= bulkheadMaxConcurrent) {
			toast.warning(`Bulkhead limit (${bulkheadMaxConcurrent}) penuh! Request ditolak fail-fast.`);
			callHistory = [
				...callHistory,
				{
					id: newId,
					success: false,
					latencyMs: 1,
					time: nowStr,
					state: breakerState,
				},
			];
			return;
		}

		if (breakerState === 'OPEN') {
			toast.warning(`Circuit OPEN! Fast-fail (Fallback dijalankan) — Network call dicegah!`);
			callHistory = [
				...callHistory,
				{
					id: newId,
					success: false,
					latencyMs: 2,
					time: nowStr,
					state: 'OPEN',
				},
			];
			return;
		}

		activeConcurrentCalls++;

		setTimeout(() => {
			activeConcurrentCalls = Math.max(0, activeConcurrentCalls - 1);
			const isSuccess = !simulateFailure;

			callHistory = [
				...callHistory,
				{
					id: newId,
					success: isSuccess,
					latencyMs: simulatedLatency,
					time: nowStr,
					state: breakerState,
				},
			];

			if (isSuccess) {
				toast.success(`Request #${newId} sukses (${simulatedLatency}ms)`);
			} else {
				toast.error(`Request #${newId} timeout/error (${simulatedLatency}ms)`);
			}

			checkBreakerTrip();
		}, simulatedLatency > 200 ? 300 : 50);
	}
</script>

<svelte:head>
	<title>Circuit Breaker & Cascading Failure Simulator | NextWork</title>
</svelte:head>

<div class="cb-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ DISTRIBUTED RESILIENCY & FAULT TOLERANCE</div>
	</div>

	<header class="header">
		<div class="header-pre">REVERT CASCADING OUTAGES · RESILIENCE4J & ISTIO ENVOY</div>
		<h1 class="page-title">Circuit Breaker & Cascading Outage Lab</h1>
		<p class="page-subtitle">
			Simulasikan proteksi sistem terdistribusi dari kelumpuhan berantai saat downstream microservice mengalami latensi tinggi atau 500 error.
		</p>
	</header>

	<!-- State Machine Ribbon -->
	<div class="state-ribbon">
		<div class="state-step" class:active-state={breakerState === 'CLOSED'}>
			<div class="state-icon">🟢</div>
			<div class="state-info">
				<div class="state-title">CLOSED</div>
				<div class="state-desc">Normal traffic. Error count dihitung dalam sliding window.</div>
			</div>
		</div>
		<div class="state-arrow">➔</div>
		<div class="state-step" class:active-state={breakerState === 'OPEN'}>
			<div class="state-icon">🔴</div>
			<div class="state-info">
				<div class="state-title">OPEN</div>
				<div class="state-desc">Fast-fail aktif. Downstream dilindungi dari gempuran.</div>
			</div>
			{#if breakerState === 'OPEN' && cooldownRemaining > 0}
				<div class="cooldown-pill mono">{cooldownRemaining}s</div>
			{/if}
		</div>
		<div class="state-arrow">➔</div>
		<div class="state-step" class:active-state={breakerState === 'HALF_OPEN'}>
			<div class="state-icon">🟡</div>
			<div class="state-info">
				<div class="state-title">HALF-OPEN</div>
				<div class="state-desc">Canary traffic diuji. Jika sukses 3x berturut, sirkuit ditutup.</div>
			</div>
		</div>
	</div>

	<div class="main-grid">
		<!-- Left: Controls & Configuration -->
		<div class="ctrl-card">
			<h3 class="card-title">⚙️ Parameter Circuit Breaker</h3>

			<div class="slider-grp">
				<label for="thresh-slider">
					Failure Rate Threshold: <strong>{failureThresholdPct}%</strong>
				</label>
				<input
					id="thresh-slider"
					type="range"
					min="20"
					max="90"
					step="10"
					bind:value={failureThresholdPct}
				/>
			</div>

			<div class="slider-grp">
				<label for="win-slider">
					Sliding Window Size: <strong>{windowSize} Panggilan Terakhir</strong>
				</label>
				<input id="win-slider" type="range" min="5" max="20" step="5" bind:value={windowSize} />
			</div>

			<div class="slider-grp">
				<label for="cooldown-slider">
					Open State Cooldown: <strong>{resetTimeoutSec} Detik</strong>
				</label>
				<input id="cooldown-slider" type="range" min="3" max="15" step="1" bind:value={resetTimeoutSec} />
			</div>

			<div class="bulkhead-box">
				<label class="toggle-lbl">
					<input type="checkbox" bind:checked={bulkheadEnabled} />
					<span><strong>Bulkhead Isolation</strong> (Batasi max concurrent)</span>
				</label>
				{#if bulkheadEnabled}
					<div class="bulkhead-meta">
						Max concurrent slots: <strong>{bulkheadMaxConcurrent}</strong> · Terpakai: <strong>{activeConcurrentCalls}</strong>
					</div>
				{/if}
			</div>

			<div class="action-box">
				<div class="act-title">Kirim Traffic ke Downstream Microservice:</div>
				<div class="btn-grid">
					<button
						type="button"
						class="btn-act btn-success"
						onclick={() => sendCall(false, 45)}
					>
						✓ Kirim Request Sukses (45ms)
					</button>
					<button
						type="button"
						class="btn-act btn-fail"
						onclick={() => sendCall(true, 400)}
					>
						✗ Kirim Request Timeout (504 / 400ms)
					</button>
					<button
						type="button"
						class="btn-act btn-burst"
						onclick={() => {
							for (let i = 0; i < 5; i++) sendCall(true, 500);
						}}
					>
						⚡ Spike 5x Kegagalan Beruntun
					</button>
					<button type="button" class="btn-act btn-reset" onclick={manualReset}>
						🔄 Reset Breaker Manual
					</button>
				</div>
			</div>
		</div>

		<!-- Right: Metrics & Sliding Window Visualization -->
		<div class="metrics-card">
			<div class="metrics-head">
				<h3 class="card-title">Realtime Health & Sliding Window</h3>
				<span class="badge-status status-{breakerState.toLowerCase()}">{breakerState}</span>
			</div>

			<!-- Progress Gauge for failure rate -->
			<div class="rate-gauge">
				<div class="rate-info">
					<span>Tingkat Kegagalan Sliding Window:</span>
					<strong class="mono" class:rate-bad={currentFailureRate >= failureThresholdPct}>
						{currentFailureRate}% ({failedCallsCount}/{recentCalls.length} req)
					</strong>
				</div>
				<div class="track">
					<div
						class="bar"
						class:bar-danger={currentFailureRate >= failureThresholdPct}
						style="width: {currentFailureRate}%"
					></div>
				</div>
			</div>

			<!-- Window Call Bubbles -->
			<div class="window-calls-box">
				<div class="win-title">Panggilan dalam Sliding Window ({recentCalls.length}/{windowSize}):</div>
				<div class="bubbles-row">
					{#each recentCalls as call}
						<div
							class="bubble"
							class:bubble-ok={call.success}
							class:bubble-err={!call.success}
							title="Call #{call.id}: {call.success ? 'OK' : 'ERR'} ({call.latencyMs}ms)"
						>
							{call.success ? '✓' : '✗'}
						</div>
					{/each}
					{#if recentCalls.length === 0}
						<div class="no-calls">Belum ada panggilan request dikirim.</div>
					{/if}
				</div>
			</div>

			<!-- Call History Log -->
			<div class="history-box">
				<div class="hist-title">Log Panggilan Terakhir:</div>
				<div class="log-list">
					{#each callHistory.slice(-8).reverse() as call}
						<div class="log-item">
							<span class="log-id mono">#{call.id}</span>
							<span class="log-state mono state-pill-{call.state.toLowerCase()}">{call.state}</span>
							<span class="log-result" class:res-ok={call.success} class:res-err={!call.success}>
								{call.success ? 'SUCCESS 200' : 'FAILED / TIMEOUT'}
							</span>
							<span class="log-lat mono">{call.latencyMs}ms</span>
							<span class="log-time mono">{call.time}</span>
						</div>
					{/each}
					{#if callHistory.length === 0}
						<div class="no-calls">Antrean histori kosong.</div>
					{/if}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.cb-page {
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

	.state-ribbon {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.75rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.state-step {
		flex: 1;
		display: flex;
		align-items: center;
		gap: 0.75rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		opacity: 0.45;
		position: relative;
	}

	.state-step.active-state {
		opacity: 1;
		border-color: #1e3a5f;
		box-shadow: 0 2px 8px rgba(30, 58, 95, 0.08);
	}

	.state-icon {
		font-size: 1.25rem;
	}

	.state-title {
		font-size: 0.85rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.state-desc {
		font-size: 0.72rem;
		color: #718096;
		line-height: 1.35;
	}

	.cooldown-pill {
		position: absolute;
		right: 10px;
		top: 10px;
		background: #fee2e2;
		color: #a63d40;
		font-weight: 800;
		font-size: 0.75rem;
		padding: 0.2rem 0.5rem;
		border-radius: 12px;
	}

	.state-arrow {
		font-size: 1.1rem;
		color: #a0aec0;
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

	.ctrl-card, .metrics-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.slider-grp {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.78rem;
		color: #4a5568;
		margin-bottom: 1rem;
	}

	.bulkhead-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		margin-bottom: 1.25rem;
		font-size: 0.78rem;
	}

	.toggle-lbl {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		cursor: pointer;
	}

	.bulkhead-meta {
		margin-top: 0.35rem;
		font-size: 0.72rem;
		color: #718096;
	}

	.act-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.65rem;
	}

	.btn-grid {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.btn-act {
		border: none;
		border-radius: 6px;
		padding: 0.55rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
		text-align: left;
	}

	.btn-success { background: #2d7a4f; color: #ffffff; }
	.btn-fail { background: #a63d40; color: #ffffff; }
	.btn-burst { background: #b8860b; color: #ffffff; }
	.btn-reset { background: #f8f6f1; border: 1px solid #ded8cc; color: #1e3a5f; }

	.metrics-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
	}

	.badge-status {
		font-size: 0.75rem;
		font-weight: 800;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.status-closed { background: #dcfce7; color: #2d7a4f; }
	.status-open { background: #fee2e2; color: #a63d40; }
	.status-half_open { background: #fef3c7; color: #b8860b; }

	.rate-gauge {
		margin-bottom: 1.5rem;
	}

	.rate-info {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		margin-bottom: 0.35rem;
	}

	.rate-bad { color: #a63d40; }

	.track {
		height: 8px;
		background: #edf2f7;
		border-radius: 4px;
		overflow: hidden;
	}

	.bar {
		height: 100%;
		background: #2d7a4f;
		transition: width 0.3s;
	}

	.bar-danger { background: #a63d40; }

	.window-calls-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.5rem;
	}

	.win-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.bubbles-row {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.bubble {
		width: 26px;
		height: 26px;
		border-radius: 50%;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.75rem;
		font-weight: 800;
	}

	.bubble-ok { background: #dcfce7; color: #2d7a4f; border: 1px solid #86efac; }
	.bubble-err { background: #fee2e2; color: #a63d40; border: 1px solid #fca5a5; }

	.no-calls {
		font-size: 0.75rem;
		color: #a0aec0;
		font-style: italic;
	}

	.history-box {
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.hist-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.5rem;
	}

	.log-list {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.log-item {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 0.72rem;
		padding: 0.35rem 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
	}

	.log-id { font-weight: 700; color: #718096; }
	.state-pill-closed { color: #2d7a4f; font-weight: 700; }
	.state-pill-open { color: #a63d40; font-weight: 700; }
	.state-pill-half_open { color: #b8860b; font-weight: 700; }

	.log-result { font-weight: 700; }
	.res-ok { color: #2d7a4f; }
	.res-err { color: #a63d40; }

	.log-lat { color: #718096; }
	.log-time { margin-left: auto; color: #a0aec0; }

	.mono { font-family: monospace; }
</style>
