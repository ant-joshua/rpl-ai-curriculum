<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let isPublic = $state(true);
	let isNoStore = $state(false);
	let isNoCache = $state(false);
	let maxAgeSec = $state(60);
	let sMaxAgeSec = $state(300);
	let staleWhileRevalidateSec = $state(600);
	let staleIfErrorSec = $state(86400);
	let varyHeader = $state('Accept-Encoding');
	let originFailing = $state(false);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	interface RequestTrace {
		id: number;
		timeLabel: string;
		status: 'BROWSER_HIT' | 'CDN_HIT' | 'ORIGIN_MISS' | 'STALE_SWR' | 'STALE_ERROR' | 'BYPASS';
		latencyMs: number;
		cfStatus: string;
		desc: string;
	}

	let traces = $state<RequestTrace[]>([]);

	// Generate Cache-Control header string
	let compiledHeader = $derived.by(() => {
		if (isNoStore) return 'no-store';
		if (isNoCache) return 'no-cache, private';

		const parts: string[] = [];
		parts.push(isPublic ? 'public' : 'private');
		if (maxAgeSec > 0) parts.push(`max-age=${maxAgeSec}`);
		if (sMaxAgeSec > 0 && isPublic) parts.push(`s-maxage=${sMaxAgeSec}`);
		if (staleWhileRevalidateSec > 0) parts.push(`stale-while-revalidate=${staleWhileRevalidateSec}`);
		if (staleIfErrorSec > 0) parts.push(`stale-if-error=${staleIfErrorSec}`);

		return parts.join(', ');
	});

	function simulateRequest(elapsedSec: number) {
		const newId = traces.length + 1;
		let status: RequestTrace['status'] = 'ORIGIN_MISS';
		let latency = 280;
		let cfStatus = 'MISS';
		let desc = '';

		if (isNoStore) {
			status = 'BYPASS';
			latency = 320;
			cfStatus = 'BYPASS';
			desc = 'no-store aktif: Request selalu bypass seluruh cache langsung ke origin server.';
		} else if (elapsedSec <= maxAgeSec) {
			status = 'BROWSER_HIT';
			latency = 1;
			cfStatus = 'HIT (Browser)';
			desc = `Fresh di browser disk cache (< max-age ${maxAgeSec}s). Network trip = 0ms!`;
		} else if (isPublic && elapsedSec <= sMaxAgeSec) {
			status = 'CDN_HIT';
			latency = 12;
			cfStatus = 'HIT (Edge PoP)';
			desc = `Fresh di CDN Edge Singapore (< s-maxage ${sMaxAgeSec}s). Origin tidak tersentuh.`;
		} else if (isPublic && elapsedSec <= sMaxAgeSec + staleWhileRevalidateSec) {
			status = 'STALE_SWR';
			latency = 14;
			cfStatus = 'STALE';
			desc = `Stale-While-Revalidate: User terima cache segera (14ms), background fetch ke origin triggered!`;
		} else if (originFailing && staleIfErrorSec > 0) {
			status = 'STALE_ERROR';
			latency = 18;
			cfStatus = 'STALE (Fallback)';
			desc = `Origin 502 Down! CDN otomatis layani cache basi via stale-if-error, user tetap aman.`;
		} else {
			status = 'ORIGIN_MISS';
			latency = 310;
			cfStatus = 'MISS / EXPIRED';
			desc = `Cache expired. Request diteruskan ke backend origin server untuk fresh render.`;
		}

		traces = [
			{
				id: newId,
				timeLabel: `t = +${elapsedSec}s`,
				status,
				latencyMs: latency,
				cfStatus,
				desc,
			},
			...traces.slice(0, 7),
		];

		if (status === 'BROWSER_HIT' || status === 'CDN_HIT') {
			toast.success(`Request #${newId}: CACHE HIT (${latency}ms)!`);
		} else if (status === 'STALE_SWR' || status === 'STALE_ERROR') {
			toast.info(`Request #${newId}: STALE SERVED (${cfStatus})`);
		} else {
			toast.warning(`Request #${newId}: CACHE MISS → Origin fetch (${latency}ms)`);
		}
	}

	function resetTraces() {
		traces = [];
		toast.info('Riwayat simulasi dibersihkan.');
	}
</script>

<svelte:head>
	<title>Edge CDN Caching & Cache-Control Playground | NextWork</title>
</svelte:head>

<div class="cdn-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🌐 EDGE CDN ACCELERATION & CACHE STRATEGY</div>
	</div>

	<header class="header">
		<div class="header-pre">HTTP/1.1 RFC 9111 & CLOUDFLARE EDGE OPTIMIZATION</div>
		<h1 class="page-title">Edge CDN Caching & Cache-Control Playground</h1>
		<p class="page-subtitle">
			Rancang konfigurasi header <strong>Cache-Control</strong>, pahami perbedaan <code>max-age</code> vs <code>s-maxage</code>, dan amati ketangguhan <code>stale-while-revalidate</code> & <code>stale-if-error</code> saat origin down.
		</p>
	</header>

	<!-- Main Grid: Header Builder vs 3-Tier Visual Lifecycle -->
	<div class="main-grid">
		<!-- Left: Directive Controls -->
		<div class="builder-card">
			<h3 class="card-title">⚙️ Cache-Control Directive Composer</h3>

			<div class="ctrls-list">
				<div class="ctrl-toggle-row">
					<label class="toggle-lbl">
						<input type="checkbox" bind:checked={isPublic} disabled={isNoStore || isNoCache} />
						<span><strong>public</strong> (Izinkan Edge CDN & Reverse Proxies menyimpan cache)</span>
					</label>
				</div>

				<div class="ctrl-toggle-row">
					<label class="toggle-lbl">
						<input type="checkbox" bind:checked={isNoStore} onchange={() => { if (isNoStore) isNoCache = false; }} />
						<span><strong>no-store</strong> (Larangan total penyimpanan data di disk/RAM)</span>
					</label>
				</div>

				<div class="ctrl-toggle-row">
					<label class="toggle-lbl">
						<input type="checkbox" bind:checked={isNoCache} onchange={() => { if (isNoCache) isNoStore = false; }} />
						<span><strong>no-cache</strong> (Wajib revalidasi ETag ke origin sebelum memakai cache)</span>
					</label>
				</div>

				{#if !isNoStore && !isNoCache}
					<div class="slider-grp">
						<label for="max-age-slider">Browser max-age: <strong>{maxAgeSec} Detik</strong> ({Math.round(maxAgeSec / 60)} Menit)</label>
						<input id="max-age-slider" type="range" min="0" max="300" step="10" bind:value={maxAgeSec} />
					</div>

					{#if isPublic}
						<div class="slider-grp">
							<label for="smax-age-slider">Edge CDN s-maxage: <strong>{sMaxAgeSec} Detik</strong> ({Math.round(sMaxAgeSec / 60)} Menit)</label>
							<input id="smax-age-slider" type="range" min="0" max="1800" step="30" bind:value={sMaxAgeSec} />
						</div>

						<div class="slider-grp">
							<label for="swr-slider">stale-while-revalidate: <strong>{staleWhileRevalidateSec} Detik</strong></label>
							<input id="swr-slider" type="range" min="0" max="3600" step="60" bind:value={staleWhileRevalidateSec} />
						</div>

						<div class="slider-grp">
							<label for="sie-slider">stale-if-error: <strong>{staleIfErrorSec} Detik</strong> ({Math.round(staleIfErrorSec / 3600)} Jam)</label>
							<input id="sie-slider" type="range" min="0" max="86400" step="3600" bind:value={staleIfErrorSec} />
						</div>
					{/if}
				{/if}
			</div>

			<!-- Live Compiled Headers -->
			<div class="headers-preview">
				<div class="h-title">Compiled HTTP Response Headers:</div>
				<pre class="h-block mono">HTTP/1.1 200 OK
Cache-Control: {compiledHeader}
Vary: {varyHeader}
Server: cloudflare</pre>
			</div>
		</div>

		<!-- Right: 3-Tier Architecture & Request Simulator -->
		<div class="sim-card">
			<div class="sim-head">
				<h3 class="card-title">3-Tier Cache Topology & Simulation</h3>
				<label class="fail-toggle">
					<input type="checkbox" bind:checked={originFailing} />
					<span>Origin 502 Down</span>
				</label>
			</div>

			<!-- Topology Visual -->
			<div class="topo-row">
				<div class="topo-box client">
					<div class="topo-title">Client Browser</div>
					<div class="topo-meta mono">Local Cache ({maxAgeSec}s)</div>
				</div>
				<div class="topo-arrow">⇄</div>
				<div class="topo-box cdn">
					<div class="topo-title">Cloudflare Edge PoP</div>
					<div class="topo-meta mono">Edge PoP ({sMaxAgeSec}s)</div>
				</div>
				<div class="topo-arrow">⇄</div>
				<div class="topo-box origin" class:failing={originFailing}>
					<div class="topo-title">Origin Server</div>
					<div class="topo-meta mono">{originFailing ? '502 BAD GATEWAY' : 'Node.js / Go (280ms)'}</div>
				</div>
			</div>

			<!-- Timeline Trigger Buttons -->
			<div class="triggers-box">
				<div class="trig-title">Kirim HTTP Request pada Waktu Berbeda:</div>
				<div class="btn-grid">
					<button type="button" class="btn-time" onclick={() => simulateRequest(0)}>
						Req #1: Segera (t = 0s)
					</button>
					<button type="button" class="btn-time" onclick={() => simulateRequest(30)}>
						Req #2: t = +30s (Browser)
					</button>
					<button type="button" class="btn-time" onclick={() => simulateRequest(120)}>
						Req #3: t = +120s (CDN Edge)
					</button>
					<button type="button" class="btn-time" onclick={() => simulateRequest(500)}>
						Req #4: t = +500s (SWR Stale)
					</button>
				</div>
			</div>

			<!-- Traces Feed -->
			<div class="traces-wrap">
				<div class="traces-head">
					<span>Log Hasil Request & Cache Hit State:</span>
					{#if traces.length > 0}
						<button type="button" class="btn-clear" onclick={resetTraces}>Bersihkan</button>
					{/if}
				</div>

				<div class="traces-list">
					{#each traces as trace}
						<div class="trace-row trace-{trace.status.toLowerCase()}">
							<div class="t-top">
								<span class="t-tag">{trace.status}</span>
								<span class="t-cf mono">{trace.cfStatus}</span>
								<span class="t-lat mono">{trace.latencyMs} ms</span>
								<span class="t-time mono">{trace.timeLabel}</span>
							</div>
							<p class="t-desc">{trace.desc}</p>
						</div>
					{/each}
					{#if traces.length === 0}
						<div class="no-traces">Tekan salah satu tombol waktu di atas untuk menguji simulasi cache.</div>
					{/if}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.cdn-page {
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

	.main-grid {
		display: grid;
		grid-template-columns: 460px 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.builder-card, .sim-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1.25rem;
	}

	.ctrls-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.ctrl-toggle-row {
		font-size: 0.78rem;
		color: #2d3748;
	}

	.toggle-lbl {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		cursor: pointer;
	}

	.slider-grp {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.78rem;
		color: #4a5568;
	}

	.headers-preview {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.h-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.4rem;
	}

	.h-block {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem;
		font-size: 0.78rem;
		color: #1e3a5f;
		margin: 0;
		line-height: 1.45;
		white-space: pre-wrap;
	}

	.sim-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
	}

	.fail-toggle {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #a63d40;
		cursor: pointer;
	}

	.topo-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.topo-box {
		flex: 1;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.5rem;
		text-align: center;
	}

	.topo-box.origin.failing {
		border-color: #fca5a5;
		background: #fee2e2;
	}

	.topo-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.2rem;
	}

	.topo-meta {
		font-size: 0.68rem;
		color: #718096;
	}

	.topo-box.origin.failing .topo-meta {
		color: #a63d40;
		font-weight: 800;
	}

	.topo-arrow {
		font-size: 1rem;
		color: #a0aec0;
	}

	.triggers-box {
		margin-bottom: 1.5rem;
	}

	.trig-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.5rem;
	}

	.btn-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(140px, 1fr));
		gap: 0.5rem;
	}

	.btn-time {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
	}

	.traces-wrap {
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.traces-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		color: #4a5568;
		margin-bottom: 0.75rem;
	}

	.btn-clear {
		background: none;
		border: none;
		font-size: 0.72rem;
		color: #718096;
		cursor: pointer;
	}

	.traces-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.trace-row {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 0.8rem;
	}

	.trace-browser_hit { background: #f0fff4; border-color: #9ae6b4; }
	.trace-cdn_hit { background: #e6f4ea; border-color: #a3d9b5; }
	.trace-stale_swr { background: #ebf8ff; border-color: #bee3f8; }
	.trace-stale_error { background: #fffaf0; border-color: #fbd38d; }
	.trace-origin_miss { background: #ffffff; border-color: #ded8cc; }
	.trace-bypass { background: #fff5f5; border-color: #feb2b2; }

	.t-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.72rem;
		margin-bottom: 0.25rem;
	}

	.t-tag { font-weight: 800; color: #1e3a5f; }
	.t-cf { color: #2d7a4f; }
	.t-lat { color: #718096; }
	.t-time { margin-left: auto; color: #a0aec0; }

	.t-desc {
		font-size: 0.72rem;
		color: #4a5568;
		margin: 0;
		line-height: 1.4;
	}

	.no-traces {
		font-size: 0.75rem;
		color: #718096;
		font-style: italic;
		text-align: center;
		padding: 1rem;
	}

	.mono { font-family: monospace; }
</style>
