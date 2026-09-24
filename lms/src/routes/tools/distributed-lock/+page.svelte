<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface RedisNode {
		id: number;
		name: string;
		status: 'ONLINE' | 'OFFLINE';
		lockedBy: string | null;
		lockExpiry: number | null;
	}

	let nodes = $state<RedisNode[]>([
		{ id: 1, name: 'Redis Node A (us-east)', status: 'ONLINE', lockedBy: null, lockExpiry: null },
		{ id: 2, name: 'Redis Node B (us-west)', status: 'ONLINE', lockedBy: null, lockExpiry: null },
		{ id: 3, name: 'Redis Node C (eu-central)', status: 'ONLINE', lockedBy: null, lockExpiry: null },
		{ id: 4, name: 'Redis Node D (ap-southeast)', status: 'ONLINE', lockedBy: null, lockExpiry: null },
		{ id: 5, name: 'Redis Node E (ap-northeast)', status: 'ONLINE', lockedBy: null, lockExpiry: null },
	]);

	let lockTtlMs = $state(5000);
	let useFencingToken = $state(true);
	let currentFencingToken = $state(100);
	let storageCommittedToken = $state(99);
	let storageValue = $state('Initial Record Data');

	// Clients
	let clientAStatus = $state<'IDLE' | 'HOLDING' | 'GC_PAUSED' | 'FAILED'>('IDLE');
	let clientAFencing = $state<number | null>(null);

	let clientBStatus = $state<'IDLE' | 'HOLDING' | 'FAILED'>('IDLE');
	let clientBFencing = $state<number | null>(null);

	let lockTimer: any = null;

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let onlineNodesCount = $derived(nodes.filter((n) => n.status === 'ONLINE').length);
	let requiredQuorum = $derived(Math.floor(nodes.length / 2) + 1); // 3 out of 5

	function toggleNode(nodeId: number) {
		nodes = nodes.map((n) => {
			if (n.id === nodeId) {
				const nextStatus = n.status === 'ONLINE' ? 'OFFLINE' : 'ONLINE';
				return {
					...n,
					status: nextStatus,
					lockedBy: nextStatus === 'OFFLINE' ? null : n.lockedBy,
				};
			}
			return n;
		});
		toast.info(`Status Node #${nodeId} diubah.`);
	}

	function acquireLock(client: 'Client-A' | 'Client-B') {
		const onlineNodes = nodes.filter((n) => n.status === 'ONLINE');
		let grantedCount = 0;

		currentFencingToken++;
		const assignedToken = currentFencingToken;

		nodes = nodes.map((n) => {
			if (n.status === 'ONLINE' && (!n.lockedBy || n.lockedBy === client)) {
				grantedCount++;
				return {
					...n,
					lockedBy: client,
					lockExpiry: Date.now() + lockTtlMs,
				};
			}
			return n;
		});

		if (grantedCount >= requiredQuorum) {
			if (client === 'Client-A') {
				clientAStatus = 'HOLDING';
				clientAFencing = assignedToken;
			} else {
				clientBStatus = 'HOLDING';
				clientBFencing = assignedToken;
			}
			toast.success(`Quorum tercapai (${grantedCount}/${nodes.length})! ${client} memegang Lock (Token #${assignedToken}).`);

			// Setup auto expiry
			if (lockTimer) clearTimeout(lockTimer);
			lockTimer = setTimeout(() => {
				expireLock();
			}, lockTtlMs);
		} else {
			if (client === 'Client-A') clientAStatus = 'FAILED';
			else clientBStatus = 'FAILED';
			toast.error(`Quorum GAGAL (${grantedCount}/${requiredQuorum} node)! ${client} ditolak konsensus.`);
		}
	}

	function expireLock() {
		nodes = nodes.map((n) => ({ ...n, lockedBy: null, lockExpiry: null }));
		if (clientAStatus === 'HOLDING') clientAStatus = 'IDLE';
		if (clientBStatus === 'HOLDING') clientBStatus = 'IDLE';
		toast.warning('TTL Lease Lock habis! Node cluster dilepaskan otomatis.');
	}

	function triggerGcPauseClientA() {
		if (clientAStatus !== 'HOLDING') {
			toast.warning('Client A harus memegang lock terlebih dahulu untuk simulasi Stop-the-world GC.');
			return;
		}

		clientAStatus = 'GC_PAUSED';
		toast.error('Client A mengalami Stop-The-World GC Pause (JVM/Go Freeze 6 detik)!');

		// Simulasikan waktu pause melebihi TTL lock
		setTimeout(() => {
			// TTL habis di server selama freeze
			nodes = nodes.map((n) => ({ ...n, lockedBy: null, lockExpiry: null }));
			toast.warning('Selama GC Pause Client A: TTL Lock habis di Redis!');
		}, 2000);
	}

	function resumeClientAAndWrite() {
		if (clientAStatus !== 'GC_PAUSED') return;

		// Client A wakes up thinking it still owns the lock
		const token = clientAFencing || 0;

		if (useFencingToken) {
			if (token > storageCommittedToken) {
				storageCommittedToken = token;
				storageValue = `Updated by Client A (Token #${token})`;
				clientAStatus = 'IDLE';
				toast.success(`Write aman! Storage menerima token valid #${token}.`);
			} else {
				clientAStatus = 'FAILED';
				toast.error(
					`STORAGE FENCING REJECTION! Token #${token} ditolak karena Storage sudah di level #${storageCommittedToken} (Split-Brain dicegah!)`
				);
			}
		} else {
			// Vulnerable write: overwrites storage blindly
			storageValue = `CORRUPTED by Client A (Stale Write tanpa fencing!)`;
			clientAStatus = 'IDLE';
			toast.error(`DATA CORRUPTION TERJADI! Client A menimpa data Client B karena tanpa Fencing Token!`);
		}
	}

	function clientBWrite() {
		if (clientBStatus !== 'HOLDING') {
			toast.warning('Client B harus acquire lock dulu.');
			return;
		}

		const token = clientBFencing || 0;
		storageCommittedToken = token;
		storageValue = `Updated by Client B (Token #${token})`;
		toast.success(`Client B berhasil menulis data (Token #${token}) ke Storage!`);
	}

	function releaseLock(client: 'Client-A' | 'Client-B') {
		nodes = nodes.map((n) => {
			if (n.lockedBy === client) {
				return { ...n, lockedBy: null, lockExpiry: null };
			}
			return n;
		});

		if (client === 'Client-A') {
			clientAStatus = 'IDLE';
			clientAFencing = null;
		} else {
			clientBStatus = 'IDLE';
			clientBFencing = null;
		}

		toast.info(`Lock dilepas aman oleh ${client} menggunakan Lua verification script.`);
	}
</script>

<svelte:head>
	<title>Distributed Lock & Redlock Consensus Lab | NextWork</title>
</svelte:head>

<div class="lock-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🔒 DISTRIBUTED COORDINATION & CONSENSUS</div>
	</div>

	<header class="header">
		<div class="header-pre">REDLOCK ALGORITHM · MARTIN KLEPPMANN CRITIQUE & FENCING</div>
		<h1 class="page-title">Distributed Lock & Redlock Consensus Lab</h1>
		<p class="page-subtitle">
			Pelajari algoritma konsensus <strong>Redlock (Quorum 3/5)</strong>, bahaya <em>Stop-the-World GC Pause</em>, dan cara mencegah <em>split-brain write corruption</em> menggunakan <strong>Fencing Tokens</strong>.
		</p>
	</header>

	<!-- Cluster Nodes Topology -->
	<div class="cluster-card">
		<div class="cluster-head">
			<div>
				<h3 class="card-title">Redis Multi-Master Cluster (Quorum Requirement: {requiredQuorum} / {nodes.length} Nodes)</h3>
				<div class="cluster-sub">Klik node untuk simulasikan network partition / node down.</div>
			</div>
			<div class="fencing-toggle">
				<label class="toggle-lbl">
					<input type="checkbox" bind:checked={useFencingToken} />
					<span><strong>Proteksi Fencing Token</strong> (Storage check: <code>token &gt; last_token</code>)</span>
				</label>
			</div>
		</div>

		<div class="nodes-grid">
			{#each nodes as node}
				<button
					type="button"
					class="node-box"
					class:node-offline={node.status === 'OFFLINE'}
					class:node-locked={node.lockedBy !== null}
					onclick={() => toggleNode(node.id)}
				>
					<div class="node-id mono">NODE #{node.id}</div>
					<div class="node-name">{node.name}</div>
					<div class="node-state-row">
						<span class="node-status-pill pill-{node.status.toLowerCase()}">{node.status}</span>
						{#if node.lockedBy}
							<span class="locked-pill mono">{node.lockedBy}</span>
						{/if}
					</div>
				</button>
			{/each}
		</div>
	</div>

	<!-- Dual Client Interaction Grid -->
	<div class="clients-grid">
		<!-- Client A -->
		<div class="client-card" class:card-paused={clientAStatus === 'GC_PAUSED'}>
			<div class="client-header">
				<div class="client-title">
					<span class="dot-a"></span>
					<strong>Worker Service A (Java / Go)</strong>
				</div>
				<span class="cli-status status-{clientAStatus.toLowerCase()}">{clientAStatus}</span>
			</div>

			<div class="client-body">
				<div class="meta-row">
					<span>Held Fencing Token:</span>
					<strong class="mono">{clientAFencing ? `#${clientAFencing}` : 'None'}</strong>
				</div>

				<div class="cli-actions">
					{#if clientAStatus === 'IDLE' || clientAStatus === 'FAILED'}
						<button
							type="button"
							class="btn-cli btn-a"
							onclick={() => acquireLock('Client-A')}
						>
							1. Acquire Redlock Quorum
						</button>
					{:else if clientAStatus === 'HOLDING'}
						<button
							type="button"
							class="btn-cli btn-pause"
							onclick={triggerGcPauseClientA}
						>
							2. Simulasikan GC Pause (Freeze 6s)
						</button>
						<button
							type="button"
							class="btn-cli btn-release"
							onclick={() => releaseLock('Client-A')}
						>
							Release Lock (Lua Script)
						</button>
					{:else if clientAStatus === 'GC_PAUSED'}
						<button
							type="button"
							class="btn-cli btn-resume"
							onclick={resumeClientAAndWrite}
						>
							3. Bangun dari GC & Coba Write ke Storage
						</button>
					{/if}
				</div>
			</div>
		</div>

		<!-- Client B -->
		<div class="client-card">
			<div class="client-header">
				<div class="client-title">
					<span class="dot-b"></span>
					<strong>Worker Service B (Node.js / Rust)</strong>
				</div>
				<span class="cli-status status-{clientBStatus.toLowerCase()}">{clientBStatus}</span>
			</div>

			<div class="client-body">
				<div class="meta-row">
					<span>Held Fencing Token:</span>
					<strong class="mono">{clientBFencing ? `#${clientBFencing}` : 'None'}</strong>
				</div>

				<div class="cli-actions">
					{#if clientBStatus === 'IDLE' || clientBStatus === 'FAILED'}
						<button
							type="button"
							class="btn-cli btn-b"
							onclick={() => acquireLock('Client-B')}
						>
							Acquire Redlock Quorum
						</button>
					{:else if clientBStatus === 'HOLDING'}
						<button
							type="button"
							class="btn-cli btn-write-b"
							onclick={clientBWrite}
						>
							Write Sukses ke Storage
						</button>
						<button
							type="button"
							class="btn-cli btn-release"
							onclick={() => releaseLock('Client-B')}
						>
							Release Lock (Lua Script)
						</button>
					{/if}
				</div>
			</div>
		</div>
	</div>

	<!-- Storage State & Fencing Demonstration -->
	<div class="storage-card">
		<div class="storage-head">
			<div>
				<h3 class="card-title">Shared Database Storage (Resource Terproteksi)</h3>
				<div class="storage-sub">Storage memvalidasi setiap mutasi data dengan Fencing Token monotonic.</div>
			</div>
			<div class="storage-metric mono">
				Highest Committed Token: <strong>#{storageCommittedToken}</strong>
			</div>
		</div>

		<div class="storage-display mono">
			<div class="disp-title">CURRENT STORAGE PAYLOAD:</div>
			<div class="disp-val">{storageValue}</div>
		</div>

		<div class="code-box">
			<div class="code-title">Lua Atomic Unlock Script (Safe release pattern):</div>
			<pre class="code-pre mono">if redis.call("get", KEYS[1]) == ARGV[1] then
    return redis.call("del", KEYS[1])
else
    return 0
end</pre>
		</div>
	</div>
</div>

<style>
	.lock-page {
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

	.cluster-card, .storage-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.cluster-head, .storage-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.cluster-sub, .storage-sub {
		font-size: 0.75rem;
		color: #718096;
		margin-top: 0.2rem;
	}

	.nodes-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
		gap: 0.85rem;
	}

	.node-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		text-align: left;
		cursor: pointer;
		transition: all 0.2s;
	}

	.node-box:hover {
		border-color: #1e3a5f;
	}

	.node-box.node-offline {
		opacity: 0.45;
		background: #edf2f7;
		border-style: dashed;
	}

	.node-box.node-locked {
		border-color: #b8860b;
		background: #fffbeb;
	}

	.node-id {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.2rem;
	}

	.node-name {
		font-size: 0.78rem;
		font-weight: 600;
		color: #2d3748;
		margin-bottom: 0.5rem;
	}

	.node-state-row {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.node-status-pill {
		font-size: 0.65rem;
		font-weight: 700;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.pill-online { background: #dcfce7; color: #2d7a4f; }
	.pill-offline { background: #fee2e2; color: #a63d40; }

	.locked-pill {
		font-size: 0.65rem;
		font-weight: 700;
		background: #fef3c7;
		color: #b8860b;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.clients-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
		margin-bottom: 1.5rem;
	}

	@media (max-width: 768px) {
		.clients-grid {
			grid-template-columns: 1fr;
		}
	}

	.client-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.client-card.card-paused {
		border-color: #fca5a5;
		background: #fff5f5;
	}

	.client-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.5rem;
	}

	.client-title {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.85rem;
		color: #1e3a5f;
	}

	.dot-a { width: 10px; height: 10px; border-radius: 50%; background: #1e3a5f; }
	.dot-b { width: 10px; height: 10px; border-radius: 50%; background: #2d7a4f; }

	.cli-status {
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.status-idle { background: #edf2f7; color: #718096; }
	.status-holding { background: #dcfce7; color: #2d7a4f; }
	.status-gc_paused { background: #fee2e2; color: #a63d40; }
	.status-failed { background: #fed7d7; color: #9b2c2c; }

	.meta-row {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		color: #4a5568;
		margin-bottom: 1.25rem;
	}

	.cli-actions {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.btn-cli {
		border: none;
		border-radius: 6px;
		padding: 0.55rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-a { background: #1e3a5f; color: #ffffff; }
	.btn-b { background: #2d7a4f; color: #ffffff; }
	.btn-pause { background: #a63d40; color: #ffffff; }
	.btn-resume { background: #b8860b; color: #ffffff; }
	.btn-write-b { background: #2d7a4f; color: #ffffff; }
	.btn-release { background: #f8f6f1; border: 1px solid #ded8cc; color: #1e3a5f; }

	.storage-display {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.25rem;
	}

	.disp-title {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		margin-bottom: 0.25rem;
	}

	.disp-val {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.code-box {
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.code-title {
		font-size: 0.72rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.35rem;
	}

	.code-pre {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem 0.75rem;
		font-size: 0.75rem;
		color: #1e3a5f;
		margin: 0;
	}

	.mono { font-family: monospace; }
</style>
