<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';

	// Types for System Design Simulator (Paperdraw mode)
	interface ArchNode {
		id: string;
		label: string;
		type: 'gateway' | 'compute' | 'database' | 'queue' | 'storage' | 'security' | 'ai';
		provider: string;
		x: number;
		y: number;
		width: number;
		height: number;
		isDown?: boolean;
		rps?: number;
	}

	interface ArchEdge {
		id: string;
		from: string;
		to: string;
		protocol: string;
		latencyMs: number;
	}

	// Types for Whiteboard Drawing (Excalidraw / tldraw mode)
	type DrawTool = 'select' | 'pan' | 'pen' | 'rect' | 'ellipse' | 'arrow' | 'text' | 'eraser';

	interface DrawElement {
		id: string;
		tool: 'pen' | 'rect' | 'ellipse' | 'arrow' | 'text';
		points?: { x: number; y: number }[]; // For freehand pen
		x: number;
		y: number;
		width: number;
		height: number;
		color: string;
		fillColor?: string;
		strokeWidth: number;
		text?: string;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// Active Canvas View Mode
	let activeEngineMode = $state<'simulator' | 'whiteboard'>('simulator');

	// Infinite Canvas Viewport State (Pan & Zoom)
	let panX = $state(80);
	let panY = $state(60);
	let zoom = $state(1);
	let isPanning = $state(false);
	let panStartX = $state(0);
	let panStartY = $state(0);
	let isSpacePressed = $state(false);

	// Whiteboard Drawing State
	let currentTool = $state<DrawTool>('select');
	let strokeColor = $state('#1e3a5f');
	let strokeWidth = $state(2);
	let elements = $state<DrawElement[]>([]);
	let history = $state<DrawElement[][]>([]);
	let historyStep = $state(-1);
	let isDrawing = $state(false);
	let currentDrawElement = $state<DrawElement | null>(null);

	// Architecture Simulator State (Paperdraw)
	let nodes = $state<ArchNode[]>([
		{ id: 'gw-1', label: 'Cloudflare Edge / Anycast', type: 'gateway', provider: 'Cloudflare', x: 80, y: 180, width: 220, height: 84 },
		{ id: 'app-1', label: 'Core API Worker Runtime', type: 'compute', provider: 'Cloudflare Workers', x: 380, y: 180, width: 220, height: 84 },
		{ id: 'db-1', label: 'D1 Distributed SQLite', type: 'database', provider: 'Cloudflare D1', x: 680, y: 100, width: 220, height: 84 },
		{ id: 'cache-1', label: 'KV In-Memory Cache', type: 'database', provider: 'Workers KV', x: 680, y: 260, width: 220, height: 84 },
		{ id: 'queue-1', label: 'Async Event Queue', type: 'queue', provider: 'Cloudflare Queues', x: 380, y: 340, width: 220, height: 84 },
	]);

	let edges = $state<ArchEdge[]>([
		{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTP/3 (0ms TLS)', latencyMs: 2 },
		{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'D1 Direct Bind', latencyMs: 6 },
		{ id: 'e3', from: 'app-1', to: 'cache-1', protocol: 'KV Fast Path', latencyMs: 1 },
		{ id: 'e4', from: 'app-1', to: 'queue-1', protocol: 'Queue Batch Push', latencyMs: 4 },
	]);

	let selectedNodeId = $state<string | null>(null);
	let connectSourceId = $state<string | null>(null);
	let isDraggingNode = $state(false);
	let dragNodeId = $state<string | null>(null);
	let dragOffset = $state({ x: 0, y: 0 });

	// Paperdraw Live Traffic & Chaos Simulation Engine
	let isSimulating = $state(true);
	let trafficRps = $state(1500);
	let chaosDbKilled = $state(false);
	let chaosLatencySpike = $state(false);
	let chaosDdosFlood = $state(false);
	let packetAnimClock = $state(0);

	// Animation tick for traffic packets
	onMount(() => {
		// Load from localStorage if available
		try {
			const saved = localStorage.getItem('nextwork_whiteboard_state');
			if (saved) {
				const parsed = JSON.parse(saved);
				if (parsed.nodes && parsed.edges) {
					nodes = parsed.nodes;
					edges = parsed.edges;
				}
				if (parsed.elements) {
					elements = parsed.elements;
				}
			}
		} catch (e) {
			// ignore
		}

		let frameId: number;
		const loop = () => {
			if (isSimulating) {
				packetAnimClock = (packetAnimClock + 0.015) % 1;
			}
			frameId = requestAnimationFrame(loop);
		};
		frameId = requestAnimationFrame(loop);

		return () => cancelAnimationFrame(frameId);
	});

	// Save to localStorage when modified
	$effect(() => {
		try {
			localStorage.setItem(
				'nextwork_whiteboard_state',
				JSON.stringify({ nodes, edges, elements })
			);
		} catch (e) {
			// ignore
		}
	});

	// Node Component Palette
	const NODE_CATALOG = [
		{ type: 'gateway', label: 'API Gateway / CDN', provider: 'Cloudflare / AWS', icon: '🌐' },
		{ type: 'compute', label: 'Serverless Worker', provider: 'Workers / Lambda', icon: '⚡' },
		{ type: 'compute', label: 'Container Service', provider: 'Docker / K8s', icon: '🐳' },
		{ type: 'database', label: 'Primary SQL Database', provider: 'D1 / PostgreSQL', icon: '🗄️' },
		{ type: 'database', label: 'In-Memory Cache', provider: 'Redis / KV', icon: '⚡' },
		{ type: 'queue', label: 'Message Queue / PubSub', provider: 'Queues / Kafka', icon: '📨' },
		{ type: 'storage', label: 'Object Storage', provider: 'R2 / AWS S3', icon: '📦' },
		{ type: 'security', label: 'WAF & DDoS Shield', provider: 'Edge Guard', icon: '🛡️' },
		{ type: 'ai', label: 'LLM Inference Node', provider: '9router / Workers AI', icon: '🧠' },
	];

	// Preset Templates
	function loadPreset(name: 'serverless' | 'microservices' | 'ai-rag' | 'event-driven') {
		if (name === 'serverless') {
			nodes = [
				{ id: 'gw-1', label: 'Global Edge Ingress', type: 'gateway', provider: 'Cloudflare Edge', x: 80, y: 160, width: 220, height: 84 },
				{ id: 'app-1', label: 'API Worker Runtime', type: 'compute', provider: 'Cloudflare Workers', x: 380, y: 160, width: 220, height: 84 },
				{ id: 'db-1', label: 'D1 Distributed DB', type: 'database', provider: 'Cloudflare D1', x: 680, y: 90, width: 220, height: 84 },
				{ id: 'cache-1', label: 'KV Edge Cache', type: 'database', provider: 'Workers KV', x: 680, y: 230, width: 220, height: 84 },
				{ id: 'storage-1', label: 'R2 Asset Store', type: 'storage', provider: 'Cloudflare R2', x: 680, y: 370, width: 220, height: 84 },
			];
			edges = [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTP/3 TLS', latencyMs: 2 },
				{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'D1 Direct Bind', latencyMs: 5 },
				{ id: 'e3', from: 'app-1', to: 'cache-1', protocol: 'KV Memory', latencyMs: 1 },
				{ id: 'e4', from: 'app-1', to: 'storage-1', protocol: 'R2 S3 API', latencyMs: 8 },
			];
		} else if (name === 'microservices') {
			nodes = [
				{ id: 'gw-1', label: 'Kong / Ingress LB', type: 'gateway', provider: 'Kubernetes Ingress', x: 60, y: 200, width: 220, height: 84 },
				{ id: 'app-1', label: 'Auth Pod (Go Chi)', type: 'compute', provider: 'K8s Deployment', x: 360, y: 110, width: 220, height: 84 },
				{ id: 'app-2', label: 'Billing Pod (FastAPI)', type: 'compute', provider: 'K8s Deployment', x: 360, y: 280, width: 220, height: 84 },
				{ id: 'db-1', label: 'Postgres RDS Replica', type: 'database', provider: 'AWS RDS Aurora', x: 660, y: 110, width: 220, height: 84 },
				{ id: 'queue-1', label: 'Kafka Event Broker', type: 'queue', provider: 'Apache Kafka', x: 660, y: 280, width: 220, height: 84 },
			];
			edges = [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'gRPC / TLS', latencyMs: 4 },
				{ id: 'e2', from: 'gw-1', to: 'app-2', protocol: 'HTTP REST', latencyMs: 6 },
				{ id: 'e3', from: 'app-1', to: 'db-1', protocol: 'SQL TCP:5432', latencyMs: 8 },
				{ id: 'e4', from: 'app-2', to: 'queue-1', protocol: 'Kafka Producer', latencyMs: 5 },
			];
		} else if (name === 'ai-rag') {
			nodes = [
				{ id: 'gw-1', label: 'API Gateway', type: 'gateway', provider: 'Cloudflare', x: 80, y: 180, width: 220, height: 84 },
				{ id: 'app-1', label: 'RAG Orchestrator', type: 'compute', provider: 'SvelteKit Backend', x: 380, y: 180, width: 220, height: 84 },
				{ id: 'ai-1', label: 'DeepSeek / 9router LLM', type: 'ai', provider: '9router Gateway', x: 680, y: 90, width: 220, height: 84 },
				{ id: 'db-1', label: 'Vector Store (pgvector)', type: 'database', provider: 'Supabase / D1', x: 680, y: 260, width: 220, height: 84 },
			];
			edges = [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'JSON Payload', latencyMs: 3 },
				{ id: 'e2', from: 'app-1', to: 'ai-1', protocol: 'OpenAI Chat API', latencyMs: 450 },
				{ id: 'e3', from: 'app-1', to: 'db-1', protocol: 'Cosine Sim Search', latencyMs: 25 },
			];
		}
		toast.success(`Template ${name.toUpperCase()} dimuat!`);
	}

	// Calculated Telemetry Metrics
	let effectiveRps = $derived(chaosDdosFlood ? trafficRps * 4 : trafficRps);
	let effectiveLatency = $derived(
		chaosLatencySpike
			? 820 + Math.floor(Math.sin(packetAnimClock * 10) * 80)
			: 14 + Math.floor(Math.sin(packetAnimClock * 8) * 4)
	);
	let successRate = $derived.by(() => {
		if (chaosDbKilled) return 32.4;
		if (chaosDdosFlood) return 88.5;
		if (chaosLatencySpike) return 94.2;
		return 99.98;
	});
	let systemStatus = $derived.by(() => {
		if (chaosDbKilled) return { text: 'OUTAGE (500 DB DOWN)', color: '#a63d40', bg: '#fee2e2' };
		if (chaosLatencySpike) return { text: 'DEGRADED (HIGH P99)', color: '#b8860b', bg: '#fef3c7' };
		if (chaosDdosFlood) return { text: 'SATURATED (RATE LIMITED)', color: '#b8860b', bg: '#fef3c7' };
		return { text: 'HEALTHY (200 OK)', color: '#2d7a4f', bg: '#dcfce7' };
	});

	// Canvas Coordinate Conversion
	function screenToCanvas(screenX: number, screenY: number) {
		const canvasEl = document.getElementById('infinite-viewport');
		if (!canvasEl) return { x: screenX, y: screenY };
		const rect = canvasEl.getBoundingClientRect();
		return {
			x: (screenX - rect.left - panX) / zoom,
			y: (screenY - rect.top - panY) / zoom,
		};
	}

	// Mouse / Touch Event Handlers for Canvas
	function handleCanvasPointerDown(e: PointerEvent) {
		if (e.target !== e.currentTarget && !(e.target as HTMLElement).classList.contains('canvas-grid-bg')) {
			return;
		}

		if (isSpacePressed || currentTool === 'pan' || e.button === 1) {
			isPanning = true;
			panStartX = e.clientX - panX;
			panStartY = e.clientY - panY;
			e.preventDefault();
			return;
		}

		if (activeEngineMode === 'whiteboard') {
			const pos = screenToCanvas(e.clientX, e.clientY);
			if (currentTool === 'pen') {
				isDrawing = true;
				currentDrawElement = {
					id: `draw-${Date.now()}`,
					tool: 'pen',
					points: [{ x: pos.x, y: pos.y }],
					x: pos.x,
					y: pos.y,
					width: 0,
					height: 0,
					color: strokeColor,
					strokeWidth,
				};
			} else if (['rect', 'ellipse', 'arrow'].includes(currentTool)) {
				isDrawing = true;
				currentDrawElement = {
					id: `draw-${Date.now()}`,
					tool: currentTool as any,
					x: pos.x,
					y: pos.y,
					width: 0,
					height: 0,
					color: strokeColor,
					fillColor: 'transparent',
					strokeWidth,
				};
			} else if (currentTool === 'text') {
				const textPrompt = prompt('Masukkan teks catatan:', 'Catatan arsitektur');
				if (textPrompt) {
					saveHistory();
					elements = [
						...elements,
						{
							id: `text-${Date.now()}`,
							tool: 'text',
							x: pos.x,
							y: pos.y,
							width: 180,
							height: 40,
							color: strokeColor,
							strokeWidth: 1,
							text: textPrompt,
						},
					];
				}
			}
		} else {
			selectedNodeId = null;
			connectSourceId = null;
		}
	}

	function handleCanvasPointerMove(e: PointerEvent) {
		if (isPanning) {
			panX = e.clientX - panStartX;
			panY = e.clientY - panStartY;
			return;
		}

		if (isDraggingNode && dragNodeId) {
			const pos = screenToCanvas(e.clientX, e.clientY);
			nodes = nodes.map((n) =>
				n.id === dragNodeId
					? { ...n, x: Math.round(pos.x - dragOffset.x), y: Math.round(pos.y - dragOffset.y) }
					: n
			);
			return;
		}

		if (isDrawing && currentDrawElement) {
			const pos = screenToCanvas(e.clientX, e.clientY);
			if (currentDrawElement.tool === 'pen' && currentDrawElement.points) {
				currentDrawElement.points = [...currentDrawElement.points, { x: pos.x, y: pos.y }];
			} else {
				currentDrawElement.width = pos.x - currentDrawElement.x;
				currentDrawElement.height = pos.y - currentDrawElement.y;
			}
		}
	}

	function handleCanvasPointerUp() {
		if (isPanning) {
			isPanning = false;
		}

		if (isDraggingNode) {
			isDraggingNode = false;
			dragNodeId = null;
		}

		if (isDrawing && currentDrawElement) {
			saveHistory();
			elements = [...elements, currentDrawElement];
			currentDrawElement = null;
			isDrawing = false;
		}
	}

	// Zoom Controls
	function handleWheel(e: WheelEvent) {
		e.preventDefault();
		const zoomFactor = 1.1;
		const oldZoom = zoom;
		let newZoom = e.deltaY < 0 ? oldZoom * zoomFactor : oldZoom / zoomFactor;
		newZoom = Math.min(Math.max(0.3, newZoom), 2.5);

		// Zoom centered on cursor
		const rect = (e.currentTarget as HTMLElement).getBoundingClientRect();
		const mouseX = e.clientX - rect.left;
		const mouseY = e.clientY - rect.top;

		panX = mouseX - (mouseX - panX) * (newZoom / oldZoom);
		panY = mouseY - (mouseY - panY) * (newZoom / oldZoom);
		zoom = newZoom;
	}

	function zoomIn() {
		zoom = Math.min(2.5, zoom * 1.2);
	}
	function zoomOut() {
		zoom = Math.max(0.3, zoom / 1.2);
	}
	function zoomReset() {
		zoom = 1;
		panX = 80;
		panY = 60;
	}

	// History Undo / Redo
	function saveHistory() {
		history = [...history.slice(0, historyStep + 1), JSON.parse(JSON.stringify(elements))];
		historyStep = history.length - 1;
	}

	function undo() {
		if (historyStep > 0) {
			historyStep--;
			elements = JSON.parse(JSON.stringify(history[historyStep]));
			toast.info('Undo');
		} else if (historyStep === 0) {
			historyStep = -1;
			elements = [];
			toast.info('Undo ke awal');
		}
	}

	// Node Management
	function addNode(template: (typeof NODE_CATALOG)[0]) {
		const newId = `node-${Date.now().toString(36).slice(-4)}`;
		const canvasCenter = screenToCanvas(window.innerWidth / 2, window.innerHeight / 2);
		const newNode: ArchNode = {
			id: newId,
			label: template.label,
			type: template.type as any,
			provider: template.provider,
			x: Math.round(canvasCenter.x - 110 + (Math.random() * 40 - 20)),
			y: Math.round(canvasCenter.y - 40 + (Math.random() * 40 - 20)),
			width: 220,
			height: 84,
		};
		nodes = [...nodes, newNode];
		selectedNodeId = newId;
		toast.success(`Node ${template.label} ditambahkan.`);
	}

	function removeNode(id: string) {
		nodes = nodes.filter((n) => n.id !== id);
		edges = edges.filter((e) => e.from !== id && e.to !== id);
		if (selectedNodeId === id) selectedNodeId = null;
		toast.info('Node dihapus.');
	}

	function startConnect(id: string) {
		if (!connectSourceId) {
			connectSourceId = id;
			toast.info('Klik node target untuk menghubungkan.');
		} else if (connectSourceId === id) {
			connectSourceId = null;
		} else {
			const exists = edges.some((e) => e.from === connectSourceId && e.to === id);
			if (!exists) {
				edges = [
					...edges,
					{
						id: `edge-${Date.now()}`,
						from: connectSourceId,
						to: id,
						protocol: 'HTTPS / Internal RPC',
						latencyMs: 5,
					},
				];
				toast.success('Koneksi arsitektur terhubung!');
			}
			connectSourceId = null;
		}
	}

	function removeEdge(edgeId: string) {
		edges = edges.filter((e) => e.id !== edgeId);
		toast.info('Koneksi dihapus.');
	}

	// Node drag initiation
	function startNodeDrag(e: MouseEvent, node: ArchNode) {
		if (connectSourceId) {
			startConnect(node.id);
			return;
		}
		isDraggingNode = true;
		dragNodeId = node.id;
		selectedNodeId = node.id;
		const pos = screenToCanvas(e.clientX, e.clientY);
		dragOffset = {
			x: pos.x - node.x,
			y: pos.y - node.y,
		};
		e.stopPropagation();
	}

	// Curve Connector Coordinates
	function getConnectorPath(fromNode: ArchNode, toNode: ArchNode) {
		const startX = fromNode.x + fromNode.width;
		const startY = fromNode.y + fromNode.height / 2;
		const endX = toNode.x;
		const endY = toNode.y + toNode.height / 2;

		const dx = Math.abs(endX - startX) * 0.55;
		return `M ${startX} ${startY} C ${startX + dx} ${startY}, ${endX - dx} ${endY}, ${endX} ${endY}`;
	}

	function getPacketPosition(fromNode: ArchNode, toNode: ArchNode, progress: number) {
		const startX = fromNode.x + fromNode.width;
		const startY = fromNode.y + fromNode.height / 2;
		const endX = toNode.x;
		const endY = toNode.y + toNode.height / 2;

		// Cubic bezier evaluation: B(t) = (1-t)^3 P0 + 3(1-t)^2 t P1 + 3(1-t) t^2 P2 + t^3 P3
		const dx = Math.abs(endX - startX) * 0.55;
		const p0x = startX, p0y = startY;
		const p1x = startX + dx, p1y = startY;
		const p2x = endX - dx, p2y = endY;
		const p3x = endX, p3y = endY;

		const t = progress;
		const mt = 1 - t;
		const x = mt*mt*mt*p0x + 3*mt*mt*t*p1x + 3*mt*t*t*p2x + t*t*t*p3x;
		const y = mt*mt*mt*p0y + 3*mt*mt*t*p1y + 3*mt*t*t*p2y + t*t*t*p3y;
		return { x, y };
	}

	// Code Generators
	let mermaidDiagram = $derived.by(() => {
		const lines = ['flowchart LR'];
		nodes.forEach((n) => {
			lines.push(`  ${n.id}["[${n.type.toUpperCase()}]\\n${n.label}\\n(${n.provider})"]`);
		});
		edges.forEach((e) => {
			lines.push(`  ${e.from} -->|"${e.protocol}"| ${e.to}`);
		});
		return lines.join('\n');
	});

	let terraformScaffold = $derived.by(() => {
		const out = [
			'# Terraform Scaffold generated by NextWork Paperdraw Simulator',
			'terraform {',
			'  required_providers {',
			'    cloudflare = { source = "cloudflare/cloudflare", version = "~> 4.0" }',
			'  }',
			'}\n',
		];
		nodes.forEach((n) => {
			const safeId = n.id.replace(/[^a-zA-Z0-9_]/g, '_');
			if (n.type === 'gateway') {
				out.push(`resource "cloudflare_worker_route" "${safeId}" {\n  zone_id = var.cf_zone_id\n  pattern = "*example.com/*"\n  script_name = cloudflare_worker_script.${safeId}.name\n}`);
			} else if (n.type === 'compute') {
				out.push(`resource "cloudflare_worker_script" "${safeId}" {\n  name = "${n.label.toLowerCase().replace(/[^a-z0-9\-]/g, '-')}"\n  content = file("dist/worker.js")\n}`);
			} else if (n.type === 'database') {
				out.push(`resource "cloudflare_d1_database" "${safeId}" {\n  name = "${safeId}_db"\n}`);
			} else if (n.type === 'storage') {
				out.push(`resource "cloudflare_r2_bucket" "${safeId}" {\n  name = "${safeId}-assets"\n}`);
			}
		});
		return out.join('\n\n');
	});

	function exportSvg() {
		const svgEl = document.getElementById('whiteboard-svg-canvas');
		if (!svgEl) return;
		const serializer = new XMLSerializer();
		const svgStr = serializer.serializeToString(svgEl);
		const blob = new Blob([svgStr], { type: 'image/svg+xml;charset=utf-8' });
		const url = URL.createObjectURL(blob);
		const a = document.createElement('a');
		a.href = url;
		a.download = `architecture-blueprint-${Date.now()}.svg`;
		a.click();
		URL.revokeObjectURL(url);
		toast.success('SVG Blueprint berhasil diunduh!');
	}

	function launchAiLab() {
		sessionStorage.setItem(
			'prefill_prompt',
			`Build this production architecture:\n${mermaidDiagram}\n\nComponents:\n` +
				nodes.map((n) => `- ${n.label} (${n.provider})`).join('\n')
		);
		goto('/create');
	}
</script>

<svelte:head>
	<title>Whiteboard & Architecture Simulator | NextWork</title>
</svelte:head>

<div class="whiteboard-container">
	<!-- Top Navigation & Control Header -->
	<header class="top-bar">
		<div class="brand-group">
			<a href="/projects" class="btn-back">← Labs</a>
			<div class="brand-pill">📐 NEXTWORK CANVAS</div>
			<div class="mode-switcher">
				<button
					type="button"
					class="switch-btn"
					class:active={activeEngineMode === 'simulator'}
					onclick={() => (activeEngineMode = 'simulator')}
				>
					⚡ System Simulator (Paperdraw)
				</button>
				<button
					type="button"
					class="switch-btn"
					class:active={activeEngineMode === 'whiteboard'}
					onclick={() => (activeEngineMode = 'whiteboard')}
				>
					✏️ Whiteboard Draw (Excalidraw)
				</button>
			</div>
		</div>

		<!-- Telemetry Dials (when in simulator mode) -->
		{#if activeEngineMode === 'simulator'}
			<div class="telemetry-bar">
				<div class="telemetry-item status" style="color: {systemStatus.color}; background: {systemStatus.bg};">
					<span class="dot" style="background: {systemStatus.color};"></span>
					{systemStatus.text}
				</div>
				<div class="telemetry-item">
					<span class="label">RPS:</span>
					<strong>{effectiveRps.toLocaleString()}</strong>
				</div>
				<div class="telemetry-item">
					<span class="label">P99:</span>
					<strong>{effectiveLatency} ms</strong>
				</div>
				<div class="telemetry-item">
					<span class="label">Success:</span>
					<strong>{successRate}%</strong>
				</div>
			</div>
		{/if}

		<!-- Action Buttons -->
		<div class="action-group">
			<button type="button" class="btn-top" onclick={exportSvg} title="Export sebagai file SVG">
				📥 Export SVG
			</button>
			<button type="button" class="btn-launch-lab" onclick={launchAiLab}>
				✨ Launch AI Lab →
			</button>
		</div>
	</header>

	<!-- Main Sub-Toolbar / Tool Picker -->
	<div class="sub-toolbar">
		{#if activeEngineMode === 'simulator'}
			<div class="tool-section">
				<span class="section-label">Templates:</span>
				<button type="button" class="btn-sm" onclick={() => loadPreset('serverless')}>⚡ Edge Serverless</button>
				<button type="button" class="btn-sm" onclick={() => loadPreset('microservices')}>☸️ Microservices</button>
				<button type="button" class="btn-sm" onclick={() => loadPreset('ai-rag')}>🧠 AI RAG Pipeline</button>
			</div>

			<div class="tool-divider"></div>

			<!-- Component Add Buttons -->
			<div class="tool-section palette-scroll">
				<span class="section-label">Add Node:</span>
				{#each NODE_CATALOG as cat}
					<button type="button" class="btn-component" onclick={() => addNode(cat)}>
						<span class="icon">{cat.icon}</span>
						<span class="text">{cat.label}</span>
					</button>
				{/each}
			</div>

			<div class="tool-divider"></div>

			<!-- Chaos Controls -->
			<div class="tool-section chaos-bar">
				<span class="section-label">Chaos Injection:</span>
				<button
					type="button"
					class="btn-chaos"
					class:active={chaosDbKilled}
					onclick={() => (chaosDbKilled = !chaosDbKilled)}
				>
					💥 Kill DB
				</button>
				<button
					type="button"
					class="btn-chaos"
					class:active={chaosLatencySpike}
					onclick={() => (chaosLatencySpike = !chaosLatencySpike)}
				>
					🐢 +800ms Spike
				</button>
				<button
					type="button"
					class="btn-chaos"
					class:active={chaosDdosFlood}
					onclick={() => (chaosDdosFlood = !chaosDdosFlood)}
				>
					💣 DDoS 5x
				</button>
				{#if chaosDbKilled || chaosLatencySpike || chaosDdosFlood}
					<button
						type="button"
						class="btn-sm danger"
						onclick={() => {
							chaosDbKilled = false;
							chaosLatencySpike = false;
							chaosDdosFlood = false;
							toast.success('Sistem dipulihkan ke kondisi prima.');
						}}
					>
						🧹 Reset Chaos
					</button>
				{/if}
			</div>
		{:else}
			<!-- Whiteboard Tools -->
			<div class="tool-section">
				<span class="section-label">Tools:</span>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'select'}
					onclick={() => (currentTool = 'select')}
					title="Pilih & Pindah"
				>
					↖ Select
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'pen'}
					onclick={() => (currentTool = 'pen')}
					title="Pena Coret Bebas"
				>
					✏️ Pen
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'rect'}
					onclick={() => (currentTool = 'rect')}
					title="Kotak"
				>
					▢ Box
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'ellipse'}
					onclick={() => (currentTool = 'ellipse')}
					title="Lingkaran"
				>
					○ Circle
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'arrow'}
					onclick={() => (currentTool = 'arrow')}
					title="Panah Arsitektur"
				>
					↗ Arrow
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'text'}
					onclick={() => (currentTool = 'text')}
					title="Catatan Teks"
				>
					T Text
				</button>
				<button
					type="button"
					class="btn-tool"
					class:active={currentTool === 'eraser'}
					onclick={() => (currentTool = 'eraser')}
					title="Penghapus"
				>
					🧹 Eraser
				</button>
			</div>

			<div class="tool-divider"></div>

			<!-- Palette Colors (Academic Flat) -->
			<div class="tool-section">
				<span class="section-label">Color:</span>
				{#each ['#1e3a5f', '#0f172a', '#2d7a4f', '#a63d40', '#b8860b', '#64748b'] as c}
					<button
						type="button"
						class="color-dot"
						class:active={strokeColor === c}
						style="background: {c};"
						onclick={() => (strokeColor = c)}
					></button>
				{/each}
			</div>

			<div class="tool-divider"></div>

			<div class="tool-section">
				<button type="button" class="btn-sm" onclick={undo} title="Undo coretan">↩ Undo</button>
				<button
					type="button"
					class="btn-sm danger"
					onclick={() => {
						saveHistory();
						elements = [];
						toast.info('Canvas coretan dibersihkan.');
					}}
				>
					🗑️ Clear Strokes
				</button>
			</div>
		{/if}
	</div>

	<!-- Infinite Canvas Viewport -->
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div
		id="infinite-viewport"
		class="infinite-viewport"
		class:panning={isPanning || isSpacePressed}
		onpointerdown={handleCanvasPointerDown}
		onpointermove={handleCanvasPointerMove}
		onpointerup={handleCanvasPointerUp}
		onwheel={handleWheel}
	>
		<!-- Canvas Grid Background -->
		<div
			class="canvas-grid-bg"
			style="transform: translate({panX}px, {panY}px) scale({zoom}); transform-origin: 0 0;"
		>
			<!-- SVG Stage for Wires, Packets & Freehand Drawings -->
			<svg id="whiteboard-svg-canvas" class="svg-stage" width="5000" height="5000">
				<defs>
					<marker id="arrowhead" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">
						<polygon points="0 0, 8 3, 0 6" fill="#1e3a5f" />
					</marker>
					<marker id="arrowhead-crit" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">
						<polygon points="0 0, 8 3, 0 6" fill="#a63d40" />
					</marker>
				</defs>

				<!-- Architecture Connectors (Wires) -->
				{#each edges as edge}
					{@const fromNode = nodes.find((n) => n.id === edge.from)}
					{@const toNode = nodes.find((n) => n.id === edge.to)}
					{#if fromNode && toNode}
						{@const pathD = getConnectorPath(fromNode, toNode)}
						<!-- Wire glow / track -->
						<path
							d={pathD}
							class="arch-wire-bg"
							stroke={chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database') ? '#fca5a5' : '#e2e8f0'}
						/>
						<!-- Active wire line -->
						<path
							d={pathD}
							class="arch-wire"
							stroke={chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database') ? '#a63d40' : '#1e3a5f'}
							stroke-dasharray={chaosLatencySpike ? '6 6' : 'none'}
							marker-end="url(#{chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database') ? 'arrowhead-crit' : 'arrowhead'})"
						/>

						<!-- Live Animated Traffic Packets along the wire -->
						{#if isSimulating}
							{#each [0, 0.33, 0.66] as offset}
								{@const progress = (packetAnimClock + offset) % 1}
								{@const pos = getPacketPosition(fromNode, toNode, progress)}
								<circle
									cx={pos.x}
									cy={pos.y}
									r={chaosDdosFlood ? 5 : 4}
									fill={chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database') ? '#a63d40' : '#2d7a4f'}
									stroke="#ffffff"
									stroke-width="1.5"
								/>
							{/each}
						{/if}
					{/if}
				{/each}

				<!-- Whiteboard Freehand Elements -->
				{#each elements as el}
					{#if el.tool === 'pen' && el.points && el.points.length > 1}
						<polyline
							points={el.points.map((p) => `${p.x},${p.y}`).join(' ')}
							fill="none"
							stroke={el.color}
							stroke-width={el.strokeWidth}
							stroke-linecap="round"
							stroke-linejoin="round"
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						/>
					{:else if el.tool === 'rect'}
						<rect
							x={el.width >= 0 ? el.x : el.x + el.width}
							y={el.height >= 0 ? el.y : el.y + el.height}
							width={Math.abs(el.width)}
							height={Math.abs(el.height)}
							fill={el.fillColor || 'none'}
							stroke={el.color}
							stroke-width={el.strokeWidth}
							rx="4"
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						/>
					{:else if el.tool === 'ellipse'}
						<ellipse
							cx={el.x + el.width / 2}
							cy={el.y + el.height / 2}
							rx={Math.abs(el.width / 2)}
							ry={Math.abs(el.height / 2)}
							fill={el.fillColor || 'none'}
							stroke={el.color}
							stroke-width={el.strokeWidth}
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						/>
					{:else if el.tool === 'arrow'}
						<line
							x1={el.x}
							y1={el.y}
							x2={el.x + el.width}
							y2={el.y + el.height}
							stroke={el.color}
							stroke-width={el.strokeWidth}
							marker-end="url(#arrowhead)"
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						/>
					{:else if el.tool === 'text'}
						<text
							x={el.x}
							y={el.y + 16}
							font-family="'Inter', sans-serif"
							font-size="14"
							font-weight="600"
							fill={el.color}
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						>
							{el.text}
						</text>
					{/if}
				{/each}

				<!-- In-flight Drawing Preview -->
				{#if currentDrawElement}
					{#if currentDrawElement.tool === 'pen' && currentDrawElement.points}
						<polyline
							points={currentDrawElement.points.map((p) => `${p.x},${p.y}`).join(' ')}
							fill="none"
							stroke={currentDrawElement.color}
							stroke-width={currentDrawElement.strokeWidth}
							stroke-linecap="round"
							stroke-linejoin="round"
						/>
					{:else if currentDrawElement.tool === 'rect'}
						<rect
							x={currentDrawElement.width >= 0 ? currentDrawElement.x : currentDrawElement.x + currentDrawElement.width}
							y={currentDrawElement.height >= 0 ? currentDrawElement.y : currentDrawElement.y + currentDrawElement.height}
							width={Math.abs(currentDrawElement.width)}
							height={Math.abs(currentDrawElement.height)}
							fill="none"
							stroke={currentDrawElement.color}
							stroke-width={currentDrawElement.strokeWidth}
							rx="4"
						/>
					{:else if currentDrawElement.tool === 'ellipse'}
						<ellipse
							cx={currentDrawElement.x + currentDrawElement.width / 2}
							cy={currentDrawElement.y + currentDrawElement.height / 2}
							rx={Math.abs(currentDrawElement.width / 2)}
							ry={Math.abs(currentDrawElement.height / 2)}
							fill="none"
							stroke={currentDrawElement.color}
							stroke-width={currentDrawElement.strokeWidth}
						/>
					{:else if currentDrawElement.tool === 'arrow'}
						<line
							x1={currentDrawElement.x}
							y1={currentDrawElement.y}
							x2={currentDrawElement.x + currentDrawElement.width}
							y2={currentDrawElement.y + currentDrawElement.height}
							stroke={currentDrawElement.color}
							stroke-width={currentDrawElement.strokeWidth}
							marker-end="url(#arrowhead)"
						/>
					{/if}
				{/if}
			</svg>

			<!-- HTML Draggable Nodes Overlay -->
			<div class="nodes-layer">
				{#each nodes as node}
					<!-- svelte-ignore a11y_no_static_element_interactions -->
					<div
						class="node-card type-{node.type}"
						class:selected={selectedNodeId === node.id}
						class:connecting={connectSourceId === node.id}
						class:down={chaosDbKilled && node.type === 'database'}
						style="left: {node.x}px; top: {node.y}px; width: {node.width}px;"
						onmousedown={(e) => startNodeDrag(e, node)}
					>
						<div class="node-header">
							<span class="type-pill">{node.type.toUpperCase()}</span>
							<div class="node-btns">
								<button
									type="button"
									class="btn-mini"
									title="Hubungkan ke node lain"
									onclick={(e) => {
										e.stopPropagation();
										startConnect(node.id);
									}}
								>
									{connectSourceId === node.id ? '🎯' : '🔗'}
								</button>
								<button
									type="button"
									class="btn-mini del"
									title="Hapus node"
									onclick={(e) => {
										e.stopPropagation();
										removeNode(node.id);
									}}
								>
									×
								</button>
							</div>
						</div>

						<div class="node-content">
							<div class="node-title">{node.label}</div>
							<div class="node-sub">{node.provider}</div>
						</div>

						<!-- Port handle for wire connection -->
						<div
							class="port-out"
							title="Klik untuk membuat kabel koneksi"
							onclick={(e) => {
								e.stopPropagation();
								startConnect(node.id);
							}}
						></div>
					</div>
				{/each}
			</div>
		</div>

		<!-- Zoom & View Controls Overlay -->
		<div class="zoom-controls">
			<button type="button" class="btn-zoom" onclick={zoomIn} title="Zoom In">+</button>
			<span class="zoom-text">{Math.round(zoom * 100)}%</span>
			<button type="button" class="btn-zoom" onclick={zoomOut} title="Zoom Out">−</button>
			<button type="button" class="btn-zoom reset" onclick={zoomReset} title="Reset View">⊙ 100%</button>
		</div>

		<!-- Canvas Quick Help Tip -->
		<div class="canvas-hint">
			<span>Space + Drag untuk geser</span> · <span>Scroll untuk zoom</span> · <span>Klik port 🔗 untuk hubungkan</span>
		</div>
	</div>
</div>

<style>
	:global(body) {
		overflow: hidden;
	}

	.whiteboard-container {
		display: flex;
		flex-direction: column;
		height: 100vh;
		width: 100vw;
		background: #f8f6f1;
		font-family: 'Inter', system-ui, -apple-system, sans-serif;
		color: #0f172a;
		overflow: hidden;
		user-select: none;
	}

	/* Top Navigation Bar */
	.top-bar {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.6rem 1.25rem;
		background: #ffffff;
		border-bottom: 1px solid #ded8cc;
		z-index: 50;
		gap: 1rem;
	}

	.brand-group {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.btn-back {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
		padding: 0.35rem 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #ffffff;
	}
	.btn-back:hover {
		background: #f8f6f1;
	}

	.brand-pill {
		font-size: 0.78rem;
		font-weight: 800;
		letter-spacing: 0.05em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
	}

	.mode-switcher {
		display: flex;
		background: #f1ede4;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 2px;
	}

	.switch-btn {
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border: none;
		background: transparent;
		color: #64748b;
		cursor: pointer;
		border-radius: 4px;
	}
	.switch-btn.active {
		background: #ffffff;
		color: #1e3a5f;
		font-weight: 700;
		border: 1px solid #ded8cc;
	}

	/* Telemetry Dials */
	.telemetry-bar {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		font-size: 0.82rem;
	}

	.telemetry-item {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		padding: 0.25rem 0.6rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
	}

	.telemetry-item.status {
		font-weight: 700;
		font-size: 0.78rem;
		border-color: currentColor;
	}

	.telemetry-item .label {
		color: #64748b;
	}

	.dot {
		width: 7px;
		height: 7px;
		border-radius: 50%;
		display: inline-block;
	}

	.action-group {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-top {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.4rem 0.75rem;
		border: 1px solid #ded8cc;
		background: #ffffff;
		border-radius: 4px;
		color: #1e3a5f;
		cursor: pointer;
	}
	.btn-top:hover {
		background: #f8f6f1;
	}

	.btn-launch-lab {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.45rem 0.9rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-launch-lab:hover {
		background: #152942;
	}

	/* Sub-toolbar */
	.sub-toolbar {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		padding: 0.45rem 1.25rem;
		background: #ffffff;
		border-bottom: 1px solid #ded8cc;
		z-index: 40;
		overflow-x: auto;
	}

	.tool-section {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.section-label {
		font-size: 0.72rem;
		font-weight: 700;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		margin-right: 0.2rem;
	}

	.tool-divider {
		width: 1px;
		height: 22px;
		background: #ded8cc;
		margin: 0 0.3rem;
	}

	.btn-sm {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.3rem 0.6rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		color: #0f172a;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-sm:hover {
		background: #f8f6f1;
	}
	.btn-sm.danger {
		color: #a63d40;
		border-color: #fca5a5;
		background: #fef2f2;
	}

	.btn-component {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.3rem 0.65rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-component:hover {
		border-color: #1e3a5f;
		background: #f1ede4;
	}

	.btn-chaos {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.3rem 0.65rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
		color: #64748b;
	}
	.btn-chaos.active {
		background: #fee2e2;
		color: #a63d40;
		border-color: #a63d40;
	}

	.btn-tool {
		font-size: 0.78rem;
		font-weight: 600;
		padding: 0.35rem 0.7rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
		color: #0f172a;
	}
	.btn-tool.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.color-dot {
		width: 18px;
		height: 18px;
		border-radius: 50%;
		border: 2px solid transparent;
		cursor: pointer;
	}
	.color-dot.active {
		border-color: #0f172a;
		transform: scale(1.15);
	}

	/* Infinite Canvas Viewport */
	.infinite-viewport {
		position: relative;
		flex: 1;
		width: 100%;
		height: 100%;
		background-color: #f8f6f1;
		background-image: radial-gradient(#ded8cc 1.2px, transparent 1.2px);
		background-size: 24px 24px;
		overflow: hidden;
		cursor: crosshair;
	}
	.infinite-viewport.panning {
		cursor: grab;
	}
	.infinite-viewport.panning:active {
		cursor: grabbing;
	}

	.canvas-grid-bg {
		position: absolute;
		top: 0;
		left: 0;
		width: 5000px;
		height: 5000px;
	}

	.svg-stage {
		position: absolute;
		top: 0;
		left: 0;
		pointer-events: auto;
		z-index: 10;
	}

	.arch-wire-bg {
		fill: none;
		stroke-width: 5;
	}
	.arch-wire {
		fill: none;
		stroke-width: 2;
	}

	polyline.erasing:hover,
	rect.erasing:hover,
	ellipse.erasing:hover,
	line.erasing:hover,
	text.erasing:hover {
		opacity: 0.3;
		cursor: pointer;
	}

	/* Nodes Layer */
	.nodes-layer {
		position: absolute;
		top: 0;
		left: 0;
		pointer-events: none;
		z-index: 20;
	}

	.node-card {
		position: absolute;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 0.8rem;
		pointer-events: auto;
		cursor: move;
		user-select: none;
		box-sizing: border-box;
	}
	.node-card:hover {
		border-color: #1e3a5f;
	}
	.node-card.selected {
		border: 2px solid #1e3a5f;
	}
	.node-card.connecting {
		border: 2px dashed #2d7a4f;
	}
	.node-card.down {
		border: 2px solid #a63d40;
		background: #fef2f2;
	}

	.node-card.type-gateway {
		border-left: 4px solid #1e3a5f;
	}
	.node-card.type-compute {
		border-left: 4px solid #2d7a4f;
	}
	.node-card.type-database {
		border-left: 4px solid #b8860b;
	}
	.node-card.type-queue {
		border-left: 4px solid #8b5cf6;
	}
	.node-card.type-storage {
		border-left: 4px solid #3b82f6;
	}
	.node-card.type-ai {
		border-left: 4px solid #ec4899;
	}

	.node-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.3rem;
	}

	.type-pill {
		font-size: 0.62rem;
		font-weight: 800;
		letter-spacing: 0.04em;
		color: #64748b;
	}

	.node-btns {
		display: flex;
		align-items: center;
		gap: 0.25rem;
	}

	.btn-mini {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 3px;
		font-size: 0.72rem;
		padding: 0.15rem 0.35rem;
		cursor: pointer;
		color: #0f172a;
	}
	.btn-mini:hover {
		background: #e2e8f0;
	}
	.btn-mini.del:hover {
		background: #fee2e2;
		color: #a63d40;
	}

	.node-title {
		font-size: 0.85rem;
		font-weight: 700;
		color: #0f172a;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.node-sub {
		font-size: 0.72rem;
		color: #64748b;
	}

	.port-out {
		position: absolute;
		right: -6px;
		top: 50%;
		transform: translateY(-50%);
		width: 12px;
		height: 12px;
		border-radius: 50%;
		background: #1e3a5f;
		border: 2px solid #ffffff;
		cursor: pointer;
	}
	.port-out:hover {
		background: #2d7a4f;
		transform: translateY(-50%) scale(1.3);
	}

	/* Zoom Controls */
	.zoom-controls {
		position: absolute;
		bottom: 1.25rem;
		left: 1.25rem;
		display: flex;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.25rem;
		gap: 0.25rem;
		z-index: 30;
	}

	.btn-zoom {
		font-size: 0.85rem;
		font-weight: 700;
		padding: 0.3rem 0.6rem;
		border: 1px solid #ded8cc;
		background: #ffffff;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-zoom:hover {
		background: #f8f6f1;
	}
	.btn-zoom.reset {
		font-size: 0.75rem;
		font-weight: 600;
	}

	.zoom-text {
		font-size: 0.78rem;
		font-weight: 600;
		color: #64748b;
		padding: 0 0.4rem;
	}

	.canvas-hint {
		position: absolute;
		bottom: 1.25rem;
		right: 1.25rem;
		font-size: 0.72rem;
		color: #64748b;
		background: #ffffffcc;
		backdrop-filter: blur(4px);
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		z-index: 30;
	}
</style>
