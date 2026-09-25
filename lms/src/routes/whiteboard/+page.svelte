<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';
	import JSZip from 'jszip';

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

	interface SecurityFinding {
		id: string;
		title: string;
		severity: 'CRITICAL' | 'WARNING' | 'PASS';
		description: string;
		remediation: string;
		autoFixable?: boolean;
	}

	interface CollabPeer {
		id: string;
		name: string;
		color: string;
		x: number;
		y: number;
		lastSeen: number;
	}

	interface IncidentDrill {
		id: string;
		title: string;
		brief: string;
		symptoms: string[];
		hint: string;
		rewardXp: number;
		checkResolved: (nodes: ArchNode[], edges: ArchEdge[]) => boolean;
	}

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// Active Canvas View Mode
	let activeEngineMode = $state<'simulator' | 'challenge' | 'whiteboard'>('simulator');

	// Types for Paperdraw Challenge Mode
	interface PaperdrawChallenge {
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
		initialNodes: ArchNode[];
		initialEdges: ArchEdge[];
		validate: (nodes: ArchNode[], edges: ArchEdge[]) => {
			pass: boolean;
			handledRps: number;
			p99LatencyMs: number;
			errorRatePct: number;
			dbCpuPct: number;
			failureReasons: string[];
		};
	}

	const PAPERDRAW_CHALLENGES: PaperdrawChallenge[] = [
		{
			id: 'hug-of-death',
			title: 'The Hug of Death',
			badge: 'BEGINNER',
			flame: '🔥',
			description: 'Artikel blog Anda baru saja viral di front page Hacker News! Trafik melonjak 10x lipat (50.000 req/sec) dan terus naik. Alarm on-call berdering: CPU Database PostgreSQL menyentuh 98% dan puluhan user mendapat error 504 Gateway Timeout. Perbaiki sistem sebelum website Anda mati total!',
			trafficRps: 50000,
			requirements: {
				surviveTraffic: 'Mampu menangani 50.000 req/sec tanpa server tumbang',
				p99Latency: 'Response time (p99 latency) harus di bawah 300ms',
				maxLatencyMs: 300,
				errorRate: 'Tingkat kegagalan request harus di bawah 1%',
				maxErrorPct: 1.0,
			},
			hints: [
				'Database SQL hanya mampu melayani ~2.000 RPS sebelum CPU overload.',
				'Pasang In-Memory Cache (Redis/KV) di samping DB untuk menyerap query berulang.',
				'Pasang Edge CDN di depan Ingress untuk menyerap 90% trafik halaman bacaan statis.',
			],
			solutionNote: 'Solusi optimal: Tambahkan node In-Memory Cache (Redis/KV) atau Edge CDN. Dengan cache, beban yang sampai ke DB berkurang 85-90% sehingga CPU DB turun ke <40% dan latensi turun ke <50ms!',
			initialNodes: [
				{ id: 'gw-1', label: 'Web / Mobile Client', type: 'gateway', provider: 'Client Traffic', x: 80, y: 200, width: 200, height: 80 },
				{ id: 'app-1', label: 'App Server (Node/Go)', type: 'compute', provider: 'App Runtime', x: 380, y: 200, width: 200, height: 80 },
				{ id: 'db-1', label: 'Primary SQL Database', type: 'database', provider: 'PostgreSQL', x: 680, y: 200, width: 200, height: 80 },
			],
			initialEdges: [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTPS', latencyMs: 25 },
				{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'SQL TCP', latencyMs: 35 },
			],
			validate: (n, e) => {
				const hasCache = n.some((item) => /cache|redis|kv|memcache/i.test(item.label) || /redis|kv/i.test(item.provider));
				const hasCdn = n.some((item) => /cdn|cloudflare|fastly|edge/i.test(item.label) || /cloudflare|fastly/i.test(item.provider));
				const failures: string[] = [];

				let rps = 50000;
				let latency = 25;
				let errorRate = 0.05;

				if (hasCdn) {
					rps *= 0.1;
					latency += 8;
				} else {
					latency += 120;
				}

				if (hasCache) {
					rps *= 0.15;
					latency += 2;
				} else {
					latency += 180;
				}

				const dbCapacity = 2000;
				const dbCpu = Math.min(100, Math.round((rps / dbCapacity) * 100));

				if (dbCpu > 95) {
					errorRate += (dbCpu - 80) * 0.8;
					latency += 1500;
					failures.push(`Database CPU menyentuh ${dbCpu}%! Terjadi connection pool exhaustion & 504 Gateway Timeouts.`);
				}

				if (!hasCdn && !hasCache) {
					errorRate = 48.5;
					latency = 2200;
					failures.push('Tidak ada layer caching (CDN/Redis). Seluruh 50.000 req/sec langsung menghantam DB!');
				}

				if (latency > 300) {
					failures.push(`Latensi p99 (${Math.round(latency)}ms) melampaui batas maksimum 300ms`);
				}

				if (errorRate > 1.0) {
					failures.push(`Error rate (${errorRate.toFixed(1)}%) melebihi batas toleransi 1.0%`);
				}

				return {
					pass: failures.length === 0,
					handledRps: 50000,
					p99LatencyMs: Math.round(latency),
					errorRatePct: Number(errorRate.toFixed(2)),
					dbCpuPct: dbCpu,
					failureReasons: failures,
				};
			},
		},
		{
			id: 'flash-sale',
			title: 'Black Friday 100K Checkout Burst',
			badge: 'INTERMEDIATE',
			flame: '⚡',
			description: 'Event diskon kilat dimulai pukul 00:00! 100.000 pembeli menekan tombol "Bayar Sekarang" secara serentak. Transaksi database mengalami row-level lock contention parah (Deadlock).',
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
				'Gunakan Message Queue (Kafka/Queues) untuk mengubah transaksi burst menjadi antrian asinkron.',
			],
			solutionNote: 'Solusi optimal: Pasang Message Queue / PubSub di antara compute dan database untuk menyerap burst asinkron.',
			initialNodes: [
				{ id: 'gw-1', label: 'Load Balancer / Ingress', type: 'gateway', provider: 'ALB / Nginx', x: 80, y: 200, width: 200, height: 80 },
				{ id: 'app-1', label: 'Checkout App Service', type: 'compute', provider: 'Node.js', x: 380, y: 200, width: 200, height: 80 },
				{ id: 'db-1', label: 'Primary SQL Database', type: 'database', provider: 'PostgreSQL', x: 680, y: 200, width: 200, height: 80 },
			],
			initialEdges: [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTPS', latencyMs: 20 },
				{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'SQL TCP', latencyMs: 40 },
			],
			validate: (n, e) => {
				const hasQueue = n.some((item) => item.type === 'queue' || /queue|kafka|pubsub|rabbitmq/i.test(item.label));
				const failures: string[] = [];
				let latency = 45;
				let errorRate = 0.02;

				if (!hasQueue) {
					errorRate = 32.0;
					latency = 850;
					failures.push('Beban checkout sinkron tanpa queue memicu database row lock contention & connection pool exhaustion.');
				}

				return {
					pass: failures.length === 0,
					handledRps: 100000,
					p99LatencyMs: latency,
					errorRatePct: errorRate,
					dbCpuPct: hasQueue ? 28 : 99,
					failureReasons: failures,
				};
			},
		},
		{
			id: 'botnet-flood',
			title: 'Layer 7 Botnet Flood',
			badge: 'HARD',
			flame: '🛡️',
			description: 'Kompetitor meluncurkan serangan Layer 7 HTTP flood via ratusan ribu IP proxy perumahan. Server aplikasi Anda hang karena menghabiskan CPU melakukan TLS handshake dan parsing payload sampah.',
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
				'Pasang WAF & DDoS Shield di depan Gateway untuk validasi JA3 fingerprint dan rate limiting.',
			],
			solutionNote: 'Solusi optimal: Pasang node Security (WAF & DDoS Shield) di perimeter luar.',
			initialNodes: [
				{ id: 'gw-1', label: 'Public Ingress', type: 'gateway', provider: 'Ingress LB', x: 80, y: 200, width: 200, height: 80 },
				{ id: 'app-1', label: 'App Servers', type: 'compute', provider: 'App Runtime', x: 380, y: 200, width: 200, height: 80 },
				{ id: 'db-1', label: 'Primary DB', type: 'database', provider: 'PostgreSQL', x: 680, y: 200, width: 200, height: 80 },
			],
			initialEdges: [
				{ id: 'e1', from: 'gw-1', to: 'app-1', protocol: 'HTTPS', latencyMs: 20 },
				{ id: 'e2', from: 'app-1', to: 'db-1', protocol: 'SQL TCP', latencyMs: 35 },
			],
			validate: (n, e) => {
				const hasWaf = n.some((item) => item.type === 'security' || /waf|shield|ddos|guard/i.test(item.label));
				const failures: string[] = [];
				let latency = 28;
				let errorRate = 0.05;

				if (!hasWaf) {
					errorRate = 65.0;
					latency = 1900;
					failures.push('Botnet menembus server aplikasi. TLS handshake dan payload parsing memakan seluruh CPU core!');
				}

				return {
					pass: failures.length === 0,
					handledRps: 120000,
					p99LatencyMs: latency,
					errorRatePct: errorRate,
					dbCpuPct: hasWaf ? 15 : 100,
					failureReasons: failures,
				};
			},
		},
	];

	let activeChallengeId = $state<string>('hug-of-death');
	let currentChallenge = $derived(
		PAPERDRAW_CHALLENGES.find((c) => c.id === activeChallengeId) || PAPERDRAW_CHALLENGES[0]
	);
	let showChallengeHints = $state(false);
	let showChallengeSolution = $state(false);
	let challengeSimResult = $state<{
		status: 'IDLE' | 'RUNNING' | 'PASS' | 'FAIL';
		handledRps: number;
		p99LatencyMs: number;
		errorRatePct: number;
		dbCpuPct: number;
		failureReasons: string[];
	}>({
		status: 'IDLE',
		handledRps: 0,
		p99LatencyMs: 0,
		errorRatePct: 0,
		dbCpuPct: 0,
		failureReasons: [],
	});

	function loadChallengeScenario(challenge: PaperdrawChallenge) {
		activeChallengeId = challenge.id;
		nodes = JSON.parse(JSON.stringify(challenge.initialNodes));
		edges = JSON.parse(JSON.stringify(challenge.initialEdges));
		showChallengeHints = false;
		showChallengeSolution = false;
		challengeSimResult = {
			status: 'IDLE',
			handledRps: 0,
			p99LatencyMs: 0,
			errorRatePct: 0,
			dbCpuPct: 0,
			failureReasons: [],
		};
		panX = 80;
		panY = 60;
		zoom = 1;
		toast.info(`Tantangan "${challenge.title}" aktif. Perbaiki arsitektur dan jalankan simulasi.`);
	}

	function runChallengeSimulation() {
		challengeSimResult.status = 'RUNNING';
		setTimeout(() => {
			const res = currentChallenge.validate(nodes, edges);
			challengeSimResult = {
				status: res.pass ? 'PASS' : 'FAIL',
				handledRps: res.handledRps,
				p99LatencyMs: res.p99LatencyMs,
				errorRatePct: res.errorRatePct,
				dbCpuPct: res.dbCpuPct,
				failureReasons: res.failureReasons,
			};
			if (res.pass) {
				toast.success(`🏆 TANTANGAN SELESAI! Arsitektur Anda berhasil menahan ${currentChallenge.trafficRps.toLocaleString()} RPS! (+150 XP)`);
			} else {
				toast.error('❌ Simulasi Gagal: Sistem kolaps di bawah beban.');
			}
		}, 600);
	}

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
	let stickyColor = $state('#fef08a');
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

	// Modals State
	let showAiModal = $state(false);
	let aiPrompt = $state('');
	let isGeneratingAi = $state(false);
	let showSecurityModal = $state(false);
	let showExportCodeModal = $state(false);
	let exportCodeTab = $state<'docker' | 'pulumi' | 'terraform' | 'mermaid'>('docker');
	let showCostModal = $state(false);
	let showDrillsModal = $state(false);
	let showDefenseModal = $state(false);

	// SRE Incident Drills State
	const INCIDENT_DRILLS: IncidentDrill[] = [
		{
			id: 'black-friday',
			title: 'Black Friday Cache Stampede',
			brief: 'Lonjakan traffic 100.000 RPS. Redis cache cold reboot, D1/Postgres connection pool exhausted (Error 503 Outage).',
			symptoms: ['Database p99 latency >900ms', 'Connection Pool 100% Saturation', 'HTTP 503 Outage'],
			hint: 'Tambahkan node In-Memory Cache (Redis/KV) atau Queue buffer untuk menyerap lonjakan request.',
			rewardXp: 100,
			checkResolved: (n, e) => n.some((item) => /cache|redis|kv/i.test(item.label) || item.type === 'queue'),
		},
		{
			id: 'pool-exhaustion',
			title: 'Postgres Connection Pool Exhaustion',
			brief: 'Worker API membuka koneksi DB langsung per invocation tanpa connection pooler. Batas 100 koneksi terlampaui.',
			symptoms: ['FATAL: remaining connection slots reserved', 'Worker API hanging indefinitely'],
			hint: 'Pasang node connection pooler (PgBouncer/Hyperdrive) atau pasang WAF/Rate Limiter di depan ingress.',
			rewardXp: 80,
			checkResolved: (n, e) => n.some((item) => /pool|bouncer|hyperdrive|waf|shield/i.test(item.label) || item.type === 'security'),
		},
		{
			id: 'kafka-consumer-lag',
			title: 'Queue Backpressure & Consumer OOM',
			brief: 'Event queue menumpuk 50.000 unhandled messages. Single worker kehabisan memory RAM.',
			symptoms: ['Consumer Lag: 52,140 messages', 'Worker Out-Of-Memory termination'],
			hint: 'Tambahkan secondary compute worker untuk scale out consumer group secara paralel.',
			rewardXp: 90,
			checkResolved: (n, e) => n.filter((item) => item.type === 'compute').length >= 2,
		},
	];
	let activeDrill = $state<IncidentDrill | null>(null);

	// AI Defense Exam State
	let defenseStep = $state<'intro' | 'questions' | 'evaluating' | 'result'>('intro');
	let defenseQuestions = $state<any[]>([]);
	let defenseAnswers = $state<string[]>(['', '', '']);
	let defenseEvaluation = $state<any>(null);
	let isDefenseLoading = $state(false);

	// Export / Import File Reference
	let fileInputRef: HTMLInputElement | undefined = $state();

	// Multiplayer Collab State (BroadcastChannel)
	let myPeerId = $state(`p-${Math.random().toString(36).slice(2, 6)}`);
	let myPeerName = $state(`Builder-${Math.floor(Math.random() * 899 + 100)}`);
	const peerColors = ['#1e3a5f', '#2d7a4f', '#b8860b', '#a63d40', '#8b5cf6', '#0ea5e9'];
	let myPeerColor = $state(peerColors[Math.floor(Math.random() * peerColors.length)]);
	let collabPeers = $state<Record<string, CollabPeer>>({});
	let collabChannel: BroadcastChannel | null = null;

	// Animation tick for traffic packets & window resize tracking
	onMount(() => {
		windowWidth = window.innerWidth;
		windowHeight = window.innerHeight;
		const handleResize = () => {
			windowWidth = window.innerWidth;
			windowHeight = window.innerHeight;
		};
		window.addEventListener('resize', handleResize);

		// BroadcastChannel Setup for Multiplayer Cursors
		try {
			if (typeof BroadcastChannel !== 'undefined') {
				collabChannel = new BroadcastChannel('nextwork_canvas_collab');
				collabChannel.onmessage = (event) => {
					const msg = event.data;
					if (msg.type === 'cursor' && msg.id !== myPeerId) {
						collabPeers[msg.id] = {
							id: msg.id,
							name: msg.name,
							color: msg.color,
							x: msg.x,
							y: msg.y,
							lastSeen: Date.now(),
						};
					}
				};
			}
		} catch (e) {
			// ignore
		}

		// Check shareable URL parameter ?arch=
		try {
			const searchParams = new URLSearchParams(window.location.search);
			const modeParam = searchParams.get('mode');
			const challengeParam = searchParams.get('challenge') || searchParams.get('id');

			if (modeParam === 'challenge' || challengeParam) {
				activeEngineMode = 'challenge';
				const targetCh = PAPERDRAW_CHALLENGES.find((c) => c.id === challengeParam) || PAPERDRAW_CHALLENGES[0];
				loadChallengeScenario(targetCh);
			} else {
				const archParam = searchParams.get('arch');
				if (archParam) {
					const decodedJson = decodeURIComponent(atob(archParam));
					const parsed = JSON.parse(decodedJson);
					if (Array.isArray(parsed.nodes) && Array.isArray(parsed.edges)) {
						nodes = parsed.nodes;
						edges = parsed.edges;
						toast.success('✨ Arsitektur dari URL bersama berhasil dimuat!');
					}
				} else {
					// Load from localStorage if available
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
				}
			}
		} catch (e) {
			// ignore
		}

		// Prune inactive peers
		const peerPruneTimer = setInterval(() => {
			const now = Date.now();
			Object.keys(collabPeers).forEach((id) => {
				if (now - collabPeers[id].lastSeen > 6000) {
					delete collabPeers[id];
				}
			});
		}, 2500);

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
				showSecurityModal = false;
				showExportCodeModal = false;
				showCostModal = false;
				showDrillsModal = false;
				showDefenseModal = false;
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
			if (collabChannel) collabChannel.close();
			clearInterval(peerPruneTimer);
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

	// Live Cloud Cost & Carbon Footprint Estimator
	let cloudCostEstimate = $derived.by(() => {
		let awsCompute = 0;
		let awsDb = 0;
		let awsCache = 0;
		let awsQueue = 0;
		let awsStorage = 0;
		let cfCompute = 5.0; // Base Workers Paid
		let cfDb = 0;
		let cfCache = 0;
		let cfQueue = 0;
		let cfStorage = 0;

		nodes.forEach((n) => {
			if (n.type === 'compute') {
				awsCompute += 38.0; // ECS Fargate
				cfCompute += 1.5;
			} else if (n.type === 'database') {
				if (/cache|redis|kv/i.test(n.label)) {
					awsCache += 48.0; // ElastiCache
					cfCache += 0.5;
				} else {
					awsDb += 115.0; // RDS Multi-AZ Postgres
					cfDb += 5.0;
				}
			} else if (n.type === 'queue') {
				awsQueue += 24.0; // SQS / MSK
				cfQueue += 0.4;
			} else if (n.type === 'storage') {
				awsStorage += 18.0; // S3
				cfStorage += 1.5;
			}
		});

		const awsNatAndAlb = nodes.length > 0 ? 54.5 : 0;
		const awsEgress = nodes.length > 0 ? 72.0 : 0; // 800GB @ $0.09/GB
		const totalAws = awsCompute + awsDb + awsCache + awsQueue + awsStorage + awsNatAndAlb + awsEgress;
		const totalCf = nodes.length > 0 ? (cfCompute + cfDb + cfCache + cfQueue + cfStorage) : 0;
		const monthlySavings = Math.max(0, totalAws - totalCf);
		const savingsPercent = totalAws > 0 ? Math.round((monthlySavings / totalAws) * 100) : 0;

		const awsCarbonKg = Math.round((totalAws / 5.2) * 10) / 10;
		const cfCarbonKg = Math.round((totalCf / 1.8) * 10) / 10;

		return {
			awsTotal: Math.round(totalAws),
			cfTotal: Math.round(totalCf * 10) / 10,
			monthlySavings: Math.round(monthlySavings),
			savingsPercent,
			awsCarbonKg,
			cfCarbonKg,
			carbonSavedKg: Math.max(0, Math.round((awsCarbonKg - cfCarbonKg) * 10) / 10),
		};
	});

	let showPostMortemModal = $state(false);
	let incidentStartTime = $state<number>(0);
	let generatedPostMortem = $state<{
		title: string;
		severity: string;
		mttrMinutes: number;
		revenueLossEst: string;
		timeline: { time: string; event: string }[];
		rootCause: string;
		actionItems: string[];
	} | null>(null);

	function generatePostMortem(drill: IncidentDrill) {
		const elapsedSeconds = Math.max(18, Math.round((Date.now() - incidentStartTime) / 1000));
		const mttrMinutes = Math.max(1, Math.round(elapsedSeconds / 60));
		const revenueLossEst = `$${(mttrMinutes * 1420).toLocaleString()}`;

		const now = new Date();
		const t0 = new Date(now.getTime() - elapsedSeconds * 1000).toLocaleTimeString();
		const t1 = new Date(now.getTime() - Math.round(elapsedSeconds * 0.7) * 1000).toLocaleTimeString();
		const t2 = new Date(now.getTime() - Math.round(elapsedSeconds * 0.2) * 1000).toLocaleTimeString();
		const t3 = now.toLocaleTimeString();

		return {
			title: drill.title,
			severity: 'P0 - CRITICAL PRODUCTION OUTAGE',
			mttrMinutes,
			revenueLossEst,
			timeline: [
				{ time: t0, event: `PagerDuty trigger: ${drill.title} terdeteksi oleh Prometheus AlertManager.` },
				{ time: t1, event: `On-call engineer acknowledged alert. Gejala: ${drill.symptoms.join(', ')}.` },
				{ time: t2, event: `Mitigasi topologi arsitektur sistem dieksekusi: ${drill.hint}.` },
				{ time: t3, event: 'Metrik pulih ke baseline: Latensi normal, error rate <0.1%, SLA SLA 99.99% tercapai kembali.' },
			],
			rootCause: drill.brief,
			actionItems: [
				'Tambahkan auto-scaling policy & alert threshold di 70% connection capacity.',
				'Implementasikan circuit breaker fallback otomatis sebelum request membanjiri downstream database.',
				'Dokumentasikan runbook mitigasi di engineering handbook & sertakan dalam on-call rotation drill.',
			],
		};
	}

	// SRE Incident Drill Trigger & Verification
	function triggerIncidentDrill(drill: IncidentDrill) {
		activeDrill = drill;
		showDrillsModal = false;
		incidentStartTime = Date.now();
		if (drill.id === 'black-friday') {
			chaosLatencySpike = true;
			trafficRps = 8000;
		} else if (drill.id === 'pool-exhaustion') {
			chaosDbKilled = true;
		} else if (drill.id === 'kafka-consumer-lag') {
			chaosDdosFlood = true;
		}
		toast.error(`🚨 ALERT: ${drill.title} aktif! Selesaikan masalah arsitektur.`);
	}

	function verifyIncidentResolution() {
		if (!activeDrill) return;
		const isResolved = activeDrill.checkResolved(nodes, edges);
		if (isResolved) {
			const targetDrill = activeDrill;
			const earnedXp = activeDrill.rewardXp;
			chaosLatencySpike = false;
			chaosDbKilled = false;
			chaosDdosFlood = false;
			generatedPostMortem = generatePostMortem(targetDrill);
			showPostMortemModal = true;
			toast.success(`🎉 Insiden TERSELESAIKAN! +${earnedXp} XP (SRE Incident Responder)`);
			activeDrill = null;
		} else {
			toast.error(`❌ Sistem masih belum stabil. Hint: ${activeDrill.hint}`);
		}
	}

	function abortIncident() {
		activeDrill = null;
		chaosLatencySpike = false;
		chaosDbKilled = false;
		chaosDdosFlood = false;
		nodes = nodes.map((n) => ({ ...n, isDown: false }));
		toast.info('Drill dihentikan.');
	}

	// Shareable URL Copy
	function copyShareableLink() {
		try {
			const payload = {
				nodes: nodes.map((n) => ({
					id: n.id,
					label: n.label,
					type: n.type,
					provider: n.provider,
					x: n.x,
					y: n.y,
					width: n.width,
					height: n.height,
					specs: n.specs,
				})),
				edges,
			};
			const jsonStr = JSON.stringify(payload);
			const b64 = btoa(encodeURIComponent(jsonStr));
			const shareUrl = `${window.location.origin}/whiteboard?arch=${b64}`;
			navigator.clipboard.writeText(shareUrl);
			toast.success('🔗 Link shareable arsitektur disalin ke clipboard!');
		} catch (e) {
			toast.error('Gagal membuat share link.');
		}
	}

	// AI Principal Architect Defense Handlers
	async function startDefenseExam() {
		isDefenseLoading = true;
		defenseStep = 'questions';
		try {
			const res = await fetch('/api/tools/architecture-defense', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'generate_questions', nodes, edges }),
			});
			const json = (await res.json()) as any;
			if (json.success && Array.isArray(json.questions)) {
				defenseQuestions = json.questions;
				defenseAnswers = json.questions.map(() => '');
			} else {
				toast.error('Gagal memuat pertanyaan ujian.');
			}
		} catch (e) {
			toast.error('Koneksi AI Gateway terputus.');
		} finally {
			isDefenseLoading = false;
		}
	}

	async function submitDefenseExam() {
		const unanswered = defenseAnswers.some((a) => !a.trim());
		if (unanswered) {
			toast.error('Harap jawab ketiga pertanyaan sebelum submit.');
			return;
		}

		isDefenseLoading = true;
		defenseStep = 'evaluating';
		try {
			const payload = defenseQuestions.map((q, idx) => ({
				questionId: q.id,
				question: q.question,
				answer: defenseAnswers[idx] || '',
			}));

			const res = await fetch('/api/tools/architecture-defense', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'evaluate_defense', nodes, edges, answers: payload }),
			});
			const json = (await res.json()) as any;
			if (json.success && json.evaluation) {
				defenseEvaluation = json.evaluation;
				defenseStep = 'result';
				toast.success(`🎖️ Defense Selesai! Skor: ${json.evaluation.score}/100`);
			} else {
				toast.error('Gagal mengevaluasi defense.');
				defenseStep = 'questions';
			}
		} catch (e) {
			toast.error('Evaluasi defense gagal.');
			defenseStep = 'questions';
		} finally {
			isDefenseLoading = false;
		}
	}

	// 1-Click Starter Kit .zip Downloader (via JSZip)
	async function downloadStarterKitZip() {
		try {
			const zip = new JSZip();

			const readmeMd = `# ${nodes[0]?.label || 'Distributed System'} Starter Kit
Generated by NextWork Architecture Canvas.

## Components:
${nodes.map((n) => `- [${n.type.toUpperCase()}] **${n.label}** (${n.provider})`).join('\n')}

## Quickstart:
\`\`\`bash
# 1. Start local multi-container stack
docker compose up -d

# 2. Install dependencies & run app
npm install
npm run dev
\`\`\`

## Architecture Blueprint
Lihat file \`architecture.svg\` terlampir di folder ini.
`;

			const packageJson = JSON.stringify(
				{
					name: 'nextwork-scaffold',
					version: '1.0.0',
					private: true,
					scripts: {
						dev: 'tsx watch src/index.ts',
						build: 'tsc',
						start: 'node dist/index.js'
					},
					dependencies: {
						hono: '^4.0.0',
						dotenv: '^16.4.5',
					},
					devDependencies: {
						tsx: '^4.7.1',
						typescript: '^5.4.0',
						'@types/node': '^20.11.0'
					}
				},
				null,
				2
			);

			const serverIndexTs = `import { Hono } from 'hono';

const app = new Hono();

// Generated Service Endpoints for Architecture Nodes:
${nodes
	.map(
		(n) => `// [${n.type.toUpperCase()}] ${n.label} (${n.provider})
app.get('/api/${n.id.toLowerCase()}', (c) => {
  return c.json({ service: '${n.label}', status: 'HEALTHY', provider: '${n.provider}' });
});`
	)
	.join('\n\n')}

app.get('/health', (c) => c.json({ status: 'ok', timestamp: new Date().toISOString() }));

export default app;
`;

			const wranglerToml = `name = "nextwork-scaffold"
main = "src/index.ts"
compatibility_date = "2024-04-01"

[vars]
ENVIRONMENT = "production"

# D1 Database Bindings
[[d1_databases]]
binding = "DB"
database_name = "app_db"
database_id = "your-d1-id"
`;

			const envExample = `PORT=3000
NODE_ENV=development
DATABASE_URL=postgresql://postgres:secret@localhost:5432/app_db
REDIS_URL=redis://localhost:6379
`;

			zip.file('README.md', readmeMd);
			zip.file('package.json', packageJson);
			zip.file('docker-compose.yml', dockerComposeScaffold);
			zip.file('wrangler.toml', wranglerToml);
			zip.file('.env.example', envExample);
			zip.folder('src')?.file('index.ts', serverIndexTs);

			// Embed SVG diagram
			const svgEl = document.getElementById('whiteboard-svg-canvas');
			if (svgEl) {
				const serializer = new XMLSerializer();
				const svgStr = serializer.serializeToString(svgEl);
				zip.file('architecture.svg', svgStr);
			}

			const content = await zip.generateAsync({ type: 'blob' });
			const url = URL.createObjectURL(content);
			const a = document.createElement('a');
			a.href = url;
			a.download = `nextwork-starter-kit-${Date.now()}.zip`;
			a.click();
			URL.revokeObjectURL(url);
			toast.success('📦 Starter Kit (.zip) berhasil diunduh!');
		} catch (e) {
			toast.error('Gagal membuat file .zip');
		}
	}

	// Security & Threat Audit Engine (CIS/OWASP)
	let securityAuditFindings = $derived.by(() => {
		const findings: SecurityFinding[] = [];
		const hasGateway = nodes.some((n) => n.type === 'gateway');
		const hasCompute = nodes.some((n) => n.type === 'compute');
		const hasDatabase = nodes.some((n) => n.type === 'database');
		const hasSecurity = nodes.some((n) => n.type === 'security' || /waf|shield|guard/i.test(n.label));

		// Check 1: Ingress WAF Protection
		if (!hasSecurity) {
			findings.push({
				id: 'sec-waf',
				title: 'Missing Edge WAF / Rate Limiter',
				severity: 'WARNING',
				description: 'Lalu lintas publik langsung masuk tanpa inspeksi layer WAF. Rentan bot flood dan DDoS.',
				remediation: 'Pasang node WAF & DDoS Shield di depan API Gateway.',
				autoFixable: true,
			});
		} else {
			findings.push({
				id: 'sec-waf-pass',
				title: 'Edge WAF / DDoS Shield Terpasang',
				severity: 'PASS',
				description: 'Semua request disaring layer keamanan sebelum mencapai compute worker.',
				remediation: 'Tidak ada tindakan diperlukan.',
			});
		}

		// Check 2: Direct Database Exposure
		const directDbExposed = edges.some((e) => {
			const from = nodes.find((n) => n.id === e.from);
			const to = nodes.find((n) => n.id === e.to);
			return from?.type === 'gateway' && to?.type === 'database';
		});

		if (directDbExposed) {
			findings.push({
				id: 'sec-db-expose',
				title: 'Direct Database Exposure to Gateway',
				severity: 'CRITICAL',
				description: 'Database terkoneksi langsung ke gateway publik tanpa lapisan backend API compute!',
				remediation: 'Putus kabel gateway ke database dan tempatkan Compute Worker sebagai perantara.',
				autoFixable: false,
			});
		} else if (hasDatabase) {
			findings.push({
				id: 'sec-db-isolated',
				title: 'Database Terisolasi di Private Subnet',
				severity: 'PASS',
				description: 'Database tidak terekspos langsung ke publik dan hanya dapat diakses oleh compute runtime.',
				remediation: 'Tidak ada tindakan diperlukan.',
			});
		}

		// Check 3: Cache Layer Optimization
		const hasCache = nodes.some((n) => n.type === 'database' && /cache|redis|kv/i.test(n.label));
		if (hasDatabase && !hasCache) {
			findings.push({
				id: 'sec-cache-missing',
				title: 'Missing In-Memory Cache (Risk of DB Thundering Herd)',
				severity: 'WARNING',
				description: 'Setiap request membaca database utama langsung tanpa cache layer in-memory.',
				remediation: 'Tambahkan Redis atau Workers KV cache layer di antara API Worker dan database.',
				autoFixable: true,
			});
		}

		// Check 4: Transport Security
		const hasInsecureEdge = edges.some((e) => /http:\/\//i.test(e.protocol));
		if (hasInsecureEdge) {
			findings.push({
				id: 'sec-tls-missing',
				title: 'Insecure Plaintext Protocol (Non-TLS)',
				severity: 'CRITICAL',
				description: 'Ditemukan kabel transmisi data yang menggunakan plaintext HTTP tanpa enkripsi TLS.',
				remediation: 'Ganti semua protokol koneksi ke HTTPS atau TLS 1.3.',
				autoFixable: false,
			});
		}

		return findings;
	});

	let securityScore = $derived.by(() => {
		const criticals = securityAuditFindings.filter((f) => f.severity === 'CRITICAL').length;
		const warnings = securityAuditFindings.filter((f) => f.severity === 'WARNING').length;
		const base = 100 - criticals * 35 - warnings * 15;
		return Math.max(10, Math.min(100, base));
	});

	let securityGrade = $derived.by(() => {
		if (securityScore >= 90) return { grade: 'A+', color: '#2d7a4f', bg: '#dcfce7' };
		if (securityScore >= 80) return { grade: 'A', color: '#2d7a4f', bg: '#dcfce7' };
		if (securityScore >= 70) return { grade: 'B', color: '#b8860b', bg: '#fef3c7' };
		if (securityScore >= 50) return { grade: 'C', color: '#b8860b', bg: '#fef3c7' };
		return { grade: 'F', color: '#a63d40', bg: '#fee2e2' };
	});

	// Auto-fix remediation helper
	function applyAutoFix(findingId: string) {
		if (findingId === 'sec-waf') {
			const wafId = `waf-${Date.now().toString(36).slice(-4)}`;
			const gw = nodes.find((n) => n.type === 'gateway');
			const newWaf: ArchNode = {
				id: wafId,
				label: 'Cloudflare WAF & Shield',
				type: 'security',
				provider: 'Cloudflare Edge Guard',
				x: gw ? gw.x - 240 : 40,
				y: gw ? gw.y : 180,
				width: 220,
				height: 84,
				specs: { engine: 'OWASP Core Ruleset 3.3', notes: 'Automated Rate Limiting' }
			};
			nodes = [newWaf, ...nodes];
			if (gw) {
				edges = [{ id: `e-waf-${Date.now()}`, from: wafId, to: gw.id, protocol: 'TLS 1.3 / Clean Traffic', latencyMs: 1 }, ...edges];
			}
			toast.success('🛡️ WAF Shield berhasil disematkan!');
		} else if (findingId === 'sec-cache-missing') {
			const cacheId = `cache-${Date.now().toString(36).slice(-4)}`;
			const app = nodes.find((n) => n.type === 'compute');
			const newCache: ArchNode = {
				id: cacheId,
				label: 'Redis / Workers KV Cache',
				type: 'database',
				provider: 'Workers KV',
				x: app ? app.x + 300 : 680,
				y: app ? app.y + 120 : 300,
				width: 220,
				height: 84,
				specs: { engine: 'Key-Value In-Memory', ttl: '600s' }
			};
			nodes = [...nodes, newCache];
			if (app) {
				edges = [...edges, { id: `e-cache-${Date.now()}`, from: app.id, to: cacheId, protocol: 'KV Fast Path', latencyMs: 1 }];
			}
			toast.success('⚡ In-Memory Cache layer berhasil ditambahkan!');
		}
	}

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
		const pos = screenToCanvas(e.clientX, e.clientY);

		// Broadcast cursor position to peers via BroadcastChannel
		if (collabChannel) {
			collabChannel.postMessage({
				type: 'cursor',
				id: myPeerId,
				name: myPeerName,
				color: myPeerColor,
				x: Math.round(pos.x),
				y: Math.round(pos.y),
			});
		}

		if (isPanning) {
			panX = e.clientX - panStartX;
			panY = e.clientY - panStartY;
			return;
		}

		if (isDraggingNode && dragNodeId) {
			nodes = nodes.map((n) =>
				n.id === dragNodeId
					? { ...n, x: Math.round(pos.x - dragOffset.x), y: Math.round(pos.y - dragOffset.y) }
					: n
			);
			return;
		}

		if (isDrawing && currentDrawElement) {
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
	const MINI_SCALE = 0.028;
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

	let dockerComposeScaffold = $derived.by(() => {
		const out = [
			'# Production Docker Compose generated by NextWork Canvas',
			'version: "3.8"',
			'',
			'services:',
		];
		nodes.forEach((n) => {
			const safe = n.id.toLowerCase().replace(/[^a-z0-9]/g, '-');
			if (n.type === 'gateway') {
				out.push(`  ${safe}:\n    image: caddy:2-alpine\n    ports:\n      - "80:80"\n      - "443:443"\n    restart: always\n    networks:\n      - backend-net\n`);
			} else if (n.type === 'compute') {
				out.push(`  ${safe}:\n    build: .\n    environment:\n      - PORT=3000\n      - NODE_ENV=production\n    restart: on-failure\n    networks:\n      - backend-net\n`);
			} else if (n.type === 'database') {
				out.push(`  ${safe}:\n    image: postgres:16-alpine\n    environment:\n      - POSTGRES_DB=app_db\n      - POSTGRES_USER=postgres\n      - POSTGRES_PASSWORD=secret\n    volumes:\n      - ${safe}_data:/var/lib/postgresql/data\n    healthcheck:\n      test: ["CMD-SHELL", "pg_isready -U postgres"]\n      interval: 5s\n      timeout: 5s\n      retries: 5\n    networks:\n      - backend-net\n`);
			} else if (n.type === 'queue') {
				out.push(`  ${safe}:\n    image: rabbitmq:3-management-alpine\n    ports:\n      - "5672:5672"\n      - "15672:15672"\n    networks:\n      - backend-net\n`);
			} else if (n.type === 'storage') {
				out.push(`  ${safe}:\n    image: minio/minio:latest\n    command: server /data --console-address ":9001"\n    environment:\n      - MINIO_ROOT_USER=admin\n      - MINIO_ROOT_PASSWORD=password\n    networks:\n      - backend-net\n`);
			} else {
				out.push(`  ${safe}:\n    image: redis:7-alpine\n    restart: always\n    networks:\n      - backend-net\n`);
			}
		});
		out.push('networks:\n  backend-net:\n    driver: bridge');
		return out.join('\n');
	});

	let pulumiScaffold = $derived.by(() => {
		const out = [
			'import * as pulumi from "@pulumi/pulumi";',
			'import * as cloudflare from "@pulumi/cloudflare";',
			'',
			'const config = new pulumi.Config();',
			'const zoneId = config.require("zoneId");',
			'const accountId = config.require("accountId");',
			'',
		];
		nodes.forEach((n) => {
			const safe = n.id.replace(/[^a-zA-Z0-9]/g, '_');
			if (n.type === 'gateway') {
				out.push(`export const ${safe} = new cloudflare.WorkerRoute("${safe}", {\n    zoneId,\n    pattern: "*example.com/*",\n    scriptName: "${n.label.toLowerCase()}",\n});`);
			} else if (n.type === 'database') {
				out.push(`export const ${safe} = new cloudflare.D1Database("${safe}", {\n    accountId,\n    name: "${safe}_db",\n});`);
			} else if (n.type === 'storage') {
				out.push(`export const ${safe} = new cloudflare.R2Bucket("${safe}", {\n    accountId,\n    name: "${safe}-bucket",\n});`);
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
					⚡ System Simulator
				</button>
				<button
					type="button"
					class="switch-btn"
					class:active={activeEngineMode === 'challenge'}
					onclick={() => {
						activeEngineMode = 'challenge';
						loadChallengeScenario(currentChallenge);
					}}
				>
					🎯 Paperdraw Challenges
				</button>
				<button
					type="button"
					class="switch-btn"
					class:active={activeEngineMode === 'whiteboard'}
					onclick={() => (activeEngineMode = 'whiteboard')}
				>
					✏️ Whiteboard Draw
				</button>
			</div>
		</div>

		<!-- Telemetry Dials (when in simulator or challenge mode) -->
		{#if activeEngineMode === 'simulator' || activeEngineMode === 'challenge'}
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
			<!-- Collab Peers Badge -->
			<div class="collab-badge" title="Multiplayer collaborative tabs sync aktif">
				<span class="collab-dot"></span>
				<span>{Object.keys(collabPeers).length + 1} Online</span>
			</div>

			<!-- Incident Drills Game Trigger -->
			<button
				type="button"
				class="btn-top drill-btn"
				class:pulsing={activeDrill !== null}
				onclick={() => (showDrillsModal = true)}
				title="Skenario Insiden & Drill Game SRE"
			>
				🚨 {activeDrill ? 'Drill Active' : 'SRE Drills'}
			</button>

			<!-- Cloud Cost & Carbon Estimator -->
			<button
				type="button"
				class="btn-top"
				onclick={() => (showCostModal = true)}
				title="Estimasi biaya bulanan cloud & carbon footprint"
			>
				💰 Cost: ${cloudCostEstimate.cfTotal}/mo
			</button>

			<!-- Security Audit Trigger -->
			<button
				type="button"
				class="btn-sec-audit"
				style="background: {securityGrade.bg}; color: {securityGrade.color}; border-color: {securityGrade.color};"
				onclick={() => (showSecurityModal = true)}
				title="Audit arsitektur sistem (CIS & OWASP)"
			>
				🛡️ Audit: Grade {securityGrade.grade}
			</button>

			<!-- AI Defense Oral Exam Trigger -->
			<button
				type="button"
				class="btn-top defense-btn"
				onclick={() => {
					showDefenseModal = true;
					defenseStep = 'intro';
				}}
				title="Uji pertahanan arsitektur bersama Principal Architect AI"
			>
				🎙️ Defend Topology
			</button>

			<!-- 1-Click Starter Kit .zip Generator -->
			<button
				type="button"
				class="btn-top zip-btn"
				onclick={downloadStarterKitZip}
				title="Unduh starter kit proyek komplit (.zip) dengan Docker, TypeScript & README"
			>
				📦 Starter Kit (.zip)
			</button>

			<!-- 1-Click Shareable Link -->
			<button
				type="button"
				class="btn-top"
				onclick={copyShareableLink}
				title="Salin link shareable arsitektur untuk dibagikan ke teman"
			>
				🔗 Share Link
			</button>

			<!-- AI Copilot Prompt Trigger -->
			<button
				type="button"
				class="btn-ai-prompt"
				onclick={() => (showAiModal = true)}
				title="Generate arsitektur dari deskripsi teks AI"
			>
				✨ AI Copilot
			</button>

			<!-- Code Exporter Trigger -->
			<button
				type="button"
				class="btn-top"
				onclick={() => (showExportCodeModal = true)}
				title="Ekspor ke Docker Compose, Pulumi, Terraform, Mermaid"
			>
				💻 Export Code
			</button>

			<!-- Export File Buttons -->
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

	<!-- Urgent Active Incident Banner (PagerDuty Style) -->
	{#if activeDrill}
		<div class="incident-active-banner">
			<div class="banner-left">
				<span class="incident-flashing-dot"></span>
				<span class="incident-tag">🚨 PAGERDUTY INCIDENT: {activeDrill.title}</span>
				<span class="incident-brief">{activeDrill.brief}</span>
			</div>
			<div class="banner-right">
				<button type="button" class="btn-verify-incident" onclick={verifyIncidentResolution}>
					⚡ Verify & Mitigate Fix (+{activeDrill.rewardXp} XP)
				</button>
				<button type="button" class="btn-abort-incident" onclick={abortIncident}>
					Abort Drill
				</button>
			</div>
		</div>
	{/if}

	<!-- Main Sub-Toolbar / Tool Picker -->
	<div class="sub-toolbar">
		{#if activeEngineMode === 'simulator' || activeEngineMode === 'challenge'}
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

	<!-- Main Workspace Container -->
	<div class="whiteboard-workspace-container">
		{#if activeEngineMode === 'challenge'}
			<aside class="challenge-sidebar-column">
				<!-- Header -->
				<div class="ch-header">
					<div class="ch-badge-row">
						<span class="ch-flame">{currentChallenge.flame}</span>
						<span class="ch-badge mono">{currentChallenge.badge}</span>
					</div>
					<h2 class="ch-title">{currentChallenge.title}</h2>
				</div>

				<!-- Challenge Dropdown -->
				<div class="ch-selector-wrap">
					<label for="ch-sel" class="ch-lbl mono">SKENARIO TANTANGAN:</label>
					<select
						id="ch-sel"
						class="ch-dropdown"
						value={activeChallengeId}
						onchange={(e) => {
							const found = PAPERDRAW_CHALLENGES.find((c) => c.id === (e.target as HTMLSelectElement).value);
							if (found) loadChallengeScenario(found);
						}}
					>
						{#each PAPERDRAW_CHALLENGES as ch}
							<option value={ch.id}>{ch.flame} {ch.title} ({ch.badge})</option>
						{/each}
					</select>
				</div>

				<!-- Description -->
				<div class="ch-desc-box">
					<p>{currentChallenge.description}</p>
				</div>

				<!-- Requirements Cards (with blue left borders) -->
				<div class="ch-req-section">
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

				<!-- Hints Dropdown -->
				<div class="ch-hints-wrap">
					<button type="button" class="btn-toggle-link" onclick={() => (showChallengeHints = !showChallengeHints)}>
						{showChallengeHints ? '▾ Sembunyikan Hints' : '▸ Petunjuk Arsitektur (Hints)'}
					</button>
					{#if showChallengeHints}
						<ul class="ch-hints-list">
							{#each currentChallenge.hints as hint}
								<li>{hint}</li>
							{/each}
						</ul>
					{/if}
				</div>

				<!-- Solution Toggle -->
				<div class="ch-sol-wrap">
					<button type="button" class="btn-toggle-link" onclick={() => (showChallengeSolution = !showChallengeSolution)}>
						{showChallengeSolution ? '▾ Tutup Referensi Solusi' : '💡 Intip Panduan Solusi'}
					</button>
					{#if showChallengeSolution}
						<div class="ch-sol-content">
							<p>{currentChallenge.solutionNote}</p>
						</div>
					{/if}
				</div>

				<!-- Simulation Control Button & Status -->
				<div class="ch-simulate-card">
					<button
						type="button"
						class="btn-ch-simulate"
						disabled={challengeSimResult.status === 'RUNNING'}
						onclick={runChallengeSimulation}
					>
						{challengeSimResult.status === 'RUNNING' ? '⏳ MENJALANKAN SIMULASI...' : '▶ RUN THE SIMULATION'}
					</button>
					<span class="ch-sim-sub">Uji arsitektur melawan lonjakan {currentChallenge.trafficRps.toLocaleString()} req/sec</span>

					{#if challengeSimResult.status !== 'IDLE'}
						<div class="ch-result-ribbon" class:ribbon-pass={challengeSimResult.status === 'PASS'} class:ribbon-fail={challengeSimResult.status === 'FAIL'}>
							<div class="res-status-row">
								<strong class="status-text mono {challengeSimResult.status === 'PASS' ? 'text-green' : 'text-red'}">
									{challengeSimResult.status === 'PASS' ? '✓ SYSTEM SURVIVED' : '✕ COLLAPSED'}
								</strong>
							</div>
							<div class="res-grid">
								<div><span class="lbl">p99:</span> <strong>{challengeSimResult.p99LatencyMs}ms</strong></div>
								<div><span class="lbl">Error:</span> <strong>{challengeSimResult.errorRatePct}%</strong></div>
								<div><span class="lbl">DB CPU:</span> <strong>{challengeSimResult.dbCpuPct}%</strong></div>
							</div>
						</div>
					{/if}

					{#if challengeSimResult.status === 'FAIL' && challengeSimResult.failureReasons.length > 0}
						<div class="ch-fail-box">
							<strong class="fail-head">🚨 PENYEBAB KEGAGALAN:</strong>
							<ul class="fail-list">
								{#each challengeSimResult.failureReasons as reason}
									<li>{reason}</li>
								{/each}
							</ul>
						</div>
					{/if}
				</div>
			</aside>
		{/if}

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
					<marker id="arrowhead-warn" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">
						<polygon points="0 0, 8 3, 0 6" fill="#b8860b" />
					</marker>
					<marker id="arrowhead-crit" markerWidth="8" markerHeight="6" refX="7" refY="3" orient="auto">
						<polygon points="0 0, 8 3, 0 6" fill="#a63d40" />
					</marker>
				</defs>

				<!-- Architecture Connectors (Wires with Bottleneck Heatmap) -->
				{#each edges as edge}
					{@const fromNode = nodes.find((n) => n.id === edge.from)}
					{@const toNode = nodes.find((n) => n.id === edge.to)}
					{#if fromNode && toNode}
						{@const isEdgeDown = fromNode.isDown || toNode.isDown || (chaosDbKilled && (toNode.type === 'database' || fromNode.type === 'database'))}
						{@const wireLatency = isEdgeDown ? 999 : chaosLatencySpike ? (edge.latencyMs + 820) : chaosDdosFlood ? (edge.latencyMs * 5) : edge.latencyMs}
						{@const wireColor = isEdgeDown ? '#a63d40' : wireLatency > 300 ? '#a63d40' : wireLatency > 50 ? '#b8860b' : '#1e3a5f'}
						{@const markerId = isEdgeDown || wireLatency > 300 ? 'arrowhead-crit' : wireLatency > 50 ? 'arrowhead-warn' : 'arrowhead'}
						{@const pathD = getConnectorPath(fromNode, toNode)}

						<!-- Wire track -->
						<path
							d={pathD}
							class="arch-wire-bg"
							stroke={isEdgeDown ? '#fee2e2' : '#f1ede4'}
						/>
						<!-- Active wire line (Heatmap color) -->
						<path
							d={pathD}
							class="arch-wire"
							stroke={wireColor}
							stroke-width={wireLatency > 300 ? 3.5 : 2}
							stroke-dasharray={chaosLatencySpike || isEdgeDown ? '6 6' : 'none'}
							marker-end="url(#{markerId})"
						/>

						<!-- Real-time Latency Pill on Cable -->
						{@const midPos = getPacketPosition(fromNode, toNode, 0.5)}
						<g transform="translate({midPos.x - 24}, {midPos.y - 12})">
							<rect width="48" height="18" rx="9" fill="#ffffff" stroke={wireColor} stroke-width="1.5" />
							<text x="24" y="12" text-anchor="middle" font-size="9" font-weight="700" fill={wireColor}>
								{isEdgeDown ? 'FAIL' : `${wireLatency}ms`}
							</text>
						</g>

						<!-- Live Animated Traffic Packets along the wire -->
						{#if isSimulating}
							{#each [0, 0.33, 0.66] as offset}
								{@const progress = (packetAnimClock + offset) % 1}
								{@const pos = getPacketPosition(fromNode, toNode, progress)}
								<circle
									cx={pos.x}
									cy={pos.y}
									r={chaosDdosFlood ? 5.5 : 4}
									fill={wireColor}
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
				<!-- Multiplayer Peers Live Cursors -->
				{#each Object.values(collabPeers) as peer}
					<div class="peer-cursor" style="left: {peer.x}px; top: {peer.y}px;">
						<svg width="18" height="18" viewBox="0 0 16 16" fill="none">
							<path d="M1 1L6 14L8.5 8.5L14 6L1 1Z" fill={peer.color} stroke="#ffffff" stroke-width="1.5" />
						</svg>
						<span class="peer-badge" style="background: {peer.color};">{peer.name}</span>
					</div>
				{/each}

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

							<!-- Queue Buffer Saturation Gauge -->
							{#if node.type === 'queue'}
								{@const bufferPct = chaosDbKilled ? 96 : chaosDdosFlood ? 84 : Math.min(100, Math.floor(25 + Math.sin(packetAnimClock * 8) * 15))}
								<div class="queue-buffer-bar">
									<div class="queue-buffer-label">
										<span>Buffer Saturation:</span>
										<strong style="color: {bufferPct > 80 ? '#a63d40' : bufferPct > 50 ? '#b8860b' : '#2d7a4f'};">{bufferPct}%</strong>
									</div>
									<div class="buffer-track">
										<div
											class="buffer-fill"
											style="width: {bufferPct}%; background: {bufferPct > 80 ? '#a63d40' : bufferPct > 50 ? '#b8860b' : '#2d7a4f'};"
										></div>
									</div>
								</div>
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

	<!-- Security & Architecture Threat Audit Modal (CIS / OWASP) -->
	{#if showSecurityModal}
		<div class="modal-backdrop" onclick={() => (showSecurityModal = false)}>
			<div class="modal-content sec-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header sec-header">
					<div class="sec-score-badge" style="background: {securityGrade.bg}; color: {securityGrade.color}; border: 1px solid {securityGrade.color};">
						<span class="score-num">{securityScore}</span>
						<span class="grade-letter">{securityGrade.grade}</span>
					</div>
					<div>
						<h2>Architecture Security & Threat Audit</h2>
						<p>Analisis topologi keamanan berdasarkan prinsip CIS Benchmark & OWASP Distributed Topologies.</p>
					</div>
				</div>

				<div class="modal-body sec-findings-list">
					{#each securityAuditFindings as finding}
						<div class="finding-card {finding.severity.toLowerCase()}">
							<div class="finding-top">
								<span class="finding-badge {finding.severity.toLowerCase()}">{finding.severity}</span>
								<h4>{finding.title}</h4>
							</div>
							<p class="finding-desc">{finding.description}</p>
							<div class="finding-action-row">
								<span class="remediation-text"><strong>Rekomendasi:</strong> {finding.remediation}</span>
								{#if finding.autoFixable}
									<button
										type="button"
										class="btn-autofix"
										onclick={() => applyAutoFix(finding.id)}
									>
										⚡ 1-Click Auto-Fix
									</button>
								{/if}
							</div>
						</div>
					{/each}
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (showSecurityModal = false)}>
						Tutup Laporan
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- Cloud Cost & Carbon Footprint Estimator Modal -->
	{#if showCostModal}
		<div class="modal-backdrop" onclick={() => (showCostModal = false)}>
			<div class="modal-content cost-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div class="ai-badge">💰 CLOUD FINOPS & GREEN ARCHITECTURE</div>
					<h2>Live Cloud Cost & Carbon Footprint</h2>
					<p>Kalkulasi estimasi pengeluaran bulanan dan jejak emisi karbon berdasarkan node arsitektur aktif.</p>
				</div>

				<div class="modal-body">
					<!-- Top Stat Cards -->
					<div class="cost-stat-cards">
						<div class="cost-stat-card aws">
							<span class="stat-provider">AWS Cloud Baseline</span>
							<strong class="stat-amount">${cloudCostEstimate.awsTotal}<small>/bln</small></strong>
							<span class="stat-sub">Termasuk ALB, NAT Gateway & Egress 800GB</span>
						</div>
						<div class="cost-stat-card cf">
							<span class="stat-provider">Cloudflare Workers Stack</span>
							<strong class="stat-amount">${cloudCostEstimate.cfTotal}<small>/bln</small></strong>
							<span class="stat-sub">Zero-Egress Bandwidth + Distributed Edge</span>
						</div>
						<div class="cost-stat-card savings">
							<span class="stat-provider">Hemat Biaya Bulanan</span>
							<strong class="stat-amount green">-${cloudCostEstimate.monthlySavings}<small>/bln</small></strong>
							<span class="stat-sub green">{cloudCostEstimate.savingsPercent}% Lebih Hemat & -{cloudCostEstimate.carbonSavedKg}kg CO2e</span>
						</div>
					</div>

					<table class="cost-table">
						<thead>
							<tr>
								<th>Komponen Topologi</th>
								<th>AWS Equivalent</th>
								<th>AWS Cost</th>
								<th>Cloudflare Edge</th>
								<th>CF Cost</th>
							</tr>
						</thead>
						<tbody>
							{#each nodes as n}
								<tr>
									<td><strong>{n.label}</strong> ({n.type.toUpperCase()})</td>
									<td>{n.type === 'compute' ? 'AWS ECS Fargate' : n.type === 'database' ? (/cache/i.test(n.label) ? 'ElastiCache Redis' : 'RDS Multi-AZ') : n.type === 'queue' ? 'SQS FIFO' : n.type === 'storage' ? 'S3 Standard' : 'ALB Ingress'}</td>
									<td class="num">${n.type === 'compute' ? '38.00' : n.type === 'database' ? (/cache/i.test(n.label) ? '48.00' : '115.00') : n.type === 'queue' ? '24.00' : n.type === 'storage' ? '18.00' : '22.50'}</td>
									<td>{n.provider}</td>
									<td class="num green">${n.type === 'compute' ? '1.50' : n.type === 'database' ? (/cache/i.test(n.label) ? '0.50' : '5.00') : n.type === 'queue' ? '0.40' : n.type === 'storage' ? '1.50' : '0.00'}</td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (showCostModal = false)}>
						Tutup Estimasi
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- SRE Incident Drills Game Modal -->
	{#if showDrillsModal}
		<div class="modal-backdrop" onclick={() => (showDrillsModal = false)}>
			<div class="modal-content drills-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div class="ai-badge">🚨 PAGERDUTY SRE GAME</div>
					<h2>Interactive SRE Incident Drills</h2>
					<p>Pilih skenario bencana infrastruktur. Modifikasi topologi sistem Anda untuk memulihkan status dan klaim XP.</p>
				</div>

				<div class="modal-body drills-list">
					{#each INCIDENT_DRILLS as drill}
						<div class="drill-card">
							<div class="drill-header">
								<span class="drill-badge">+{drill.rewardXp} XP</span>
								<h4>{drill.title}</h4>
							</div>
							<p class="drill-brief">{drill.brief}</p>
							<div class="drill-symptoms">
								<span class="symp-label">Indikator Masalah:</span>
								{#each drill.symptoms as s}
									<span class="symp-tag">⚠️ {s}</span>
								{/each}
							</div>
							<div class="drill-action-row">
								<span class="drill-hint"><strong>Misi:</strong> {drill.hint}</span>
								<button
									type="button"
									class="btn-trigger-drill"
									onclick={() => triggerIncidentDrill(drill)}
								>
									🚨 Mulai Incident Drill
								</button>
							</div>
						</div>
					{/each}
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (showDrillsModal = false)}>
						Batal
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- Incident Post-Mortem & RCA Modal -->
	{#if showPostMortemModal && generatedPostMortem}
		<div class="modal-backdrop" onclick={() => (showPostMortemModal = false)}>
			<div class="modal-content postmortem-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div class="ai-badge">📄 SRE INCIDENT POST-MORTEM (RCA)</div>
					<h2>{generatedPostMortem.title} — Root Cause Analysis</h2>
					<p>Dokumen tinjauan retrospektif insiden produksi standar Staff SRE.</p>
				</div>

				<div class="modal-body postmortem-body">
					<!-- Executive Meta Grid -->
					<div class="pm-meta-grid">
						<div class="pm-meta-card">
							<span class="lbl mono">SEVERITY LEVEL</span>
							<strong class="val text-red mono">{generatedPostMortem.severity}</strong>
						</div>
						<div class="pm-meta-card">
							<span class="lbl mono">MTTR (RESOLUTION TIME)</span>
							<strong class="val text-blue mono">{generatedPostMortem.mttrMinutes} Menit</strong>
						</div>
						<div class="pm-meta-card">
							<span class="lbl mono">ESTIMATED REVENUE IMPACT</span>
							<strong class="val text-amber mono">{generatedPostMortem.revenueLossEst}</strong>
						</div>
					</div>

					<!-- Root Cause -->
					<div class="pm-section">
						<h4 class="pm-sec-title">🔍 Root Cause (Penyebab Utama)</h4>
						<p class="pm-sec-text">{generatedPostMortem.rootCause}</p>
					</div>

					<!-- Timeline -->
					<div class="pm-section">
						<h4 class="pm-sec-title">⏱️ Incident Timeline</h4>
						<div class="pm-timeline">
							{#each generatedPostMortem.timeline as item}
								<div class="pm-timeline-row">
									<span class="pm-t-time mono">{item.time}</span>
									<span class="pm-t-event">{item.event}</span>
								</div>
							{/each}
						</div>
					</div>

					<!-- Action Items -->
					<div class="pm-section">
						<h4 class="pm-sec-title">🛡️ Action Items (Pencegahan Permanen)</h4>
						<ul class="pm-action-list">
							{#each generatedPostMortem.actionItems as action}
								<li><span class="check-box">☑</span> {action}</li>
							{/each}
						</ul>
					</div>
				</div>

				<div class="modal-footer">
					<button
						type="button"
						class="btn-copy-pm"
						onclick={() => {
							const text = `# Post-Mortem: ${generatedPostMortem?.title}\n\n**Severity:** ${generatedPostMortem?.severity}\n**MTTR:** ${generatedPostMortem?.mttrMinutes}m\n**Impact:** ${generatedPostMortem?.revenueLossEst}\n\n## Root Cause\n${generatedPostMortem?.rootCause}\n\n## Timeline\n${generatedPostMortem?.timeline.map((t) => `- **${t.time}**: ${t.event}`).join('\n')}\n\n## Action Items\n${generatedPostMortem?.actionItems.map((a) => `- [x] ${a}`).join('\n')}`;
							navigator.clipboard.writeText(text);
							toast.success('Laporan Post-Mortem disalin ke clipboard format Markdown!');
						}}
					>
						📋 Salin Markdown RCA
					</button>
					<button type="button" class="btn-cancel" onclick={() => (showPostMortemModal = false)}>
						Tutup
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- AI Principal Architect Defense Modal -->
	{#if showDefenseModal}
		<div class="modal-backdrop" onclick={() => (showDefenseModal = false)}>
			<div class="modal-content defense-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div class="ai-badge">🎙️ PRINCIPAL ARCHITECT ORAL EXAM</div>
					<h2>Defend Your System Architecture</h2>
					<p>Uji ketahanan arsitektur Anda di hadapan Principal Systems Architect AI.</p>
				</div>

				<div class="modal-body">
					{#if defenseStep === 'intro'}
						<div class="defense-intro-box">
							<h4>Format Ujian Defense:</h4>
							<p>Principal Architect akan memeriksa seluruh topologi node, kabel, dan latensi sistem Anda, kemudian mengajukan <strong>3 pertanyaan kritis</strong> seputar High Availability, Thundering Herd, dan Distributed Consistency.</p>
							<ul>
								<li>🎯 Evaluasi ketat berdasarkan standar engineering produksi</li>
								<li>🧠 Jawaban dinilai berdasarkan mitigasi risiko nyata</li>
								<li>🏆 Nilai kelulusan minimal 75/100 (+85 XP)</li>
							</ul>
							<div class="defense-launch-wrap">
								<button
									type="button"
									class="btn-generate"
									disabled={isDefenseLoading}
									onclick={startDefenseExam}
								>
									{isDefenseLoading ? '⏳ AI Sedang Menganalisis Topologi...' : 'Mulai Ujian Defense →'}
								</button>
							</div>
						</div>
					{:else if defenseStep === 'questions'}
						<div class="defense-questions-list">
							{#each defenseQuestions as q, idx}
								<div class="defense-q-card">
									<div class="q-header">
										<span class="q-badge">Q{idx + 1}: {q.category}</span>
										<h4>{q.question}</h4>
									</div>
									<p class="q-hint">💡 Clue: {q.hint}</p>
									<textarea
										bind:value={defenseAnswers[idx]}
										rows="3"
										placeholder="Tulis strategi mitigasi arsitektur Anda di sini..."
										class="inp-field"
									></textarea>
								</div>
							{/each}
						</div>
					{:else if defenseStep === 'evaluating'}
						<div class="evaluating-state">
							<div class="eval-spinner"></div>
							<h3>Principal Architect sedang menguji jawaban Anda...</h3>
							<p>Mengevaluasi trade-off arsitektur, resilience boundary, dan disaster recovery plan.</p>
						</div>
					{:else if defenseStep === 'result' && defenseEvaluation}
						<div class="defense-result-box">
							<div class="result-score-header">
								<div class="result-score-circle" class:pass={defenseEvaluation.score >= 75}>
									<span class="score-val">{defenseEvaluation.score}</span>
									<span class="score-max">/100</span>
								</div>
								<div class="result-title-group">
									<span class="verdict-tag {defenseEvaluation.verdict.toLowerCase()}">
										{defenseEvaluation.verdict === 'PASS' ? '✅ LULUS DEFENSE' : '⚠️ REVISI ARSITEKTUR'}
									</span>
									<h3>{defenseEvaluation.verdict === 'PASS' ? 'Arsitektur Terverifikasi Siap Produksi' : 'Diperlukan Penguatan Resiliensi'}</h3>
									<span class="reward-xp-badge">+{defenseEvaluation.awardedXp} XP Diperoleh</span>
								</div>
							</div>

							<p class="feedback-text">{defenseEvaluation.feedback}</p>

							<div class="strengths-weaknesses">
								<div class="sw-col">
									<h5>Kelebihan Desain:</h5>
									<ul>
										{#each defenseEvaluation.strengths as s}
											<li>✓ {s}</li>
										{/each}
									</ul>
								</div>
								<div class="sw-col">
									<h5>Catatan Perbaikan:</h5>
									<ul>
										{#each defenseEvaluation.weaknesses as w}
											<li>⚠️ {w}</li>
										{/each}
									</ul>
								</div>
							</div>
						</div>
					{/if}
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (showDefenseModal = false)}>
						Tutup
					</button>
					{#if defenseStep === 'questions'}
						<button
							type="button"
							class="btn-generate"
							disabled={isDefenseLoading}
							onclick={submitDefenseExam}
						>
							{isDefenseLoading ? 'Submitting...' : 'Submit Jawaban Defense'}
						</button>
					{/if}
				</div>
			</div>
		</div>
	{/if}

	<!-- Code Export Modal (Docker Compose, Pulumi, Terraform, Mermaid) -->
	{#if showExportCodeModal}
		<div class="modal-backdrop" onclick={() => (showExportCodeModal = false)}>
			<div class="modal-content code-modal" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<h2>Export Infrastructure Code</h2>
					<p>Kode arsitektur siap pakai untuk deployment otomatis.</p>
				</div>

				<div class="code-tab-bar">
					<button
						type="button"
						class="code-tab"
						class:active={exportCodeTab === 'docker'}
						onclick={() => (exportCodeTab = 'docker')}
					>
						🐳 Docker Compose
					</button>
					<button
						type="button"
						class="code-tab"
						class:active={exportCodeTab === 'pulumi'}
						onclick={() => (exportCodeTab = 'pulumi')}
					>
						🔮 Pulumi (TS)
					</button>
					<button
						type="button"
						class="code-tab"
						class:active={exportCodeTab === 'terraform'}
						onclick={() => (exportCodeTab = 'terraform')}
					>
						🏗️ Terraform HCL
					</button>
					<button
						type="button"
						class="code-tab"
						class:active={exportCodeTab === 'mermaid'}
						onclick={() => (exportCodeTab = 'mermaid')}
					>
						📊 Mermaid Flowchart
					</button>
				</div>

				<div class="modal-body">
					{#if exportCodeTab === 'docker'}
						<pre class="code-box"><code>{dockerComposeScaffold}</code></pre>
					{:else if exportCodeTab === 'pulumi'}
						<pre class="code-box"><code>{pulumiScaffold}</code></pre>
					{:else if exportCodeTab === 'terraform'}
						<pre class="code-box"><code>{terraformScaffold}</code></pre>
					{:else}
						<pre class="code-box"><code>{mermaidDiagram}</code></pre>
					{/if}
				</div>

				<div class="modal-footer">
					<button
						type="button"
						class="btn-cancel"
						onclick={() => {
							const text =
								exportCodeTab === 'docker'
									? dockerComposeScaffold
									: exportCodeTab === 'pulumi'
									? pulumiScaffold
									: exportCodeTab === 'terraform'
									? terraformScaffold
									: mermaidDiagram;
							navigator.clipboard.writeText(text);
							toast.success('Kode disalin ke clipboard!');
						}}
					>
						📋 Salin Kode
					</button>
					<button type="button" class="btn-generate" onclick={() => (showExportCodeModal = false)}>
						Selesai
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
		gap: 0.75rem;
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
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.collab-badge {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.3rem 0.55rem;
		background: #f1ede4;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		color: #1e3a5f;
	}
	.collab-dot {
		width: 6px;
		height: 6px;
		border-radius: 50%;
		background: #2d7a4f;
		animation: pulse 1.8s infinite;
	}

	@keyframes pulse {
		0%, 100% { opacity: 1; }
		50% { opacity: 0.4; }
	}

	.btn-sec-audit {
		font-size: 0.8rem;
		font-weight: 700;
		padding: 0.4rem 0.7rem;
		border: 1px solid;
		border-radius: 4px;
		cursor: pointer;
	}

	.btn-top.drill-btn {
		background: #fee2e2;
		color: #a63d40;
		border-color: #fca5a5;
		font-weight: 700;
	}
	.btn-top.drill-btn.pulsing {
		animation: pulse 1s infinite;
	}

	.btn-top.zip-btn {
		background: #f0fdf4;
		color: #2d7a4f;
		border-color: #86efac;
		font-weight: 700;
	}

	.btn-top.defense-btn {
		background: #f5f3ff;
		color: #7c3aed;
		border-color: #c4b5fd;
		font-weight: 700;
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
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.6rem;
		border: 1px solid #ded8cc;
		background: #ffffff;
		border-radius: 4px;
		color: #1e3a5f;
		cursor: pointer;
		white-space: nowrap;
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

	/* Incident Active Banner */
	.incident-active-banner {
		display: flex;
		align-items: center;
		justify-content: space-between;
		background: #fee2e2;
		border-bottom: 2px solid #a63d40;
		padding: 0.5rem 1.25rem;
		z-index: 45;
		gap: 1rem;
	}
	.banner-left {
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}
	.incident-flashing-dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
		background: #a63d40;
		animation: pulse 0.8s infinite;
	}
	.incident-tag {
		font-size: 0.8rem;
		font-weight: 800;
		color: #a63d40;
	}
	.incident-brief {
		font-size: 0.78rem;
		color: #7f1d1d;
	}
	.banner-right {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}
	.btn-verify-incident {
		font-size: 0.78rem;
		font-weight: 800;
		padding: 0.35rem 0.75rem;
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-verify-incident:hover {
		background: #246340;
	}
	.btn-abort-incident {
		font-size: 0.75rem;
		padding: 0.35rem 0.65rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		cursor: pointer;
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

	/* Workspace Flex Container for Canvas & Challenge Sidebar */
	.whiteboard-workspace-container {
		display: flex;
		flex-direction: row;
		flex: 1;
		width: 100%;
		height: calc(100vh - 115px);
		position: relative;
		overflow: hidden;
	}

	/* Challenge Sidebar Column (Paperdraw Style) */
	.challenge-sidebar-column {
		width: 380px;
		min-width: 350px;
		max-width: 420px;
		height: 100%;
		background: #ffffff;
		border-right: 1px solid #ded8cc;
		overflow-y: auto;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1.1rem;
		z-index: 20;
		box-shadow: 2px 0 8px rgba(15, 23, 42, 0.04);
	}

	.ch-badge-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}
	.ch-flame {
		font-size: 1.4rem;
	}
	.ch-badge {
		font-size: 0.68rem;
		font-weight: 800;
		letter-spacing: 0.08em;
		background: #2d7a4f;
		color: #ffffff;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
	}
	.ch-title {
		font-size: 1.25rem;
		font-weight: 800;
		color: #0f172a;
		margin: 0;
		line-height: 1.3;
	}

	.ch-selector-wrap {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}
	.ch-lbl {
		font-size: 0.68rem;
		font-weight: 700;
		color: #64748b;
		letter-spacing: 0.05em;
	}
	.ch-dropdown {
		padding: 0.45rem 0.65rem;
		border-radius: 6px;
		border: 1px solid #cbd5e1;
		font-size: 0.85rem;
		font-weight: 600;
		color: #0f172a;
		background: #f8fafc;
	}

	.ch-desc-box p {
		font-size: 0.86rem;
		line-height: 1.5;
		color: #334155;
		margin: 0;
	}

	.ch-req-section {
		display: flex;
		flex-direction: column;
		gap: 0.65rem;
	}
	.req-heading {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.08em;
	}
	.req-card {
		background: #fdfdfd;
		border: 1px solid #e2e8f0;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}
	.req-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #0f172a;
	}
	.req-desc {
		font-size: 0.76rem;
		color: #64748b;
		margin: 0;
		line-height: 1.35;
	}

	.btn-toggle-link {
		background: none;
		border: none;
		color: #1e3a5f;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
		text-align: left;
		padding: 0;
	}
	.btn-toggle-link:hover {
		text-decoration: underline;
	}
	.ch-hints-list {
		margin: 0.4rem 0 0 1rem;
		padding: 0;
		font-size: 0.78rem;
		color: #475569;
		line-height: 1.45;
	}
	.ch-sol-content {
		margin-top: 0.4rem;
		padding: 0.6rem 0.75rem;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		border-radius: 6px;
		font-size: 0.78rem;
		color: #166534;
		line-height: 1.4;
	}

	.ch-simulate-card {
		margin-top: auto;
		padding-top: 0.75rem;
		border-top: 1px solid #e2e8f0;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}
	.btn-ch-simulate {
		width: 100%;
		padding: 0.75rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 8px;
		font-weight: 800;
		font-size: 0.88rem;
		letter-spacing: 0.04em;
		cursor: pointer;
		transition: all 0.15s ease;
	}
	.btn-ch-simulate:hover:not(:disabled) {
		background: #162a45;
		transform: translateY(-1px);
	}
	.btn-ch-simulate:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}
	.ch-sim-sub {
		font-size: 0.72rem;
		color: #64748b;
		text-align: center;
	}

	.ch-result-ribbon {
		border-radius: 6px;
		padding: 0.65rem 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}
	.ribbon-pass {
		background: #f0fdf4;
		border: 1px solid #86efac;
	}
	.ribbon-fail {
		background: #fef2f2;
		border: 1px solid #fecaca;
	}
	.status-text {
		font-size: 0.85rem;
		font-weight: 800;
	}
	.text-green {
		color: #166534;
	}
	.text-red {
		color: #991b1b;
	}
	.res-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		font-size: 0.75rem;
		gap: 0.25rem;
		color: #334155;
	}
	.ch-fail-box {
		padding: 0.6rem 0.75rem;
		background: #fef2f2;
		border: 1px solid #f87171;
		border-radius: 6px;
	}
	.fail-head {
		font-size: 0.75rem;
		color: #991b1b;
		display: block;
		margin-bottom: 0.25rem;
	}
	.fail-list {
		margin: 0;
		padding-left: 1rem;
		font-size: 0.72rem;
		color: #7f1d1d;
		line-height: 1.35;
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
		stroke-width: 6;
	}
	.arch-wire {
		fill: none;
		transition: stroke 0.3s;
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

	/* Multiplayer Peer Cursor */
	.peer-cursor {
		position: absolute;
		pointer-events: none;
		display: flex;
		flex-direction: column;
		align-items: flex-start;
		transform: translate(-2px, -2px);
		z-index: 99;
		transition: left 0.08s linear, top 0.08s linear;
	}
	.peer-badge {
		font-size: 0.65rem;
		font-weight: 700;
		color: #ffffff;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
		margin-top: 2px;
		white-space: nowrap;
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
	.node-card.type-security {
		border-left: 4px solid #a63d40;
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

	/* Queue Buffer Saturation Bar */
	.queue-buffer-bar {
		margin-top: 0.45rem;
		padding-top: 0.35rem;
		border-top: 1px dashed #ded8cc;
	}
	.queue-buffer-label {
		display: flex;
		justify-content: space-between;
		font-size: 0.65rem;
		color: #64748b;
		margin-bottom: 0.2rem;
	}
	.buffer-track {
		height: 4px;
		background: #e2e8f0;
		border-radius: 2px;
		overflow: hidden;
	}
	.buffer-fill {
		height: 100%;
		transition: width 0.3s, background-color 0.3s;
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

	.modal-content.sec-modal,
	.modal-content.code-modal,
	.modal-content.cost-modal,
	.modal-content.drills-modal,
	.modal-content.defense-modal,
	.modal-content.postmortem-modal {
		width: 760px;
		max-height: 85vh;
		display: flex;
		flex-direction: column;
	}

	.pm-meta-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.75rem;
		margin-bottom: 1.25rem;
	}

	.pm-meta-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.pm-meta-card .lbl {
		font-size: 0.68rem;
		color: #555;
		letter-spacing: 0.05em;
	}

	.pm-meta-card .val {
		font-size: 0.95rem;
		font-weight: 800;
	}

	.pm-section {
		margin-bottom: 1.25rem;
	}

	.pm-sec-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem 0;
	}

	.pm-sec-text {
		font-size: 0.88rem;
		color: #333;
		line-height: 1.5;
		margin: 0;
	}

	.pm-timeline {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		background: #fdfdfd;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
	}

	.pm-timeline-row {
		display: flex;
		align-items: baseline;
		gap: 1rem;
		font-size: 0.85rem;
	}

	.pm-t-time {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		min-width: 75px;
	}

	.pm-t-event {
		color: #333;
	}

	.pm-action-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		font-size: 0.85rem;
		color: #333;
	}

	.pm-action-list li {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.check-box {
		color: #2d7a4f;
		font-weight: bold;
	}

	.btn-copy-pm {
		background: #1e3a5f;
		color: #fff;
		border: none;
		border-radius: 6px;
		padding: 0.5rem 1rem;
		font-weight: 700;
		font-size: 0.85rem;
		cursor: pointer;
	}
	.btn-copy-pm:hover {
		background: #142840;
	}

	.sec-header {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.sec-score-badge {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		width: 54px;
		height: 54px;
		border-radius: 8px;
		flex-shrink: 0;
	}
	.sec-score-badge .score-num {
		font-size: 1.1rem;
		font-weight: 800;
		line-height: 1;
	}
	.sec-score-badge .grade-letter {
		font-size: 0.7rem;
		font-weight: 700;
	}

	.sec-findings-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		overflow-y: auto;
		max-height: 55vh;
		padding-right: 0.25rem;
	}

	.finding-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		background: #ffffff;
	}
	.finding-card.critical {
		border-color: #fca5a5;
		background: #fef2f2;
	}
	.finding-card.warning {
		border-color: #fde68a;
		background: #fffbeb;
	}
	.finding-card.pass {
		border-color: #bbf7d0;
		background: #f0fdf4;
	}

	.finding-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}

	.finding-top h4 {
		margin: 0;
		font-size: 0.88rem;
		font-weight: 700;
	}

	.finding-badge {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.finding-badge.critical {
		background: #a63d40;
		color: #ffffff;
	}
	.finding-badge.warning {
		background: #b8860b;
		color: #ffffff;
	}
	.finding-badge.pass {
		background: #2d7a4f;
		color: #ffffff;
	}

	.finding-desc {
		font-size: 0.8rem;
		color: #334155;
		margin: 0 0 0.5rem 0;
	}

	.finding-action-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		font-size: 0.75rem;
		gap: 0.5rem;
	}

	.btn-autofix {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.25rem 0.6rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-autofix:hover {
		background: #152942;
	}

	/* Cost & Carbon Styles */
	.cost-stat-cards {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.75rem;
		margin-bottom: 1rem;
	}
	.cost-stat-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		background: #ffffff;
		display: flex;
		flex-direction: column;
	}
	.cost-stat-card.savings {
		background: #f0fdf4;
		border-color: #86efac;
	}
	.stat-provider {
		font-size: 0.7rem;
		font-weight: 700;
		color: #64748b;
	}
	.stat-amount {
		font-size: 1.3rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0;
	}
	.stat-amount.green {
		color: #2d7a4f;
	}
	.stat-amount small {
		font-size: 0.75rem;
		font-weight: 500;
		color: #64748b;
	}
	.stat-sub {
		font-size: 0.68rem;
		color: #64748b;
	}
	.stat-sub.green {
		color: #2d7a4f;
		font-weight: 700;
	}

	.cost-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
		margin-top: 0.5rem;
	}
	.cost-table th {
		background: #f1ede4;
		padding: 0.45rem 0.6rem;
		text-align: left;
		border: 1px solid #ded8cc;
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
	}
	.cost-table td {
		padding: 0.45rem 0.6rem;
		border: 1px solid #ded8cc;
	}
	.cost-table td.num {
		text-align: right;
		font-family: monospace;
	}
	.cost-table td.green {
		color: #2d7a4f;
		font-weight: 700;
	}

	/* Drills List */
	.drills-list {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		overflow-y: auto;
		max-height: 55vh;
	}
	.drill-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		background: #ffffff;
	}
	.drill-header {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}
	.drill-badge {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		background: #dcfce7;
		color: #2d7a4f;
		border-radius: 4px;
	}
	.drill-header h4 {
		margin: 0;
		font-size: 0.95rem;
		font-weight: 700;
	}
	.drill-brief {
		font-size: 0.8rem;
		color: #334155;
		margin: 0 0 0.5rem 0;
	}
	.drill-symptoms {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		align-items: center;
		margin-bottom: 0.6rem;
	}
	.symp-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: #64748b;
	}
	.symp-tag {
		font-size: 0.68rem;
		background: #fee2e2;
		color: #a63d40;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.drill-action-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		border-top: 1px dashed #ded8cc;
		padding-top: 0.5rem;
		gap: 0.5rem;
	}
	.drill-hint {
		font-size: 0.75rem;
		color: #475569;
	}
	.btn-trigger-drill {
		font-size: 0.78rem;
		font-weight: 800;
		padding: 0.35rem 0.75rem;
		background: #a63d40;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}

	/* Defense Modal Styles */
	.defense-intro-box {
		padding: 1rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
	}
	.defense-intro-box h4 {
		margin: 0 0 0.5rem 0;
		color: #1e3a5f;
	}
	.defense-intro-box p {
		font-size: 0.85rem;
		line-height: 1.5;
		margin: 0 0 0.75rem 0;
	}
	.defense-intro-box ul {
		margin: 0 0 1.25rem 1.25rem;
		font-size: 0.82rem;
		color: #334155;
	}
	.defense-launch-wrap {
		display: flex;
		justify-content: center;
	}

	.defense-questions-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		overflow-y: auto;
		max-height: 55vh;
	}
	.defense-q-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		background: #ffffff;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}
	.q-header {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}
	.q-badge {
		font-size: 0.65rem;
		font-weight: 800;
		color: #7c3aed;
		text-transform: uppercase;
	}
	.q-header h4 {
		margin: 0;
		font-size: 0.9rem;
		color: #1e3a5f;
	}
	.q-hint {
		font-size: 0.72rem;
		color: #64748b;
		margin: 0;
	}

	.evaluating-state {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		padding: 3rem 1rem;
		text-align: center;
	}
	.eval-spinner {
		width: 36px;
		height: 36px;
		border: 3px solid #e2e8f0;
		border-top-color: #1e3a5f;
		border-radius: 50%;
		animation: spin 0.8s linear infinite;
		margin-bottom: 1rem;
	}
	@keyframes spin {
		to { transform: rotate(360deg); }
	}

	.defense-result-box {
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	.result-score-header {
		display: flex;
		align-items: center;
		gap: 1.25rem;
	}
	.result-score-circle {
		width: 72px;
		height: 72px;
		border-radius: 50%;
		border: 4px solid #a63d40;
		background: #fee2e2;
		color: #a63d40;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		font-weight: 800;
	}
	.result-score-circle.pass {
		border-color: #2d7a4f;
		background: #dcfce7;
		color: #2d7a4f;
	}
	.score-val {
		font-size: 1.4rem;
		line-height: 1;
	}
	.score-max {
		font-size: 0.65rem;
		color: #64748b;
	}
	.verdict-tag {
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
		display: inline-block;
		margin-bottom: 0.2rem;
	}
	.verdict-tag.pass {
		background: #dcfce7;
		color: #2d7a4f;
	}
	.verdict-tag.conditional,
	.verdict-tag.reject {
		background: #fee2e2;
		color: #a63d40;
	}
	.reward-xp-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #b45309;
		background: #fef3c7;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
		display: inline-block;
	}
	.feedback-text {
		font-size: 0.85rem;
		line-height: 1.5;
		color: #334155;
		margin: 0;
	}
	.strengths-weaknesses {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}
	.sw-col h5 {
		margin: 0 0 0.35rem 0;
		font-size: 0.8rem;
		color: #1e3a5f;
	}
	.sw-col ul {
		margin: 0;
		padding-left: 1.1rem;
		font-size: 0.75rem;
		color: #475569;
	}

	/* Code Exporter Tabs & Box */
	.code-tab-bar {
		display: flex;
		gap: 0.4rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.5rem;
		margin-top: 0.75rem;
	}

	.code-tab {
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.4rem 0.75rem;
		border: 1px solid transparent;
		background: transparent;
		cursor: pointer;
		border-radius: 4px;
		color: #64748b;
	}
	.code-tab.active {
		background: #f1ede4;
		border-color: #ded8cc;
		color: #1e3a5f;
		font-weight: 700;
	}

	.code-box {
		background: #0f172a;
		color: #f8fafc;
		padding: 1rem;
		border-radius: 6px;
		font-family: 'JetBrains Mono', 'Fira Code', monospace;
		font-size: 0.8rem;
		line-height: 1.5;
		overflow-x: auto;
		max-height: 50vh;
		margin: 0;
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
