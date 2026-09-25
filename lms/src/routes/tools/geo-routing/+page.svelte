<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type RoutingStrategy = 'ANYCAST_BGP' | 'GEODNS_EDNS';
	let selectedStrategy = $state<RoutingStrategy>('ANYCAST_BGP');

	interface DatacenterRegion {
		id: string;
		name: string;
		location: string;
		status: 'HEALTHY' | 'DEGRADED' | 'OUTAGE';
		healthCheckFailures: number;
		bgpAnnounced: boolean;
		trafficLoadRps: number;
	}

	let regions = $state<DatacenterRegion[]>([
		{ id: 'SIN', name: 'Singapore (ap-southeast-1)', location: 'Singapore', status: 'HEALTHY', healthCheckFailures: 0, bgpAnnounced: true, trafficLoadRps: 45000 },
		{ id: 'NRT', name: 'Tokyo (ap-northeast-1)', location: 'Japan', status: 'HEALTHY', healthCheckFailures: 0, bgpAnnounced: true, trafficLoadRps: 32000 },
		{ id: 'FRA', name: 'Frankfurt (eu-central-1)', location: 'Germany', status: 'HEALTHY', healthCheckFailures: 0, bgpAnnounced: true, trafficLoadRps: 28000 },
		{ id: 'IAD', name: 'Virginia (us-east-1)', location: 'United States', status: 'HEALTHY', healthCheckFailures: 0, bgpAnnounced: true, trafficLoadRps: 55000 },
	]);

	interface UserClient {
		id: string;
		city: string;
		country: string;
		ip: string;
		routedRegionId: string;
		latencyMs: number;
	}

	// Base latency matrix (ms)
	const latencyMatrix: Record<string, Record<string, number>> = {
		JKT: { SIN: 18, NRT: 72, FRA: 185, IAD: 245 },
		SYD: { SIN: 95, NRT: 110, FRA: 280, IAD: 210 },
		BER: { FRA: 12, IAD: 92, SIN: 175, NRT: 230 },
		NYC: { IAD: 15, FRA: 88, NRT: 170, SIN: 240 },
	};

	let userClients = $state<UserClient[]>([
		{ id: 'usr_jkt', city: 'Jakarta', country: '🇮🇩 Indonesia', ip: '180.252.12.9', routedRegionId: 'SIN', latencyMs: 18 },
		{ id: 'usr_syd', city: 'Sydney', country: '🇦🇺 Australia', ip: '139.130.4.5', routedRegionId: 'SIN', latencyMs: 95 },
		{ id: 'usr_ber', city: 'Berlin', country: '🇩🇪 Germany', ip: '85.214.132.1', routedRegionId: 'FRA', latencyMs: 12 },
		{ id: 'usr_nyc', city: 'New York', country: '🇺🇸 United States', ip: '66.102.1.20', routedRegionId: 'IAD', latencyMs: 15 },
	]);

	function recalculateRouting() {
		userClients.forEach((usr) => {
			const cityKey = usr.id === 'usr_jkt' ? 'JKT' : usr.id === 'usr_syd' ? 'SYD' : usr.id === 'usr_ber' ? 'BER' : 'NYC';
			const latencies = latencyMatrix[cityKey];

			// Filter only healthy regions with active BGP / DNS
			const candidates = regions.filter((r) => r.status === 'HEALTHY' && r.bgpAnnounced);
			if (candidates.length === 0) {
				usr.routedRegionId = 'NONE';
				usr.latencyMs = 999;
				return;
			}

			// Sort by lowest latency
			candidates.sort((a, b) => latencies[a.id] - latencies[b.id]);
			const best = candidates[0];
			usr.routedRegionId = best.id;
			usr.latencyMs = latencies[best.id];
		});
	}

	function triggerSingaporeCableCut() {
		const sin = regions.find((r) => r.id === 'SIN');
		if (sin) {
			sin.status = 'OUTAGE';
			sin.healthCheckFailures = 3;
			sin.bgpAnnounced = false; // BGP Route Withdrawn!
			recalculateRouting();
			addToast('🚨 EMERGENCY: Kabel Laut APCN2 Batam-Singapura putus! BGP Route ditarik, traffic Jakarta dialihkan ke Tokyo (72ms)!', 'error');
		}
	}

	function restoreAllRegions() {
		regions.forEach((r) => {
			r.status = 'HEALTHY';
			r.healthCheckFailures = 0;
			r.bgpAnnounced = true;
		});
		recalculateRouting();
		addToast('Semua datacenter & rute Anycast BGP kembali normal.', 'success');
	}
</script>

<svelte:head>
	<title>Geo-Routing, Anycast BGP & Multi-Region GSLB | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🌍 ANYCAST BGP · GEODNS · LATENCY ROUTING · MULTI-REGION FAILOVER</div>
	</div>

	<header class="header">
		<div class="header-pre">GLOBAL INFRASTRUCTURE · ZERO DOWNTIME ROUTING · EDGE NETWORK</div>
		<h1 class="page-title">Geo-Routing, Anycast BGP & GSLB Lab</h1>
		<p class="page-subtitle">
			Simulasi perutean lalu lintas global multi-datacenter: perbandingan <strong>Anycast BGP</strong> (Single Global IP dengan shortest AS-Path) vs <strong>GeoDNS</strong>, serta pengujian failover otomatis saat terjadi <strong>pemadaman kabel bawah laut</strong> regional.
		</p>
	</header>

	<div class="action-bar">
		<div class="left-group">
			<button
				type="button"
				class="btn-sel"
				class:btn-sel-active={selectedStrategy === 'ANYCAST_BGP'}
				onclick={() => selectedStrategy = 'ANYCAST_BGP'}
			>
				⚡ 1. Anycast BGP Routing (Instant &lt;5s Failover)
			</button>
			<button
				type="button"
				class="btn-sel"
				class:btn-sel-active={selectedStrategy === 'GEODNS_EDNS'}
				onclick={() => selectedStrategy = 'GEODNS_EDNS'}
			>
				🌐 2. GeoDNS + EDNS Client Subnet (TTL Cache Delays)
			</button>
		</div>

		<div class="right-group">
			<button type="button" class="btn-action btn-danger" onclick={triggerSingaporeCableCut}>
				💣 Putus Kabel Laut Singapore (Outage)
			</button>
			<button type="button" class="btn-action btn-green" onclick={restoreAllRegions}>
				🔄 Pulihkan Semua Datacenter
			</button>
		</div>
	</div>

	<!-- Datacenters Grid -->
	<div class="section-title mono">DATACENTER REGIONS & HEALTH MONITORING:</div>
	<div class="regions-grid">
		{#each regions as reg}
			<div class="region-card" class:reg-outage={reg.status === 'OUTAGE'}>
				<div class="reg-head">
					<span class="reg-id mono">{reg.id}</span>
					<span class="reg-pill" class:pill-pass={reg.status === 'HEALTHY'} class:pill-fail={reg.status === 'OUTAGE'}>
						{reg.status}
					</span>
				</div>
				<h4 class="reg-name">{reg.name}</h4>
				<div class="reg-meta mono">
					<span>BGP Status: <strong>{reg.bgpAnnounced ? 'ANNOUNCING (Active)' : 'WITHDRAWN'}</strong></span>
					<span>Failures: <strong>{reg.healthCheckFailures}/3</strong></span>
					<span>Load: <strong>{reg.trafficLoadRps.toLocaleString('id-ID')} req/s</strong></span>
				</div>
			</div>
		{/each}
	</div>

	<!-- Live User Traffic Routing Table -->
	<div class="section-title mono" style="margin-top: 2rem;">LIVE USER CLIENTS & DYNAMIC ROUTED REGIONS:</div>
	<div class="card">
		<div class="table-wrap">
			<table class="data-table mono">
				<thead>
					<tr>
						<th>Client City & Country</th>
						<th>Public IP</th>
						<th>Target Datacenter</th>
						<th>Measured RTT Latency</th>
						<th>Routing Health</th>
					</tr>
				</thead>
				<tbody>
					{#each userClients as client}
						<tr>
							<td><strong>{client.city}</strong> ({client.country})</td>
							<td>{client.ip}</td>
							<td>
								<span class="badge-dc">{client.routedRegionId}</span>
							</td>
							<td>
								<strong class:lat-good={client.latencyMs < 30} class:lat-warn={client.latencyMs >= 30 && client.latencyMs < 100} class:lat-bad={client.latencyMs >= 100}>
									{client.latencyMs} ms
								</strong>
							</td>
							<td>
								{#if client.routedRegionId === 'SIN' && regions.find((r) => r.id === 'SIN')?.status === 'OUTAGE'}
									<span class="tag-status tag-fail">PACKET LOSS 100%</span>
								{:else}
									<span class="tag-status tag-pass">OPTIMAL ROUTE</span>
								{/if}
							</td>
						</tr>
					{/each}
				</tbody>
			</table>
		</div>
	</div>

	<!-- Architecture Explanation -->
	<div class="explain-grid" style="margin-top: 1.5rem;">
		<div class="card">
			<h4 class="exp-title">⚡ Keunggulan Anycast BGP (Cloudflare / Fastly)</h4>
			<p class="exp-p">
				Semua server di Singapura, Tokyo, Frankfurt, dan Virginia membagikan 1 IP publik yang sama (misal <code>198.51.100.1</code>). Router ISP terdekat otomatis memilih rute dengan hop BGP AS-Path paling pendek. Saat datacenter mati, router menarik rute (BGP Withdraw) dan konvergensi routing internet terjadi dalam hitungan detik.
			</p>
		</div>
		<div class="card">
			<h4 class="exp-title">🌐 Keterbatasan GeoDNS Tradisional</h4>
			<p class="exp-p">
				GeoDNS bergantung pada resolver DNS lokal pengguna (Google DNS 8.8.8.8, Cloudflare 1.1.1.1). Masalah utamanya adalah <strong>DNS Caching TTL</strong>: meski server Singapura mati, jutaan browser pengguna masih menyimpan cache IP Singapura selama 300 detik sehingga pengguna mengalami blank screen.
			</p>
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

	.btn-danger { background: #a63d40; }
	.btn-green { background: #2d7a4f; }

	.section-title {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.75rem;
	}

	.regions-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1rem;
		margin-bottom: 1rem;
	}

	.region-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.reg-outage {
		border-color: #f87171;
		background: #fff5f5;
	}

	.reg-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.reg-id { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; }
	.reg-pill {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.pill-pass { background: #dcfce7; color: #166534; }
	.pill-fail { background: #fee2e2; color: #991b1b; }

	.reg-name { font-size: 0.85rem; font-weight: 700; color: #1a202c; margin: 0; }

	.reg-meta {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
		font-size: 0.72rem;
		color: #4a5568;
		margin-top: 0.35rem;
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.table-wrap {
		overflow-x: auto;
	}

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.data-table th, .data-table td {
		padding: 0.6rem 0.85rem;
		border-bottom: 1px solid #ded8cc;
		text-align: left;
	}

	.data-table th { background: #f8f6f1; color: #1e3a5f; }

	.badge-dc {
		background: #1e3a5f;
		color: #ffffff;
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.lat-good { color: #16a34a; }
	.lat-warn { color: #d97706; }
	.lat-bad { color: #dc2626; }

	.tag-status {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.tag-pass { background: #dcfce7; color: #166534; }
	.tag-fail { background: #fee2e2; color: #991b1b; }

	.explain-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.explain-grid { grid-template-columns: 1fr; }
	}

	.exp-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.4rem;
	}

	.exp-p {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	.mono { font-family: monospace; }
</style>
