<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type Algorithm = 'token_bucket' | 'leaky_bucket' | 'fixed_window' | 'sliding_log';

	let algorithm = $state<Algorithm>('token_bucket');
	let capacity = $state(10);
	let refillRate = $state(2); // tokens per second
	let currentTokens = $state(10);
	let leakQueue = $state<number[]>([]);
	let fixedWindowCount = $state(0);
	let slidingLog = $state<number[]>([]);

	let totalSent = $state(0);
	let totalAllowed = $state(0);
	let totalDropped = $state(0);

	let isSpamming = $state(false);
	let spamInterval: any = null;

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// Refill loop every 500ms
	$effect(() => {
		const timer = setInterval(() => {
			if (algorithm === 'token_bucket') {
				const added = refillRate * 0.5;
				currentTokens = Math.min(capacity, currentTokens + added);
			} else if (algorithm === 'leaky_bucket') {
				if (leakQueue.length > 0) {
					leakQueue = leakQueue.slice(1);
				}
			} else if (algorithm === 'fixed_window') {
				// Window resets every 10 seconds for simulation demo
			} else if (algorithm === 'sliding_log') {
				const now = Date.now();
				slidingLog = slidingLog.filter((t) => now - t < 5000);
			}
		}, 500);

		return () => clearInterval(timer);
	});

	// Reset window timer for fixed window
	$effect(() => {
		if (algorithm !== 'fixed_window') return;
		const resetTimer = setInterval(() => {
			fixedWindowCount = 0;
		}, 6000); // 6s window
		return () => clearInterval(resetTimer);
	});

	function sendRequest() {
		totalSent++;
		const now = Date.now();

		if (algorithm === 'token_bucket') {
			if (currentTokens >= 1) {
				currentTokens -= 1;
				totalAllowed++;
				toast.success('200 OK: Request diloloskan (Token dikonsumsi)');
			} else {
				totalDropped++;
				toast.error('429 Too Many Requests: Token bucket kosong!');
			}
		} else if (algorithm === 'leaky_bucket') {
			if (leakQueue.length < capacity) {
				leakQueue = [...leakQueue, now];
				totalAllowed++;
				toast.success('200 OK: Request masuk ke leaky buffer');
			} else {
				totalDropped++;
				toast.error('429 Too Many Requests: Leaky bucket overflow!');
			}
		} else if (algorithm === 'fixed_window') {
			if (fixedWindowCount < capacity) {
				fixedWindowCount++;
				totalAllowed++;
				toast.success('200 OK: Dalam kuota fixed window');
			} else {
				totalDropped++;
				toast.error('429 Too Many Requests: Kuota window habis!');
			}
		} else if (algorithm === 'sliding_log') {
			slidingLog = slidingLog.filter((t) => now - t < 5000);
			if (slidingLog.length < capacity) {
				slidingLog = [...slidingLog, now];
				totalAllowed++;
				toast.success('200 OK: Sliding window log valid');
			} else {
				totalDropped++;
				toast.error('429 Too Many Requests: Sliding log batas tercapai!');
			}
		}
	}

	function sendBurst(count: number) {
		for (let i = 0; i < count; i++) {
			sendRequest();
		}
	}

	function toggleSpam() {
		if (isSpamming) {
			clearInterval(spamInterval);
			isSpamming = false;
		} else {
			isSpamming = true;
			spamInterval = setInterval(() => {
				sendRequest();
			}, 250);
		}
	}

	function resetStats() {
		totalSent = 0;
		totalAllowed = 0;
		totalDropped = 0;
		currentTokens = capacity;
		leakQueue = [];
		fixedWindowCount = 0;
		slidingLog = [];
		if (isSpamming) toggleSpam();
		toast.info('Status limiter direset');
	}

	let acceptRate = $derived.by(() => {
		if (totalSent === 0) return 100;
		return Math.round((totalAllowed / totalSent) * 100);
	});
</script>

<svelte:head>
	<title>Distributed Rate Limiter & Token Bucket Sandbox | NextWork</title>
</svelte:head>

<div class="limiter-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🛡️ TRAFFIC SHAPING & PROTECTION</div>
	</div>

	<header class="header">
		<div class="header-pre">DISTRIBUTED SYSTEMS & API PROTECTION</div>
		<h1 class="page-title">Distributed Rate Limiter & Token Bucket Sandbox</h1>
		<p class="page-subtitle">
			Eksperimen 4 algoritma rate limiting produksi: <strong>Token Bucket</strong>, <strong>Leaky Bucket</strong>, <strong>Fixed Window</strong>, dan <strong>Sliding Window Log</strong> di bawah beban lonjakan trafik burst.
		</p>
	</header>

	<!-- Algorithm Selection Tabs -->
	<div class="algo-tabs">
		<button
			type="button"
			class="algo-btn"
			class:active={algorithm === 'token_bucket'}
			onclick={() => { algorithm = 'token_bucket'; resetStats(); }}
		>
			🪙 Token Bucket (Burst-Friendly)
		</button>
		<button
			type="button"
			class="algo-btn"
			class:active={algorithm === 'leaky_bucket'}
			onclick={() => { algorithm = 'leaky_bucket'; resetStats(); }}
		>
			💧 Leaky Bucket (Constant Rate)
		</button>
		<button
			type="button"
			class="algo-btn"
			class:active={algorithm === 'fixed_window'}
			onclick={() => { algorithm = 'fixed_window'; resetStats(); }}
		>
			🪟 Fixed Window Counter
		</button>
		<button
			type="button"
			class="algo-btn"
			class:active={algorithm === 'sliding_log'}
			onclick={() => { algorithm = 'sliding_log'; resetStats(); }}
		>
			📜 Sliding Window Log
		</button>
	</div>

	<!-- Dashboard Layout -->
	<div class="dash-grid">
		<!-- Left: Controls & Visualizer -->
		<div class="visual-card">
			<div class="card-head">
				<h3 class="card-title">Visual Container State</h3>
				<span class="badge-algo mono">{algorithm.toUpperCase()}</span>
			</div>

			<!-- Bucket Container -->
			<div class="bucket-box">
				{#if algorithm === 'token_bucket'}
					<div class="tokens-tank">
						<div class="water-level" style="height: {(currentTokens / capacity) * 100}%"></div>
						<div class="tank-label">
							<strong>{Math.floor(currentTokens)} / {capacity}</strong> Tokens Tersisa
						</div>
					</div>
				{:else if algorithm === 'leaky_bucket'}
					<div class="tokens-tank">
						<div class="water-level leak" style="height: {(leakQueue.length / capacity) * 100}%"></div>
						<div class="tank-label">
							<strong>{leakQueue.length} / {capacity}</strong> Request di Queue (Bocor 2 req/s)
						</div>
					</div>
				{:else if algorithm === 'fixed_window'}
					<div class="tokens-tank">
						<div class="water-level window" style="height: {(fixedWindowCount / capacity) * 100}%"></div>
						<div class="tank-label">
							<strong>{fixedWindowCount} / {capacity}</strong> Window Digunakan
						</div>
					</div>
				{:else}
					<div class="tokens-tank">
						<div class="water-level sliding" style="height: {(slidingLog.length / capacity) * 100}%"></div>
						<div class="tank-label">
							<strong>{slidingLog.length} / {capacity}</strong> Log Request (Window 5s)
						</div>
					</div>
				{/if}
			</div>

			<!-- Parameter Sliders -->
			<div class="params-grp">
				<div class="param-row">
					<label for="burst-cap">Kapasitas Maksimal (Burst Limit): <strong>{capacity}</strong></label>
					<input id="burst-cap" type="range" min="5" max="30" bind:value={capacity} />
				</div>
				{#if algorithm === 'token_bucket'}
					<div class="param-row">
						<label for="refill-rate">Laju Refill Token: <strong>{refillRate} token/detik</strong></label>
						<input id="refill-rate" type="range" min="1" max="10" bind:value={refillRate} />
					</div>
				{/if}
			</div>

			<!-- Trigger Buttons -->
			<div class="actions-row">
				<button type="button" class="btn-fire" onclick={sendRequest}>
					🚀 Kirim 1 Request
				</button>
				<button type="button" class="btn-burst" onclick={() => sendBurst(5)}>
					💥 Burst 5 Reqs
				</button>
				<button type="button" class="btn-burst" onclick={() => sendBurst(15)}>
					⚡ Burst 15 Reqs
				</button>
				<button
					type="button"
					class="btn-spam"
					class:active={isSpamming}
					onclick={toggleSpam}
				>
					{isSpamming ? '⏹ Hentikan Spam' : '🔄 Auto-Spam (4 RPS)'}
				</button>
			</div>
		</div>

		<!-- Right: Metrics & HTTP 429 Header Inspector -->
		<div class="metrics-card">
			<h3 class="card-title">Live Telemetry & HTTP Response</h3>

			<div class="stats-grid">
				<div class="stat-item">
					<span class="st-lbl">Total Reqs</span>
					<span class="st-val">{totalSent}</span>
				</div>
				<div class="stat-item success">
					<span class="st-lbl">200 OK (Allowed)</span>
					<span class="st-val">{totalAllowed}</span>
				</div>
				<div class="stat-item danger">
					<span class="st-lbl">429 (Dropped)</span>
					<span class="st-val">{totalDropped}</span>
				</div>
				<div class="stat-item">
					<span class="st-lbl">Acceptance Rate</span>
					<span class="st-val">{acceptRate}%</span>
				</div>
			</div>

			<h4 class="sub-head">Live HTTP Gateway Headers</h4>
			<div class="headers-terminal mono">
				{#if totalDropped > 0 && currentTokens < 1}
					<div class="line-status err">HTTP/1.1 429 Too Many Requests</div>
					<div class="line-hdr">Content-Type: application/json</div>
					<div class="line-hdr">Retry-After: 3</div>
					<div class="line-hdr">X-RateLimit-Limit: {capacity}</div>
					<div class="line-hdr">X-RateLimit-Remaining: 0</div>
					<div class="line-hdr">X-RateLimit-Reset: {Math.floor(Date.now() / 1000) + 3}</div>
					<div class="line-body">{"{\"error\":\"Rate limit exceeded\",\"code\":429,\"retry_after_seconds\":3}"}</div>
				{:else}
					<div class="line-status ok">HTTP/1.1 200 OK</div>
					<div class="line-hdr">Content-Type: application/json</div>
					<div class="line-hdr">X-RateLimit-Limit: {capacity}</div>
					<div class="line-hdr">X-RateLimit-Remaining: {Math.floor(currentTokens)}</div>
					<div class="line-hdr">X-RateLimit-Reset: {Math.floor(Date.now() / 1000) + 1}</div>
					<div class="line-body">{"{\"status\":\"success\",\"message\":\"Request processed by upstream cluster\"}"}</div>
				{/if}
			</div>

			<!-- Comparison Architecture Notes -->
			<div class="notes-box">
				<strong>💡 Karakteristik Arsitektur:</strong>
				{#if algorithm === 'token_bucket'}
					<p>Token Bucket adalah standar industri (AWS API Gateway, Cloudflare Rate Limiting). Sangat efisien karena mengizinkan burst trafik sesaat selama kuota token masih ada.</p>
				{:else if algorithm === 'leaky_bucket'}
					<p>Leaky Bucket memaksakan laju pemrosesan konstan (FIFO queue). Cocok untuk background workers atau downstream database yang tidak tahan lonjakan RPS tiba-tiba.</p>
				{:else if algorithm === 'fixed_window'}
					<p>Fixed Window Counter sangat hemat memori, namun memiliki kelemahan <em>Window Boundary Spike</em>: klien bisa mengirim 2x kuota di pergantian detik.</p>
				{:else}
					<p>Sliding Window Log menjamin akurasi 100% tanpa boundary spike, namun membutuhkan penyimpanan memori Redis yang tinggi untuk menyimpan setiap timestamp request.</p>
				{/if}
			</div>
		</div>
	</div>
</div>

<style>
	.limiter-page {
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

	.algo-tabs {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
		border-bottom: 2px solid #ded8cc;
		padding-bottom: 0.5rem;
	}

	.algo-btn {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		color: #4a5568;
		cursor: pointer;
	}

	.algo-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.dash-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.dash-grid {
			grid-template-columns: 1fr;
		}
	}

	.visual-card, .metrics-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.badge-algo {
		font-size: 0.7rem;
		font-weight: 800;
		background: #e0f2fe;
		color: #0284c7;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.bucket-box {
		height: 180px;
		background: #f8f6f1;
		border: 2px dashed #ded8cc;
		border-radius: 8px;
		position: relative;
		overflow: hidden;
		display: flex;
		align-items: flex-end;
		margin-bottom: 1.25rem;
	}

	.tokens-tank {
		width: 100%;
		height: 100%;
		position: relative;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.water-level {
		position: absolute;
		bottom: 0;
		left: 0;
		right: 0;
		background: rgba(30, 58, 95, 0.25);
		transition: height 0.2s ease-out;
		border-top: 2px solid #1e3a5f;
	}

	.water-level.leak { background: rgba(2, 132, 199, 0.25); border-color: #0284c7; }
	.water-level.window { background: rgba(184, 134, 11, 0.25); border-color: #b8860b; }
	.water-level.sliding { background: rgba(45, 122, 79, 0.25); border-color: #2d7a4f; }

	.tank-label {
		position: relative;
		z-index: 2;
		font-size: 0.9rem;
		color: #1e3a5f;
		font-weight: 600;
	}

	.params-grp {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-bottom: 1.25rem;
	}

	.param-row {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
		font-size: 0.8rem;
		color: #4a5568;
	}

	.actions-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.btn-fire, .btn-burst, .btn-spam {
		font-size: 0.8rem;
		font-weight: 700;
		padding: 0.45rem 0.85rem;
		border-radius: 6px;
		cursor: pointer;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		color: #1e3a5f;
	}

	.btn-fire {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.btn-spam.active {
		background: #a63d40;
		color: #ffffff;
		border-color: #a63d40;
	}

	.stats-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 0.75rem;
		margin-bottom: 1.25rem;
	}

	.stat-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem;
		text-align: center;
	}

	.stat-item.success { background: #e6f4ea; border-color: #a3d9b5; }
	.stat-item.danger { background: #fee2e2; border-color: #fca5a5; }

	.st-lbl {
		font-size: 0.68rem;
		color: #718096;
		display: block;
		margin-bottom: 0.2rem;
	}

	.st-val {
		font-size: 1.1rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.sub-head {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.headers-terminal {
		background: #1e1e1e;
		color: #d4d4d4;
		border-radius: 6px;
		padding: 0.85rem;
		font-size: 0.72rem;
		line-height: 1.45;
		margin-bottom: 1.25rem;
	}

	.line-status.ok { color: #98c379; font-weight: 700; }
	.line-status.err { color: #e06c75; font-weight: 700; }
	.line-hdr { color: #61afef; }
	.line-body { color: #e5c07b; margin-top: 0.4rem; padding-top: 0.4rem; border-top: 1px dashed #3e4451; }

	.notes-box {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem 1rem;
		font-size: 0.78rem;
		color: #4a5568;
		line-height: 1.45;
	}

	.notes-box p {
		margin: 0.25rem 0 0;
	}

	.mono { font-family: monospace; }
</style>
