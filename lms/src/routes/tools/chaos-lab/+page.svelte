<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ServiceNode {
		id: string;
		name: string;
		type: 'gateway' | 'app' | 'database' | 'thirdparty';
		status: 'HEALTHY' | 'DEGRADED' | 'DOWN';
		latencyMs: number;
		errorRatePct: number;
	}

	let injectLatency = $state(false);
	let injectPacketDrop = $state(false);
	let injectCpuSpike = $state(false);
	let killRedis = $state(false);

	let experimentRunning = $state(false);
	let timeElapsedSec = $state(0);
	let timerInterval: any = null;

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let services = $state<ServiceNode[]>([
		{ id: 'gw', name: 'API Gateway (Envoy)', type: 'gateway', status: 'HEALTHY', latencyMs: 12, errorRatePct: 0.1 },
		{ id: 'auth', name: 'Auth Service', type: 'app', status: 'HEALTHY', latencyMs: 25, errorRatePct: 0.0 },
		{ id: 'catalog', name: 'Catalog Service', type: 'app', status: 'HEALTHY', latencyMs: 34, errorRatePct: 0.2 },
		{ id: 'orders', name: 'Order Service', type: 'app', status: 'HEALTHY', latencyMs: 45, errorRatePct: 0.1 },
		{ id: 'redis', name: 'Redis Cache (L2)', type: 'database', status: 'HEALTHY', latencyMs: 2, errorRatePct: 0.0 },
		{ id: 'postgres', name: 'Postgres DB (Primary)', type: 'database', status: 'HEALTHY', latencyMs: 18, errorRatePct: 0.0 },
		{ id: 'stripe', name: 'Stripe Payment Gateway', type: 'thirdparty', status: 'HEALTHY', latencyMs: 120, errorRatePct: 0.5 },
	]);

	// Reactive derived telemetry
	let activeFaultCount = $derived(
		(injectLatency ? 1 : 0) + (injectPacketDrop ? 1 : 0) + (injectCpuSpike ? 1 : 0) + (killRedis ? 1 : 0)
	);

	let clusterP99Latency = $derived(
		45 + (injectLatency ? 1200 : 0) + (injectCpuSpike ? 650 : 0) + (killRedis ? 340 : 0)
	);

	let clusterErrorRatePct = $derived(
		Math.min(100, Math.round(((0.1 + (injectPacketDrop ? 25 : 0) + (injectCpuSpike ? 14 : 0) + (killRedis ? 8 : 0)) * 10)) / 10)
	);

	let clusterRps = $derived(
		Math.max(120, 2400 - (activeFaultCount * 450))
	);

	let resilienceScore = $derived(
		Math.max(10, Math.round(100 - (activeFaultCount * 22) - (clusterErrorRatePct * 0.8)))
	);

	function toggleFault(fault: 'latency' | 'packet' | 'cpu' | 'redis') {
		if (fault === 'latency') {
			injectLatency = !injectLatency;
			toast.warning(injectLatency ? 'FAULT INJECTED: +1200ms latency pada Postgres DB!' : 'Latency normal kembali.');
		} else if (fault === 'packet') {
			injectPacketDrop = !injectPacketDrop;
			toast.error(injectPacketDrop ? 'FAULT INJECTED: 25% Packet Drop pada Stripe Payment Gateway!' : 'Jaringan Stripe pulih.');
		} else if (fault === 'cpu') {
			injectCpuSpike = !injectCpuSpike;
			toast.error(injectCpuSpike ? 'FAULT INJECTED: 100% CPU Saturation pada Order Service!' : 'Beban CPU Order Service normal.');
		} else if (fault === 'redis') {
			killRedis = !killRedis;
			toast.error(killRedis ? 'CHAOS MONKEY: Redis Cache Node KILLED (SIGKILL)!' : 'Redis Cache di-restart online.');
		}
		evaluateClusterHealth();
	}

	function evaluateClusterHealth() {
		services = services.map((s: ServiceNode) => {
			if (s.id === 'postgres') {
				return {
					...s,
					status: injectLatency ? 'DEGRADED' : 'HEALTHY',
					latencyMs: injectLatency ? 1218 : 18,
				};
			}
			if (s.id === 'stripe') {
				return {
					...s,
					status: injectPacketDrop ? 'DEGRADED' : 'HEALTHY',
					errorRatePct: injectPacketDrop ? 25.5 : 0.5,
				};
			}
			if (s.id === 'orders') {
				return {
					...s,
					status: injectCpuSpike ? 'DEGRADED' : 'HEALTHY',
					latencyMs: injectCpuSpike ? 695 : 45,
				};
			}
			if (s.id === 'redis') {
				return {
					...s,
					status: killRedis ? 'DOWN' : 'HEALTHY',
					latencyMs: killRedis ? 0 : 2,
					errorRatePct: killRedis ? 100 : 0.0,
				};
			}
			return s;
		});
	}

	function startExperiment() {
		experimentRunning = true;
		timeElapsedSec = 0;
		if (timerInterval) clearInterval(timerInterval);
		timerInterval = setInterval(() => {
			timeElapsedSec++;
		}, 1000);
		toast.info('Chaos GameDay dimulai! Monitoring steady-state metrics...');
	}

	function stopExperiment() {
		experimentRunning = false;
		if (timerInterval) clearInterval(timerInterval);
		injectLatency = false;
		injectPacketDrop = false;
		injectCpuSpike = false;
		killRedis = false;
		evaluateClusterHealth();
		toast.success(`Eksperimen dihentikan. Waktu MTTR teruji: ${timeElapsedSec} detik.`);
	}
</script>

<svelte:head>
	<title>Chaos Engineering & Fault Injection Lab | NextWork</title>
</svelte:head>

<div class="chaos-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🐒 CHAOS ENGINEERING EXPERIMENT</div>
	</div>

	<header class="header">
		<div class="header-pre">CHAOS MONKEY · BLAST RADIUS CONTROL · GAME DAY SIMULATION</div>
		<h1 class="page-title">Chaos Engineering & Fault Injection Lab</h1>
		<p class="page-subtitle">
			Injeksi kegagalan nyata ke dalam topologi microservices (<strong>Latency Jitter</strong>, <strong>Packet Drops</strong>, <strong>CPU Saturation</strong>, dan <strong>Cache Kill</strong>) untuk memverifikasi <em>Steady State Hypothesis</em> dan mengukur <strong>Mean Time to Recover (MTTR)</strong>.
		</p>
	</header>

	<!-- Live Telemetry Banner -->
	<div class="telemetry-grid">
		<div class="tel-card">
			<span class="tel-lbl">Resilience Health Score</span>
			<span class="tel-val" class:score-bad={resilienceScore < 50} class:score-warn={resilienceScore >= 50 && resilienceScore < 80}>
				{resilienceScore} / 100
			</span>
		</div>
		<div class="tel-card">
			<span class="tel-lbl">Cluster P99 Latency</span>
			<span class="tel-val mono" class:lat-bad={clusterP99Latency > 800}>
				{clusterP99Latency} ms
			</span>
		</div>
		<div class="tel-card">
			<span class="tel-lbl">HTTP Error Rate (5xx)</span>
			<span class="tel-val mono" class:err-bad={clusterErrorRatePct > 5}>
				{clusterErrorRatePct}%
			</span>
		</div>
		<div class="tel-card">
			<span class="tel-lbl">Throughput (Req/s)</span>
			<span class="tel-val mono">{clusterRps} rps</span>
		</div>
		<div class="tel-card">
			<span class="tel-lbl">GameDay Timer (MTTR)</span>
			<span class="tel-val mono">{timeElapsedSec}s</span>
		</div>
	</div>

	<!-- Chaos Control Knobs -->
	<div class="knobs-card">
		<div class="knobs-header">
			<div>
				<h3 class="card-title">💣 Fault Injection Matrix (Active Faults: {activeFaultCount})</h3>
				<span class="card-sub">Aktifkan anomali untuk menguji toleransi kegagalan arsitektur</span>
			</div>
			<div class="exp-buttons">
				{#if !experimentRunning}
					<button type="button" class="btn-exp-start" onclick={startExperiment}>
						▶ Mulai GameDay Run
					</button>
				{:else}
					<button type="button" class="btn-exp-stop" onclick={stopExperiment}>
						⏹ Stop & Recover All
					</button>
				{/if}
			</div>
		</div>

		<div class="knobs-grid">
			<button
				type="button"
				class="knob-box"
				class:knob-active={injectLatency}
				onclick={() => toggleFault('latency')}
			>
				<div class="knob-icon">🐌</div>
				<div class="knob-content">
					<div class="knob-title">Postgres Latency (+1200ms)</div>
					<div class="knob-desc">Simulasikan lock contention pada database primary.</div>
				</div>
				<span class="knob-switch">{injectLatency ? 'ON' : 'OFF'}</span>
			</button>

			<button
				type="button"
				class="knob-box"
				class:knob-active={injectPacketDrop}
				onclick={() => toggleFault('packet')}
			>
				<div class="knob-icon">📡</div>
				<div class="knob-content">
					<div class="knob-title">Stripe 25% Packet Loss</div>
					<div class="knob-desc">Simulasikan kegagalan jaringan API pihak ketiga.</div>
				</div>
				<span class="knob-switch">{injectPacketDrop ? 'ON' : 'OFF'}</span>
			</button>

			<button
				type="button"
				class="knob-box"
				class:knob-active={injectCpuSpike}
				onclick={() => toggleFault('cpu')}
			>
				<div class="knob-icon">🔥</div>
				<div class="knob-content">
					<div class="knob-title">Order Service 100% CPU</div>
					<div class="knob-desc">Simulasikan event loop thread starvation.</div>
				</div>
				<span class="knob-switch">{injectCpuSpike ? 'ON' : 'OFF'}</span>
			</button>

			<button
				type="button"
				class="knob-box"
				class:knob-active={killRedis}
				onclick={() => toggleFault('redis')}
			>
				<div class="knob-icon">💥</div>
				<div class="knob-content">
					<div class="knob-title">Kill Redis Cache (SIGKILL)</div>
					<div class="knob-desc">Simulasikan Node OOM-Killed mendadak.</div>
				</div>
				<span class="knob-switch">{killRedis ? 'DEAD' : 'ALIVE'}</span>
			</button>
		</div>
	</div>

	<!-- Topologi Topology Map -->
	<div class="topology-card">
		<h3 class="card-title">🌐 Live Microservices Mesh Topology</h3>
		<div class="services-list">
			{#each services as svc}
				<div class="svc-row status-border-{svc.status.toLowerCase()}">
					<div class="svc-main">
						<span class="svc-type-badge type-{svc.type}">{svc.type}</span>
						<span class="svc-name">{svc.name}</span>
					</div>
					<div class="svc-telemetry">
						<span class="badge-status status-{svc.status.toLowerCase()}">{svc.status}</span>
						<span class="svc-metric mono">Latency: <strong>{svc.latencyMs}ms</strong></span>
						<span class="svc-metric mono">Errors: <strong>{svc.errorRatePct}%</strong></span>
					</div>
				</div>
			{/each}
		</div>
	</div>

	<!-- Hypothesis & Findings -->
	<div class="findings-card">
		<h3 class="card-title">📋 Steady-State Hypothesis Evaluation</h3>
		<div class="hypothesis-grid">
			<div class="hyp-item">
				<div class="hyp-head">
					<span class="h-badge">HIPOTESIS 1</span>
					<strong>Redis Cache Failure Fallback</strong>
				</div>
				<p class="h-text">
					"Jika Redis Cache mati mendadak, aplikasi harus otomatis beralih ke DB query langsung (cache bypass) tanpa memicu 500 error ke user."
				</p>
				<div class="h-verdict">
					STATUS: {killRedis ? '⚠️ DEGRADED PERFORMANCE — DB Throughput melonjak, tapi sistem tetap melayani request (Graceful Fallback).' : '✅ PASSED — Steady state terverifikasi.'}
				</div>
			</div>

			<div class="hyp-item">
				<div class="hyp-head">
					<span class="h-badge">HIPOTESIS 2</span>
					<strong>Payment Gateway Timeout Circuit Breaker</strong>
				</div>
				<p class="h-text">
					"Jika Stripe mengalami 25% packet drop, Circuit Breaker harus memutus panggilan setelah 3 kegagalan beruntun agar thread worker tidak terkunci."
				</p>
				<div class="h-verdict">
					STATUS: {injectPacketDrop ? '🛡️ FAST-FAIL ACTIVATED — Request pembayaran yang hang langsung dialihkan ke pending webhook retry queue.' : '✅ PASSED — Steady state terverifikasi.'}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.chaos-page {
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

	.telemetry-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.tel-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.tel-lbl {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.tel-val {
		font-size: 1.25rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.score-warn { color: #b8860b; }
	.score-bad { color: #a63d40; }
	.lat-bad { color: #a63d40; }
	.err-bad { color: #a63d40; }

	.knobs-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.knobs-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
	}

	.card-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.2rem;
	}

	.card-sub {
		font-size: 0.75rem;
		color: #718096;
	}

	.btn-exp-start {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 1rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-exp-stop {
		background: #a63d40;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 1rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.knobs-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 0.85rem;
	}

	.knob-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem 1rem;
		display: flex;
		align-items: center;
		gap: 0.75rem;
		cursor: pointer;
		text-align: left;
		transition: all 0.15s;
	}

	.knob-box.knob-active {
		background: #fff5f5;
		border-color: #f87171;
		box-shadow: 0 0 0 1px #f87171;
	}

	.knob-icon {
		font-size: 1.5rem;
	}

	.knob-content {
		flex: 1;
	}

	.knob-title {
		font-size: 0.8rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.knob-desc {
		font-size: 0.7rem;
		color: #718096;
	}

	.knob-switch {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		background: #e2e8f0;
		color: #4a5568;
	}

	.knob-active .knob-switch {
		background: #ef4444;
		color: #ffffff;
	}

	.topology-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.services-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
		margin-top: 0.85rem;
	}

	.svc-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
	}

	.status-border-degraded {
		border-left: 4px solid #b8860b;
	}

	.status-border-down {
		border-left: 4px solid #a63d40;
		background: #fff5f5;
	}

	.status-border-healthy {
		border-left: 4px solid #2d7a4f;
	}

	.svc-main {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.svc-type-badge {
		font-size: 0.62rem;
		font-weight: 800;
		text-transform: uppercase;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.type-gateway { background: #e0f2fe; color: #0369a1; }
	.type-app { background: #f3e8ff; color: #7e22ce; }
	.type-database { background: #fef3c7; color: #92400e; }
	.type-thirdparty { background: #fee2e2; color: #991b1b; }

	.svc-name {
		font-size: 0.85rem;
		font-weight: 700;
		color: #2d3748;
	}

	.svc-telemetry {
		display: flex;
		align-items: center;
		gap: 0.85rem;
	}

	.badge-status {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.status-healthy { background: #dcfce7; color: #166534; }
	.status-degraded { background: #fef3c7; color: #854d0e; }
	.status-down { background: #fee2e2; color: #991b1b; }

	.svc-metric {
		font-size: 0.72rem;
		color: #718096;
	}

	.findings-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.hypothesis-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
		margin-top: 0.85rem;
	}

	.hyp-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.hyp-head {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.4rem;
	}

	.h-badge {
		font-size: 0.62rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.35rem;
		border-radius: 3px;
	}

	.h-text {
		font-size: 0.75rem;
		color: #4a5568;
		font-style: italic;
		line-height: 1.4;
		margin: 0 0 0.6rem;
	}

	.h-verdict {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #ffffff;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
	}

	.mono { font-family: monospace; }
</style>
