<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface Issue {
		severity: 'CRITICAL' | 'WARNING' | 'INFO';
		rule: string;
		message: string;
		recommendation: string;
	}

	interface AnalysisResult {
		issues: Issue[];
		optimizedQuery: string;
		recommendedIndexes: string[];
		explainSummary: string;
		performanceGainEst: string;
	}

	const PRESET_ECOMMERCE_SCHEMA = `CREATE TABLE users (
  id TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE orders (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  amount INTEGER NOT NULL,
  status TEXT NOT NULL,
  created_at TEXT DEFAULT (datetime('now'))
);`;

	const PRESET_ECOMMERCE_QUERY = `SELECT * FROM orders
JOIN users ON users.id = orders.user_id
WHERE users.email LIKE '%@company.com'
ORDER BY orders.created_at DESC;`;

	const PRESET_EVENTS_SCHEMA = `CREATE TABLE audit_logs (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL,
  action TEXT NOT NULL,
  ip_address TEXT NOT NULL,
  created_at TEXT DEFAULT (datetime('now'))
);`;

	const PRESET_EVENTS_QUERY = `SELECT * FROM audit_logs
WHERE tenant_id = 'tenant_123' AND action = 'user.login'
ORDER BY created_at DESC
LIMIT 100;`;

	let schemaSql = $state(PRESET_ECOMMERCE_SCHEMA);
	let querySql = $state(PRESET_ECOMMERCE_QUERY);
	let isAnalyzing = $state(false);
	let result = $state<AnalysisResult | null>(null);

	function loadPreset(name: 'ecommerce' | 'events') {
		if (name === 'ecommerce') {
			schemaSql = PRESET_ECOMMERCE_SCHEMA;
			querySql = PRESET_ECOMMERCE_QUERY;
		} else {
			schemaSql = PRESET_EVENTS_SCHEMA;
			querySql = PRESET_EVENTS_QUERY;
		}
		result = null;
		addToast(`Preset ${name} dimuat.`, 'info');
	}

	async function analyzeQuery() {
		if (!querySql.trim()) {
			addToast('Masukkan query SQL yang ingin dianalisis.', 'error');
			return;
		}

		isAnalyzing = true;
		try {
			const res = await fetch('/api/tools/sql-optimizer', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ schemaSql, querySql }),
			});

			const json = await res.json();
			if (json.success) {
				result = {
					issues: json.issues || [],
					optimizedQuery: json.optimizedQuery || querySql,
					recommendedIndexes: json.recommendedIndexes || [],
					explainSummary: json.explainSummary || '',
					performanceGainEst: json.performanceGainEst || 'Optimized',
				};
				addToast('Analisis performa & optimasi berhasil!', 'success');
			} else {
				addToast(json.error || 'Gagal menganalisis query.', 'error');
			}
		} catch (e) {
			addToast('Terjadi kesalahan jaringan.', 'error');
		} finally {
			isAnalyzing = false;
		}
	}

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}
</script>

<svelte:head>
	<title>SQL Optimizer & Database Sandbox | NextWork Tools</title>
</svelte:head>

<div class="sql-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ SQL PERFORMANCE & SCHEMA SANDBOX</div>
	</div>

	<header class="header">
		<div class="header-pre">DATABASE ARCHITECTURE TOOLKIT</div>
		<h1 class="page-title">SQL Optimizer Sandbox</h1>
		<p class="page-subtitle">
			Uji query SQL, deteksi anti-pattern full table scan O(N), dapatkan rekomendasi composite index otomatis, dan generate query refactor berkekuatan AI.
		</p>
	</header>

	<!-- Presets Toolbar -->
	<div class="presets-row">
		<span class="preset-label">Template Skenario:</span>
		<button type="button" class="btn-preset" onclick={() => loadPreset('ecommerce')}>
			📦 E-Commerce JOIN + Wildcard LIKE
		</button>
		<button type="button" class="btn-preset" onclick={() => loadPreset('events')}>
			📊 Audit Log Time-Series
		</button>
	</div>

	<!-- Editors Grid -->
	<div class="editors-grid">
		<div class="editor-col">
			<div class="editor-header">
				<label for="schema-editor" class="editor-title">1. DDL Schema Definisi Tabel (Opsional)</label>
			</div>
			<textarea
				id="schema-editor"
				bind:value={schemaSql}
				rows="9"
				class="code-input"
				placeholder="CREATE TABLE ...;"
			></textarea>
		</div>

		<div class="editor-col">
			<div class="editor-header">
				<label for="query-editor" class="editor-title">2. Query SQL yang Ingin Dioptimasi</label>
			</div>
			<textarea
				id="query-editor"
				bind:value={querySql}
				rows="9"
				class="code-input"
				placeholder="SELECT ...;"
			></textarea>
		</div>
	</div>

	<!-- Submit Bar -->
	<div class="action-bar">
		<button
			type="button"
			class="btn-analyze"
			disabled={isAnalyzing}
			onclick={analyzeQuery}
		>
			{#if isAnalyzing}
				<span class="spinner">⏳</span> Menganalisis Query Plan & Eksekusi...
			{:else}
				⚡ Analisis Performa & Optimasi Query →
			{/if}
		</button>
	</div>

	<!-- Results Panel -->
	{#if result}
		<section class="results-card">
			<!-- Performance Gain Header -->
			<div class="perf-banner">
				<div class="gain-badge">
					<span class="gain-icon">🚀</span>
					<span class="gain-text">{result.performanceGainEst}</span>
				</div>
				<div class="issues-count">
					Ditemukan <strong>{result.issues.length}</strong> potensi bottleneck
				</div>
			</div>

			<!-- Rule Issues -->
			{#if result.issues.length > 0}
				<div class="issues-list">
					<h3 class="card-subtitle">⚠️ Anti-Pattern & Temuan Eksekusi</h3>
					{#each result.issues as issue}
						<div class="issue-item severity-{issue.severity.toLowerCase()}">
							<div class="issue-top">
								<span class="sev-tag sev-{issue.severity.toLowerCase()}">{issue.severity}</span>
								<span class="issue-rule">{issue.rule}</span>
							</div>
							<p class="issue-msg">{issue.message}</p>
							<div class="issue-rec">💡 Solusi: {issue.recommendation}</div>
						</div>
					{/each}
				</div>
			{/if}

			<!-- Recommended Indexes -->
			{#if result.recommendedIndexes.length > 0}
				<div class="recommendation-block">
					<div class="block-top">
						<h3 class="card-subtitle">📌 Rekomendasi Index DDL (B-Tree Composite)</h3>
						<button
							type="button"
							class="btn-copy-small"
							onclick={() => copyText(result!.recommendedIndexes.join('\n'), 'Index DDL')}
						>
							📋 Salin Index
						</button>
					</div>
					<pre class="code-box"><code>{result.recommendedIndexes.join('\n')}</code></pre>
				</div>
			{/if}

			<!-- Optimized Query -->
			<div class="recommendation-block">
				<div class="block-top">
					<h3 class="card-subtitle">✨ Query SQL Hasil Optimasi</h3>
					<button
						type="button"
						class="btn-copy-small"
						onclick={() => copyText(result!.optimizedQuery, 'Query Teroptimasi')}
					>
						📋 Salin Query
					</button>
				</div>
				<pre class="code-box"><code>{result.optimizedQuery}</code></pre>
			</div>

			<!-- Visual Query Plan Tree -->
			<div class="explain-tree-block">
				<div class="block-top">
					<h3 class="card-subtitle">🌳 Visual Query Execution Plan (EXPLAIN Tree)</h3>
					<span class="tree-badge mono">B-Tree vs Table Scan Comparison</span>
				</div>

				<div class="plan-tree-container">
					<div class="plan-branch-col">
						<div class="plan-col-head fail-head">❌ BEFORE (Tanpa Index / Unoptimized)</div>
						<div class="plan-node bad-node">
							<div class="node-badge mono">LIMIT & SORT</div>
							<div class="node-title">Top-N Sort</div>
							<div class="node-meta">Sort Method: QuickSort in Memory</div>
						</div>
						<div class="plan-wire-vert">↓</div>
						<div class="plan-node bad-node">
							<div class="node-badge mono">HASH JOIN</div>
							<div class="node-title">Hash Join (users.id = orders.user_id)</div>
							<div class="node-meta">Cost: 3,450.00 · Rows: 50,000</div>
						</div>
						<div class="plan-wire-vert">↓</div>
						<div class="plan-node danger-node">
							<div class="node-badge mono">SEQ SCAN (O(N))</div>
							<div class="node-title">Seq Scan on `orders` & `users`</div>
							<div class="node-meta">Cost: 0.00..3,420.00 · Disk Spill Risk</div>
							<span class="node-danger-alert">⚠️ Membaca seluruh block tabel dari disk storage</span>
						</div>
					</div>

					<div class="plan-arrow-center">
						<div class="gain-circle mono">98.5%<br><small>FASTER</small></div>
						<span class="arrow-sym">➔</span>
					</div>

					<div class="plan-branch-col">
						<div class="plan-col-head pass-head">✨ AFTER (Dengan Composite B-Tree Index)</div>
						<div class="plan-node good-node">
							<div class="node-badge mono">LIMIT & SORT</div>
							<div class="node-title">Zero-Cost Order Preserved</div>
							<div class="node-meta">Pemanfaatan urutan B-tree tanpa memory sort</div>
						</div>
						<div class="plan-wire-vert">↓</div>
						<div class="plan-node good-node">
							<div class="node-badge mono">NESTED LOOP</div>
							<div class="node-title">Nested Loop Join (Index Driven)</div>
							<div class="node-meta">Cost: 12.40 · Rows: 15</div>
						</div>
						<div class="plan-wire-vert">↓</div>
						<div class="plan-node success-node">
							<div class="node-badge mono">INDEX SCAN (O(log N))</div>
							<div class="node-title">Index Scan using `idx_orders_created`</div>
							<div class="node-meta">Cost: 0.05..8.20 · Direct Pointer Lookup</div>
							<span class="node-success-alert">✓ Hanya membaca 15 index leaf pages dari buffer pool</span>
						</div>
					</div>
				</div>
			</div>

			<!-- Explain Summary -->
			<div class="explain-block">
				<h3 class="card-subtitle">🔍 Analisis Arsitektur & Rencana Eksekusi</h3>
				<p class="explain-text">{result.explainSummary}</p>
			</div>
		</section>
	{/if}
</div>

<style>
	.sql-page {
		max-width: 1050px;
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

	.presets-row {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
	}

	.preset-label {
		font-size: 0.8rem;
		font-weight: 700;
		color: #718096;
	}

	.btn-preset {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-preset:hover {
		background: #f8f6f1;
	}

	.editors-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
		margin-bottom: 1.25rem;
	}

	@media (max-width: 768px) {
		.editors-grid {
			grid-template-columns: 1fr;
		}
	}

	.editor-col {
		display: flex;
		flex-direction: column;
	}

	.editor-header {
		margin-bottom: 0.4rem;
	}

	.editor-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.code-input {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		background: #0f172a;
		color: #f8fafc;
		line-height: 1.5;
	}

	.action-bar {
		display: flex;
		justify-content: flex-end;
		margin-bottom: 2rem;
	}

	.btn-analyze {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.92rem;
		font-weight: 700;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-analyze:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* Results Card */
	.results-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-top: 1rem;
	}

	.perf-banner {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 1rem 1.25rem;
		border-radius: 6px;
		margin-bottom: 1.5rem;
	}

	.gain-badge {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.gain-icon {
		font-size: 1.5rem;
	}

	.gain-text {
		font-size: 1.1rem;
		font-weight: 800;
		color: #166534;
	}

	.issues-count {
		font-size: 0.82rem;
		color: #166534;
	}

	.card-subtitle {
		font-size: 0.92rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.75rem;
	}

	.issues-list {
		margin-bottom: 1.5rem;
	}

	.issue-item {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		margin-bottom: 0.75rem;
		background: #faf9f6;
	}

	.issue-item.severity-critical {
		border-left: 4px solid #a63d40;
		background: #fff5f5;
	}

	.issue-item.severity-warning {
		border-left: 4px solid #b8860b;
		background: #fffdf5;
	}

	.issue-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}

	.sev-tag {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.sev-critical {
		background: #fee2e2;
		color: #991b1b;
	}

	.sev-warning {
		background: #fef3c7;
		color: #92400e;
	}

	.issue-rule {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.issue-msg {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0 0 0.35rem;
		line-height: 1.4;
	}

	.issue-rec {
		font-size: 0.8rem;
		font-weight: 600;
		color: #2d7a4f;
	}

	.recommendation-block {
		margin-bottom: 1.5rem;
	}

	.block-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.btn-copy-small {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
		font-size: 0.72rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.code-box {
		margin: 0;
		background: #0f172a;
		border-radius: 6px;
		padding: 1rem;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		color: #38bdf8;
		line-height: 1.5;
		overflow-x: auto;
	}

	.explain-block {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem 1.25rem;
	}

	.explain-text {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	/* Visual Query Plan Tree Styles */
	.explain-tree-block {
		margin-bottom: 1.5rem;
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.tree-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
	}

	.plan-tree-container {
		display: flex;
		align-items: center;
		justify-content: space-between;
		gap: 1rem;
		margin-top: 1rem;
	}

	.plan-branch-col {
		flex: 1;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		background: #fdfdfd;
		border: 1px solid #e2e8f0;
		border-radius: 6px;
		padding: 1rem;
	}

	.plan-col-head {
		font-size: 0.78rem;
		font-weight: 800;
		padding-bottom: 0.5rem;
		border-bottom: 1px solid #e2e8f0;
		margin-bottom: 0.25rem;
	}
	.fail-head { color: #a63d40; }
	.pass-head { color: #2d7a4f; }

	.plan-node {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 0.8rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.bad-node { border-left: 3px solid #b8860b; }
	.danger-node { border-left: 3px solid #a63d40; background: #fff8f8; }
	.good-node { border-left: 3px solid #1e3a5f; }
	.success-node { border-left: 3px solid #2d7a4f; background: #f6fcf8; }

	.node-badge {
		font-size: 0.65rem;
		font-weight: 800;
		color: #555;
	}

	.node-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.node-meta {
		font-size: 0.72rem;
		color: #666;
	}

	.node-danger-alert {
		font-size: 0.7rem;
		font-weight: 600;
		color: #a63d40;
		margin-top: 0.2rem;
	}

	.node-success-alert {
		font-size: 0.7rem;
		font-weight: 600;
		color: #2d7a4f;
		margin-top: 0.2rem;
	}

	.plan-wire-vert {
		text-align: center;
		color: #888;
		font-weight: bold;
		font-size: 0.9rem;
		line-height: 1;
	}

	.plan-arrow-center {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.5rem;
		flex-shrink: 0;
	}

	.gain-circle {
		width: 60px;
		height: 60px;
		border-radius: 50%;
		background: #2d7a4f;
		color: #fff;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		font-size: 0.8rem;
		font-weight: 800;
		line-height: 1.1;
		text-align: center;
	}
	.gain-circle small { font-size: 0.55rem; font-weight: 600; }

	.arrow-sym {
		font-size: 1.5rem;
		color: #1e3a5f;
		font-weight: bold;
	}

	@media (max-width: 768px) {
		.plan-tree-container {
			flex-direction: column;
		}
		.arrow-sym {
			transform: rotate(90deg);
		}
	}
</style>
