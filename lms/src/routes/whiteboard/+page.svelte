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
		specs?: {
			cpu?: string;
			ram?: string;
			engine?: string;
			ttl?: string;
			notes?: string;
		};
	}

	interface ArchEdge {
		id: string;
		from: string;
		to: string;
		protocol: string;
		latencyMs: number;
	}

	// Types for Whiteboard Drawing (Excalidraw / tldraw mode)
	type DrawTool = 'select' | 'pan' | 'pen' | 'rect' | 'ellipse' | 'arrow' | 'text' | 'sticky' | 'eraser';

	interface DrawElement {
		id: string;
		tool: 'pen' | 'rect' | 'ellipse' | 'arrow' | 'text' | 'sticky';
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
	let windowWidth = $state(1200);
	let windowHeight = $state(800);

	// Whiteboard Drawing State
	let currentTool = $state<DrawTool>('select');
	let strokeColor = $state('#1e3a5f');
	let strokeWidth = $state(2);
	let stickyColor = $state('#fef08a'); // Default pastel yellow
	let elements = $state<DrawElement[]>([]);
	let history = $state<DrawElement[][]>([]);
	let historyStep = $state(-1);
	let isDrawing = $state(false);
	let currentDrawElement = $state<DrawElement | null>(null);

	// Architecture Simulator State (Paperdraw)
	let nodes = $state<ArchNode[]>([
		{
			id: 'gw-1',
			label: 'Cloudflare Edge / Anycast',
			type: 'gateway',
			provider: 'Cloudflare',
			x: 80,
			y: 180,
			width: 220,
			height: 84,
			specs: { cpu: 'Global Edge Anycast', ram: 'Unmetered', engine: 'TLS 1.3 / HTTP3' }
		},
		{
			id: 'app-1',
			label: 'Core API Worker Runtime',
			type: 'compute',
			provider: 'Cloudflare Workers',
			x: 380,
			y: 180,
			width: 220,
			height: 84,
			specs: { cpu: 'V8 Isolate', ram: '128 MB', engine: 'TypeScript / Rust WASM' }
		},
		{
			id: 'db-1',
			label: 'D1 Distributed SQLite',
			type: 'database',
			provider: 'Cloudflare D1',
			x: 680,
			y: 100,
			width: 220,
			height: 84,
			specs: { engine: 'D1 SQLite Read-Replication', notes: 'Automated 6h backup' }
		},
		{
			id: 'cache-1',
			label: 'KV In-Memory Cache',
			type: 'database',
			provider: 'Workers KV',
			x: 680,
			y: 260,
			width: 220,
			height: 84,
			specs: { engine: 'Key-Value In-Memory', ttl: '300s' }
		},
		{
			id: 'queue-1',
			label: 'Async Event Queue',
			type: 'queue',
			provider: 'Cloudflare Queues',
			x: 380,
			y: 340,
			width: 220,
			height: 84,
			specs: { engine: 'At-least-once queue', notes: 'Batch size: 100' }
		},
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

	// Selected Node for Inspector Panel
	let selectedNode = $derived(nodes.find((n) => n.id === selectedNodeId) || null);
	let showNodeInspector = $state(false);

	// Paperdraw Live Traffic & Chaos Simulation Engine
	let isSimulating = $state(true);
	let trafficRps = $state(1500);
	let chaosDbKilled = $state(false);
	let chaosLatencySpike = $state(false);
	let chaosDdosFlood = $state(false);
	let packetAnimClock = $state(0);

	// AI Architecture Copilot State
	let showAiModal = $state(false);
	let aiPrompt = $state('');
	let isGeneratingAi = $state(false);

	// Export / Import File Reference
	let fileInputRef: HTMLInputElement | undefined = $state();

	// Animation tick for traffic packets & window resize tracking
	onMount(() => {
		windowWidth = window.innerWidth;
		windowHeight = window.innerHeight;
		const handleResize = () => {
			windowWidth = window.innerWidth;
			windowHeight = window.innerHeight;
		};
		window.addEventListener('resize', handleResize);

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

		// Keyboard event listeners (Space to pan, Delete to remove, Esc to deselect)
		const handleKeyDown = (e: KeyboardEvent) => {
			if (e.code === 'Space' && !e.repeat && document.activeElement?.tagName !== 'INPUT' && document.activeElement?.tagName !== 'TEXTAREA') {
				isSpacePressed = true;
			}
			if ((e.key === 'Delete' || e.key === 'Backspace') && selectedNodeId && document.activeElement?.tagName !== 'INPUT' && document.activeElement?.tagName !== 'TEXTAREA') {
				removeNode(selectedNodeId);
			}
			if (e.key === 'Escape') {
				selectedNodeId = null;
				connectSourceId = null;
				showNodeInspector = false;
				showAiModal = false;
			}
		};
		const handleKeyUp = (e: KeyboardEvent) => {
			if (e.code === 'Space') {
				isSpacePressed = false;
			}
		};

		window.addEventListener('keydown', handleKeyDown);
		window.addEventListener('keyup', handleKeyUp);

		return () => {
			window.removeEventListener('resize', handleResize);
			window.removeEventListener('keydown', handleKeyDown);
			window.removeEventListener('keyup', handleKeyUp);
			cancelAnimationFrame(frameId);
		};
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
		const anyNodeDown = nodes.some((n) => n.isDown);
		if (chaosDbKilled || anyNodeDown) return 32.4;
		if (chaosDdosFlood) return 88.5;
		if (chaosLatencySpike) return 94.2;
		return 99.98;
	});
	let systemStatus = $derived.by(() => {
		const anyNodeDown = nodes.some((n) => n.isDown);
		if (chaosDbKilled || anyNodeDown) return { text: 'OUTAGE (CRITICAL DOWN)', color: '#a63d40', bg: '#fee2e2' };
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
			} else if (currentTool === 'sticky') {
				saveHistory();
				const note = prompt('Tulis isi Sticky Note:', 'Catatan arsitektur / Catatan PRD');
				if (note) {
					elements = [
						...elements,
						{
							id: `sticky-${Date.now()}`,
							tool: 'sticky',
							x: Math.round(pos.x),
							y: Math.round(pos.y),
							width: 170,
							height: 120,
							color: '#0f172a',
							fillColor: stickyColor,
							strokeWidth: 1,
							text: note,
						},
					];
					toast.success('Sticky Note disematkan!');
				}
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
			showNodeInspector = false;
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
		const canvasCenter = screenToCanvas(windowWidth / 2, windowHeight / 2);
		const newNode: ArchNode = {
			id: newId,
			label: template.label,
			type: template.type as any,
			provider: template.provider,
			x: Math.round(canvasCenter.x - 110 + (Math.random() * 40 - 20)),
			y: Math.round(canvasCenter.y - 40 + (Math.random() * 40 - 20)),
			width: 220,
			height: 84,
			specs: { cpu: 'Default', ram: 'Default' }
		};
		nodes = [...nodes, newNode];
		selectedNodeId = newId;
		showNodeInspector = true;
		toast.success(`Node ${template.label} ditambahkan.`);
	}

	function removeNode(id: string) {
		nodes = nodes.filter((n) => n.id !== id);
		edges = edges.filter((e) => e.from !== id && e.to !== id);
		if (selectedNodeId === id) {
			selectedNodeId = null;
			showNodeInspector = false;
		}
		toast.info('Node dihapus.');
	}

	function duplicateNode(node: ArchNode) {
		const newId = `node-${Date.now().toString(36).slice(-4)}`;
		const copy: ArchNode = {
			...JSON.parse(JSON.stringify(node)),
			id: newId,
			label: `${node.label} (Copy)`,
			x: node.x + 40,
			y: node.y + 40,
		};
		nodes = [...nodes, copy];
		selectedNodeId = newId;
		toast.success(`Node diduplikasi.`);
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
		showNodeInspector = true;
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

	// Mini-map radar calculation
	const MINI_SCALE = 0.028; // 5000px canvas -> 140px width
	let minimapCamera = $derived({
		x: Math.max(0, (-panX / zoom) * MINI_SCALE),
		y: Math.max(0, (-panY / zoom) * MINI_SCALE),
		width: Math.min(140, (windowWidth / zoom) * MINI_SCALE),
		height: Math.min(100, (windowHeight / zoom) * MINI_SCALE),
	});

	function handleMinimapClick(e: MouseEvent) {
		const rect = (e.currentTarget as HTMLElement).getBoundingClientRect();
		const clickX = e.clientX - rect.left;
		const clickY = e.clientY - rect.top;

		const targetCanvasX = clickX / MINI_SCALE;
		const targetCanvasY = clickY / MINI_SCALE;

		panX = windowWidth / 2 - targetCanvasX * zoom;
		panY = windowHeight / 2 - targetCanvasY * zoom;
	}

	// AI Architecture Copilot Generation
	async function generateArchitectureWithAi() {
		if (!aiPrompt.trim()) {
			toast.error('Masukkan prompt deskripsi arsitektur.');
			return;
		}

		isGeneratingAi = true;
		try {
			const res = await fetch('/api/tools/architecture-generate', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ prompt: aiPrompt.trim() }),
			});
			const json = (await res.json()) as any;
			if (json.success && json.data) {
				nodes = json.data.nodes;
				edges = json.data.edges;
				zoom = 0.9;
				panX = 100;
				panY = 80;
				showAiModal = false;
				toast.success(`✨ Arsitektur "${json.data.title}" berhasil di-generate!`);
			} else {
				toast.error(json.error || 'Gagal menghasilkan arsitektur.');
			}
		} catch (err: any) {
			toast.error('Koneksi AI Gateway terputus.');
		} finally {
			isGeneratingAi = false;
		}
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

	// Multi-format Export Handlers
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

	function exportPng() {
		const svgEl = document.getElementById('whiteboard-svg-canvas');
		if (!svgEl) return;
		const serializer = new XMLSerializer();
		const svgStr = serializer.serializeToString(svgEl);
		const img = new Image();
		const svgBlob = new Blob([svgStr], { type: 'image/svg+xml;charset=utf-8' });
		const url = URL.createObjectURL(svgBlob);

		img.onload = () => {
			const canvas = document.createElement('canvas');
			canvas.width = 1920;
			canvas.height = 1080;
			const ctx = canvas.getContext('2d');
			if (ctx) {
				ctx.fillStyle = '#f8f6f1';
				ctx.fillRect(0, 0, canvas.width, canvas.height);
				ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
				const pngUrl = canvas.toDataURL('image/png');
				const a = document.createElement('a');
				a.href = pngUrl;
				a.download = `architecture-screenshot-${Date.now()}.png`;
				a.click();
				toast.success('PNG High-Res berhasil diunduh!');
			}
			URL.revokeObjectURL(url);
		};
		img.src = url;
	}

	function copyMermaid() {
		navigator.clipboard.writeText(mermaidDiagram);
		toast.success('Mermaid code disalin ke clipboard!');
	}

	function copyTerraform() {
		navigator.clipboard.writeText(terraformScaffold);
		toast.success('Terraform HCL disalin ke clipboard!');
	}

	function saveArchitectureFile() {
		const payload = {
			version: 1,
			exportedAt: new Date().toISOString(),
			nodes,
			edges,
			elements,
		};
		const blob = new Blob([JSON.stringify(payload, null, 2)], { type: 'application/json' });
		const url = URL.createObjectURL(blob);
		const a = document.createElement('a');
		a.href = url;
		a.download = `nextwork-architecture-${Date.now()}.arch.json`;
		a.click();
		URL.revokeObjectURL(url);
		toast.success('File .arch.json berhasil disimpan!');
	}

	function handleImportFile(e: Event) {
		const input = e.target as HTMLInputElement;
		const file = input.files?.[0];
		if (!file) return;

		const reader = new FileReader();
		reader.onload = (event) => {
			try {
				const content = event.target?.result as string;
				const data = JSON.parse(content);
				if (Array.isArray(data.nodes) && Array.isArray(data.edges)) {
					nodes = data.nodes;
					edges = data.edges;
					if (Array.isArray(data.elements)) {
						elements = data.elements;
					}
					toast.success(`Arsitektur dari ${file.name} berhasil dimuat!`);
				} else {
					toast.error('Format file arsitektur tidak valid.');
				}
			} catch (err) {
				toast.error('Gagal membaca file JSON.');
			}
			input.value = '';
		};
		reader.readAsText(file);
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
	<!-- Hidden input for JSON file import -->
	<input
		type="file"
		accept=".json,.arch.json"
		bind:this={fileInputRef}
		onchange={handleImportFile}
		style="display: none;"
	/>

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
			<!-- AI Copilot Prompt Trigger -->
			<button
				type="button"
				class="btn-ai-prompt"
				onclick={() => (showAiModal = true)}
				title="Generate arsitektur dari deskripsi teks AI"
			>
				✨ AI Copilot
			</button>

			<!-- Export Dropdown / Buttons -->
			<button type="button" class="btn-top" onclick={exportPng} title="Export screenshot PNG">
				🖼️ PNG
			</button>
			<button type="button" class="btn-top" onclick={exportSvg} title="Export file vector SVG">
				📥 SVG
			</button>
			<button type="button" class="btn-top" onclick={saveArchitectureFile} title="Simpan sebagai file .arch.json">
				💾 Save
			</button>
			<button
				type="button"
				class="btn-top"
				onclick={() => fileInputRef?.click()}
				title="Buka file .arch.json dari disk"
			>
				📂 Open
			</button>
			<button type="button" class="btn-launch-lab" onclick={launchAiLab}>
				Launch AI Lab →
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
				{#if chaosDbKilled || chaosLatencySpike || chaosDdosFlood || nodes.some((n) => n.isDown)}
					<button
						type="button"
						class="btn-sm danger"
						onclick={() => {
							chaosDbKilled = false;
							chaosLatencySpike = false;
							chaosDdosFlood = false;
							nodes = nodes.map((n) => ({ ...n, isDown: false }));
							toast.success('Sistem dipulihkan ke kondisi prima.');
						}}
					>
						🧹 Reset Chaos
					</button>
				{/if}
			</div>

			<div class="tool-divider"></div>

			<div class="tool-section">
				<button type="button" class="btn-sm" onclick={copyMermaid} title="Copy Mermaid code">
					📊 Copy Mermaid
				</button>
				<button type="button" class="btn-sm" onclick={copyTerraform} title="Copy Terraform HCL">
					🏗️ Copy Terraform
				</button>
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
					class:active={currentTool === 'sticky'}
					onclick={() => (currentTool = 'sticky')}
					title="Sticky Note Pastel"
				>
					📝 Sticky Note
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
				<span class="section-label">Stroke:</span>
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

			<!-- Sticky Note Color Picker -->
			{#if currentTool === 'sticky'}
				<div class="tool-section">
					<span class="section-label">Note Color:</span>
					{#each ['#fef08a', '#dcfce7', '#e0e7ff', '#ffedd5'] as sc}
						<button
							type="button"
							class="color-dot square"
							class:active={stickyColor === sc}
							style="background: {sc};"
							onclick={() => (stickyColor = sc)}
						></button>
					{/each}
				</div>
				<div class="tool-divider"></div>
			{/if}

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
						{@const isEdgeDown = fromNode.isDown || toNode.isDown || (chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database'))}
						{@const pathD = getConnectorPath(fromNode, toNode)}
						<!-- Wire track -->
						<path
							d={pathD}
							class="arch-wire-bg"
							stroke={isEdgeDown ? '#fca5a5' : '#e2e8f0'}
						/>
						<!-- Active wire line -->
						<path
							d={pathD}
							class="arch-wire"
							stroke={isEdgeDown ? '#a63d40' : '#1e3a5f'}
							stroke-dasharray={chaosLatencySpike ? '6 6' : 'none'}
							marker-end="url(#{isEdgeDown ? 'arrowhead-crit' : 'arrowhead'})"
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
									fill={isEdgeDown ? '#a63d40' : '#2d7a4f'}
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
					{:else if el.tool === 'sticky'}
						<g
							class="sticky-group"
							class:erasing={currentTool === 'eraser'}
							onclick={() => {
								if (currentTool === 'eraser') {
									elements = elements.filter((item) => item.id !== el.id);
								}
							}}
						>
							<rect
								x={el.x}
								y={el.y}
								width={el.width}
								height={el.height}
								fill={el.fillColor || '#fef08a'}
								stroke="#ded8cc"
								stroke-width="1"
								rx="4"
							/>
							<foreignObject x={el.x + 8} y={el.y + 8} width={el.width - 16} height={el.height - 16}>
								<div class="sticky-text-wrapper">
									{el.text}
								</div>
							</foreignObject>
						</g>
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
						class:down={node.isDown || (chaosDbKilled && node.type === 'database')}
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
							{#if node.specs?.engine}
								<div class="node-spec-tag">{node.specs.engine}</div>
							{/if}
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

		<!-- Interactive Radar Mini-map Navigator (Bottom-Right) -->
		<!-- svelte-ignore a11y_no_static_element_interactions -->
		<div class="minimap-box" onclick={handleMinimapClick} title="Klik untuk teleport kamera canvas">
			<div class="minimap-header">RADAR MINI-MAP</div>
			<div class="minimap-canvas">
				{#each nodes as n}
					<div
						class="mini-node type-{n.type}"
						style="left: {n.x * MINI_SCALE}px; top: {n.y * MINI_SCALE}px; width: {Math.max(5, n.width * MINI_SCALE)}px; height: {Math.max(3, n.height * MINI_SCALE)}px;"
					></div>
				{/each}
				<!-- Viewport camera rect -->
				<div
					class="mini-camera"
					style="left: {minimapCamera.x}px; top: {minimapCamera.y}px; width: {minimapCamera.width}px; height: {minimapCamera.height}px;"
				></div>
			</div>
		</div>

		<!-- Canvas Quick Help Tip -->
		<div class="canvas-hint">
			<span>Space + Drag untuk geser</span> · <span>Scroll untuk zoom</span> · <span>Klik port 🔗 untuk hubungkan</span>
		</div>
	</div>

	<!-- Node Inspector Side Panel (Paperdraw Style) -->
	{#if showNodeInspector && selectedNode}
		<div class="node-inspector-panel">
			<div class="inspector-header">
				<div class="title-wrap">
					<span class="insp-type">{selectedNode.type.toUpperCase()}</span>
					<h3>Node Inspector</h3>
				</div>
				<button type="button" class="btn-close-insp" onclick={() => (showNodeInspector = false)}>×</button>
			</div>

			<div class="inspector-body">
				<div class="form-group">
					<label for="inp-label">Component Label</label>
					<input id="inp-label" type="text" bind:value={selectedNode.label} class="inp-field" />
				</div>

				<div class="form-row">
					<div class="form-group">
						<label for="inp-provider">Provider</label>
						<select id="inp-provider" bind:value={selectedNode.provider} class="inp-field">
							<option value="Cloudflare">Cloudflare</option>
							<option value="AWS">AWS</option>
							<option value="Docker">Docker</option>
							<option value="Kubernetes">Kubernetes</option>
							<option value="GCP">GCP</option>
							<option value="PostgreSQL">PostgreSQL</option>
							<option value="Redis">Redis</option>
							<option value="9router">9router AI</option>
						</select>
					</div>

					<div class="form-group">
						<label for="inp-type">Category</label>
						<select id="inp-type" bind:value={selectedNode.type} class="inp-field">
							<option value="gateway">Gateway</option>
							<option value="compute">Compute</option>
							<option value="database">Database</option>
							<option value="queue">Queue</option>
							<option value="storage">Storage</option>
							<option value="security">Security</option>
							<option value="ai">AI Node</option>
						</select>
					</div>
				</div>

				<div class="form-section-title">Hardware & Engine Specs</div>

				<div class="form-group">
					<label for="inp-engine">Engine / Image</label>
					<input
						id="inp-engine"
						type="text"
						placeholder="e.g. Postgres 16 / D1 / Redis 7"
						value={selectedNode.specs?.engine || ''}
						oninput={(e) => {
							selectedNode.specs = { ...selectedNode.specs, engine: (e.target as HTMLInputElement).value };
						}}
						class="inp-field"
					/>
				</div>

				<div class="form-row">
					<div class="form-group">
						<label for="inp-cpu">CPU / vCPU</label>
						<input
							id="inp-cpu"
							type="text"
							placeholder="e.g. 2 vCPU"
							value={selectedNode.specs?.cpu || ''}
							oninput={(e) => {
								selectedNode.specs = { ...selectedNode.specs, cpu: (e.target as HTMLInputElement).value };
							}}
							class="inp-field"
						/>
					</div>
					<div class="form-group">
						<label for="inp-ram">RAM Memory</label>
						<input
							id="inp-ram"
							type="text"
							placeholder="e.g. 4 GB"
							value={selectedNode.specs?.ram || ''}
							oninput={(e) => {
								selectedNode.specs = { ...selectedNode.specs, ram: (e.target as HTMLInputElement).value };
							}}
							class="inp-field"
						/>
					</div>
				</div>

				<div class="form-group">
					<label for="inp-notes">Resilience & Failover Notes</label>
					<textarea
						id="inp-notes"
						rows="2"
						placeholder="Catatan arsitektur atau konfigurasi failover"
						value={selectedNode.specs?.notes || ''}
						oninput={(e) => {
							selectedNode.specs = { ...selectedNode.specs, notes: (e.target as HTMLTextAreaElement).value };
						}}
						class="inp-field"
					></textarea>
				</div>

				<!-- Single Node Chaos Control -->
				<div class="node-chaos-box">
					<div class="chaos-desc">
						<strong>Node Health Simulation</strong>
						<span>Simulasi crash lokal pada node ini saja untuk menguji circuit breaker.</span>
					</div>
					<button
						type="button"
						class="btn-node-down"
						class:down={selectedNode.isDown}
						onclick={() => (selectedNode.isDown = !selectedNode.isDown)}
					>
						{selectedNode.isDown ? '💥 Node Offline (Crash)' : '✓ Node Healthy (Online)'}
					</button>
				</div>

				<div class="inspector-actions">
					<button type="button" class="btn-insp-sec" onclick={() => duplicateNode(selectedNode)}>
						📑 Duplicate
					</button>
					<button type="button" class="btn-insp-danger" onclick={() => removeNode(selectedNode.id)}>
						🗑️ Delete Node
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- AI Architecture Copilot Modal -->
	{#if showAiModal}
		<div class="modal-backdrop" onclick={() => (showAiModal = false)}>
			<div class="modal-content" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div class="ai-badge">✨ 9ROUTER AI COPILOT</div>
					<h2>Generate Cloud Architecture</h2>
					<p>Jelaskan sistem yang ingin Anda bangun. AI akan merancang topologi node dan kabel koneksi secara instan.</p>
				</div>

				<div class="modal-body">
					<textarea
						bind:value={aiPrompt}
						rows="3"
						placeholder="e.g., Sistem streaming video microservices dengan Redis cache, S3 bucket, dan Kafka event broker."
						class="ai-prompt-area"
					></textarea>

					<div class="quick-prompts">
						<span class="quick-label">Contoh Cepat:</span>
						<button
							type="button"
							class="btn-qp"
							onclick={() => (aiPrompt = 'Sistem ride hailing seperti Uber dengan Redis geospatial, Go API gateway, dan driver tracking Kafka')}
						>
							🚗 Uber Dispatch
						</button>
						<button
							type="button"
							class="btn-qp"
							onclick={() => (aiPrompt = 'E-commerce flash sale checkout dengan Redis inventory lock, Postgres orders DB, dan Stripe payment webhook')}
						>
							🛒 Flash Sale Checkout
						</button>
						<button
							type="button"
							class="btn-qp"
							onclick={() => (aiPrompt = 'RAG AI Assistant dengan pgvector semantic search, Cloudflare Workers, dan DeepSeek LLM gateway')}
						>
							🧠 AI RAG Pipeline
						</button>
					</div>
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (showAiModal = false)}>
						Batal
					</button>
					<button
						type="button"
						class="btn-generate"
						disabled={isGeneratingAi || !aiPrompt.trim()}
						onclick={generateArchitectureWithAi}
					>
						{isGeneratingAi ? '⏳ Merancang Sistem...' : '✨ Generate Blueprint'}
					</button>
				</div>
			</div>
		</div>
	{/if}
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
		position: relative;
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
		gap: 0.45rem;
	}

	.btn-ai-prompt {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.4rem 0.75rem;
		background: #fef3c7;
		border: 1px solid #f59e0b;
		color: #b45309;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-ai-prompt:hover {
		background: #fde68a;
	}

	.btn-top {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.4rem 0.65rem;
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
		padding: 0.45rem 0.85rem;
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
	.color-dot.square {
		border-radius: 3px;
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

	.sticky-text-wrapper {
		font-family: 'Inter', system-ui, sans-serif;
		font-size: 12px;
		line-height: 1.4;
		color: #0f172a;
		white-space: pre-wrap;
		word-break: break-word;
	}

	polyline.erasing:hover,
	rect.erasing:hover,
	ellipse.erasing:hover,
	line.erasing:hover,
	text.erasing:hover,
	.sticky-group.erasing:hover {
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

	.node-spec-tag {
		display: inline-block;
		margin-top: 0.3rem;
		font-size: 0.65rem;
		font-weight: 600;
		background: #f1ede4;
		color: #1e3a5f;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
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

	/* Radar Mini-map Navigator */
	.minimap-box {
		position: absolute;
		bottom: 1.25rem;
		right: 1.25rem;
		width: 140px;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
		z-index: 30;
		cursor: pointer;
		box-shadow: 0 2px 8px rgba(0,0,0,0.04);
	}

	.minimap-header {
		font-size: 0.58rem;
		font-weight: 800;
		letter-spacing: 0.05em;
		background: #f1ede4;
		color: #64748b;
		padding: 0.2rem 0.4rem;
		border-bottom: 1px solid #ded8cc;
		text-align: center;
	}

	.minimap-canvas {
		position: relative;
		width: 140px;
		height: 95px;
		background: #faf8f5;
	}

	.mini-node {
		position: absolute;
		background: #1e3a5f;
		border-radius: 1px;
	}
	.mini-node.type-database {
		background: #b8860b;
	}
	.mini-node.type-compute {
		background: #2d7a4f;
	}

	.mini-camera {
		position: absolute;
		border: 1.5px solid #a63d40;
		background: rgba(166, 61, 64, 0.12);
		pointer-events: none;
	}

	.canvas-hint {
		position: absolute;
		bottom: 1.25rem;
		left: 170px;
		font-size: 0.72rem;
		color: #64748b;
		background: #ffffffcc;
		backdrop-filter: blur(4px);
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		z-index: 30;
	}

	/* Node Inspector Drawer */
	.node-inspector-panel {
		position: absolute;
		top: 96px;
		right: 0;
		bottom: 0;
		width: 320px;
		background: #ffffff;
		border-left: 1px solid #ded8cc;
		z-index: 45;
		display: flex;
		flex-direction: column;
		overflow-y: auto;
		box-shadow: -2px 0 12px rgba(0,0,0,0.03);
	}

	.inspector-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.75rem 1rem;
		border-bottom: 1px solid #ded8cc;
		background: #f8f6f1;
	}

	.insp-type {
		font-size: 0.62rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.05em;
	}

	.title-wrap h3 {
		font-size: 0.95rem;
		font-weight: 700;
		margin: 0;
		color: #1e3a5f;
	}

	.btn-close-insp {
		background: transparent;
		border: none;
		font-size: 1.2rem;
		color: #64748b;
		cursor: pointer;
	}

	.inspector-body {
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.form-group label {
		font-size: 0.75rem;
		font-weight: 600;
		color: #64748b;
	}

	.form-row {
		display: flex;
		gap: 0.6rem;
	}
	.form-row .form-group {
		flex: 1;
	}

	.inp-field {
		font-family: inherit;
		font-size: 0.85rem;
		padding: 0.45rem 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		background: #ffffff;
		color: #0f172a;
	}
	.inp-field:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.form-section-title {
		font-size: 0.72rem;
		font-weight: 800;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		color: #1e3a5f;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.3rem;
		margin-top: 0.5rem;
	}

	.node-chaos-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.chaos-desc strong {
		display: block;
		font-size: 0.82rem;
		color: #0f172a;
	}
	.chaos-desc span {
		font-size: 0.72rem;
		color: #64748b;
	}

	.btn-node-down {
		font-size: 0.8rem;
		font-weight: 700;
		padding: 0.45rem 0.75rem;
		background: #dcfce7;
		color: #2d7a4f;
		border: 1px solid #86efac;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-node-down.down {
		background: #fee2e2;
		color: #a63d40;
		border-color: #fca5a5;
	}

	.inspector-actions {
		display: flex;
		gap: 0.5rem;
		margin-top: 0.8rem;
	}

	.btn-insp-sec {
		flex: 1;
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.45rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		color: #0f172a;
		cursor: pointer;
	}
	.btn-insp-sec:hover {
		background: #f1ede4;
	}

	.btn-insp-danger {
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.45rem 0.75rem;
		background: #fee2e2;
		border: 1px solid #fca5a5;
		color: #a63d40;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-insp-danger:hover {
		background: #fecaca;
	}

	/* Modal Backdrop & Content */
	.modal-backdrop {
		position: fixed;
		top: 0;
		left: 0;
		right: 0;
		bottom: 0;
		background: rgba(15, 23, 42, 0.45);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 100;
		backdrop-filter: blur(2px);
	}

	.modal-content {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		width: 520px;
		max-width: 92vw;
		padding: 1.5rem;
		box-shadow: 0 10px 25px rgba(0,0,0,0.1);
	}

	.ai-badge {
		font-size: 0.72rem;
		font-weight: 800;
		letter-spacing: 0.05em;
		color: #b45309;
		margin-bottom: 0.3rem;
	}

	.modal-header h2 {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem 0;
	}

	.modal-header p {
		font-size: 0.85rem;
		color: #64748b;
		margin: 0;
	}

	.modal-body {
		margin-top: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.ai-prompt-area {
		width: 100%;
		box-sizing: border-box;
		font-family: inherit;
		font-size: 0.9rem;
		padding: 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		resize: vertical;
	}
	.ai-prompt-area:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.quick-prompts {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		align-items: center;
	}

	.quick-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #64748b;
	}

	.btn-qp {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.25rem 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
		color: #1e3a5f;
	}
	.btn-qp:hover {
		background: #f1ede4;
	}

	.modal-footer {
		margin-top: 1.25rem;
		display: flex;
		justify-content: flex-end;
		gap: 0.6rem;
	}

	.btn-cancel {
		font-size: 0.85rem;
		font-weight: 600;
		padding: 0.5rem 1rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
	}

	.btn-generate {
		font-size: 0.85rem;
		font-weight: 700;
		padding: 0.5rem 1.25rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-generate:hover:not(:disabled) {
		background: #152942;
	}
	.btn-generate:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
</style>
