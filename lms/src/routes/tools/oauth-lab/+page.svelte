<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'pkce-flow' | 'state-csrf' | 'jwt-exploits';
	let activeTab = $state<ActiveTab>('pkce-flow');

	// ==========================================
	// TAB 1: PKCE FLOW SIMULATOR (RFC 7636)
	// ==========================================
	let clientId = $state('ant-spa-client-99');
	let redirectUri = $state('https://app.ant-joshua.com/callback');
	let codeVerifier = $state('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk');
	let codeChallenge = $state('E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM');
	let stateParam = $state('xyz_csrf_guard_778899');
	let currentStep = $state<1 | 2 | 3 | 4 | 5>(1);

	let generatedAuthUrl = $derived(
		`https://auth.company.com/oauth/authorize?` +
		`response_type=code` +
		`&client_id=${encodeURIComponent(clientId)}` +
		`&redirect_uri=${encodeURIComponent(redirectUri)}` +
		`&scope=openid%20profile%20email` +
		`&state=${encodeURIComponent(stateParam)}` +
		`&code_challenge=${encodeURIComponent(codeChallenge)}` +
		`&code_challenge_method=S256`
	);

	let issuedAuthCode = $state('auth_code_9a8b7c6d5e');
	let tokenExchangeStatus = $state<'IDLE' | 'SUCCESS' | 'MISMATCH'>('IDLE');

	// Crypto helpers for PKCE
	async function generateRandomVerifier() {
		const charset = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
		let result = '';
		const randomValues = new Uint8Array(48);
		crypto.getRandomValues(randomValues);
		for (let i = 0; i < randomValues.length; i++) {
			result += charset[randomValues[i] % charset.length];
		}
		codeVerifier = result;

		// Calculate S256 Challenge
		const encoder = new TextEncoder();
		const data = encoder.encode(codeVerifier);
		const hash = await crypto.subtle.digest('SHA-256', data);
		const bytes = new Uint8Array(hash);
		let binary = '';
		for (let i = 0; i < bytes.byteLength; i++) {
			binary += String.fromCharCode(bytes[i]);
		}
		const base64 = btoa(binary);
		codeChallenge = base64.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
		currentStep = 2;
		addToast('Code Verifier & S256 Challenge berhasil digenerate!', 'success');
	}

	async function simulateTokenExchange(tamperVerifier = false) {
		const testVerifier = tamperVerifier ? codeVerifier + '_TAMPERED' : codeVerifier;
		const encoder = new TextEncoder();
		const data = encoder.encode(testVerifier);
		const hash = await crypto.subtle.digest('SHA-256', data);
		const bytes = new Uint8Array(hash);
		let binary = '';
		for (let i = 0; i < bytes.byteLength; i++) {
			binary += String.fromCharCode(bytes[i]);
		}
		const base64 = btoa(binary);
		const computedChallenge = base64.replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');

		if (computedChallenge === codeChallenge) {
			tokenExchangeStatus = 'SUCCESS';
			currentStep = 5;
			addToast('PKCE Verifikasi Cocok! Access & ID Token diterbitkan.', 'success');
		} else {
			tokenExchangeStatus = 'MISMATCH';
			addToast('PKCE Gagal! SHA256(verifier) tidak cocok dengan code_challenge.', 'error');
		}
	}

	// ==========================================
	// TAB 2: STATE ANTI-CSRF
	// ==========================================
	let clientBrowserState = $state('anti_csrf_secret_9988');
	let returnedStateFromAuth = $state('anti_csrf_secret_9988');
	let stateCheckResult = $derived(
		clientBrowserState === returnedStateFromAuth
			? { valid: true, msg: 'STATE VALID: Request berasal dari sesi otentikasi browser yang sama. Bebas CSRF.' }
			: { valid: false, msg: 'CSRF ATTACK DETECTED: State dari callback tidak cocok dengan session browser pengguna! Auth Code dibatalkan.' }
	);

	// ==========================================
	// TAB 3: JWT EXPLOITS
	// ==========================================
	type JwtAttackType = 'NONE_ALG' | 'KEY_CONFUSION' | 'EXPIRED_TOKEN';
	let selectedAttack = $state<JwtAttackType>('NONE_ALG');

	let tokenHeader = $state({ alg: 'none', typ: 'JWT' });
	let tokenPayload = $state({
		sub: 'usr_88992',
		name: 'Ant Joshua',
		role: 'admin',
		iat: Math.floor(Date.now() / 1000) - 3600,
		exp: Math.floor(Date.now() / 1000) + 3600,
	});

	let exploitResult = $state<{ allowed: boolean; details: string }>({
		allowed: false,
		details: 'Tekan Uji Coba Exploit untuk mensimulasikan parsing verifier backend.',
	});

	function testJwtExploit() {
		if (selectedAttack === 'NONE_ALG') {
			tokenHeader = { alg: 'none', typ: 'JWT' };
			tokenPayload.role = 'superadmin_hacked';
			exploitResult = {
				allowed: false,
				details: '🛡️ BLOCKED: Backend modern menolak JWT dengan alg: "none". RFC 7519 mewajibkan verifikasi algoritma eksplisit (whitelist: RS256/ES256).',
			};
			addToast('Exploit alg: none ditolak oleh backend!', 'info');
		} else if (selectedAttack === 'KEY_CONFUSION') {
			exploitResult = {
				allowed: false,
				details: '🛡️ BLOCKED: Algoritma HS256 ditolak karena asymmetric key validator hanya menerima RS256 public key. Mencegah pemakaian public key sebagai HMAC secret.',
			};
			addToast('Key Confusion attack digagalkan!', 'info');
		} else if (selectedAttack === 'EXPIRED_TOKEN') {
			tokenPayload.exp = Math.floor(Date.now() / 1000) - 600; // 10 minutes ago
			exploitResult = {
				allowed: false,
				details: '🛡️ BLOCKED: Token kedaluwarsa! Klaim "exp" dievaluasi dan ditolak dengan HTTP 401 Unauthorized (TokenExpiredError).',
			};
			addToast('Expired token berhasil ditolak!', 'warning');
		}
	}
</script>

<svelte:head>
	<title>OAuth 2.0, OIDC & PKCE Security Lab | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔐 RFC 7636 · OPENID CONNECT · JWT SECURITY</div>
	</div>

	<header class="header">
		<div class="header-pre">RFC 7636 · PKCE (PROOF KEY FOR CODE EXCHANGE) · OIDC · ANTI-CSRF</div>
		<h1 class="page-title">OAuth 2.0, OIDC & PKCE Security Lab</h1>
		<p class="page-subtitle">
			Simulasi interaktif standar keamanan auth modern: alur <strong>Authorization Code Flow dengan PKCE S256</strong> untuk Single Page App (tanpa client secret), validasi <strong>State Anti-CSRF</strong>, dan sandbox mitigasi serangan <strong>JWT Vulnerabilities</strong>.
		</p>
	</header>

	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'pkce-flow'}
			onclick={() => activeTab = 'pkce-flow'}
		>
			🔑 1. PKCE Authorization Code Flow
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'state-csrf'}
			onclick={() => activeTab = 'state-csrf'}
		>
			🛡️ 2. State Token Anti-CSRF
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'jwt-exploits'}
			onclick={() => activeTab = 'jwt-exploits'}
		>
			⚡ 3. JWT Exploit & Algorithm Lab
		</button>
	</div>

	<!-- TAB 1: PKCE FLOW -->
	{#if activeTab === 'pkce-flow'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🔐 Step-by-Step PKCE Authorization Code Exchange (RFC 7636)</h3>
					<span class="badge-accent">RECOMMENDED FOR SPA / MOBILE</span>
				</div>
				<p class="card-desc">
					Aplikasi SPA (React/Svelte/Vue) tidak boleh menyimpan <code>client_secret</code> karena kode JS berjalan di browser publik. PKCE menggantikan secret dengan pasangan dinamis: <strong>code_verifier</strong> (rahasia di browser) dan <strong>code_challenge</strong> ($SHA256$).
				</p>

				<!-- Stepper Grid -->
				<div class="stepper-grid">
					<!-- Step 1 -->
					<div class="step-card" class:step-active={currentStep === 1}>
						<div class="step-num mono">STEP 1</div>
						<h4 class="step-title">Generate High-Entropy Verifier</h4>
						<p class="step-p">Browser membuat random cryptographic string 43–128 karakter.</p>
						<button type="button" class="btn-step" onclick={generateRandomVerifier}>
							🎲 Generate Verifier & Challenge
						</button>
					</div>

					<!-- Step 2 -->
					<div class="step-card" class:step-active={currentStep === 2}>
						<div class="step-num mono">STEP 2</div>
						<h4 class="step-title">Compute SHA-256 Challenge</h4>
						<p class="step-p"><code>code_challenge = BASE64URL(SHA256(verifier))</code></p>
						<div class="mini-val mono">{codeChallenge.slice(0, 20)}...</div>
					</div>

					<!-- Step 3 -->
					<div class="step-card" class:step-active={currentStep === 3}>
						<div class="step-num mono">STEP 3</div>
						<h4 class="step-title">Redirect to Auth Server</h4>
						<p class="step-p">User login di IdP. IdP menyimpan <code>code_challenge</code>.</p>
						<button type="button" class="btn-step" onclick={() => currentStep = 3}>
							🌐 Simulasikan User Login
						</button>
					</div>

					<!-- Step 4 & 5 -->
					<div class="step-card" class:step-active={currentStep >= 4}>
						<div class="step-num mono">STEP 4 & 5</div>
						<h4 class="step-title">POST /token Exchange</h4>
						<p class="step-p">Kirim <code>auth_code</code> + <code>code_verifier</code> asli ke backend token endpoint.</p>
						<div class="btn-group-row">
							<button type="button" class="btn-step btn-green" onclick={() => simulateTokenExchange(false)}>
								✅ Valid Exchange
							</button>
							<button type="button" class="btn-step btn-red" onclick={() => simulateTokenExchange(true)}>
								❌ Tampered Verifier
							</button>
						</div>
					</div>
				</div>

				<!-- Live Values Inspector -->
				<div class="inspector-box">
					<div class="ins-row">
						<span class="ins-lbl mono">code_verifier (Rahasia Client Browser):</span>
						<span class="ins-val mono">{codeVerifier}</span>
					</div>
					<div class="ins-row">
						<span class="ins-lbl mono">code_challenge (Terkirim di URL Authorize):</span>
						<span class="ins-val mono">{codeChallenge}</span>
					</div>
					<div class="ins-row">
						<span class="ins-lbl mono">Generated Authorization URL:</span>
						<span class="ins-val mono break-all">{generatedAuthUrl}</span>
					</div>
					<div class="ins-row">
						<span class="ins-lbl mono">Token Endpoint Exchange Status:</span>
						{#if tokenExchangeStatus === 'SUCCESS'}
							<span class="badge-status status-pass">200 OK — ACCESS_TOKEN & ID_TOKEN ISSUED!</span>
						{:else if tokenExchangeStatus === 'MISMATCH'}
							<span class="badge-status status-fail">400 Bad Request — INVALID_GRANT (PKCE verification failed)</span>
						{:else}
							<span class="badge-status status-idle">WAITING FOR EXCHANGE</span>
						{/if}
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: STATE ANTI-CSRF -->
	{#if activeTab === 'state-csrf'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🛡️ OAuth State Parameter & Cross-Site Request Forgery (CSRF) Mitigation</h3>
					<span class="badge-accent">RFC 6749 SECTION 10.12</span>
				</div>
				<p class="card-desc">
					Parameter <code>state</code> mengikat request otentikasi browser pengguna dengan callback yang diterima dari IdP. Tanpa verifikasi state, penyerang bisa memaksa korban login ke akun milik penyerang (*Login CSRF*).
				</p>

				<div class="csrf-grid">
					<div class="csrf-col">
						<label class="lbl">State Tersimpan di Session Browser Korban:</label>
						<input type="text" class="input-text mono" bind:value={clientBrowserState} />
					</div>
					<div class="csrf-col">
						<label class="lbl">State yang Dikembalikan oleh Callback URL:</label>
						<input type="text" class="input-text mono" bind:value={returnedStateFromAuth} />
					</div>
				</div>

				<div class="csrf-actions">
					<button
						type="button"
						class="btn-tool"
						onclick={() => returnedStateFromAuth = clientBrowserState}
					>
						✅ Set Normal Flow (State Cocok)
					</button>
					<button
						type="button"
						class="btn-tool btn-tool-bad"
						onclick={() => returnedStateFromAuth = 'attacker_forged_state_666'}
					>
						⚠️ Simulasikan Serangan CSRF (State Tidak Cocok)
					</button>
				</div>

				<div class="result-banner" class:banner-pass={stateCheckResult.valid} class:banner-fail={!stateCheckResult.valid}>
					<div class="banner-title mono">{stateCheckResult.valid ? 'PASSED: STATE INTEGRITY VERIFIED' : 'BLOCKED: CSRF DETECTED'}</div>
					<p class="banner-p">{stateCheckResult.msg}</p>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 3: JWT EXPLOITS -->
	{#if activeTab === 'jwt-exploits'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">⚡ Common JWT Vulnerabilities & Attack Vectors</h3>
					<span class="badge-accent">OWASP API SECURITY</span>
				</div>
				<p class="card-desc">
					JSON Web Tokens (JWT) sering menjadi korban kesalahan konfigurasi library verifikasi. Simulator ini menunjukkan 3 kerentanan paling mematikan.
				</p>

				<div class="attack-selector">
					<button
						type="button"
						class="btn-sel"
						class:active-sel={selectedAttack === 'NONE_ALG'}
						onclick={() => selectedAttack = 'NONE_ALG'}
					>
						1. Algorithm "none" Bypass
					</button>
					<button
						type="button"
						class="btn-sel"
						class:active-sel={selectedAttack === 'KEY_CONFUSION'}
						onclick={() => selectedAttack = 'KEY_CONFUSION'}
					>
						2. Asymmetric Key Confusion (RSA vs HMAC)
					</button>
					<button
						type="button"
						class="btn-sel"
						class:active-sel={selectedAttack === 'EXPIRED_TOKEN'}
						onclick={() => selectedAttack = 'EXPIRED_TOKEN'}
					>
						3. Expired Token / Replay Attack
					</button>
				</div>

				<div class="jwt-inspect-grid">
					<div class="jwt-card">
						<span class="jwt-lbl mono">HEADER: Algorithm & Token Type</span>
						<pre class="jwt-json mono">{JSON.stringify(tokenHeader, null, 2)}</pre>
					</div>
					<div class="jwt-card">
						<span class="jwt-lbl mono">PAYLOAD: Claims & User Role</span>
						<pre class="jwt-json mono">{JSON.stringify(tokenPayload, null, 2)}</pre>
					</div>
				</div>

				<button type="button" class="btn-run-exploit" onclick={testJwtExploit}>
					💥 Jalankan Uji Coba Exploit Terhadap Verifier
				</button>

				<div class="exploit-eval-box">
					<h4 class="eval-title mono">HASIL AUDIT SISTEM VERIFIER:</h4>
					<p class="eval-details">{exploitResult.details}</p>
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
		transition: all 0.15s;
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

	/* Stepper */
	.stepper-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.step-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.step-active {
		border-color: #1e3a5f;
		box-shadow: 0 0 0 2px #1e3a5f22;
	}

	.step-num {
		font-size: 0.65rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.step-title {
		font-size: 0.88rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.step-p {
		font-size: 0.75rem;
		color: #4a5568;
		margin: 0;
		line-height: 1.4;
	}

	.mini-val {
		font-size: 0.7rem;
		background: #ffffff;
		padding: 0.3rem 0.5rem;
		border-radius: 4px;
		border: 1px solid #e2e8f0;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.btn-step {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.45rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
		margin-top: auto;
	}

	.btn-group-row {
		display: flex;
		gap: 0.4rem;
		margin-top: auto;
	}

	.btn-green { background: #2d7a4f; }
	.btn-red { background: #a63d40; }

	.inspector-box {
		background: #1e293b;
		color: #f1f5f9;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.ins-row {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.ins-lbl {
		font-size: 0.7rem;
		color: #94a3b8;
		font-weight: 700;
	}

	.ins-val {
		font-size: 0.78rem;
		color: #38bdf8;
	}

	.break-all {
		word-break: break-all;
	}

	.badge-status {
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		display: inline-block;
		width: fit-content;
	}

	.status-pass { background: #dcfce7; color: #166534; }
	.status-fail { background: #fee2e2; color: #991b1b; }
	.status-idle { background: #334155; color: #94a3b8; }

	/* TAB 2: CSRF */
	.csrf-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
		margin-bottom: 1rem;
	}

	@media (max-width: 700px) {
		.csrf-grid { grid-template-columns: 1fr; }
	}

	.input-text {
		width: 100%;
		padding: 0.5rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #f8f6f1;
		font-size: 0.85rem;
		box-sizing: border-box;
	}

	.csrf-actions {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.btn-tool {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-tool-bad { color: #a63d40; border-color: #fca5a5; }

	.result-banner {
		padding: 1rem;
		border-radius: 6px;
		border: 1px solid;
	}

	.banner-pass { background: #f0fdf4; border-color: #86efac; color: #166534; }
	.banner-fail { background: #fef2f2; border-color: #fca5a5; color: #991b1b; }

	.banner-title { font-size: 0.85rem; font-weight: 800; margin-bottom: 0.25rem; }
	.banner-p { font-size: 0.82rem; margin: 0; line-height: 1.45; }

	/* TAB 3: JWT EXPLOITS */
	.attack-selector {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.btn-sel {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-sel.active-sel {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.jwt-inspect-grid {
		display: grid;
		grid-template-columns: 1fr 1.5fr;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	@media (max-width: 700px) {
		.jwt-inspect-grid { grid-template-columns: 1fr; }
	}

	.jwt-card {
		background: #1e293b;
		border-radius: 6px;
		padding: 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.jwt-lbl { font-size: 0.68rem; font-weight: 800; color: #94a3b8; }
	.jwt-json { font-size: 0.75rem; color: #38bdf8; margin: 0; }

	.btn-run-exploit {
		background: #a63d40;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.6rem 1.25rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
		margin-bottom: 1.25rem;
	}

	.exploit-eval-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
	}

	.eval-title { font-size: 0.78rem; font-weight: 800; color: #1e3a5f; margin: 0 0 0.35rem; }
	.eval-details { font-size: 0.82rem; color: #2d3748; line-height: 1.45; margin: 0; }

	.lbl { font-size: 0.72rem; font-weight: 700; color: #718096; margin-bottom: 0.3rem; display: block; }
	.mono { font-family: monospace; }
</style>
