<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	// Inputs
	let targetRps = $state(250);
	let vcpu = $state(4);
	let ramGb = $state(16);
	let dbStorageGb = $state(100);
	let dbIsMultiAz = $state(true);
	let cacheGb = $state(8);
	let objectStorageGb = $state(500);
	let egressGb = $state(2000); // 2 TB

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// Monthly requests calculation
	let monthlyRequests = $derived(targetRps * 60 * 60 * 24 * 30); // in millions
	let monthlyRequestsMillions = $derived((monthlyRequests / 1_000_000).toFixed(1));

	// 1. AWS Architecture Costs
	let awsCosts = $derived.by(() => {
		// ALB: ~$25 base + $0.008 per LCU-hr (rough $40)
		const albCost = 35;
		// Fargate: ~$0.04048 per vCPU-hr + $0.004445 per GB-hr * 730 hrs
		const computeCost = (vcpu * 0.04048 + ramGb * 0.004445) * 730;
		// Aurora / RDS Multi-AZ Postgres: ~$0.15/hr base + $0.115/GB storage (+ 100% for multi-AZ)
		const dbInstance = (dbIsMultiAz ? 0.28 : 0.14) * 730;
		const dbStorage = dbStorageGb * (dbIsMultiAz ? 0.23 : 0.115);
		const dbCost = dbInstance + dbStorage;
		// ElastiCache Redis: cache.t4g.small (~$0.034/hr for 1.3GB -> scaled)
		const cacheCost = Math.max(18, cacheGb * 3.5);
		// S3 Standard: $0.023 / GB
		const storageCost = objectStorageGb * 0.023;
		// AWS Data Transfer Out (Egress): $0.09 / GB after first 100GB
		const egressCost = Math.max(0, (egressGb - 100) * 0.09);

		const total = albCost + computeCost + dbCost + cacheCost + storageCost + egressCost;
		return {
			compute: computeCost,
			database: dbCost,
			cache: cacheCost,
			storage: storageCost,
			egress: egressCost,
			networking: albCost,
			total,
		};
	});

	// 2. Cloudflare + Serverless Architecture Costs
	let cfCosts = $derived.by(() => {
		// CF Workers Paid: $5 base (includes 10M req) + $0.30 per million + CPU time ($0.02/M CPU ms)
		const reqCost = 5 + Math.max(0, (targetRps * 2.592 - 10) * 0.3);
		const computeCost = reqCost;
		// Supabase / Neon / Cloudflare D1:
		const dbCost = Math.max(25, 25 + Math.max(0, (dbStorageGb - 10) * 0.125));
		// Upstash Redis: $0.20 per 100k requests or $10 base
		const cacheCost = 15;
		// R2 Object Storage: $0.015 / GB
		const storageCost = objectStorageGb * 0.015;
		// Cloudflare R2 & Workers Egress: ZERO DOLLARS ($0.00/GB!)
		const egressCost = 0;
		const networking = 0; // Included in CF Anycast

		const total = computeCost + dbCost + cacheCost + storageCost + egressCost + networking;
		return {
			compute: computeCost,
			database: dbCost,
			cache: cacheCost,
			storage: storageCost,
			egress: egressCost,
			networking,
			total,
		};
	});

	// 3. GCP Architecture Costs
	let gcpCosts = $derived.by(() => {
		const loadBalancer = 22;
		// Cloud Run: ~$0.00002400 per vCPU-sec + memory
		const computeCost = (vcpu * 0.038 + ramGb * 0.0042) * 730;
		// Cloud SQL Postgres
		const dbCost = (dbIsMultiAz ? 0.25 : 0.13) * 730 + dbStorageGb * 0.17;
		// Memorystore
		const cacheCost = Math.max(25, cacheGb * 4.2);
		// Cloud Storage: $0.020/GB
		const storageCost = objectStorageGb * 0.02;
		// GCP Egress: $0.12 / GB
		const egressCost = Math.max(0, (egressGb - 100) * 0.11);

		const total = loadBalancer + computeCost + dbCost + cacheCost + storageCost + egressCost;
		return {
			compute: computeCost,
			database: dbCost,
			cache: cacheCost,
			storage: storageCost,
			egress: egressCost,
			networking: loadBalancer,
			total,
		};
	});

	// 4. Hetzner Cloud / Dedicated Costs
	let hetznerCosts = $derived.by(() => {
		// Hetzner CPX41 (8 vCPU, 16GB RAM) ~ €27 (~$30)
		const computeCost = Math.max(15, (vcpu / 4) * 22);
		// Managed DB or Self-hosted on Volume:
		const dbCost = 25 + dbStorageGb * 0.05;
		// Local Redis container
		const cacheCost = 5;
		// Storage Box / S3 compatible: €3.5 / 1TB
		const storageCost = Math.max(4, (objectStorageGb / 1000) * 4);
		// 20 TB included free egress
		const egressCost = egressGb > 20000 ? (egressGb - 20000) * 0.001 : 0;
		const networking = 4; // Floating IP

		const total = computeCost + dbCost + cacheCost + storageCost + egressCost + networking;
		return {
			compute: computeCost,
			database: dbCost,
			cache: cacheCost,
			storage: storageCost,
			egress: egressCost,
			networking,
			total,
		};
	});

	// Egress Shock Percentage on AWS
	let awsEgressPercent = $derived(((awsCosts.egress / awsCosts.total) * 100).toFixed(0));
	let cfSavingsVsAws = $derived((awsCosts.total - cfCosts.total).toFixed(0));
	let hetznerSavingsVsAws = $derived((awsCosts.total - hetznerCosts.total).toFixed(0));

	function copyReport() {
		const md = `# Cloud Architecture Cost Sizing Report
- Target Traffic: ${targetRps} req/s (~${monthlyRequestsMillions}M req/mo)
- Hardware Spec: ${vcpu} vCPU, ${ramGb}GB RAM, ${dbStorageGb}GB DB (${dbIsMultiAz ? 'Multi-AZ' : 'Single-AZ'})
- Egress Bandwidth: ${egressGb} GB/mo (${(egressGb / 1000).toFixed(1)} TB)

## Cost Comparison (Monthly)
1. **Cloudflare Serverless**: $${cfCosts.total.toFixed(0)}/mo
   - Compute: $${cfCosts.compute.toFixed(0)} | DB: $${cfCosts.database.toFixed(0)} | Egress: $0.00 (Zero Egress!)
2. **Hetzner Cloud**: $${hetznerCosts.total.toFixed(0)}/mo
   - Compute: $${hetznerCosts.compute.toFixed(0)} | DB: $${hetznerCosts.database.toFixed(0)} | Egress: $${hetznerCosts.egress.toFixed(0)}
3. **AWS (Amazon Web Services)**: $${awsCosts.total.toFixed(0)}/mo
   - Compute: $${awsCosts.compute.toFixed(0)} | DB: $${awsCosts.database.toFixed(0)} | Egress: $${awsCosts.egress.toFixed(0)} (${awsEgressPercent}% of bill)
4. **Google Cloud (GCP)**: $${gcpCosts.total.toFixed(0)}/mo
   - Compute: $${gcpCosts.compute.toFixed(0)} | DB: $${gcpCosts.database.toFixed(0)} | Egress: $${gcpCosts.egress.toFixed(0)}

## Recommendation
${Number(awsEgressPercent) > 25 ? `⚠️ AWS Egress Shock detected! Data transfer accounts for ${awsEgressPercent}% of your AWS bill. Routing assets through Cloudflare R2 will save ~$${awsCosts.egress.toFixed(0)}/mo.` : 'Topology is compute/database bound. Consider caching frequent queries in Redis.'}`;

		navigator.clipboard.writeText(md);
		toast.success('Laporan estimasi biaya disalin ke clipboard!');
	}

	function setPreset(preset: 'startup' | 'scaleup' | 'enterprise') {
		if (preset === 'startup') {
			targetRps = 50;
			vcpu = 2;
			ramGb = 4;
			dbStorageGb = 30;
			dbIsMultiAz = false;
			cacheGb = 2;
			objectStorageGb = 100;
			egressGb = 500;
		} else if (preset === 'scaleup') {
			targetRps = 350;
			vcpu = 8;
			ramGb = 32;
			dbStorageGb = 250;
			dbIsMultiAz = true;
			cacheGb = 16;
			objectStorageGb = 2000;
			egressGb = 5000;
		} else {
			targetRps = 1500;
			vcpu = 32;
			ramGb = 128;
			dbStorageGb = 1000;
			dbIsMultiAz = true;
			cacheGb = 64;
			objectStorageGb = 10000;
			egressGb = 25000;
		}
		toast.info(`Preset "${preset}" dimuat.`);
	}
</script>

<svelte:head>
	<title>Cloud Architecture Sizing & Cost Calculator | NextWork</title>
</svelte:head>

<div class="calculator-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">💰 MULTI-CLOUD FINOPS SIZER</div>
	</div>

	<header class="header">
		<div class="header-pre">INFRASTRUCTURE CAPACITY PLANNING & FINOPS</div>
		<h1 class="page-title">Cloud Architecture Sizing & Cost Estimator</h1>
		<p class="page-subtitle">
			Hitung estimasi tagihan bulanan arsitektur Anda di 4 penyedia cloud terkemuka (AWS, Cloudflare, GCP, Hetzner). Deteksi <strong>Egress Tax Shock</strong> dan temukan arsitektur paling efisien biaya.
		</p>
	</header>

	<!-- Quick Presets -->
	<div class="presets-row">
		<span class="preset-label">Pilih Scale Profile:</span>
		<button type="button" class="btn-preset" onclick={() => setPreset('startup')}>
			🌱 Early MVP (50 RPS)
		</button>
		<button type="button" class="btn-preset active" onclick={() => setPreset('scaleup')}>
			🚀 Growth Scaleup (350 RPS)
		</button>
		<button type="button" class="btn-preset" onclick={() => setPreset('enterprise')}>
			🏢 Enterprise Scale (1,500 RPS)
		</button>

		<div class="spacer"></div>
		<button type="button" class="btn-export" onclick={copyReport}>
			📋 Salin Laporan FinOps (MD)
		</button>
	</div>

	<!-- Main Layout: Sizing Inputs & Cost Matrix -->
	<div class="main-grid">
		<!-- Left: Param Controls -->
		<div class="card params-card">
			<h2 class="card-title">🎛️ Parameter Beban & Kapasitas</h2>

			<!-- RPS Slider -->
			<div class="param-group">
				<div class="param-header">
					<label for="rps-input" class="param-label">Target Traffic (Peak RPS)</label>
					<span class="param-val">{targetRps} req/sec</span>
				</div>
				<input id="rps-input" type="range" min="10" max="3000" step="10" bind:value={targetRps} class="slider" />
				<div class="param-hint">Estimasi: ~{monthlyRequestsMillions} Juta HTTP requests per bulan.</div>
			</div>

			<!-- Compute CPU/RAM -->
			<div class="param-row-2">
				<div class="param-group">
					<div class="param-header">
						<label for="vcpu-input" class="param-label">vCPU Cores</label>
						<span class="param-val">{vcpu} Cores</span>
					</div>
					<input id="vcpu-input" type="range" min="1" max="64" step="1" bind:value={vcpu} class="slider" />
				</div>
				<div class="param-group">
					<div class="param-header">
						<label for="ram-input" class="param-label">Total RAM (GB)</label>
						<span class="param-val">{ramGb} GB</span>
					</div>
					<input id="ram-input" type="range" min="2" max="256" step="2" bind:value={ramGb} class="slider" />
				</div>
			</div>

			<!-- Database Storage & HA -->
			<div class="param-group">
				<div class="param-header">
					<label for="db-storage-input" class="param-label">Database Storage (GB)</label>
					<span class="param-val">{dbStorageGb} GB</span>
				</div>
				<input id="db-storage-input" type="range" min="10" max="2000" step="10" bind:value={dbStorageGb} class="slider" />
				<label class="checkbox-label">
					<input type="checkbox" bind:checked={dbIsMultiAz} />
					<span>Aktifkan Multi-AZ High Availability (Failover Replica)</span>
				</label>
			</div>

			<!-- Cache RAM -->
			<div class="param-group">
				<div class="param-header">
					<label for="cache-input" class="param-label">Redis Cache Memory (GB)</label>
					<span class="param-val">{cacheGb} GB</span>
				</div>
				<input id="cache-input" type="range" min="1" max="64" step="1" bind:value={cacheGb} class="slider" />
			</div>

			<!-- Object Storage & Egress -->
			<div class="param-row-2">
				<div class="param-group">
					<div class="param-header">
						<label for="s3-input" class="param-label">Object Storage (GB)</label>
						<span class="param-val">{objectStorageGb} GB</span>
					</div>
					<input id="s3-input" type="range" min="50" max="20000" step="50" bind:value={objectStorageGb} class="slider" />
				</div>
				<div class="param-group">
					<div class="param-header">
						<label for="egress-input" class="param-label">Monthly Egress (Bandwidth)</label>
						<span class="param-val">{(egressGb / 1000).toFixed(1)} TB</span>
					</div>
					<input id="egress-input" type="range" min="100" max="50000" step="100" bind:value={egressGb} class="slider" />
				</div>
			</div>
		</div>

		<!-- Right: Comparison Breakdown Matrix -->
		<div class="comparison-column">
			<!-- Alert / FinOps Insight Banner -->
			{#if Number(awsEgressPercent) >= 20}
				<div class="alert-box warning">
					<div class="alert-icon">⚠️</div>
					<div class="alert-body">
						<div class="alert-title">AWS Egress Shock Alert ({awsEgressPercent}% dari total tagihan)</div>
						<div class="alert-desc">
							Biaya data transfer keluar AWS mencapai <strong>${awsCosts.egress.toFixed(0)}/bulan</strong>. Dengan memindahkan asset bucket ke <strong>Cloudflare R2</strong>, biaya egress menjadi <strong>$0</strong> tanpa biaya penalti transfer.
						</div>
					</div>
				</div>
			{/if}

			<!-- Multi-Cloud Pricing Cards Grid -->
			<div class="cards-grid">
				<!-- Cloudflare Card -->
				<div class="cloud-card highlight">
					<div class="card-badge recommended">PALING EFISIEN</div>
					<div class="cloud-head">
						<div class="cloud-name">⚡ Cloudflare Serverless</div>
						<div class="cloud-price">
							${cfCosts.total.toFixed(0)}<span class="per-mo">/bulan</span>
						</div>
					</div>
					<div class="breakdown-list">
						<div class="b-row"><span>Workers Compute:</span><span>${cfCosts.compute.toFixed(0)}</span></div>
						<div class="b-row"><span>Managed D1/DB:</span><span>${cfCosts.database.toFixed(0)}</span></div>
						<div class="b-row"><span>Upstash Cache:</span><span>${cfCosts.cache.toFixed(0)}</span></div>
						<div class="b-row"><span>R2 Storage:</span><span>${cfCosts.storage.toFixed(0)}</span></div>
						<div class="b-row free"><span>Egress Bandwidth:</span><span class="badge-free">GRATIS ($0)</span></div>
					</div>
					<div class="savings-tag">Hemat ${cfSavingsVsAws}/bln vs AWS</div>
				</div>

				<!-- Hetzner Card -->
				<div class="cloud-card">
					<div class="card-badge">BARE METAL / DEDICATED</div>
					<div class="cloud-head">
						<div class="cloud-name">🇩🇪 Hetzner Cloud</div>
						<div class="cloud-price">
							${hetznerCosts.total.toFixed(0)}<span class="per-mo">/bulan</span>
						</div>
					</div>
					<div class="breakdown-list">
						<div class="b-row"><span>CPX Compute:</span><span>${hetznerCosts.compute.toFixed(0)}</span></div>
						<div class="b-row"><span>Attached DB Disk:</span><span>${hetznerCosts.database.toFixed(0)}</span></div>
						<div class="b-row"><span>Local Redis:</span><span>${hetznerCosts.cache.toFixed(0)}</span></div>
						<div class="b-row"><span>Storage Box:</span><span>${hetznerCosts.storage.toFixed(0)}</span></div>
						<div class="b-row"><span>Egress (20TB Free):</span><span>${hetznerCosts.egress.toFixed(0)}</span></div>
					</div>
					<div class="savings-tag">Hemat ${hetznerSavingsVsAws}/bln vs AWS</div>
				</div>

				<!-- AWS Card -->
				<div class="cloud-card" class:danger-outline={Number(awsEgressPercent) >= 20}>
					<div class="card-badge aws">ENTERPRISE HYPERSCALER</div>
					<div class="cloud-head">
						<div class="cloud-name">🟧 AWS (Amazon)</div>
						<div class="cloud-price">
							${awsCosts.total.toFixed(0)}<span class="per-mo">/bulan</span>
						</div>
					</div>
					<div class="breakdown-list">
						<div class="b-row"><span>Fargate Compute:</span><span>${awsCosts.compute.toFixed(0)}</span></div>
						<div class="b-row"><span>RDS Aurora DB:</span><span>${awsCosts.database.toFixed(0)}</span></div>
						<div class="b-row"><span>ElastiCache Redis:</span><span>${awsCosts.cache.toFixed(0)}</span></div>
						<div class="b-row"><span>S3 Standard:</span><span>${awsCosts.storage.toFixed(0)}</span></div>
						<div class="b-row" class:alert-text={Number(awsEgressPercent) >= 20}>
							<span>Data Egress ($0.09/GB):</span>
							<strong>${awsCosts.egress.toFixed(0)}</strong>
						</div>
					</div>
					<div class="note-tag">SLA 99.99% & Ekosistem Lengkap</div>
				</div>

				<!-- GCP Card -->
				<div class="cloud-card">
					<div class="card-badge">HYPERSCALER</div>
					<div class="cloud-head">
						<div class="cloud-name">🔷 Google Cloud (GCP)</div>
						<div class="cloud-price">
							${gcpCosts.total.toFixed(0)}<span class="per-mo">/bulan</span>
						</div>
					</div>
					<div class="breakdown-list">
						<div class="b-row"><span>Cloud Run:</span><span>${gcpCosts.compute.toFixed(0)}</span></div>
						<div class="b-row"><span>Cloud SQL DB:</span><span>${gcpCosts.database.toFixed(0)}</span></div>
						<div class="b-row"><span>Memorystore:</span><span>${gcpCosts.cache.toFixed(0)}</span></div>
						<div class="b-row"><span>Cloud Storage:</span><span>${gcpCosts.storage.toFixed(0)}</span></div>
						<div class="b-row"><span>Data Egress ($0.11/GB):</span><span>${gcpCosts.egress.toFixed(0)}</span></div>
					</div>
					<div class="note-tag">Kuat untuk AI & BigQuery</div>
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.calculator-page {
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
		margin-bottom: 1.75rem;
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
		font-size: 2.1rem;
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

	.presets-row {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.6rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1rem;
		margin-bottom: 2rem;
	}

	.preset-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-preset {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.4rem 0.75rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		color: #1e3a5f;
		cursor: pointer;
		transition: all 0.15s;
	}

	.btn-preset:hover {
		background: #eef2f6;
		border-color: #1e3a5f;
	}

	.spacer {
		flex: 1;
	}

	.btn-export {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.4rem 0.85rem;
		background: #1e3a5f;
		border: none;
		border-radius: 6px;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-export:hover {
		background: #142842;
	}

	.main-grid {
		display: grid;
		grid-template-columns: 460px 1fr;
		gap: 1.75rem;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 10px;
		padding: 1.5rem;
	}

	.card-title {
		font-size: 1.1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1.25rem;
		border-bottom: 1px solid #f0eee6;
		padding-bottom: 0.6rem;
	}

	.param-group {
		margin-bottom: 1.25rem;
	}

	.param-row-2 {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	.param-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.35rem;
	}

	.param-label {
		font-size: 0.82rem;
		font-weight: 600;
		color: #2d3748;
	}

	.param-val {
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
		font-family: monospace;
	}

	.slider {
		width: 100%;
		height: 6px;
		border-radius: 3px;
		background: #ded8cc;
		outline: none;
		cursor: pointer;
	}

	.param-hint {
		font-size: 0.75rem;
		color: #718096;
		margin-top: 0.25rem;
	}

	.checkbox-label {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-top: 0.5rem;
		font-size: 0.8rem;
		color: #4a5568;
		cursor: pointer;
	}

	.comparison-column {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.alert-box {
		display: flex;
		gap: 0.85rem;
		padding: 1rem 1.25rem;
		border-radius: 8px;
		background: #fffbeb;
		border: 1px solid #fef3c7;
	}

	.alert-box.warning {
		background: #fffbeb;
		border-color: #fde68a;
	}

	.alert-icon {
		font-size: 1.4rem;
	}

	.alert-title {
		font-size: 0.9rem;
		font-weight: 700;
		color: #92400e;
		margin-bottom: 0.25rem;
	}

	.alert-desc {
		font-size: 0.82rem;
		color: #78350f;
		line-height: 1.45;
	}

	.cards-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1rem;
	}

	.cloud-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		position: relative;
		display: flex;
		flex-direction: column;
	}

	.cloud-card.highlight {
		border: 2px solid #2d7a4f;
		background: #f4faf6;
	}

	.cloud-card.danger-outline {
		border: 2px solid #a63d40;
	}

	.card-badge {
		font-size: 0.65rem;
		font-weight: 800;
		letter-spacing: 0.5px;
		color: #4a5568;
		text-transform: uppercase;
		margin-bottom: 0.5rem;
	}

	.card-badge.recommended {
		color: #2d7a4f;
	}

	.card-badge.aws {
		color: #d97706;
	}

	.cloud-head {
		margin-bottom: 1rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.75rem;
	}

	.cloud-name {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.cloud-price {
		font-size: 1.75rem;
		font-weight: 800;
		color: #1a202c;
		font-family: 'Source Serif 4', Georgia, serif;
	}

	.per-mo {
		font-size: 0.8rem;
		font-weight: 500;
		color: #718096;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.breakdown-list {
		display: flex;
		flex-direction: column;
		gap: 0.45rem;
		font-size: 0.78rem;
		margin-bottom: 1.25rem;
		flex: 1;
	}

	.b-row {
		display: flex;
		justify-content: space-between;
		color: #4a5568;
	}

	.b-row.free {
		color: #2d7a4f;
		font-weight: 600;
	}

	.badge-free {
		background: #e6f4ea;
		color: #2d7a4f;
		padding: 0.1rem 0.35rem;
		border-radius: 4px;
		font-weight: 700;
		font-size: 0.7rem;
	}

	.savings-tag {
		background: #2d7a4f;
		color: #ffffff;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.35rem;
		border-radius: 4px;
		text-align: center;
	}

	.note-tag {
		background: #f8f6f1;
		color: #718096;
		font-size: 0.72rem;
		font-weight: 600;
		padding: 0.35rem;
		border-radius: 4px;
		text-align: center;
		border: 1px solid #ded8cc;
	}

	.alert-text {
		color: #a63d40;
		font-weight: 700;
	}
</style>
