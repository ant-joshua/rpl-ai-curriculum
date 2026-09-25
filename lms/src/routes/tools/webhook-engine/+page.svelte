<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'hmac-signing' | 'backoff-jitter' | 'dlq-manager';
	let activeTab = $state<ActiveTab>('hmac-signing');

	// ==========================================
	// TAB 1: HMAC-SHA256 SIGNING (Stripe / GitHub standard)
	// ==========================================
	let webhookSecret = $state('whsec_99a8b7c6d5e4f3a2b1c0d9e8');
	let webhookPayload = $state(
		JSON.stringify(
			{
				event: 'payment.success',
				amount: 5000000,
				currency: 'IDR',
				customer: 'cus_ant_joshua',
				created_at: Math.floor(Date.now() / 1000),
			},
			null,
			2
		)
	);

	let signedTimestamp = $state(Math.floor(Date.now() / 1000));
	let computedHmacHex = $state('');

	async function calculateHmac(secret: string, message: string): Promise<string> {
		const encoder = new TextEncoder();
		const keyData = encoder.encode(secret);
		const cryptoKey = await crypto.subtle.importKey(
			'raw',
			keyData,
			{ name: 'HMAC', hash: 'SHA-256' },
			false,
			['sign']
		);
		const signature = await crypto.subtle.sign('HMAC', cryptoKey, encoder.encode(message));
		const hashArray = Array.from(new Uint8Array(signature));
		return hashArray.map((b) => b.toString(16).padStart(2, '0')).join('');
	}

	async function signPayload() {
		signedTimestamp = Math.floor(Date.now() / 1000);
		const message = `${signedTimestamp}.${webhookPayload}`;
		computedHmacHex = await calculateHmac(webhookSecret, message);
		addToast('Webhook payload ditandatangani dengan HMAC-SHA256!', 'success');
	}

	// Verify section
	let incomingPayload = $state(webhookPayload);
	let incomingTimestamp = $state(signedTimestamp);
	let incomingSignature = $state('');
	let verifyStatus = $state<'IDLE' | 'VALID' | 'INVALID_SIG' | 'EXPIRED'>('IDLE');

	async function verifyIncomingWebhook() {
		const now = Math.floor(Date.now() / 1000);
		// Tolerance 5 minutes (300 seconds)
		if (Math.abs(now - incomingTimestamp) > 300) {
			verifyStatus = 'EXPIRED';
			addToast('Timestamp kedaluwarsa! Potensi serangan replay attack.', 'warning');
			return;
		}

		const message = `${incomingTimestamp}.${incomingPayload}`;
		const expectedSig = await calculateHmac(webhookSecret, message);

		if (expectedSig === incomingSignature && incomingSignature.length > 0) {
			verifyStatus = 'VALID';
			addToast('Tanda tangan valid! Payload terjamin otentik.', 'success');
		} else {
			verifyStatus = 'INVALID_SIG';
			addToast('Tanda tangan TIDAK VALID! Payload telah diubah penyerang.', 'error');
		}
	}

	function copyToIncoming() {
		incomingPayload = webhookPayload;
		incomingTimestamp = signedTimestamp;
		incomingSignature = computedHmacHex;
		addToast('Disalin ke incoming tester.', 'info');
	}

	// ==========================================
	// TAB 2: EXPONENTIAL BACKOFF & JITTER
	// ==========================================
	interface RetrySchedule {
		attempt: number;
		baseDelaySec: number;
		fullJitterSec: number;
	}

	let retryTable = $derived.by(() => {
		const list: RetrySchedule[] = [];
		for (let i = 1; i <= 6; i++) {
			const base = Math.min(300, Math.pow(2, i - 1) * 2); // 2, 4, 8, 16, 32, 64
			const jitter = Math.round((Math.random() * base) * 10) / 10;
			list.push({ attempt: i, baseDelaySec: base, fullJitterSec: jitter });
		}
		return list;
	});

	// ==========================================
	// TAB 3: DLQ (DEAD LETTER QUEUE)
	// ==========================================
	interface DlqItem {
		id: string;
		event: string;
		attempts: number;
		lastError: string;
		timestamp: string;
		status: 'DEAD' | 'REDRIVING' | 'RESOLVED';
	}

	let dlqQueue = $state<DlqItem[]>([
		{
			id: 'evt_fail_9901',
			event: 'order.created',
			attempts: 5,
			lastError: 'HTTP 500 Internal Server Error',
			timestamp: '2026-09-25 09:12:00',
			status: 'DEAD',
		},
		{
			id: 'evt_fail_9902',
			event: 'subscription.canceled',
			attempts: 5,
			lastError: 'ETIMEDOUT (Connection timed out)',
			timestamp: '2026-09-25 09:25:30',
			status: 'DEAD',
		},
	]);

	function redriveItem(id: string) {
		const target = dlqQueue.find((x) => x.id === id);
		if (target) {
			target.status = 'REDRIVING';
			setTimeout(() => {
				target.status = 'RESOLVED';
				addToast(`Event ${id} berhasil di-redrive dan diterima downstream!`, 'success');
			}, 800);
		}
	}
</script>

<svelte:head>
	<title>Webhook Delivery Engine & DLQ Simulator | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">📬 HMAC-SHA256 · FULL JITTER · DEAD LETTER QUEUE</div>
	</div>

	<header class="header">
		<div class="header-pre">EVENT DELIVERY RELIABILITY · STRIPE / GITHUB STANDARD</div>
		<h1 class="page-title">Webhook Delivery Engine & DLQ Simulator</h1>
		<p class="page-subtitle">
			Simulasi sistem pengiriman webhook skala produksi: penandatanganan payload kriptografis <strong>HMAC-SHA256</strong> anti-tamper, penjadwalan retry <strong>Exponential Backoff + Full Jitter</strong> anti Thundering Herd, dan pengolahan <strong>Dead Letter Queue (DLQ)</strong> redrive.
		</p>
	</header>

	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'hmac-signing'}
			onclick={() => activeTab = 'hmac-signing'}
		>
			🔑 1. HMAC-SHA256 Signing & Verification
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'backoff-jitter'}
			onclick={() => activeTab = 'backoff-jitter'}
		>
			📈 2. Exponential Backoff & Full Jitter
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'dlq-manager'}
			onclick={() => activeTab = 'dlq-manager'}
		>
			💀 3. Dead Letter Queue (DLQ) & Redrive
		</button>
	</div>

	<!-- TAB 1: HMAC SIGNING -->
	{#if activeTab === 'hmac-signing'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🔐 Cryptographic HMAC-SHA256 Signing & Header Constructor</h3>
					<span class="badge-accent">STRIPE / GITHUB X-HUB SIGNATURE</span>
				</div>
				<p class="card-desc">
					Webhook rentan terhadap serangan Man-in-the-Middle dan pemalsuan request. Pengirim menandatangani kombinasi <code>timestamp + '.' + raw_body</code> menggunakan rahasia bersama (Shared Secret Key). Penerima memverifikasi tanda tangan sebelum memproses transaksi.
				</p>

				<div class="split-col">
					<!-- Sender Box -->
					<div class="col-box">
						<h4 class="col-title">📤 1. Sender (Webhook Producer)</h4>
						<label class="lbl">Webhook Secret Key (whsec_...):</label>
						<input type="text" class="input-text mono" bind:value={webhookSecret} />

						<label class="lbl">Payload Body (JSON):</label>
						<textarea class="textarea-body mono" rows="6" bind:value={webhookPayload}></textarea>

						<button type="button" class="btn-primary" onclick={signPayload}>
							✍️ Sign Webhook Payload (Generate Signature)
						</button>

						{#if computedHmacHex}
							<div class="sig-card">
								<span class="sig-lbl mono">Stripe-Signature Header Header:</span>
								<div class="sig-val mono break-all">
									t={signedTimestamp},v1={computedHmacHex}
								</div>
								<button type="button" class="btn-copy" onclick={copyToIncoming}>
									📋 Salin ke Verifier Penerima →
								</button>
							</div>
						{/if}
					</div>

					<!-- Receiver Box -->
					<div class="col-box">
						<h4 class="col-title">📥 2. Receiver (Consumer Verification Sandbox)</h4>
						<label class="lbl">Received Timestamp (t):</label>
						<input type="number" class="input-text mono" bind:value={incomingTimestamp} />

						<label class="lbl">Received Signature (v1 Hex):</label>
						<input type="text" class="input-text mono" bind:value={incomingSignature} placeholder="Paste hex signature..." />

						<label class="lbl">Received Raw Body:</label>
						<textarea class="textarea-body mono" rows="6" bind:value={incomingPayload}></textarea>

						<button type="button" class="btn-verify" onclick={verifyIncomingWebhook}>
							🔍 Verifikasi Keaslian Webhook
						</button>

						{#if verifyStatus === 'VALID'}
							<div class="banner banner-pass">
								✅ <strong>200 OK: SIGNATURE VALID!</strong> Request asli dari provider terverifikasi. Transaksi diproses.
							</div>
						{:else if verifyStatus === 'INVALID_SIG'}
							<div class="banner banner-fail">
								❌ <strong>400 BAD REQUEST: INVALID SIGNATURE!</strong> Data telah diubah atau secret key salah. Request ditolak!
							</div>
						{:else if verifyStatus === 'EXPIRED'}
							<div class="banner banner-warn">
								⚠️ <strong>400 BAD REQUEST: TIMESTAMP EXPIRED!</strong> Selisih waktu &gt; 300 detik. Replay attack digagalkan!
							</div>
						{/if}
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: BACKOFF & JITTER -->
	{#if activeTab === 'backoff-jitter'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">📈 Exponential Backoff + Full Jitter (AWS Architecture Standard)</h3>
					<span class="badge-accent">ANTI-THUNDERING HERD</span>
				</div>
				<p class="card-desc">
					Jika endpoint penerima down dan 10.000 webhook di-retry secara deterministik pada detik ke-2, 4, 8, maka server downstream akan kembali tumbang karena lonjakan sinkron (*Thundering Herd*). <strong>Full Jitter</strong> menyebarkan beban secara acak seragam: <code>Sleep = random_between(0, min(Max, Base * 2^attempt))</code>.
				</p>

				<table class="retry-table mono">
					<thead>
						<tr>
							<th>Attempt #</th>
							<th>Pure Exponential Backoff</th>
							<th>Full Jitter Window [0, Delay]</th>
							<th>Actual Jittered Sleep</th>
						</tr>
					</thead>
					<tbody>
						{#each retryTable as item}
							<tr>
								<td><strong>Attempt {item.attempt}</strong></td>
								<td>{item.baseDelaySec} Detik</td>
								<td>0 s s/d {item.baseDelaySec} s</td>
								<td class="jitter-val">🎲 {item.fullJitterSec} Detik</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</div>
	{/if}

	<!-- TAB 3: DLQ -->
	{#if activeTab === 'dlq-manager'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">💀 Dead Letter Queue (DLQ) Management & Manual Redrive</h3>
					<span class="badge-accent">UNRECOVERABLE EVENTS</span>
				</div>
				<p class="card-desc">
					Webhook yang gagal setelah 5x percobaan tidak boleh dibuang. Payload disimpan di DLQ untuk diinvestigasi oleh tim engineering dan di-redrive ulang begitu endpoint downstream pulih.
				</p>

				<div class="dlq-list">
					{#each dlqQueue as item}
						<div class="dlq-card" class:dlq-resolved={item.status === 'RESOLVED'}>
							<div class="dlq-meta">
								<span class="dlq-id mono">{item.id}</span>
								<span class="dlq-evt mono">{item.event}</span>
								<span class="dlq-err mono">{item.lastError}</span>
								<span class="dlq-time mono">{item.timestamp}</span>
							</div>

							<div class="dlq-act">
								{#if item.status === 'RESOLVED'}
									<span class="badge-resolved">✓ RESOLVED / REDRIVEN</span>
								{:else}
									<button
										type="button"
										class="btn-redrive"
										disabled={item.status === 'REDRIVING'}
										onclick={() => redriveItem(item.id)}
									>
										{item.status === 'REDRIVING' ? '⏳ Redriving...' : '🚀 Redrive Event'}
									</button>
								{/if}
							</div>
						</div>
					{/each}
				</div>
			</div>
		</div>
	{/if}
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

	.tabs-nav {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.85rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.tab-content {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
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
		margin: 0 0 1.25rem;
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

	.split-col {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 800px) {
		.split-col { grid-template-columns: 1fr; }
	}

	.col-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.col-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.input-text {
		width: 100%;
		padding: 0.5rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #ffffff;
		font-size: 0.8rem;
		box-sizing: border-box;
	}

	.textarea-body {
		width: 100%;
		padding: 0.5rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #1e293b;
		color: #f8fafc;
		font-size: 0.78rem;
		resize: vertical;
		box-sizing: border-box;
	}

	.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.55rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-verify {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.55rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.sig-card {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem;
		border-radius: 4px;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		margin-top: 0.5rem;
	}

	.sig-lbl { font-size: 0.68rem; color: #94a3b8; font-weight: 700; }
	.sig-val { font-size: 0.75rem; color: #38bdf8; }

	.btn-copy {
		background: #334155;
		color: #ffffff;
		border: none;
		border-radius: 3px;
		padding: 0.3rem 0.6rem;
		font-size: 0.72rem;
		font-weight: 700;
		cursor: pointer;
		margin-top: 0.3rem;
		width: fit-content;
	}

	.banner {
		padding: 0.75rem 1rem;
		border-radius: 4px;
		font-size: 0.8rem;
		border: 1px solid;
		margin-top: 0.5rem;
	}

	.banner-pass { background: #f0fdf4; border-color: #86efac; color: #166534; }
	.banner-fail { background: #fef2f2; border-color: #fca5a5; color: #991b1b; }
	.banner-warn { background: #fffbeb; border-color: #fde68a; color: #92400e; }

	/* TAB 2: RETRY TABLE */
	.retry-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.85rem;
	}

	.retry-table th, .retry-table td {
		border: 1px solid #ded8cc;
		padding: 0.6rem 0.85rem;
		text-align: left;
	}

	.retry-table th { background: #f8f6f1; color: #1e3a5f; }
	.jitter-val { color: #2d7a4f; font-weight: 700; }

	/* TAB 3: DLQ */
	.dlq-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.dlq-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.dlq-resolved {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.dlq-meta {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.dlq-id { font-size: 0.75rem; font-weight: 800; color: #1e3a5f; }
	.dlq-evt { font-size: 0.8rem; font-weight: 700; color: #2d3748; }
	.dlq-err { font-size: 0.72rem; color: #dc2626; }
	.dlq-time { font-size: 0.68rem; color: #718096; }

	.btn-redrive {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.45rem 0.85rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
	}

	.badge-resolved {
		font-size: 0.72rem;
		font-weight: 800;
		color: #166534;
		background: #dcfce7;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
	}

	.lbl { font-size: 0.7rem; font-weight: 700; color: #718096; }
	.mono { font-family: monospace; }
	.break-all { word-break: break-all; }
</style>
