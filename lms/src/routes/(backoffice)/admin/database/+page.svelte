<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface TableColumn {
		cid: number;
		name: string;
		type: string;
		notnull: number;
		dflt_value: string | null;
		pk: number;
	}

	interface QueryResult {
		sql: string;
		columns: string[];
		rows: Record<string, any>[];
		totalReturned: number;
		durationMs: number;
	}

	let tables = $state<string[]>([]);
	let filteredTables = $state<string[]>([]);
	let tableSearch = $state('');
	let selectedTable = $state<string | null>(null);
	let selectedTableColumns = $state<TableColumn[]>([]);
	let selectedTableRowCount = $state<number>(0);
	let loadingTables = $state(true);

	let sqlQuery = $state('SELECT id, username, email, role, is_active FROM users ORDER BY created_at DESC LIMIT 25;');
	let running = $state(false);
	let queryResult = $state<QueryResult | null>(null);
	let queryError = $state('');

	const presets = [
		{ label: 'Users: Top 25 Recent', sql: 'SELECT id, username, email, role, is_active, created_at FROM users ORDER BY created_at DESC LIMIT 25;' },
		{ label: 'Sessions: Active Tokens', sql: 'SELECT id, user_id, created_at, expires_at FROM sessions ORDER BY created_at DESC LIMIT 25;' },
		{ label: 'Courses: Catalog Overview', sql: 'SELECT id, slug, title, level, is_published FROM courses LIMIT 25;' },
		{ label: 'Errors: Unhandled Exceptions', sql: 'SELECT id, error_message, route, created_at FROM error_logs ORDER BY created_at DESC LIMIT 25;' },
		{ label: 'D1: Table Schema Stats', sql: "SELECT name, type FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%' LIMIT 30;" },
	];

	async function fetchTables() {
		loadingTables = true;
		try {
			const res = await fetch('/api/admin/database/tables');
			const json = await res.json();
			if (json.success) {
				tables = json.data.tables;
				filteredTables = tables;
			}
		} catch (err: any) {
			addToast('Gagal memuat daftar tabel D1', 'error');
		} finally {
			loadingTables = false;
		}
	}

	async function inspectTable(tableName: string) {
		selectedTable = tableName;
		try {
			const res = await fetch(`/api/admin/database/tables?table=${encodeURIComponent(tableName)}`);
			const json = await res.json();
			if (json.success) {
				selectedTableColumns = json.data.columns;
				selectedTableRowCount = json.data.rowCount;
				sqlQuery = `SELECT * FROM ${tableName} LIMIT 25;`;
			}
		} catch {
			addToast(`Gagal membaca skema tabel ${tableName}`, 'error');
		}
	}

	async function executeQuery() {
		if (!sqlQuery.trim()) return;
		running = true;
		queryError = '';
		try {
			const res = await fetch('/api/admin/database/query', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ sql: sqlQuery.trim() }),
			});
			const json = await res.json();
			if (json.success) {
				queryResult = json.data;
				addToast(`Query sukses dalam ${json.data.durationMs}ms (${json.data.totalReturned} baris)`, 'success');
			} else {
				queryError = json.error || 'Eksekusi SQL gagal';
				queryResult = null;
			}
		} catch (err: any) {
			queryError = err.message || 'Network error';
			queryResult = null;
		} finally {
			running = false;
		}
	}

	function exportCSV() {
		if (!queryResult || queryResult.rows.length === 0) return;
		const cols = queryResult.columns;
		const header = cols.join(',');
		const rows = queryResult.rows.map(r => cols.map(c => JSON.stringify(r[c] ?? '')).join(','));
		const csvContent = 'data:text/csv;charset=utf-8,' + [header, ...rows].join('\n');
		const encodedUri = encodeURI(csvContent);
		const link = document.createElement('a');
		link.setAttribute('href', encodedUri);
		link.setAttribute('download', `d1_query_${Date.now()}.csv`);
		document.body.appendChild(link);
		link.click();
		document.body.removeChild(link);
		addToast('CSV berhasil diunduh', 'info');
	}

	function handleKeydown(e: KeyboardEvent) {
		if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
			e.preventDefault();
			executeQuery();
		}
	}

	$effect(() => {
		const q = tableSearch.toLowerCase().trim();
		if (!q) {
			filteredTables = tables;
		} else {
			filteredTables = tables.filter(t => t.toLowerCase().includes(q));
		}
	});

	onMount(() => {
		fetchTables();
		executeQuery();
	});
</script>

<svelte:head>
	<title>D1 Web SQL Console & Schema Inspector | NextWork Admin</title>
</svelte:head>

<div class="sql-console-layout">
	<!-- Left Sidebar: Tables Explorer -->
	<aside class="schema-sidebar">
		<div class="sidebar-head">
			<div class="head-title mono">
				<span>🗄️ D1 TABLES ({tables.length})</span>
				<button type="button" class="btn-icon-subtle" onclick={fetchTables} title="Refresh tables">🔄</button>
			</div>
			<input
				type="text"
				bind:value={tableSearch}
				placeholder="Cari tabel..."
				class="table-search-input mono"
			/>
		</div>

		<div class="tables-scroll-list">
			{#if loadingTables}
				<div class="list-placeholder mono">Memuat tabel D1...</div>
			{:else if filteredTables.length === 0}
				<div class="list-placeholder mono">Tabel tidak ditemukan</div>
			{:else}
				{#each filteredTables as t}
					<button
						type="button"
						class="table-item-btn mono"
						class:active={selectedTable === t}
						onclick={() => inspectTable(t)}
					>
						<span class="tbl-icon">📄</span>
						<span class="tbl-name">{t}</span>
					</button>
				{/each}
			{/if}
		</div>

		{#if selectedTable}
			<div class="schema-drawer">
				<div class="drawer-head mono">
					<strong>{selectedTable}</strong>
					<span class="row-badge mono">{selectedTableRowCount.toLocaleString()} rows</span>
				</div>
				<div class="columns-table-wrap">
					<table class="columns-table mono">
						<thead>
							<tr>
								<th>PK</th>
								<th>Column</th>
								<th>Type</th>
								<th>Null</th>
							</tr>
						</thead>
						<tbody>
							{#each selectedTableColumns as col}
								<tr>
									<td>{col.pk ? '🔑' : ''}</td>
									<td class="col-name">{col.name}</td>
									<td class="col-type">{col.type || 'TEXT'}</td>
									<td>{col.notnull ? 'NO' : 'YES'}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</div>
		{/if}
	</aside>

	<!-- Main Console Area -->
	<main class="console-main">
		<header class="console-header">
			<div>
				<div class="breadcrumb-strip mono">
					<a href="/admin">BACKOFFICE</a>
					<span class="sep">/</span>
					<span>D1 SQL STUDIO</span>
				</div>
				<h1 class="main-title">D1 Web SQL Console & Schema Inspector</h1>
				<p class="main-sub">
					Jalankan query D1 SQLite edge, amati skema tabel live, dan analisa hasil query tanpa membuka CLI.
				</p>
			</div>

			<div class="header-right-meta">
				<span class="meta-tag mono">D1 REPLICATED SQLITE</span>
				<span class="meta-tag mono">SHORTCUT: ⌘+ENTER</span>
			</div>
		</header>

		<!-- Query Controls & Presets -->
		<div class="query-toolbar">
			<div class="presets-row">
				<span class="presets-label mono">PRESETS:</span>
				{#each presets as p}
					<button
						type="button"
						class="btn-preset mono"
						onclick={() => { sqlQuery = p.sql; executeQuery(); }}
					>
						{p.label}
					</button>
				{/each}
			</div>

			<div class="editor-wrap">
				<textarea
					bind:value={sqlQuery}
					onkeydown={handleKeydown}
					class="sql-textarea mono"
					placeholder="Tulis query SQL (contoh: SELECT * FROM users LIMIT 10;)"
					rows="4"
				></textarea>
				<div class="editor-actions">
					<button
						type="button"
						class="btn-run mono"
						disabled={running}
						onclick={executeQuery}
					>
						{running ? '⏳ EXECUTING...' : '⚡ RUN QUERY (⌘+Enter)'}
					</button>
				</div>
			</div>
		</div>

		<!-- Error Banner -->
		{#if queryError}
			<div class="query-error-box mono">
				<strong>SQL_ERROR:</strong> {queryError}
			</div>
		{/if}

		<!-- Results Container -->
		<section class="results-card">
			<div class="results-head">
				<div class="results-meta mono">
					{#if queryResult}
						<span class="stat-badge green">✓ SUCCESS</span>
						<span><strong>{queryResult.totalReturned}</strong> baris</span>
						<span class="sep">·</span>
						<span><strong>{queryResult.durationMs}ms</strong> query time</span>
					{:else}
						<span class="stat-badge">READY</span>
						<span>Menunggu eksekusi query</span>
					{/if}
				</div>

				<div class="results-actions">
					{#if queryResult && queryResult.rows.length > 0}
						<button type="button" class="btn-subtle mono" onclick={exportCSV}>
							📥 Export CSV
						</button>
					{/if}
				</div>
			</div>

			<div class="table-view-scroll">
				{#if running}
					<div class="table-loading-msg mono">Memproses query di edge Cloudflare D1...</div>
				{:else if queryResult && queryResult.rows.length > 0}
					<table class="data-table mono">
						<thead>
							<tr>
								<th class="row-num">#</th>
								{#each queryResult.columns as col}
									<th>{col}</th>
								{/each}
							</tr>
						</thead>
						<tbody>
							{#each queryResult.rows as row, idx}
								<tr>
									<td class="row-num">{idx + 1}</td>
									{#each queryResult.columns as col}
										<td class="cell-data">
											{#if row[col] === null}
												<span class="null-val">NULL</span>
											{:else if typeof row[col] === 'object'}
												{JSON.stringify(row[col])}
											{:else}
												{row[col]}
											{/if}
										</td>
									{/each}
								</tr>
							{/each}
						</tbody>
					</table>
				{:else if queryResult && queryResult.rows.length === 0}
					<div class="table-empty-msg mono">Query berhasil dieksekusi, 0 baris dikembalikan.</div>
				{:else}
					<div class="table-empty-msg mono">Hasil query akan ditampilkan di sini.</div>
				{/if}
			</div>
		</section>
	</main>
</div>

<style>
	.sql-console-layout {
		display: grid;
		grid-template-columns: 320px 1fr;
		gap: 1.5rem;
		min-height: calc(100vh - 120px);
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	/* Sidebar */
	.schema-sidebar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		display: flex;
		flex-direction: column;
		height: calc(100vh - 120px);
		overflow: hidden;
	}

	.sidebar-head {
		padding: 1rem;
		border-bottom: 1px solid #e2e8f0;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.head-title {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.btn-icon-subtle {
		background: none;
		border: none;
		cursor: pointer;
		font-size: 0.8rem;
		opacity: 0.7;
	}
	.btn-icon-subtle:hover { opacity: 1; }

	.table-search-input {
		width: 100%;
		box-sizing: border-box;
		padding: 0.45rem 0.6rem;
		font-size: 0.75rem;
		border: 1px solid #cbd5e1;
		border-radius: 4px;
		background: #f8fafc;
	}

	.tables-scroll-list {
		flex: 1;
		overflow-y: auto;
		padding: 0.5rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.table-item-btn {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		background: none;
		border: none;
		text-align: left;
		cursor: pointer;
		font-size: 0.75rem;
		color: #334155;
		transition: background 0.1s ease;
	}
	.table-item-btn:hover {
		background: #f1f5f9;
		color: #1e3a5f;
	}
	.table-item-btn.active {
		background: #1e3a5f;
		color: #ffffff;
	}

	.tbl-icon { font-size: 0.75rem; }
	.tbl-name { flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

	.list-placeholder {
		font-size: 0.75rem;
		color: #94a3b8;
		text-align: center;
		padding: 2rem 1rem;
	}

	/* Schema Drawer */
	.schema-drawer {
		border-top: 1px solid #ded8cc;
		max-height: 240px;
		display: flex;
		flex-direction: column;
		background: #fcfbf9;
	}

	.drawer-head {
		padding: 0.6rem 0.8rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.72rem;
		border-bottom: 1px solid #e2e8f0;
	}

	.row-badge {
		font-size: 0.65rem;
		background: #e2e8f0;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.columns-table-wrap {
		flex: 1;
		overflow-y: auto;
	}

	.columns-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.68rem;
	}
	.columns-table th {
		text-align: left;
		background: #f1f5f9;
		padding: 0.35rem 0.6rem;
		color: #64748b;
		position: sticky;
		top: 0;
	}
	.columns-table td {
		padding: 0.3rem 0.6rem;
		border-bottom: 1px solid #f1f5f9;
	}
	.col-name { font-weight: 700; color: #1e3a5f; }
	.col-type { color: #0284c7; }

	/* Main Console */
	.console-main {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.console-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.breadcrumb-strip {
		font-size: 0.72rem;
		color: #64748b;
		margin-bottom: 0.3rem;
		display: flex;
		gap: 0.4rem;
	}
	.breadcrumb-strip a {
		color: #1e3a5f;
		font-weight: 700;
		text-decoration: none;
	}

	.main-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.8rem;
		font-weight: 800;
		margin: 0 0 0.2rem 0;
	}

	.main-sub {
		font-size: 0.85rem;
		color: #64748b;
		margin: 0;
	}

	.header-right-meta {
		display: flex;
		gap: 0.4rem;
	}

	.meta-tag {
		font-size: 0.65rem;
		font-weight: 800;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.5rem;
		border-radius: 4px;
		color: #475569;
	}

	/* Toolbar & Editor */
	.query-toolbar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.presets-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.presets-label {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-preset {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		font-size: 0.68rem;
		padding: 0.25rem 0.55rem;
		border-radius: 4px;
		color: #334155;
		cursor: pointer;
	}
	.btn-preset:hover {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.editor-wrap {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.sql-textarea {
		width: 100%;
		box-sizing: border-box;
		background: #0f172a;
		color: #38bdf8;
		border: 1px solid #1e293b;
		border-radius: 4px;
		padding: 0.8rem;
		font-size: 0.85rem;
		line-height: 1.5;
		resize: vertical;
	}

	.editor-actions {
		display: flex;
		justify-content: flex-end;
	}

	.btn-run {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		font-size: 0.8rem;
		font-weight: 800;
		padding: 0.5rem 1.25rem;
		border-radius: 4px;
		cursor: pointer;
		transition: background 0.15s ease;
	}
	.btn-run:hover:not(:disabled) {
		background: #0f172a;
	}
	.btn-run:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.query-error-box {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #991b1b;
		font-size: 0.78rem;
		padding: 0.75rem 1rem;
		border-radius: 4px;
	}

	/* Results */
	.results-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		flex: 1;
		display: flex;
		flex-direction: column;
		min-height: 350px;
		overflow: hidden;
	}

	.results-head {
		padding: 0.75rem 1rem;
		border-bottom: 1px solid #e2e8f0;
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #fafaf9;
	}

	.results-meta {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		color: #64748b;
	}

	.stat-badge {
		font-size: 0.65rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.stat-badge.green {
		background: #dcfce7;
		color: #166534;
	}

	.btn-subtle {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		font-size: 0.72rem;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
		cursor: pointer;
		color: #334155;
	}
	.btn-subtle:hover {
		background: #f1f5f9;
	}

	.table-view-scroll {
		flex: 1;
		overflow: auto;
		max-height: 520px;
	}

	.data-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.75rem;
	}
	.data-table th {
		position: sticky;
		top: 0;
		background: #f1f5f9;
		color: #334155;
		text-align: left;
		padding: 0.5rem 0.75rem;
		border-bottom: 2px solid #cbd5e1;
		font-weight: 700;
		white-space: nowrap;
	}
	.data-table td {
		padding: 0.45rem 0.75rem;
		border-bottom: 1px solid #f1f5f9;
		color: #1e293b;
		max-width: 320px;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}
	.data-table tr:hover td {
		background: #f8fafc;
	}

	.row-num {
		color: #94a3b8;
		width: 40px;
		text-align: center !important;
	}

	.null-val {
		color: #94a3b8;
		font-style: italic;
	}

	.table-loading-msg, .table-empty-msg {
		text-align: center;
		padding: 3rem 1rem;
		font-size: 0.8rem;
		color: #94a3b8;
	}

	@media (max-width: 1024px) {
		.sql-console-layout {
			grid-template-columns: 1fr;
		}
		.schema-sidebar {
			height: 300px;
		}
	}
</style>
