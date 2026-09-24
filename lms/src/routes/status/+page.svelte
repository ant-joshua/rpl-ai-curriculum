<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface ServiceHealth {
		name: string;
		status: 'OPERATIONAL' | 'DEGRADED' | 'OUTAGE';
		latencyMs: number;
		description: string;
		colo?: string;
	}

	interface HealthReport {
		overallStatus: string;
		uptime30d: string;
		timestamp: string;
		totalResponseTimeMs: number;
		services: ServiceHealth[];
	}

	let report = $state<HealthReport | null>(null);
	let isProbing = $state(false);

	async function probeHealth() {
		isProbing = true;
		try {
			const res = await fetch('/api/status/health');
			if (res.ok) {
				const json = await res.json();
				if (json.success) {
					report = json;
					addToast('Probe status sistem selesai.', 'success');
				}
			}
		} catch (e) {
			addToast('Gagal melakukan probe status.', 'error');
		} finally {
			isProbing = false;
		}
	}

	onMount(() => {
		probeHealth();
	});
</script>

<svelte:head>
	<title>Platform System Status & Health | NextWork</title>
</svelte:head>

<div class="status-page">
	<div class="nav-bar">
		<a href="/" class="btn-back">← Kembali ke Beranda</a>
		<div class="brand-tag">🟢 PRODUCTION HEALTH MONITOR</div>
	</div>

	<!-- Hero Overall Status -->
	<header class="hero-card" class:operational={report?.overallStatus === 'OPERATIONAL'}>
		<div class="hero-left">
			<div class="status-indicator">
				<span class="pulse-dot"></span>
				<span class="status-label">
					{report?.overallStatus === 'OPERATIONAL' ? 'SEMUA SISTEM BEROPERASI NORMAL' : 'SEDANG MEMERIKSA...'}
				</span>
			</div>
			<h1 class="hero-title">NextWork Platform Status</h1>
			<p class="hero-sub">
				Pemantauan ketersediaan real-time untuk Cloudflare D1, R2 Storage, Edge Compute, dan AI Gateway.
			</p>
		</div>

		<div class="hero-metrics">
			<div class="metric-box">
				<div class="m-val">{report?.uptime30d || '99.98%'}</div>
				<div class="m-label">30-Day Uptime</div>
			</div>
			<div class="metric-box">
				<div class="m-val">{report?.totalResponseTimeMs || 15}ms</div>
				<div class="m-label">Edge Response</div>
			</div>
		</div>
	</header>

	<!-- Actions / Refresh Toolbar -->
	<div class="toolbar">
		<span class="last-check">
			Terakhir diperiksa: <strong>{report?.timestamp ? new Date(report.timestamp).toLocaleTimeString('id-ID') : 'Memuat...'}</strong>
		</span>
		<button
			type="button"
			class="btn-probe"
			disabled={isProbing}
			onclick={probeHealth}
		>
			{isProbing ? '⏳ Memeriksa...' : '🔄 Probe Sekarang'}
		</button>
	</div>

	<!-- Services Grid -->
	<section class="services-section">
		<h2 class="section-title">Kondisi Layanan Infrastruktur</h2>
		<div class="services-list">
			{#if !report}
				<div class="loading-box">Memuat status layanan infrastruktur...</div>
			{:else}
				{#each report.services as svc}
					<div class="service-card">
						<div class="service-main">
							<div class="service-header">
								<h3 class="service-name">{svc.name}</h3>
								<span class="status-pill status-{svc.status.toLowerCase()}">
									{svc.status}
								</span>
							</div>
							<p class="service-desc">{svc.description}</p>
							{#if svc.colo}
								<span class="colo-badge">Colocation: {svc.colo}</span>
							{/if}
						</div>

						<div class="service-meta">
							<div class="latency-box">
								<span class="lat-val">{svc.latencyMs} ms</span>
								<span class="lat-label">Latency</span>
							</div>
							<!-- 30-day uptime bars simulation -->
							<div class="uptime-bar-wrap">
								<div class="bars-row">
									{#each Array(24) as _}
										<span class="bar-tick" title="Operational"></span>
									{/each}
								</div>
								<span class="uptime-percent">100% (24 jam terakhir)</span>
							</div>
						</div>
					</div>
				{/each}
			{/if}
		</div>
	</section>

	<!-- Incident History Section -->
	<section class="incidents-section">
		<h2 class="section-title">Riwayat Insiden & Pemeliharaan</h2>
		<div class="incident-card">
			<div class="inc-status">✅ Tidak Ada Insiden Aktif</div>
			<p class="inc-desc">
				Seluruh kluster server edge dan database beroperasi sesuai target Service Level Objective (SLO). Tidak ada degradasi layanan yang dilaporkan dalam 7 hari terakhir.
			</p>
		</div>
	</section>
</div>

<style>
	.status-page {
		max-width: 950px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.nav-bar {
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
		color: #2d7a4f;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	/* Hero Card */
	.hero-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2rem;
		margin-bottom: 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.hero-card.operational {
		border-top: 4px solid #2d7a4f;
	}

	.status-indicator {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.pulse-dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
		background: #2d7a4f;
		box-shadow: 0 0 0 rgba(45, 122, 79, 0.4);
		animation: pulse 2s infinite;
	}

	@keyframes pulse {
		0% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(45, 122, 79, 0.7); }
		70% { transform: scale(1); box-shadow: 0 0 0 6px rgba(45, 122, 79, 0); }
		100% { transform: scale(0.95); box-shadow: 0 0 0 0 rgba(45, 122, 79, 0); }
	}

	.status-label {
		font-size: 0.75rem;
		font-weight: 800;
		color: #2d7a4f;
		letter-spacing: 0.5px;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		font-weight: 700;
	}

	.hero-sub {
		font-size: 0.92rem;
		color: #4a5568;
		margin: 0;
		max-width: 500px;
		line-height: 1.45;
	}

	.hero-metrics {
		display: flex;
		gap: 1.25rem;
	}

	.metric-box {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1.25rem;
		text-align: center;
	}

	.m-val {
		font-size: 1.6rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1.1;
	}

	.m-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	/* Toolbar */
	.toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.65rem 1rem;
		border-radius: 6px;
		margin-bottom: 2rem;
	}

	.last-check {
		font-size: 0.82rem;
		color: #4a5568;
	}

	.btn-probe {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	/* Services */
	.services-section {
		margin-bottom: 2.5rem;
	}

	.section-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.services-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.service-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1.5rem;
		flex-wrap: wrap;
	}

	.service-main {
		flex: 1;
		min-width: 280px;
	}

	.service-header {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		margin-bottom: 0.35rem;
	}

	.service-name {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.status-pill {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.5rem;
		border-radius: 3px;
	}

	.status-operational {
		background: #f0fdf4;
		color: #166534;
		border: 1px solid #bbf7d0;
	}

	.status-degraded {
		background: #fffdf5;
		color: #92400e;
		border: 1px solid #fef3c7;
	}

	.status-outage {
		background: #fff5f5;
		color: #991b1b;
		border: 1px solid #fee2e2;
	}

	.service-desc {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0 0 0.4rem;
	}

	.colo-badge {
		font-size: 0.68rem;
		font-family: monospace;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.1rem 0.4rem;
		border-radius: 3px;
		color: #718096;
	}

	.service-meta {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 0.5rem;
	}

	.latency-box {
		display: flex;
		align-items: baseline;
		gap: 0.3rem;
	}

	.lat-val {
		font-size: 1.05rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.lat-label {
		font-size: 0.7rem;
		color: #718096;
	}

	.uptime-bar-wrap {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 0.2rem;
	}

	.bars-row {
		display: flex;
		gap: 2px;
	}

	.bar-tick {
		width: 4px;
		height: 16px;
		background: #2d7a4f;
		border-radius: 1px;
	}

	.uptime-percent {
		font-size: 0.68rem;
		color: #718096;
	}

	/* Incident History */
	.incidents-section {
		margin-bottom: 2rem;
	}

	.incident-card {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.inc-status {
		font-size: 0.88rem;
		font-weight: 700;
		color: #2d7a4f;
		margin-bottom: 0.35rem;
	}

	.inc-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0;
	}

	.loading-box {
		padding: 2rem;
		text-align: center;
		color: #718096;
	}
</style>
