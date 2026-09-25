<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'lsm-tree' | 'inverted-index';
	let activeTab = $state<ActiveTab>('lsm-tree');

	// ==========================================
	// TAB 1: LSM-TREE ENGINE (RocksDB / Cassandra)
	// ==========================================
	interface KVPair {
		key: string;
		value: string;
		tombstone?: boolean;
	}

	let inputKey = $state('user:103');
	let inputValue = $state('Citra');

	let memtable = $state<KVPair[]>([
		{ key: 'user:101', value: 'Ant Joshua' },
		{ key: 'user:102', value: 'Budi Santoso' },
	]);

	let sstableL0 = $state<KVPair[]>([
		{ key: 'user:090', value: 'Old Value A' },
		{ key: 'user:095', value: 'Old Value B' },
	]);

	let sstableL1 = $state<KVPair[]>([
		{ key: 'user:001', value: 'Alpha' },
		{ key: 'user:050', value: 'Beta' },
	]);

	function insertToMemtable() {
		if (!inputKey.trim()) return;
		// Insert and sort alphabetically by key (SkipList / Red-Black Tree in RAM)
		const existingIdx = memtable.findIndex((x) => x.key === inputKey);
		if (existingIdx >= 0) {
			memtable[existingIdx].value = inputValue;
		} else {
			memtable.push({ key: inputKey, value: inputValue });
			memtable.sort((a, b) => a.key.localeCompare(b.key));
		}
		addToast(`Key ${inputKey} ditulis ke WAL (Disk Append O(1)) & MemTable (RAM)!`, 'success');

		// Auto-flush when Memtable reaches 4 items
		if (memtable.length >= 4) {
			flushMemtableToSSTable();
		}
	}

	function flushMemtableToSSTable() {
		if (memtable.length === 0) return;
		sstableL0 = [...sstableL0, ...memtable];
		memtable = [];
		addToast('MemTable penuh! Flushed secara sequential menjadi immutable SSTable L0 di disk.', 'info');
	}

	function triggerCompaction() {
		if (sstableL0.length === 0) {
			addToast('SSTable L0 kosong, tidak butuh compaction.', 'info');
			return;
		}
		// Merge sort L0 into L1 and eliminate duplicate/tombstone keys
		const combined = [...sstableL1, ...sstableL0];
		const map = new Map<string, string>();
		combined.forEach((item) => {
			map.set(item.key, item.value);
		});
		sstableL1 = Array.from(map.entries())
			.map(([key, value]) => ({ key, value }))
			.sort((a, b) => a.key.localeCompare(b.key));
		sstableL0 = [];
		addToast('Leveled Compaction selesai! Menghapus stale keys & menyatukan SSTable L1 yang terurut.', 'success');
	}

	// ==========================================
	// TAB 2: INVERTED INDEX & BM25 SEARCH ENGINE
	// ==========================================
	interface DocumentItem {
		id: number;
		title: string;
		body: string;
	}

	const corpus: DocumentItem[] = [
		{
			id: 1,
			title: 'Raft Distributed Consensus in Kubernetes',
			body: 'Raft consensus algorithm ensures distributed leader election and replicated log consistency across cluster nodes in etcd.',
		},
		{
			id: 2,
			title: 'PostgreSQL B-Tree and LSM-Tree Storage Engines',
			body: 'Relational database uses B-Tree indexes for fast range queries, while log structured merge trees optimize write heavy throughput.',
		},
		{
			id: 3,
			title: 'Kafka Partitioning and Log Streaming',
			body: 'Distributed message broker like Kafka streams event logs using partitioned append only commit logs for fault tolerant replay.',
		},
		{
			id: 4,
			title: 'Redis In-Memory Key Value Store and PubSub',
			body: 'Redis stores in memory key value data structures with millisecond latency and supports pubsub broadcast messaging across microservices.',
		},
	];

	let searchQuery = $state('distributed consensus raft');

	// Inverted index build
	interface Posting {
		docId: number;
		freq: number;
	}

	const stopWords = new Set(['in', 'and', 'the', 'for', 'of', 'with', 'like', 'across', 'while']);

	function tokenize(text: string): string[] {
		return text
			.toLowerCase()
			.replace(/[^a-z0-9\s-]/g, '')
			.split(/\s+/)
			.filter((t) => t.length > 2 && !stopWords.has(t));
	}

	let invertedIndex = $derived.by(() => {
		const index: Record<string, Posting[]> = {};
		corpus.forEach((doc) => {
			const tokens = tokenize(`${doc.title} ${doc.body}`);
			const tokenFreq: Record<string, number> = {};
			tokens.forEach((t) => {
				tokenFreq[t] = (tokenFreq[t] || 0) + 1;
			});

			Object.entries(tokenFreq).forEach(([term, freq]) => {
				if (!index[term]) index[term] = [];
				index[term].push({ docId: doc.id, freq });
			});
		});
		return index;
	});

	// BM25 Score calculation
	interface SearchResult {
		doc: DocumentItem;
		score: number;
		matchedTerms: string[];
	}

	let searchResults = $derived.by(() => {
		const queryTerms = tokenize(searchQuery);
		if (queryTerms.length === 0) return [];

		const N = corpus.length;
		const k1 = 1.2;
		const b = 0.75;
		const docLengths = corpus.map((d) => tokenize(`${d.title} ${d.body}`).length);
		const avgdl = docLengths.reduce((a, b) => a + b, 0) / N;

		const scores: Record<number, { score: number; terms: string[] }> = {};

		queryTerms.forEach((term) => {
			const postings = invertedIndex[term] || [];
			const df = postings.length;
			if (df === 0) return;

			// Lucene BM25 IDF formula: log(1 + (N - df + 0.5) / (df + 0.5))
			const idf = Math.log(1 + (N - df + 0.5) / (df + 0.5));

			postings.forEach((p) => {
				const docLen = docLengths[p.docId - 1];
				const tf = p.freq;
				const tfNorm = (tf * (k1 + 1)) / (tf + k1 * (1 - b + (b * docLen) / avgdl));
				const termScore = idf * tfNorm;

				if (!scores[p.docId]) {
					scores[p.docId] = { score: 0, terms: [] };
				}
				scores[p.docId].score += termScore;
				scores[p.docId].terms.push(term);
			});
		});

		const results: SearchResult[] = Object.entries(scores).map(([docIdStr, val]) => ({
			doc: corpus.find((d) => d.id === Number(docIdStr))!,
			score: Math.round(val.score * 100) / 100,
			matchedTerms: val.terms,
		}));

		return results.sort((a, b) => b.score - a.score);
	});
</script>

<svelte:head>
	<title>Storage Engine: LSM-Tree vs B-Tree & Inverted Index | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔍 LSM-TREE · SSTABLE · COMPACTION · LUCENE BM25</div>
	</div>

	<header class="header">
		<div class="header-pre">DATABASE INTERNALS · WRITE PATH · FULL-TEXT SEARCH RELEVANCE</div>
		<h1 class="page-title">Storage Engine & Search Indexer Lab</h1>
		<p class="page-subtitle">
			Bedah mekanisme penyimpanan data tingkat rendah: visualisasi write path <strong>LSM-Tree</strong> (MemTable $\to$ SSTables $\to$ Leveled Compaction) yang dipakai RocksDB/Cassandra/ClickHouse, serta struktur <strong>Inverted Index & BM25 Scoring</strong> seperti di Elasticsearch/Lucene.
		</p>
	</header>

	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'lsm-tree'}
			onclick={() => activeTab = 'lsm-tree'}
		>
			🌲 1. LSM-Tree & Leveled Compaction
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'inverted-index'}
			onclick={() => activeTab = 'inverted-index'}
		>
			🔎 2. Inverted Index & Lucene BM25 Scorer
		</button>
	</div>

	<!-- TAB 1: LSM TREE -->
	{#if activeTab === 'lsm-tree'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🌲 LSM-Tree Write Path (Sequential I/O vs Random I/O)</h3>
					<span class="badge-accent">ROCKSDB / CASSANDRA / CLICKHOUSE</span>
				</div>
				<p class="card-desc">
					B-Tree melakukan random disk I/O in-place yang lambat pada write-heavy load. LSM-Tree menulis data secara sequential ke <strong>Write-Ahead Log (WAL)</strong> dan <strong>MemTable (RAM)</strong>. Saat MemTable penuh, data di-flush menjadi file <strong>SSTable immutable</strong>, lalu disatukan berkala via <strong>Compaction</strong>.
				</p>

				<!-- Controls -->
				<div class="lsm-controls">
					<div class="input-form">
						<input type="text" class="input-text mono" bind:value={inputKey} placeholder="Key (e.g. user:103)" />
						<input type="text" class="input-text mono" bind:value={inputValue} placeholder="Value (e.g. Citra)" />
						<button type="button" class="btn-lsm btn-primary" onclick={insertToMemtable}>
							✍️ Put(Key, Value)
						</button>
						<button type="button" class="btn-lsm btn-secondary" onclick={flushMemtableToSSTable}>
							💾 Force Flush to L0
						</button>
						<button type="button" class="btn-lsm btn-compaction" onclick={triggerCompaction}>
							🧹 Run Leveled Compaction
						</button>
					</div>
				</div>

				<!-- Visual Pipeline -->
				<div class="pipeline-grid">
					<!-- Memtable -->
					<div class="pipe-col">
						<div class="pipe-head">
							<span class="pipe-title">1. MemTable (RAM)</span>
							<span class="pipe-sub mono">{memtable.length}/4 keys</span>
						</div>
						<div class="box-ram mono">
							{#if memtable.length === 0}
								<div class="empty-txt">MemTable kosong (Ready for write)</div>
							{:else}
								{#each memtable as item}
									<div class="kv-item">
										<span class="k-val">{item.key}:</span>
										<span class="v-val">"{item.value}"</span>
									</div>
								{/each}
							{/if}
						</div>
					</div>

					<!-- SSTable L0 -->
					<div class="pipe-col">
						<div class="pipe-head">
							<span class="pipe-title">2. SSTable Level 0 (Disk)</span>
							<span class="pipe-sub mono">{sstableL0.length} keys</span>
						</div>
						<div class="box-disk mono">
							{#if sstableL0.length === 0}
								<div class="empty-txt">Tidak ada file SSTable L0</div>
							{:else}
								{#each sstableL0 as item}
									<div class="kv-item">
										<span class="k-val">{item.key}:</span>
										<span class="v-val">"{item.value}"</span>
									</div>
								{/each}
							{/if}
						</div>
					</div>

					<!-- SSTable L1 (Compacted) -->
					<div class="pipe-col">
						<div class="pipe-head">
							<span class="pipe-title">3. SSTable Level 1 (Sorted & Compacted)</span>
							<span class="pipe-sub mono">{sstableL1.length} keys</span>
						</div>
						<div class="box-disk-l1 mono">
							{#if sstableL1.length === 0}
								<div class="empty-txt">SSTable L1 kosong</div>
							{:else}
								{#each sstableL1 as item}
									<div class="kv-item">
										<span class="k-val">{item.key}:</span>
										<span class="v-val">"{item.value}"</span>
									</div>
								{/each}
							{/if}
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: INVERTED INDEX -->
	{#if activeTab === 'inverted-index'}
		<div class="tab-content">
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🔎 Inverted Index & Lucene BM25 Full-Text Search</h3>
					<span class="badge-accent">ELASTICSEARCH / APACHE LUCENE</span>
				</div>
				<p class="card-desc">
					Pencarian full-text tidak menggunakan <code>LIKE %keyword%</code> (Full Table Scan). Dokumen diparsing menjadi tokens yang dipetakan ke <strong>Posting List</strong>. Skor relevansi dihitung menggunakan algoritma standar industri <strong>Okapi BM25</strong>.
				</p>

				<!-- Search Input -->
				<div class="search-bar-wrap">
					<label class="lbl">Ketik Query Pencarian (Full-Text Query):</label>
					<div class="search-input-row">
						<input type="text" class="input-text search-input mono" bind:value={searchQuery} placeholder="e.g. distributed consensus raft" />
					</div>
				</div>

				<div class="search-grid">
					<!-- Ranked Results -->
					<div class="results-col">
						<h4 class="sub-head mono">RANKED RESULTS (BM25 SCORE):</h4>
						{#if searchResults.length === 0}
							<div class="empty-box">Tidak ada dokumen yang cocok dengan kata kunci.</div>
						{:else}
							<div class="res-list">
								{#each searchResults as res, idx}
									<div class="res-card">
										<div class="res-header">
											<span class="res-rank mono">#{idx + 1}</span>
											<span class="res-title">{res.doc.title}</span>
											<span class="res-score mono">BM25: {res.score}</span>
										</div>
										<p class="res-body">{res.doc.body}</p>
										<div class="res-matched mono">Matched: {res.matchedTerms.join(', ')}</div>
									</div>
								{/each}
							</div>
						{/if}
					</div>

					<!-- Inverted Index Inspector -->
					<div class="index-col">
						<h4 class="sub-head mono">POSTING LIST (Sample Terms):</h4>
						<div class="index-box mono">
							{#each Object.entries(invertedIndex).slice(0, 10) as [term, postings]}
								<div class="index-row">
									<span class="term-name">"{term}":</span>
									<span class="postings-val">
										[{postings.map((p) => `Doc${p.docId}(tf=${p.freq})`).join(', ')}]
									</span>
								</div>
							{/each}
						</div>
					</div>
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

	.badge-accent {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	/* TAB 1: LSM */
	.lsm-controls {
		margin-bottom: 1.25rem;
	}

	.input-form {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.input-text {
		padding: 0.45rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #f8f6f1;
		font-size: 0.8rem;
	}

	.btn-lsm {
		border: none;
		border-radius: 4px;
		padding: 0.5rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-primary { background: #1e3a5f; }
	.btn-secondary { background: #64748b; }
	.btn-compaction { background: #2d7a4f; }

	.pipeline-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
	}

	.pipe-col {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.pipe-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.pipe-title { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; }
	.pipe-sub { font-size: 0.68rem; color: #718096; font-weight: 700; }

	.box-ram {
		background: #1e293b;
		color: #38bdf8;
		border-radius: 4px;
		padding: 0.75rem;
		min-height: 120px;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.75rem;
	}

	.box-disk {
		background: #1e293b;
		color: #f1f5f9;
		border-radius: 4px;
		padding: 0.75rem;
		min-height: 120px;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.75rem;
	}

	.box-disk-l1 {
		background: #0f172a;
		border: 1px solid #22c55e44;
		color: #4ade80;
		border-radius: 4px;
		padding: 0.75rem;
		min-height: 120px;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.75rem;
	}

	.empty-txt { color: #64748b; font-style: italic; }
	.kv-item { display: flex; gap: 0.4rem; }
	.k-val { color: #facc15; font-weight: 700; }
	.v-val { color: #f1f5f9; }

	/* TAB 2: INVERTED INDEX */
	.search-bar-wrap {
		margin-bottom: 1.25rem;
	}

	.search-input {
		width: 100%;
		background: #ffffff;
		font-size: 0.88rem;
		padding: 0.6rem 0.85rem;
		box-sizing: border-box;
	}

	.search-grid {
		display: grid;
		grid-template-columns: 1.4fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.search-grid { grid-template-columns: 1fr; }
	}

	.sub-head {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.res-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.res-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.res-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 0.5rem;
	}

	.res-rank { font-size: 0.75rem; font-weight: 800; color: #1e3a5f; }
	.res-title { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; flex: 1; }
	.res-score { font-size: 0.72rem; font-weight: 800; color: #2d7a4f; background: #dcfce7; padding: 0.15rem 0.4rem; border-radius: 3px; }
	.res-body { font-size: 0.75rem; color: #4a5568; margin: 0; line-height: 1.4; }
	.res-matched { font-size: 0.68rem; color: #b8860b; font-weight: 700; }

	.empty-box {
		background: #f8f6f1;
		border: 1px dashed #ded8cc;
		border-radius: 6px;
		padding: 1.5rem;
		text-align: center;
		color: #718096;
		font-size: 0.8rem;
	}

	.index-box {
		background: #1e293b;
		color: #f1f5f9;
		border-radius: 6px;
		padding: 0.75rem;
		font-size: 0.72rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.index-row {
		display: flex;
		gap: 0.5rem;
	}

	.term-name { color: #38bdf8; font-weight: 700; width: 100px; flex-shrink: 0; }
	.postings-val { color: #94a3b8; }

	.lbl { font-size: 0.72rem; font-weight: 700; color: #718096; margin-bottom: 0.3rem; display: block; }
	.mono { font-family: monospace; }
</style>
