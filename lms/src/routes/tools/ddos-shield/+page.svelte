<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ShieldMode = 'PASS' | 'JS_CHALLENGE' | 'MANAGED_CAPTCHA' | 'HARD_BLOCK';
	let currentMode = $state<ShieldMode>('JS_CHALLENGE');

	interface IncomingRequest {
		id: string;
		ip: string;
		userAgent: string;
		ja3Hash: string;
		isBot: boolean;
		actionTaken: 'PASSED' | 'CHALLENGED' | 'BLOCKED';
	}

	let blockedJa3Hashes = $state<string[]>([
		'e7d705a3286e19ea42f587b344ee6865', // Mirai / Golang Botnet JA3
		'b32309a26cedf138e0a0b9943037c5ec', // Python Requests Scraper
	]);

	let trafficLog = $state<IncomingRequest[]>([
		{
			id: 'req_1',
			ip: '114.122.9.14',
			userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7)',
			ja3Hash: 'a0e9f5d64349fb13191bc781f81f42e1',
			isBot: false,
			actionTaken: 'PASSED',
		},
		{
			id: 'req_2',
			ip: '185.220.101.5',
			userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)',
			ja3Hash: 'e7d705a3286e19ea42f587b344ee6865',
			isBot: true,
			actionTaken: 'BLOCKED',
		},
		{
			id: 'req_3',
			ip: '194.26.29.112',
			userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0)',
			ja3Hash: 'b32309a26cedf138e0a0b9943037c5ec',
			isBot: true,
			actionTaken: 'CHALLENGED',
		},
	]);

	function injectBotnetWave() {
		const newBotRequests: IncomingRequest[] = [
			{
				id: `req_${Date.now()}_1`,
				ip: `185.${Math.floor(Math.random() * 255)}.${Math.floor(Math.random() * 255)}.12`,
				userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0',
				ja3Hash: 'e7d705a3286e19ea42f587b344ee6865',
				isBot: true,
				actionTaken: currentMode === 'HARD_BLOCK' ? 'BLOCKED' : currentMode === 'MANAGED_CAPTCHA' ? 'CHALLENGED' : 'CHALLENGED',
			},
			{
				id: `req_${Date.now()}_2`,
				ip: `45.${Math.floor(Math.random() * 255)}.${Math.floor(Math.random() * 255)}.88`,
				userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 14_0)',
				ja3Hash: 'e7d705a3286e19ea42f587b344ee6865',
				isBot: true,
				actionTaken: currentMode === 'HARD_BLOCK' ? 'BLOCKED' : 'CHALLENGED',
			},
		];
		trafficLog = [...newBotRequests, ...trafficLog.slice(0, 8)];
		addToast('⚡ Gelombang serangan botnet disimulasikan! Firewall memeriksa JA3 fingerprint.', 'warning');
	}

	// HTTP/2 Rapid Reset simulation
	let rapidResetActive = $state(false);
	let streamResetCount = $state(0);

	function toggleRapidReset() {
		rapidResetActive = !rapidResetActive;
		if (rapidResetActive) {
			streamResetCount = 145000;
			addToast('🚨 HTTP/2 Rapid Reset (CVE-2023-44487) aktif! 145k RST_STREAM frames dikirim!', 'error');
		} else {
			streamResetCount = 0;
			addToast('HTTP/2 Stream Reset Attack dihentikan.', 'info');
		}
	}
</script>

<svelte:head>
	<title>L7 DDoS Shield & TLS Fingerprinting | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🛡️ L7 DDOS · JA3 FINGERPRINTING · HTTP/2 RAPID RESET · WAF</div>
	</div>

	<header class="header">
		<div class="header-pre">APPLICATION SECURITY · ZERO-TRUST WAF · EDGE MITIGATION</div>
		<h1 class="page-title">L7 DDoS Shield & TLS Fingerprint Lab</h1>
		<p class="page-subtitle">
			Simulasi mitigasi serangan Layer 7 canggih: identifikasi botnet memakai <strong>JA3 / JA4 TLS Fingerprinting</strong> meski IP & User-Agent disamarkan, mitigasi <strong>HTTP/2 Rapid Reset (CVE-2023-44487)</strong>, dan tantangan bertingkat (JS PoW & Turnstile).
		</p>
	</header>

	<!-- Controls & Mode Selector -->
	<div class="ctrl-bar">
		<div class="left-ctrl">
			<label class="lbl">Tingkat Proteksi WAF (Shield Policy):</label>
			<div class="btn-group">
				<button
					type="button"
					class="btn-policy"
					class:pol-active={currentMode === 'PASS'}
					onclick={() => currentMode = 'PASS'}
				>
					🟢 Standard Pass-Through
				</button>
				<button
					type="button"
					class="btn-policy"
					class:pol-active={currentMode === 'JS_CHALLENGE'}
					onclick={() => currentMode = 'JS_CHALLENGE'}
				>
					🟡 Silent JS Challenge (PoW)
				</button>
				<button
					type="button"
					class="btn-policy"
					class:pol-active={currentMode === 'MANAGED_CAPTCHA'}
					onclick={() => currentMode = 'MANAGED_CAPTCHA'}
				>
					🟠 Managed Turnstile
				</button>
				<button
					type="button"
					class="btn-policy"
					class:pol-active={currentMode === 'HARD_BLOCK'}
					onclick={() => currentMode = 'HARD_BLOCK'}
				>
					🔴 Hard Drop 403 Forbidden
				</button>
			</div>
		</div>

		<div class="right-ctrl">
			<button type="button" class="btn-action btn-attack" onclick={injectBotnetWave}>
				👾 Injeksi Botnet Wave
			</button>
			<button
				type="button"
				class="btn-action"
				class:btn-reset-active={rapidResetActive}
				onclick={toggleRapidReset}
			>
				{rapidResetActive ? '🛑 Matikan Rapid Reset' : '🌪️ Simulasikan HTTP/2 Rapid Reset'}
			</button>
		</div>
	</div>

	<!-- HTTP/2 Rapid Reset Alert if active -->
	{#if rapidResetActive}
		<div class="alert-box">
			<div class="alert-head">
				<span class="alert-title">🚨 CVE-2023-44487: HTTP/2 RAPID RESET ATTACK IN PROGRESS</span>
				<span class="alert-metric mono">{streamResetCount.toLocaleString('id-ID')} cancel/sec</span>
			</div>
			<p class="alert-p">
				Klien mengirim ribuan frame <code>HEADERS</code> segera disusul <code>RST_STREAM</code> dalam satu frame TCP. Mitigasi: Edge memutus koneksi (GOAWAY frame) jika rasio pembatalan stream melebihi 100 resets/sec per koneksi TCP.
			</p>
		</div>
	{/if}

	<!-- Traffic Inspector Grid -->
	<div class="grid-2">
		<!-- Traffic Table -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">📡 Real-Time L7 Traffic & JA3 Fingerprint Inspector</h3>
				<span class="badge-accent">TLS CLIENT HELLO</span>
			</div>
			<p class="card-desc">
				Botnet menggunakan residential proxy untuk merotasi IP dan memalsukan <code>User-Agent</code> Chrome, namun fingerprint TLS binary (JA3) tetap identik.
			</p>

			<div class="table-wrap">
				<table class="data-table mono">
					<thead>
						<tr>
							<th>Client IP & UA</th>
							<th>JA3 Fingerprint Hash</th>
							<th>Type</th>
							<th>WAF Action</th>
						</tr>
					</thead>
					<tbody>
						{#each trafficLog as req}
							<tr>
								<td>
									<strong>{req.ip}</strong><br />
									<span class="ua-txt">{req.userAgent.slice(0, 32)}...</span>
								</td>
								<td>
									<span class="ja3-hash">{req.ja3Hash.slice(0, 16)}...</span>
								</td>
								<td>
									<span class="tag-type" class:type-bot={req.isBot} class:type-human={!req.isBot}>
										{req.isBot ? 'BOTNET' : 'LEGIT HUMAN'}
									</span>
								</td>
								<td>
									<span
										class="action-pill"
										class:act-pass={req.actionTaken === 'PASSED'}
										class:act-chal={req.actionTaken === 'CHALLENGED'}
										class:act-block={req.actionTaken === 'BLOCKED'}
									>
										{req.actionTaken}
									</span>
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</div>

		<!-- JA3 Blacklist Rules -->
		<div class="card">
			<div class="card-head">
				<h3 class="card-title">🔐 JA3 Fingerprint Signature Database</h3>
				<span class="badge-accent">{blockedJa3Hashes.length} Signatures</span>
			</div>
			<p class="card-desc">
				Daftar signature TLS Client Hello yang terdeteksi berasal dari runtime automasi/headless tanpa browser sungguhan.
			</p>

			<div class="ja3-rules mono">
				<div class="rule-item">
					<div class="rule-top">
						<span class="sig-name">Golang / Mirai Scanner:</span>
						<span class="rule-badge">BLOCKED</span>
					</div>
					<div class="rule-hash">e7d705a3286e19ea42f587b344ee6865</div>
					<div class="rule-desc">TLS 1.3, Golang crypto/tls default cipher suites.</div>
				</div>

				<div class="rule-item">
					<div class="rule-top">
						<span class="sig-name">Python Requests / Scrapy:</span>
						<span class="rule-badge">BLOCKED</span>
					</div>
					<div class="rule-hash">b32309a26cedf138e0a0b9943037c5ec</div>
					<div class="rule-desc">OpenSSL default ciphers tanpa ekstensi browser modern.</div>
				</div>

				<div class="rule-item">
					<div class="rule-top">
						<span class="sig-name">Genuine Google Chrome / Edge:</span>
						<span class="rule-badge badge-allow">ALLOWED</span>
					</div>
					<div class="rule-hash">a0e9f5d64349fb13191bc781f81f42e1</div>
					<div class="rule-desc">BoringSSL dengan GREASE ciphers & HTTP/2 ALPN support.</div>
				</div>
			</div>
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

	.right-ctrl {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.btn-group {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.btn-policy {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.pol-active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.btn-action {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-attack { background: #d97706; }
	.btn-reset-active { background: #dc2626; }

	.alert-box {
		background: #fef2f2;
		border: 1px solid #f87171;
		border-radius: 8px;
		padding: 1rem;
		margin-bottom: 1.5rem;
	}

	.alert-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.35rem;
	}

	.alert-title { font-size: 0.85rem; font-weight: 800; color: #991b1b; }
	.alert-metric { font-size: 0.85rem; font-weight: 800; color: #dc2626; }
	.alert-p { font-size: 0.78rem; color: #7f1d1d; margin: 0; line-height: 1.4; }

	.grid-2 {
		display: grid;
		grid-template-columns: 1.3fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 850px) {
		.grid-2 { grid-template-columns: 1fr; }
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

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

	.table-wrap {
		overflow-x: auto;
	}

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.75rem;
	}

	.data-table th, .data-table td {
		padding: 0.55rem 0.75rem;
		border-bottom: 1px solid #ded8cc;
		text-align: left;
	}

	.data-table th { background: #f8f6f1; color: #1e3a5f; }

	.ua-txt { font-size: 0.65rem; color: #718096; }
	.ja3-hash { color: #1e3a5f; font-weight: 700; }

	.tag-type {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.type-bot { background: #fee2e2; color: #991b1b; }
	.type-human { background: #dcfce7; color: #166534; }

	.action-pill {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.act-pass { background: #dcfce7; color: #166534; }
	.act-chal { background: #fef3c7; color: #92400e; }
	.act-block { background: #fee2e2; color: #991b1b; }

	/* JA3 rules */
	.ja3-rules {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.rule-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.rule-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.sig-name { font-size: 0.75rem; font-weight: 800; color: #1e3a5f; }
	.rule-badge {
		background: #fee2e2;
		color: #991b1b;
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
	}

	.badge-allow { background: #dcfce7; color: #166534; }

	.rule-hash { font-size: 0.72rem; color: #b8860b; font-weight: 700; }
	.rule-desc { font-size: 0.68rem; color: #4a5568; }

	.lbl { font-size: 0.72rem; font-weight: 700; color: #718096; }
	.mono { font-family: monospace; }
</style>
