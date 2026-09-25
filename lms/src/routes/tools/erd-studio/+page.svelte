<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ErdColumn {
		id: string;
		name: string;
		type: string;
		isPk: boolean;
		isNullable: boolean;
		isUnique: boolean;
		fkTargetTable?: string;
		fkTargetCol?: string;
	}

	interface ErdTable {
		id: string;
		name: string;
		description: string;
		columns: ErdColumn[];
	}

	const PRESETS = [
		{
			id: 'ecommerce-core',
			name: 'E-Commerce High-Volume Order Ledger',
			tables: [
				{
					id: 'tbl_users',
					name: 'users',
					description: 'Customer master accounts and authentication identity',
					columns: [
						{ id: 'c1', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'c2', name: 'email', type: 'VARCHAR(255)', isPk: false, isNullable: false, isUnique: true },
						{ id: 'c3', name: 'password_hash', type: 'VARCHAR(255)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c4', name: 'created_at', type: 'TIMESTAMPTZ', isPk: false, isNullable: false, isUnique: false }
					]
				},
				{
					id: 'tbl_orders',
					name: 'orders',
					description: 'Order headers with idempotency and state machine',
					columns: [
						{ id: 'c5', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'c6', name: 'user_id', type: 'UUID', isPk: false, isNullable: false, isUnique: false, fkTargetTable: 'users', fkTargetCol: 'id' },
						{ id: 'c7', name: 'status', type: 'VARCHAR(50)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c8', name: 'total_cents', type: 'BIGINT', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c9', name: 'idempotency_key', type: 'VARCHAR(128)', isPk: false, isNullable: true, isUnique: true },
						{ id: 'c10', name: 'created_at', type: 'TIMESTAMPTZ', isPk: false, isNullable: false, isUnique: false }
					]
				},
				{
					id: 'tbl_order_items',
					name: 'order_items',
					description: 'Line items per order linking to SKU catalog',
					columns: [
						{ id: 'c11', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'c12', name: 'order_id', type: 'UUID', isPk: false, isNullable: false, isUnique: false, fkTargetTable: 'orders', fkTargetCol: 'id' },
						{ id: 'c13', name: 'sku', type: 'VARCHAR(64)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c14', name: 'quantity', type: 'INT', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c15', name: 'unit_price_cents', type: 'BIGINT', isPk: false, isNullable: false, isUnique: false }
					]
				},
				{
					id: 'tbl_payments',
					name: 'payments',
					description: 'Double-entry payment settlement and external gateway refs',
					columns: [
						{ id: 'c16', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'c17', name: 'order_id', type: 'UUID', isPk: false, isNullable: false, isUnique: false, fkTargetTable: 'orders', fkTargetCol: 'id' },
						{ id: 'c18', name: 'gateway_ref', type: 'VARCHAR(128)', isPk: false, isNullable: false, isUnique: true },
						{ id: 'c19', name: 'amount_cents', type: 'BIGINT', isPk: false, isNullable: false, isUnique: false },
						{ id: 'c20', name: 'settled_at', type: 'TIMESTAMPTZ', isPk: false, isNullable: true, isUnique: false }
					]
				}
			]
		},
		{
			id: 'saas-tenant',
			name: 'Multi-Tenant SaaS with RBAC & Audit Trails',
			tables: [
				{
					id: 't_tenants',
					name: 'tenants',
					description: 'Isolated organization boundary for multi-tenant data partitioning',
					columns: [
						{ id: 'sc1', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'sc2', name: 'slug', type: 'VARCHAR(64)', isPk: false, isNullable: false, isUnique: true },
						{ id: 'sc3', name: 'plan', type: 'VARCHAR(32)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'sc4', name: 'created_at', type: 'TIMESTAMPTZ', isPk: false, isNullable: false, isUnique: false }
					]
				},
				{
					id: 't_members',
					name: 'memberships',
					description: 'Tenant members mapped to roles and permissions',
					columns: [
						{ id: 'sc5', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'sc6', name: 'tenant_id', type: 'UUID', isPk: false, isNullable: false, isUnique: false, fkTargetTable: 'tenants', fkTargetCol: 'id' },
						{ id: 'sc7', name: 'user_email', type: 'VARCHAR(255)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'sc8', name: 'role', type: 'VARCHAR(32)', isPk: false, isNullable: false, isUnique: false }
					]
				},
				{
					id: 't_audit',
					name: 'audit_logs',
					description: 'Immutable append-only compliance audit trail',
					columns: [
						{ id: 'sc9', name: 'id', type: 'UUID', isPk: true, isNullable: false, isUnique: true },
						{ id: 'sc10', name: 'tenant_id', type: 'UUID', isPk: false, isNullable: false, isUnique: false, fkTargetTable: 'tenants', fkTargetCol: 'id' },
						{ id: 'sc11', name: 'action', type: 'VARCHAR(64)', isPk: false, isNullable: false, isUnique: false },
						{ id: 'sc12', name: 'payload', type: 'JSONB', isPk: false, isNullable: true, isUnique: false },
						{ id: 'sc13', name: 'created_at', type: 'TIMESTAMPTZ', isPk: false, isNullable: false, isUnique: false }
					]
				}
			]
		}
	];

	let selectedPresetIdx = $state(0);
	let tables = $state<ErdTable[]>(JSON.parse(JSON.stringify(PRESETS[0].tables)));
	let activeDialect = $state<'postgres' | 'cloudflare_d1' | 'mysql'>('postgres');
	let selectedTableId = $state<string>(tables[0]?.id || '');

	let activeTable = $derived(tables.find(t => t.id === selectedTableId) || tables[0]);

	function selectPreset(idx: number) {
		selectedPresetIdx = idx;
		tables = JSON.parse(JSON.stringify(PRESETS[idx].tables));
		selectedTableId = tables[0]?.id || '';
		addToast(`Loaded schema preset: ${PRESETS[idx].name}`, 'info');
	}

	// Normalization & Index Lint Rules
	let schemaAudit = $derived.by(() => {
		const issues: { level: 'ERROR' | 'WARNING' | 'TIP'; message: string; table: string }[] = [];

		for (const t of tables) {
			// Check PK
			const pks = t.columns.filter(c => c.isPk);
			if (pks.length === 0) {
				issues.push({ level: 'ERROR', table: t.name, message: `Tabel '${t.name}' tidak memiliki PRIMARY KEY. Wajib ada untuk integritas replikasi & clustering.` });
			}

			// Check Foreign Key without Index
			const fks = t.columns.filter(c => c.fkTargetTable);
			for (const fk of fks) {
				if (!fk.isUnique && !fk.isPk) {
					issues.push({ level: 'WARNING', table: t.name, message: `Kolom FK '${t.name}.${fk.name}' mereferensikan '${fk.fkTargetTable}.${fk.fkTargetCol}'. Perlu Index eksplisit untuk mencegah sequential scan saat JOIN dan table lock saat DELETE.` });
				}
			}

			// Check timestamp
			const hasCreated = t.columns.some(c => c.name.toLowerCase().includes('created_at'));
			if (!hasCreated) {
				issues.push({ level: 'TIP', table: t.name, message: `Pertimbangkan menambahkan kolom 'created_at TIMESTAMPTZ' untuk audit trail & data debugging.` });
			}
		}

		return issues;
	});

	// SQL DDL Generator
	let generatedSql = $derived.by(() => {
		let upSql = `-- Migration: Schema Init (${activeDialect.toUpperCase()})\n-- Generated by NextWork ERD Studio\n\n`;
		let downSql = `\n-- Rollback Migration (DOWN)\n`;

		for (const t of tables) {
			const colsSql: string[] = [];
			const pks = t.columns.filter(c => c.isPk).map(c => `"${c.name}"`);
			const indexSqlList: string[] = [];

			for (const c of t.columns) {
				let colDef = `  "${c.name}" ${mapType(c.type, activeDialect)}`;
				if (c.isPk && activeDialect === 'cloudflare_d1' && c.type.includes('INT')) {
					colDef += ` PRIMARY KEY AUTOINCREMENT`;
				} else if (c.isPk && pks.length === 1 && activeDialect !== 'postgres') {
					colDef += ` PRIMARY KEY`;
				}
				if (!c.isNullable && (!c.isPk || activeDialect === 'postgres')) {
					colDef += ` NOT NULL`;
				}
				if (c.isUnique && !c.isPk) {
					colDef += ` UNIQUE`;
				}
				if (c.fkTargetTable && c.fkTargetCol) {
					colDef += ` REFERENCES "${c.fkTargetTable}"("${c.fkTargetCol}") ON DELETE RESTRICT`;
					indexSqlList.push(`CREATE INDEX IF NOT EXISTS "idx_${t.name}_${c.name}" ON "${t.name}"("${c.name}");`);
				}
				colsSql.push(colDef);
			}

			if (pks.length > 0 && activeDialect === 'postgres') {
				colsSql.push(`  CONSTRAINT "pk_${t.name}" PRIMARY KEY (${pks.join(', ')})`);
			}

			upSql += `CREATE TABLE IF NOT EXISTS "${t.name}" (\n${colsSql.join(',\n')}\n);\n\n`;
			if (indexSqlList.length > 0) {
				upSql += indexSqlList.join('\n') + '\n\n';
			}

			downSql += `DROP TABLE IF EXISTS "${t.name}" CASCADE;\n`;
		}

		return { up: upSql, down: downSql };
	});

	function mapType(t: string, dialect: string): string {
		if (dialect === 'cloudflare_d1') {
			if (t.includes('INT')) return 'INTEGER';
			if (t.includes('UUID') || t.includes('VARCHAR') || t.includes('TEXT')) return 'TEXT';
			if (t.includes('TIME')) return 'TEXT';
			if (t.includes('JSON')) return 'TEXT';
			return 'TEXT';
		}
		if (dialect === 'mysql') {
			if (t === 'UUID') return 'CHAR(36)';
			if (t === 'TIMESTAMPTZ') return 'DATETIME(6)';
			if (t === 'JSONB') return 'JSON';
			return t;
		}
		return t; // PostgreSQL native
	}

	function copySql() {
		const fullSql = `${generatedSql.up}\n${generatedSql.down}`;
		navigator.clipboard.writeText(fullSql);
		addToast('SQL DDL Migration berhasil disalin ke clipboard!', 'success');
	}

	function addColumn() {
		if (!activeTable) return;
		const newCol: ErdColumn = {
			id: 'col_' + Date.now(),
			name: 'new_column',
			type: 'VARCHAR(255)',
			isPk: false,
			isNullable: true,
			isUnique: false
		};
		activeTable.columns = [...activeTable.columns, newCol];
		addToast(`Menambahkan kolom ke tabel ${activeTable.name}`, 'info');
	}

	function removeColumn(colId: string) {
		if (!activeTable) return;
		activeTable.columns = activeTable.columns.filter(c => c.id !== colId);
	}
</script>

<svelte:head>
	<title>Database ERD Studio & Zero-Downtime Migration Planner | NextWork</title>
</svelte:head>

<div class="tool-page">
	<header class="tool-header">
		<div class="header-breadcrumb">
			<a href="/tracks" class="crumb-link">Career Tracks</a>
			<span class="crumb-sep">/</span>
			<a href="/tools/sql-sandbox" class="crumb-link">Database Engineering</a>
			<span class="crumb-sep">/</span>
			<span class="crumb-current">Database ERD Studio & Migration Planner</span>
		</div>

		<div class="header-main">
			<div>
				<div class="badge-row">
					<span class="staff-badge mono">STAFF DATA ARCHITECT</span>
					<span class="version-tag mono">POSTGRES / D1 / MYSQL</span>
				</div>
				<h1 class="tool-title">Database ERD Studio & Zero-Downtime Migration</h1>
				<p class="tool-subtitle">
					Desain skema relasional tabel, audit normalisasi dan indeks performa, serta buat script DDL UP/DOWN dengan pola migrasi zero-downtime expand-and-contract.
				</p>
			</div>

			<div class="header-actions">
				<button class="btn-action btn-copy" onclick={copySql}>
					📋 Salin SQL DDL (UP & DOWN)
				</button>
			</div>
		</div>
	</header>

	<!-- Preset & Dialect Selector -->
	<div class="top-control-bar">
		<div class="control-group">
			<span class="ctrl-label mono">SCHEMA PRESET:</span>
			{#each PRESETS as p, idx}
				<button
					type="button"
					class="btn-pill mono"
					class:active={selectedPresetIdx === idx}
					onclick={() => selectPreset(idx)}
				>
					{p.name}
				</button>
			{/each}
		</div>

		<div class="control-group">
			<span class="ctrl-label mono">TARGET DIALECT:</span>
			<button class="btn-pill mono" class:active={activeDialect === 'postgres'} onclick={() => (activeDialect = 'postgres')}>PostgreSQL</button>
			<button class="btn-pill mono" class:active={activeDialect === 'cloudflare_d1'} onclick={() => (activeDialect = 'cloudflare_d1')}>Cloudflare D1 (SQLite)</button>
			<button class="btn-pill mono" class:active={activeDialect === 'mysql'} onclick={() => (activeDialect = 'mysql')}>MySQL 8.0</button>
		</div>
	</div>

	<!-- Schema Audit Alert Banner -->
	{#if schemaAudit.length > 0}
		<section class="audit-banner">
			<div class="audit-banner-header">
				<strong class="audit-title mono">SCHEMA NORMALIZATION & PERFORMANCE AUDIT ({schemaAudit.length} ADVISORIES)</strong>
			</div>
			<div class="audit-items-grid">
				{#each schemaAudit as audit}
					<div class="audit-chip audit-{audit.level.toLowerCase()}">
						<span class="badge-level mono">{audit.level}</span>
						<span class="audit-msg"><strong>[{audit.table}]</strong> {audit.message}</span>
					</div>
				{/each}
			</div>
		</section>
	{/if}

	<div class="workspace-grid">
		<!-- Left: Tables Navigation & Active Table Column Editor -->
		<section class="editor-section">
			<div class="table-tabs-row">
				{#each tables as tbl}
					<button
						type="button"
						class="tab-table mono"
						class:active={activeTable.id === tbl.id}
						onclick={() => (selectedTableId = tbl.id)}
					>
						📊 {tbl.name} ({tbl.columns.length})
					</button>
				{/each}
			</div>

			{#if activeTable}
				<div class="table-editor-card">
					<div class="table-editor-head">
						<div>
							<h3 class="active-tbl-name mono">TABLE "{activeTable.name}"</h3>
							<p class="active-tbl-desc">{activeTable.description}</p>
						</div>
						<button class="btn-add-col mono" onclick={addColumn}>+ Tambah Kolom</button>
					</div>

					<div class="columns-table-wrapper">
						<table class="columns-table">
							<thead>
								<tr class="mono">
									<th>COLUMN NAME</th>
									<th>DATA TYPE</th>
									<th>ATTRIBUTES</th>
									<th>FOREIGN KEY REF</th>
									<th>ACTION</th>
								</tr>
							</thead>
							<tbody>
								{#each activeTable.columns as col (col.id)}
									<tr>
										<td>
											<input type="text" class="input-cell mono" bind:value={col.name} />
										</td>
										<td>
											<select class="select-cell mono" bind:value={col.type}>
												<option value="UUID">UUID</option>
												<option value="BIGINT">BIGINT</option>
												<option value="INT">INT</option>
												<option value="VARCHAR(255)">VARCHAR(255)</option>
												<option value="VARCHAR(64)">VARCHAR(64)</option>
												<option value="TEXT">TEXT</option>
												<option value="BOOLEAN">BOOLEAN</option>
												<option value="JSONB">JSONB</option>
												<option value="TIMESTAMPTZ">TIMESTAMPTZ</option>
												<option value="DECIMAL(12,2)">DECIMAL(12,2)</option>
											</select>
										</td>
										<td>
											<div class="attr-checkboxes">
												<label class="chk-label mono">
													<input type="checkbox" bind:checked={col.isPk} /> PK
												</label>
												<label class="chk-label mono">
													<input type="checkbox" bind:checked={col.isNullable} /> NULL
												</label>
												<label class="chk-label mono">
													<input type="checkbox" bind:checked={col.isUnique} /> UNIQ
												</label>
											</div>
										</td>
										<td>
											{#if col.fkTargetTable}
												<span class="fk-indicator mono">
													→ {col.fkTargetTable}({col.fkTargetCol})
												</span>
											{:else}
												<span class="fk-none mono">—</span>
											{/if}
										</td>
										<td>
											<button
												type="button"
												class="btn-del-col"
												title="Hapus Kolom"
												onclick={() => removeColumn(col.id)}
											>
												✕
											</button>
										</td>
									</tr>
								{/each}
							</tbody>
						</table>
					</div>
				</div>
			{/if}

			<!-- Zero-Downtime Migration Pattern Checklist -->
			<div class="zero-downtime-box">
				<h4 class="zd-title mono">STAFF PATTERN: ZERO-DOWNTIME EXPAND & CONTRACT</h4>
				<div class="zd-steps">
					<div class="zd-step">
						<span class="step-num mono">PHASE 1 (EXPAND)</span>
						<p class="step-text">Tambahkan kolom baru dengan sifat <code>NULLABLE</code>. Jangan beri default value dinamis berat yang mengunci table lock.</p>
					</div>
					<div class="zd-step">
						<span class="step-num mono">PHASE 2 (DUAL-WRITE)</span>
						<p class="step-text">Deploy kode aplikasi yang menulis ke kolom lama dan kolom baru secara bersamaan.</p>
					</div>
					<div class="zd-step">
						<span class="step-num mono">PHASE 3 (BACKFILL)</span>
						<p class="step-text">Jalankan asynchronous chunked batch worker untuk memigrasikan data masa lalu tanpa lonjakan CPU database.</p>
					</div>
					<div class="zd-step">
						<span class="step-num mono">PHASE 4 (CONTRACT)</span>
						<p class="step-text">Alihkan seluruh pembacaan ke kolom baru, lalu hapus kolom lama secara terpisah.</p>
					</div>
				</div>
			</div>
		</section>

		<!-- Right: Live SQL DDL Preview -->
		<aside class="sql-preview-section">
			<div class="sql-preview-card">
				<div class="sql-card-head">
					<span class="sql-badge mono">{activeDialect.toUpperCase()} DDL MIGRATION</span>
					<span class="sql-counter mono">{tables.length} TABLES GENERATED</span>
				</div>
				<pre class="sql-code-block mono"><code>{generatedSql.up}
{generatedSql.down}</code></pre>
			</div>
		</aside>
	</div>
</div>

<style>
	.tool-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		background: #f8f6f1;
		min-height: 100vh;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.tool-header {
		margin-bottom: 1.5rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
	}

	.header-breadcrumb {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8rem;
		margin-bottom: 1rem;
		color: #64748b;
	}

	.crumb-link {
		color: #64748b;
		text-decoration: none;
	}
	.crumb-link:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}
	.crumb-sep {
		color: #94a3b8;
	}
	.crumb-current {
		font-weight: 600;
		color: #1e3a5f;
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.staff-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.version-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.tool-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0 0.5rem 0;
	}

	.tool-subtitle {
		font-size: 0.95rem;
		color: #475569;
		max-width: 820px;
		line-height: 1.5;
		margin: 0;
	}

	.btn-action {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.6rem 1.2rem;
		border-radius: 4px;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-copy {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
	}
	.btn-copy:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Top Control Bar */
	.top-control-bar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		flex-wrap: wrap;
		margin-bottom: 1.25rem;
	}

	.control-group {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.ctrl-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-pill {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		color: #334155;
		font-size: 0.72rem;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	/* Schema Audit Banner */
	.audit-banner {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #d97706;
		border-radius: 6px;
		padding: 1rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.audit-banner-header {
		margin-bottom: 0.6rem;
	}

	.audit-title {
		font-size: 0.75rem;
		color: #d97706;
		font-weight: 800;
	}

	.audit-items-grid {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.audit-chip {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 0.78rem;
		padding: 0.35rem 0.6rem;
		border-radius: 4px;
	}

	.audit-error { background: #fef2f2; color: #991b1b; }
	.audit-warning { background: #fffbeb; color: #92400e; }
	.audit-tip { background: #f0fdf4; color: #166534; }

	.badge-level {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
		background: rgba(0,0,0,0.06);
	}

	/* Workspace Grid */
	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 480px;
		gap: 1.5rem;
		align-items: start;
	}

	.table-tabs-row {
		display: flex;
		gap: 0.4rem;
		margin-bottom: 0.75rem;
		flex-wrap: wrap;
	}

	.tab-table {
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #475569;
		font-size: 0.78rem;
		padding: 0.4rem 0.8rem;
		border-radius: 4px 4px 0 0;
		cursor: pointer;
		font-weight: 600;
	}
	.tab-table.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	.table-editor-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.table-editor-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
		padding-bottom: 0.75rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.active-tbl-name {
		font-size: 1.1rem;
		color: #1e3a5f;
		margin: 0;
		font-weight: 800;
	}

	.active-tbl-desc {
		font-size: 0.8rem;
		color: #64748b;
		margin: 0.2rem 0 0 0;
	}

	.btn-add-col {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		color: #1e3a5f;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-add-col:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.columns-table-wrapper {
		overflow-x: auto;
	}

	.columns-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.columns-table th {
		text-align: left;
		padding: 0.5rem 0.6rem;
		font-size: 0.68rem;
		color: #64748b;
		border-bottom: 1px solid #e2e8f0;
	}

	.columns-table td {
		padding: 0.5rem 0.6rem;
		border-bottom: 1px solid #f1f5f9;
		vertical-align: middle;
	}

	.input-cell {
		width: 100%;
		padding: 0.3rem 0.5rem;
		border: 1px solid #cbd5e1;
		border-radius: 3px;
		font-size: 0.78rem;
	}

	.select-cell {
		padding: 0.3rem 0.5rem;
		border: 1px solid #cbd5e1;
		border-radius: 3px;
		font-size: 0.78rem;
	}

	.attr-checkboxes {
		display: flex;
		gap: 0.6rem;
	}

	.chk-label {
		display: flex;
		align-items: center;
		gap: 0.2rem;
		font-size: 0.72rem;
		color: #475569;
		cursor: pointer;
	}

	.fk-indicator {
		font-size: 0.72rem;
		color: #2563eb;
		background: #eff6ff;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.fk-none {
		color: #94a3b8;
		font-size: 0.72rem;
	}

	.btn-del-col {
		background: none;
		border: none;
		color: #dc2626;
		cursor: pointer;
		font-weight: 700;
		padding: 0.2rem 0.4rem;
	}
	.btn-del-col:hover {
		background: #fee2e2;
		border-radius: 3px;
	}

	/* Zero-downtime Box */
	.zero-downtime-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.zd-title {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.8rem 0;
	}

	.zd-steps {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 0.8rem;
	}

	.zd-step {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.6rem 0.75rem;
	}

	.step-num {
		font-size: 0.65rem;
		font-weight: 800;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.2rem;
	}

	.step-text {
		font-size: 0.75rem;
		color: #475569;
		margin: 0;
		line-height: 1.4;
	}

	.step-text code {
		background: #e2e8f0;
		padding: 0.1rem 0.3rem;
		border-radius: 2px;
		font-size: 0.72rem;
	}

	/* Right SQL Preview */
	.sql-preview-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
		position: sticky;
		top: 1.5rem;
	}

	.sql-card-head {
		background: #f1f5f9;
		border-bottom: 1px solid #e2e8f0;
		padding: 0.6rem 1rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.sql-badge {
		font-size: 0.7rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.sql-counter {
		font-size: 0.68rem;
		color: #64748b;
	}

	.sql-code-block {
		margin: 0;
		padding: 1rem;
		background: #1e293b;
		color: #f8fafc;
		font-size: 0.76rem;
		line-height: 1.5;
		max-height: 700px;
		overflow-y: auto;
		white-space: pre-wrap;
	}

	@media (max-width: 1024px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
		.zd-steps {
			grid-template-columns: 1fr;
		}
	}
</style>
