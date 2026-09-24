<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface JwtDecoded {
		header: Record<string, any>;
		payload: Record<string, any>;
		signature: string;
		isExpired: boolean;
		timeLeftSec: number;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let activeTab = $state<'jwt' | 'pkce'>('jwt');

	// JWT state
	let rawJwt = $state(
		'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJ1c3JfOTkyMSIsIm5hbWUiOiJBbnQgSm9zaHVhIiwiZW1haWwiOiJqb3NodWFAZXhhbXBsZS5jb20iLCJyb2xlIjoiU3RhZmYgQXJjaGl0ZWN0IiwiaWF0IjoxNzg0NzIwMDAwLCJleHAiOjE5ODQ3MjAwMDB9.insecure-mock-signature-sample'
	);
	let secretKey = $state('super-secret-development-key-32chars');

	// PKCE state
	let pkceStep = $state(1);
	let codeVerifier = $state('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk');
	let codeChallenge = $state('E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
	let authCode = $state('auth_code_9a8bc721');
	let tokenResult = $state<{ access_token?: string; refresh_token?: string; expires_in?: number } | null>(null);

	// Parse JWT helper
	function base64UrlDecode(str: string): string {
		try {
			let base64 = str.replace(/-/g, '+').replace(/_/g, '/');
			while (base64.length % 4) {
				base64 += '=';
			}
			return decodeURIComponent(
				atob(base64)
					.split('')
					.map((c) => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
					.join('')
			);
		} catch {
			return '{}';
		}
	}

	let decodedJwt = $derived.by<JwtDecoded | null>(() => {
		try {
			const parts = rawJwt.trim().split('.');
			if (parts.length < 2) return null;

			const header = JSON.parse(base64UrlDecode(parts[0]));
			const payload = JSON.parse(base64UrlDecode(parts[1]));
			const signature = parts[2] || '';

			const nowSec = Math.floor(Date.now() / 1000);
			const exp = payload.exp || 0;
			const isExpired = exp > 0 && exp < nowSec;
			const timeLeftSec = Math.max(0, exp - nowSec);

			return { header, payload, signature, isExpired, timeLeftSec };
		} catch {
			return null;
		}
	});

	let securityAlerts = $derived.by(() => {
		const alerts: { title: string; desc: string; type: 'error' | 'warning' | 'info' }[] = [];
		if (!decodedJwt) return alerts;

		if (decodedJwt.header.alg?.toLowerCase() === 'none') {
			alerts.push({
				title: 'CRITICAL: Algorithm "none" Signature Bypass (CVE-2015-9235)',
				desc: 'Header menentukan alg: "none". Token ini tidak diverifikasi dan siapa saja bisa mengubah klaim admin!',
				type: 'error',
			});
		}

		if (!decodedJwt.payload.exp) {
			alerts.push({
				title: 'WARNING: Missing Expiration (exp) Claim',
				desc: 'Token tidak memiliki masa berlaku. Jika dicuri, token ini berlaku selamanya tanpa batas waktu.',
				type: 'error',
			});
		}

		if (!decodedJwt.payload.aud) {
			alerts.push({
				title: 'ADVISORY: Missing Audience (aud) Validation',
				desc: 'Token tidak memiliki klaim aud untuk membatasi service tujuan (e.g. aud: "api.nextwork.com").',
				type: 'warning',
			});
		}

		if (decodedJwt.payload.password || decodedJwt.payload.secret) {
			alerts.push({
				title: 'DATA LEAK: Sensitive Credential in JWT Payload',
				desc: 'Ditemukan field sensitif (password/secret) di payload! JWT hanya di-encode Base64, BUKAN dienkripsi.',
				type: 'error',
			});
		}

		return alerts;
	});

	function loadPreset(type: 'admin' | 'expired' | 'none') {
		const now = Math.floor(Date.now() / 1000);
		if (type === 'admin') {
			const h = btoa(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).replace(/=/g, '');
			const p = btoa(JSON.stringify({ sub: 'usr_admin', role: 'SuperAdmin', iat: now, exp: now + 3600, aud: 'api.nextwork.com' })).replace(/=/g, '');
			rawJwt = `${h}.${p}.c2FtcGxlLXNpZ25hdHVyZQ`;
			toast.success('Memuat sampel Admin JWT valid.');
		} else if (type === 'expired') {
			const h = btoa(JSON.stringify({ alg: 'HS256', typ: 'JWT' })).replace(/=/g, '');
			const p = btoa(JSON.stringify({ sub: 'usr_old', role: 'Viewer', iat: now - 7200, exp: now - 3600 })).replace(/=/g, '');
			rawJwt = `${h}.${p}.c2FtcGxlLXNpZ25hdHVyZQ`;
			toast.warning('Memuat sampel Expired JWT.');
		} else if (type === 'none') {
			const h = btoa(JSON.stringify({ alg: 'none', typ: 'JWT' })).replace(/=/g, '');
			const p = btoa(JSON.stringify({ sub: 'usr_attacker', role: 'Root', exp: now + 86400 })).replace(/=/g, '');
			rawJwt = `${h}.${p}.`;
			toast.error('Memuat sampel serangan alg: "none"!');
		}
	}

	async function generateRandomVerifier() {
		const array = new Uint8Array(32);
		crypto.getRandomValues(array);
		let str = '';
		for (let i = 0; i < array.length; i++) {
			str += array[i].toString(16).padStart(2, '0');
		}
		codeVerifier = btoa(str).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '').slice(0, 43);

		// Compute SHA-256 of codeVerifier
		const encoder = new TextEncoder();
		const data = encoder.encode(codeVerifier);
		const hash = await crypto.subtle.digest('SHA-256', data);
		const hashArray = Array.from(new Uint8Array(hash));
		const hashStr = String.fromCharCode.apply(null, hashArray);
		codeChallenge = btoa(hashStr).replace(/\+/g, '-').replace(/\//g, '_').replace(/=/g, '');

		pkceStep = 2;
		toast.success('Code Verifier & Code Challenge (SHA-256) berhasil dihitung!');
	}

	function simulateAuthRedirect() {
		authCode = `code_${Math.random().toString(36).slice(2, 10)}`;
		pkceStep = 3;
		toast.success(`User Login sukses. Authorization Server mengembalikan authorization code: ${authCode}`);
	}

	function simulateTokenExchange() {
		tokenResult = {
			access_token: `eyJhbGciOiJSUzI1NiJ9.${btoa(JSON.stringify({ sub: 'usr_oauth', exp: Math.floor(Date.now() / 1000) + 3600 })).replace(/=/g, '')}.sample_sig`,
			refresh_token: `rt_${Math.random().toString(36).slice(2, 18)}`,
			expires_in: 3600,
		};
		pkceStep = 4;
		toast.success('Token Exchange Sukses! SHA256(verifier) valid.');
	}
</script>

<svelte:head>
	<title>OAuth 2.0 PKCE & JWT Token Playground | NextWork</title>
</svelte:head>

<div class="token-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔐 AUTH IDENTITY & SECURITY AUDITOR</div>
	</div>

	<header class="header">
		<div class="header-pre">OAUTH 2.0 & RFC 7519 JSON WEB TOKEN TOOLKIT</div>
		<h1 class="page-title">OAuth 2.0 PKCE & JWT Token Inspector</h1>
		<p class="page-subtitle">
			Decode dan audit keamanan payload <strong>JWT</strong> (deteksi `alg: none` & credential leaks), serta pahami alur <strong>OAuth 2.0 PKCE</strong> step-by-step.
		</p>
	</header>

	<!-- Tabs Switcher -->
	<div class="tabs-bar">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'jwt'}
			onclick={() => (activeTab = 'jwt')}
		>
			🔍 JWT Decoder & Security Linter
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'pkce'}
			onclick={() => (activeTab = 'pkce')}
		>
			🛡️ OAuth 2.0 PKCE Flow Simulator
		</button>
	</div>

	{#if activeTab === 'jwt'}
		<!-- Presets -->
		<div class="presets-row">
			<span class="label">Preset Sampel Token:</span>
			<button type="button" class="btn-preset" onclick={() => loadPreset('admin')}>
				👑 Admin Role Valid
			</button>
			<button type="button" class="btn-preset" onclick={() => loadPreset('expired')}>
				⏳ Expired Token
			</button>
			<button type="button" class="btn-preset danger" onclick={() => loadPreset('none')}>
				🚨 Alg "none" Vulnerability
			</button>
		</div>

		<!-- Security Alerts Banner -->
		{#if securityAlerts.length > 0}
			<div class="alerts-container">
				{#each securityAlerts as alert}
					<div class="alert-box {alert.type}">
						<div class="alert-title">{alert.title}</div>
						<div class="alert-desc">{alert.desc}</div>
					</div>
				{/each}
			</div>
		{/if}

		<!-- Editor & Inspector Grid -->
		<div class="jwt-grid">
			<!-- Raw JWT Input -->
			<div class="input-card">
				<div class="card-head">
					<label for="jwt-input" class="card-head-title">Encoded Token (Raw JWT)</label>
				</div>
				<textarea
					id="jwt-input"
					bind:value={rawJwt}
					rows="8"
					class="jwt-textarea mono"
					placeholder="Paste token JWT Anda di sini..."
				></textarea>

				<div class="secret-row">
					<label for="secret-key">Verify Secret (HMAC-SHA256):</label>
					<input
						id="secret-key"
						type="password"
						bind:value={secretKey}
						class="secret-input mono"
					/>
				</div>
			</div>

			<!-- Decoded JSON Views -->
			<div class="decoded-card">
				{#if decodedJwt}
					<!-- Header Section -->
					<div class="json-section">
						<div class="json-head">
							<span class="json-tag header-tag">HEADER: ALGORITHM & TOKEN TYPE</span>
						</div>
						<pre class="json-box mono">{JSON.stringify(decodedJwt.header, null, 2)}</pre>
					</div>

					<!-- Payload Section -->
					<div class="json-section">
						<div class="json-head">
							<span class="json-tag payload-tag">PAYLOAD: DATA / CLAIMS</span>
							{#if decodedJwt.isExpired}
								<span class="badge-exp expired">EXPIRED</span>
							{:else if decodedJwt.payload.exp}
								<span class="badge-exp valid">ACTIVE</span>
							{/if}
						</div>
						<pre class="json-box mono">{JSON.stringify(decodedJwt.payload, null, 2)}</pre>
					</div>

					<!-- Signature Section -->
					<div class="json-section">
						<div class="json-head">
							<span class="json-tag sig-tag">SIGNATURE VERIFICATION</span>
						</div>
						<div class="sig-box mono">
							HMACSHA256(base64UrlEncode(header) + "." + base64UrlEncode(payload), secret)
						</div>
					</div>
				{:else}
					<div class="empty-state">
						<span>Format JWT tidak valid. Token harus memiliki format xxxxx.yyyyy.zzzzz</span>
					</div>
				{/if}
			</div>
		</div>
	{:else}
		<!-- PKCE Flow Simulator -->
		<div class="pkce-workspace">
			<div class="pkce-explainer">
				<h3 class="explainer-title">Mengapa PKCE (Proof Key for Code Exchange)?</h3>
				<p class="explainer-text">
					Pada Single-Page Application (SPA) dan Mobile App, client tidak bisa menyimpan client secret dengan aman (public client). PKCE mencegah penyerang mencuri Authorization Code dari custom URI scheme / redirect listener.
				</p>
			</div>

			<!-- 4-Step Stepper -->
			<div class="stepper-grid">
				<!-- Step 1: Code Verifier -->
				<div class="step-card" class:active-step={pkceStep === 1} class:done-step={pkceStep > 1}>
					<div class="step-number">1</div>
					<h4 class="step-title">Generate Code Verifier</h4>
					<p class="step-desc">Client membuat string acak dengan entropi tinggi (43 - 128 karakter).</p>
					<div class="val-box mono">{codeVerifier}</div>
					<button type="button" class="btn-step" onclick={generateRandomVerifier}>
						🎲 Acak Verifier & Hitung SHA-256
					</button>
				</div>

				<!-- Step 2: Code Challenge -->
				<div class="step-card" class:active-step={pkceStep === 2} class:done-step={pkceStep > 2}>
					<div class="step-number">2</div>
					<h4 class="step-title">Derive Code Challenge</h4>
					<p class="step-desc">Kalkulasi <code>BASE64URL(SHA256(verifier))</code> dan kirim saat meminta login.</p>
					<div class="val-box mono">{codeChallenge}</div>
					<button type="button" class="btn-step" onclick={simulateAuthRedirect}>
						🌐 Simulasi Login User & Dapatkan Code →
					</button>
				</div>

				<!-- Step 3: Auth Code Received -->
				<div class="step-card" class:active-step={pkceStep === 3} class:done-step={pkceStep > 3}>
					<div class="step-number">3</div>
					<h4 class="step-title">Receive Auth Code</h4>
					<p class="step-desc">Authorization Server mengembalikan temporary authorization code ke redirect URI.</p>
					<div class="val-box mono">{authCode}</div>
					<button type="button" class="btn-step" onclick={simulateTokenExchange}>
						🔄 Tukar Code + Verifier ke Token Endpoint →
					</button>
				</div>

				<!-- Step 4: Token Issued -->
				<div class="step-card" class:active-step={pkceStep === 4}>
					<div class="step-number">4</div>
					<h4 class="step-title">Token Minted & Validated</h4>
					<p class="step-desc">Server memverifikasi <code>SHA256(verifier) == challenge</code> lalu menerbitkan Access Token.</p>
					{#if tokenResult}
						<div class="val-box mono result">
							<div><strong>Access Token:</strong> {tokenResult.access_token?.slice(0, 32)}...</div>
							<div><strong>Refresh Token:</strong> {tokenResult.refresh_token}</div>
							<div><strong>Expires In:</strong> {tokenResult.expires_in}s</div>
						</div>
					{:else}
						<div class="val-box mono muted">Menunggu step exchange...</div>
					{/if}
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.token-page {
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

	.tabs-bar {
		display: flex;
		gap: 0.5rem;
		border-bottom: 2px solid #ded8cc;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		font-size: 0.85rem;
		font-weight: 700;
		padding: 0.6rem 1.25rem;
		border: none;
		background: transparent;
		color: #718096;
		cursor: pointer;
		position: relative;
		bottom: -2px;
	}

	.tab-btn.active {
		color: #1e3a5f;
		border-bottom: 3px solid #1e3a5f;
	}

	.presets-row {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.6rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 1rem;
		margin-bottom: 1.25rem;
	}

	.label {
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-preset {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #ffffff;
		cursor: pointer;
		color: #1e3a5f;
	}

	.btn-preset.danger {
		border-color: #fca5a5;
		background: #fef2f2;
		color: #a63d40;
	}

	.alerts-container {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
		margin-bottom: 1.5rem;
	}

	.alert-box {
		padding: 0.65rem 0.85rem;
		border-radius: 6px;
		border-left: 4px solid #ded8cc;
	}

	.alert-box.error { background: #fef2f2; border-color: #ef4444; }
	.alert-box.warning { background: #fffbeb; border-color: #f59e0b; }

	.alert-title { font-size: 0.82rem; font-weight: 700; margin-bottom: 0.15rem; color: #1a202c; }
	.alert-desc { font-size: 0.75rem; color: #4a5568; }

	.jwt-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.jwt-grid {
			grid-template-columns: 1fr;
		}
	}

	.input-card, .decoded-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.75rem;
		display: block;
	}

	.jwt-textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #f8f6f1;
		padding: 0.75rem;
		font-size: 0.8rem;
		line-height: 1.4;
		word-break: break-all;
		resize: vertical;
		margin-bottom: 1rem;
	}

	.secret-row {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.78rem;
		color: #4a5568;
	}

	.secret-input {
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #f8f6f1;
		padding: 0.4rem 0.6rem;
		font-size: 0.8rem;
	}

	.json-section {
		margin-bottom: 1.25rem;
	}

	.json-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.json-tag {
		font-size: 0.7rem;
		font-weight: 800;
		letter-spacing: 0.5px;
	}

	.header-tag { color: #dc2626; }
	.payload-tag { color: #7c3aed; }
	.sig-tag { color: #0284c7; }

	.badge-exp {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.1rem 0.4rem;
		border-radius: 3px;
	}

	.badge-exp.expired { background: #fee2e2; color: #a63d40; }
	.badge-exp.valid { background: #e6f4ea; color: #2d7a4f; }

	.json-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		font-size: 0.75rem;
		margin: 0;
		overflow-x: auto;
		color: #1a202c;
	}

	.sig-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem;
		font-size: 0.72rem;
		color: #718096;
		word-break: break-all;
	}

	.mono { font-family: monospace; }

	.empty-state {
		padding: 2rem;
		text-align: center;
		color: #a63d40;
		background: #fef2f2;
		border-radius: 6px;
		font-size: 0.85rem;
	}

	/* PKCE Styles */
	.pkce-explainer {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.explainer-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.explainer-text {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0;
		line-height: 1.5;
	}

	.stepper-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1.25rem;
	}

	.step-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		position: relative;
	}

	.step-card.active-step {
		border: 2px solid #1e3a5f;
		background: #fdfdfd;
	}

	.step-card.done-step {
		border-color: #2d7a4f;
	}

	.step-number {
		width: 28px;
		height: 28px;
		border-radius: 50%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 800;
		font-size: 0.85rem;
		margin-bottom: 0.75rem;
	}

	.step-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.step-desc {
		font-size: 0.75rem;
		color: #718096;
		margin: 0 0 1rem;
		line-height: 1.4;
	}

	.val-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem;
		font-size: 0.7rem;
		word-break: break-all;
		margin-bottom: 1rem;
		color: #1e3a5f;
	}

	.val-box.result {
		background: #e6f4ea;
		border-color: #a7f3d0;
	}

	.val-box.muted { color: #a0aec0; }

	.btn-step {
		margin-top: auto;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.5rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-step:hover {
		background: #142842;
	}
</style>
