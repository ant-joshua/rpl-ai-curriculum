<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let configType = $state<'dockerfile' | 'terraform' | 'kubernetes' | 'aws_iam'>('dockerfile');
	let code = $state(getPreset('dockerfile'));
	let useAi = $state(false);
	let isScanning = $state(false);
	let result = $state<any>(null);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	function getPreset(type: string): string {
		if (type === 'dockerfile') {
			return `# Insecure Production Dockerfile Example
FROM node:latest

ENV PORT=8080
ENV AWS_SECRET_KEY=AKIAIOSFODNN7EXAMPLE

WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .

# Danger: piping remote script into bash without checksum
RUN curl -sSL https://get.example.com/agent.sh | sh

EXPOSE 8080
CMD ["npm", "start"]`;
		} else if (type === 'terraform') {
			return `# Insecure Terraform AWS Security Group & S3 Bucket
resource "aws_security_group" "web_sg" {
  name        = "allow_all"
  description = "Open security group"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Vulnerable: open SSH to the world
  }
}

resource "aws_s3_bucket" "data_lake" {
  bucket = "company-sensitive-data"
  acl    = "public-read" # Vulnerable: public read
}`;
		} else if (type === 'kubernetes') {
			return `# Insecure Kubernetes Deployment Manifest
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing-service
spec:
  replicas: 2
  template:
    spec:
      hostNetwork: true
      containers:
        - name: app
          image: myorg/billing:v1.0
          securityContext:
            privileged: true # Vulnerable: privileged container
          ports:
            - containerPort: 3000`;
		} else {
			return `{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": "*",
      "Resource": "*"
    }
  ]
}`;
		}
	}

	function switchType(type: 'dockerfile' | 'terraform' | 'kubernetes' | 'aws_iam') {
		configType = type;
		code = getPreset(type);
		result = null;
	}

	async function runAudit() {
		if (!code.trim()) {
			toast.error('Masukkan konfigurasi kode terlebih dahulu.');
			return;
		}

		isScanning = true;
		try {
			const res = await fetch('/api/tools/security-auditor', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					configType,
					content: code,
					useAiAnalysis: useAi,
				}),
			});

			const json = (await res.json()) as any;
			if (json.success && json.data) {
				result = json.data;
				toast.success(
					`Audit selesai: Ditemukan ${json.data.findingsCount} isu keamanan. Skor: ${json.data.score}/100.`
				);
			} else {
				toast.error(json.error || 'Gagal menjalankan audit keamanan.');
			}
		} catch (err) {
			toast.error('Gagal terhubung ke scanner keamanan.');
		} finally {
			isScanning = false;
		}
	}

	function copyToClipboard(text: string) {
		navigator.clipboard.writeText(text);
		toast.success('Disalin ke clipboard!');
	}
</script>

<svelte:head>
	<title>Cloud & IaC Security Auditor | NextWork</title>
</svelte:head>

<div class="auditor-page">
	<div class="nav-bar">
		<a href="/projects" class="btn-back">← Kembali ke Proyek</a>
		<div class="brand-tag">🛡️ NEXTWORK CLOUD SEC-OPS AUDITOR</div>
	</div>

	<header class="header">
		<h1 class="page-title">Cloud & IaC Security Auditor</h1>
		<p class="page-subtitle">
			Deteksi celah keamanan, konfigurasi berbahaya (misconfiguration), dan hak akses berlebih pada Dockerfile, Terraform, Kubernetes, dan IAM Policy secara instan.
		</p>
	</header>

	<!-- Type Selector Tabs -->
	<div class="tabs-bar">
		<button
			class="type-tab"
			class:active={configType === 'dockerfile'}
			onclick={() => switchType('dockerfile')}
		>
			🐳 Dockerfile
		</button>
		<button
			class="type-tab"
			class:active={configType === 'terraform'}
			onclick={() => switchType('terraform')}
		>
			🌍 Terraform HCL
		</button>
		<button
			class="type-tab"
			class:active={configType === 'kubernetes'}
			onclick={() => switchType('kubernetes')}
		>
			☸️ Kubernetes YAML
		</button>
		<button
			class="type-tab"
			class:active={configType === 'aws_iam'}
			onclick={() => switchType('aws_iam')}
		>
			🔐 AWS IAM Policy
		</button>
	</div>

	<div class="main-layout">
		<!-- Code Input Pane -->
		<div class="code-pane">
			<div class="pane-header">
				<span class="pane-title">Configuration Source</span>
				<div class="pane-actions">
					<label class="toggle-label">
						<input type="checkbox" bind:checked={useAi} />
						<span class="toggle-text">Deep AI Hardening</span>
					</label>
				</div>
			</div>
			<label for="code-input" class="sr-only">Configuration Code</label>
			<textarea
				id="code-input"
				bind:value={code}
				rows="16"
				class="code-textarea"
				spellcheck="false"
			></textarea>
			<div class="pane-footer">
				<button
					type="button"
					class="btn-scan"
					disabled={isScanning}
					onclick={runAudit}
				>
					{isScanning ? '🔍 Menganalisis Celah Keamanan...' : '⚡ Audit Keamanan Sekarang'}
				</button>
			</div>
		</div>

		<!-- Audit Results Pane -->
		<div class="results-pane">
			{#if !result}
				<div class="placeholder-box">
					<div class="placeholder-icon">🛡️</div>
					<h3>Siap Memindai Konfigurasi</h3>
					<p>Klik tombol <strong>"Audit Keamanan Sekarang"</strong> untuk memeriksa kepatuhan standar keamanan cloud (CIS Benchmarks, Least Privilege, Zero Trust).</p>
				</div>
			{:else}
				<div class="audit-summary-card" in:fade={{ duration: 150 }}>
					<div class="score-container">
						<div
							class="score-ring"
							class:safe={result.score >= 80}
							class:warn={result.score >= 50 && result.score < 80}
							class:danger={result.score < 50}
						>
							<span class="score-val">{result.score}</span>
							<span class="score-unit">/100</span>
						</div>
						<div class="score-meta">
							<div class="score-verdict">
								{#if result.score >= 80}
									<span class="text-green">Lolos Standar Keamanan</span>
								{:else if result.score >= 50}
									<span class="text-yellow">Peringatan: Perlu Penguatan</span>
								{:else}
									<span class="text-red">Bahaya: Celah Kritis Terbuka</span>
								{/if}
							</div>
							<div class="findings-stat">
								Total Temuan: <strong>{result.findingsCount}</strong> risiko teridentifikasi
							</div>
						</div>
					</div>

					{#if result.aiRecommendations}
						<div class="ai-threat-box">
							<div class="threat-title">🚨 AI Executive Threat Assessment</div>
							<p class="threat-text">{result.aiRecommendations}</p>
						</div>
					{/if}

					<!-- Findings List -->
					<div class="findings-container">
						<h3 class="findings-heading">Rincian Temuan & Solusi Remediasi</h3>
						{#if result.findings.length === 0}
							<div class="no-findings">
								✅ Tidak ditemukan celah keamanan umum pada konfigurasi ini.
							</div>
						{:else}
							<div class="findings-list">
								{#each result.findings as finding}
									<div class="finding-card severity-{finding.severity.toLowerCase()}">
										<div class="finding-top">
											<span class="badge-sev sev-{finding.severity.toLowerCase()}">
												{finding.severity}
											</span>
											<span class="rule-id">{finding.ruleId}</span>
											{#if finding.line}
												<span class="line-ref">Baris {finding.line}</span>
											{/if}
										</div>
										<h4 class="finding-title">{finding.title}</h4>
										<p class="finding-desc">{finding.description}</p>
										{#if finding.snippet}
											<pre class="snippet-pre"><code>{finding.snippet}</code></pre>
										{/if}
										<div class="remediation-box">
											<strong>Solusi:</strong> {finding.remediation}
										</div>
									</div>
								{/each}
							</div>
						{/if}
					</div>

					<!-- Hardened Code Box -->
					{#if result.hardenedCode}
						<div class="hardened-code-section">
							<div class="hardened-header">
								<span>🛡️ Hardened Production Code</span>
								<button
									type="button"
									class="btn-copy-code"
									onclick={() => copyToClipboard(result.hardenedCode)}
								>
									Salin Kode Aman
								</button>
							</div>
							<pre class="hardened-pre"><code>{result.hardenedCode}</code></pre>
						</div>
					{/if}
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.auditor-page {
		max-width: 1200px;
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
		margin-bottom: 2rem;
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
		margin-bottom: 1.5rem;
		border-bottom: 2px solid #ded8cc;
		padding-bottom: 0.5rem;
	}

	.type-tab {
		background: none;
		border: 1px solid transparent;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		font-weight: 600;
		color: #4a5568;
		cursor: pointer;
		transition: all 0.15s;
	}

	.type-tab:hover {
		background: #f8f6f1;
		color: #1a202c;
	}

	.type-tab.active {
		background: #1e3a5f;
		color: #ffffff;
	}

	.main-layout {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
		align-items: start;
	}

	@media (max-width: 900px) {
		.main-layout {
			grid-template-columns: 1fr;
		}
	}

	.code-pane, .results-pane {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.pane-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.pane-title {
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.toggle-label {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.8rem;
		color: #4a5568;
		cursor: pointer;
	}

	.code-textarea {
		width: 100%;
		box-sizing: border-box;
		background: #0f172a;
		color: #f8fafc;
		border: 1px solid #1e293b;
		border-radius: 6px;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		line-height: 1.45;
		padding: 1rem;
		resize: vertical;
	}

	.pane-footer {
		margin-top: 1rem;
		display: flex;
		justify-content: flex-end;
	}

	.btn-scan {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.88rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-scan:hover:not(:disabled) {
		background: #142841;
	}

	.placeholder-box {
		padding: 4rem 1.5rem;
		text-align: center;
		color: #718096;
	}

	.placeholder-icon {
		font-size: 2.5rem;
		margin-bottom: 0.75rem;
	}

	.placeholder-box h3 {
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.placeholder-box p {
		font-size: 0.85rem;
		line-height: 1.5;
		margin: 0 auto;
		max-width: 380px;
	}

	.score-container {
		display: flex;
		align-items: center;
		gap: 1.25rem;
		padding-bottom: 1.25rem;
		border-bottom: 1px solid #f1eee7;
		margin-bottom: 1.25rem;
	}

	.score-ring {
		border: 3px solid #ded8cc;
		border-radius: 8px;
		padding: 0.5rem 1rem;
		text-align: center;
	}

	.score-ring.safe { border-color: #2d7a4f; background: #f0fdf4; }
	.score-ring.warn { border-color: #b8860b; background: #fefce8; }
	.score-ring.danger { border-color: #a63d40; background: #fef2f2; }

	.score-val {
		font-size: 1.8rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.score-ring.safe .score-val { color: #2d7a4f; }
	.score-ring.warn .score-val { color: #b8860b; }
	.score-ring.danger .score-val { color: #a63d40; }

	.score-unit {
		font-size: 0.8rem;
		color: #718096;
	}

	.score-verdict {
		font-size: 1.05rem;
		font-weight: 700;
	}

	.text-green { color: #2d7a4f; }
	.text-yellow { color: #b8860b; }
	.text-red { color: #a63d40; }

	.findings-stat {
		font-size: 0.82rem;
		color: #4a5568;
		margin-top: 0.2rem;
	}

	.ai-threat-box {
		background: #fff8f8;
		border-left: 4px solid #a63d40;
		padding: 0.85rem 1rem;
		border-radius: 4px;
		margin-bottom: 1.25rem;
	}

	.threat-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #a63d40;
		text-transform: uppercase;
		margin-bottom: 0.35rem;
	}

	.threat-text {
		font-size: 0.85rem;
		color: #2d3748;
		margin: 0;
		line-height: 1.45;
	}

	.findings-heading {
		font-size: 0.92rem;
		color: #1e3a5f;
		margin: 0 0 0.85rem;
	}

	.findings-list {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.finding-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		background: #faf9f6;
	}

	.finding-top {
		display: flex;
		gap: 0.5rem;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.badge-sev {
		font-size: 0.68rem;
		font-weight: 700;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.sev-critical { background: #fee2e2; color: #991b1b; }
	.sev-high { background: #ffedd5; color: #9a3412; }
	.sev-medium { background: #fef9c3; color: #854d0e; }
	.sev-low { background: #e0f2fe; color: #075985; }

	.rule-id {
		font-size: 0.72rem;
		font-family: monospace;
		font-weight: 600;
		color: #64748b;
	}

	.line-ref {
		font-size: 0.72rem;
		color: #94a3b8;
	}

	.finding-title {
		font-size: 0.88rem;
		color: #1a202c;
		margin: 0 0 0.35rem;
		font-weight: 700;
	}

	.finding-desc {
		font-size: 0.8rem;
		color: #4a5568;
		margin: 0 0 0.5rem;
		line-height: 1.4;
	}

	.snippet-pre {
		background: #0f172a;
		color: #f87171;
		font-size: 0.75rem;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		overflow-x: auto;
		margin: 0 0 0.5rem;
	}

	.remediation-box {
		font-size: 0.78rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.5rem 0.75rem;
		border-radius: 4px;
		color: #1e3a5f;
	}

	.hardened-code-section {
		margin-top: 1.5rem;
		border-top: 1px solid #f1eee7;
		padding-top: 1.25rem;
	}

	.hardened-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
		font-size: 0.82rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.btn-copy-code {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
		font-size: 0.75rem;
		font-weight: 600;
		cursor: pointer;
	}

	.hardened-pre {
		background: #0f172a;
		color: #a7f3d0;
		padding: 0.85rem;
		border-radius: 6px;
		font-size: 0.78rem;
		line-height: 1.4;
		overflow-x: auto;
	}

	.no-findings {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 1rem;
		border-radius: 6px;
		color: #166534;
		font-size: 0.85rem;
	}

	.sr-only {
		position: absolute;
		width: 1px;
		height: 1px;
		padding: 0;
		margin: -1px;
		overflow: hidden;
		clip: rect(0, 0, 0, 0);
		white-space: nowrap;
		border-width: 0;
	}
</style>
