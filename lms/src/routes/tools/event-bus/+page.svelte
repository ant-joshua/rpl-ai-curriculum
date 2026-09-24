<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface Message {
		id: string;
		offset: number;
		key: string;
		payload: string;
		retries: number;
		timestamp: string;
	}

	interface DqlMessage extends Message {
		failureReason: string;
		originalPartition: number;
	}

	interface Worker {
		id: string;
		name: string;
		status: 'active' | 'dead';
		assignedPartitions: number[];
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let msgKey = $state('user_9021');
	let msgPayload = $state('{"event": "ORDER_CREATED", "amount": 250000}');
	let isSimulating = $state(false);

	let partitions = $state<Message[][]>([
		[
			{ id: 'm-101', offset: 0, key: 'user_101', payload: '{"event":"LOGIN"}', retries: 0, timestamp: '10:02:11' },
			{ id: 'm-102', offset: 1, key: 'user_101', payload: '{"event":"VIEW_ITEM"}', retries: 0, timestamp: '10:02:15' },
		],
		[
			{ id: 'm-201', offset: 0, key: 'order_404', payload: '{"event":"CHECKOUT"}', retries: 0, timestamp: '10:02:12' },
		],
		[
			{ id: 'm-301', offset: 0, key: 'payment_77', payload: '{"event":"CHARGE"}', retries: 0, timestamp: '10:02:14' },
		],
	]);

	let consumerOffsets = $state<number[]>([1, 0, 0]); // committed offset per partition

	let workers = $state<Worker[]>([
		{ id: 'w-1', name: 'Worker Alpha', status: 'active', assignedPartitions: [0] },
		{ id: 'w-2', name: 'Worker Beta', status: 'active', assignedPartitions: [1] },
		{ id: 'w-3', name: 'Worker Gamma', status: 'active', assignedPartitions: [2] },
	]);

	let dlq = $state<DqlMessage[]>([
		{
			id: 'm-err-99',
			offset: 4,
			key: 'order_999',
			payload: '{"event":"PAYMENT_WEBHOOK"}',
			retries: 3,
			timestamp: '09:58:20',
			failureReason: 'Downstream HTTP 504 Gateway Timeout (3 retries exhausted)',
			originalPartition: 1,
		},
	]);

	// Hash function to route key to partition
	function getPartitionForKey(key: string): number {
		let hash = 0;
		for (let i = 0; i < key.length; i++) {
			hash = (hash << 5) - hash + key.charCodeAt(i);
			hash |= 0;
		}
		return Math.abs(hash) % 3;
	}

	function rebalanceWorkers() {
		const activeWorkers = workers.filter((w) => w.status === 'active');
		if (activeWorkers.length === 0) {
			workers.forEach((w) => (w.assignedPartitions = []));
			return;
		}

		// Reset assignments
		workers.forEach((w) => (w.assignedPartitions = []));

		// Round-robin assign partitions 0, 1, 2
		[0, 1, 2].forEach((p, idx) => {
			const assignedWorker = activeWorkers[idx % activeWorkers.length];
			assignedWorker.assignedPartitions.push(p);
		});

		toast.warning(`Partition Rebalance Selesai: ${activeWorkers.length} worker aktif melayani 3 partisi.`);
	}

	function toggleWorkerHealth(workerId: string) {
		const worker = workers.find((w) => w.id === workerId);
		if (!worker) return;

		worker.status = worker.status === 'active' ? 'dead' : 'active';
		if (worker.status === 'dead') {
			toast.error(`${worker.name} CRASHED! Memicu consumer group rebalance...`);
		} else {
			toast.success(`${worker.name} Pulih & bergabung ke consumer group.`);
		}
		rebalanceWorkers();
	}

	function addWorker() {
		if (workers.length >= 6) {
			toast.warning('Maksimal 6 worker pada simulasi ini.');
			return;
		}
		const newId = `w-${workers.length + 1}`;
		workers.push({
			id: newId,
			name: `Worker ${String.fromCharCode(65 + workers.length)}`,
			status: 'active',
			assignedPartitions: [],
		});
		toast.success('Worker baru ditambahkan. Rebalancing...');
		rebalanceWorkers();
	}

	function publishMessage() {
		const key = msgKey.trim();
		if (!key) {
			toast.error('Partition key tidak boleh kosong.');
			return;
		}

		const partitionIdx = getPartitionForKey(key);
		const newOffset = partitions[partitionIdx].length;
		const now = new Date();
		const timeStr = now.toTimeString().split(' ')[0];

		partitions[partitionIdx].push({
			id: `m-${Date.now().toString().slice(-4)}`,
			offset: newOffset,
			key,
			payload: msgPayload,
			retries: 0,
			timestamp: timeStr,
		});

		toast.success(`Pesan dipublikasikan ke Partition [${partitionIdx}] (Offset: ${newOffset})`);
	}

	function consumeNext(pIdx: number, simulateError = false) {
		const part = partitions[pIdx];
		const curOffset = consumerOffsets[pIdx];
		if (curOffset >= part.length) {
			toast.info(`Partition ${pIdx} up-to-date (Lag: 0). Tidak ada pesan baru.`);
			return;
		}

		const msg = part[curOffset];

		if (simulateError) {
			msg.retries += 1;
			if (msg.retries >= 3) {
				// Move to DLQ
				dlq.push({
					...msg,
					failureReason: 'Max retry limit (3) exceeded. Unhandled exception in consumer.',
					originalPartition: pIdx,
				});
				consumerOffsets[pIdx] += 1; // Advance offset past failed message
				toast.error(`Pesan ${msg.id} gagal 3x! Dipindahkan ke Dead Letter Queue (DLQ).`);
			} else {
				toast.warning(`Pesan ${msg.id} gagal diproses! Retry counter: ${msg.retries}/3`);
			}
		} else {
			// Success
			consumerOffsets[pIdx] += 1;
			toast.success(`Pesan ${msg.id} (Offset ${curOffset}) diproses sukses! Committed offset diperbarui.`);
		}
	}

	function replayDlq(dlqId: string) {
		const idx = dlq.findIndex((m) => m.id === dlqId);
		if (idx === -1) return;
		const item = dlq[idx];
		dlq.splice(idx, 1);

		// Replay back to partition
		const pIdx = item.originalPartition;
		item.retries = 0;
		partitions[pIdx].push(item);
		toast.success(`Pesan ${item.id} berhasil direplay kembali ke Partition ${pIdx}!`);
	}

	function discardDlq(dlqId: string) {
		dlq = dlq.filter((m) => m.id !== dlqId);
		toast.info('Pesan dihapus dari DLQ.');
	}

	// Calculate total lag
	let totalLag = $derived.by(() => {
		return partitions.reduce((sum, p, idx) => {
			const unconsumed = Math.max(0, p.length - consumerOffsets[idx]);
			return sum + unconsumed;
		}, 0);
	});
</script>

<svelte:head>
	<title>Distributed Queue & Kafka Simulator | NextWork</title>
</svelte:head>

<div class="eventbus-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ DISTRIBUTED EVENT BUS & DLQ</div>
	</div>

	<header class="header">
		<div class="header-pre">APACHE KAFKA & DISTRIBUTED STREAMING SIMULATOR</div>
		<h1 class="page-title">Event Bus, Consumer Lag & DLQ Simulator</h1>
		<p class="page-subtitle">
			Pelajari cara kerja <strong>Partition Hashing</strong>, pantau <strong>Consumer Group Lag</strong>, uji ketahanan saat worker crash (<strong>Rebalance</strong>), dan kelola <strong>Dead Letter Queue (DLQ)</strong>.
		</p>
	</header>

	<!-- Publish Message Bar -->
	<div class="publish-card">
		<h3 class="card-head-title">📤 Producer Studio: Kirim Pesan ke Topic `orders.v1`</h3>
		<div class="pub-form">
			<div class="input-grp">
				<label for="msg-key">Partition Key (Hashing Anchor)</label>
				<input
					id="msg-key"
					type="text"
					bind:value={msgKey}
					placeholder="e.g. user_9021, order_104"
					class="mono-input"
				/>
				<span class="hint">Target: Partition <strong>[{getPartitionForKey(msgKey || '0')}]</strong></span>
			</div>

			<div class="input-grp flex-2">
				<label for="msg-payload">JSON Payload</label>
				<input
					id="msg-payload"
					type="text"
					bind:value={msgPayload}
					class="mono-input"
				/>
			</div>

			<button type="button" class="btn-publish" onclick={publishMessage}>
				Kirim Pesan →
			</button>
		</div>
	</div>

	<!-- Top Metrics Bar -->
	<div class="metrics-bar">
		<div class="metric-box">
			<span class="m-lbl">Total Topic Partitions:</span>
			<span class="m-val">3 Partisi</span>
		</div>
		<div class="metric-box">
			<span class="m-lbl">Total Consumer Lag:</span>
			<span class="m-val lag" class:alert={totalLag > 0}>{totalLag} Pesan Tertunda</span>
		</div>
		<div class="metric-box">
			<span class="m-lbl">Active Workers:</span>
			<span class="m-val">{workers.filter((w) => w.status === 'active').length} / {workers.length} Healthy</span>
		</div>
		<div class="metric-box">
			<span class="m-lbl">DLQ Count:</span>
			<span class="m-val dlq-count">{dlq.length} Failed</span>
		</div>
	</div>

	<!-- Partitions Visualization -->
	<div class="partitions-section">
		<h3 class="section-title">📦 Topic Partitions (`orders.v1`)</h3>
		<div class="partitions-grid">
			{#each partitions as partition, pIdx}
				{@const lag = Math.max(0, partition.length - consumerOffsets[pIdx])}
				<div class="partition-card">
					<div class="part-header">
						<span class="part-name">Partition {pIdx}</span>
						<span class="part-lag" class:has-lag={lag > 0}>Lag: {lag}</span>
					</div>

					<div class="part-assigned">
						<span class="lbl">Handled By:</span>
						{#each workers.filter((w) => w.assignedPartitions.includes(pIdx) && w.status === 'active') as w}
							<span class="worker-tag">{w.name}</span>
						{:else}
							<span class="worker-tag dead">No Worker (Rebalancing...)</span>
						{/each}
					</div>

					<!-- Queue Track -->
					<div class="queue-track">
						{#each partition as msg, idx}
							{@const isCommitted = idx < consumerOffsets[pIdx]}
							{@const isNext = idx === consumerOffsets[pIdx]}
							<div
								class="msg-bubble"
								class:committed={isCommitted}
								class:next={isNext}
								class:has-retry={msg.retries > 0}
							>
								<div class="msg-head">
									<span class="offset">#{msg.offset}</span>
									<span class="time">{msg.timestamp}</span>
								</div>
								<div class="msg-key mono">Key: {msg.key}</div>
								{#if msg.retries > 0}
									<span class="retry-badge">Retry {msg.retries}/3</span>
								{/if}
								{#if isCommitted}
									<span class="done-badge">✓ Processed</span>
								{/if}
							</div>
						{/each}
					</div>

					<!-- Actions for this Partition -->
					<div class="part-actions">
						<button
							type="button"
							class="btn-consume"
							onclick={() => consumeNext(pIdx, false)}
							disabled={lag === 0}
						>
							⚡ Process Next
						</button>
						<button
							type="button"
							class="btn-fail"
							onclick={() => consumeNext(pIdx, true)}
							disabled={lag === 0}
						>
							⚠️ Inject Failure
						</button>
					</div>
				</div>
			{/each}
		</div>
	</div>

	<!-- Bottom Grid: Consumer Group Workers & Dead Letter Queue (DLQ) -->
	<div class="bottom-grid">
		<!-- Left: Consumer Group & Workers -->
		<div class="card-workers">
			<div class="card-head-flex">
				<h3 class="head-title">👷 Consumer Group: `order-processing-group`</h3>
				<button type="button" class="btn-add-worker" onclick={addWorker}>+ Tambah Worker</button>
			</div>
			<p class="card-sub">Klik status worker untuk mensimulasikan crash dan melihat rebalance otomatis.</p>

			<div class="workers-list">
				{#each workers as worker}
					<div class="worker-row" class:is-dead={worker.status === 'dead'}>
						<div class="w-info">
							<span class="w-status-dot" class:active={worker.status === 'active'}></span>
							<span class="w-name">{worker.name}</span>
							<span class="w-id mono">({worker.id})</span>
						</div>

						<div class="w-partitions">
							{#if worker.status === 'active'}
								{#each worker.assignedPartitions as p}
									<span class="p-pill">Partition {p}</span>
								{:else}
									<span class="p-pill idle">Idle (Unassigned)</span>
								{/each}
							{:else}
								<span class="p-pill dead">OFFLINE</span>
							{/if}
						</div>

						<button
							type="button"
							class="btn-crash-toggle"
							class:revive={worker.status === 'dead'}
							onclick={() => toggleWorkerHealth(worker.id)}
						>
							{worker.status === 'active' ? 'Kill Worker 💥' : 'Revive Worker 💚'}
						</button>
					</div>
				{/each}
			</div>
		</div>

		<!-- Right: Dead Letter Queue (DLQ) -->
		<div class="card-dlq">
			<div class="card-head-flex">
				<h3 class="head-title">💀 Dead Letter Queue (DLQ) ({dlq.length})</h3>
				<span class="dlq-badge">Poison Pill Quarantine</span>
			</div>
			<p class="card-sub">Pesan yang gagal diproses setelah 3x retry otomatis diisolasi di sini untuk audit.</p>

			{#if dlq.length === 0}
				<div class="dlq-empty">
					<span>✅ DLQ Bersih. Tidak ada pesan yang tertolak atau poison pill.</span>
				</div>
			{:else}
				<div class="dlq-items">
					{#each dlq as item}
						<div class="dlq-item">
							<div class="dlq-top">
								<span class="mono bold">{item.id} (Key: {item.key})</span>
								<span class="dlq-time">{item.timestamp}</span>
							</div>
							<div class="dlq-reason">
								<strong>Error:</strong> {item.failureReason}
							</div>
							<div class="dlq-payload mono">{item.payload}</div>
							<div class="dlq-actions">
								<button type="button" class="btn-replay" onclick={() => replayDlq(item.id)}>
									🔄 Replay ke Partition {item.originalPartition}
								</button>
								<button type="button" class="btn-discard" onclick={() => discardDlq(item.id)}>
									🗑️ Discard
								</button>
							</div>
						</div>
					{/each}
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.eventbus-page {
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

	.publish-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.card-head-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.pub-form {
		display: flex;
		gap: 1rem;
		align-items: flex-end;
		flex-wrap: wrap;
	}

	.input-grp {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
		flex: 1;
		min-width: 200px;
	}

	.input-grp.flex-2 {
		flex: 2;
		min-width: 300px;
	}

	.input-grp label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
	}

	.mono-input {
		font-family: monospace;
		font-size: 0.85rem;
		padding: 0.45rem 0.6rem;
		border: 1px solid #ded8cc;
		border-radius: 5px;
		background: #f8f6f1;
		color: #1a202c;
	}

	.hint {
		font-size: 0.7rem;
		color: #718096;
	}

	.btn-publish {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem 1.25rem;
		font-weight: 700;
		font-size: 0.85rem;
		cursor: pointer;
		height: 38px;
	}

	.btn-publish:hover {
		background: #142842;
	}

	.metrics-bar {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.metric-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.m-lbl { font-size: 0.72rem; font-weight: 700; color: #718096; }
	.m-val { font-size: 1.1rem; font-weight: 800; color: #1e3a5f; }
	.m-val.lag.alert { color: #a63d40; }
	.m-val.dlq-count { color: #d97706; }

	.section-title {
		font-size: 1.1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.partitions-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1.25rem;
		margin-bottom: 2rem;
	}

	@media (max-width: 900px) {
		.partitions-grid {
			grid-template-columns: 1fr;
		}
	}

	.partition-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
	}

	.part-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-bottom: 0.5rem;
		border-bottom: 1px solid #f0eee6;
	}

	.part-name { font-weight: 700; color: #1e3a5f; font-size: 0.9rem; }
	.part-lag { font-size: 0.72rem; font-weight: 700; color: #718096; }
	.part-lag.has-lag { color: #a63d40; }

	.part-assigned {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		padding: 0.4rem 0;
		font-size: 0.75rem;
		color: #718096;
	}

	.worker-tag {
		background: #e6f4ea;
		color: #2d7a4f;
		font-weight: 700;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
		font-size: 0.7rem;
	}

	.worker-tag.dead {
		background: #fee2e2;
		color: #a63d40;
	}

	.queue-track {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem;
		min-height: 220px;
		max-height: 280px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		margin: 0.75rem 0;
	}

	.msg-bubble {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem;
		font-size: 0.75rem;
	}

	.msg-bubble.next {
		border-left: 4px solid #3b82f6;
		background: #eff6ff;
	}

	.msg-bubble.committed {
		opacity: 0.6;
		background: #f9fafb;
	}

	.msg-bubble.has-retry {
		border-left: 4px solid #f59e0b;
	}

	.msg-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.68rem;
		color: #718096;
		margin-bottom: 0.2rem;
	}

	.offset { font-weight: 800; color: #1e3a5f; }
	.msg-key { color: #1e3a5f; font-weight: 600; font-size: 0.72rem; }
	.retry-badge { font-size: 0.65rem; background: #fef3c7; color: #b8860b; padding: 0.1rem 0.35rem; border-radius: 3px; font-weight: 700; }
	.done-badge { font-size: 0.65rem; color: #2d7a4f; font-weight: 700; }

	.part-actions {
		display: flex;
		gap: 0.5rem;
		margin-top: auto;
	}

	.btn-consume {
		flex: 1;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.4rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-consume:disabled, .btn-fail:disabled {
		opacity: 0.4;
		cursor: not-allowed;
	}

	.btn-fail {
		background: #fef2f2;
		color: #a63d40;
		border: 1px solid #fecaca;
		border-radius: 4px;
		padding: 0.4rem 0.6rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
	}

	.bottom-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 900px) {
		.bottom-grid {
			grid-template-columns: 1fr;
		}
	}

	.card-workers, .card-dlq {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head-flex {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.25rem;
	}

	.head-title { font-size: 0.95rem; font-weight: 700; color: #1e3a5f; margin: 0; }
	.card-sub { font-size: 0.78rem; color: #718096; margin: 0 0 1rem; }

	.btn-add-worker {
		font-size: 0.75rem;
		font-weight: 700;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		cursor: pointer;
	}

	.workers-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.worker-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.6rem 0.75rem;
		border-radius: 6px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
	}

	.worker-row.is-dead {
		opacity: 0.6;
		background: #fff5f5;
	}

	.w-info {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.w-status-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #a63d40;
	}

	.w-status-dot.active {
		background: #2d7a4f;
	}

	.w-name { font-size: 0.82rem; font-weight: 700; color: #1e3a5f; }
	.w-id { font-size: 0.72rem; color: #718096; }

	.w-partitions {
		display: flex;
		gap: 0.35rem;
	}

	.p-pill {
		font-size: 0.68rem;
		background: #e0f2fe;
		color: #0369a1;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
		font-weight: 700;
	}

	.p-pill.idle { background: #e2e8f0; color: #64748b; }
	.p-pill.dead { background: #fee2e2; color: #a63d40; }

	.btn-crash-toggle {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.25rem 0.55rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #ffffff;
		cursor: pointer;
	}

	.btn-crash-toggle.revive {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #2d7a4f;
	}

	.dlq-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #fee2e2;
		color: #a63d40;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.dlq-empty {
		padding: 2rem;
		text-align: center;
		font-size: 0.85rem;
		color: #2d7a4f;
		background: #f8f6f1;
		border-radius: 6px;
	}

	.dlq-items {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		max-height: 320px;
		overflow-y: auto;
	}

	.dlq-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.dlq-top {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
	}

	.dlq-reason {
		font-size: 0.72rem;
		color: #a63d40;
		background: #fee2e2;
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
	}

	.dlq-payload {
		font-size: 0.72rem;
		color: #4a5568;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
		overflow-x: auto;
	}

	.dlq-actions {
		display: flex;
		gap: 0.5rem;
		margin-top: 0.25rem;
	}

	.btn-replay {
		font-size: 0.72rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.3rem 0.6rem;
		cursor: pointer;
	}

	.btn-discard {
		font-size: 0.72rem;
		font-weight: 700;
		background: #ffffff;
		color: #718096;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.3rem 0.6rem;
		cursor: pointer;
	}
</style>
