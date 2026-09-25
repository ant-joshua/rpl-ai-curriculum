<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type NodeRole = 'FOLLOWER' | 'CANDIDATE' | 'LEADER';

	interface LogEntry {
		index: number;
		term: number;
		command: string;
		committed: boolean;
	}

	interface RaftNode {
		id: number;
		name: string;
		role: NodeRole;
		term: number;
		votedFor: number | null;
		votesReceived: number;
		isAlive: boolean;
		logs: LogEntry[];
	}

	let currentTerm = $state(1);
	let leaderId = $state<number | null>(1);
	let committedIndex = $state(2);
	let newCommandInput = $state('SET cart:91 = 2');

	let nodes = $state<RaftNode[]>([
		{
			id: 1,
			name: 'Node 1 (Leader)',
			role: 'LEADER',
			term: 1,
			votedFor: 1,
			votesReceived: 3,
			isAlive: true,
			logs: [
				{ index: 1, term: 1, command: 'SET user:1 = "John"', committed: true },
				{ index: 2, term: 1, command: 'SET balance:1 = 500', committed: true },
			],
		},
		{
			id: 2,
			name: 'Node 2 (Follower)',
			role: 'FOLLOWER',
			term: 1,
			votedFor: 1,
			votesReceived: 0,
			isAlive: true,
			logs: [
				{ index: 1, term: 1, command: 'SET user:1 = "John"', committed: true },
				{ index: 2, term: 1, command: 'SET balance:1 = 500', committed: true },
			],
		},
		{
			id: 3,
			name: 'Node 3 (Follower)',
			role: 'FOLLOWER',
			term: 1,
			votedFor: 1,
			votesReceived: 0,
			isAlive: true,
			logs: [
				{ index: 1, term: 1, command: 'SET user:1 = "John"', committed: true },
				{ index: 2, term: 1, command: 'SET balance:1 = 500', committed: true },
			],
		},
		{
			id: 4,
			name: 'Node 4 (Follower)',
			role: 'FOLLOWER',
			term: 1,
			votedFor: 1,
			votesReceived: 0,
			isAlive: true,
			logs: [
				{ index: 1, term: 1, command: 'SET user:1 = "John"', committed: true },
				{ index: 2, term: 1, command: 'SET balance:1 = 500', committed: true },
			],
		},
		{
			id: 5,
			name: 'Node 5 (Follower)',
			role: 'FOLLOWER',
			term: 1,
			votedFor: 1,
			votesReceived: 0,
			isAlive: true,
			logs: [
				{ index: 1, term: 1, command: 'SET user:1 = "John"', committed: true },
				{ index: 2, term: 1, command: 'SET balance:1 = 500', committed: true },
			],
		},
	]);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let aliveNodesCount = $derived(nodes.filter((n: RaftNode) => n.isAlive).length);
	let quorumRequired = $derived(Math.floor(nodes.length / 2) + 1); // 3 of 5

	function toggleNodeLiveness(nodeId: number) {
		nodes = nodes.map((n: RaftNode) => {
			if (n.id === nodeId) {
				const nextState = !n.isAlive;
				if (!nextState && n.id === leaderId) {
					leaderId = null;
					toast.error(`Leader Node #${nodeId} CRASHED! Heartbeat terhenti.`);
				} else if (nextState) {
					toast.info(`Node #${nodeId} kembali ONLINE.`);
				}
				return { ...n, isAlive: nextState, role: nextState ? n.role : 'FOLLOWER' };
			}
			return n;
		});
	}

	function startElection(candidateId: number) {
		const candidate = nodes.find((n: RaftNode) => n.id === candidateId);
		if (!candidate || !candidate.isAlive) {
			toast.error(`Node #${candidateId} offline, tidak dapat mencalonkan diri!`);
			return;
		}

		currentTerm += 1;
		const nextTerm = currentTerm;

		// Candidate votes for itself
		let votes = 1;

		nodes = nodes.map((n: RaftNode) => {
			if (n.id === candidateId) {
				return {
					...n,
					role: 'CANDIDATE',
					term: nextTerm,
					votedFor: candidateId,
					votesReceived: 1,
				};
			} else if (n.isAlive) {
				// Follower gives vote to candidate if alive
				votes++;
				return {
					...n,
					term: nextTerm,
					votedFor: candidateId,
					role: 'FOLLOWER',
				};
			}
			return n;
		});

		toast.warning(`Node #${candidateId} timeout! Menginisiasi Election untuk Term #${nextTerm}.`);

		setTimeout(() => {
			if (votes >= quorumRequired) {
				leaderId = candidateId;
				nodes = nodes.map((n: RaftNode) => {
					if (n.id === candidateId) {
						return { ...n, role: 'LEADER', votesReceived: votes };
					}
					return n;
				});
				toast.success(
					`QUORUM TERCAPAI (${votes}/${nodes.length} suara)! Node #${candidateId} resmi terpilih sebagai LEADER baru.`
				);
			} else {
				leaderId = null;
				toast.error(`SPLIT VOTE / QUORUM GAGAL (${votes}/${quorumRequired})! Leader belum terbentuk.`);
			}
		}, 500);
	}

	function appendClientCommand() {
		if (!leaderId) {
			toast.error('Tidak ada Leader aktif di cluster! Write request ditolak (Leaderless).');
			return;
		}

		const currentLeader = nodes.find((n: RaftNode) => n.id === leaderId && n.isAlive);
		if (!currentLeader) {
			toast.error('Leader saat ini crash! Harap picu election terlebih dahulu.');
			return;
		}

		const nextIndex = currentLeader.logs.length + 1;
		const newEntry: LogEntry = {
			index: nextIndex,
			term: currentLeader.term,
			command: newCommandInput,
			committed: false,
		};

		// Step 1: Append uncommitted to leader
		nodes = nodes.map((n: RaftNode) => {
			if (n.id === leaderId) {
				return { ...n, logs: [...n.logs, newEntry] };
			}
			return n;
		});

		toast.info(`Log #${nextIndex} dicatat di Leader (uncommitted). Mengirim AppendEntries RPC...`);

		// Step 2: Replicate to alive followers and commit if quorum reached
		setTimeout(() => {
			const aliveCount = nodes.filter((n: RaftNode) => n.isAlive).length;
			if (aliveCount >= quorumRequired) {
				committedIndex = nextIndex;
				nodes = nodes.map((n: RaftNode) => {
					if (n.isAlive) {
						const replicatedLogs = [...n.logs];
						if (!replicatedLogs.find((l) => l.index === nextIndex)) {
							replicatedLogs.push({ ...newEntry, committed: true });
						} else {
							replicatedLogs.forEach((l) => {
								if (l.index === nextIndex) l.committed = true;
							});
						}
						return { ...n, logs: replicatedLogs };
					}
					return n;
				});
				toast.success(
					`LOG COMMITTED! Replikasi berhasil ke ${aliveCount}/${nodes.length} nodes (Quorum aman).`
				);
			} else {
				toast.error(
					`REPLIKASI GAGAL! Hanya ${aliveCount} node aktif (butuh ${quorumRequired}). Log tertahan uncommitted.`
				);
			}
		}, 600);
	}

	function sendHeartbeat() {
		if (!leaderId) {
			toast.warning('Pilih atau elect Leader terlebih dahulu.');
			return;
		}
		toast.info(`Leader #${leaderId} menyiarkan Heartbeat (AppendEntries kosong) ke semua Follower.`);
	}
</script>

<svelte:head>
	<title>Raft Consensus & Leader Election Visualizer | NextWork</title>
</svelte:head>

<div class="raft-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">☸️ DISTRIBUTED SYSTEMS CONSENSUS</div>
	</div>

	<header class="header">
		<div class="header-pre">RAFT PROTOCOL · IN SEARCH OF AN UNDERSTANDABLE CONSENSUS ALGORITHM</div>
		<h1 class="page-title">Raft Consensus & Leader Election Visualizer</h1>
		<p class="page-subtitle">
			Simulasikan <strong>Leader Election</strong>, mekanisme <strong>AppendEntries Log Replication</strong>, dan aturan <strong>Quorum Majority</strong> pada kluster 5 server terdistribusi.
		</p>
	</header>

	<!-- Global Cluster Ribbon -->
	<div class="cluster-ribbon">
		<div class="ribbon-metric">
			<span class="m-lbl">Current Term</span>
			<span class="m-val mono">Term #{currentTerm}</span>
		</div>
		<div class="ribbon-metric">
			<span class="m-lbl">Active Leader</span>
			<span class="m-val mono" class:leader-none={!leaderId}>
				{leaderId ? `Node #${leaderId}` : 'NONE (Leaderless)'}
			</span>
		</div>
		<div class="ribbon-metric">
			<span class="m-lbl">Quorum Requirement</span>
			<span class="m-val mono">{quorumRequired} / {nodes.length} Nodes</span>
		</div>
		<div class="ribbon-metric">
			<span class="m-lbl">Committed Log Index</span>
			<span class="m-val mono">Index #{committedIndex}</span>
		</div>
		<div class="ribbon-metric">
			<span class="m-lbl">Alive Nodes</span>
			<span class="m-val mono" class:warn-alive={aliveNodesCount < quorumRequired}>
				{aliveNodesCount} / {nodes.length} Online
			</span>
		</div>
	</div>

	<!-- 5 Nodes Cluster Grid -->
	<div class="nodes-grid">
		{#each nodes as node}
			<div
				class="node-card"
				class:node-dead={!node.isAlive}
				class:node-leader={node.role === 'LEADER' && node.isAlive}
				class:node-candidate={node.role === 'CANDIDATE' && node.isAlive}
			>
				<div class="node-head">
					<div>
						<div class="node-id mono">NODE #{node.id}</div>
						<div class="node-role-badge role-{node.role.toLowerCase()}">
							{node.isAlive ? node.role : 'OFFLINE'}
						</div>
					</div>
					<button
						type="button"
						class="btn-kill"
						class:btn-revive={!node.isAlive}
						onclick={() => toggleNodeLiveness(node.id)}
					>
						{node.isAlive ? 'Crash' : 'Revive'}
					</button>
				</div>

				<div class="node-meta">
					<div class="meta-item">
						<span>Term:</span>
						<strong class="mono">{node.term}</strong>
					</div>
					<div class="meta-item">
						<span>Voted For:</span>
						<strong class="mono">{node.votedFor ? `Node #${node.votedFor}` : 'None'}</strong>
					</div>
				</div>

				<div class="logs-section">
					<div class="logs-title">Replicated State Machine Logs:</div>
					<div class="logs-list">
						{#each node.logs as entry}
							<div class="log-row" class:log-committed={entry.committed}>
								<span class="l-idx mono">#{entry.index}</span>
								<span class="l-cmd mono">{entry.command}</span>
								<span class="l-status">{entry.committed ? 'COMMITTED' : 'UNCOMMITTED'}</span>
							</div>
						{/each}
						{#if node.logs.length === 0}
							<div class="no-logs">Log kosong.</div>
						{/if}
					</div>
				</div>

				{#if node.isAlive && node.role !== 'LEADER'}
					<button
						type="button"
						class="btn-elect-node"
						onclick={() => startElection(node.id)}
					>
						⚡ Trigger Election Timeout
					</button>
				{/if}
			</div>
		{/each}
	</div>

	<!-- Interactive Client Operations -->
	<div class="client-ops-card">
		<div class="ops-head">
			<h3 class="card-title">🖥️ Client State Machine Operations</h3>
			<button type="button" class="btn-hb" onclick={sendHeartbeat}>
				💓 Kirim Heartbeat Broadcast
			</button>
		</div>

		<form
			class="cmd-form"
			onsubmit={(e) => {
				e.preventDefault();
				appendClientCommand();
			}}
		>
			<input
				type="text"
				class="cmd-input mono"
				placeholder="Contoh: SET cart:items = 4"
				bind:value={newCommandInput}
			/>
			<button type="submit" class="btn-write">
				✍️ Kirim Command ke Leader (Replikasi Log)
			</button>
		</form>
	</div>
</div>

<style>
	.raft-page {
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

	.cluster-ribbon {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(190px, 1fr));
		gap: 0.75rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.ribbon-metric {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.m-lbl {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.m-val {
		font-size: 1.05rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.leader-none { color: #a63d40; }
	.warn-alive { color: #a63d40; }

	.nodes-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.node-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		transition: all 0.2s;
	}

	.node-card.node-leader {
		border-color: #2d7a4f;
		box-shadow: 0 0 0 2px #dcfce7;
	}

	.node-card.node-candidate {
		border-color: #b8860b;
		box-shadow: 0 0 0 2px #fef3c7;
	}

	.node-card.node-dead {
		opacity: 0.4;
		background: #f7fafc;
		border-style: dashed;
	}

	.node-head {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
	}

	.node-id {
		font-size: 0.85rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.node-role-badge {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
		display: inline-block;
		margin-top: 0.2rem;
	}

	.role-leader { background: #dcfce7; color: #166534; }
	.role-follower { background: #edf2f7; color: #4a5568; }
	.role-candidate { background: #fef3c7; color: #854d0e; }
	.role-offline { background: #fee2e2; color: #991b1b; }

	.btn-kill {
		background: #fee2e2;
		color: #a63d40;
		border: 1px solid #fca5a5;
		border-radius: 4px;
		padding: 0.2rem 0.5rem;
		font-size: 0.7rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-revive {
		background: #dcfce7;
		color: #2d7a4f;
		border-color: #86efac;
	}

	.node-meta {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		color: #718096;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.4rem 0.6rem;
	}

	.logs-section {
		flex: 1;
	}

	.logs-title {
		font-size: 0.72rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.35rem;
	}

	.logs-list {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
		max-height: 140px;
		overflow-y: auto;
	}

	.log-row {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		background: #edf2f7;
		border: 1px solid #cbd5e0;
		border-radius: 3px;
		padding: 0.25rem 0.45rem;
		font-size: 0.68rem;
	}

	.log-row.log-committed {
		background: #f0fff4;
		border-color: #9ae6b4;
	}

	.l-idx { font-weight: 700; color: #718096; }
	.l-cmd { font-weight: 600; color: #1e3a5f; flex: 1; }
	.l-status { font-size: 0.6rem; font-weight: 800; color: #2d7a4f; }

	.no-logs {
		font-size: 0.7rem;
		color: #a0aec0;
		font-style: italic;
	}

	.btn-elect-node {
		width: 100%;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem;
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
	}

	.client-ops-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.ops-head {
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

	.btn-hb {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
	}

	.cmd-form {
		display: flex;
		gap: 0.6rem;
	}

	.cmd-input {
		flex: 1;
		padding: 0.55rem 0.75rem;
		font-size: 0.82rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
	}

	.btn-write {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1.25rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.mono { font-family: monospace; }
</style>
