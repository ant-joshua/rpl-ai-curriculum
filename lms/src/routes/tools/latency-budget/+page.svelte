<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ServiceSpan {
		id: string;
		name: string;
		service: string;
		startMs: number;
		durationMs: number;
		isCriticalPath: boolean;
		isParallel: boolean;
		p99JitterMs: number;
		canDegradeGracefully: boolean;
	}

	const PRESETS = [
		{
			id: 'checkout-topology',
			name: 'E-Commerce Checkout Flow (P99 SLA: 150ms)',
			targetSlaMs: 150,
			spans: [
				{ id: 's1', name: 'TLS Termination & WAF Inspection', service: 'Edge Gateway', startMs: 0, durationMs: 12, isCriticalPath: true, isParallel: false, p99JitterMs: 5, canDegradeGracefully: false },
				{ id: 's2', name: 'JWT Auth & Session Claims Verify', service: 'Auth Service', startMs: 12, durationMs: 15, isCriticalPath: true, isParallel: false, p99JitterMs: 10, canDegradeGracefully: false },
				// Parallel Fan-out phase
				{ id: 's3', name: 'Cart Validation & Lock Items', service: 'Cart Service', startMs: 27, durationMs: 35, isCriticalPath: true, isParallel: true, p99JitterMs: 40, canDegradeGracefully: false },
				{ id: 's4', name: 'Pricing Engine & Coupon Rebate', service: 'Discount Service', startMs: 27, durationMs: 25, isCriticalPath: false, isParallel: true, p99JitterMs: 20, canDegradeGracefully: false },
				{ id: 's5', name: 'ML Cross-Sell Recommendations', service: 'Recs Engine', startMs: 27, durationMs: 85, isCriticalPath: false, isParallel: true, p99JitterMs: 160, canDegradeGracefully: true },
				{ id: 's6', name: 'Fraud Scoring & Velocity Check', service: 'Risk Service', startMs: 27, durationMs: 30, isCriticalPath: false, isParallel: true, p99JitterMs: 25, canDegradeGracefully: false },
				// Sequential settlement phase
				{ id: 's7', name: 'Payment Capture & 3D Secure', service: 'Stripe Gateway', startMs: 62, durationMs: 55, isCriticalPath: true, isParallel: false, p99JitterMs: 90, canDegradeGracefully: false },
				{ id: 's8', name: 'Double-Entry ACID Ledger Commit', service: 'PostgreSQL RDS', startMs: 117, durationMs: 20, isCriticalPath: true, isParallel: false, p99JitterMs: 15, canDegradeGracefully: false }
			] as ServiceSpan[]
		},
		{
			id: 'feed-topology',
			name: 'Social Timeline Feed Assembly (P99 SLA: 80ms)',
			targetSlaMs: 80,
			spans: [
				{ id: 'f1', name: 'DNS & Edge Anycast Handshake', service: 'Cloudflare Edge', startMs: 0, durationMs: 8, isCriticalPath: true, isParallel: false, p99JitterMs: 4, canDegradeGracefully: false },
				{ id: 'f2', name: 'Token Cache Lookup', service: 'Edge Redis', startMs: 8, durationMs: 4, isCriticalPath: true, isParallel: false, p99JitterMs: 2, canDegradeGracefully: false },
				// Parallel Fan-out
				{ id: 'f3', name: 'Graph Follower In-Memory Fanout', service: 'Social Graph', startMs: 12, durationMs: 38, isCriticalPath: true, isParallel: true, p99JitterMs: 45, canDegradeGracefully: false },
				{ id: 'f4', name: 'Realtime Ad Auction & Bidding', service: 'Ad Engine', startMs: 12, durationMs: 65, isCriticalPath: false, isParallel: true, p99JitterMs: 120, canDegradeGracefully: true },
				{ id: 'f5', name: 'Trending Hashtags Fetch', service: 'Trending Aggregator', startMs: 12, durationMs: 20, isCriticalPath: false, isParallel: true, p99JitterMs: 15, canDegradeGracefully: true },
				// Post retrieval
				{ id: 'f6', name: 'MGET Post Hydration (10 Items)', service: 'Feed Redis Cluster', startMs: 50, durationMs: 15, isCriticalPath: true, isParallel: false, p99JitterMs: 8, canDegradeGracefully: false }
			] as ServiceSpan[]
		}
	];

	let selectedPresetIdx = $state(0);
	let activePreset = $derived(PRESETS[selectedPresetIdx]);

	let spans = $state<ServiceSpan[]>(JSON.parse(JSON.stringify(PRESETS[0].spans)));
	let targetSlaMs = $state(PRESETS[0].targetSlaMs);

	// Mitigation Toggles
	let enableHedgedRequests = $state(false);
	let enableAggressiveTimeouts = $state(false);
	let enableTier1Cache = $state(false);

	// Fan-out Tail Latency Simulation Parameters
	let fanoutCount = $state(15);
	let singleServiceP99Percent = $state(1); // 1% chance of hitting p99 spike

	function loadPreset(idx: number) {
		selectedPresetIdx = idx;
		spans = JSON.parse(JSON.stringify(PRESETS[idx].spans));
		targetSlaMs = PRESETS[idx].targetSlaMs;
		addToast(`Loaded topology preset: ${PRESETS[idx].name}`, 'info');
	}

	// Calculated effective spans with mitigations
	let simulatedSpans = $derived.by(() => {
		return spans.map(s => {
			let dur = s.durationMs;
			let jitter = s.p99JitterMs;

			if (enableTier1Cache && s.service.includes('Redis')) {
				dur = Math.max(1, Math.round(dur * 0.4));
				jitter = Math.max(1, Math.round(jitter * 0.2));
			}

			if (enableHedgedRequests && s.isParallel) {
				// Hedged request cuts tail jitter by 70%
				jitter = Math.round(jitter * 0.3);
			}

			if (enableAggressiveTimeouts && s.canDegradeGracefully) {
				// Cap long running non-critical service duration
				if (dur > 40) {
					dur = 40;
					jitter = 0;
				}
			}

			return {
				...s,
				effectiveDuration: dur,
				effectiveJitter: jitter
			};
		});
	});

	// Metrics
	let metrics = $derived.by(() => {
		let maxEndMs = 0;
		let maxEndP99Ms = 0;

		for (const s of simulatedSpans) {
			const endP50 = s.startMs + s.effectiveDuration;
			const endP99 = s.startMs + s.effectiveDuration + s.effectiveJitter;
			if (endP50 > maxEndMs) maxEndMs = endP50;
			if (endP99 > maxEndP99Ms) maxEndP99Ms = endP99;
		}

		// Tail Latency Amplification Formula: 1 - (1 - p)^N
		const p = singleServiceP99Percent / 100;
		const tailProbability = (1 - Math.pow(1 - p, fanoutCount)) * 100;

		const slaStatusP50 = maxEndMs <= targetSlaMs ? 'MEETS_SLA' : 'SLA_BREACH';
		const slaStatusP99 = maxEndP99Ms <= targetSlaMs ? 'MEETS_SLA' : 'SLA_BREACH';

		return {
			p50TotalMs: maxEndMs,
			p99TotalMs: maxEndP99Ms,
			tailProbability: tailProbability.toFixed(1),
			slaStatusP50,
			slaStatusP99
		};
	});

	function exportBudgetMarkdown() {
		const md = `# Distributed Latency Budget & Critical Path SLA Review
**Topology**: ${activePreset.name}
**Target SLA**: ${targetSlaMs}ms P99
**Calculated P50 Latency**: ${metrics.p50TotalMs}ms (${metrics.slaStatusP50})
**Calculated P99 Tail Latency**: ${metrics.p99TotalMs}ms (${metrics.slaStatusP99})
**Tail Latency Amplification**: Across ${fanoutCount} parallel fan-out calls with ${singleServiceP99Percent}% individual P99 jitter, **${metrics.tailProbability}%** of requests suffer P99 tail latency.

---

## Active Staff SRE Mitigations
- Hedged Requests (Duplicate after P95): **${enableHedgedRequests ? 'ENABLED' : 'DISABLED'}**
- Aggressive Timeout + Graceful Fallback: **${enableAggressiveTimeouts ? 'ENABLED' : 'DISABLED'}**
- Tier-1 In-Memory Caching: **${enableTier1Cache ? 'ENABLED' : 'DISABLED'}**

---

## Microservices Span Waterfall
| Span Name | Service | Start (ms) | P50 (ms) | P99 Jitter (ms) | Critical Path |
|---|---|---|---|---|---|
${simulatedSpans.map(s => `| ${s.name} | ${s.service} | ${s.startMs}ms | ${s.effectiveDuration}ms | +${s.effectiveJitter}ms | ${s.isCriticalPath ? '🔥 YES' : 'NO'} |`).join('\n')}

---
*Generated by NextWork Distributed Latency Budget Studio*
`;
		navigator.clipboard.writeText(md);
		addToast('Laporan Latency Budget Markdown berhasil disalin!', 'success');
	}
</script>

<svelte:head>
	<title>Distributed Latency Budget & Waterfall Studio | NextWork Engineering</title>
</svelte:head>

<div class="tool-page">
	<header class="tool-header">
		<div class="header-breadcrumb">
			<a href="/tracks" class="crumb-link">Career Tracks</a>
			<span class="crumb-sep">/</span>
			<a href="/tools/edge-bench" class="crumb-link">Performance & SRE</a>
			<span class="crumb-sep">/</span>
			<span class="crumb-current">Distributed Latency Budget & Waterfall Studio</span>
		</div>

		<div class="header-main">
			<div>
				<div class="badge-row">
					<span class="staff-badge mono">STAFF SRE & PERFORMANCE</span>
					<span class="version-tag mono">CRITICAL PATH & P99 TAIL AMPLIFICATION</span>
				</div>
				<h1 class="tool-title">Distributed Latency Budget & Critical Path Waterfall</h1>
				<p class="tool-subtitle">
					Visualisasikan eksekusi microservices waterfall, tentukan Critical Path, simulasikan fenomena Tail Latency Amplification pada pemanggilan paralel, dan uji mitigasi Hedged Requests.
				</p>
			</div>

			<div class="header-actions">
				<button class="btn-action btn-export" onclick={exportBudgetMarkdown}>
					📋 Salin Analisis SLA (Markdown)
				</button>
			</div>
		</div>
	</header>

	<!-- Metrics Top Bar -->
	<section class="metrics-grid">
		<div class="metric-card">
			<span class="card-lbl mono">TARGET SLA DEADLINE</span>
			<div class="metric-val mono">{targetSlaMs} <span class="unit">ms</span></div>
			<span class="metric-hint">SLO Budget Maximum</span>
		</div>

		<div class="metric-card" class:card-breach={metrics.slaStatusP50 === 'SLA_BREACH'}>
			<span class="card-lbl mono">P50 CRITICAL PATH</span>
			<div class="metric-val mono" class:text-green={metrics.slaStatusP50 === 'MEETS_SLA'} class:text-red={metrics.slaStatusP50 === 'SLA_BREACH'}>
				{metrics.p50TotalMs} <span class="unit">ms</span>
			</div>
			<span class="metric-hint mono">{metrics.slaStatusP50 === 'MEETS_SLA' ? '✓ WITHIN SLA BUDGET' : '⚠️ BREACHES SLA'}</span>
		</div>

		<div class="metric-card" class:card-breach={metrics.slaStatusP99 === 'SLA_BREACH'}>
			<span class="card-lbl mono">P99 TAIL LATENCY</span>
			<div class="metric-val mono" class:text-green={metrics.slaStatusP99 === 'MEETS_SLA'} class:text-red={metrics.slaStatusP99 === 'SLA_BREACH'}>
				{metrics.p99TotalMs} <span class="unit">ms</span>
			</div>
			<span class="metric-hint mono">{metrics.slaStatusP99 === 'MEETS_SLA' ? '✓ P99 ACCEPTABLE' : '🔴 P99 TAIL BREACH'}</span>
		</div>

		<div class="metric-card">
			<span class="card-lbl mono">TAIL LATENCY AMPLIFICATION</span>
			<div class="metric-val mono text-amber">
				{metrics.tailProbability}%
			</div>
			<span class="metric-hint">Reqs terkena P99 spike ({fanoutCount} parallel backends)</span>
		</div>
	</section>

	<!-- Preset Bar -->
	<div class="preset-bar">
		<span class="preset-label mono">TOPOLOGY PRESET:</span>
		{#each PRESETS as p, idx}
			<button
				type="button"
				class="btn-preset-chip mono"
				class:active={selectedPresetIdx === idx}
				onclick={() => loadPreset(idx)}
			>
				{p.name}
			</button>
		{/each}
	</div>

	<!-- Staff SRE Mitigations Controls -->
	<section class="mitigations-toolbar">
		<div class="mitigation-header">
			<strong class="mit-title mono">⚡ STAFF SRE LATENCY MITIGATIONS:</strong>
			<span class="mit-desc">Aktifkan pola ketahanan sistem untuk memangkas P99 tail latency tanpa menambah server fisik.</span>
		</div>

		<div class="toggle-pills">
			<label class="toggle-pill" class:active={enableHedgedRequests}>
				<input type="checkbox" bind:checked={enableHedgedRequests} />
				<span class="pill-title mono">Hedged Requests</span>
				<span class="pill-desc">Kirim request duplikat otomatis di p95 mark</span>
			</label>

			<label class="toggle-pill" class:active={enableAggressiveTimeouts}>
				<input type="checkbox" bind:checked={enableAggressiveTimeouts} />
				<span class="pill-title mono">Aggressive Timeout + Fallback</span>
				<span class="pill-desc">Cap service non-kritis di 40ms, degradasi parsial</span>
			</label>

			<label class="toggle-pill" class:active={enableTier1Cache}>
				<input type="checkbox" bind:checked={enableTier1Cache} />
				<span class="pill-title mono">Tier-1 Edge Cache</span>
				<span class="pill-desc">Pangkas Redis lookup dari 4ms ke 1ms</span>
			</label>
		</div>
	</section>

	<div class="content-split">
		<!-- Left: Waterfall Timeline Visualizer -->
		<section class="waterfall-container">
			<div class="waterfall-head">
				<h3 class="waterfall-title mono">SPAN EXECUTION WATERFALL (CRITICAL PATH)</h3>
				<div class="timeline-ruler mono">
					<span>0ms</span>
					<span>50ms</span>
					<span>100ms</span>
					<span>150ms</span>
					<span>200ms+</span>
				</div>
			</div>

			<div class="spans-list">
				{#each simulatedSpans as span (span.id)}
					<div class="span-row" class:critical={span.isCriticalPath}>
						<div class="span-meta">
							<div class="span-name-row">
								<strong class="span-name">{span.name}</strong>
								{#if span.isCriticalPath}
									<span class="badge-critical mono">CRITICAL PATH</span>
								{/if}
								{#if span.isParallel}
									<span class="badge-parallel mono">PARALLEL</span>
								{/if}
							</div>
							<div class="span-service mono">
								{span.service} · {span.startMs}ms → {span.startMs + span.effectiveDuration}ms (+{span.effectiveJitter}ms p99)
							</div>
						</div>

						<div class="waterfall-track">
							<!-- Target SLA Line -->
							<div class="sla-vertical-marker" style="left: {Math.min(100, (targetSlaMs / 250) * 100)}%"></div>

							<!-- Base P50 Bar -->
							<div
								class="bar-span bar-p50"
								style="left: {(span.startMs / 250) * 100}%; width: {(span.effectiveDuration / 250) * 100}%"
								title="P50 duration: {span.effectiveDuration}ms"
							></div>

							<!-- P99 Jitter Bar -->
							<div
								class="bar-span bar-p99"
								style="left: {((span.startMs + span.effectiveDuration) / 250) * 100}%; width: {(span.effectiveJitter / 250) * 100}%"
								title="P99 Jitter: +{span.effectiveJitter}ms"
							></div>
						</div>
					</div>
				{/each}
			</div>
		</section>

		<!-- Right: Tail Latency Theory & Math Calculator -->
		<aside class="math-panel">
			<div class="math-card">
				<h4 class="math-title mono">THE MATH: TAIL LATENCY AMPLIFICATION</h4>
				<p class="math-desc">
					Jika satu halaman web melakukan $N$ pemanggilan microservices secara paralel, dan setiap service memiliki probabilitas $p$ mengalami P99 spike (1%), maka kemungkinan <em>setidaknya satu</em> service mengalami delay:
				</p>

				<div class="formula-box mono">
					P(slow) = 1 - (1 - p)<sup>N</sup>
				</div>

				<div class="math-sliders">
					<div class="slider-field">
						<label for="slider-fanout" class="slider-lbl mono">PARALLEL BACKEND CALLS (N): <strong>{fanoutCount}</strong></label>
						<input id="slider-fanout" type="range" min="1" max="50" bind:value={fanoutCount} />
					</div>

					<div class="slider-field">
						<label for="slider-jitter" class="slider-lbl mono">INDIVIDUAL SERVICE P99 SPIKE (p): <strong>{singleServiceP99Percent}%</strong></label>
						<input id="slider-jitter" type="range" min="0.5" max="5" step="0.5" bind:value={singleServiceP99Percent} />
					</div>
				</div>

				<div class="result-highlight">
					<span class="res-num mono text-amber">{metrics.tailProbability}%</span>
					<span class="res-text">
						dari seluruh user kamu akan mengalami delay P99, meskipun setiap microservice individu mengklaim lolos SLA 99%!
					</span>
				</div>

				<div class="advice-box">
					<strong class="adv-head mono">💡 SRE TAKEAWAY</strong>
					<p class="adv-text">
						Jangan pernah mengandalkan timeout panjang pada fan-out paralel. Terapkan <strong>Hedged Requests</strong> dan <strong>Partial Response Fallback</strong> untuk memotong ekor probabilitas p99.
					</p>
				</div>
			</div>
		</aside>
	</div>
</div>

<style>
	.tool-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		background: #f8f6f1;
		min-height: 100vh;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.tool-header {
		margin-bottom: 1.5rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
	}

	.header-breadcrumb {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8rem;
		margin-bottom: 1rem;
		color: #64748b;
	}

	.crumb-link {
		color: #64748b;
		text-decoration: none;
	}
	.crumb-link:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}
	.crumb-sep {
		color: #94a3b8;
	}
	.crumb-current {
		font-weight: 600;
		color: #1e3a5f;
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.staff-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.version-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.tool-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0 0.5rem 0;
	}

	.tool-subtitle {
		font-size: 0.95rem;
		color: #475569;
		max-width: 820px;
		line-height: 1.5;
		margin: 0;
	}

	.btn-action {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.6rem 1.2rem;
		border-radius: 4px;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-export {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
	}
	.btn-export:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Top Metrics Grid */
	.metrics-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.metric-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.metric-card.card-breach {
		border-left: 4px solid #dc2626;
	}

	.card-lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.04em;
	}

	.metric-val {
		font-size: 1.8rem;
		font-weight: 900;
	}

	.unit {
		font-size: 0.9rem;
		font-weight: 600;
		color: #64748b;
	}

	.metric-hint {
		font-size: 0.72rem;
		color: #64748b;
	}

	.text-green { color: #2d7a4f; }
	.text-red { color: #dc2626; }
	.text-amber { color: #b8860b; }

	/* Preset Bar */
	.preset-bar {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
	}

	.preset-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-preset-chip {
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		padding: 0.3rem 0.8rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-preset-chip.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	/* Mitigations Toolbar */
	.mitigations-toolbar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 1rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.mitigation-header {
		margin-bottom: 0.8rem;
	}

	.mit-title {
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.mit-desc {
		font-size: 0.72rem;
		color: #64748b;
		margin-left: 0.4rem;
	}

	.toggle-pills {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.8rem;
	}

	.toggle-pill {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.6rem 0.8rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
		cursor: pointer;
		position: relative;
	}

	.toggle-pill input {
		position: absolute;
		top: 0.6rem;
		right: 0.6rem;
	}

	.toggle-pill.active {
		background: #f0fdf4;
		border-color: #86efac;
	}

	.pill-title {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.pill-desc {
		font-size: 0.7rem;
		color: #64748b;
	}

	/* Content Split */
	.content-split {
		display: grid;
		grid-template-columns: 1fr 400px;
		gap: 1.5rem;
		align-items: start;
	}

	/* Waterfall Container */
	.waterfall-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.waterfall-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
		padding-bottom: 0.6rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.waterfall-title {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.timeline-ruler {
		display: flex;
		gap: 2rem;
		font-size: 0.68rem;
		color: #94a3b8;
	}

	.spans-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.span-row {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.span-meta {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.span-name-row {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.span-name {
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.badge-critical {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #991b1b;
		font-size: 0.62rem;
		font-weight: 800;
		padding: 0.1rem 0.35rem;
		border-radius: 2px;
	}

	.badge-parallel {
		background: #eff6ff;
		border: 1px solid #bfdbfe;
		color: #1e40af;
		font-size: 0.62rem;
		font-weight: 800;
		padding: 0.1rem 0.35rem;
		border-radius: 2px;
	}

	.span-service {
		font-size: 0.68rem;
		color: #64748b;
	}

	.waterfall-track {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 3px;
		height: 18px;
		position: relative;
		overflow: hidden;
	}

	.sla-vertical-marker {
		position: absolute;
		top: 0;
		bottom: 0;
		width: 2px;
		background: #dc2626;
		z-index: 10;
	}

	.bar-span {
		position: absolute;
		top: 2px;
		bottom: 2px;
		border-radius: 2px;
	}

	.bar-p50 {
		background: #1e3a5f;
	}

	.span-row.critical .bar-p50 {
		background: #2563eb;
	}

	.bar-p99 {
		background: #f59e0b;
		opacity: 0.7;
	}

	/* Math Panel */
	.math-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.math-title {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.math-desc {
		font-size: 0.78rem;
		color: #475569;
		line-height: 1.45;
		margin: 0;
	}

	.formula-box {
		background: #1e293b;
		color: #f8fafc;
		padding: 0.6rem 0.8rem;
		border-radius: 4px;
		text-align: center;
		font-size: 0.9rem;
	}

	.math-sliders {
		display: flex;
		flex-direction: column;
		gap: 0.8rem;
	}

	.slider-field {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.slider-lbl {
		font-size: 0.7rem;
		color: #64748b;
	}

	.slider-lbl strong {
		color: #1e3a5f;
	}

	.result-highlight {
		background: #fffbeb;
		border: 1px solid #fef08a;
		border-radius: 4px;
		padding: 0.75rem;
		display: flex;
		align-items: center;
		gap: 0.8rem;
	}

	.res-num {
		font-size: 1.6rem;
		font-weight: 900;
	}

	.res-text {
		font-size: 0.72rem;
		color: #78350f;
		line-height: 1.35;
	}

	.advice-box {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-left: 3px solid #1e3a5f;
		border-radius: 4px;
		padding: 0.6rem 0.75rem;
	}

	.adv-head {
		font-size: 0.68rem;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.2rem;
	}

	.adv-text {
		font-size: 0.72rem;
		color: #475569;
		margin: 0;
		line-height: 1.35;
	}

	@media (max-width: 1024px) {
		.content-split {
			grid-template-columns: 1fr;
		}
		.metrics-grid {
			grid-template-columns: 1fr 1fr;
		}
		.toggle-pills {
			grid-template-columns: 1fr;
		}
	}

	@media (max-width: 640px) {
		.metrics-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
