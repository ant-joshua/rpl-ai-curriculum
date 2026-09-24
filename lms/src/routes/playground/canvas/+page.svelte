<script lang="ts">
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	interface ArchNode {
		id: string;
		label: string;
		type: 'gateway' | 'compute' | 'database' | 'queue' | 'storage' | 'security';
		provider: string;
		x: number;
		y: number;
	}

	interface ArchEdge {
		id: string;
		from: string;
		to: string;
		protocol: string;
	}

	let nodes = $state<ArchNode[]>([
		{ id: 'gw-1', label: 'Cloudflare / API Gateway', type: 'gateway', provider: 'Edge', x: 50, y: 120 },
		{ id: 'app-1', label: 'Backend Microservice (Docker)', type: 'compute', provider: 'Fargate', x: 280, y: 120 },
		{ id: 'db-1', label: 'PostgreSQL Primary DB', type: 'database', provider: 'RDS', x: 520, y: 60 },
		{ id: 'cache-1', label: 'Redis In-Memory Cache', type: 'database', provider: 'ElastiCache', x: 520, y: 180 },
	]);

	let edges = $state<ArchEdge[]>([
		{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTPS / TLS 1.3' },
		{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'TCP 5432 (SQL)' },
		{ id: 'e3', from: 'app-1', to: 'cache-1', protocol: 'TCP 6379 (Cache)' },
	]);

	let selectedNodeId = $state<string | null>(null);
	let connectSourceId = $state<string | null>(null);
	let activeTab = $state<'ascii' | 'terraform' | 'json'>('ascii');

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	const NODE_CATALOG = [
		{ type: 'gateway', label: 'API Gateway / CDN', provider: 'Cloudflare / AWS', icon: '🌐' },
		{ type: 'compute', label: 'Container Service', provider: 'Docker / K8s', icon: '⚡' },
		{ type: 'compute', label: 'Serverless Worker', provider: 'Lambda / Workers', icon: 'λ' },
		{ type: 'database', label: 'Relational DB', provider: 'PostgreSQL / MySQL', icon: '🗄️' },
		{ type: 'database', label: 'In-Memory Cache', provider: 'Redis / Memcached', icon: '⚡' },
		{ type: 'queue', label: 'Message Queue / PubSub', provider: 'Kafka / SQS', icon: '📨' },
		{ type: 'storage', label: 'Object Storage', provider: 'S3 / R2 Bucket', icon: '📦' },
		{ type: 'security', label: 'WAF & Shield', provider: 'Security Guard', icon: '🛡️' },
	];

	function addNode(template: typeof NODE_CATALOG[0]) {
		const newId = `node-${Date.now().toString(36).slice(-4)}`;
		const count = nodes.length;
		const x = 80 + (count % 3) * 220;
		const y = 80 + Math.floor(count / 3) * 110;

		nodes = [
			...nodes,
			{
				id: newId,
				label: template.label,
				type: template.type as any,
				provider: template.provider,
				x,
				y,
			},
		];
		toast.success(`Node "${template.label}" ditambahkan ke canvas.`);
	}

	function removeNode(id: string) {
		nodes = nodes.filter((n) => n.id !== id);
		edges = edges.filter((e) => e.from !== id && e.to !== id);
		if (selectedNodeId === id) selectedNodeId = null;
		toast.success('Node dihapus dari canvas.');
	}

	function handleConnect(id: string) {
		if (!connectSourceId) {
			connectSourceId = id;
			toast.success('Pilih node tujuan untuk menghubungkan.');
		} else if (connectSourceId === id) {
			connectSourceId = null;
		} else {
			const existing = edges.find((e) => e.from === connectSourceId && e.to === id);
			if (!existing) {
				edges = [
					...edges,
					{
						id: `edge-${Date.now()}`,
						from: connectSourceId,
						to: id,
						protocol: 'HTTPS / Internal RPC',
					},
				];
				toast.success('Koneksi arsitektur terhubung!');
			}
			connectSourceId = null;
		}
	}

	function loadPreset(presetName: string) {
		if (presetName === 'microservices') {
			nodes = [
				{ id: 'gw', label: 'Ingress Gateway', type: 'gateway', provider: 'NGINX / Cloudflare', x: 40, y: 120 },
				{ id: 'svc1', label: 'Auth Service', type: 'compute', provider: 'Docker Pod', x: 260, y: 50 },
				{ id: 'svc2', label: 'Order Service', type: 'compute', provider: 'Docker Pod', x: 260, y: 190 },
				{ id: 'mq', label: 'Event Broker', type: 'queue', provider: 'Kafka / RabbitMQ', x: 480, y: 190 },
				{ id: 'db', label: 'Cluster Database', type: 'database', provider: 'PostgreSQL', x: 480, y: 50 },
			];
			edges = [
				{ id: 'e1', from: 'gw', to: 'svc1', protocol: 'HTTPS' },
				{ id: 'e2', from: 'gw', to: 'svc2', protocol: 'HTTPS' },
				{ id: 'e3', from: 'svc2', to: 'mq', protocol: 'AMQP Publish' },
				{ id: 'e4', from: 'svc1', to: 'db', protocol: 'SQL TCP' },
			];
		} else if (presetName === 'serverless') {
			nodes = [
				{ id: 'edge', label: 'Global Edge Anycast', type: 'gateway', provider: 'Cloudflare CDN', x: 50, y: 100 },
				{ id: 'worker', label: 'Edge Worker Runtime', type: 'compute', provider: 'V8 Isolate', x: 280, y: 100 },
				{ id: 'd1', label: 'Serverless D1 SQLite', type: 'database', provider: 'Cloudflare D1', x: 510, y: 40 },
				{ id: 'r2', label: 'Asset Object Bucket', type: 'storage', provider: 'Cloudflare R2', x: 510, y: 160 },
			];
			edges = [
				{ id: 'e1', from: 'edge', to: 'worker', protocol: 'HTTP/3 0ms' },
				{ id: 'e2', from: 'worker', to: 'd1', protocol: 'D1 Direct Bind' },
				{ id: 'e3', from: 'worker', to: 'r2', protocol: 'R2 Object Stream' },
			];
		}
		toast.success(`Preset "${presetName}" berhasil dimuat.`);
	}

	let asciiBlueprint = $derived.by(() => {
		if (nodes.length === 0) return 'Canvas kosong. Tambahkan komponen di atas.';

		const lines: string[] = [];
		lines.push('+--------------------------------------------------------------+');
		lines.push('|                 CLOUD ARCHITECTURE BLUEPRINT                 |');
		lines.push('+--------------------------------------------------------------+');

		nodes.forEach((n) => {
			const conns = edges.filter((e) => e.from === n.id).map((e) => {
				const target = nodes.find((tn) => tn.id === e.to);
				return target ? `--> [${e.protocol}] --> ${target.label}` : '';
			}).filter(Boolean);

			lines.push(`\n[${n.type.toUpperCase()}] ${n.label} (${n.provider})`);
			if (conns.length > 0) {
				conns.forEach((c) => lines.push(`     |__ ${c}`));
			} else {
				lines.push('     (End Node)');
			}
		});

		lines.push('\n+--------------------------------------------------------------+');
		return lines.join('\n');
	});

	let terraformCode = $derived.by(() => {
		const blocks: string[] = [
			'# Terraform Scaffolding generated by NextWork Canvas Builder',
			'terraform {',
			'  required_version = ">= 1.5.0"',
			'}\n',
		];

		nodes.forEach((n) => {
			const cleanId = n.id.replace(/[^a-zA-Z0-9_]/g, '_');
			if (n.type === 'gateway') {
				blocks.push(`resource "aws_apigatewayv2_api" "${cleanId}" {
  name          = "${n.label}"
  protocol_type = "HTTP"
}`);
			} else if (n.type === 'compute') {
				blocks.push(`resource "aws_ecs_task_definition" "${cleanId}" {
  family                   = "${cleanId}"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = "256"
  memory                   = "512"
}`);
			} else if (n.type === 'database') {
				blocks.push(`resource "aws_db_instance" "${cleanId}" {
  identifier     = "${cleanId}"
  instance_class = "db.t4g.micro"
  allocated_storage = 20
  skip_final_snapshot = true
}`);
			} else if (n.type === 'storage') {
				blocks.push(`resource "aws_s3_bucket" "${cleanId}" {
  bucket = "${cleanId}-assets"
}`);
			}
		});

		return blocks.join('\n\n');
	});

	function copyText(text: string) {
		navigator.clipboard.writeText(text);
		toast.success('Disalin ke clipboard!');
	}

	function createLabFromArchitecture() {
		const title = `Hands-on Lab: ${nodes[0]?.label || 'Cloud'} Architecture`;
		sessionStorage.setItem('prefill_prompt', `Build this cloud system: ${asciiBlueprint}`);
		goto('/create');
	}
</script>

<svelte:head>
	<title>Cloud Architecture Canvas Builder | NextWork</title>
</svelte:head>

<div class="canvas-page">
	<div class="top-nav">
		<a href="/projects" class="btn-back">← Kembali ke Proyek</a>
		<div class="brand-tag">📐 NEXTWORK ARCHITECTURE CANVAS</div>
	</div>

	<header class="header">
		<div class="header-pre">VISUAL CLOUD BLUEPRINT DESIGNER</div>
		<h1 class="page-title">Interactive Architecture Canvas</h1>
		<p class="page-subtitle">
			Rancang topologi cloud, hubungkan komponen (Edge, Compute, DB, Queue), dan hasilkan diagram ASCII serta Terraform scaffold secara instan.
		</p>
	</header>

	<!-- Controls & Presets Bar -->
	<div class="toolbar">
		<div class="presets-row">
			<span class="tool-label">Load Template:</span>
			<button type="button" class="btn-tool" onclick={() => loadPreset('microservices')}>
				☸️ Microservices Cluster
			</button>
			<button type="button" class="btn-tool" onclick={() => loadPreset('serverless')}>
				⚡ Edge Serverless (Cloudflare)
			</button>
			<button
				type="button"
				class="btn-tool danger"
				onclick={() => {
					nodes = [];
					edges = [];
				}}
			>
				🗑️ Clear All
			</button>
		</div>

		<div class="action-buttons">
			<button type="button" class="btn-create-lab" onclick={createLabFromArchitecture}>
				✨ Launch AI Lab from Canvas →
			</button>
		</div>
	</div>

	<!-- Component Catalog Palette -->
	<div class="palette-bar">
		<span class="palette-label">Add Component:</span>
		{#each NODE_CATALOG as item}
			<button type="button" class="btn-palette" onclick={() => addNode(item)}>
				<span class="pal-icon">{item.icon}</span>
				<span class="pal-text">{item.label}</span>
			</button>
		{/each}
	</div>

	<!-- Interactive Visual Canvas Container -->
	<div class="canvas-workspace">
		<div class="canvas-board">
			{#if nodes.length === 0}
				<div class="canvas-empty">
					<div class="empty-icon">📐</div>
					<h3>Canvas Kosong</h3>
					<p>Pilih komponen dari toolbar di atas atau muat salah satu template untuk memulai mendesain arsitektur.</p>
				</div>
			{/if}

			{#each nodes as node}
				<div
					class="canvas-node type-{node.type}"
					class:selected={selectedNodeId === node.id}
					class:connecting={connectSourceId === node.id}
					style="left: {node.x}px; top: {node.y}px;"
				>
					<div class="node-header">
						<span class="node-type-pill">{node.type.toUpperCase()}</span>
						<button
							type="button"
							class="btn-del-node"
							title="Hapus node"
							onclick={() => removeNode(node.id)}
						>
							×
						</button>
					</div>
					<div class="node-body">
						<div class="node-title">{node.label}</div>
						<div class="node-provider">{node.provider}</div>
					</div>
					<div class="node-actions">
						<button
							type="button"
							class="btn-connect"
							onclick={() => handleConnect(node.id)}
						>
							{connectSourceId === node.id ? 'Tujuan...' : '🔗 Connect'}
						</button>
					</div>
				</div>
			{/each}
		</div>

		<!-- Connections Info Bar -->
		<div class="connections-bar">
			<span class="conn-title">Active Connections ({edges.length}):</span>
			{#if edges.length === 0}
				<span class="no-conn">Belum ada node yang terhubung. Klik "Connect" pada node asal lalu pilih node tujuan.</span>
			{:else}
				<div class="conn-tags">
					{#each edges as edge}
						<span class="conn-tag">
							{nodes.find((n) => n.id === edge.from)?.label || edge.from}
							→ <strong>{edge.protocol}</strong> →
							{nodes.find((n) => n.id === edge.to)?.label || edge.to}
							<button
								type="button"
								class="btn-del-edge"
								onclick={() => (edges = edges.filter((e) => e.id !== edge.id))}
							>
								×
							</button>
						</span>
					{/each}
				</div>
			{/if}
		</div>
	</div>

	<!-- Output Inspectors (ASCII, Terraform, Spec) -->
	<div class="output-panel">
		<div class="output-tabs">
			<button
				class="out-tab"
				class:active={activeTab === 'ascii'}
				onclick={() => (activeTab = 'ascii')}
			>
				📝 NextWork ASCII Blueprint
			</button>
			<button
				class="out-tab"
				class:active={activeTab === 'terraform'}
				onclick={() => (activeTab = 'terraform')}
			>
				🌍 Terraform Scaffold (HCL)
			</button>
			<button
				class="out-tab"
				class:active={activeTab === 'json'}
				onclick={() => (activeTab = 'json')}
			>
				📦 JSON Architecture Spec
			</button>

			<div class="tab-spacer"></div>
			<button
				type="button"
				class="btn-copy"
				onclick={() => {
					if (activeTab === 'ascii') copyText(asciiBlueprint);
					else if (activeTab === 'terraform') copyText(terraformCode);
					else copyText(JSON.stringify({ nodes, edges }, null, 2));
				}}
			>
				📋 Salin Output
			</button>
		</div>

		<div class="output-content">
			{#if activeTab === 'ascii'}
				<pre class="code-pre"><code>{asciiBlueprint}</code></pre>
			{:else if activeTab === 'terraform'}
				<pre class="code-pre"><code>{terraformCode}</code></pre>
			{:else}
				<pre class="code-pre"><code>{JSON.stringify({ nodes, edges }, null, 2)}</code></pre>
			{/if}
		</div>
	</div>
</div>

<style>
	.canvas-page {
		max-width: 1200px;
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

	.toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
		border-radius: 6px;
		margin-bottom: 0.75rem;
		flex-wrap: wrap;
		gap: 0.75rem;
	}

	.presets-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.tool-label {
		font-size: 0.8rem;
		font-weight: 600;
		color: #718096;
	}

	.btn-tool {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.65rem;
		border-radius: 4px;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-tool:hover {
		background: #e9f0f8;
	}

	.btn-tool.danger {
		color: #a63d40;
	}

	.btn-create-lab {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		padding: 0.45rem 1rem;
		border-radius: 4px;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.palette-bar {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		padding: 0.6rem 1rem;
		border-radius: 6px;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
	}

	.palette-label {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 0.35rem;
	}

	.btn-palette {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.3rem 0.55rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #2d3748;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.3rem;
	}

	.btn-palette:hover {
		border-color: #1e3a5f;
		background: #f0f4f8;
	}

	/* Visual Canvas Workspace */
	.canvas-workspace {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
		margin-bottom: 1.75rem;
	}

	.canvas-board {
		position: relative;
		min-height: 380px;
		background-color: #fdfdfc;
		background-image: radial-gradient(#ded8cc 1px, transparent 1px);
		background-size: 20px 20px;
		overflow: auto;
		padding: 2rem;
	}

	.canvas-empty {
		position: absolute;
		top: 50%;
		left: 50%;
		transform: translate(-50%, -50%);
		text-align: center;
		color: #718096;
	}

	.empty-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.canvas-node {
		position: absolute;
		width: 190px;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		box-shadow: 0 1px 3px rgba(0,0,0,0.05);
		transition: border-color 0.15s;
		z-index: 2;
	}

	.canvas-node.connecting {
		border-color: #b8860b;
		box-shadow: 0 0 0 2px rgba(184, 134, 11, 0.3);
	}

	.node-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.35rem 0.6rem;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		border-radius: 5px 5px 0 0;
	}

	.node-type-pill {
		font-size: 0.62rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.btn-del-node {
		background: none;
		border: none;
		font-size: 1rem;
		line-height: 1;
		color: #a63d40;
		cursor: pointer;
	}

	.node-body {
		padding: 0.6rem;
	}

	.node-title {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1a202c;
		margin-bottom: 0.2rem;
	}

	.node-provider {
		font-size: 0.72rem;
		color: #718096;
	}

	.node-actions {
		padding: 0.35rem 0.6rem;
		border-top: 1px solid #f1eee7;
		display: flex;
		justify-content: flex-end;
	}

	.btn-connect {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 3px;
		font-size: 0.68rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
		padding: 0.2rem 0.45rem;
	}

	.btn-connect:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.connections-bar {
		background: #faf9f6;
		border-top: 1px solid #ded8cc;
		padding: 0.65rem 1rem;
		display: flex;
		gap: 0.75rem;
		align-items: center;
		flex-wrap: wrap;
		font-size: 0.78rem;
	}

	.conn-title {
		font-weight: 700;
		color: #1e3a5f;
	}

	.no-conn {
		color: #718096;
	}

	.conn-tags {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.conn-tag {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.2rem 0.5rem;
		display: flex;
		align-items: center;
		gap: 0.35rem;
		color: #2d3748;
	}

	.btn-del-edge {
		background: none;
		border: none;
		color: #a63d40;
		cursor: pointer;
		font-weight: 700;
	}

	/* Output Inspector Tabs */
	.output-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
	}

	.output-tabs {
		display: flex;
		align-items: center;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.35rem 0.75rem 0;
		gap: 0.35rem;
	}

	.out-tab {
		background: none;
		border: 1px solid transparent;
		border-bottom: none;
		padding: 0.5rem 0.85rem;
		font-size: 0.8rem;
		font-weight: 600;
		color: #718096;
		cursor: pointer;
		border-radius: 6px 6px 0 0;
	}

	.out-tab.active {
		background: #ffffff;
		border-color: #ded8cc;
		color: #1e3a5f;
	}

	.tab-spacer {
		flex: 1;
	}

	.btn-copy {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.3rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
		margin-bottom: 0.35rem;
	}

	.output-content {
		padding: 1rem;
		background: #0f172a;
	}

	.code-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		line-height: 1.45;
		color: #f8fafc;
		overflow-x: auto;
		max-height: 350px;
	}
</style>
