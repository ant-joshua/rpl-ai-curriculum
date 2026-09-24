<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface SpanItem {
		id: string;
		parentId: string | null;
		service: string;
		name: string;
		offsetMs: number;
		durationMs: number;
		status: 'ok' | 'error' | 'warning';
		type: 'http' | 'db' | 'cache' | 'rpc' | 'internal';
		attributes: Record<string, string | number | boolean>;
	}

	let activeScenario = $state<'checkout' | 'feed' | 'ai'>('checkout');
	let selectedSpanId = $state<string | null>('s1');

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	const SCENARIOS: Record<'checkout' | 'feed' | 'ai', { title: string; spans: SpanItem[]; totalDurationMs: number }> = {
		checkout: {
			title: 'POST /api/v1/orders/checkout (E-Commerce Multi-Service)',
			totalDurationMs: 1450,
			spans: [
				{ id: 's1', parentId: null, service: 'api-gateway', name: 'POST /api/v1/orders/checkout', offsetMs: 0, durationMs: 1450, status: 'ok', type: 'http', attributes: { 'http.status_code': 200, 'http.route': '/orders/checkout', 'client.ip': '103.24.52.12' } },
				{ id: 's2', parentId: 's1', service: 'auth-service', name: 'VerifyBearerToken(JWT)', offsetMs: 15, durationMs: 45, status: 'ok', type: 'rpc', attributes: { 'auth.user_id': 'usr_9921', 'jwt.algorithm': 'RS256' } },
				{ id: 's3', parentId: 's1', service: 'order-service', name: 'CreateOrderTransaction', offsetMs: 65, durationMs: 1370, status: 'ok', type: 'internal', attributes: { 'order.items_count': 4, 'order.amount': 450000 } },
				{ id: 's4', parentId: 's3', service: 'db-postgres', name: 'SELECT * FROM users WHERE id = $1', offsetMs: 80, durationMs: 25, status: 'ok', type: 'db', attributes: { 'db.system': 'postgresql', 'db.statement': 'SELECT * FROM users WHERE id = $1', 'rows.returned': 1 } },
				{ id: 's5', parentId: 's3', service: 'db-postgres', name: 'SELECT * FROM products WHERE id = 101', offsetMs: 110, durationMs: 35, status: 'warning', type: 'db', attributes: { 'db.system': 'postgresql', 'db.statement': 'SELECT * FROM products WHERE id = 101', 'notice': 'N+1 detected' } },
				{ id: 's6', parentId: 's3', service: 'db-postgres', name: 'SELECT * FROM products WHERE id = 102', offsetMs: 150, durationMs: 40, status: 'warning', type: 'db', attributes: { 'db.system': 'postgresql', 'db.statement': 'SELECT * FROM products WHERE id = 102', 'notice': 'N+1 detected' } },
				{ id: 's7', parentId: 's3', service: 'db-postgres', name: 'SELECT * FROM products WHERE id = 103', offsetMs: 195, durationMs: 38, status: 'warning', type: 'db', attributes: { 'db.system': 'postgresql', 'db.statement': 'SELECT * FROM products WHERE id = 103', 'notice': 'N+1 detected' } },
				{ id: 's8', parentId: 's3', service: 'payment-gateway', name: 'POST https://api.midtrans.com/v2/charge', offsetMs: 250, durationMs: 980, status: 'warning', type: 'http', attributes: { 'http.status_code': 200, 'net.peer.name': 'api.midtrans.com', 'payment.method': 'qris' } },
				{ id: 's9', parentId: 's3', service: 'kafka-broker', name: 'ProduceEvent(order.created)', offsetMs: 1240, durationMs: 30, status: 'ok', type: 'rpc', attributes: { 'messaging.destination': 'order.created', 'messaging.payload_bytes': 1024 } },
				{ id: 's10', parentId: 's3', service: 'cache-redis', name: 'SETEX order:order_491 3600', offsetMs: 1275, durationMs: 12, status: 'ok', type: 'cache', attributes: { 'db.system': 'redis', 'redis.key': 'order:order_491' } },
			],
		},
		feed: {
			title: 'GET /api/v1/social/feed (Cache Miss & Heavy Table Scan)',
			totalDurationMs: 620,
			spans: [
				{ id: 'f1', parentId: null, service: 'edge-cloudflare', name: 'GET /api/v1/social/feed', offsetMs: 0, durationMs: 620, status: 'ok', type: 'http', attributes: { 'http.status_code': 200, 'cf.colo': 'CGK', 'cf.edge_time': 12 } },
				{ id: 'f2', parentId: 'f1', service: 'redis-cluster', name: 'GET user:feed:usr_9921', offsetMs: 18, durationMs: 8, status: 'ok', type: 'cache', attributes: { 'redis.hit': false, 'notice': 'Cache Miss!' } },
				{ id: 'f3', parentId: 'f1', service: 'backend-go', name: 'ComputePersonalizedFeed', offsetMs: 30, durationMs: 580, status: 'ok', type: 'internal', attributes: { 'algorithm': 'collaborative_filtering' } },
				{ id: 'f4', parentId: 'f3', service: 'db-postgres', name: 'SELECT * FROM posts JOIN follows ON ... ORDER BY created_at DESC', offsetMs: 50, durationMs: 480, status: 'error', type: 'db', attributes: { 'db.system': 'postgresql', 'execution.plan': 'Seq Scan on posts (cost=0.00..18450.00 rows=1000000)', 'warning': 'Missing index on (user_id, created_at)' } },
				{ id: 'f5', parentId: 'f3', service: 'redis-cluster', name: 'SET user:feed:usr_9921 [json]', offsetMs: 540, durationMs: 15, status: 'ok', type: 'cache', attributes: { 'redis.ttl': 300 } },
			],
		},
		ai: {
			title: 'POST /api/v1/ai/rag-search (Vector Search & LLM Stream)',
			totalDurationMs: 890,
			spans: [
				{ id: 'a1', parentId: null, service: 'gateway-fastapi', name: 'POST /api/v1/ai/rag-search', offsetMs: 0, durationMs: 890, status: 'ok', type: 'http', attributes: { 'http.status_code': 200, 'model': 'deepseek-coder' } },
				{ id: 'a2', parentId: 'a1', service: 'embedding-worker', name: 'ComputeEmbedding("Postgres scaling")', offsetMs: 20, durationMs: 65, status: 'ok', type: 'rpc', attributes: { 'vector.dimensions': 1536, 'model': 'text-embedding-3-small' } },
				{ id: 'a3', parentId: 'a1', service: 'qdrant-vector-db', name: 'QueryNearestNeighbors(top_k=5)', offsetMs: 90, durationMs: 110, status: 'ok', type: 'db', attributes: { 'db.system': 'qdrant', 'qdrant.collection': 'system-design-docs', 'hnsw.ef_search': 64 } },
				{ id: 'a4', parentId: 'a1', service: 'llm-gateway', name: 'StreamingCompletion(chat/completions)', offsetMs: 210, durationMs: 670, status: 'ok', type: 'http', attributes: { 'tokens.prompt': 1420, 'tokens.completion': 380, 'llm.ttft_ms': 180 } },
			],
		},
	};

	let currentScenario = $derived(SCENARIOS[activeScenario]);
	let selectedSpan = $derived(currentScenario.spans.find((s) => s.id === selectedSpanId) || currentScenario.spans[0]);

	// Heuristic Bottleneck Alerts
	let bottlenecks = $derived.by(() => {
		const alerts: { title: string; desc: string; type: 'warning' | 'error' | 'info' }[] = [];
		const spans = currentScenario.spans;

		// 1. Check for N+1 DB Queries
		const dbSpans = spans.filter((s) => s.type === 'db');
		if (dbSpans.length >= 3) {
			alerts.push({
				title: 'N+1 Database Query Pattern Detected',
				desc: `Terdapat ${dbSpans.length} panggilan database sequential. Disarankan menggunakan batch query \`SELECT ... WHERE id IN (...)\` atau JOIN untuk menghemat latency.`,
				type: 'error',
			});
		}

		// 2. Check for External Third-Party Slowness (> 800ms)
		const slowThirdParty = spans.find((s) => s.service.includes('payment') || s.service.includes('external') || s.durationMs > 800);
		if (slowThirdParty) {
			alerts.push({
				title: `Critical Path Bottleneck: ${slowThirdParty.service}`,
				desc: `Span "${slowThirdParty.name}" memakan ${slowThirdParty.durationMs}ms (${((slowThirdParty.durationMs / currentScenario.totalDurationMs) * 100).toFixed(0)}% total durasi). Pertimbangkan webhook asinkron atau timeout guard.`,
				type: 'warning',
			});
		}

		// 3. Cache Miss Alert
		const cacheMiss = spans.find((s) => s.attributes['notice'] === 'Cache Miss!' || s.attributes['redis.hit'] === false);
		if (cacheMiss) {
			alerts.push({
				title: 'Cold Cache Miss Overhead',
				desc: 'Cache miss memicu query database scan penuh. Gunakan Cache Stampede Protection (Mutex / Singleflight) untuk mencegah lonjakan beban database.',
				type: 'info',
			});
		}

		return alerts;
	});

	function selectSpan(id: string) {
		selectedSpanId = id;
	}
</script>

<svelte:head>
	<title>Distributed Tracing & OpenTelemetry Analyzer | NextWork</title>
</svelte:head>

<div class="trace-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⏱️ OPENTELEMETRY TRACE WATERFALL</div>
	</div>

	<header class="header">
		<div class="header-pre">DISTRIBUTED SYSTEM OBSERVABILITY & LATENCY PROFILER</div>
		<h1 class="page-title">OpenTelemetry Trace Waterfall Analyzer</h1>
		<p class="page-subtitle">
			Visualisasikan alur mikroservis terdistribusi (Jaeger/Zipkin format), deteksi <strong>N+1 queries</strong>, temukan bottleneck <strong>critical path</strong>, dan audit latency span secara akurat.
		</p>
	</header>

	<!-- Scenarios Selector -->
	<div class="scenarios-row">
		<span class="label">Pilih Sampel Trace:</span>
		<button
			type="button"
			class="btn-scenario"
			class:active={activeScenario === 'checkout'}
			onclick={() => {
				activeScenario = 'checkout';
				selectedSpanId = 's1';
			}}
		>
			🛒 Checkout (N+1 DB & Payment API)
		</button>
		<button
			type="button"
			class="btn-scenario"
			class:active={activeScenario === 'feed'}
			onclick={() => {
				activeScenario = 'feed';
				selectedSpanId = 'f1';
			}}
		>
			📰 Social Feed (Cache Miss & Seq Scan)
		</button>
		<button
			type="button"
			class="btn-scenario"
			class:active={activeScenario === 'ai'}
			onclick={() => {
				activeScenario = 'ai';
				selectedSpanId = 'a1';
			}}
		>
			🤖 AI RAG (Vector DB & Stream)
		</button>

		<div class="total-badge">
			Total Latency: <strong>{currentScenario.totalDurationMs}ms</strong>
		</div>
	</div>

	<!-- Heuristic Bottlenecks Advisory Panel -->
	{#if bottlenecks.length > 0}
		<div class="bottlenecks-card">
			<div class="card-head">
				<span class="head-title">🧠 AI Heuristic Bottleneck & Root-Cause Detection ({bottlenecks.length})</span>
			</div>
			<div class="alerts-grid">
				{#each bottlenecks as b}
					<div class="b-alert {b.type}">
						<div class="b-alert-title">{b.title}</div>
						<div class="b-alert-desc">{b.desc}</div>
					</div>
				{/each}
			</div>
		</div>
	{/if}

	<!-- Main Workspace: Waterfall View & Span Details -->
	<div class="workspace-grid">
		<!-- Left: Waterfall Timeline -->
		<div class="waterfall-card">
			<div class="waterfall-header">
				<span class="col-service">Service & Span Name</span>
				<div class="timeline-scale">
					<span>0ms</span>
					<span>{(currentScenario.totalDurationMs / 2).toFixed(0)}ms</span>
					<span>{currentScenario.totalDurationMs}ms</span>
				</div>
			</div>

			<div class="spans-list">
				{#each currentScenario.spans as span}
					{@const leftPercent = (span.offsetMs / currentScenario.totalDurationMs) * 100}
					{@const widthPercent = Math.max(1.5, (span.durationMs / currentScenario.totalDurationMs) * 100)}
					<div
						class="span-row"
						class:selected={selectedSpanId === span.id}
						class:is-child={span.parentId !== null}
						onclick={() => selectSpan(span.id)}
					>
						<div class="span-info">
							<span class="type-icon type-{span.type}">
								{span.type === 'db' ? '🗄️' : span.type === 'cache' ? '⚡' : span.type === 'rpc' ? '📡' : '🌐'}
							</span>
							<div class="span-names">
								<span class="svc-name">{span.service}</span>
								<span class="op-name" title={span.name}>{span.name}</span>
							</div>
							<span class="span-dur">{span.durationMs}ms</span>
						</div>

						<div class="span-bar-track">
							<div
								class="span-bar bar-{span.type} bar-{span.status}"
								style="left: {leftPercent}%; width: {widthPercent}%;"
							>
								<span class="bar-text">{span.durationMs}ms</span>
							</div>
						</div>
					</div>
				{/each}
			</div>
		</div>

		<!-- Right: Span Inspector Drawer -->
		<div class="inspector-card">
			<h3 class="inspector-title">🔍 Span Attributes Inspector</h3>

			{#if selectedSpan}
				<div class="detail-section">
					<div class="prop-row"><span class="k">Span ID:</span><span class="v mono">{selectedSpan.id}</span></div>
					<div class="prop-row"><span class="k">Service:</span><span class="v bold">{selectedSpan.service}</span></div>
					<div class="prop-row"><span class="k">Operation:</span><span class="v">{selectedSpan.name}</span></div>
					<div class="prop-row"><span class="k">Duration:</span><span class="v dur">{selectedSpan.durationMs} ms</span></div>
					<div class="prop-row"><span class="k">Start Offset:</span><span class="v">+{selectedSpan.offsetMs} ms</span></div>
					<div class="prop-row">
						<span class="k">Status:</span>
						<span class="badge-status status-{selectedSpan.status}">{selectedSpan.status.toUpperCase()}</span>
					</div>
				</div>

				<h4 class="meta-title">OpenTelemetry Attributes (Tags)</h4>
				<div class="attributes-table">
					{#each Object.entries(selectedSpan.attributes) as [attrKey, attrVal]}
						<div class="attr-row">
							<span class="attr-k mono">{attrKey}</span>
							<span class="attr-v mono">{attrVal}</span>
						</div>
					{/each}
				</div>
			{/if}
		</div>
	</div>
</div>

<style>
	.trace-page {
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

	.scenarios-row {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.6rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1rem;
		margin-bottom: 1.5rem;
	}

	.label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-scenario {
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border: 1px solid #ded8cc;
		background: #ffffff;
		border-radius: 6px;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-scenario.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.total-badge {
		margin-left: auto;
		font-size: 0.82rem;
		color: #4a5568;
	}

	.total-badge strong {
		color: #a63d40;
		font-family: monospace;
		font-size: 0.9rem;
	}

	.bottlenecks-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.card-head {
		margin-bottom: 0.75rem;
	}

	.head-title {
		font-size: 0.9rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.alerts-grid {
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.b-alert {
		padding: 0.6rem 0.85rem;
		border-radius: 6px;
		border-left: 4px solid #ded8cc;
	}

	.b-alert.error {
		background: #fef2f2;
		border-color: #dc2626;
	}

	.b-alert.warning {
		background: #fffbeb;
		border-color: #f59e0b;
	}

	.b-alert.info {
		background: #eff6ff;
		border-color: #3b82f6;
	}

	.b-alert-title {
		font-size: 0.82rem;
		font-weight: 700;
		margin-bottom: 0.2rem;
		color: #1a202c;
	}

	.b-alert-desc {
		font-size: 0.78rem;
		color: #4a5568;
		line-height: 1.4;
	}

	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 340px;
		gap: 1.5rem;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
	}

	.waterfall-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.waterfall-header {
		display: grid;
		grid-template-columns: 280px 1fr;
		gap: 1rem;
		padding-bottom: 0.6rem;
		border-bottom: 2px solid #ded8cc;
		font-size: 0.75rem;
		font-weight: 700;
		color: #718096;
	}

	.timeline-scale {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
	}

	.spans-list {
		display: flex;
		flex-direction: column;
	}

	.span-row {
		display: grid;
		grid-template-columns: 280px 1fr;
		gap: 1rem;
		align-items: center;
		padding: 0.6rem 0.4rem;
		border-bottom: 1px solid #f0eee6;
		cursor: pointer;
		transition: background 0.15s;
	}

	.span-row:hover {
		background: #f8f6f1;
	}

	.span-row.selected {
		background: #edf2f7;
	}

	.span-row.is-child {
		padding-left: 1.25rem;
	}

	.span-info {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		overflow: hidden;
	}

	.type-icon {
		font-size: 0.85rem;
	}

	.span-names {
		display: flex;
		flex-direction: column;
		overflow: hidden;
		flex: 1;
	}

	.svc-name {
		font-size: 0.68rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.op-name {
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.span-dur {
		font-family: monospace;
		font-size: 0.72rem;
		color: #4a5568;
	}

	.span-bar-track {
		position: relative;
		height: 20px;
		background: #f8f6f1;
		border-radius: 3px;
	}

	.span-bar {
		position: absolute;
		height: 100%;
		border-radius: 3px;
		display: flex;
		align-items: center;
		padding: 0 0.35rem;
		box-sizing: border-box;
		overflow: hidden;
	}

	.bar-http { background: #3b82f6; }
	.bar-db { background: #8b5cf6; }
	.bar-cache { background: #f59e0b; }
	.bar-rpc { background: #10b981; }
	.bar-internal { background: #64748b; }

	.bar-warning { background: #f59e0b; }
	.bar-error { background: #ef4444; }

	.bar-text {
		font-size: 0.65rem;
		color: #ffffff;
		font-weight: 700;
		white-space: nowrap;
	}

	.inspector-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.inspector-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
		border-bottom: 1px solid #f0eee6;
		padding-bottom: 0.5rem;
	}

	.detail-section {
		display: flex;
		flex-direction: column;
		gap: 0.45rem;
		margin-bottom: 1.25rem;
		font-size: 0.8rem;
	}

	.prop-row {
		display: flex;
		justify-content: space-between;
		color: #4a5568;
	}

	.mono { font-family: monospace; }
	.bold { font-weight: 700; color: #1e3a5f; }
	.dur { font-family: monospace; font-weight: 700; color: #a63d40; }

	.badge-status {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
	}

	.status-ok { background: #e6f4ea; color: #2d7a4f; }
	.status-warning { background: #fef3c7; color: #b8860b; }
	.status-error { background: #fee2e2; color: #a63d40; }

	.meta-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.attributes-table {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.attr-row {
		display: flex;
		flex-direction: column;
		background: #f8f6f1;
		padding: 0.4rem 0.5rem;
		border-radius: 4px;
		font-size: 0.72rem;
	}

	.attr-k { color: #718096; font-weight: 600; margin-bottom: 0.15rem; }
	.attr-v { color: #1e3a5f; word-break: break-all; }
</style>
