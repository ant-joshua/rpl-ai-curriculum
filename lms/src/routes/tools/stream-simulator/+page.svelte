<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface StreamMessage {
		offset: number;
		key: string;
		type: string;
		payload: string;
		timestamp: string;
		isPoison?: boolean;
	}

	interface ConsumerInstance {
		id: string;
		name: string;
		assignedPartitions: number[];
		status: 'ALIVE' | 'CRASHED' | 'REBALANCING';
		processedCount: number;
	}

	// Topic Partitions state
	let topicName = $state('orders-v1');
	let partitions = $state<StreamMessage[][]>([
		[
			{ offset: 0, key: 'usr-101', type: 'OrderCreated', payload: '{"amount": 120000}', timestamp: '11:00:01' },
			{ offset: 1, key: 'usr-104', type: 'PaymentApproved', payload: '{"amount": 450000}', timestamp: '11:00:04' }
		],
		[
			{ offset: 0, key: 'usr-102', type: 'OrderCreated', payload: '{"amount": 89000}', timestamp: '11:00:02' }
		],
		[
			{ offset: 0, key: 'usr-103', type: 'InventoryLocked', payload: '{"sku": "SKU-99"}', timestamp: '11:00:03' }
		]
	]);

	// Dead Letter Queue (DLQ) state
	let dlq = $state<StreamMessage[]>([]);

	// Producer Form state
	let inputKey = $state('usr-888');
	let inputType = $state('OrderCreated');
	let inputPayload = $state('{"order_id": "ORD-991", "total": 250000}');
	let isPoisonInput = $state(false);

	// Consumer Group State
	let consumers = $state<ConsumerInstance[]>([
		{ id: 'w1', name: 'OrderWorker-Alpha', assignedPartitions: [0, 1], status: 'ALIVE', processedCount: 3 },
		{ id: 'w2', name: 'OrderWorker-Beta', assignedPartitions: [2], status: 'ALIVE', processedCount: 1 }
	]);

	let consumerOffsets = $state<number[]>([2, 1, 1]); // Current processed offset per partition
	let isRebalancing = $state(false);

	// Derived metrics
	const totalProduced = $derived(partitions.reduce((acc, p) => acc + p.length, 0));
	const totalLags = $derived(
		partitions.reduce((acc, p, idx) => acc + Math.max(0, p.length - (consumerOffsets[idx] || 0)), 0)
	);

	function hashKeyToPartition(key: string, numPartitions = 3): number {
		let hash = 0;
		for (let i = 0; i < key.length; i++) {
			hash = (hash << 5) - hash + key.charCodeAt(i);
			hash |= 0;
		}
		return Math.abs(hash) % numPartitions;
	}

	function publishEvent() {
		const key = inputKey.trim() || 'default-key';
		const targetPartition = hashKeyToPartition(key, partitions.length);
		const currentPartition = partitions[targetPartition];
		const nextOffset = currentPartition.length;

		const msg: StreamMessage = {
			offset: nextOffset,
			key,
			type: isPoisonInput ? 'CORRUPTED_PAYLOAD' : inputType,
			payload: isPoisonInput ? '!!!CORRUPTED_BYTE_HEADER_ERR!!!' : inputPayload,
			timestamp: new Date().toLocaleTimeString('id-ID'),
			isPoison: isPoisonInput
		};

		partitions[targetPartition] = [...partitions[targetPartition], msg];

		if (isPoisonInput) {
			addToast(`🚨 Poison pill dipublikasikan ke Partition-${targetPartition}!`, 'warning');
		} else {
			addToast(`✓ Event [${msg.type}] terkirim ke Partition-${targetPartition} (offset: ${nextOffset})`, 'success');
		}

		// Auto trigger consumer loop after delay
		setTimeout(() => {
			consumeNext(targetPartition);
		}, 600);
	}

	function consumeNext(partitionIdx: number) {
		const targetP = partitions[partitionIdx];
		const currentOffset = consumerOffsets[partitionIdx] || 0;

		if (currentOffset >= targetP.length) return;

		const msg = targetP[currentOffset];
		const assignedWorker = consumers.find(c => c.assignedPartitions.includes(partitionIdx) && c.status === 'ALIVE');

		if (!assignedWorker) {
			addToast(`⚠️ Tidak ada active consumer untuk Partition-${partitionIdx}! Lag meningkat.`, 'error');
			return;
		}

		if (msg.isPoison) {
			// Trigger poison pill DLQ handling
			addToast(`❌ Worker [${assignedWorker.name}] gagal deserialize event di P-${partitionIdx}!`, 'error');
			setTimeout(() => {
				addToast(`🔄 Retry 3x failed. Mengalihkan event ke Dead-Letter Queue (DLQ)...`, 'warning');
				dlq = [...dlq, msg];
				consumerOffsets[partitionIdx] = currentOffset + 1;
				assignedWorker.processedCount += 1;
			}, 1000);
		} else {
			consumerOffsets[partitionIdx] = currentOffset + 1;
			assignedWorker.processedCount += 1;
		}
	}

	function triggerCrashWorker(workerId: string) {
		const w = consumers.find(c => c.id === workerId);
		if (!w) return;

		if (w.status === 'CRASHED') {
			// Recover
			w.status = 'ALIVE';
			triggerRebalance();
			addToast(`Worker [${w.name}] kembali ONLINE. Memulai rebalancing...`, 'info');
		} else {
			// Crash
			w.status = 'CRASHED';
			addToast(`💥 Worker [${w.name}] CRASHED! Heartbeat timeout...`, 'error');
			setTimeout(() => {
				triggerRebalance();
			}, 800);
		}
	}

	function triggerRebalance() {
		isRebalancing = true;
		addToast('⚡ KAFKA COORDINATOR: Rebalance Generation Triggered (Sticky Assignor)', 'warning');

		const aliveWorkers = consumers.filter(c => c.status === 'ALIVE');

		setTimeout(() => {
			if (aliveWorkers.length === 1) {
				aliveWorkers[0].assignedPartitions = [0, 1, 2];
			} else if (aliveWorkers.length === 2) {
				aliveWorkers[0].assignedPartitions = [0, 1];
				aliveWorkers[1].assignedPartitions = [2];
			}
			isRebalancing = false;
			addToast('✓ Rebalancing tuntas! Partisi dialihkan otomatis.', 'success');
		}, 1200);
	}

	function replayDLQ() {
		if (dlq.length === 0) return;
		const items = [...dlq];
		dlq = [];
		items.forEach(item => {
			item.isPoison = false;
			item.payload = '{"amount": 100000, "replayed": true}';
			item.type = 'ReplayedOrder';
			const targetP = hashKeyToPartition(item.key);
			partitions[targetP] = [...partitions[targetP], item];
		});
		addToast(`🔄 ${items.length} pesan DLQ berhasil di-patch & di-replay ke stream!`, 'success');
	}

	function generateSpike() {
		addToast('🚀 Memproduksi traffic spike (15 concurrent events)...', 'info');
		for (let i = 0; i < 15; i++) {
			const k = `spike-${Math.floor(Math.random() * 50)}`;
			const pIdx = hashKeyToPartition(k, partitions.length);
			partitions[pIdx] = [
				...partitions[pIdx],
				{
					offset: partitions[pIdx].length,
					key: k,
					type: 'BulkPaymentEvent',
					payload: `{"tx": ${i + 100}}`,
					timestamp: new Date().toLocaleTimeString('id-ID')
				}
			];
		}
	}
</script>

<svelte:head>
	<title>Distributed Event Stream & Kafka Simulator | NextWork Tools</title>
</svelte:head>

<div class="stream-sim-page">
	<header class="stream-header">
		<div>
			<div class="breadcrumb-strip mono">
				<a href="/tracks">LMS & STUDIOS</a>
				<span class="sep">/</span>
				<span>EVENT STREAM & KAFKA LAB</span>
			</div>
			<h1 class="page-title">Distributed Event Stream & Kafka Simulator</h1>
			<p class="page-sub">
				Simulator arsitektur event-driven real-time: partisi topic, konsistensi key hashing, consumer lag, protokol rebalance, dan Dead-Letter Queue (DLQ).
			</p>
		</div>

		<div class="header-badges">
			<span class="badge mono">TOPIC: {topicName} (3 PARTITIONS)</span>
			<span class="badge mono" class:text-red={totalLags > 5}>TOTAL LAG: {totalLags} MSGS</span>
		</div>
	</header>

	<!-- Controls & Presets -->
	<section class="ops-bar">
		<div class="ops-left">
			<span class="ops-label mono">STAFF EXPERIMENTS:</span>
			<button type="button" class="btn-ops mono" onclick={generateSpike}>
				⚡ 1. Burst Traffic Spike (+15 msgs)
			</button>
			<button
				type="button"
				class="btn-ops mono"
				class:poison-active={isPoisonInput}
				onclick={() => { isPoisonInput = !isPoisonInput; }}
			>
				{isPoisonInput ? '🛑 DISARM POISON PILL' : '☠️ 2. Inject Poison Pill'}
			</button>
			<button type="button" class="btn-ops mono" onclick={() => triggerCrashWorker('w2')}>
				💥 3. Crash Worker-Beta (Trigger Rebalance)
			</button>
		</div>

		{#if dlq.length > 0}
			<button type="button" class="btn-dlq-replay mono" onclick={replayDLQ}>
				🔄 REPLAY DLQ ({dlq.length} MSGS)
			</button>
		{/if}
	</section>

	<!-- Partitions Visualizer -->
	<section class="partitions-grid">
		{#each partitions as pList, pIdx}
			{@const currentOffset = consumerOffsets[pIdx] || 0}
			{@const lag = Math.max(0, pList.length - currentOffset)}
			{@const assignedW = consumers.find(c => c.assignedPartitions.includes(pIdx) && c.status === 'ALIVE')}

			<div class="partition-card">
				<div class="part-header">
					<div>
						<strong class="part-title mono">PARTITION-{pIdx}</strong>
						<span class="part-meta mono">Log End Offset: {pList.length}</span>
					</div>
					<div class="part-badges">
						<span class="lag-badge mono" class:has-lag={lag > 0}>LAG: {lag}</span>
					</div>
				</div>

				<div class="assigned-worker-row mono">
					<span>CONSUMER:</span>
					{#if isRebalancing}
						<span class="rebal-text">REBALANCING...</span>
					{:else if assignedW}
						<strong class="worker-assigned">{assignedW.name}</strong>
					{:else}
						<span class="text-red">UNASSIGNED (STARVED)</span>
					{/if}
				</div>

				<!-- Message Queue Scroll -->
				<div class="msg-queue-list">
					{#if pList.length === 0}
						<div class="empty-queue mono">Belum ada pesan di partisi ini</div>
					{:else}
						{#each pList as msg}
							<div
								class="msg-item"
								class:processed={msg.offset < currentOffset}
								class:poison-item={msg.isPoison}
							>
								<div class="msg-top mono">
									<span class="offset-tag">#{msg.offset}</span>
									<span class="msg-type">{msg.type}</span>
									<span class="msg-key">[{msg.key}]</span>
								</div>
								<div class="msg-payload mono">{msg.payload}</div>
							</div>
						{/each}
					{/if}
				</div>
			</div>
		{/each}
	</section>

	<!-- Split Studio: Producer Studio & Consumer Group Status -->
	<div class="stream-split-grid">
		<!-- Left: Event Producer Studio -->
		<section class="studio-card">
			<div class="card-head">
				<h3 class="card-title mono">📤 EVENT PRODUCER STUDIO</h3>
				<span class="card-note mono">Murmur2 Key Hashing</span>
			</div>

			<div class="producer-form">
				<div class="form-row">
					<div class="form-group flex-1">
						<label class="form-lbl mono">PARTITIONING KEY:</label>
						<input
							type="text"
							bind:value={inputKey}
							class="form-input mono"
							placeholder="contoh: usr-888, org-10"
						/>
					</div>
					<div class="form-group flex-1">
						<label class="form-lbl mono">EVENT TYPE:</label>
						<select bind:value={inputType} class="form-input mono">
							<option value="OrderCreated">OrderCreated</option>
							<option value="PaymentApproved">PaymentApproved</option>
							<option value="InventoryReserved">InventoryReserved</option>
							<option value="NotificationDispatched">NotificationDispatched</option>
						</select>
					</div>
				</div>

				<div class="form-group">
					<label class="form-lbl mono">PAYLOAD JSON:</label>
					<textarea
						bind:value={inputPayload}
						rows="3"
						class="form-textarea mono"
					></textarea>
				</div>

				<div class="form-footer">
					<span class="hash-target mono">
						Target Partition: <strong>P-{hashKeyToPartition(inputKey)}</strong>
					</span>
					<button type="button" class="btn-publish mono" onclick={publishEvent}>
						⚡ PUBLISH EVENT
					</button>
				</div>
			</div>
		</section>

		<!-- Right: Consumer Groups & DLQ -->
		<section class="studio-card">
			<div class="card-head">
				<h3 class="card-title mono">📥 CONSUMER GROUP: orders-processing-group</h3>
				<span class="card-note mono">Cooperative Sticky Protocol</span>
			</div>

			<div class="workers-list">
				{#each consumers as w}
					<div class="worker-card" class:crashed={w.status === 'CRASHED'}>
						<div class="worker-top">
							<div>
								<strong class="worker-name">{w.name}</strong>
								<span class="worker-id mono">({w.id})</span>
							</div>
							<button
								type="button"
								class="btn-crash-toggle mono"
								onclick={() => triggerCrashWorker(w.id)}
							>
								{w.status === 'CRASHED' ? 'RECOVER WORKER' : '💥 CRASH'}
							</button>
						</div>

						<div class="worker-stats mono">
							<span>Status: <strong>{w.status}</strong></span>
							<span class="sep">·</span>
							<span>Partisi: <strong>{w.status === 'CRASHED' ? 'None' : w.assignedPartitions.map(p => `P-${p}`).join(', ')}</strong></span>
							<span class="sep">·</span>
							<span>Processed: <strong>{w.processedCount} msgs</strong></span>
						</div>
					</div>
				{/each}
			</div>

			<!-- DLQ Box -->
			<div class="dlq-box" class:has-dlq={dlq.length > 0}>
				<div class="dlq-head mono">
					<span>☠️ DEAD-LETTER QUEUE (DLQ)</span>
					<strong class="dlq-count">{dlq.length} unprocessable events</strong>
				</div>
				{#if dlq.length > 0}
					<p class="dlq-desc">
						Pesan yang gagal diproses setelah 3x retry otomatis diisolasi di sini untuk mencegah poisoning pada log stream utama.
					</p>
				{/if}
			</div>
		</section>
	</div>
</div>

<style>
	.stream-sim-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 1.5rem;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.stream-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1.25rem;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
		gap: 1.5rem;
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

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		font-weight: 800;
		margin: 0 0 0.2rem 0;
	}

	.page-sub {
		font-size: 0.9rem;
		color: #64748b;
		margin: 0;
		max-width: 820px;
	}

	.header-badges {
		display: flex;
		gap: 0.5rem;
	}

	.badge {
		font-size: 0.72rem;
		font-weight: 800;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
	}

	/* Ops Bar */
	.ops-bar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1.25rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.ops-left {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.ops-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-ops {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		color: #1e3a5f;
		cursor: pointer;
	}
	.btn-ops:hover {
		background: #1e3a5f;
		color: #ffffff;
	}
	.btn-ops.poison-active {
		background: #dc2626;
		color: #ffffff;
		border-color: #dc2626;
	}

	.btn-dlq-replay {
		background: #b8860b;
		color: #ffffff;
		border: 1px solid #b8860b;
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		cursor: pointer;
	}

	/* Partitions Grid */
	.partitions-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.partition-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		height: 320px;
	}

	.part-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #f1f5f9;
		padding-bottom: 0.5rem;
	}

	.part-title {
		font-size: 0.82rem;
		color: #1e3a5f;
		display: block;
	}

	.part-meta {
		font-size: 0.68rem;
		color: #64748b;
	}

	.lag-badge {
		font-size: 0.65rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.lag-badge.has-lag {
		background: #fee2e2;
		color: #991b1b;
	}

	.assigned-worker-row {
		font-size: 0.7rem;
		color: #64748b;
		padding: 0.4rem 0;
		border-bottom: 1px solid #f1f5f9;
		display: flex;
		gap: 0.4rem;
	}

	.worker-assigned {
		color: #2d7a4f;
	}
	.rebal-text {
		color: #b8860b;
		font-weight: 700;
	}

	.msg-queue-list {
		flex: 1;
		overflow-y: auto;
		padding: 0.5rem 0;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.empty-queue {
		font-size: 0.72rem;
		color: #94a3b8;
		text-align: center;
		padding: 2rem 0;
	}

	.msg-item {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.45rem 0.6rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}
	.msg-item.processed {
		opacity: 0.65;
		background: #f1f5f9;
	}
	.msg-item.poison-item {
		border-color: #fca5a5;
		background: #fef2f2;
	}

	.msg-top {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.68rem;
	}

	.offset-tag {
		font-weight: 800;
		color: #64748b;
	}
	.msg-type {
		color: #1e3a5f;
		font-weight: 700;
	}
	.msg-key {
		color: #0284c7;
	}

	.msg-payload {
		font-size: 0.65rem;
		color: #475569;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	/* Split Studio */
	.stream-split-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	.studio-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 1px solid #f1f5f9;
		padding-bottom: 0.6rem;
	}

	.card-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.card-note {
		font-size: 0.68rem;
		color: #64748b;
	}

	.producer-form {
		display: flex;
		flex-direction: column;
		gap: 0.8rem;
	}

	.form-row {
		display: flex;
		gap: 0.8rem;
	}

	.flex-1 { flex: 1; }

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.form-lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
	}

	.form-input, .form-textarea {
		box-sizing: border-box;
		padding: 0.45rem 0.65rem;
		font-size: 0.78rem;
		border: 1px solid #cbd5e1;
		border-radius: 4px;
		background: #f8fafc;
	}

	.form-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.hash-target {
		font-size: 0.72rem;
		color: #64748b;
	}

	.btn-publish {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		font-size: 0.75rem;
		font-weight: 800;
		padding: 0.45rem 1rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-publish:hover {
		background: #0f172a;
	}

	/* Workers */
	.workers-list {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.worker-card {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.7rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}
	.worker-card.crashed {
		border-left: 4px solid #dc2626;
		background: #fef2f2;
	}

	.worker-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.worker-name {
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.worker-id {
		font-size: 0.68rem;
		color: #64748b;
	}

	.btn-crash-toggle {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		font-size: 0.65rem;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
		cursor: pointer;
	}
	.btn-crash-toggle:hover {
		background: #f1f5f9;
	}

	.worker-stats {
		font-size: 0.68rem;
		color: #64748b;
		display: flex;
		gap: 0.4rem;
	}

	/* DLQ Box */
	.dlq-box {
		background: #fafaf9;
		border: 1px dashed #ded8cc;
		border-radius: 4px;
		padding: 0.75rem;
	}
	.dlq-box.has-dlq {
		border-color: #dc2626;
		background: #fef2f2;
	}

	.dlq-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.72rem;
		font-weight: 700;
	}

	.dlq-count {
		color: #dc2626;
	}

	.dlq-desc {
		font-size: 0.68rem;
		color: #64748b;
		margin: 0.3rem 0 0 0;
	}

	.text-red { color: #dc2626; }

	@media (max-width: 1024px) {
		.partitions-grid {
			grid-template-columns: 1fr;
		}
		.stream-split-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
