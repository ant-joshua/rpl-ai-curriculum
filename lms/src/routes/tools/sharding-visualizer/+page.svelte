<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ShardNode {
		id: string;
		name: string;
		color: string;
		angle: number; // 0 to 360
	}

	interface KeyItem {
		key: string;
		hashVal: number;
		angle: number;
		assignedNodeId: string;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let nodes = $state<ShardNode[]>([
		{ id: 'node-a', name: 'Shard-A (Singapore)', color: '#e06c75', angle: 45 },
		{ id: 'node-b', name: 'Shard-B (Jakarta)', color: '#61afef', angle: 165 },
		{ id: 'node-c', name: 'Shard-C (Tokyo)', color: '#98c379', angle: 285 },
	]);

	let virtualNodesMultiplier = $state(3);
	let newKeyInput = $state('user_9420');

	// Sample dataset keys
	const SAMPLE_KEYS = [
		'user_101', 'user_204', 'order_891', 'order_442',
		'payment_91', 'cart_331', 'session_77', 'log_009',
		'profile_55', 'chat_883', 'tenant_12', 'item_664'
	];

	function hashToAngle(str: string): number {
		let hash = 0;
		for (let i = 0; i < str.length; i++) {
			hash = (hash << 5) - hash + str.charCodeAt(i);
			hash |= 0;
		}
		const positive = Math.abs(hash);
		return positive % 360;
	}

	// Compute ring vnodes
	let allRingPoints = $derived.by(() => {
		const points: { id: string; nodeId: string; name: string; color: string; angle: number }[] = [];
		nodes.forEach((n) => {
			for (let v = 0; v < virtualNodesMultiplier; v++) {
				const vAngle = (n.angle + (v * (360 / (nodes.length * virtualNodesMultiplier)))) % 360;
				points.push({
					id: `${n.id}-v${v}`,
					nodeId: n.id,
					name: `${n.name} [v${v}]`,
					color: n.color,
					angle: Math.round(vAngle),
				});
			}
		});
		return points.sort((a, b) => a.angle - b.angle);
	});

	// Map keys to clockwise nearest node
	let mappedKeys = $derived.by(() => {
		const result: KeyItem[] = [];
		const ring = allRingPoints;

		SAMPLE_KEYS.forEach((k) => {
			const angle = hashToAngle(k);
			// Find nearest clockwise node
			let target = ring.find((pt) => pt.angle >= angle);
			if (!target && ring.length > 0) {
				target = ring[0]; // Wrap around ring
			}

			result.push({
				key: k,
				hashVal: angle * 11930464, // Simulated 32-bit integer
				angle,
				assignedNodeId: target ? target.nodeId : 'none',
			});
		});

		return result;
	});

	function addShardNode() {
		if (nodes.length >= 6) {
			toast.warning('Maksimal 6 shard untuk simulasi visual ring');
			return;
		}
		const newId = `node-${String.fromCharCode(97 + nodes.length)}`;
		const colors = ['#e5c07b', '#c678dd', '#56b6c2'];
		const nextColor = colors[(nodes.length - 3) % colors.length];
		const nextAngle = Math.round(Math.random() * 340 + 10);

		nodes = [
			...nodes,
			{
				id: newId,
				name: `Shard-${String.fromCharCode(65 + nodes.length)} (New)`,
				color: nextColor,
				angle: nextAngle,
			},
		];
		toast.success(`Shard ${newId.toUpperCase()} ditambahkan! Hanya ~${Math.round(100 / nodes.length)}% key yang berpindah posisi.`);
	}

	function removeShardNode(id: string) {
		if (nodes.length <= 2) {
			toast.warning('Minimal 2 shard diperlukan');
			return;
		}
		nodes = nodes.filter((n) => n.id !== id);
		toast.info(`Shard ${id.toUpperCase()} dihapus. Beban otomatis diambil alih oleh node searah jarum jam.`);
	}

	function addCustomKey() {
		if (!newKeyInput.trim()) return;
		SAMPLE_KEYS.push(newKeyInput.trim());
		toast.success(`Key '${newKeyInput}' dimasukkan ke ring!`);
		newKeyInput = '';
	}
</script>

<svelte:head>
	<title>Database Sharding & Consistent Hashing Ring | NextWork</title>
</svelte:head>

<div class="sharding-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">☸️ DISTRIBUTED STORAGE & PARTITIONING</div>
	</div>

	<header class="header">
		<div class="header-pre">DATA PARTITIONING & HORIZONTAL SCALING</div>
		<h1 class="page-title">Database Sharding & Consistent Hashing Ring</h1>
		<p class="page-subtitle">
			Visualisasikan pembagian data skala masif dengan <strong>Consistent Hash Ring</strong> (0 s.d 360°), distribusi <strong>Virtual Nodes (vnodes)</strong>, dan mitigasi pemindahan masif dibanding <em>Modulo N</em>.
		</p>
	</header>

	<!-- Main Grid: SVG Circular Ring vs Shard Distribution Table -->
	<div class="main-grid">
		<!-- Left: Circular SVG Visualizer -->
		<div class="ring-card">
			<div class="card-head">
				<h3 class="card-title">Consistent Hash Ring (Clockwise Routing)</h3>
				<span class="vnodes-badge mono">{allRingPoints.length} Virtual Points</span>
			</div>

			<div class="svg-container">
				<svg viewBox="0 0 400 400" class="ring-svg">
					<!-- Base Circle Track -->
					<circle cx="200" cy="200" r="140" fill="none" stroke="#ded8cc" stroke-width="4" stroke-dasharray="4 4" />
					<circle cx="200" cy="200" r="140" fill="none" stroke="#1e3a5f" stroke-width="1.5" opacity="0.3" />

					<!-- Center Hub -->
					<circle cx="200" cy="200" r="24" fill="#f8f6f1" stroke="#1e3a5f" stroke-width="2" />
					<text x="200" y="204" text-anchor="middle" font-size="10" font-weight="700" fill="#1e3a5f">RING</text>

					<!-- Virtual Node Points on the Circle -->
					{#each allRingPoints as pt}
						{@const rad = (pt.angle - 90) * (Math.PI / 180)}
						{@const cx = 200 + 140 * Math.cos(rad)}
						{@const cy = 200 + 140 * Math.sin(rad)}
						{@const tx = 200 + 165 * Math.cos(rad)}
						{@const ty = 200 + 165 * Math.sin(rad)}
						<g>
							<circle {cx} {cy} r="8" fill={pt.color} stroke="#ffffff" stroke-width="2" />
							<!-- Small label -->
							<text x={tx} y={ty + 3} text-anchor="middle" font-size="8" font-family="monospace" fill="#4a5568">
								{pt.angle}°
							</text>
						</g>
					{/each}

					<!-- Mapped Keys on the Circle -->
					{#each mappedKeys as k}
						{@const rad = (k.angle - 90) * (Math.PI / 180)}
						{@const kx = 200 + 115 * Math.cos(rad)}
						{@const ky = 200 + 115 * Math.sin(rad)}
						<circle cx={kx} cy={ky} r="4" fill="#1e3a5f" stroke="#ffffff" stroke-width="1" />
					{/each}
				</svg>
			</div>

			<!-- Controls -->
			<div class="ring-ctrls">
				<button type="button" class="btn-add-shard" onclick={addShardNode}>
					+ Tambah Shard Server Baru
				</button>
				<div class="vnode-slider">
					<label for="vnode-range">Virtual Nodes per Shard: <strong>{virtualNodesMultiplier}x</strong></label>
					<input id="vnode-range" type="range" min="1" max="6" bind:value={virtualNodesMultiplier} />
				</div>
			</div>
		</div>

		<!-- Right: Shards Stats & Key Mapping Inspector -->
		<div class="stats-card">
			<h3 class="card-title">Distribusi Beban per Shard</h3>

			<div class="nodes-list">
				{#each nodes as node}
					{@const nodeKeys = mappedKeys.filter((k) => k.assignedNodeId === node.id)}
					{@const pct = Math.round((nodeKeys.length / mappedKeys.length) * 100) || 0}
					<div class="node-item">
						<div class="n-head">
							<div class="n-tag">
								<span class="dot" style="background: {node.color}"></span>
								<strong class="n-name">{node.name}</strong>
							</div>
							<div class="n-actions">
								<span class="n-count mono">{nodeKeys.length} Keys ({pct}%)</span>
								{#if nodes.length > 2}
									<button type="button" class="btn-del" onclick={() => removeShardNode(node.id)}>✕</button>
								{/if}
							</div>
						</div>
						<div class="n-track">
							<div class="n-bar" style="width: {pct}%; background: {node.color}"></div>
						</div>
					</div>
				{/each}
			</div>

			<!-- Comparison Box: Consistent Hashing vs Modulo N -->
			<div class="theory-box">
				<h4>⚖️ Consistent Hashing vs Naive Modulo (hash % N)</h4>
				<table class="comp-table">
					<thead>
						<tr>
							<th>Operasi Skalabilitas</th>
							<th>Consistent Hashing</th>
							<th>Naive Modulo N</th>
						</tr>
					</thead>
					<tbody>
						<tr>
							<td><strong>Tambah 1 Shard Baru (3 → 4)</strong></td>
							<td class="good">Hanya ~25% key migrasi (K/N)</td>
							<td class="bad">75% key invalid (Cache stampede!)</td>
						</tr>
						<tr>
							<td><strong>Server Crash / Failover</strong></td>
							<td class="good">Beban pindah ke tetangga berikutnya</td>
							<td class="bad">Cluster lumpuh total tanpa rehashing</td>
						</tr>
					</tbody>
				</table>
			</div>

			<!-- Key Lookup Test -->
			<div class="lookup-box">
				<h4>🔍 Uji Routing Key Baru</h4>
				<div class="lookup-input-row">
					<input type="text" placeholder="e.g. user_8891" bind:value={newKeyInput} class="input-key mono" />
					<button type="button" class="btn-lookup" onclick={addCustomKey}>Petakan ke Ring →</button>
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.sharding-page {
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

	.main-grid {
		display: grid;
		grid-template-columns: 500px 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.ring-card, .stats-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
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

	.vnodes-badge {
		font-size: 0.7rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.svg-container {
		width: 100%;
		max-width: 400px;
		margin: 0 auto 1.25rem;
	}

	.ring-svg {
		width: 100%;
		height: auto;
		display: block;
	}

	.ring-ctrls {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.btn-add-shard {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.vnode-slider {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
		font-size: 0.78rem;
		color: #4a5568;
	}

	.nodes-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.node-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
	}

	.n-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.n-tag {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
	}

	.n-name { font-size: 0.82rem; color: #1e3a5f; }
	.n-count { font-size: 0.72rem; color: #718096; }

	.btn-del {
		background: none;
		border: none;
		color: #a63d40;
		cursor: pointer;
		font-size: 0.75rem;
		margin-left: 0.4rem;
	}

	.n-track {
		height: 6px;
		background: #ffffff;
		border-radius: 3px;
		overflow: hidden;
	}

	.n-bar {
		height: 100%;
		border-radius: 3px;
		transition: width 0.2s ease-out;
	}

	.theory-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.25rem;
	}

	.theory-box h4 {
		margin: 0 0 0.5rem;
		font-size: 0.82rem;
		color: #1e3a5f;
	}

	.comp-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.72rem;
	}

	.comp-table th {
		text-align: left;
		padding: 0.4rem;
		border-bottom: 1px solid #ded8cc;
		color: #718096;
	}

	.comp-table td {
		padding: 0.45rem 0.4rem;
		border-bottom: 1px solid #f0eee6;
	}

	.good { color: #2d7a4f; font-weight: 700; }
	.bad { color: #a63d40; font-weight: 700; }

	.lookup-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
	}

	.lookup-box h4 {
		margin: 0 0 0.5rem;
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.lookup-input-row {
		display: flex;
		gap: 0.5rem;
	}

	.input-key {
		flex: 1;
		padding: 0.4rem 0.6rem;
		font-size: 0.78rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
	}

	.btn-lookup {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.4rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.mono { font-family: monospace; }
</style>
