<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type HandshakeMode = 'one_way' | 'mtls';
	type AttackScenario = 'valid' | 'untrusted_ca' | 'expired_cert' | 'revoked_cert';

	let mode = $state<HandshakeMode>('mtls');
	let scenario = $state<AttackScenario>('valid');
	let currentStep = $state(0);
	let handshakeStatus = $state<'idle' | 'in_progress' | 'success' | 'failed'>('idle');
	let failureReason = $state('');

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	interface HandshakeMessage {
		step: number;
		from: 'client' | 'server';
		title: string;
		desc: string;
		isMtlsOnly?: boolean;
	}

	const HANDSHAKE_MESSAGES: HandshakeMessage[] = [
		{
			step: 1,
			from: 'client',
			title: 'ClientHello',
			desc: 'Client kirim supported cipher (TLS_AES_256_GCM_SHA384), TLS 1.3 version, dan Diffie-Hellman KeyShare (X25519).',
		},
		{
			step: 2,
			from: 'server',
			title: 'ServerHello + KeyShare',
			desc: 'Server pilih cipher suite dan selesaikan kalkulasi Diffie-Hellman shared master secret.',
		},
		{
			step: 3,
			from: 'server',
			title: 'CertificateRequest',
			desc: 'Server minta sertifikat X.509 dari Client beserta list Subject Name Root CA yang diizinkan.',
			isMtlsOnly: true,
		},
		{
			step: 4,
			from: 'server',
			title: 'Server Certificate + CertificateVerify',
			desc: 'Server kirim cert X.509 (CN=api.vault.internal) beserta digital signature untuk membuktikan kepemilikan private key.',
		},
		{
			step: 5,
			from: 'client',
			title: 'Client Certificate + CertificateVerify',
			desc: 'Client kirim cert X.509 (CN=service-billing-worker) & digital signature ECDSA dari private key-nya.',
			isMtlsOnly: true,
		},
		{
			step: 6,
			from: 'client',
			title: 'Finished + Encrypted Application Data',
			desc: 'Handshake sukses! Kanal terenkripsi mutual authentication Zero-Trust aktif sempurna.',
		},
	];

	let visibleSteps = $derived.by(() => {
		if (mode === 'one_way') {
			return HANDSHAKE_MESSAGES.filter((m) => !m.isMtlsOnly);
		}
		return HANDSHAKE_MESSAGES;
	});

	function runHandshake() {
		currentStep = 1;
		handshakeStatus = 'in_progress';
		failureReason = '';

		const total = visibleSteps.length;
		let i = 1;

		const interval = setInterval(() => {
			i++;
			if (mode === 'mtls') {
				// Check scenario failure triggers at step 5 (Client Certificate)
				if (i >= 5) {
					if (scenario === 'untrusted_ca') {
						clearInterval(interval);
						currentStep = 5;
						handshakeStatus = 'failed';
						failureReason = 'TLS Alert 48: UNKNOWN_CA. Sertifikat client diterbitkan oleh CA tidak terdaftar di server trust-store.';
						toast.error('Handshake Gagal: Untrusted Client CA!');
						return;
					}
					if (scenario === 'expired_cert') {
						clearInterval(interval);
						currentStep = 5;
						handshakeStatus = 'failed';
						failureReason = 'TLS Alert 45: CERTIFICATE_EXPIRED. Masa berlaku sertifikat client telah kadaluarsa (NotAfter: 2026-09-20).';
						toast.error('Handshake Gagal: Client Certificate Expired!');
						return;
					}
					if (scenario === 'revoked_cert') {
						clearInterval(interval);
						currentStep = 5;
						handshakeStatus = 'failed';
						failureReason = 'TLS Alert 44: CERTIFICATE_REVOKED. Serial number sertifikat terdaftar di CRL / OCSP Responder status REVOKED.';
						toast.error('Handshake Gagal: Certificate Revoked (Compromised)!');
						return;
					}
				}
			}

			if (i <= total) {
				currentStep = i;
			} else {
				clearInterval(interval);
				handshakeStatus = 'success';
				toast.success(mode === 'mtls' ? 'mTLS Zero-Trust Handshake Berhasil!' : 'One-Way TLS Handshake Berhasil!');
			}
		}, 600);
	}

	function resetHandshake() {
		currentStep = 0;
		handshakeStatus = 'idle';
		failureReason = '';
	}
</script>

<svelte:head>
	<title>Mutual TLS (mTLS) & Zero-Trust Simulator | NextWork</title>
</svelte:head>

<div class="mtls-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔐 ZERO-TRUST NETWORK ARCHITECTURE</div>
	</div>

	<header class="header">
		<div class="header-pre">CRYPTOGRAPHIC PROTOCOLS & IDENTITY VERIFICATION</div>
		<h1 class="page-title">Mutual TLS (mTLS) & Zero-Trust Handshake Simulator</h1>
		<p class="page-subtitle">
			Pelajari alur jabat tangan kriptografi <strong>TLS 1.3</strong> dua arah (mTLS), verifikasi rantai sertifikat <strong>X.509</strong> antar microservices, dan simulasi penolakan sertifikat <em>Untrusted CA</em> atau <em>Revoked</em>.
		</p>
	</header>

	<!-- Config & Scenario Selector Bar -->
	<div class="ctrl-bar">
		<div class="ctrl-grp">
			<span class="ctrl-label">Protokol Handshake:</span>
			<div class="pills">
				<button type="button" class="btn-pill" class:active={mode === 'mtls'} onclick={() => { mode = 'mtls'; resetHandshake(); }}>
					Mutual TLS 1.3 (mTLS Zero-Trust)
				</button>
				<button type="button" class="btn-pill" class:active={mode === 'one_way'} onclick={() => { mode = 'one_way'; resetHandshake(); }}>
					One-Way TLS 1.3 (Standard Web)
				</button>
			</div>
		</div>

		{#if mode === 'mtls'}
			<div class="ctrl-grp">
				<span class="ctrl-label">Uji Skenario Client:</span>
				<div class="pills">
					<button type="button" class="btn-pill" class:active={scenario === 'valid'} onclick={() => { scenario = 'valid'; resetHandshake(); }}>
						Valid Client Pod
					</button>
					<button type="button" class="btn-pill" class:active={scenario === 'untrusted_ca'} onclick={() => { scenario = 'untrusted_ca'; resetHandshake(); }}>
						Untrusted CA
					</button>
					<button type="button" class="btn-pill" class:active={scenario === 'expired_cert'} onclick={() => { scenario = 'expired_cert'; resetHandshake(); }}>
						Expired Cert
					</button>
					<button type="button" class="btn-pill" class:active={scenario === 'revoked_cert'} onclick={() => { scenario = 'revoked_cert'; resetHandshake(); }}>
						Revoked Cert
					</button>
				</div>
			</div>
		{/if}

		<div class="ctrl-actions">
			<button type="button" class="btn-run" onclick={runHandshake} disabled={handshakeStatus === 'in_progress'}>
				▶ Mulai Handshake
			</button>
			<button type="button" class="btn-reset" onclick={resetHandshake}>
				Reset
			</button>
		</div>
	</div>

	<!-- Main Handshake Flow Visualization -->
	<div class="main-grid">
		<!-- Left: Visual Swimlane Timeline -->
		<div class="flow-card">
			<div class="swimlane-head">
				<div class="lane-col client-col">
					<div class="lane-badge">CLIENT (Billing Pod)</div>
					<div class="lane-sub mono">10.244.1.84</div>
				</div>
				<div class="center-spacer">TLS 1.3 Packet Wire</div>
				<div class="lane-col server-col">
					<div class="lane-badge">SERVER (Vault Pod)</div>
					<div class="lane-sub mono">10.244.2.19</div>
				</div>
			</div>

			<div class="messages-flow">
				{#each visibleSteps as msg, idx}
					{@const isReached = currentStep >= idx + 1}
					{@const isCurrent = currentStep === idx + 1}
					<div
						class="msg-row"
						class:active={isCurrent}
						class:reached={isReached}
						class:from-client={msg.from === 'client'}
						class:from-server={msg.from === 'server'}
					>
						<div class="step-circle mono">{idx + 1}</div>
						<div class="msg-bubble">
							<div class="bubble-title">
								<strong>{msg.title}</strong>
								{#if msg.isMtlsOnly}
									<span class="mtls-tag">mTLS Only</span>
								{/if}
							</div>
							<p class="bubble-desc">{msg.desc}</p>
						</div>
					</div>
				{/each}
			</div>

			<!-- Status Outcome Banner -->
			{#if handshakeStatus === 'success'}
				<div class="status-banner banner-success">
					<div class="banner-title">🔒 HANDSHAKE ESTABLISHED (TLS_AES_256_GCM_SHA384)</div>
					<p class="banner-desc">
						Identitas kedua pihak terverifikasi secara kriptografis. Shared secret Diffie-Hellman aktif untuk enkripsi data payload simetris.
					</p>
				</div>
			{:else if handshakeStatus === 'failed'}
				<div class="status-banner banner-failed">
					<div class="banner-title">🛑 HANDSHAKE TERMINATED BY SERVER</div>
					<p class="banner-desc mono">{failureReason}</p>
				</div>
			{/if}
		</div>

		<!-- Right: X.509 Certificate Chain & Zero Trust Principles -->
		<div class="side-card">
			<h3 class="card-title">📜 X.509 Certificate Chain</h3>

			<div class="cert-chain">
				<div class="cert-node root">
					<div class="cert-head">
						<span class="cert-type">ROOT CA</span>
						<span class="cert-cn mono">Internal Enterprise Root CA</span>
					</div>
					<div class="cert-meta mono">Validity: 2024-2034 | Self-Signed</div>
				</div>

				<div class="chain-wire">↓ signed by</div>

				<div class="cert-node intermediate">
					<div class="cert-head">
						<span class="cert-type">INTERMEDIATE CA</span>
						<span class="cert-cn mono">Kubernetes Cluster Issuing CA</span>
					</div>
					<div class="cert-meta mono">PathLen: 0 | KeyUsage: CertSign, CRLSign</div>
				</div>

				<div class="chain-wire">↓ signed by</div>

				<div class="cert-node leaf" class:danger={scenario !== 'valid' && mode === 'mtls'}>
					<div class="cert-head">
						<span class="cert-type">LEAF CERTIFICATE</span>
						<span class="cert-cn mono">CN=service-billing-worker</span>
					</div>
					<div class="cert-meta mono">
						SAN: DNS:billing.svc.cluster.local<br />
						Status: {scenario === 'valid' || mode === 'one_way' ? 'VALID' : scenario.toUpperCase()}
					</div>
				</div>
			</div>

			<!-- Zero-Trust Architecture Rules -->
			<div class="rules-box">
				<h4>🛡️ Prinsip Zero-Trust Security</h4>
				<ul class="rules-list">
					<li><strong>Never Trust, Always Verify:</strong> IP address pod internal dalam VPC tidak dianggap aman secara default.</li>
					<li><strong>Cryptographic Proof of Identity:</strong> Tiap panggilan API antar pod wajib menyertakan sertifikat x509 yang valid.</li>
					<li><strong>Short-Lived Certs (Spiffe / Vault):</strong> Masa berlaku sertifikat leaf dianjurkan singkat (12-24 jam) dengan rotasi otomatis.</li>
				</ul>
			</div>
		</div>
	</div>
</div>

<style>
	.mtls-page {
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
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem 1.25rem;
		display: flex;
		flex-wrap: wrap;
		gap: 1.25rem;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 1.5rem;
	}

	.ctrl-grp {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.ctrl-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.pills {
		display: flex;
		gap: 0.35rem;
	}

	.btn-pill {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.35rem 0.65rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.ctrl-actions {
		display: flex;
		gap: 0.5rem;
	}

	.btn-run {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 1rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-run:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	.btn-reset {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #4a5568;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.82rem;
		font-weight: 600;
		cursor: pointer;
	}

	.main-grid {
		display: grid;
		grid-template-columns: 1fr 420px;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.flow-card, .side-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.swimlane-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-bottom: 0.85rem;
		border-bottom: 2px dashed #ded8cc;
		margin-bottom: 1.25rem;
	}

	.lane-col {
		width: 170px;
		text-align: center;
	}

	.lane-badge {
		font-size: 0.78rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
		margin-bottom: 0.25rem;
	}

	.lane-sub {
		font-size: 0.72rem;
		color: #718096;
	}

	.center-spacer {
		font-size: 0.72rem;
		font-weight: 700;
		color: #a0aec0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.messages-flow {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		margin-bottom: 1.5rem;
	}

	.msg-row {
		display: flex;
		align-items: flex-start;
		gap: 0.75rem;
		opacity: 0.35;
		transition: opacity 0.2s ease, transform 0.2s ease;
	}

	.msg-row.reached {
		opacity: 1;
	}

	.msg-row.active {
		transform: scale(1.02);
	}

	.step-circle {
		width: 26px;
		height: 26px;
		border-radius: 50%;
		background: #ded8cc;
		color: #1e3a5f;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.75rem;
		font-weight: 700;
		flex-shrink: 0;
	}

	.msg-row.reached .step-circle {
		background: #1e3a5f;
		color: #ffffff;
	}

	.msg-bubble {
		flex: 1;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
	}

	.msg-row.active .msg-bubble {
		border-color: #1e3a5f;
		background: #ffffff;
	}

	.bubble-title {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.82rem;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.mtls-tag {
		font-size: 0.65rem;
		font-weight: 800;
		background: #e6f4ea;
		color: #2d7a4f;
		border: 1px solid #a3d9b5;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
	}

	.bubble-desc {
		font-size: 0.75rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0;
	}

	.status-banner {
		padding: 0.85rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
	}

	.banner-success {
		background: #e6f4ea;
		border-color: #a3d9b5;
	}

	.banner-success .banner-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #2d7a4f;
		margin-bottom: 0.25rem;
	}

	.banner-failed {
		background: #fee2e2;
		border-color: #fca5a5;
	}

	.banner-failed .banner-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #a63d40;
		margin-bottom: 0.25rem;
	}

	.banner-desc {
		font-size: 0.75rem;
		color: #4a5568;
		margin: 0;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.cert-chain {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
	}

	.cert-node {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
	}

	.cert-node.danger {
		border-color: #fca5a5;
		background: #fff5f5;
	}

	.cert-head {
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
		margin-bottom: 0.25rem;
	}

	.cert-type {
		font-size: 0.65rem;
		font-weight: 800;
		color: #b8860b;
		letter-spacing: 0.5px;
	}

	.cert-cn {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.cert-meta {
		font-size: 0.7rem;
		color: #718096;
		line-height: 1.35;
	}

	.chain-wire {
		font-size: 0.7rem;
		font-weight: 700;
		color: #a0aec0;
		text-align: center;
	}

	.rules-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.rules-box h4 {
		margin: 0 0 0.5rem;
		font-size: 0.82rem;
		color: #1e3a5f;
	}

	.rules-list {
		margin: 0;
		padding-left: 1.1rem;
		font-size: 0.75rem;
		color: #4a5568;
		line-height: 1.5;
	}

	.mono { font-family: monospace; }
</style>
