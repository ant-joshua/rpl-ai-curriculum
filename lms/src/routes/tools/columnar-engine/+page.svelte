<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'storage-layout' | 'compression' | 'vectorized-simd';
	let activeTab = $state<ActiveTab>('storage-layout');

	interface OrderRow {
		orderId: number;
		customerId: number;
		country: string;
		status: 'PAID' | 'PENDING' | 'REFUNDED';
		amountUsd: number;
	}

	const dataset: OrderRow[] = [
		{ orderId: 101, customerId: 9001, country: 'ID', status: 'PAID', amountUsd: 150 },
		{ orderId: 102, customerId: 9002, country: 'ID', status: 'PAID', amountUsd: 220 },
		{ orderId: 103, customerId: 9003, country: 'SG', status: 'PENDING', amountUsd: 85 },
		{ orderId: 104, customerId: 9004, country: 'SG', status: 'PAID', amountUsd: 410 },
		{ orderId: 105, customerId: 9005, country: 'MY', status: 'PAID', amountUsd: 95 },
		{ orderId: 106, customerId: 9006, country: 'ID', status: 'REFUNDED', amountUsd: 310 },
	];

	// TAB 1: Query simulation
	let simulatedQuery = $state('SELECT SUM(amountUsd) FROM orders WHERE country = \'ID\'');

	let rowStoreBytesRead = $derived(dataset.length * 64); // ~64 bytes per full row
	let colStoreBytesRead = $derived(dataset.length * (4 + 2)); // Only amount (4B) + country (2B)

	// TAB 2: Compression
	let rawCountries = dataset.map((d) => d.country);
	let rawStatuses = dataset.map((d) => d.status);

	// RLE compression generator
	function computeRle(arr: string[]): { val: string; count: number }[] {
		const res: { val: string; count: number }[] = [];
		if (arr.length === 0) return res;
		let curr = arr[0];
		let count = 1;
		for (let i = 1; i < arr.length; i++) {
			if (arr[i] === curr) {
				count++;
			} else {
				res.push({ val: curr, count });
				curr = arr[i];
				count = 1;
			}
		}
		res.push({ val: curr, count });
		return res;
	}

	let rleStatuses = $derived(computeRle(rawStatuses));

	// TAB 3: SIMD Execution
	let totalSumResult = $derived(
		dataset.filter((d) => d.country === 'ID').reduce((acc, curr) => acc + curr.amountUsd, 0)
	);
</script>

<svelte:head>
	<title>Columnar Engine & Vectorized OLAP | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🧊 COLUMNAR STORAGE · CLICKHOUSE · PARQUET · SIMD VECTORIZATION</div>
	</div>

	<header class="header">
		<div class="header-pre">DATA WAREHOUSING · OLAP INTERNALS · HIGH-THROUGHPUT ANALYTICS</div>
		<h1 class="page-title">Columnar Engine & Vectorized OLAP Lab</h1>
		<p class="page-subtitle">
			Mekanika internal database analitik (<strong>ClickHouse, DuckDB, Snowflake, Apache Parquet</strong>): perbandingan fisik disk <em>Row-Store</em> vs <em>Column-Store</em>, kompresi <strong>Run-Length Encoding (RLE)</strong>, dan pemrosesan data secepat kilat dengan <strong>Vectorized SIMD Execution</strong>.
		</p>
	</header>

	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'storage-layout'}
			onclick={() => activeTab = 'storage-layout'}
		>
			📊 1. Row-Store vs Column-Store Disk Layout
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'compression'}
			onclick={() => activeTab = 'compression'}
		>
			🗜️ 2. Run-Length (RLE) & Dictionary Encoding
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'vectorized-simd'}
			onclick={() => activeTab = 'vectorized-simd'}
		>
			⚡ 3. Volcano Iterator vs Vectorized SIMD
		</button>
	</div>

	<!-- TAB 1: ROW VS COLUMN STORE -->
	{#if activeTab === 'storage-layout'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">💾 Disk Block Traversal: Row-Oriented vs Column-Oriented</h3>
					<span class="badge-accent">OLTP VS OLAP</span>
				</div>
				<p class="card-desc">
					Query Analitik: <code class="query-code">{simulatedQuery}</code>
				</p>

				<div class="compare-disk-grid">
					<!-- Row-Store Block -->
					<div class="disk-col">
						<div class="col-head">
							<span class="col-title">Row-Store (PostgreSQL / MySQL)</span>
							<span class="col-stat mono">I/O: {rowStoreBytesRead} Bytes</span>
						</div>
						<p class="col-p">
							Tiap tuple disimpan berurutan di disk. Untuk menghitung <code>SUM(amount)</code>, disk controller terpaksa membaca seluruh kolom lain yang tidak dibutuhkan (<code>order_id</code>, <code>customer_id</code>, <code>status</code>).
						</p>
						<div class="byte-stream mono">
							{#each dataset as row}
								<div class="row-tuple">
									<span class="dim">({row.orderId}, {row.customerId},</span>
									<span class="highlight-filter">'{row.country}'</span>,
									<span class="dim">'{row.status}',</span>
									<span class="highlight-metric">${row.amountUsd}</span>)
								</div>
							{/each}
						</div>
					</div>

					<!-- Column-Store Block -->
					<div class="disk-col">
						<div class="col-head">
							<span class="col-title">Column-Store (ClickHouse / Parquet)</span>
							<span class="col-stat stat-green mono">I/O: {colStoreBytesRead} Bytes (75% Less I/O!)</span>
						</div>
						<p class="col-p">
							Tiap kolom disimpan dalam file/blok terpisah di disk. Mesin hanya membaca blok kolom <code>country</code> dan <code>amountUsd</code>. Kolom lain diabaikan 100% tanpa menyentuh disk I/O.
						</p>
						<div class="col-stream mono">
							<div class="col-block block-active">
								<span class="col-label">Kolom 'country' [File 1]:</span>
								<span>[{dataset.map((d) => `'${d.country}'`).join(', ')}]</span>
							</div>
							<div class="col-block block-active">
								<span class="col-label">Kolom 'amountUsd' [File 2]:</span>
								<span>[{dataset.map((d) => `$${d.amountUsd}`).join(', ')}]</span>
							</div>
							<div class="col-block block-skipped">
								<span class="col-label">Kolom 'customerId' [SKIPPED]:</span>
								<span>(0 disk reads)</span>
							</div>
							<div class="col-block block-skipped">
								<span class="col-label">Kolom 'status' [SKIPPED]:</span>
								<span>(0 disk reads)</span>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: COMPRESSION -->
	{#if activeTab === 'compression'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🗜️ Column-Oriented Compression: Run-Length (RLE) & Dictionary</h3>
					<span class="badge-accent">CLICKHOUSE CODEC</span>
				</div>
				<p class="card-desc">
					Karena data dalam 1 kolom memiliki tipe data yang sama persis dan sering berulang, kompresi columnar mencapai rasio <strong>5x hingga 10x</strong> lebih hemat dibanding row-store.
				</p>

				<div class="compress-grid">
					<!-- RLE Block -->
					<div class="comp-box">
						<h4 class="box-title">1. Run-Length Encoding (RLE)</h4>
						<p class="box-desc">
							Deretan nilai identik yang berurutan disimpan sebagai pasangan <code>(value, count)</code>.
						</p>

						<div class="stream-demo mono">
							<div class="stream-row">
								<span class="stream-lbl">Raw Column Values:</span>
								<span class="stream-vals">[{rawStatuses.join(', ')}]</span>
							</div>
							<div class="stream-row">
								<span class="stream-lbl">RLE Compressed Format:</span>
								<span class="stream-vals val-highlight">
									[{rleStatuses.map((r) => `('${r.val}', ${r.count})`).join(', ')}]
								</span>
							</div>
						</div>
					</div>

					<!-- Dictionary Encoding Block -->
					<div class="comp-box">
						<h4 class="box-title">2. Dictionary / Bitmap Encoding</h4>
						<p class="box-desc">
							String dengan kardinalitas rendah dipetakan ke integer 1-byte atau bit array.
						</p>

						<div class="stream-demo mono">
							<div class="stream-row">
								<span class="stream-lbl">Dictionary Mapping:</span>
								<span class="stream-vals">0: 'PAID', 1: 'PENDING', 2: 'REFUNDED'</span>
							</div>
							<div class="stream-row">
								<span class="stream-lbl">Encoded Bitstream:</span>
								<span class="stream-vals val-highlight">[0, 0, 1, 0, 0, 2] (Hanya butuh 2 bits/row!)</span>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 3: VECTORIZED SIMD -->
	{#if activeTab === 'vectorized-simd'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">⚡ Execution Models: Volcano Iterator vs Vectorized SIMD</h3>
					<span class="badge-accent">AVX-512 / NEON VECTORIZATION</span>
				</div>
				<p class="card-desc">
					Bagaimana CPU mengeksekusi perhitungan analitik pada 10.000.000 data:
				</p>

				<div class="exec-grid">
					<div class="exec-card">
						<h4 class="exec-title">Volcano Iterator (Tuple-at-a-time)</h4>
						<p class="exec-p">
							Dipakai database klasik: memanggil <code>next()</code> fungsi virtual untuk tiap tuple baris. Menimbulkan overhead function call branching yang tinggi dan <em>CPU instruction cache miss</em> konstan.
						</p>
						<div class="code-box mono">
							for each row in table:<br />
							&nbsp;&nbsp;tuple = scan.next()<br />
							&nbsp;&nbsp;if filter.eval(tuple):<br />
							&nbsp;&nbsp;&nbsp;&nbsp;agg.accumulate(tuple)
						</div>
					</div>

					<div class="exec-card">
						<h4 class="exec-title">Vectorized Execution (Chunk-at-a-time)</h4>
						<p class="exec-p">
							Dipakai DuckDB / ClickHouse: memproses array berisi 1024 data sekaligus dalam CPU L1 Cache menggunakan instruksi <strong>SIMD (Single Instruction Multiple Data)</strong>.
						</p>
						<div class="code-box mono">
							// SIMD CPU registers process 8 floats at once:<br />
							__m256 v_amount = _mm256_load_ps(&amounts[i]);<br />
							__m256 v_mask = _mm256_cmpeq_ps(v_country, v_target);<br />
							v_sum = _mm256_add_ps(v_sum, _mm256_and_ps(v_amount, v_mask));
						</div>
					</div>
				</div>

				<div class="res-bar mono">
					<span>HASIL AGREGASI SIMULASI (WHERE country = 'ID'):</span>
					<strong class="sum-val">${totalSumResult} USD</strong>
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

	.query-code {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		color: #1e3a5f;
		font-weight: 700;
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

	/* TAB 1 */
	.compare-disk-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.compare-disk-grid { grid-template-columns: 1fr; }
	}

	.disk-col {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.col-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.col-title { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; }
	.col-stat { font-size: 0.72rem; font-weight: 700; color: #dc2626; }
	.stat-green { color: #16a34a; }

	.col-p { font-size: 0.75rem; color: #4a5568; margin: 0; line-height: 1.4; }

	.byte-stream, .col-stream {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem;
		border-radius: 6px;
		font-size: 0.72rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.dim { color: #64748b; }
	.highlight-filter { color: #facc15; font-weight: 700; }
	.highlight-metric { color: #4ade80; font-weight: 700; }

	.col-block {
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.block-active { background: #334155; border-left: 3px solid #4ade80; }
	.block-skipped { opacity: 0.4; }
	.col-label { color: #94a3b8; font-size: 0.65rem; font-weight: 700; }

	/* TAB 2 */
	.compress-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.compress-grid { grid-template-columns: 1fr; }
	}

	.comp-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.box-title { font-size: 0.9rem; font-weight: 800; color: #1e3a5f; margin: 0; }
	.box-desc { font-size: 0.75rem; color: #4a5568; margin: 0; line-height: 1.4; }

	.stream-demo {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem;
		border-radius: 6px;
		font-size: 0.72rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.stream-row { display: flex; flex-direction: column; gap: 0.2rem; }
	.stream-lbl { font-size: 0.65rem; color: #94a3b8; font-weight: 700; }
	.val-highlight { color: #38bdf8; font-weight: 700; }

	/* TAB 3 */
	.exec-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
		margin-bottom: 1.25rem;
	}

	@media (max-width: 800px) {
		.exec-grid { grid-template-columns: 1fr; }
	}

	.exec-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.exec-title { font-size: 0.88rem; font-weight: 800; color: #1e3a5f; margin: 0; }
	.exec-p { font-size: 0.75rem; color: #4a5568; margin: 0; line-height: 1.4; }

	.code-box {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.75rem;
		border-radius: 6px;
		font-size: 0.72rem;
		line-height: 1.4;
	}

	.res-bar {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
		border-radius: 6px;
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.sum-val { font-size: 1.25rem; color: #16a34a; font-weight: 800; }
	.mono { font-family: monospace; }
</style>
