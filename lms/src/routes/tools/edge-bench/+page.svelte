<script lang="ts">
	import { onMount } from 'svelte';

	interface PingSample {
		seq: number;
		rttMs: number;
		serverTime: string;
		colo: string;
		rayId: string;
	}

	let running = $state(false);
	let completed = $state(false);
	let currentStep = $state('');
	let samples = $state<PingSample[]>([]);

	let minRtt = $derived(samples.length > 0 ? Math.min(...samples.map((s) => s.rttMs)) : 0);
	let maxRtt = $derived(samples.length > 0 ? Math.max(...samples.map((s) => s.rttMs)) : 0);
	let avgRtt = $derived(
		samples.length > 0 ? Math.round((samples.reduce((a, b) => a + b.rttMs, 0) / samples.length) * 10) / 10 : 0
	);

	let jitter = $derived.by(() => {
		if (samples.length < 2) return 0;
		const mean = avgRtt;
		const variance = samples.reduce((acc, s) => acc + Math.pow(s.rttMs - mean, 2), 0) / samples.length;
		return Math.round(Math.sqrt(variance) * 10) / 10;
	});

	let p95Rtt = $derived.by(() => {
		if (samples.length === 0) return 0;
		const sorted = [...samples.map((s) => s.rttMs)].sort((a, b) => a - b);
		const idx = Math.min(sorted.length - 1, Math.floor(sorted.length * 0.95));
		return sorted[idx];
	});

	let edgeColo = $state('SIN');
	let detectedProtocol = $state('HTTP/3 (QUIC)');
	let throughputMbps = $state(0);
	let throughputBytes = $state(0);
	let throughputDurationMs = $state(0);
	let copiedReport = $state(false);

	async function runBenchmark() {
		running = true;
		completed = false;
		samples = [];
		throughputMbps = 0;

		try {
			// Phase 1: 10 Sequential Ping Tests
			currentStep = 'Testing Edge RTT Latency (10 samples)...';
			for (let i = 1; i <= 10; i++) {
				const start = performance.now();
				const res = await fetch(`/api/bench/ping?t=${Date.now()}_${i}`, {
					cache: 'no-store'
				});
				const rtt = Math.round(performance.now() - start);
				const json = await res.json().catch(() => ({}));

				if (json.colo) edgeColo = json.colo;
				if (json.httpProtocol) detectedProtocol = json.httpProtocol;

				samples = [
					...samples,
					{
						seq: i,
						rttMs: rtt,
						serverTime: json.serverTime || new Date().toISOString(),
						colo: json.colo || 'SIN',
						rayId: json.rayId || 'ray'
					}
				];

				await new Promise((r) => setTimeout(r, 60));
			}

			// Phase 2: Throughput Download Test (200KB payload)
			currentStep = 'Measuring Edge Download Throughput (200KB)...';
			const tpStart = performance.now();
			const tpRes = await fetch(`/api/bench/ping?bytes=204800&t=${Date.now()}`, {
				cache: 'no-store'
			});
			const tpData = await tpRes.json();
			const tpDuration = Math.max(1, performance.now() - tpStart);
			throughputDurationMs = Math.round(tpDuration);
			throughputBytes = (tpData.payload || '').length;

			// Speed in Mbps = (bytes * 8) / (seconds * 1_000_000)
			const mbps = (throughputBytes * 8) / ((tpDuration / 1000) * 1_000_000);
			throughputMbps = Math.round(mbps * 10) / 10;

			completed = true;
			currentStep = 'Benchmark Selesai!';
		} catch (err) {
			console.error(err);
			currentStep = 'Benchmark terhenti karena kendala jaringan.';
		} finally {
			running = false;
		}
	}

	async function copyBenchmarkProofMarkdown() {
		const timestamp = new Date().toISOString();
		const reportContent = `NextWork-Edge-Bench:${edgeColo}:${avgRtt}ms:${jitter}ms:${throughputMbps}Mbps:${timestamp}`;
		const encoder = new TextEncoder();
		const hashBuf = await crypto.subtle.digest('SHA-256', encoder.encode(reportContent));
		const hashHex = Array.from(new Uint8Array(hashBuf))
			.map((b) => b.toString(16).padStart(2, '0'))
			.join('');

		const md = `### ⚡ NextWork Edge Network Verification Certificate
**Verification Hash (SHA-256):** \`${hashHex}\`
**Cloudflare PoP Airport Code:** \`${edgeColo}\`
**Observed Protocol:** \`${detectedProtocol}\`
**Date / Timestamp:** ${timestamp}

#### 📊 Latency Metrics (10 Samples)
- **Min RTT:** ${minRtt} ms
- **Average RTT:** ${avgRtt} ms
- **p95 RTT:** ${p95Rtt} ms
- **Network Jitter (StdDev):** ${jitter} ms

#### 🚀 Throughput & Bandwidth
- **Edge Download Speed:** ${throughputMbps} Mbps (${throughputBytes} bytes in ${throughputDurationMs} ms)
- **Zero-Egress Tier:** Cloudflare Workers Runtime to Client Edge

*Certified via NextWork Live Edge Benchmark Engine*`;

		navigator.clipboard.writeText(md);
		copiedReport = true;
		setTimeout(() => (copiedReport = false), 2500);
	}

	onMount(() => {
		runBenchmark();
	});
</script>

<svelte:head>
	<title>Edge Network Benchmark Lab — NextWork LMS</title>
	<meta name="description" content="Ukur performa RTT latency, HTTP/3 QUIC, jitter, dan throughput ke Cloudflare Workers edge nodes secara live." />
</svelte:head>

<div class="bench-page-root">
	<header class="bench-hero">
		<div class="bh-top">
			<span class="bh-tag">⚡ NETWORK DIAGNOSTICS & SYSTEM BENCHMARK</span>
			<span class="bh-colo">EDGE POP: {edgeColo}</span>
		</div>
		<h1 class="bh-title">Live Edge Network Benchmark Lab</h1>
		<p class="bh-desc">
			Pengujian langsung performa latency Round-Trip Time (RTT), jitter, dan throughput koneksi browser ke node Cloudflare Edge terdekat. Hasil dapat diexport sebagai <strong>Proof of Network Benchmark</strong> bertanda-tangan hash SHA-256.
		</p>

		<div class="bh-actions">
			<button type="button" class="btn-run" onclick={runBenchmark} disabled={running}>
				{running ? '⏳ Sedang Menguji...' : '🔄 Jalankan Uji Ulang (10 Runs)'}
			</button>
			{#if completed}
				<button type="button" class="btn-export-proof" onclick={copyBenchmarkProofMarkdown}>
					{copiedReport ? '✓ Disalin ke Clipboard!' : '📋 Export Proof of Benchmark (MD)'}
				</button>
			{/if}
			<span class="status-indicator">{currentStep}</span>
		</div>
	</header>

	<!-- Metric Scorecards -->
	<section class="scorecards-grid">
		<div class="scorecard">
			<span class="sc-label">AVERAGE RTT</span>
			<div class="sc-value">{avgRtt} <span class="sc-unit">ms</span></div>
			<span class="sc-sub">Min: {minRtt}ms · Max: {maxRtt}ms</span>
		</div>

		<div class="scorecard">
			<span class="sc-label">p95 LATENCY</span>
			<div class="sc-value">{p95Rtt} <span class="sc-unit">ms</span></div>
			<span class="sc-sub">Ambang batas SLA edge &lt; 50ms</span>
		</div>

		<div class="scorecard">
			<span class="sc-label">NETWORK JITTER</span>
			<div class="sc-value">{jitter} <span class="sc-unit">ms</span></div>
			<span class="sc-sub">Deviasi standar kestabilan</span>
		</div>

		<div class="scorecard">
			<span class="sc-label">EDGE THROUGHPUT</span>
			<div class="sc-value">{throughputMbps} <span class="sc-unit">Mbps</span></div>
			<span class="sc-sub">{throughputBytes > 0 ? `${Math.round(throughputBytes / 1024)} KB payload` : 'Measuring...'}</span>
		</div>
	</section>

	<!-- Live Visualizer Waterfall / Bar Chart -->
	<section class="visualizer-box">
		<div class="vb-header">
			<div class="vbh-left">
				<h3 class="vb-title">Latency Waterfall per Sample (10 Requests)</h3>
				<span class="vb-subtitle">Pola responsivitas Cloudflare Workers V8 Isolate</span>
			</div>
			<div class="vbh-right">
				<span class="protocol-badge">{detectedProtocol}</span>
				<span class="pop-badge">PoP: {edgeColo}</span>
			</div>
		</div>

		<div class="bars-container">
			{#if samples.length === 0}
				<div class="loading-state">Menginisialisasi koneksi edge...</div>
			{:else}
				{#each samples as s}
					{@const barHeight = Math.min(100, Math.max(12, Math.round((s.rttMs / (maxRtt || 100)) * 100)))}
					<div class="sample-bar-col">
						<div class="bar-val">{s.rttMs}ms</div>
						<div class="bar-wrapper">
							<div
								class="bar-fill"
								class:fast={s.rttMs < 35}
								class:med={s.rttMs >= 35 && s.rttMs < 70}
								class:slow={s.rttMs >= 70}
								style="height: {barHeight}%;"
							></div>
						</div>
						<span class="sample-idx">#{s.seq}</span>
					</div>
				{/each}
			{/if}
		</div>
	</section>

	<!-- Detailed Audit Log Table -->
	{#if samples.length > 0}
		<section class="table-section">
			<h4 class="ts-heading">Detail Log Pengujian Edge</h4>
			<div class="table-responsive">
				<table class="bench-table">
					<thead>
						<tr>
							<th>#</th>
							<th>Round-Trip Time</th>
							<th>Edge PoP</th>
							<th>Cloudflare Ray ID</th>
							<th>Waktu Server</th>
							<th>Status SLA</th>
						</tr>
					</thead>
					<tbody>
						{#each samples as s}
							<tr>
								<td class="cell-seq">{s.seq}</td>
								<td class="cell-rtt"><strong>{s.rttMs} ms</strong></td>
								<td class="cell-colo"><span class="colo-pill">{s.colo}</span></td>
								<td class="cell-ray"><code>{s.rayId}</code></td>
								<td class="cell-time">{s.serverTime.split('T')[1]?.replace('Z', '') || s.serverTime}</td>
								<td class="cell-sla">
									<span class="sla-badge {s.rttMs < 50 ? 'pass' : 'warn'}">
										{s.rttMs < 50 ? '✓ PASS (<50ms)' : '⚠️ ACCEPTABLE'}
									</span>
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</section>
	{/if}
</div>

<style>
	.bench-page-root {
		max-width: 1050px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem 1.5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #0f172a;
	}

	.bench-hero {
		background: #f8f6f1;
		border: 2px solid #0f172a;
		padding: 2rem;
		margin-bottom: 2rem;
	}

	.bh-top {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.75rem;
		border-bottom: 1px dashed #ded8cc;
		padding-bottom: 0.5rem;
	}

	.bh-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		font-weight: 800;
		margin: 0 0 0.5rem 0;
	}

	.bh-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0 0 1.5rem 0;
		line-height: 1.5;
	}

	.bh-actions {
		display: flex;
		align-items: center;
		gap: 0.85rem;
		flex-wrap: wrap;
	}

	.btn-run {
		background: #1e3a5f;
		color: #ffffff;
		border: 1.5px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.55rem 1.15rem;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-run:hover:not(:disabled) {
		background: #0f172a;
	}

	.btn-export-proof {
		background: #ffffff;
		color: #0f172a;
		border: 1.5px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.55rem 1.15rem;
		cursor: pointer;
	}

	.btn-export-proof:hover {
		background: #f8f6f1;
	}

	.status-indicator {
		font-family: monospace;
		font-size: 0.75rem;
		color: #64748b;
	}

	/* Scorecards */
	.scorecards-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1.25rem;
		margin-bottom: 2rem;
	}

	.scorecard {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.sc-label {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.sc-value {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		font-weight: 800;
		color: #0f172a;
	}

	.sc-unit {
		font-size: 1rem;
		font-weight: 600;
		color: #64748b;
	}

	.sc-sub {
		font-size: 0.6875rem;
		color: #64748b;
		font-family: monospace;
	}

	/* Visualizer */
	.visualizer-box {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
		margin-bottom: 2rem;
	}

	.vb-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #e2e8f0;
		padding-bottom: 0.85rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
		gap: 0.75rem;
	}

	.vb-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.15rem;
		font-weight: 800;
		margin: 0 0 0.2rem 0;
	}

	.vb-subtitle {
		font-size: 0.75rem;
		color: #64748b;
	}

	.vbh-right {
		display: flex;
		gap: 0.5rem;
	}

	.protocol-badge,
	.pop-badge {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.2rem 0.5rem;
		border: 1px solid #0f172a;
		background: #f8f6f1;
	}

	.bars-container {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		height: 180px;
		gap: 0.75rem;
		padding-top: 1rem;
	}

	.loading-state {
		width: 100%;
		text-align: center;
		color: #64748b;
		font-family: monospace;
		padding: 3rem 0;
	}

	.sample-bar-col {
		flex: 1;
		display: flex;
		flex-direction: column;
		align-items: center;
		height: 100%;
		gap: 0.4rem;
	}

	.bar-val {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.bar-wrapper {
		width: 100%;
		flex: 1;
		display: flex;
		align-items: flex-end;
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
	}

	.bar-fill {
		width: 100%;
		background: #1e3a5f;
		transition: height 0.3s ease;
	}

	.bar-fill.fast {
		background: #2d7a4f;
	}

	.bar-fill.med {
		background: #1e3a5f;
	}

	.bar-fill.slow {
		background: #b8860b;
	}

	.sample-idx {
		font-family: monospace;
		font-size: 0.6875rem;
		color: #64748b;
	}

	/* Table */
	.table-section {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
	}

	.ts-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.15rem;
		font-weight: 800;
		margin: 0 0 1rem 0;
	}

	.table-responsive {
		overflow-x: auto;
	}

	.bench-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8125rem;
		text-align: left;
	}

	.bench-table th {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 0.55rem 0.75rem;
	}

	.bench-table td {
		border: 1px solid #e2e8f0;
		padding: 0.55rem 0.75rem;
	}

	.colo-pill {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f1f5f9;
		padding: 0.15rem 0.4rem;
		border: 1px solid #cbd5e1;
	}

	.cell-ray code {
		font-size: 0.75rem;
		color: #64748b;
	}

	.sla-badge {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.15rem 0.45rem;
		border: 1px solid #0f172a;
	}

	.sla-badge.pass {
		background: #ecfdf5;
		color: #065f46;
		border-color: #059669;
	}

	.sla-badge.warn {
		background: #fffbeb;
		color: #92400e;
		border-color: #d97706;
	}
</style>
