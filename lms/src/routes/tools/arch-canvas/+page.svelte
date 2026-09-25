<script lang="ts">
	import { onMount } from 'svelte';

	interface ArchNode {
		id: string;
		type: 'client' | 'worker' | 'cache' | 'd1' | 'r2' | 'aigateway' | 'vectorize' | 'queue';
		label: string;
		x: number;
		y: number;
		desc: string;
	}

	interface ArchEdge {
		id: string;
		from: string;
		to: string;
		protocol: string;
	}

	// Preset Node Definitions
	const NODE_TYPES = [
		{ type: 'client', name: 'Client Browser / Mobile', icon: '🌐', bg: '#f1f5f9', border: '#475569', desc: 'User interface & API clients' },
		{ type: 'worker', name: 'Cloudflare Worker', icon: '⚡', bg: '#eff6ff', border: '#1e3a5f', desc: 'V8 Isolate Edge Compute runtime' },
		{ type: 'cache', name: 'Cache API / KV', icon: '⚡', bg: '#fef3c7', border: '#b8860b', desc: 'Sub-millisecond Edge micro-cache' },
		{ type: 'd1', name: 'D1 SQLite Database', icon: '💾', bg: '#ecfdf5', border: '#2d7a4f', desc: 'Serverless Relational ACID DB' },
		{ type: 'r2', name: 'R2 Object Storage', icon: '📦', bg: '#fdf4ff', border: '#a855f7', desc: 'Zero-egress blob & file storage' },
		{ type: 'aigateway', name: 'AI Gateway (9router)', icon: '🤖', bg: '#fff1f2', border: '#e11d48', desc: 'LLM inference, routing & fallbacks' },
		{ type: 'vectorize', name: 'Vectorize DB', icon: '📐', bg: '#f0fdf4', border: '#16a34a', desc: 'High-dimensional semantic embeddings' },
		{ type: 'queue', name: 'Edge Queue', icon: '📨', bg: '#f8fafc', border: '#64748b', desc: 'Guaranteed message delivery & async tasks' }
	] as const;

	// Initial default topology: Edge RAG System
	let nodes = $state<ArchNode[]>([
		{ id: 'node-client', type: 'client', label: 'Web Browser / Client', x: 80, y: 180, desc: 'HTTPS Client' },
		{ id: 'node-worker', type: 'worker', label: 'API Gateway Worker', x: 300, y: 180, desc: 'Auth, Routing, Rate Limit' },
		{ id: 'node-cache', type: 'cache', label: 'Edge Cache API', x: 520, y: 80, desc: 'cachedDbFirst 60s' },
		{ id: 'node-vectorize', type: 'vectorize', label: 'Vectorize Index', x: 520, y: 180, desc: 'Curriculum & Docs Vectors' },
		{ id: 'node-d1', type: 'd1', label: 'Cloudflare D1 DB', x: 740, y: 80, desc: 'ACID Relational Storage' },
		{ id: 'node-ai', type: 'aigateway', label: 'AI Gateway & DeepSeek', x: 740, y: 220, desc: '9router LLM Engine' }
	]);

	let edges = $state<ArchEdge[]>([
		{ id: 'edge-1', from: 'node-client', to: 'node-worker', protocol: 'HTTPS / TLS 1.3' },
		{ id: 'edge-2', from: 'node-worker', to: 'node-cache', protocol: 'Subrequest' },
		{ id: 'edge-3', from: 'node-cache', to: 'node-d1', protocol: 'Cache Miss Read' },
		{ id: 'edge-4', from: 'node-worker', to: 'node-vectorize', protocol: 'Cosine Similarity' },
		{ id: 'edge-5', from: 'node-worker', to: 'node-ai', protocol: 'LLM Stream JSON' }
	]);

	let selectedNodeId = $state<string | null>(null);
	let draggingNodeId = $state<string | null>(null);
	let dragOffset = { x: 0, y: 0 };

	let connectingFromId = $state<string | null>(null);
	let newEdgeProtocol = $state('Binding / RPC');

	let copiedFormat = $state<'svg' | 'mermaid' | 'md' | null>(null);

	// Architecture Linter analysis
	interface LintIssue {
		level: 'error' | 'warning' | 'info' | 'pass';
		title: string;
		description: string;
	}

	let linterResults = $derived.by(() => {
		const issues: LintIssue[] = [];
		let score = 100;

		const hasWorker = nodes.some(n => n.type === 'worker');
		const hasCache = nodes.some(n => n.type === 'cache');
		const hasD1 = nodes.some(n => n.type === 'd1');
		const hasAI = nodes.some(n => n.type === 'aigateway');
		const hasR2 = nodes.some(n => n.type === 'r2');
		const hasQueue = nodes.some(n => n.type === 'queue');

		// Check 1: Worker Presence
		if (!hasWorker) {
			score -= 30;
			issues.push({
				level: 'error',
				title: 'Missing Edge Compute Layer',
				description: 'Semua koneksi harus dimediasi oleh Cloudflare Worker untuk isolasi V8 dan auth.'
			});
		} else {
			issues.push({
				level: 'pass',
				title: 'Edge Worker Mediator Active',
				description: 'Semua request dimediasi oleh V8 Isolate Worker dengan cold-start 0ms.'
			});
		}

		// Check 2: Direct D1 Read Bottleneck
		if (hasD1) {
			const directWorkerToD1 = edges.some(e => {
				const fromNode = nodes.find(n => n.id === e.from);
				const toNode = nodes.find(n => n.id === e.to);
				return (fromNode?.type === 'worker' && toNode?.type === 'd1');
			});

			if (directWorkerToD1 && !hasCache) {
				score -= 20;
				issues.push({
					level: 'warning',
					title: 'Uncached D1 Query Risk',
					description: 'Worker terhubung langsung ke D1 tanpa Cache API layer. Beban read tinggi dapat memicu D1 queue limit.'
				});
			} else if (hasCache) {
				issues.push({
					level: 'pass',
					title: 'Edge Micro-caching Guard',
					description: 'Cache API / KV melindungi database D1 dari query thundering herd.'
				});
			}
		}

		// Check 3: AI Gateway Protection
		if (hasAI) {
			const directClientToAI = edges.some(e => {
				const fromNode = nodes.find(n => n.id === e.from);
				const toNode = nodes.find(n => n.id === e.to);
				return fromNode?.type === 'client' && toNode?.type === 'aigateway';
			});

			if (directClientToAI) {
				score -= 25;
				issues.push({
					level: 'error',
					title: 'Exposed AI Gateway Endpoint',
					description: 'Client tidak boleh memanggil AI Gateway secara langsung tanpa token validation di Worker.'
				});
			} else {
				issues.push({
					level: 'pass',
					title: 'AI Gateway Mediasi Terproteksi',
					description: 'Panggilan LLM diverifikasi dan di-rate limit di layer Worker sebelum mencapai 9router.'
				});
			}
		}

		// Check 4: Async decoupling
		if (hasQueue) {
			issues.push({
				level: 'pass',
				title: 'Asynchronous Job Queue',
				description: 'Pemrosesan berat didelegasikan ke queue untuk menjaga response time edge < 50ms.'
			});
		}

		return {
			score: Math.max(0, Math.min(100, score)),
			issues
		};
	});

	// Presets
	function loadPreset(name: 'rag' | 'high_throughput' | 'media_queue') {
		if (name === 'rag') {
			nodes = [
				{ id: 'node-client', type: 'client', label: 'Web Browser / Client', x: 80, y: 180, desc: 'HTTPS Client' },
				{ id: 'node-worker', type: 'worker', label: 'API Gateway Worker', x: 300, y: 180, desc: 'Auth & Rate Limit' },
				{ id: 'node-cache', type: 'cache', label: 'Edge Cache API', x: 520, y: 80, desc: 'cachedDbFirst 60s' },
				{ id: 'node-vectorize', type: 'vectorize', label: 'Vectorize Index', x: 520, y: 180, desc: 'Curriculum Embeddings' },
				{ id: 'node-d1', type: 'd1', label: 'Cloudflare D1 DB', x: 740, y: 80, desc: 'Relational ACID DB' },
				{ id: 'node-ai', type: 'aigateway', label: 'AI Gateway & DeepSeek', x: 740, y: 220, desc: '9router LLM Engine' }
			];
			edges = [
				{ id: 'edge-1', from: 'node-client', to: 'node-worker', protocol: 'HTTPS / TLS 1.3' },
				{ id: 'edge-2', from: 'node-worker', to: 'node-cache', protocol: 'Subrequest' },
				{ id: 'edge-3', from: 'node-cache', to: 'node-d1', protocol: 'Cache Miss Read' },
				{ id: 'edge-4', from: 'node-worker', to: 'node-vectorize', protocol: 'Cosine Similarity' },
				{ id: 'edge-5', from: 'node-worker', to: 'node-ai', protocol: 'LLM Stream JSON' }
			];
		} else if (name === 'high_throughput') {
			nodes = [
				{ id: 'node-client', type: 'client', label: 'Global Clients', x: 80, y: 150, desc: 'Distributed Web/App' },
				{ id: 'node-worker', type: 'worker', label: 'Edge Anycast Worker', x: 300, y: 150, desc: '330+ Cloudflare Colos' },
				{ id: 'node-cache', type: 'cache', label: 'Tiered Cache KV', x: 540, y: 100, desc: '98% Cache Hit Ratio' },
				{ id: 'node-d1', type: 'd1', label: 'D1 Read Replica', x: 760, y: 150, desc: 'Primary DB Instance' }
			];
			edges = [
				{ id: 'edge-1', from: 'node-client', to: 'node-worker', protocol: 'HTTP/3 (QUIC)' },
				{ id: 'edge-2', from: 'node-worker', to: 'node-cache', protocol: 'Lookup' },
				{ id: 'edge-3', from: 'node-worker', to: 'node-d1', protocol: 'Write-Through / Miss' }
			];
		} else if (name === 'media_queue') {
			nodes = [
				{ id: 'node-client', type: 'client', label: 'Creator Uploader', x: 80, y: 160, desc: 'Video/Audio Upload' },
				{ id: 'node-worker', type: 'worker', label: 'Ingest Worker', x: 300, y: 160, desc: 'Presigned URL Generator' },
				{ id: 'node-r2', type: 'r2', label: 'R2 Media Bucket', x: 520, y: 80, desc: 'Zero Egress Raw Media' },
				{ id: 'node-queue', type: 'queue', label: 'Transcode Queue', x: 520, y: 220, desc: 'Decoupled Worker Tasks' },
				{ id: 'node-d1', type: 'd1', label: 'Metadata D1 DB', x: 740, y: 160, desc: 'Status & Transcripts' }
			];
			edges = [
				{ id: 'edge-1', from: 'node-client', to: 'node-worker', protocol: 'HTTPS Multipart' },
				{ id: 'edge-2', from: 'node-worker', to: 'node-r2', protocol: 'R2 Direct Upload' },
				{ id: 'edge-3', from: 'node-worker', to: 'node-queue', protocol: 'Message Enqueue' },
				{ id: 'edge-4', from: 'node-queue', to: 'node-d1', protocol: 'Status Update' }
			];
		}
		selectedNodeId = null;
		connectingFromId = null;
	}

	// Canvas Node Dragging
	function startDrag(e: MouseEvent, nodeId: string) {
		draggingNodeId = nodeId;
		const node = nodes.find(n => n.id === nodeId);
		if (node) {
			dragOffset = { x: e.clientX - node.x, y: e.clientY - node.y };
		}
		selectedNodeId = nodeId;
	}

	function onMouseMove(e: MouseEvent) {
		if (!draggingNodeId) return;
		const node = nodes.find(n => n.id === draggingNodeId);
		if (node) {
			node.x = Math.max(20, Math.min(880, e.clientX - dragOffset.x));
			node.y = Math.max(20, Math.min(480, e.clientY - dragOffset.y));
		}
	}

	function onMouseUp() {
		draggingNodeId = null;
	}

	// Node Management
	function addNode(type: typeof NODE_TYPES[number]['type']) {
		const typeMeta = NODE_TYPES.find(t => t.type === type);
		const id = `node-${type}-${Date.now().toString().slice(-4)}`;
		nodes = [
			...nodes,
			{
				id,
				type,
				label: typeMeta?.name || 'Node',
				x: 400 + Math.floor(Math.random() * 80) - 40,
				y: 200 + Math.floor(Math.random() * 80) - 40,
				desc: typeMeta?.desc || ''
			}
		];
		selectedNodeId = id;
	}

	function deleteNode(id: string) {
		nodes = nodes.filter(n => n.id !== id);
		edges = edges.filter(e => e.from !== id && e.to !== id);
		if (selectedNodeId === id) selectedNodeId = null;
		if (connectingFromId === id) connectingFromId = null;
	}

	function deleteEdge(id: string) {
		edges = edges.filter(e => e.id !== id);
	}

	function toggleConnect(nodeId: string) {
		if (!connectingFromId) {
			connectingFromId = nodeId;
		} else if (connectingFromId === nodeId) {
			connectingFromId = null;
		} else {
			// Create edge
			const edgeId = `edge-${Date.now().toString().slice(-5)}`;
			edges = [
				...edges,
				{
					id: edgeId,
					from: connectingFromId,
					to: nodeId,
					protocol: newEdgeProtocol
				}
			];
			connectingFromId = null;
		}
	}

	// Export Generators
	function generateMermaid(): string {
		let code = 'graph LR\n';
		nodes.forEach(n => {
			const sanitizedLabel = n.label.replace(/["()]/g, '');
			code += `  ${n.id}["${sanitizedLabel}"]\n`;
		});
		edges.forEach(e => {
			code += `  ${e.from} -->|${e.protocol}| ${e.to}\n`;
		});
		return code;
	}

	function generateMarkdownProof(): string {
		const mermaid = generateMermaid();
		return `### Proof of Architecture Specification
**Topology Resilience Score**: ${linterResults.score}/100
**Total Edge Nodes**: ${nodes.length} | **Inter-Service Links**: ${edges.length}

\`\`\`mermaid
${mermaid}\`\`\`

#### Architectural Invariants Verified:
${linterResults.issues.map(i => `- [${i.level === 'pass' ? 'x' : ' '}] **${i.title}**: ${i.description}`).join('\n')}

*Generated by NextWork Edge Architecture Studio — Academic Flat Spec*`;
	}

	function copyToClipboard(text: string, format: 'svg' | 'mermaid' | 'md') {
		navigator.clipboard.writeText(text);
		copiedFormat = format;
		setTimeout(() => { copiedFormat = null; }, 2500);
	}

	function getPathCoords(fromNode: ArchNode, toNode: ArchNode) {
		const startX = fromNode.x + 90;
		const startY = fromNode.y + 35;
		const endX = toNode.x + 90;
		const endY = toNode.y + 35;

		const dx = endX - startX;
		const dy = endY - startY;

		// Calculate edge points at border of 180x70 rectangle
		const halfW = 90;
		const halfH = 35;

		const midX = (startX + endX) / 2;
		const midY = (startY + endY) / 2;

		return {
			startX,
			startY,
			endX,
			endY,
			midX,
			midY,
			pathD: `M ${startX} ${startY} Q ${midX} ${midY - 20} ${endX} ${endY}`
		};
	}

	let selectedNode = $derived(nodes.find(n => n.id === selectedNodeId) || null);
</script>

<svelte:head>
	<title>Edge Architecture Canvas & Diagram Studio — NextWork</title>
</svelte:head>

<div
	class="canvas-page"
	onmousemove={onMouseMove}
	onmouseup={onMouseUp}
	role="region"
	aria-label="Architecture Canvas Workspace"
>
	<!-- Header -->
	<header class="canvas-header">
		<div class="header-container">
			<div class="header-left">
				<a href="/explore/learnlists" class="back-link">← Kembali ke Track</a>
				<h1>Edge Architecture Canvas & Linter</h1>
				<p class="subtitle">
					Rancang topologi sistem terdistribusi Cloudflare Workers, jalankan audit ketahanan arsitektur, dan ekspor diagram untuk Proof of Work.
				</p>
			</div>

			<div class="header-right">
				<div class="preset-selector">
					<span class="preset-lbl">Preset Topologi:</span>
					<button type="button" class="btn-preset" onclick={() => loadPreset('rag')}>Edge RAG</button>
					<button type="button" class="btn-preset" onclick={() => loadPreset('high_throughput')}>High-Throughput</button>
					<button type="button" class="btn-preset" onclick={() => loadPreset('media_queue')}>Media Queue</button>
				</div>

				<div class="export-actions">
					<button
						type="button"
						class="btn-export"
						onclick={() => copyToClipboard(generateMermaid(), 'mermaid')}
					>
						{copiedFormat === 'mermaid' ? '✓ Disalin!' : 'Copy Mermaid.js'}
					</button>
					<button
						type="button"
						class="btn-export btn-primary"
						onclick={() => copyToClipboard(generateMarkdownProof(), 'md')}
					>
						{copiedFormat === 'md' ? '✓ Disalin!' : '📑 Copy PoW Spec'}
					</button>
				</div>
			</div>
		</div>
	</header>

	<!-- Main Workbench -->
	<div class="workbench-grid">
		<!-- Left: Node Catalog & Toolbox -->
		<aside class="toolbox-panel">
			<div class="panel-section-title">
				<h3>Katalog Komponen Edge</h3>
				<span class="hint">Klik untuk menambahkan ke kanvas</span>
			</div>

			<div class="component-list">
				{#each NODE_TYPES as item}
					<button
						type="button"
						class="component-btn"
						onclick={() => addNode(item.type)}
					>
						<span class="comp-icon">{item.icon}</span>
						<div class="comp-info">
							<span class="comp-name">{item.name}</span>
							<span class="comp-desc">{item.desc}</span>
						</div>
						<span class="plus">+</span>
					</button>
				{/each}
			</div>

			<div class="edge-connector-section">
				<h4>Protokol Tautan (Edge Link):</h4>
				<input
					type="text"
					bind:value={newEdgeProtocol}
					placeholder="Contoh: Subrequest, Binding, HTTPS"
				/>
				<p class="connect-instructions">
					{#if connectingFromId}
						<span class="connecting-alert">Pilih node tujuan untuk menghubungkan tautan...</span>
					{:else}
						<span>Klik tombol <strong>"Hubungkan"</strong> pada salah satu kartu node di kanvas.</span>
					{/if}
				</p>
			</div>

			{#if selectedNode}
				<div class="inspector-box">
					<h4>Konfigurasi Komponen</h4>
					<div class="prop-field">
						<label for="comp-label">Label Nama:</label>
						<input id="comp-label" type="text" bind:value={selectedNode.label} />
					</div>
					<div class="prop-field">
						<label for="comp-desc">Deskripsi Teknis:</label>
						<input id="comp-desc" type="text" bind:value={selectedNode.desc} />
					</div>
					<button
						type="button"
						class="btn-del-node"
						onclick={() => deleteNode(selectedNode.id)}
					>
						🗑 Hapus Node Ini
					</button>
				</div>
			{/if}
		</aside>

		<!-- Center: Interactive SVG Canvas -->
		<main class="canvas-workspace">
			<div class="canvas-toolbar">
				<div class="toolbar-stats">
					<span>Total Nodes: <strong>{nodes.length}</strong></span>
					<span>Links: <strong>{edges.length}</strong></span>
				</div>
				<div class="canvas-instructions">
					<span>💡 Geser kartu node untuk mengatur posisi arsitektur</span>
				</div>
			</div>

			<div class="svg-container">
				<svg class="canvas-svg" width="1000" height="580" viewBox="0 0 1000 580">
					<!-- Background Grid Pattern -->
					<defs>
						<pattern id="arch-grid" width="20" height="20" patternUnits="userSpaceOnUse">
							<rect width="20" height="20" fill="none" />
							<circle cx="2" cy="2" r="1" fill="#ded8cc" />
						</pattern>
						<marker id="arrow" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse">
							<path d="M 0 1 L 10 5 L 0 9 z" fill="#1e3a5f" />
						</marker>
					</defs>

					<rect width="1000" height="580" fill="url(#arch-grid)" />

					<!-- Edges / Paths -->
					{#each edges as edge}
						{@const fromNode = nodes.find(n => n.id === edge.from)}
						{@const toNode = nodes.find(n => n.id === edge.to)}
						{#if fromNode && toNode}
							{@const coords = getPathCoords(fromNode, toNode)}
							<g class="edge-group">
								<path
									d={coords.pathD}
									fill="none"
									stroke="#1e3a5f"
									stroke-width="2"
									marker-end="url(#arrow)"
								/>
								<!-- Protocol Badge -->
								<rect
									x={coords.midX - 45}
									y={coords.midY - 26}
									width="90"
									height="18"
									fill="#ffffff"
									stroke="#ded8cc"
									stroke-width="1"
								/>
								<text
									x={coords.midX}
									y={coords.midY - 13}
									text-anchor="middle"
									font-size="9"
									font-weight="700"
									fill="#556270"
								>
									{edge.protocol}
								</text>
							</g>
						{/if}
					{/each}
				</svg>

				<!-- DOM HTML Nodes overlay for interactive dragging & inputs -->
				<div class="nodes-overlay">
					{#each nodes as node}
						{@const meta = NODE_TYPES.find(t => t.type === node.type)}
						<div
							class="arch-node-card"
							class:selected={selectedNodeId === node.id}
							class:connecting-source={connectingFromId === node.id}
							style="left: {node.x}px; top: {node.y}px; border-color: {meta?.border || '#0f172a'};"
							onmousedown={(e) => startDrag(e, node.id)}
							role="button"
							tabindex="0"
						>
							<div class="node-head" style="background-color: {meta?.bg || '#f1f5f9'};">
								<span class="icon">{meta?.icon || '📦'}</span>
								<span class="type-tag">{node.type.toUpperCase()}</span>
								<button
									type="button"
									class="btn-node-del"
									onclick={(e) => { e.stopPropagation(); deleteNode(node.id); }}
								>
									✕
								</button>
							</div>

							<div class="node-body">
								<div class="node-title">{node.label}</div>
								{#if node.desc}
									<div class="node-desc">{node.desc}</div>
								{/if}
							</div>

							<div class="node-actions" onmousedown={(e) => e.stopPropagation()}>
								<button
									type="button"
									class="btn-node-connect"
									class:active={connectingFromId === node.id}
									onclick={() => toggleConnect(node.id)}
								>
									{connectingFromId === node.id ? 'Batal' : 'Tautkan →'}
								</button>
							</div>
						</div>
					{/each}
				</div>
			</div>
		</main>

		<!-- Right: Architecture Linter & Recommendations -->
		<aside class="linter-panel">
			<div class="linter-header">
				<div class="linter-title">
					<h3>Architecture Linter</h3>
					<span class="linter-tag">Cloudflare Systems Audit</span>
				</div>
				<div class="score-display">
					<div class="score-number" class:score-high={linterResults.score >= 85} class:score-mid={linterResults.score >= 70 && linterResults.score < 85} class:score-low={linterResults.score < 70}>
						{linterResults.score}
					</div>
					<span class="score-label">Resilience Score / 100</span>
				</div>
			</div>

			<div class="linter-issues-list">
				{#each linterResults.issues as issue}
					<div class="issue-card {issue.level}">
						<div class="issue-top">
							<span class="issue-icon">
								{#if issue.level === 'pass'}✓{/if}
								{#if issue.level === 'warning'}⚠️{/if}
								{#if issue.level === 'error'}✕{/if}
							</span>
							<strong class="issue-title">{issue.title}</strong>
						</div>
						<p class="issue-desc">{issue.description}</p>
					</div>
				{/each}
			</div>

			<div class="mermaid-preview-box">
				<h4>Mermaid Code Preview</h4>
				<pre><code>{generateMermaid()}</code></pre>
			</div>
		</aside>
	</div>
</div>

<style>
	:global(:root) {
		--academic-blue: #1E3A5F;
		--academic-cream: #F8F6F1;
		--academic-khaki: #DED8CC;
		--academic-green: #2D7A4F;
		--academic-warning: #B8860B;
		--academic-brick: #A63D40;
		--academic-border: #0F172A;
		--academic-text: #0F172A;
		--academic-muted: #556270;
	}

	.canvas-page {
		background-color: var(--academic-cream);
		min-height: 100vh;
		color: var(--academic-text);
		font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
		user-select: none;
	}

	.canvas-header {
		background: #ffffff;
		border-bottom: 2px solid var(--academic-border);
		padding: 20px 24px;
	}

	.header-container {
		max-width: 1500px;
		margin: 0 auto;
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 20px;
		flex-wrap: wrap;
	}

	.back-link {
		font-size: 13px;
		color: var(--academic-blue);
		font-weight: 700;
		text-decoration: none;
		display: inline-block;
		margin-bottom: 6px;
	}

	.canvas-header h1 {
		font-size: 24px;
		font-weight: 800;
		color: var(--academic-blue);
		margin: 0 0 4px 0;
		letter-spacing: -0.5px;
	}

	.subtitle {
		font-size: 13px;
		color: var(--academic-muted);
		margin: 0;
		max-width: 720px;
	}

	.header-right {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 12px;
	}

	.preset-selector {
		display: flex;
		align-items: center;
		gap: 6px;
	}

	.preset-lbl {
		font-size: 12px;
		font-weight: 700;
		color: var(--academic-blue);
	}

	.btn-preset {
		font-size: 12px;
		font-weight: 700;
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 4px 8px;
		cursor: pointer;
	}

	.btn-preset:hover {
		background: #ece7dc;
	}

	.export-actions {
		display: flex;
		gap: 8px;
	}

	.btn-export {
		font-size: 12px;
		font-weight: 700;
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 6px 12px;
		cursor: pointer;
	}

	.btn-export.btn-primary {
		background: var(--academic-blue);
		color: #ffffff;
	}

	/* Workbench Grid */
	.workbench-grid {
		display: grid;
		grid-template-columns: 280px 1fr 340px;
		height: calc(100vh - 120px);
		max-width: 1560px;
		margin: 0 auto;
		border-bottom: 2px solid var(--academic-border);
	}

	/* Toolbox Panel */
	.toolbox-panel {
		background: #ffffff;
		border-right: 2px solid var(--academic-border);
		padding: 16px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.panel-section-title h3 {
		font-size: 13px;
		font-weight: 800;
		margin: 0 0 2px 0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.panel-section-title .hint {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.component-list {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.component-btn {
		display: flex;
		align-items: center;
		gap: 10px;
		padding: 8px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-khaki);
		cursor: pointer;
		text-align: left;
	}

	.component-btn:hover {
		background: #ffffff;
		border-color: var(--academic-border);
	}

	.comp-icon {
		font-size: 18px;
	}

	.comp-info {
		display: flex;
		flex-direction: column;
		flex: 1;
		overflow: hidden;
	}

	.comp-name {
		font-size: 12px;
		font-weight: 700;
		color: var(--academic-text);
	}

	.comp-desc {
		font-size: 10px;
		color: var(--academic-muted);
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.component-btn .plus {
		font-size: 14px;
		font-weight: 800;
		color: var(--academic-blue);
	}

	.edge-connector-section {
		border-top: 1px solid var(--academic-khaki);
		padding-top: 14px;
	}

	.edge-connector-section h4 {
		margin: 0 0 6px 0;
		font-size: 12px;
		font-weight: 700;
	}

	.edge-connector-section input {
		width: 100%;
		padding: 6px;
		font-size: 12px;
		border: 1px solid var(--academic-border);
		box-sizing: border-box;
	}

	.connect-instructions {
		font-size: 11px;
		color: var(--academic-muted);
		margin: 6px 0 0 0;
		line-height: 1.3;
	}

	.connecting-alert {
		color: #e11d48;
		font-weight: 700;
	}

	.inspector-box {
		border-top: 2px solid var(--academic-border);
		padding-top: 14px;
		display: flex;
		flex-direction: column;
		gap: 10px;
	}

	.inspector-box h4 {
		margin: 0;
		font-size: 12px;
		font-weight: 800;
		text-transform: uppercase;
	}

	.prop-field {
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	.prop-field label {
		font-size: 11px;
		font-weight: 700;
	}

	.prop-field input {
		padding: 6px;
		font-size: 12px;
		border: 1px solid var(--academic-border);
	}

	.btn-del-node {
		background: #ffffff;
		border: 1px solid var(--academic-brick);
		color: var(--academic-brick);
		font-size: 11px;
		font-weight: 700;
		padding: 6px;
		cursor: pointer;
	}

	.btn-del-node:hover {
		background: #fee2e2;
	}

	/* Center Canvas */
	.canvas-workspace {
		background: #ffffff;
		display: flex;
		flex-direction: column;
		overflow: hidden;
		position: relative;
	}

	.canvas-toolbar {
		padding: 8px 16px;
		border-bottom: 1px solid var(--academic-khaki);
		background: #fdfcf9;
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 12px;
	}

	.toolbar-stats {
		display: flex;
		gap: 12px;
		color: var(--academic-muted);
	}

	.canvas-instructions {
		color: var(--academic-blue);
		font-weight: 600;
	}

	.svg-container {
		flex: 1;
		position: relative;
		overflow: auto;
		background: #fdfcf9;
	}

	.canvas-svg {
		display: block;
		width: 1000px;
		height: 580px;
	}

	/* Overlaid DOM Nodes */
	.nodes-overlay {
		position: absolute;
		top: 0;
		left: 0;
		width: 1000px;
		height: 580px;
		pointer-events: none;
	}

	.arch-node-card {
		position: absolute;
		width: 180px;
		background: #ffffff;
		border: 2px solid var(--academic-border);
		pointer-events: auto;
		cursor: grab;
		box-sizing: border-box;
	}

	.arch-node-card:active {
		cursor: grabbing;
	}

	.arch-node-card.selected {
		outline: 3px solid var(--academic-blue);
	}

	.arch-node-card.connecting-source {
		outline: 3px dashed #e11d48;
	}

	.node-head {
		padding: 4px 8px;
		display: flex;
		align-items: center;
		gap: 6px;
		border-bottom: 1px solid var(--academic-border);
	}

	.node-head .icon {
		font-size: 14px;
	}

	.type-tag {
		font-size: 10px;
		font-weight: 800;
		letter-spacing: 0.5px;
	}

	.btn-node-del {
		margin-left: auto;
		background: none;
		border: none;
		font-size: 11px;
		font-weight: 700;
		cursor: pointer;
		color: var(--academic-muted);
	}

	.btn-node-del:hover {
		color: var(--academic-brick);
	}

	.node-body {
		padding: 8px;
	}

	.node-title {
		font-size: 12px;
		font-weight: 800;
		margin-bottom: 2px;
		color: var(--academic-text);
	}

	.node-desc {
		font-size: 10px;
		color: var(--academic-muted);
		line-height: 1.2;
	}

	.node-actions {
		padding: 4px 8px;
		background: var(--academic-cream);
		border-top: 1px solid var(--academic-khaki);
		display: flex;
		justify-content: flex-end;
	}

	.btn-node-connect {
		font-size: 10px;
		font-weight: 700;
		background: #ffffff;
		border: 1px solid var(--academic-border);
		padding: 2px 6px;
		cursor: pointer;
	}

	.btn-node-connect.active {
		background: #e11d48;
		color: #ffffff;
		border-color: #e11d48;
	}

	/* Right Linter Panel */
	.linter-panel {
		background: #ffffff;
		border-left: 2px solid var(--academic-border);
		padding: 16px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.linter-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 2px solid var(--academic-border);
		padding-bottom: 12px;
	}

	.linter-title h3 {
		font-size: 14px;
		font-weight: 800;
		margin: 0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.linter-tag {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.score-display {
		text-align: right;
	}

	.score-number {
		font-size: 28px;
		font-weight: 900;
		line-height: 1;
	}

	.score-high { color: var(--academic-green); }
	.score-mid { color: var(--academic-warning); }
	.score-low { color: var(--academic-brick); }

	.score-label {
		font-size: 10px;
		font-weight: 700;
		color: var(--academic-muted);
	}

	.linter-issues-list {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.issue-card {
		padding: 10px;
		border: 1px solid var(--academic-border);
		background: var(--academic-cream);
	}

	.issue-card.pass {
		border-left: 4px solid var(--academic-green);
	}

	.issue-card.warning {
		border-left: 4px solid var(--academic-warning);
	}

	.issue-card.error {
		border-left: 4px solid var(--academic-brick);
	}

	.issue-top {
		display: flex;
		align-items: center;
		gap: 6px;
		margin-bottom: 4px;
	}

	.issue-icon {
		font-weight: 900;
		font-size: 12px;
	}

	.issue-title {
		font-size: 12px;
		font-weight: 800;
	}

	.issue-desc {
		font-size: 11px;
		color: var(--academic-muted);
		margin: 0;
		line-height: 1.3;
	}

	.mermaid-preview-box {
		border-top: 1px solid var(--academic-khaki);
		padding-top: 12px;
	}

	.mermaid-preview-box h4 {
		margin: 0 0 6px 0;
		font-size: 11px;
		font-weight: 800;
		text-transform: uppercase;
	}

	.mermaid-preview-box pre {
		background: #0f172a;
		color: #f8fafc;
		font-family: monospace;
		font-size: 10px;
		padding: 8px;
		margin: 0;
		overflow-x: auto;
		border-radius: 0;
	}
</style>
