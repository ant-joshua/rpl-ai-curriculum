<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface CanaryRoute {
		version: 'v1' | 'v2';
		name: string;
		weight: number; // percentage
		totalRequests: number;
		errorCount: number;
		isOutlierEjected: boolean;
	}

	let v1Weight = $state(95);
	let v2Weight = $derived(100 - v1Weight);

	let routes = $state<CanaryRoute[]>([
		{ version: 'v1', name: 'v1.4.0 (Stable)', weight: 95, totalRequests: 1900, errorCount: 2, isOutlierEjected: false },
		{ version: 'v2', name: 'v2.0.0 (Canary)', weight: 5, totalRequests: 100, errorCount: 0, isOutlierEjected: false },
	]);

	// Auto rollback threshold: 1.0% error rate
	let autoRollbackEnabled = $state(true);

	function updateWeights(val: number) {
		v1Weight = val;
		routes[0].weight = val;
		routes[1].weight = 100 - val;
	}

	function sendTrafficBurst(total = 50) {
		const canary = routes.find((r) => r.version === 'v2')!;
		const stable = routes.find((r) => r.version === 'v1')!;

		const v2Portion = Math.round((total * routes[1].weight) / 100);
		const v1Portion = total - v2Portion;

		stable.totalRequests += v1Portion;
		canary.totalRequests += v2Portion;

		// If canary has bug injected, generate 5xx
		if (isCanaryBuggy) {
			canary.errorCount += Math.round(v2Portion * 0.85); // 85% fail!
			checkOutlierEjection();
		}
		addToast(`Traffic burst: ${total} request dialihkan (Stable: ${v1Portion}, Canary: ${v2Portion})`, 'info');
	}

	let isCanaryBuggy = $state(false);

	function injectCanaryBug() {
		isCanaryBuggy = true;
		const canary = routes.find((r) => r.version === 'v2')!;
		canary.errorCount += 12;
		checkOutlierEjection();
		addToast('⚠️ Bug direksi Canary v2: NullPointerException pada modul diskon!', 'warning');
	}

	function checkOutlierEjection() {
		const canary = routes.find((r) => r.version === 'v2')!;
		const errRate = (canary.errorCount / Math.max(1, canary.totalRequests)) * 100;

		if (autoRollbackEnabled && errRate > 1.0 && !canary.isOutlierEjected) {
			canary.isOutlierEjected = true;
			updateWeights(100); // 100% traffic back to v1
			addToast(`🚨 ENVOY OUTLIER DETECTION: Error rate Canary ${errRate.toFixed(1)}% > 1.0%! Otomatis Rollback 100% ke v1 Stable!`, 'error');
		}
	}

	function resetCanary() {
		isCanaryBuggy = false;
		routes[0].totalRequests = 1000;
		routes[0].errorCount = 1;
		routes[1].totalRequests = 50;
		routes[1].errorCount = 0;
		routes[1].isOutlierEjected = false;
		updateWeights(95);
		addToast('Status Canary v2 di-reset kembali ke 95/5 traffic split.', 'success');
	}

	// Trace context
	const sampleTraceId = '00-4bf92f3577b34da6a3ce929d0e0e4736-00f067aa0ba902b7-01';
</script>

<svelte:head>
	<title>Envoy Service Mesh & Canary Traffic Split | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🕸️ ENVOY PROXY · CANARY SPLIT · OUTLIER EJECTION · TRACEPARENT</div>
	</div>

	<header class="header">
		<div class="header-pre">MICROSERVICES PLATFORM · ZERO DOWNTIME DEPLOYMENT · SIDECAR MESH</div>
		<h1 class="page-title">Envoy Service Mesh & Canary Split Lab</h1>
		<p class="page-subtitle">
			Arsitektur perutean mikroservis modern dengan <strong>Envoy Proxy Sidecar</strong>: simulasi <strong>Canary Weighted Traffic Split</strong> (95/5 $\to$ 50/50 $\to$ 100/0), mitigasi regresi kode via <strong>Envoy Outlier Detection & Auto-Rollback</strong>, dan propagasi konteks W3C <code>traceparent</code>.
		</p>
	</header>

	<!-- Canary Routing Controls -->
	<div class="ctrl-bar">
		<div class="left-ctrl">
			<label class="lbl">
				Envoy Route Weight: <strong>v1 Stable ({v1Weight}%)</strong> vs <strong>v2 Canary ({v2Weight}%)</strong>
			</label>
			<input
				type="range"
				min="0"
				max="100"
				step="5"
				class="slider"
				value={v1Weight}
				oninput={(e) => updateWeights(Number(e.currentTarget.value))}
				disabled={routes[1].isOutlierEjected}
			/>
		</div>

		<div class="right-ctrl">
			<button type="button" class="btn-action btn-send" onclick={() => sendTrafficBurst(100)}>
				🚀 Kirim 100 Request
			</button>
			<button type="button" class="btn-action btn-bug" onclick={injectCanaryBug} disabled={routes[1].isOutlierEjected}>
				💣 Injeksi 500 Error di Canary
			</button>
			<button type="button" class="btn-action btn-reset" onclick={resetCanary}>
				🔄 Reset Canary
			</button>
		</div>
	</div>

	<!-- Canary Nodes Grid -->
	<div class="grid-2">
		{#each routes as r}
			{@const errRate = (r.errorCount / Math.max(1, r.totalRequests)) * 100}
			<div class="card" class:card-ejected={r.isOutlierEjected}>
				<div class="card-head">
					<span class="route-badge mono">{r.name}</span>
					<span class="weight-badge mono">{r.weight}% WEIGHT</span>
				</div>

				<div class="stats-row mono">
					<div class="stat-item">
						<span class="stat-lbl">TOTAL REQUESTS:</span>
						<strong class="stat-val">{r.totalRequests.toLocaleString('id-ID')}</strong>
					</div>
					<div class="stat-item">
						<span class="stat-lbl">5XX ERRORS:</span>
						<strong class="stat-val" class:val-err={r.errorCount > 0}>{r.errorCount}</strong>
					</div>
					<div class="stat-item">
						<span class="stat-lbl">ERROR RATE:</span>
						<strong class="stat-val" class:val-err={errRate > 1.0}>{errRate.toFixed(2)}%</strong>
					</div>
				</div>

				<div class="status-box">
					{#if r.isOutlierEjected}
						<span class="tag-ejected mono">🚨 CIRCUIT TRIP / OUTLIER EJECTED (0% TRAFFIC)</span>
					{:else}
						<span class="tag-healthy mono">🟢 HEALTHY / ROUTING TRAFFIC</span>
					{/if}
				</div>
			</div>
		{/each}
	</div>

	<!-- Sidecar Proxy & Tracing Context Box -->
	<div class="card" style="margin-top: 1.5rem;">
		<div class="card-head">
			<h3 class="card-title">🔍 Distributed Tracing & W3C Context Propagation</h3>
			<span class="badge-accent">ENVOY SIDECAR HEADERS</span>
		</div>
		<p class="card-desc">
			Envoy proxy secara otomatis menginjeksi dan mempropagasi header pelacakan transaksi antar-microservices tanpa campur tangan kode aplikasi:
		</p>

		<div class="headers-code mono">
			<div class="hdr-line"><span class="h-key">x-request-id:</span> <span class="h-val">8b45f91c-1481-42cf-9c60-c3d3bb7e5108</span></div>
			<div class="hdr-line"><span class="h-key">traceparent:</span> <span class="h-val">{sampleTraceId}</span></div>
			<div class="hdr-line"><span class="h-key">x-envoy-upstream-service-time:</span> <span class="h-val">12ms</span></div>
			<div class="hdr-line"><span class="h-key">x-envoy-attempt-count:</span> <span class="h-val">1</span></div>
		</div>
	</div>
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

	.ctrl-bar {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.left-ctrl {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.slider {
		cursor: pointer;
		width: 250px;
	}

	.right-ctrl {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.btn-action {
		border: none;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-send { background: #1e3a5f; }
	.btn-bug { background: #d97706; }
	.btn-reset { background: #64748b; }

	.grid-2 {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.grid-2 { grid-template-columns: 1fr; }
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-ejected {
		border-color: #f87171;
		background: #fff5f5;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.route-badge {
		font-size: 0.88rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.weight-badge {
		font-size: 0.72rem;
		font-weight: 800;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.stats-row {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.stat-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.stat-lbl { font-size: 0.62rem; color: #718096; font-weight: 700; }
	.stat-val { font-size: 1.05rem; color: #1e3a5f; }
	.val-err { color: #dc2626; }

	.status-box {
		padding-top: 0.5rem;
		border-top: 1px solid #ded8cc;
	}

	.tag-healthy { font-size: 0.72rem; font-weight: 800; color: #166534; }
	.tag-ejected { font-size: 0.72rem; font-weight: 800; color: #991b1b; }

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

	.headers-code {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem 1rem;
		border-radius: 6px;
		font-size: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.h-key { color: #38bdf8; font-weight: 700; }
	.h-val { color: #4ade80; }

	.lbl { font-size: 0.75rem; font-weight: 700; color: #4a5568; }
	.mono { font-family: monospace; }
</style>
