<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let activeTab = $state<'linter' | 'devcontainer'>('linter');

	// Linter State
	let shellScriptInput = $state(`#!/bin/bash
# Script backup deploy produksi
TARGET_DIR=$1
TEMP_FILE=/tmp/build.tar.gz

cd $TARGET_DIR
rm -rf $TARGET_DIR/*

for file in $(ls *.log); do
  echo Processing $file
  eval "cat $file | gzip > $TEMP_FILE"
done

echo "Backup selesai!"`);

	interface LintIssue {
		line: number;
		severity: 'CRITICAL' | 'WARNING' | 'INFO';
		rule: string;
		message: string;
		suggestion: string;
	}

	let lintIssues = $state<LintIssue[]>([]);
	let hardenedScript = $state('');

	function runLinter() {
		const lines = shellScriptInput.split('\n');
		const issues: LintIssue[] = [];
		const isBash = lines[0]?.includes('bash');
		const isSh = lines[0]?.includes('/sh');

		// Check strict mode
		const hasStrict = lines.some((l) => l.includes('set -e') || l.includes('set -euo pipefail'));
		if (!hasStrict) {
			issues.push({
				line: 1,
				severity: 'WARNING',
				rule: 'MISSING_STRICT_MODE',
				message: 'Script tidak mengaktifkan "set -euo pipefail". Script akan terus lanjut meskipun ada command yang gagal (silent failure).',
				suggestion: 'Tambahkan "set -euo pipefail" di baris setelah shebang.',
			});
		}

		lines.forEach((line, idx) => {
			const lineNum = idx + 1;
			const trimmed = line.trim();
			if (trimmed.startsWith('#') || !trimmed) return;

			// Check eval
			if (/\beval\s+/.test(trimmed)) {
				issues.push({
					line: lineNum,
					severity: 'CRITICAL',
					rule: 'DANGEROUS_EVAL',
					message: 'Penggunaan "eval" dengan variabel membuka celah Command Injection parah.',
					suggestion: 'Hindari eval; jalankan perintah langsung atau gunakan array argumen.',
				});
			}

			// Check rm -rf with unquoted or unsafe var
			if (/rm\s+-(r|rf|fr)\s+.*\$[A-Za-z0-9_]/.test(trimmed) && !trimmed.includes(':-') && !trimmed.includes('?')) {
				issues.push({
					line: lineNum,
					severity: 'CRITICAL',
					rule: 'UNCHECKED_RM_VARIABLE',
					message: 'Menghapus folder menggunakan variabel "rm -rf $VAR/*" tanpa fallback dapat menghapus root "/" jika variabel kosong.',
					suggestion: 'Gunakan parameter expansion aman: rm -rf "${TARGET_DIR:?Target dir not set}"/*',
				});
			}

			// Check naked cd
			if (/^\s*cd\s+/.test(trimmed) && !trimmed.includes('||') && !trimmed.includes('&&')) {
				issues.push({
					line: lineNum,
					severity: 'CRITICAL',
					rule: 'UNCHECKED_CD',
					message: 'Perintah "cd" tanpa error guard "|| exit 1". Jika direktori tujuan tidak ada, perintah selanjutnya akan berjalan di direktori yang salah.',
					suggestion: 'Tambahkan fallback: cd "$DIR" || { echo "Dir not found"; exit 1; }',
				});
			}

			// Check parsing ls output
			if (/\$\(\s*ls\b/.test(trimmed) || /`\s*ls\b/.test(trimmed)) {
				issues.push({
					line: lineNum,
					severity: 'WARNING',
					rule: 'DONT_PARSE_LS',
					message: 'Melakukan loop parsing dari output "ls" akan rusak jika nama file mengandung spasi atau karakter newline.',
					suggestion: 'Gunakan globbing langsung: for file in *.log; do ... done',
				});
			}

			// Check unquoted variable expansions in commands
			const unquotedMatches = trimmed.match(/(?<!["'])\$[A-Za-z0-9_]+(?!["'])/g);
			if (unquotedMatches && !trimmed.startsWith('for ') && !trimmed.includes('=')) {
				issues.push({
					line: lineNum,
					severity: 'WARNING',
					rule: 'UNQUOTED_EXPANSION',
					message: `Variabel tidak dibungkus tanda kutip ("$VAR"). Rentan terhadap word splitting dan path globbing.`,
					suggestion: 'Bungkus variabel dengan tanda petik ganda: "${VAR}"',
				});
			}

			// Non-POSIX in /bin/sh
			if (isSh && /\[\[/.test(trimmed)) {
				issues.push({
					line: lineNum,
					severity: 'WARNING',
					rule: 'NON_POSIX_TEST',
					message: 'Klausa "[[ ... ]]" adalah fitur bash-spesifik dan akan error di /bin/sh (dash/busybox).',
					suggestion: 'Gunakan sintaks standar POSIX "[ ... ]" atau ubah shebang ke #!/bin/bash.',
				});
			}
		});

		lintIssues = issues;

		// Generate hardened version
		let fixed = shellScriptInput;
		if (!hasStrict) {
			fixed = fixed.replace(/^(#!.*\n)/, '$1set -euo pipefail\n\n');
		}
		fixed = fixed.replace(/cd\s+\$([A-Za-z0-9_]+)/g, 'cd "$$$1" || { echo "Failed to change directory"; exit 1; }');
		fixed = fixed.replace(/rm\s+-rf\s+\$([A-Za-z0-9_]+)\/\*/g, 'rm -rf "$${$1:?Required}/"*');
		fixed = fixed.replace(/\$\(\s*ls\s+([^)]+)\)/g, '$1');
		hardenedScript = fixed;
	}

	// Devcontainer State
	let selectedStack = $state<'sveltekit' | 'golang' | 'python' | 'rust'>('sveltekit');
	let includeDocker = $state(true);
	let includeGh = $state(true);
	let includeStarship = $state(true);

	const STACK_CONFIGS = {
		sveltekit: {
			name: 'SvelteKit + Cloudflare Workers & D1',
			image: 'mcr.microsoft.com/devcontainers/typescript-node:1-22-bookworm',
			extensions: ['svelte.svelte-vscode', 'dbaeumer.vscode-eslint', 'esbenp.prettier-vscode', 'bradlc.vscode-tailwindcss'],
			postCreate: 'npm install && npx svelte-kit sync',
			dockerfileExtra: 'RUN npm install -g wrangler@latest typescript',
		},
		golang: {
			name: 'Go 1.23 + Chi + sqlx + Air Reload',
			image: 'mcr.microsoft.com/devcontainers/go:1-1.23-bookworm',
			extensions: ['golang.go', 'tamasfe.even-better-toml'],
			postCreate: 'go mod download && go install github.com/air-verse/air@latest',
			dockerfileExtra: 'RUN go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest',
		},
		python: {
			name: 'Python 3.12 + FastAPI + uv + Ruff',
			image: 'mcr.microsoft.com/devcontainers/python:1-3.12-bookworm',
			extensions: ['ms-python.python', 'charliermarsh.ruff', 'tamasfe.even-better-toml'],
			postCreate: 'pip install uv && uv pip install -r requirements.txt',
			dockerfileExtra: 'RUN curl -LsSf https://astral.sh/uv/install.sh | sh',
		},
		rust: {
			name: 'Rust 1.80 + Axum + Cargo Watch',
			image: 'mcr.microsoft.com/devcontainers/rust:1-1-bookworm',
			extensions: ['rust-lang.rust-analyzer', 'tamasfe.even-better-toml', 'serayuzgur.crates'],
			postCreate: 'cargo install cargo-watch',
			dockerfileExtra: 'RUN apt-get update && apt-get install -y pkg-config libssl-dev',
		},
	};

	let generatedDevcontainerJson = $derived.by(() => {
		const s = STACK_CONFIGS[selectedStack];
		const features: Record<string, any> = {};
		if (includeDocker) features['ghcr.io/devcontainers/features/docker-in-docker:2'] = {};
		if (includeGh) features['ghcr.io/devcontainers/features/github-cli:1'] = {};

		const config = {
			name: s.name,
			build: { dockerfile: 'Dockerfile' },
			features,
			customizations: {
				vscode: {
					extensions: s.extensions,
				},
			},
			postCreateCommand: s.postCreate,
			remoteUser: 'vscode',
		};
		return JSON.stringify(config, null, 2);
	});

	let generatedDockerfile = $derived.by(() => {
		const s = STACK_CONFIGS[selectedStack];
		return `FROM ${s.image}

# Dependencies & Tooling
${s.dockerfileExtra}

# Environment
ENV SHELL=/bin/bash
USER vscode
WORKDIR /workspace
`;
	});

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}

	$effect(() => {
		runLinter();
	});
</script>

<svelte:head>
	<title>Shell Script Linter & Devcontainer Scaffolder | NextWork Tools</title>
</svelte:head>

<div class="shell-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🐚 DEV ENVIRONMENT & SHELL OPS</div>
	</div>

	<header class="header">
		<div class="header-pre">DEVELOPER TOOLKIT & LINTER</div>
		<h1 class="page-title">Shell Validator & Devcontainer Generator</h1>
		<p class="page-subtitle">
			Audit keamanan skrip bash (unquoted variable, eval injection, unsafe rm), serta scaffolding konfigurasi <code>.devcontainer</code> standar tim cloud modern.
		</p>
	</header>

	<!-- Nav Tabs -->
	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'linter'}
			onclick={() => (activeTab = 'linter')}
		>
			🔍 1. Bash / POSIX Security Linter
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'devcontainer'}
			onclick={() => (activeTab = 'devcontainer')}
		>
			📦 2. Production Devcontainer Scaffolder
		</button>
	</div>

	<!-- TAB 1: SHELL LINTER -->
	{#if activeTab === 'linter'}
		<div class="linter-grid">
			<!-- Editor Column -->
			<div class="card editor-col">
				<div class="card-head">
					<label for="shell-code" class="card-title">Input Skrip Shell:</label>
					<button type="button" class="btn-action" onclick={runLinter}>
						⚡ Analisis Ulang
					</button>
				</div>
				<textarea
					id="shell-code"
					bind:value={shellScriptInput}
					class="code-editor mono"
					rows="14"
					spellcheck="false"
				></textarea>

				{#if hardenedScript}
					<div class="hardened-section">
						<div class="card-head">
							<span class="card-title text-success">🛡️ Rekomendasi Hardened Script (Auto-Patched):</span>
							<button
								type="button"
								class="btn-copy-sm"
								onclick={() => copyText(hardenedScript, 'Hardened Shell Script')}
							>
								📋 Salin Script Aman
							</button>
						</div>
						<pre class="hardened-pre mono"><code>{hardenedScript}</code></pre>
					</div>
				{/if}
			</div>

			<!-- Issues Column -->
			<div class="card issues-col">
				<div class="card-head">
					<span class="card-title">Temuan Keamanan ({lintIssues.length})</span>
					{#if lintIssues.length === 0}
						<span class="badge-safe">SEMUA BERSIH</span>
					{:else}
						<span class="badge-warn">PERLU PERBAIKAN</span>
					{/if}
				</div>

				{#if lintIssues.length === 0}
					<div class="empty-state">
						<div class="empty-icon">✅</div>
						<div class="empty-text">Skrip shell Anda memenuhi standar keamanan (strict mode, quoted vars, and safe commands).</div>
					</div>
				{:else}
					<div class="issues-list">
						{#each lintIssues as issue}
							<div class="issue-card sev-{issue.severity}">
								<div class="issue-top">
									<span class="sev-tag tag-{issue.severity}">{issue.severity}</span>
									<span class="issue-line mono">Baris #{issue.line}</span>
									<span class="issue-rule mono text-muted">[{issue.rule}]</span>
								</div>
								<p class="issue-msg">{issue.message}</p>
								<div class="issue-sugg">
									<strong>Solusi:</strong> {issue.suggestion}
								</div>
							</div>
						{/each}
					</div>
				{/if}
			</div>
		</div>
	{/if}

	<!-- TAB 2: DEVCONTAINER SCAFFOLDER -->
	{#if activeTab === 'devcontainer'}
		<div class="devcontainer-stage">
			<!-- Controls Card -->
			<div class="card">
				<h2 class="card-title">Pilih Stack & Fitur Kontainer</h2>
				<div class="scaffold-controls">
					<div class="stack-selector">
						<label class="field-label">Tech Stack Template:</label>
						<div class="stack-buttons">
							{#each Object.entries(STACK_CONFIGS) as [k, cfg]}
								<button
									type="button"
									class="btn-stack"
									class:selected={selectedStack === k}
									onclick={() => (selectedStack = k as any)}
								>
									{cfg.name}
								</button>
							{/each}
						</div>
					</div>

					<div class="features-selector">
						<label class="field-label">Included Dev Features:</label>
						<div class="checkbox-group">
							<label class="check-item">
								<input type="checkbox" bind:checked={includeDocker} />
								<span>Docker-in-Docker (Build image dalam devcontainer)</span>
							</label>
							<label class="check-item">
								<input type="checkbox" bind:checked={includeGh} />
								<span>GitHub CLI (Autentikasi gh & PR review)</span>
							</label>
						</div>
					</div>
				</div>
			</div>

			<!-- Output Grid -->
			<div class="output-grid">
				<div class="card">
					<div class="card-head">
						<span class="card-title mono">.devcontainer/devcontainer.json</span>
						<button
							type="button"
							class="btn-copy-sm"
							onclick={() => copyText(generatedDevcontainerJson, 'devcontainer.json')}
						>
							📋 Salin
						</button>
					</div>
					<pre class="file-pre mono"><code>{generatedDevcontainerJson}</code></pre>
				</div>

				<div class="card">
					<div class="card-head">
						<span class="card-title mono">.devcontainer/Dockerfile</span>
						<button
							type="button"
							class="btn-copy-sm"
							onclick={() => copyText(generatedDockerfile, 'Dockerfile')}
						>
							📋 Salin
						</button>
					</div>
					<pre class="file-pre mono"><code>{generatedDockerfile}</code></pre>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.shell-page {
		max-width: 1100px;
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

	/* Tabs */
	.tabs-nav {
		display: flex;
		gap: 0.5rem;
		border-bottom: 2px solid #ded8cc;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		background: none;
		border: none;
		border-bottom: 3px solid transparent;
		padding: 0.65rem 1.25rem;
		font-size: 0.88rem;
		font-weight: 700;
		color: #718096;
		cursor: pointer;
		margin-bottom: -2px;
	}

	.tab-btn.active {
		color: #1e3a5f;
		border-bottom-color: #1e3a5f;
	}

	/* Card */
	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.85rem;
	}

	.card-title {
		font-size: 0.92rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.text-success { color: #2d7a4f; }

	.btn-action {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.4rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-copy-sm {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	/* Linter Grid */
	.linter-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.linter-grid {
			grid-template-columns: 1fr;
		}
	}

	.code-editor {
		width: 100%;
		box-sizing: border-box;
		background: #0f172a;
		color: #f8fafc;
		border: 1px solid #334155;
		border-radius: 6px;
		padding: 1rem;
		font-size: 0.85rem;
		line-height: 1.5;
		resize: vertical;
	}

	.hardened-section {
		margin-top: 1.25rem;
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.hardened-pre {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		border-radius: 6px;
		padding: 1rem;
		margin: 0;
		font-size: 0.82rem;
		color: #166534;
		line-height: 1.45;
		overflow-x: auto;
	}

	/* Issues */
	.badge-safe {
		font-size: 0.72rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #dcfce7;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
	}

	.badge-warn {
		font-size: 0.72rem;
		font-weight: 800;
		color: #991b1b;
		background: #fee2e2;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
	}

	.empty-state {
		text-align: center;
		padding: 3rem 1.5rem;
		color: #718096;
	}

	.empty-icon {
		font-size: 2rem;
		margin-bottom: 0.5rem;
	}

	.empty-text {
		font-size: 0.88rem;
		line-height: 1.5;
	}

	.issues-list {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.issue-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.issue-card.sev-CRITICAL {
		border-left: 4px solid #a63d40;
		background: #fff5f5;
	}

	.issue-card.sev-WARNING {
		border-left: 4px solid #b8860b;
		background: #fffdf5;
	}

	.issue-card.sev-INFO {
		border-left: 4px solid #1e3a5f;
		background: #f8f6f1;
	}

	.issue-top {
		display: flex;
		align-items: baseline;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}

	.sev-tag {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.tag-CRITICAL { background: #fee2e2; color: #991b1b; }
	.tag-WARNING { background: #fef3c7; color: #92400e; }
	.tag-INFO { background: #dbeafe; color: #1e40af; }

	.issue-line {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.issue-rule {
		font-size: 0.72rem;
	}

	.issue-msg {
		font-size: 0.82rem;
		color: #2d3748;
		margin: 0 0 0.4rem;
		line-height: 1.4;
	}

	.issue-sugg {
		font-size: 0.78rem;
		color: #4a5568;
		background: rgba(255, 255, 255, 0.6);
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
	}

	/* Devcontainer Controls */
	.scaffold-controls {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.field-label {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.4rem;
	}

	.stack-buttons {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.btn-stack {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-stack.selected {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
	}

	.checkbox-group {
		display: flex;
		gap: 1.5rem;
		flex-wrap: wrap;
	}

	.check-item {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.82rem;
		color: #2d3748;
		cursor: pointer;
	}

	.output-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.output-grid {
			grid-template-columns: 1fr;
		}
	}

	.file-pre {
		background: #0f172a;
		border: 1px solid #334155;
		border-radius: 6px;
		padding: 1rem;
		margin: 0;
		font-size: 0.8rem;
		color: #38bdf8;
		line-height: 1.45;
		overflow-x: auto;
		max-height: 400px;
	}

	.mono { font-family: 'Fira Code', monospace; }
</style>
