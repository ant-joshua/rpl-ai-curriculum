<script lang="ts">
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { addToast } from '$lib/stores/toast.svelte';

	interface ComponentDef {
		type: string;
		name: string;
		category: 'CLIENT' | 'TRAFFIC' | 'COMPUTE' | 'STORAGE' | 'MESSAGING';
		icon: string;
		maxRps: number;
		baseLatencyMs: number;
		cacheHitRatio?: number;
		description: string;
	}

	const COMPONENT_CATALOG: ComponentDef[] = [
		// CLIENT
		{ type: 'client', name: 'Web / Mobile Client', category: 'CLIENT', icon: '💻', maxRps: 100000, baseLatencyMs: 0, description: 'User traffic origin point' },
		// TRAFFIC & EDGE
		{ type: 'dns', name: 'GeoDNS / Anycast', category: 'TRAFFIC', icon: '🌐', maxRps: 200000, baseLatencyMs: 5, description: 'Routes traffic to closest region' },
		{ type: 'cdn', name: 'Edge CDN (Cloudflare/Fastly)', category: 'TRAFFIC', icon: '⚡', maxRps: 150000, baseLatencyMs: 8, cacheHitRatio: 0.90, description: 'Caches static/GET assets at the edge' },
		{ type: 'load_balancer', name: 'Load Balancer (Nginx/ALB)', category: 'TRAFFIC', icon: '🔀', maxRps: 80000, baseLatencyMs: 2, description: 'Distributes traffic evenly across instances' },
		{ type: 'waf', name: 'WAF & DDoS Shield', category: 'TRAFFIC', icon: '🛡️', maxRps: 100000, baseLatencyMs: 3, description: 'Blocks malicious botnet and L7 attacks' },
		{ type: 'api_gateway', name: 'API Gateway (Envoy/Kong)', category: 'TRAFFIC', icon: '⛩️', maxRps: 60000, baseLatencyMs: 4, description: 'Auth, rate-limiting and route dispatch' },
		// COMPUTE
		{ type: 'app_server', name: 'App Server (Node/Go)', category: 'COMPUTE', icon: '🖥️', maxRps: 5000, baseLatencyMs: 25, description: 'Stateless business logic runner' },
		{ type: 'worker', name: 'Async Background Worker', category: 'COMPUTE', icon: '⚙️', maxRps: 10000, baseLatencyMs: 50, description: 'Consumes jobs from queue asynchronously' },
		// STORAGE & CACHE
		{ type: 'database', name: 'Primary SQL Database (Postgres)', category: 'STORAGE', icon: '🗄️', maxRps: 2000, baseLatencyMs: 40, description: 'ACID transactional storage' },
		{ type: 'read_replica', name: 'SQL Read Replica', category: 'STORAGE', icon: '📑', maxRps: 6000, baseLatencyMs: 20, description: 'Offloads read-heavy queries' },
		{ type: 'redis', name: 'In-Memory Cache (Redis)', category: 'STORAGE', icon: '⚡', maxRps: 60000, baseLatencyMs: 2, cacheHitRatio: 0.85, description: 'Ultra-fast sub-millisecond RAM store' },
		// MESSAGING
		{ type: 'queue', name: 'Message Queue (Kafka/RabbitMQ)', category: 'MESSAGING', icon: '📬', maxRps: 50000, baseLatencyMs: 5, description: 'Decoupled asynchronous event buffer' },
	];

	interface CanvasNode {
		id: string;
		type: string;
		name: string;
		icon: string;
		x: number;
		y: number;
	}

	interface CanvasEdge {
		id: string;
		fromId: string;
		toId: string;
	}

	interface Challenge {
		id: string;
		title: string;
		badge: string;
		flame: string;
		description: string;
		trafficRps: number;
		requirements: {
			surviveTraffic: string;
			p99Latency: string;
			maxLatencyMs: number;
			errorRate: string;
			maxErrorPct: number;
		};
		hints: string[];
		solutionNote: string;
		initialNodes: CanvasNode[];
		initialEdges: CanvasEdge[];
	}

	const CHALLENGES: Challenge[] = [
		{
			id: 'hug-of-death',
			title: 'The Hug of Death',
			badge: 'BEGINNER',
			flame: '🔥',
			description: 'Artikel blog Anda baru saja trending di front page Hacker News! Trafik melonjak 10x lipat (50.000 req/sec) dan terus naik. Alarm on-call berdering: CPU Database PostgreSQL menyentuh 98% dan puluhan user mendapat error 504 Gateway Timeout. Perbaiki sistem sebelum website Anda mati total!',
			trafficRps: 50000,
			requirements: {
				surviveTraffic: 'Mampu menahan 50.000 req/sec tanpa server tumbang',
				p99Latency: 'p99 Latensi harus di bawah 300ms saat beban puncak',
				maxLatencyMs: 300,
				errorRate: 'Tingkat kegagalan (error rate) harus di bawah 1%',
				maxErrorPct: 1.0,
			},
			hints: [
				'Database SQL hanya mampu melayani ~2.000 RPS sebelum CPU overload.',
				'Gunakan CDN di layer depan untuk menyerap 90% trafik halaman statis/bacaan.',
				'Pasang Redis Cache di depan database untuk menyerap query berulang.',
			],
			solutionNote: 'Solusi optimal: Client → CDN (Edge Cache) → Load Balancer → App Server → Redis Cache → Database. Dengan CDN dan Redis, beban yang sampai ke database kurang dari 500 RPS!',
			initialNodes: [
				{ id: 'node_client', type: 'client', name: 'Web Client', icon: '💻', x: 50, y: 150 },
				{ id: 'node_app', type: 'app_server', name: 'App Server', icon: '🖥️', x: 260, y: 150 },
				{ id: 'node_db', type: 'database', name: 'Primary DB', icon: '🗄️', x: 480, y: 150 },
			],
			initialEdges: [
				{ id: 'e1', fromId: 'node_client', toId: 'node_app' },
				{ id: 'e2', fromId: 'node_app', toId: 'node_db' },
			],
		},
		{
			id: 'flash-sale-spike',
			title: 'Black Friday 100K Checkout Burst',
			badge: 'INTERMEDIATE',
			flame: '⚡',
			description: 'Event diskon kilat dimulai pukul 00:00! 100.000 pembeli menekan tombol "Bayar Sekarang" secara serentak. App server tunggal kehabisan thread pool dan transaksi database mengalami row-level lock contention parah (Deadlock).',
			trafficRps: 100000,
			requirements: {
				surviveTraffic: 'Mampu menangani lonjakan 100.000 req/sec checkout',
				p99Latency: 'p99 Latensi checkout di bawah 250ms',
				maxLatencyMs: 250,
				errorRate: 'Zero crash: Error rate di bawah 0.5%',
				maxErrorPct: 0.5,
			},
			hints: [
				'Jangan biarkan trafik burst langsung memukul DB secara sinkron.',
				'Gunakan Load Balancer untuk menyebarkan trafik ke beberapa server aplikasi.',
				'Gunakan Message Queue (Kafka/RabbitMQ) untuk mendowngrade burst checkout menjadi antrian asinkron.',
			],
			solutionNote: 'Solusi optimal: Client → Load Balancer → App Server → Message Queue → Worker → Database.',
			initialNodes: [
				{ id: 'node_client', type: 'client', name: 'Web Client', icon: '💻', x: 50, y: 150 },
				{ id: 'node_app', type: 'app_server', name: 'Single App Server', icon: '🖥️', x: 280, y: 150 },
				{ id: 'node_db', type: 'database', name: 'Primary DB', icon: '🗄️', x: 500, y: 150 },
			],
			initialEdges: [
				{ id: 'e1', fromId: 'node_client', toId: 'node_app' },
				{ id: 'e2', fromId: 'node_app', toId: 'node_db' },
			],
		},
		{
			id: 'ddos-attack',
			title: 'Layer 7 Botnet Flood',
			badge: 'HARD',
			flame: '🛡️',
			description: 'Kompetitor meluncurkan serangan Layer 7 HTTP flood via ratusan ribu IP proxy perumahan. Server aplikasi Anda hang karena menghabiskan CPU melakukan TLS handshake dan parsing JSON payload sampah.',
			trafficRps: 120000,
			requirements: {
				surviveTraffic: 'Absorb 120.000 req/sec botnet tanpa service utama mati',
				p99Latency: 'p99 Latensi user asli tetap di bawah 150ms',
				maxLatencyMs: 150,
				errorRate: 'Error rate request sah di bawah 0.2%',
				maxErrorPct: 0.2,
			},
			hints: [
				'Tangkis serangan di perimeter terluar sebelum mencapai server komputasi.',
				'Pasang WAF & DDoS Shield untuk validasi JA3 fingerprint dan rate limiting L7.',
			],
			solutionNote: 'Solusi optimal: Client → WAF & DDoS Shield → CDN / Load Balancer → App Server → Database.',
			initialNodes: [
				{ id: 'node_client', type: 'client', name: 'Botnet & Clients', icon: '💻', x: 50, y: 150 },
				{ id: 'node_app', type: 'app_server', name: 'App Server', icon: '🖥️', x: 280, y: 150 },
				{ id: 'node_db', type: 'database', name: 'Primary DB', icon: '🗄️', x: 500, y: 150 },
			],
			initialEdges: [
				{ id: 'e1', fromId: 'node_client', toId: 'node_app' },
				{ id: 'e2', fromId: 'node_app', toId: 'node_db' },
			],
		},
	];

	let activeChallengeId = $state<string>('hug-of-death');
	let currentChallenge = $derived(CHALLENGES.find((c) => c.id === activeChallengeId) || CHALLENGES[0]);

	// Canvas State
	let nodes = $state<CanvasNode[]>([]);
	let edges = $state<CanvasEdge[]>([]);
	let selectedNodeId = $state<string | null>(null);
	let connectingFromId = $state<string | null>(null);
	let showHints = $state(false);
	let showSolution = $state(false);

	// Simulation results
	interface SimResult {
		status: 'IDLE' | 'RUNNING' | 'PASS' | 'FAIL';
		handledRps: number;
		p99LatencyMs: number;
		errorRatePct: number;
		dbCpuPct: number;
		failureReasons: string[];
	}

	let simResult = $state<SimResult>({
		status: 'IDLE',
		handledRps: 0,
		p99LatencyMs: 0,
		errorRatePct: 0,
		dbCpuPct: 0,
		failureReasons: [],
	});

	// Dragging nodes state
	let isDragging = $state(false);
	let draggedNodeId = $state<string | null>(null);
	let dragOffset = { x: 0, y: 0 };
	let canvasElem: HTMLDivElement | undefined = $state();

	// Search palette filter
	let searchQuery = $state('');
	let filteredCatalog = $derived(
		searchQuery.trim() === ''
			? COMPONENT_CATALOG
			: COMPONENT_CATALOG.filter(
					(c) =>
						c.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
						c.category.toLowerCase().includes(searchQuery.toLowerCase())
			  )
	);

	// Initialize challenge
	function loadChallenge(ch: Challenge) {
		activeChallengeId = ch.id;
		nodes = JSON.parse(JSON.stringify(ch.initialNodes));
		edges = JSON.parse(JSON.stringify(ch.initialEdges));
		selectedNodeId = null;
		connectingFromId = null;
		showHints = false;
		showSolution = false;
		simResult = {
			status: 'IDLE',
			handledRps: 0,
			p99LatencyMs: 0,
			errorRatePct: 0,
			dbCpuPct: 0,
			failureReasons: [],
		};
	}

	onMount(() => {
		loadChallenge(currentChallenge);
	});

	// Node Management
	function addNode(comp: ComponentDef) {
		const newId = `node_${comp.type}_${Date.now() % 10000}`;
		const newNode: CanvasNode = {
			id: newId,
			type: comp.type,
			name: comp.name.split(' (')[0],
			icon: comp.icon,
			x: 200 + Math.floor(Math.random() * 150),
			y: 60 + Math.floor(Math.random() * 180),
		};
		nodes = [...nodes, newNode];
		selectedNodeId = newId;
		addToast(`Komponen ${newNode.name} ditambahkan ke kanvas`, 'info');
	}

	function deleteSelectedNode() {
		if (!selectedNodeId) return;
		if (selectedNodeId === 'node_client') {
			addToast('Node Client tidak dapat dihapus (titik awal trafik)', 'warning');
			return;
		}
		edges = edges.filter((e) => e.fromId !== selectedNodeId && e.toId !== selectedNodeId);
		nodes = nodes.filter((n) => n.id !== selectedNodeId);
		selectedNodeId = null;
		connectingFromId = null;
	}

	function startConnect(nodeId: string) {
		if (connectingFromId === null) {
			connectingFromId = nodeId;
			addToast('Klik node target untuk membuat koneksi panah', 'info');
		} else if (connectingFromId === nodeId) {
			connectingFromId = null;
		} else {
			// Create edge if not already exists
			const exists = edges.some(
				(e) => (e.fromId === connectingFromId && e.toId === nodeId) || (e.fromId === nodeId && e.toId === connectingFromId)
			);
			if (!exists) {
				edges = [...edges, { id: `e_${Date.now()}`, fromId: connectingFromId, toId: nodeId }];
				addToast('Koneksi berhasil terhubung!', 'success');
			}
			connectingFromId = null;
		}
	}

	function deleteEdge(edgeId: string) {
		edges = edges.filter((e) => e.id !== edgeId);
	}

	// Dragging Handlers
	function handleMouseDown(e: MouseEvent, node: CanvasNode) {
		if (e.button !== 0) return;
		isDragging = true;
		draggedNodeId = node.id;
		selectedNodeId = node.id;
		dragOffset = {
			x: e.clientX - node.x,
			y: e.clientY - node.y,
		};
	}

	function handleMouseMove(e: MouseEvent) {
		if (!isDragging || !draggedNodeId || !canvasElem) return;
		const rect = canvasElem.getBoundingClientRect();
		const newX = Math.max(10, Math.min(rect.width - 150, e.clientX - dragOffset.x));
		const newY = Math.max(10, Math.min(rect.height - 90, e.clientY - dragOffset.y));

		nodes = nodes.map((n) => (n.id === draggedNodeId ? { ...n, x: newX, y: newY } : n));
	}

	function handleMouseUp() {
		isDragging = false;
		draggedNodeId = null;
	}

	// Simulation Engine
	function runSimulation() {
		simResult.status = 'RUNNING';

		setTimeout(() => {
			const reqRps = currentChallenge.trafficRps;
			const failures: string[] = [];

			// Check graph connectivity from client
			const hasCdn = nodes.some((n) => n.type === 'cdn');
			const hasRedis = nodes.some((n) => n.type === 'redis');
			const hasLb = nodes.some((n) => n.type === 'load_balancer');
			const hasWaf = nodes.some((n) => n.type === 'waf');
			const hasQueue = nodes.some((n) => n.type === 'queue');
			const dbNodes = nodes.filter((n) => n.type === 'database');
			const appNodes = nodes.filter((n) => n.type === 'app_server');

			// Calculate edge absorption
			let currentRps = reqRps;
			let latency = 15;
			let errorRate = 0.05;

			if (currentChallenge.id === 'hug-of-death') {
				if (hasCdn) {
					currentRps *= 0.1; // 90% absorbed at edge
					latency += 8;
				} else {
					latency += 120;
				}

				if (hasLb) {
					currentRps = currentRps / (appNodes.length || 1);
					latency += 4;
				}

				if (hasRedis) {
					currentRps *= 0.15; // 85% absorbed by cache
					latency += 2;
				} else {
					latency += 180;
				}

				// Remaining hit DB
				const dbCapacity = (dbNodes.length || 1) * 2000;
				const dbCpu = Math.min(100, Math.round((currentRps / dbCapacity) * 100));

				if (dbCpu > 95) {
					errorRate += (dbCpu - 80) * 0.8;
					latency += 1500;
					failures.push(`Database CPU menyentuh ${dbCpu}%! Terjadi thread pool exhaustion & 504 Gateway Timeouts.`);
				}

				if (!hasCdn && !hasRedis) {
					errorRate = 48.5;
					latency = 2200;
					failures.push('Tidak ada layer caching (CDN/Redis). Seluruh 50.000 req/sec langsung menghantam DB!');
				}

				if (latency > currentChallenge.requirements.maxLatencyMs) {
					failures.push(`Latensi p99 (${Math.round(latency)}ms) melampaui batas maksimum ${currentChallenge.requirements.maxLatencyMs}ms`);
				}

				if (errorRate > currentChallenge.requirements.maxErrorPct) {
					failures.push(`Error rate (${errorRate.toFixed(1)}%) melebihi batas toleransi ${currentChallenge.requirements.maxErrorPct}%`);
				}

				const isPass = failures.length === 0;
				simResult = {
					status: isPass ? 'PASS' : 'FAIL',
					handledRps: reqRps,
					p99LatencyMs: Math.round(latency),
					errorRatePct: Number(errorRate.toFixed(2)),
					dbCpuPct: dbCpu,
					failureReasons: failures,
				};

				if (isPass) {
					addToast('🏆 TANTANGAN SELESAI! Arsitektur Anda berhasil menahan 50.000 RPS!', 'success');
				} else {
					addToast('❌ Simulasi Gagal: Sistem kolaps di bawah beban trafik.', 'error');
				}
			} else if (currentChallenge.id === 'flash-sale-spike') {
				if (hasLb) currentRps /= 2;
				if (hasQueue) {
					currentRps *= 0.05; // decoupled
					latency = 45;
					errorRate = 0.02;
				} else {
					errorRate = 32.0;
					latency = 850;
					failures.push('Beban checkout sinkron memicu database row-level locking deadlock.');
				}

				const dbCpu = hasQueue ? 25 : 99;
				const isPass = failures.length === 0;
				simResult = {
					status: isPass ? 'PASS' : 'FAIL',
					handledRps: reqRps,
					p99LatencyMs: Math.round(latency),
					errorRatePct: errorRate,
					dbCpuPct: dbCpu,
					failureReasons: failures,
				};

				if (isPass) addToast('🏆 FLASH SALE BERHASIL DITAHAN!', 'success');
				else addToast('❌ Checkout Deadlock terdeteksi!', 'error');
			} else {
				// ddos-attack
				if (hasWaf) {
					currentRps *= 0.02; // WAF blocks botnet
					latency = 28;
					errorRate = 0.05;
				} else {
					errorRate = 65.0;
					latency = 1900;
					failures.push('Botnet menembus server aplikasi. TLS handshake memakan seluruh CPU core!');
				}

				const dbCpu = hasWaf ? 15 : 100;
				const isPass = failures.length === 0;
				simResult = {
					status: isPass ? 'PASS' : 'FAIL',
					handledRps: reqRps,
					p99LatencyMs: Math.round(latency),
					errorRatePct: errorRate,
					dbCpuPct: dbCpu,
					failureReasons: failures,
				};

				if (isPass) addToast('🏆 BOTNET BERHASIL DITANGKIS OLEH WAF!', 'success');
				else addToast('❌ Server tumbang akibat serangan L7!', 'error');
			}
		}, 800);
	}
</script>

<svelte:head>
	<title>Interactive System Design Challenge | Paperdraw Lab</title>
</svelte:head>

<div class="challenge-container" onmousemove={handleMouseMove} onmouseup={handleMouseUp} role="region" aria-label="Architecture Challenge Canvas">
	<!-- Left Challenge Brief Column -->
	<aside class="brief-column">
		<!-- Challenge Switcher / Header -->
		<div class="brief-header">
			<div class="challenge-badge-row">
				<span class="flame-icon">{currentChallenge.flame}</span>
				<span class="diff-badge mono">{currentChallenge.badge}</span>
			</div>
			<h1 class="challenge-title">{currentChallenge.title}</h1>
		</div>

		<!-- Challenge Select Dropdown -->
		<div class="challenge-selector-wrap">
			<label for="ch-select" class="selector-lbl">PILIH SKENARIO TANTANGAN:</label>
			<select
				id="ch-select"
				class="selector-input"
				value={activeChallengeId}
				onchange={(e) => {
					const found = CHALLENGES.find((c) => c.id === (e.target as HTMLSelectElement).value);
					if (found) loadChallenge(found);
				}}
			>
				{#each CHALLENGES as ch}
					<option value={ch.id}>{ch.flame} {ch.title} ({ch.badge})</option>
				{/each}
			</select>
		</div>

		<!-- Description -->
		<div class="brief-description">
			<p>{currentChallenge.description}</p>
		</div>

		<!-- Requirements Cards -->
		<div class="requirements-section">
			<div class="req-heading mono">REQUIREMENTS</div>

			<div class="req-card">
				<strong class="req-title">Survive {currentChallenge.trafficRps.toLocaleString()} req/sec</strong>
				<p class="req-desc">{currentChallenge.requirements.surviveTraffic}</p>
			</div>

			<div class="req-card">
				<strong class="req-title">p99 latency &lt; {currentChallenge.requirements.maxLatencyMs}ms</strong>
				<p class="req-desc">{currentChallenge.requirements.p99Latency}</p>
			</div>

			<div class="req-card">
				<strong class="req-title">Error rate &lt; {currentChallenge.requirements.maxErrorPct}%</strong>
				<p class="req-desc">{currentChallenge.requirements.errorRate}</p>
			</div>
		</div>

		<!-- Hints Collapsible -->
		<div class="hints-box">
			<button type="button" class="btn-hints-toggle" onclick={() => (showHints = !showHints)}>
				{showHints ? '▾ Sembunyikan Hints' : '▸ Petunjuk Arsitektur (Hints)'}
			</button>
			{#if showHints}
				<ul class="hints-list">
					{#each currentChallenge.hints as hint}
						<li>{hint}</li>
					{/each}
				</ul>
			{/if}
		</div>

		<!-- Solution Note Toggle -->
		<div class="solution-box">
			<button type="button" class="btn-sol-toggle" onclick={() => (showSolution = !showSolution)}>
				{showSolution ? '▾ Tutup Referensi Solusi' : '💡 Intip Panduan Solusi'}
			</button>
			{#if showSolution}
				<div class="solution-text">
					<p>{currentChallenge.solutionNote}</p>
				</div>
			{/if}
		</div>
	</aside>

	<!-- Center Canvas & Workspace -->
	<main class="canvas-workspace">
		<!-- Canvas Toolbar -->
		<div class="canvas-header-bar">
			<div class="bar-left">
				<span class="active-badge mono">CANVAS DESAIN TOPOlOGI SISTEM</span>
				{#if selectedNodeId}
					<span class="selection-info mono">Dipilih: {selectedNodeId}</span>
				{/if}
			</div>

			<div class="bar-right">
				{#if selectedNodeId}
					<button
						type="button"
						class="btn-bar-action"
						class:btn-connecting={connectingFromId === selectedNodeId}
						onclick={() => startConnect(selectedNodeId!)}
					>
						{connectingFromId === selectedNodeId ? 'Batal Hubungkan' : '🔗 Hubungkan Panah'}
					</button>
					<button type="button" class="btn-bar-danger" onclick={deleteSelectedNode}>
						🗑️ Hapus Node
					</button>
				{/if}
				<button type="button" class="btn-bar-secondary" onclick={() => loadChallenge(currentChallenge)}>
					🔄 Reset Topologi
				</button>
			</div>
		</div>

		<!-- Interactive Canvas Area -->
		<div
			class="canvas-board"
			bind:this={canvasElem}
			onclick={(e) => {
				if (e.target === canvasElem) {
					selectedNodeId = null;
					connectingFromId = null;
				}
			}}
			role="presentation"
		>
			<!-- SVG Connectors Layer -->
			<svg class="canvas-svg-layer">
				<defs>
					<marker id="arrowhead" markerWidth="10" markerHeight="7" refX="9" refY="3.5" orient="auto">
						<polygon points="0 0, 10 3.5, 0 7" fill="#1e3a5f" />
					</marker>
				</defs>

				{#each edges as edge}
					{@const fromNode = nodes.find((n) => n.id === edge.fromId)}
					{@const toNode = nodes.find((n) => n.id === edge.toId)}
					{#if fromNode && toNode}
						{@const x1 = fromNode.x + 65}
						{@const y1 = fromNode.y + 35}
						{@const x2 = toNode.x + 65}
						{@const y2 = toNode.y + 35}
						<g class="edge-group">
							<line
								{x1}
								{y1}
								{x2}
								{y2}
								stroke="#1e3a5f"
								stroke-width="3"
								marker-end="url(#arrowhead)"
							/>
							<!-- Clickable delete hitzone on mid-point -->
							<circle
								cx={(x1 + x2) / 2}
								cy={(y1 + y2) / 2}
								r="8"
								fill="#ffffff"
								stroke="#dc2626"
								stroke-width="2"
								class="edge-del-dot"
								onclick={() => deleteEdge(edge.id)}
								role="button"
								tabindex="0"
							/>
						</g>
					{/if}
				{/each}
			</svg>

			<!-- Canvas Nodes -->
			{#each nodes as node}
				<div
					class="canvas-node"
					class:node-selected={selectedNodeId === node.id}
					class:node-connecting={connectingFromId === node.id}
					style="left: {node.x}px; top: {node.y}px;"
					onmousedown={(e) => handleMouseDown(e, node)}
					role="button"
					tabindex="0"
				>
					<div class="node-icon">{node.icon}</div>
					<div class="node-label">{node.name}</div>
				</div>
			{/each}
		</div>

		<!-- Simulation Control & Metric Results Footer -->
		<div class="canvas-footer-bar">
			<div class="footer-left">
				<button
					type="button"
					class="btn-simulate-play"
					disabled={simResult.status === 'RUNNING'}
					onclick={runSimulation}
				>
					{simResult.status === 'RUNNING' ? '⏳ MENJALANKAN SIMULASI...' : '▶ RUN THE SIMULATION'}
				</button>
				<span class="sim-caption">Uji arsitektur melawan lonjakan {currentChallenge.trafficRps.toLocaleString()} req/sec</span>
			</div>

			<!-- Live Simulation Result Cards -->
			{#if simResult.status !== 'IDLE'}
				<div class="metric-ribbon" class:ribbon-pass={simResult.status === 'PASS'} class:ribbon-fail={simResult.status === 'FAIL'}>
					<div class="metric-cell">
						<span class="m-lbl">STATUS:</span>
						<strong class="m-val mono {simResult.status === 'PASS' ? 'text-green' : 'text-red'}">
							{simResult.status === 'PASS' ? '✓ SYSTEM SURVIVED' : '✕ COLLAPSED'}
						</strong>
					</div>

					<div class="metric-cell">
						<span class="m-lbl">p99 LATENCY:</span>
						<strong class="m-val mono">{simResult.p99LatencyMs} ms</strong>
					</div>

					<div class="metric-cell">
						<span class="m-lbl">ERROR RATE:</span>
						<strong class="m-val mono">{simResult.errorRatePct}%</strong>
					</div>

					<div class="metric-cell">
						<span class="m-lbl">DB CPU LOAD:</span>
						<strong class="m-val mono">{simResult.dbCpuPct}%</strong>
					</div>
				</div>
			{/if}
		</div>

		<!-- Failure reasons alert if any -->
		{#if simResult.status === 'FAIL' && simResult.failureReasons.length > 0}
			<div class="failure-alert-box">
				<div class="alert-title">🚨 ANALISIS PENYEBAB KEGAGALAN SISTEM:</div>
				<ul class="alert-list">
					{#each simResult.failureReasons as reason}
						<li>{reason}</li>
					{/each}
				</ul>
			</div>
		{/if}
	</main>

	<!-- Right Component Palette Sidebar -->
	<aside class="palette-column">
		<div class="palette-header">
			<h2 class="palette-title">Component Palette</h2>
			<div class="search-input-wrap">
				<input
					type="text"
					placeholder="Search components..."
					class="search-input"
					bind:value={searchQuery}
				/>
			</div>
		</div>

		<!-- Component Groups -->
		<div class="component-list-scroll">
			{#each ['CLIENT', 'TRAFFIC', 'COMPUTE', 'STORAGE', 'MESSAGING'] as cat}
				{@const items = filteredCatalog.filter((c) => c.category === cat)}
				{#if items.length > 0}
					<div class="category-block">
						<div class="cat-label mono">{cat}</div>
						<div class="cat-items">
							{#each items as item}
								<button
									type="button"
									class="btn-palette-item"
									onclick={() => addNode(item)}
									title={item.description}
								>
									<span class="p-icon">{item.icon}</span>
									<span class="p-name">{item.name}</span>
								</button>
							{/each}
						</div>
					</div>
				{/if}
			{/each}
		</div>
	</aside>
</div>

<style>
	.challenge-container {
		display: grid;
		grid-template-columns: 360px 1fr 280px;
		height: calc(100vh - 64px);
		min-height: 700px;
		background: #f8f6f1;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
		user-select: none;
	}

	@media (max-width: 1200px) {
		.challenge-container {
			grid-template-columns: 300px 1fr 240px;
		}
	}

	/* Brief Column */
	.brief-column {
		background: #ffffff;
		border-right: 1px solid #ded8cc;
		padding: 1.5rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.challenge-badge-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}

	.flame-icon { font-size: 1.25rem; }

	.diff-badge {
		font-size: 0.65rem;
		font-weight: 800;
		color: #166534;
		background: #dcfce7;
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
	}

	.challenge-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.selector-lbl {
		font-size: 0.65rem;
		font-weight: 800;
		color: #718096;
		display: block;
		margin-bottom: 0.3rem;
	}

	.selector-input {
		width: 100%;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem;
		font-size: 0.8rem;
		background: #f8f6f1;
		color: #1e3a5f;
		font-weight: 600;
	}

	.brief-description p {
		font-size: 0.82rem;
		line-height: 1.5;
		color: #4a5568;
		margin: 0;
	}

	.req-heading {
		font-size: 0.65rem;
		font-weight: 800;
		color: #718096;
		letter-spacing: 1px;
		margin-bottom: 0.5rem;
	}

	.requirements-section {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.req-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 4px;
		padding: 0.65rem 0.85rem;
	}

	.req-title {
		font-size: 0.82rem;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.15rem;
	}

	.req-desc {
		font-size: 0.72rem;
		color: #718096;
		margin: 0;
	}

	.btn-hints-toggle, .btn-sol-toggle {
		background: none;
		border: none;
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
		padding: 0;
		text-align: left;
	}

	.hints-list {
		margin: 0.5rem 0 0;
		padding-left: 1.2rem;
		font-size: 0.75rem;
		color: #4a5568;
		line-height: 1.4;
	}

	.solution-text {
		background: #f8f6f1;
		border: 1px dashed #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		margin-top: 0.5rem;
		font-size: 0.75rem;
		color: #1e3a5f;
		line-height: 1.4;
	}

	/* Canvas Workspace */
	.canvas-workspace {
		display: flex;
		flex-direction: column;
		background: #ffffff;
		position: relative;
	}

	.canvas-header-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.65rem 1rem;
		border-bottom: 1px solid #ded8cc;
		background: #ffffff;
	}

	.active-badge { font-size: 0.68rem; font-weight: 800; color: #718096; }
	.selection-info { font-size: 0.68rem; font-weight: 700; color: #1e3a5f; margin-left: 0.75rem; }

	.bar-right {
		display: flex;
		gap: 0.5rem;
	}

	.btn-bar-action {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.72rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-connecting {
		background: #b8860b !important;
	}

	.btn-bar-danger {
		background: #fee2e2;
		color: #991b1b;
		border: 1px solid #fecaca;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.72rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-bar-secondary {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.72rem;
		font-weight: 600;
		cursor: pointer;
	}

	/* Canvas Board */
	.canvas-board {
		flex-grow: 1;
		position: relative;
		background-color: #faf9f6;
		background-image: radial-gradient(#ded8cc 1.2px, transparent 1.2px);
		background-size: 20px 20px;
		overflow: hidden;
		cursor: crosshair;
	}

	.canvas-svg-layer {
		position: absolute;
		top: 0;
		left: 0;
		width: 100%;
		height: 100%;
		pointer-events: none;
	}

	.canvas-svg-layer line {
		pointer-events: stroke;
	}

	.edge-del-dot {
		pointer-events: all;
		cursor: pointer;
	}

	.canvas-node {
		position: absolute;
		width: 130px;
		height: 70px;
		background: #ffffff;
		border: 2px solid #cbd5e1;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		cursor: grab;
		box-shadow: 0 2px 5px rgba(0, 0, 0, 0.04);
		transition: border-color 0.1s;
		z-index: 2;
	}

	.canvas-node:active { cursor: grabbing; }

	.node-selected {
		border-color: #1e3a5f;
		background: #f8f6f1;
		box-shadow: 0 0 0 3px rgba(30, 58, 95, 0.2);
	}

	.node-connecting {
		border-color: #b8860b;
		animation: pulse 1s infinite alternate;
	}

	@keyframes pulse {
		from { box-shadow: 0 0 0 2px rgba(184, 134, 11, 0.2); }
		to { box-shadow: 0 0 0 5px rgba(184, 134, 11, 0.4); }
	}

	.node-icon { font-size: 1.35rem; margin-bottom: 0.15rem; }
	.node-label { font-size: 0.72rem; font-weight: 700; color: #1e3a5f; text-align: center; }

	/* Footer Bar */
	.canvas-footer-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.75rem 1.25rem;
		border-top: 1px solid #ded8cc;
		background: #ffffff;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.footer-left {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.btn-simulate-play {
		background: #166534;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.85rem;
		font-weight: 800;
		cursor: pointer;
		letter-spacing: 0.5px;
	}

	.btn-simulate-play:disabled {
		background: #94a3b8;
		cursor: not-allowed;
	}

	.sim-caption {
		font-size: 0.75rem;
		color: #718096;
	}

	.metric-ribbon {
		display: flex;
		gap: 1.5rem;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
	}

	.ribbon-pass {
		background: #f0fdf4;
		border-color: #86efac;
	}

	.ribbon-fail {
		background: #fef2f2;
		border-color: #fecaca;
	}

	.metric-cell {
		display: flex;
		flex-direction: column;
		gap: 0.1rem;
	}

	.m-lbl { font-size: 0.6rem; font-weight: 800; color: #718096; }
	.m-val { font-size: 0.85rem; color: #1e3a5f; }
	.text-green { color: #166534 !important; }
	.text-red { color: #991b1b !important; }

	.failure-alert-box {
		background: #fff1f2;
		border-top: 2px solid #e11d48;
		padding: 0.85rem 1.25rem;
	}

	.alert-title {
		font-size: 0.75rem;
		font-weight: 800;
		color: #9f1239;
		margin-bottom: 0.35rem;
	}

	.alert-list {
		margin: 0;
		padding-left: 1.2rem;
		font-size: 0.75rem;
		color: #881337;
		line-height: 1.4;
	}

	/* Palette Column */
	.palette-column {
		background: #ffffff;
		border-left: 1px solid #ded8cc;
		padding: 1.25rem 1rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.palette-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.search-input {
		width: 100%;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.65rem;
		font-size: 0.75rem;
		background: #f8f6f1;
	}

	.cat-label {
		font-size: 0.62rem;
		font-weight: 800;
		color: #718096;
		margin-bottom: 0.4rem;
	}

	.cat-items {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		margin-bottom: 1rem;
	}

	.btn-palette-item {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.65rem;
		cursor: pointer;
		text-align: left;
		transition: all 0.1s ease;
	}

	.btn-palette-item:hover {
		border-color: #1e3a5f;
		background: #f8f6f1;
	}

	.p-icon { font-size: 1.1rem; }
	.p-name { font-size: 0.75rem; font-weight: 600; color: #1e3a5f; }

	.mono { font-family: monospace; }
</style>
