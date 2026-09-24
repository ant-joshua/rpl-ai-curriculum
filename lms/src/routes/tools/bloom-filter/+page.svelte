<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let bitArraySize = $state(32); // m
	let numHashFunctions = $state(3); // k
	let elements = $state<string[]>(['alice@example.com', 'admin_key_99', 'token_auth_xyz']);
	let bitArray = $state<number[]>(new Array(32).fill(0));

	let newElementInput = $state('');
	let queryInput = $state('');
	let queryResult = $state<{ found: boolean; falsePositiveCandidate: boolean; checkedBits: number[] } | null>(null);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// 3 Distinct lightweight hash functions for string
	function getHashes(val: string, m: number, k: number): number[] {
		const hashes: number[] = [];
		let h1 = 0;
		for (let i = 0; i < val.length; i++) {
			h1 = (h1 << 5) - h1 + val.charCodeAt(i);
			h1 |= 0;
		}

		let h2 = 5381;
		for (let i = 0; i < val.length; i++) {
			h2 = (h2 << 5) + h2 + val.charCodeAt(i);
			h2 |= 0;
		}

		for (let i = 0; i < k; i++) {
			// Double hashing scheme: hash_i = (h1 + i * h2) % m
			const combined = Math.abs((h1 + i * h2) % m);
			hashes.push(combined);
		}
		return hashes;
	}

	// Recompute bit array
	function rebuildFilter() {
		const freshBits = new Array(bitArraySize).fill(0);
		elements.forEach((elem) => {
			const idxs = getHashes(elem, bitArraySize, numHashFunctions);
			idxs.forEach((idx) => {
				freshBits[idx] = 1;
			});
		});
		bitArray = freshBits;
	}

	// Mathematical theoretical false positive rate: (1 - e^(-kn/m))^k
	let theoreticalFpRate = $derived.by(() => {
		const n = elements.length;
		const m = bitArraySize;
		const k = numHashFunctions;
		if (n === 0) return 0;
		const exponent = (-k * n) / m;
		const p = Math.pow(1 - Math.exp(exponent), k);
		return Math.min(100, Math.round(p * 1000) / 10);
	});

	let optimalK = $derived.by(() => {
		const n = elements.length;
		const m = bitArraySize;
		if (n === 0) return 3;
		const opt = Math.round((m / n) * Math.LN2);
		return Math.max(1, Math.min(8, opt));
	});

	let setBitsCount = $derived(bitArray.filter((b) => b === 1).length);

	function addElement() {
		const trimmed = newElementInput.trim();
		if (!trimmed) {
			toast.warning('Masukkan string elemen terlebih dahulu.');
			return;
		}
		if (elements.includes(trimmed)) {
			toast.info('Elemen sudah terdaftar dalam Bloom Filter.');
			return;
		}

		elements = [...elements, trimmed];
		newElementInput = '';
		rebuildFilter();
		toast.success(`Elemen "${trimmed}" berhasil di-hash ke dalam bit array.`);
	}

	function removeAll() {
		elements = [];
		queryResult = null;
		rebuildFilter();
		toast.info('Bloom Filter dibersihkan.');
	}

	function testQuery() {
		const trimmed = queryInput.trim();
		if (!trimmed) {
			toast.warning('Ketik elemen yang ingin diperiksa.');
			return;
		}

		const bitIndices = getHashes(trimmed, bitArraySize, numHashFunctions);
		const allBitsSet = bitIndices.every((idx) => bitArray[idx] === 1);
		const actuallyPresent = elements.includes(trimmed);

		queryResult = {
			found: allBitsSet,
			falsePositiveCandidate: allBitsSet && !actuallyPresent,
			checkedBits: bitIndices,
		};

		if (!allBitsSet) {
			toast.success(`Pasti TIDAK ADA (100% No False Negative). Query DB di-skip!`);
		} else if (actuallyPresent) {
			toast.info(`Mungkin ADA (True Positive). Key memang ada di dataset.`);
		} else {
			toast.error(`FALSE POSITIVE terdeteksi! Semua bit bernilai 1 karena tabrakan hash.`);
		}
	}

	// Initialize
	rebuildFilter();
</script>

<svelte:head>
	<title>Bloom Filter & Probabilistic Indexing Sandbox | NextWork</title>
</svelte:head>

<div class="bf-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔍 PROBABILISTIC DATA STRUCTURES & CACHING</div>
	</div>

	<header class="header">
		<div class="header-pre">SPACE-EFFICIENT MEMBERSHIP CHECK · BURTON HOWARD BLOOM</div>
		<h1 class="page-title">Bloom Filter & Cache Penetration Sandbox</h1>
		<p class="page-subtitle">
			Cegah <em>Cache Penetration</em> dan query database sia-sia menggunakan struktur data probabilistik hemat memori. Pahami bukti matematis <strong>Zero False Negatives</strong> vs <strong>False Positive Tradeoff</strong>.
		</p>
	</header>

	<!-- Metrics Ribbon -->
	<div class="metrics-ribbon">
		<div class="metric-box">
			<div class="m-lbl">Bit Vector Size (m)</div>
			<div class="m-val mono">{bitArraySize} Bits</div>
		</div>
		<div class="metric-box">
			<div class="m-lbl">Hash Functions (k)</div>
			<div class="m-val mono">{numHashFunctions} Fungsi (Opt: {optimalK})</div>
		</div>
		<div class="metric-box">
			<div class="m-lbl">Indexed Keys (n)</div>
			<div class="m-val mono">{elements.length} Keys</div>
		</div>
		<div class="metric-box">
			<div class="m-lbl">Bit Saturation</div>
			<div class="m-val mono">{setBitsCount}/{bitArraySize} ({Math.round((setBitsCount / bitArraySize) * 100)}%)</div>
		</div>
		<div class="metric-box">
			<div class="m-lbl">P(False Positive)</div>
			<div class="m-val mono" class:fp-warn={theoreticalFpRate > 15}>{theoreticalFpRate}%</div>
		</div>
	</div>

	<!-- Bit Array Visualizer Grid -->
	<div class="bit-card">
		<div class="bit-card-head">
			<h3 class="card-title">Memory Bit Array (0 / 1 Representation)</h3>
			<div class="legend-row">
				<span class="legend-item"><span class="sq sq-0"></span> 0 (Unset)</span>
				<span class="legend-item"><span class="sq sq-1"></span> 1 (Set)</span>
				<span class="legend-item"><span class="sq sq-chk"></span> Checked Query Bit</span>
			</div>
		</div>

		<div class="bits-grid">
			{#each bitArray as bit, idx}
				{@const isChecked = queryResult?.checkedBits.includes(idx)}
				<div
					class="bit-cell"
					class:cell-set={bit === 1}
					class:cell-checked={isChecked}
					title="Index #{idx}: Bit={bit}"
				>
					<span class="bit-num mono">{idx}</span>
					<span class="bit-val mono">{bit}</span>
				</div>
			{/each}
		</div>
	</div>

	<div class="main-grid">
		<!-- Left: Insert Element & Configuration -->
		<div class="ctrl-card">
			<h3 class="card-title">➕ Masukkan Data Baru ke Filter</h3>

			<form
				class="input-row"
				onsubmit={(e) => {
					e.preventDefault();
					addElement();
				}}
			>
				<input
					type="text"
					class="txt-input mono"
					placeholder="Contoh: user_id:9281 atau /api/secret"
					bind:value={newElementInput}
				/>
				<button type="submit" class="btn-add">Insert Key</button>
			</form>

			<div class="elem-list-box">
				<div class="elem-list-head">
					<span>Daftar Key Terdaftar ({elements.length}):</span>
					{#if elements.length > 0}
						<button type="button" class="btn-clear" onclick={removeAll}>Hapus Semua</button>
					{/if}
				</div>
				<div class="keys-list">
					{#each elements as el}
						{@const hashes = getHashes(el, bitArraySize, numHashFunctions)}
						<div class="key-item">
							<span class="key-name mono">{el}</span>
							<span class="key-bits mono">Bits: [{hashes.join(', ')}]</span>
						</div>
					{/each}
					{#if elements.length === 0}
						<div class="no-keys">Belum ada key yang dimasukkan. Filter kosong.</div>
					{/if}
				</div>
			</div>
		</div>

		<!-- Right: Membership Query Tester -->
		<div class="query-card">
			<h3 class="card-title">🔎 Uji Eksistensi Key (Membership Query)</h3>

			<form
				class="input-row"
				onsubmit={(e) => {
					e.preventDefault();
					testQuery();
				}}
			>
				<input
					type="text"
					class="txt-input mono"
					placeholder="Ketik string yang ingin dicek..."
					bind:value={queryInput}
				/>
				<button type="submit" class="btn-query">Cek Keberadaan</button>
			</form>

			{#if queryResult}
				<div
					class="result-banner"
					class:res-definitely-no={!queryResult.found}
					class:res-probably-yes={queryResult.found && !queryResult.falsePositiveCandidate}
					class:res-false-positive={queryResult.falsePositiveCandidate}
				>
					<div class="res-title">
						{#if !queryResult.found}
							🟢 DEFINITELY NOT IN SET (100% PASTI TIDAK ADA)
						{:else if queryResult.falsePositiveCandidate}
							🔴 FALSE POSITIVE TERDETEKSI!
						{:else}
							🟡 PROBABLY IN SET (KEMUNGKINAN ADA)
						{/if}
					</div>
					<p class="res-desc">
						{#if !queryResult.found}
							Salah satu atau lebih bit target bernilai <strong>0</strong>. Secara matematis dijamin elemen tidak pernah di-insert. <strong>Query database disk mahal dicegah!</strong>
						{:else if queryResult.falsePositiveCandidate}
							Semua bit target bernilai <strong>1</strong> karena tabrakan hash dari elemen lain, padahal key tidak ada di dataset! Query DB tetap dijalankan tapi terhindar dari 99% miss lainnya.
						{:else}
							Semua bit target bernilai <strong>1</strong> dan elemen memang terdaftar dalam dataset.
						{/if}
					</p>
					<div class="res-meta mono">
						Checked Bit Indices: [{queryResult.checkedBits.join(', ')}]
					</div>
				</div>
			{:else}
				<div class="query-guide">
					<div class="guide-title">Bagaimana Bloom Filter Bekerja?</div>
					<ul class="guide-list">
						<li><strong>Jika query bernilai 0 pada salah satu bit:</strong> 100% Pasti TIDAK ADA. Nol false negatives.</li>
						<li><strong>Jika semua bit bernilai 1:</strong> Kemungkinan besar ADA, atau false positive akibat saturasi array.</li>
					</ul>
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.bf-page {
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

	.metrics-ribbon {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(180px, 1fr));
		gap: 0.85rem;
		margin-bottom: 1.5rem;
	}

	.metric-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
	}

	.m-lbl {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		margin-bottom: 0.25rem;
		text-transform: uppercase;
	}

	.m-val {
		font-size: 1.05rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.fp-warn { color: #a63d40; }

	.bit-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.bit-card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.legend-row {
		display: flex;
		gap: 1rem;
		font-size: 0.75rem;
		color: #4a5568;
	}

	.legend-item {
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}

	.sq { width: 12px; height: 12px; border-radius: 2px; }
	.sq-0 { background: #edf2f7; border: 1px solid #cbd5e0; }
	.sq-1 { background: #1e3a5f; }
	.sq-chk { background: #b8860b; }

	.bits-grid {
		display: grid;
		grid-template-columns: repeat(16, 1fr);
		gap: 0.35rem;
	}

	@media (max-width: 768px) {
		.bits-grid {
			grid-template-columns: repeat(8, 1fr);
		}
	}

	.bit-cell {
		background: #edf2f7;
		border: 1px solid #cbd5e0;
		border-radius: 4px;
		padding: 0.4rem 0.2rem;
		text-align: center;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.bit-num { font-size: 0.62rem; color: #a0aec0; }
	.bit-val { font-size: 0.85rem; font-weight: 800; color: #4a5568; }

	.bit-cell.cell-set {
		background: #1e3a5f;
		border-color: #1e3a5f;
	}
	.bit-cell.cell-set .bit-val { color: #ffffff; }
	.bit-cell.cell-set .bit-num { color: #94a3b8; }

	.bit-cell.cell-checked {
		border-color: #b8860b;
		box-shadow: 0 0 0 2px #fef3c7;
	}

	.main-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.ctrl-card, .query-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.input-row {
		display: flex;
		gap: 0.5rem;
		margin: 1rem 0 1.25rem;
	}

	.txt-input {
		flex: 1;
		padding: 0.55rem 0.75rem;
		font-size: 0.8rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
	}

	.btn-add {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-query {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.elem-list-box {
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.elem-list-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.6rem;
	}

	.btn-clear {
		background: none;
		border: none;
		font-size: 0.7rem;
		color: #a63d40;
		cursor: pointer;
	}

	.keys-list {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		max-height: 180px;
		overflow-y: auto;
	}

	.key-item {
		display: flex;
		justify-content: space-between;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.6rem;
		font-size: 0.75rem;
	}

	.key-name { font-weight: 700; color: #1e3a5f; }
	.key-bits { color: #718096; font-size: 0.7rem; }

	.no-keys {
		font-size: 0.75rem;
		color: #a0aec0;
		font-style: italic;
		text-align: center;
		padding: 1rem;
	}

	.result-banner {
		border-radius: 6px;
		padding: 1rem;
		border: 1px solid;
	}

	.res-definitely-no { background: #f0fdf4; border-color: #86efac; color: #166534; }
	.res-probably-yes { background: #fefce8; border-color: #fde047; color: #854d0e; }
	.res-false-positive { background: #fef2f2; border-color: #fca5a5; color: #991b1b; }

	.res-title {
		font-size: 0.85rem;
		font-weight: 800;
		margin-bottom: 0.35rem;
	}

	.res-desc {
		font-size: 0.78rem;
		line-height: 1.45;
		margin: 0 0 0.5rem;
	}

	.res-meta {
		font-size: 0.72rem;
		opacity: 0.85;
	}

	.query-guide {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		font-size: 0.78rem;
		color: #4a5568;
	}

	.guide-title {
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.guide-list {
		margin: 0;
		padding-left: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.mono { font-family: monospace; }
</style>
