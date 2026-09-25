<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface PhysicalNode {
		id: string;
		name: string;
		color: string;
	}

	interface VNode {
		id: string;
		nodeId: string;
		hashVal: number; // 0 to 360 degrees
		name: string;
		color: string;
	}

	interface RingKey {
		key: string;
		hashVal: number; // 0 to 360 degrees
		assignedNodeId: string;
	}

	let vnodesPerPhysical = $state(3); // 1 to 5 vnodes
	let nodes = $state<PhysicalNode[]>([
		{ id: 'node_a', name: 'Node Alpha (Cache 1)', color: '#38bdf8' },
		{ id: 'node_b', name: 'Node Beta (Cache 2)', color: '#4ade80' },
		{ id: 'node_c', name: 'Node Gamma (Cache 3)', color: '#facc15' },
	]);

	let sampleKeys = $state<string[]>([
		'user:session:1001',
		'user:session:1002',
		'cart:order:4492',
		'product:catalog:882',
		'feed:timeline:9912',
		'rate_limit:ip:182.1.2.3',
		'auth:jwt:token_abc',
		'media:avatar:u_99',
	]);

	// Deterministic string to 0..359 degrees
	function pseudoHash(str: string, seed = 0): number {
		let h = seed;
		for (let i = 0; i < str.length; i++) {
			h = (Math.imul(31, h) + str.charCodeAt(i)) | 0;
		}
		return Math.abs(h % 360);
	}

	let activeVNodes = $derived.by(() => {
		const list: VNode[] = [];
		nodes.forEach((n) => {
			for (let i = 1; i <= vnodesPerPhysical; i++) {
				const vnodeName = `${n.id}#${i}`;
				const angle = pseudoHash(vnodeName, i * 7919);
				list.push({
					id: vnodeName,
					nodeId: n.id,
					hashVal: angle,
					name: `${n.name} [V${i}]`,
					color: n.color,
				});
			}
		});
		return list.sort((a, b) => a.hashVal - b.hashVal);
	});

	let mappedKeys = $derived.by(() => {
		const vList = activeVNodes;
		if (vList.length === 0) return [];

		return sampleKeys.map((k) => {
			const angle = pseudoHash(k);
			// Find first vnode with hashVal >= angle (Clockwise walk)
			let matched = vList.find((v) => v.hashVal >= angle);
			if (!matched) {
				matched = vList[0]; // Wrap around circle to index 0
			}
			return {
				key: k,
				hashVal: angle,
				assignedNodeId: matched.nodeId,
			};
		});
	});

	function addPhysicalNode() {
		if (nodes.length >= 5) {
			addToast('Maksimum 5 physical nodes untuk simulasi visual.', 'warning');
			return;
		}
		const letters = ['Delta', 'Epsilon'];
		const colors = ['#f472b6', '#a78bfa'];
		const nextIdx = nodes.length - 3;
		const id = `node_${letters[nextIdx].toLowerCase()}`;
		nodes = [...nodes, { id, name: `Node ${letters[nextIdx]} (Cache ${nodes.length + 1})`, color: colors[nextIdx] }];
		addToast(`Consistent Hashing Ring: Node ${letters[nextIdx]} bergabung! Hanya ~${Math.round(100 / nodes.length)}% key yang dipindah.`, 'success');
	}

	function removePhysicalNode(id: string) {
		if (nodes.length <= 2) {
			addToast('Minimal harus ada 2 nodes dalam ring.', 'warning');
			return;
		}
		const removed = nodes.find((n) => n.id === id);
		nodes = nodes.filter((n) => n.id !== id);
		addToast(`Node ${removed?.name} mati! Key miliknya dialihkan ke node searah jarum jam berikutnya tanpa cache avalanche!`, 'info');
	}

	let newKeyInput = $state('');
	function addNewKey() {
		if (!newKeyInput.trim()) return;
		sampleKeys = [...sampleKeys, newKeyInput.trim()];
		newKeyInput = '';
		addToast('Key baru ditambahkan ke ring.', 'success');
	}
</script>

<svelte:head>
	<title>Consistent Hashing & Dynamo Ring | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚖️ CONSISTENT HASHING · DYNAMO RING · VNODES · CACHE AVALANCHE SHIELD</div>
	</div>

	<header class="header">
		<div class="header-pre">DISTRIBUTED CACHING · ZERO CHURN · RING TOPOLOGY</div>
		<h1 class="page-title">Consistent Hashing & Dynamo Ring Lab</h1>
		<p class="page-subtitle">
			Visualisasi lingkaran hash $0 \dots 2^{32}-1$ yang digunakan oleh <strong>Amazon DynamoDB</strong>, <strong>Apache Cassandra</strong>, dan <strong>Memcached</strong>: eliminasi <em>Cache Avalanche</em> saat node ditambah/dihapus, dan pemerataan beban via <strong>Virtual Nodes (vnodes)</strong>.
		</p>
	</header>

	<!-- Controls Bar -->
	<div class="ctrl-bar">
		<div class="ctrl-group">
			<label class="lbl">Virtual Nodes per Physical Node ({vnodesPerPhysical} vnodes):</label>
			<input type="range" min="1" max="5" class="slider" bind:value={vnodesPerPhysical} />
			<span class="hint-txt">Makin banyak vnodes, makin merata distribusi key di ring.</span>
		</div>

		<div class="btn-group">
			<button type="button" class="btn-action btn-add" onclick={addPhysicalNode} disabled={nodes.length >= 5}>
				➕ Tambah Cache Node
			</button>
		</div>
	</div>

	<!-- Main Visualizer Grid -->
	<div class="vis-grid">
		<!-- Left: The Visual Ring -->
		<div class="ring-card">
			<h3 class="card-title">🪐 Visual Hash Ring (0° to 360°)</h3>
			<p class="card-desc">Key berjalan searah jarum jam (Clockwise) hingga menemukan Virtual Node pertama.</p>

			<div class="ring-container">
				<!-- Outer Circle Ring -->
				<div class="circle-ring">
					<div class="ring-core">
						<span class="core-txt mono">HASH RING</span>
						<span class="core-sub mono">0..2^32-1</span>
					</div>

					<!-- Render VNodes along perimeter -->
					{#each activeVNodes as vn}
						{@const rad = (vn.hashVal - 90) * (Math.PI / 180)}
						{@const x = 50 + 44 * Math.cos(rad)}
						{@const y = 50 + 44 * Math.sin(rad)}
						<div
							class="ring-dot vnode-dot"
							style="left: {x}%; top: {y}%; background: {vn.color};"
							title="{vn.name} ({vn.hashVal}°)"
						></div>
					{/each}

					<!-- Render Keys along perimeter -->
					{#each mappedKeys as k}
						{@const rad = (k.hashVal - 90) * (Math.PI / 180)}
						{@const x = 50 + 36 * Math.cos(rad)}
						{@const y = 50 + 36 * Math.sin(rad)}
						<div
							class="ring-dot key-dot"
							style="left: {x}%; top: {y}%;"
							title="Key: {k.key} ({k.hashVal}°)"
						></div>
					{/each}
				</div>
			</div>

			<div class="legend-row mono">
				<span class="leg-item"><span class="leg-sq" style="background: #38bdf8;"></span> VNodes (Server)</span>
				<span class="leg-item"><span class="leg-circ" style="background: #ffffff; border: 2px solid #1e3a5f;"></span> Keys (Data)</span>
			</div>
		</div>

		<!-- Right: Physical Nodes & Distribution Table -->
		<div class="data-card">
			<div class="card-head">
				<h3 class="card-title">🖥️ Server Nodes & Key Distribution</h3>
				<span class="badge-accent">{nodes.length} Nodes · {activeVNodes.length} VNodes</span>
			</div>

			<div class="node-list">
				{#each nodes as node}
					{@const assigned = mappedKeys.filter((k) => k.assignedNodeId === node.id)}
					{@const pct = sampleKeys.length > 0 ? Math.round((assigned.length / sampleKeys.length) * 100) : 0}
					<div class="node-row" style="border-left: 4px solid {node.color};">
						<div class="node-info">
							<span class="node-name">{node.name}</span>
							<span class="node-stats mono">{assigned.length} keys ({pct}%)</span>
						</div>
						<button
							type="button"
							class="btn-kill"
							onclick={() => removePhysicalNode(node.id)}
							disabled={nodes.length <= 2}
						>
							Simulasikan Crash
						</button>
					</div>
				{/each}
			</div>

			<!-- Add Key Box -->
			<div class="add-key-box" style="margin-top: 1.5rem;">
				<h4 class="sub-head mono">TAMBAH CACHE KEY KE RING:</h4>
				<div class="key-input-row">
					<input
						type="text"
						class="input-key mono"
						bind:value={newKeyInput}
						placeholder="e.g. cache:user:profile_88"
					/>
					<button type="button" class="btn-save-key" onclick={addNewKey}>Insert Key</button>
				</div>
			</div>
		</div>
	</div>

	<!-- Modulo vs Consistent Comparison -->
	<div class="compare-grid" style="margin-top: 1.5rem;">
		<div class="card">
			<h4 class="comp-title">❌ Bahaya Modulo Hashing: hash(key) % N</h4>
			<p class="comp-p">
				Jika Anda memiliki 4 server ($N=4$) dan 1 server down ($N=3$), rumus pembagian sisa berubah untuk hampir semua key. <strong>75% - 99% cache key langsung miss</strong> di detik yang sama, memicu ledakan ribuan query ke database primer (Cache Avalanche & DB Crash).
			</p>
		</div>
		<div class="card">
			<h4 class="comp-title">✅ Keunggulan Consistent Hashing Ring</h4>
			<p class="comp-p">
				Hanya key milik server yang mati yang berpindah tempat (sebesar $K/N$ atau rata-rata hanya 25%). Sisanya 75% cache tetap valid di server masing-masing. Virtual Nodes (vnodes) menjamin beban data terbagi secara merata tanpa ada 1 server yang menjadi hot spot.
			</p>
		</div>
	</div>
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

	.ctrl-bar {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-wrap: wrap;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.ctrl-group {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.slider {
		cursor: pointer;
		width: 220px;
	}

	.hint-txt {
		font-size: 0.72rem;
		color: #718096;
	}

	.btn-action {
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	.btn-add { background: #1e3a5f; }
	.btn-add:disabled { opacity: 0.5; cursor: not-allowed; }

	.vis-grid {
		display: grid;
		grid-template-columns: 1fr 1.2fr;
		gap: 1.5rem;
	}

	@media (max-width: 850px) {
		.vis-grid { grid-template-columns: 1fr; }
	}

	.ring-card, .data-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.card-desc {
		font-size: 0.8rem;
		color: #718096;
		margin: 0 0 1rem;
	}

	.ring-container {
		display: flex;
		justify-content: center;
		align-items: center;
		padding: 1rem 0;
	}

	.circle-ring {
		position: relative;
		width: 280px;
		height: 280px;
		border-radius: 50%;
		border: 2px dashed #cbd5e1;
		background: #f8fafc;
	}

	.ring-core {
		position: absolute;
		top: 50%;
		left: 50%;
		transform: translate(-50%, -50%);
		text-align: center;
	}

	.core-txt { font-size: 0.85rem; font-weight: 800; color: #1e3a5f; display: block; }
	.core-sub { font-size: 0.65rem; color: #94a3b8; }

	.ring-dot {
		position: absolute;
		transform: translate(-50%, -50%);
		border-radius: 50%;
	}

	.vnode-dot {
		width: 14px;
		height: 14px;
		border: 2px solid #ffffff;
		box-shadow: 0 2px 4px rgba(0,0,0,0.15);
	}

	.key-dot {
		width: 8px;
		height: 8px;
		background: #ffffff;
		border: 2px solid #1e3a5f;
	}

	.legend-row {
		display: flex;
		justify-content: center;
		gap: 1.25rem;
		font-size: 0.72rem;
		color: #4a5568;
		margin-top: 1rem;
	}

	.leg-item { display: flex; align-items: center; gap: 0.4rem; }
	.leg-sq { width: 10px; height: 10px; border-radius: 2px; }
	.leg-circ { width: 10px; height: 10px; border-radius: 50%; }

	/* Node list */
	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.badge-accent {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.node-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.node-row {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.node-info {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.node-name { font-size: 0.85rem; font-weight: 700; color: #1e3a5f; }
	.node-stats { font-size: 0.75rem; color: #4a5568; }

	.btn-kill {
		background: #ffffff;
		border: 1px solid #f87171;
		color: #dc2626;
		padding: 0.35rem 0.65rem;
		border-radius: 4px;
		font-size: 0.72rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-kill:disabled { opacity: 0.4; cursor: not-allowed; border-color: #cbd5e1; color: #94a3b8; }

	.sub-head { font-size: 0.72rem; font-weight: 800; color: #1e3a5f; margin: 0 0 0.5rem; }

	.key-input-row {
		display: flex;
		gap: 0.5rem;
	}

	.input-key {
		flex: 1;
		padding: 0.45rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		font-size: 0.8rem;
		background: #f8f6f1;
	}

	.btn-save-key {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.compare-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	@media (max-width: 800px) {
		.compare-grid { grid-template-columns: 1fr; }
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.comp-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.4rem;
	}

	.comp-p {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	.lbl { font-size: 0.75rem; font-weight: 700; color: #4a5568; }
	.mono { font-family: monospace; }
</style>
