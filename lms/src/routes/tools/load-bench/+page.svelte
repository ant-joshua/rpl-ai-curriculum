<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface BenchMetrics {
		totalRequests: number;
		completedRequests: number;
		successCount: number;
		errorCount: number;
		durationMs: number;
		rps: number;
		minMs: number;
		maxMs: number;
		avgMs: number;
		p50Ms: number;
		p90Ms: number;
		p99Ms: number;
		statusCounts: Record<number, number>;
	}

	let targetUrl = $state('/api/explore/tracks');
	let method = $state<'GET' | 'POST' | 'PUT' | 'DELETE'>('GET');
	let concurrency = $state(5);
	let totalRequests = $state(30);
	let requestBody = $state('{"ping": true}');
	let customHeaders = $state('{\n  "Accept": "application/json"\n}');

	let isRunning = $state(false);
	let progress = $state(0);
	let metrics = $state<BenchMetrics | null>(null);

	async function runBenchmark() {
		if (!targetUrl.trim()) {
			addToast('Target URL wajib diisi.', 'error');
			return;
		}

		isRunning = true;
		progress = 0;
		metrics = null;

		let headersObj: Record<string, string> = {};
		try {
			if (customHeaders.trim()) {
				headersObj = JSON.parse(customHeaders);
			}
		} catch (e) {
			addToast('Format Custom Headers bukan JSON valid.', 'error');
			isRunning = false;
			return;
		}

		const latencies: number[] = [];
		const statusCounts: Record<number, number> = {};
		let successCount = 0;
		let errorCount = 0;

		const startTime = performance.now();
		let requestIndex = 0;

		// Concurrency pool runner
		async function worker() {
			while (requestIndex < totalRequests) {
				const current = requestIndex++;
				const t0 = performance.now();
				try {
					const options: RequestInit = {
						method,
						headers: headersObj,
					};
					if (method !== 'GET' && requestBody.trim()) {
						options.body = requestBody;
						if (!options.headers) options.headers = {};
						(options.headers as any)['Content-Type'] = 'application/json';
					}

					const res = await fetch(targetUrl, options);
					const lat = Math.round(performance.now() - t0);
					latencies.push(lat);

					statusCounts[res.status] = (statusCounts[res.status] || 0) + 1;
					if (res.ok) successCount++;
					else errorCount++;
				} catch (err) {
					const lat = Math.round(performance.now() - t0);
					latencies.push(lat);
					statusCounts[0] = (statusCounts[0] || 0) + 1;
					errorCount++;
				}

				progress = Math.round((latencies.length / totalRequests) * 100);
			}
		}

		// Launch worker pool
		const pool = Array.from({ length: Math.min(concurrency, totalRequests) }, () => worker());
		await Promise.all(pool);

		const totalDuration = Math.round(performance.now() - startTime);

		// Calculate statistics
		latencies.sort((a, b) => a - b);
		const sum = latencies.reduce((acc, v) => acc + v, 0);
		const avg = latencies.length > 0 ? Math.round(sum / latencies.length) : 0;
		const min = latencies[0] || 0;
		const max = latencies[latencies.length - 1] || 0;
		const p50 = latencies[Math.floor(latencies.length * 0.5)] || 0;
		const p90 = latencies[Math.floor(latencies.length * 0.9)] || 0;
		const p99 = latencies[Math.floor(latencies.length * 0.99)] || 0;
		const rps = totalDuration > 0 ? Math.round((latencies.length / (totalDuration / 1000)) * 10) / 10 : 0;

		metrics = {
			totalRequests,
			completedRequests: latencies.length,
			successCount,
			errorCount,
			durationMs: totalDuration,
			rps,
			minMs: min,
			maxMs: max,
			avgMs: avg,
			p50Ms: p50,
			p90Ms: p90,
			p99Ms: p99,
			statusCounts,
		};

		isRunning = false;
		addToast(`Benchmark selesai! Throughput: ${rps} req/s, P99: ${p99}ms`, 'success');
	}

	let k6Script = $derived.by(() => {
		return `import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  vus: ${concurrency},
  iterations: ${totalRequests},
};

export default function () {
  const url = '${targetUrl.startsWith('http') ? targetUrl : 'https://rpl-ai-curriculum.couple-romance.workers.dev' + targetUrl}';
  const res = http.${method.toLowerCase()}(url${method !== 'GET' ? `, JSON.stringify(${requestBody})` : ''});
  check(res, { 'status was 200': (r) => r.status === 200 });
}`;
	});

	let autocannonCmd = $derived.by(() => {
		const fullUrl = targetUrl.startsWith('http') ? targetUrl : 'https://rpl-ai-curriculum.couple-romance.workers.dev' + targetUrl;
		return `npx autocannon -c ${concurrency} -a ${totalRequests} -m ${method} "${fullUrl}"`;
	});

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}
</script>

<svelte:head>
	<title>API Load Tester & Benchmark Playground | NextWork Tools</title>
</svelte:head>

<div class="bench-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ LOAD TESTING & BENCHMARKING</div>
	</div>

	<header class="header">
		<div class="header-pre">PERFORMANCE & RESILIENCE TOOLKIT</div>
		<h1 class="page-title">API Load Tester & Benchmark</h1>
		<p class="page-subtitle">
			Uji ketahanan endpoint API langsung dari browser dengan concurrency pool. Dapatkan kalkulasi throughput (RPS), distribusi latency P50/P90/P99, serta export script k6 & autocannon.
		</p>
	</header>

	<!-- Benchmark Configuration Card -->
	<section class="config-card">
		<h2 class="card-title">⚙️ Konfigurasi Target Beban</h2>

		<div class="config-row">
			<div class="field-group method-group">
				<label for="method-select" class="field-label">Method</label>
				<select id="method-select" bind:value={method} class="input select">
					<option value="GET">GET</option>
					<option value="POST">POST</option>
					<option value="PUT">PUT</option>
					<option value="DELETE">DELETE</option>
				</select>
			</div>

			<div class="field-group url-group">
				<label for="url-input" class="field-label">Target URL Endpoint</label>
				<input
					id="url-input"
					type="text"
					bind:value={targetUrl}
					class="input"
					placeholder="/api/explore/tracks atau https://api.domain.com/v1"
				/>
			</div>
		</div>

		<div class="sliders-row">
			<div class="slider-field">
				<div class="slider-label-row">
					<span class="field-label">Concurrency (Virtual Workers):</span>
					<span class="slider-val">{concurrency} VU</span>
				</div>
				<input type="range" min="1" max="10" bind:value={concurrency} class="range-slider" />
			</div>

			<div class="slider-field">
				<div class="slider-label-row">
					<span class="field-label">Total Permintaan (Requests):</span>
					<span class="slider-val">{totalRequests} req</span>
				</div>
				<input type="range" min="5" max="100" step="5" bind:value={totalRequests} class="range-slider" />
			</div>
		</div>

		{#if method !== 'GET'}
			<div class="field-group">
				<label for="body-input" class="field-label">Payload Body (JSON):</label>
				<textarea id="body-input" bind:value={requestBody} rows="3" class="input monospace"></textarea>
			</div>
		{/if}

		<div class="action-footer">
			<button
				type="button"
				class="btn-run"
				disabled={isRunning}
				onclick={runBenchmark}
			>
				{#if isRunning}
					<span class="spinner">⏳</span> Menjalankan Load Test ({progress}%)...
				{:else}
					🚀 Jalankan Benchmark Sekarang →
				{/if}
			</button>
		</div>

		{#if isRunning}
			<div class="progress-bar-wrap">
				<div class="progress-fill" style="width: {progress}%"></div>
			</div>
		{/if}
	</section>

	<!-- Metrics & Results Dashboard -->
	{#if metrics}
		<section class="results-dashboard">
			<h2 class="card-title">📊 Hasil Pengukuran Performa</h2>

			<!-- Top Metrics Grid -->
			<div class="metrics-grid">
				<div class="metric-card rps-card">
					<div class="m-title">Throughput</div>
					<div class="m-value">{metrics.rps} <span class="m-unit">req/s</span></div>
					<div class="m-sub">Total Waktu: {metrics.durationMs}ms</div>
				</div>

				<div class="metric-card">
					<div class="m-title">P99 Latency</div>
					<div class="m-value">{metrics.p99Ms} <span class="m-unit">ms</span></div>
					<div class="m-sub">Worst 1% of users</div>
				</div>

				<div class="metric-card">
					<div class="m-title">P90 Latency</div>
					<div class="m-value">{metrics.p90Ms} <span class="m-unit">ms</span></div>
					<div class="m-sub">Worst 10% of users</div>
				</div>

				<div class="metric-card">
					<div class="m-title">P50 / Median</div>
					<div class="m-value">{metrics.p50Ms} <span class="m-unit">ms</span></div>
					<div class="m-sub">Avg: {metrics.avgMs}ms</div>
				</div>
			</div>

			<!-- Status Distribution -->
			<div class="status-dist-box">
				<div class="dist-title">Distribusi Status Response:</div>
				<div class="status-chips">
					{#each Object.entries(metrics.statusCounts) as [code, count]}
						<span class="status-tag code-{code.startsWith('2') ? '2xx' : code.startsWith('4') ? '4xx' : '5xx'}">
							HTTP {code === '0' ? 'Network Err' : code}: <strong>{count} req</strong>
						</span>
					{/each}
				</div>
			</div>

			<!-- Exporter Tabs (k6 & autocannon) -->
			<div class="export-section">
				<h3 class="export-title">🛠️ Export untuk CI/CD & CLI Testing</h3>

				<!-- Autocannon snippet -->
				<div class="code-export-box">
					<div class="export-header">
						<span>Perintah Terminal Autocannon:</span>
						<button
							type="button"
							class="btn-copy-sm"
							onclick={() => copyText(autocannonCmd, 'Perintah Autocannon')}
						>
							📋 Salin Perintah
						</button>
					</div>
					<pre class="code-pre"><code>{autocannonCmd}</code></pre>
				</div>

				<!-- k6 Script snippet -->
				<div class="code-export-box">
					<div class="export-header">
						<span>Script Load Test k6 (script.js):</span>
						<button
							type="button"
							class="btn-copy-sm"
							onclick={() => copyText(k6Script, 'Script k6')}
						>
							📋 Salin Script k6
						</button>
					</div>
					<pre class="code-pre"><code>{k6Script}</code></pre>
				</div>
			</div>
		</section>
	{/if}
</div>

<style>
	.bench-page {
		max-width: 1000px;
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

	/* Config Card */
	.config-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 2rem;
	}

	.card-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1.25rem;
	}

	.config-row {
		display: flex;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.method-group {
		width: 120px;
	}

	.url-group {
		flex: 1;
	}

	.field-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.field-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #4a5568;
	}

	.input {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		font-size: 0.88rem;
		color: #1a202c;
		font-family: inherit;
	}

	.input.monospace {
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		background: #0f172a;
		color: #f8fafc;
	}

	.sliders-row {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
		margin-bottom: 1.5rem;
	}

	@media (max-width: 650px) {
		.sliders-row {
			grid-template-columns: 1fr;
		}
	}

	.slider-field {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.slider-label-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.slider-val {
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.range-slider {
		width: 100%;
		cursor: pointer;
	}

	.action-footer {
		display: flex;
		justify-content: flex-end;
		margin-top: 1.25rem;
	}

	.btn-run {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-run:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.progress-bar-wrap {
		margin-top: 1rem;
		height: 6px;
		background: #edf2f7;
		border-radius: 3px;
		overflow: hidden;
	}

	.progress-fill {
		height: 100%;
		background: #2d7a4f;
		transition: width 0.1s ease;
	}

	/* Results Dashboard */
	.results-dashboard {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 2rem;
	}

	.metrics-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.metric-card {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem 1.25rem;
		text-align: center;
	}

	.metric-card.rps-card {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.m-title {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
		margin-bottom: 0.25rem;
	}

	.m-value {
		font-size: 1.85rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1.1;
	}

	.m-unit {
		font-size: 0.85rem;
		font-weight: 600;
		color: #718096;
	}

	.m-sub {
		font-size: 0.75rem;
		color: #718096;
		margin-top: 0.35rem;
	}

	.status-dist-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		margin-bottom: 1.75rem;
	}

	.dist-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.4rem;
	}

	.status-chips {
		display: flex;
		gap: 0.6rem;
		flex-wrap: wrap;
	}

	.status-tag {
		font-size: 0.75rem;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
		font-family: monospace;
	}

	.code-2xx { background: #dcfce7; color: #166534; }
	.code-4xx { background: #fef9c3; color: #854d0e; }
	.code-5xx { background: #fee2e2; color: #991b1b; }

	/* Export Section */
	.export-section {
		border-top: 1px solid #ded8cc;
		padding-top: 1.25rem;
	}

	.export-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.code-export-box {
		background: #0f172a;
		border-radius: 6px;
		padding: 1rem;
		margin-bottom: 1rem;
	}

	.export-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.75rem;
		color: #94a3b8;
		margin-bottom: 0.5rem;
	}

	.btn-copy-sm {
		background: #1e293b;
		border: 1px solid #334155;
		color: #f8fafc;
		border-radius: 3px;
		font-size: 0.7rem;
		padding: 0.15rem 0.5rem;
		cursor: pointer;
	}

	.code-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.8rem;
		color: #38bdf8;
		line-height: 1.45;
		overflow-x: auto;
	}
</style>
