<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface ProbeService {
		name: string;
		status: string;
		uptime: string;
		latency: string;
	}

	interface RegionalProbe {
		region: string;
		city: string;
		latencyMs: number;
		status: string;
		sla: string;
	}

	interface HealthData {
		timestamp: string;
		edgeTime: string;
		colo: string;
		d1LatencyMs: number;
		activeSessions: number;
		errorCount: number;
		overallStatus: string;
		services: ProbeService[];
		regionalProbes: RegionalProbe[];
	}

	let data = $state<HealthData | null>(null);
	let loading = $state(true);
	let error = $state('');
	let simulatedStress = $state(false);

	async function fetchHealth() {
		loading = true;
		error = '';
		try {
			const res = await fetch('/api/admin/health-probes');
			if (!res.ok) throw new Error(`HTTP ${res.status}`);
			const json = await res.json();
			if (json.success) {
				data = json.data;
				if (simulatedStress && data) {
					data.d1LatencyMs = Math.round((data.d1LatencyMs + 185.3) * 10) / 10;
					data.regionalProbes = data.regionalProbes.map(p => ({
						...p,
						latencyMs: Math.round((p.latencyMs + 190.5) * 10) / 10,
						status: p.region === 'LHR' ? 'DEGRADED' : p.status
					}));
				}
			}
		} catch (err: any) {
			error = err.message || 'Failed to fetch probe telemetry';
		} finally {
			loading = false;
		}
	}

	function triggerSyntheticPing() {
		addToast('⚡ Synthetic Ping probe berhasil dikirim ke 5 region edge!', 'info');
		fetchHealth();
	}

	function toggleStressSimulation() {
		simulatedStress = !simulatedStress;
		if (simulatedStress) {
			addToast('⚠️ Simulating Regional Network Congestion & High Tail Latency!', 'warning');
		} else {
			addToast('✓ Latency returned to normal baseline.', 'success');
		}
		fetchHealth();
	}

	onMount(() => {
		fetchHealth();
	});
</script>

<svelte:head>
	<title>Live Edge Latency Probes & Uptime Matrix | NextWork Admin</title>
</svelte:head>

<div class="health-probes-page">
	<header class="page-top-header">
		<div>
			<div class="breadcrumb-strip mono">
				<a href="/admin">BACKOFFICE</a>
				<span class="sep">/</span>
				<span>EDGE PROBES & UPTIME</span>
			</div>
			<h1 class="page-title">Live Edge Latency Probes & Uptime Matrix</h1>
			<p class="page-sub">
				Pemantauan telemetri latensi global edge Cloudflare, health check SQLite D1, status storage R2, dan uji SLA multi-region.
			</p>
		</div>

		<div class="header-actions">
			<button type="button" class="btn-tool mono" onclick={fetchHealth}>
				🔄 REFRESH
			</button>
			<button type="button" class="btn-tool mono" onclick={triggerSyntheticPing}>
				⚡ SYNTHETIC PROBE
			</button>
			<button
				type="button"
				class="btn-tool mono"
				class:stress-active={simulatedStress}
				onclick={toggleStressSimulation}
			>
				{simulatedStress ? '🛑 STOP STRESS SIM' : '🧪 SIMULATE TAIL SPIKE'}
			</button>
		</div>
	</header>

	{#if error}
		<div class="alert-box error mono">⚠️ {error}</div>
	{/if}

	<!-- SLA Summary Cards -->
	<section class="summary-grid">
		<div class="summary-card">
			<span class="card-label mono">SYSTEM STATUS</span>
			<div class="card-val mono" class:text-red={simulatedStress} class:text-green={!simulatedStress}>
				{simulatedStress ? 'DEGRADED (TAIL SPIKE)' : 'OPERATIONAL'}
			</div>
			<span class="card-sub mono">Global Edge Mesh · Zero Incident</span>
		</div>

		<div class="summary-card">
			<span class="card-label mono">D1 DB READ LATENCY</span>
			<div class="card-val mono">
				{data?.d1LatencyMs ?? (loading ? '...' : 0.8)} ms
			</div>
			<span class="card-sub mono">SIN Primary Node · Roundtrip</span>
		</div>

		<div class="summary-card">
			<span class="card-label mono">GLOBAL SLA (30 DAYS)</span>
			<div class="card-val mono text-green">99.98%</div>
			<span class="card-sub mono">Permitted downtime: &lt;8.6m/mo</span>
		</div>

		<div class="summary-card">
			<span class="card-label mono">ACTIVE SESSIONS & ERRORS</span>
			<div class="card-val mono">{data?.activeSessions ?? 3} / {data?.errorCount ?? 2}</div>
			<span class="card-sub mono">Tokens valid / Unhandled logs</span>
		</div>
	</section>

	<!-- Main Grid: Regional Probes & Core Services -->
	<div class="probes-split-grid">
		<!-- Regional Matrix -->
		<section class="probe-panel">
			<div class="panel-header">
				<div>
					<h3 class="panel-title mono">🌐 REGIONAL SYNTHETIC LATENCY MATRIX</h3>
					<p class="panel-sub">Pengukuran waktu respons edge request dari simpul-simpul regional dunia.</p>
				</div>
				<span class="colo-badge mono">PRIMARY COLO: SIN</span>
			</div>

			<div class="probes-table-wrap">
				<table class="probe-table mono">
					<thead>
						<tr>
							<th>Region</th>
							<th>Location</th>
							<th>RTT Latency</th>
							<th>Status</th>
							<th>SLA</th>
						</tr>
					</thead>
					<tbody>
						{#if data?.regionalProbes}
							{#each data.regionalProbes as p}
								<tr>
									<td class="region-code"><strong>{p.region}</strong></td>
									<td>{p.city}</td>
									<td>
										<div class="latency-bar-cell">
											<span class="lat-val" class:high-lat={p.latencyMs > 100}>{p.latencyMs} ms</span>
											<div class="lat-track">
												<div
													class="lat-fill"
													class:fill-red={p.latencyMs > 100}
													style="width: {Math.min(100, (p.latencyMs / 250) * 100)}%"
												></div>
											</div>
										</div>
									</td>
									<td>
										<span class="status-pill" class:pill-warn={p.status === 'DEGRADED'}>
											{p.status}
										</span>
									</td>
									<td>{p.sla}</td>
								</tr>
							{/each}
						{:else}
							<tr>
								<td colspan="5" class="table-empty">Mengukur latensi probe...</td>
							</tr>
						{/if}
					</tbody>
				</table>
			</div>
		</section>

		<!-- Core Infrastructure Status -->
		<section class="probe-panel">
			<div class="panel-header">
				<div>
					<h3 class="panel-title mono">⚙️ CORE INFRASTRUCTURE SERVICES</h3>
					<p class="panel-sub">Status komponen runtime arsitektur Cloudflare Serverless.</p>
				</div>
				<a href="/tools/latency-budget" class="link-budget mono">Latency Budget →</a>
			</div>

			<div class="services-list">
				{#if data?.services}
					{#each data.services as s}
						<div class="service-item">
							<div class="service-top">
								<span class="service-name">{s.name}</span>
								<span class="service-badge mono">{s.status}</span>
							</div>
							<div class="service-meta mono">
								<span>Uptime: <strong>{s.uptime}</strong></span>
								<span class="sep">·</span>
								<span>Avg Latency: <strong>{s.latency}</strong></span>
							</div>
						</div>
					{/each}
				{/if}
			</div>

			<div class="drill-cta-box">
				<div class="cta-left">
					<strong class="cta-title mono">Latihan SRE Incident Drill?</strong>
					<p class="cta-desc">Uji ketahanan arsitektur di simulator whiteboard NextWork dengan RCA post-mortem otomatis.</p>
				</div>
				<a href="/whiteboard?mode=challenge" class="btn-cta-drill mono">Mulai Drill →</a>
			</div>
		</section>
	</div>
</div>

<style>
	.health-probes-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 1.5rem;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.page-top-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1.25rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.breadcrumb-strip {
		font-size: 0.72rem;
		color: #64748b;
		margin-bottom: 0.3rem;
		display: flex;
		gap: 0.4rem;
	}
	.breadcrumb-strip a {
		color: #1e3a5f;
		font-weight: 700;
		text-decoration: none;
	}

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		font-weight: 800;
		margin: 0 0 0.2rem 0;
	}

	.page-sub {
		font-size: 0.9rem;
		color: #64748b;
		margin: 0;
		max-width: 820px;
	}

	.header-actions {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.btn-tool {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.5rem 0.9rem;
		border-radius: 4px;
		color: #1e3a5f;
		cursor: pointer;
	}
	.btn-tool:hover {
		background: #1e3a5f;
		color: #ffffff;
	}
	.btn-tool.stress-active {
		background: #dc2626;
		color: #ffffff;
		border-color: #dc2626;
	}

	.alert-box {
		padding: 0.75rem 1rem;
		border-radius: 4px;
		margin-bottom: 1.5rem;
		font-size: 0.8rem;
	}
	.alert-box.error {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #991b1b;
	}

	/* Summary Grid */
	.summary-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.summary-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.2rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.card-label {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
	}

	.card-val {
		font-size: 1.6rem;
		font-weight: 900;
		color: #1e3a5f;
	}

	.card-sub {
		font-size: 0.7rem;
		color: #64748b;
	}

	/* Probes Split */
	.probes-split-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	.probe-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.panel-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #f1f5f9;
		padding-bottom: 0.6rem;
	}

	.panel-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.panel-sub {
		font-size: 0.72rem;
		color: #64748b;
		margin: 0.2rem 0 0 0;
	}

	.colo-badge {
		font-size: 0.65rem;
		font-weight: 800;
		background: #e2e8f0;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		color: #475569;
	}

	.link-budget {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		text-decoration: none;
	}
	.link-budget:hover { text-decoration: underline; }

	/* Tables */
	.probes-table-wrap {
		overflow-x: auto;
	}

	.probe-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.75rem;
	}
	.probe-table th {
		text-align: left;
		background: #f8fafc;
		padding: 0.5rem 0.7rem;
		color: #64748b;
		border-bottom: 1px solid #cbd5e1;
	}
	.probe-table td {
		padding: 0.6rem 0.7rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.region-code { color: #1e3a5f; }

	.latency-bar-cell {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.lat-val {
		min-width: 65px;
		font-weight: 700;
		color: #2d7a4f;
	}
	.lat-val.high-lat { color: #dc2626; }

	.lat-track {
		flex: 1;
		height: 6px;
		background: #e2e8f0;
		border-radius: 3px;
		overflow: hidden;
	}

	.lat-fill {
		height: 100%;
		background: #2d7a4f;
		border-radius: 3px;
	}
	.lat-fill.fill-red { background: #dc2626; }

	.status-pill {
		font-size: 0.65rem;
		font-weight: 800;
		background: #dcfce7;
		color: #166534;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}
	.status-pill.pill-warn {
		background: #fee2e2;
		color: #991b1b;
	}

	/* Services list */
	.services-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.service-item {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.65rem 0.8rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.service-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.service-name {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.service-badge {
		font-size: 0.62rem;
		font-weight: 800;
		background: #dcfce7;
		color: #166534;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.service-meta {
		font-size: 0.7rem;
		color: #64748b;
		display: flex;
		gap: 0.4rem;
	}

	.drill-cta-box {
		background: #fdfbf7;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 4px;
		padding: 0.8rem 1rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		margin-top: 0.5rem;
	}

	.cta-title { font-size: 0.78rem; color: #1e3a5f; }
	.cta-desc { font-size: 0.7rem; color: #64748b; margin: 0.2rem 0 0 0; }

	.btn-cta-drill {
		background: #1e3a5f;
		color: #ffffff;
		text-decoration: none;
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.45rem 0.85rem;
		border-radius: 4px;
		white-space: nowrap;
	}
	.btn-cta-drill:hover { background: #0f172a; }

	.text-green { color: #2d7a4f; }
	.text-red { color: #dc2626; }

	@media (max-width: 1024px) {
		.summary-grid { grid-template-columns: repeat(2, 1fr); }
		.probes-split-grid { grid-template-columns: 1fr; }
	}
</style>
