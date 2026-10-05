<script lang="ts">
	import { fade, scale } from 'svelte/transition';
	import { browser } from '$app/environment';
	import { goto } from '$app/navigation';

	interface PaletteItem {
		id: string;
		title: string;
		description: string;
		href: string;
		category: 'Modules' | 'Exercises' | 'Quizzes' | 'Pages' | 'Admin' | 'Instructor';
		keywords: string;
		icon: string;
	}

	let {
		show = false,
		onclose,
	}: {
		show?: boolean;
		onclose?: () => void;
	} = $props();

	let query = $state('');
	let selectedIndex = $state(0);
	let inputEl: HTMLInputElement | undefined = $state();

	// Focus input when opened
	$effect(() => {
		if (show && browser) {
			requestAnimationFrame(() => {
				inputEl?.focus();
			});
		} else if (!show) {
			query = '';
			selectedIndex = 0;
		}
	});

	const pages: PaletteItem[] = [
		{ id: 'arch-challenge', title: 'Interactive System Design Challenge', description: 'Tantangan arsitektur Paperdraw (The Hug of Death, Flash Sale, DDoS Flood)', href: '/whiteboard?mode=challenge', category: 'Pages', keywords: 'system design challenge paperdraw hug of death architecture simulation topology whiteboard', icon: '🔥' },
		{ id: 'tracks', title: 'Career Tracks Hub', description: 'Jalur karir terpandu & arsitektur roadmaps', href: '/tracks', category: 'Pages', keywords: 'career tracks roadmap backend data sre ai path', icon: '🗺️' },
		{ id: 'daily-missions', title: "Today's Mission Companion", description: 'Misi deliberate practice harian, streak & XP bonus', href: '/tracks/missions', category: 'Pages', keywords: 'daily missions quest streak deliberate practice focus today', icon: '🎯' },
		{ id: 'dashboard', title: 'Dashboard', description: 'Halaman utama', href: '/', category: 'Pages', keywords: 'home beranda dashboard main', icon: '🏠' },
		{ id: 'catalog', title: 'Catalog', description: 'Jelajahi kursus & modul', href: '/catalog', category: 'Modules', keywords: 'catalog courses kursus modul belajar materi', icon: '📚' },
		{ id: 'path', title: 'Learning Path', description: 'Learning path & roadmap', href: '/path', category: 'Modules', keywords: 'path roadmap learning jalur belajar', icon: '🗺️' },
		{ id: 'progress', title: 'Progress', description: 'Progress & kemajuan belajar', href: '/progress', category: 'Modules', keywords: 'progress perkembangan kemajuan', icon: '📈' },
		{ id: 'planner', title: 'Planner', description: 'Kalender & jadwal belajar', href: '/planner', category: 'Pages', keywords: 'planner kalender schedule jadwal', icon: '📅' },
		{ id: 'announcements', title: 'Announcements', description: 'Pengumuman & pesan', href: '/announcements', category: 'Pages', keywords: 'announcements pengumuman messages broadcast info', icon: '📢' },
		{ id: 'search', title: 'Search', description: 'Cari semua materi', href: '/search', category: 'Pages', keywords: 'search cari pencarian find lookup', icon: '🔍' },
		{ id: 'tutor', title: 'AI Tutor', description: 'Tanya jawab dengan AI', href: '/tutor', category: 'Pages', keywords: 'tutor ai tanya jawab bantuan bot', icon: '🤖' },
		{ id: 'flashcards', title: 'Flashcards', description: 'Kartu belajar interaktif', href: '/flashcards', category: 'Quizzes', keywords: 'flashcards kartu quiz kuis hafalan', icon: '🃏' },
		{ id: 'exercises', title: 'Exercises', description: 'Latihan coding', href: '/exercises', category: 'Exercises', keywords: 'exercises latihan coding programming tugas', icon: '💻' },
		{ id: 'challenges', title: 'Challenges', description: 'Tantangan coding', href: '/challenges', category: 'Exercises', keywords: 'challenges tantangan coding lomba', icon: '🏆' },
		{ id: 'mini-projects', title: 'Mini Projects', description: 'Mini proyek praktik', href: '/mini-projects', category: 'Exercises', keywords: 'mini projects proyek kecil praktik', icon: '📦' },
		{ id: 'projects', title: 'Projects', description: 'Proyek portofolio', href: '/projects', category: 'Exercises', keywords: 'projects proyek portofolio final nextwork labs hands on', icon: '🚀' },
		{ id: 'security-auditor', title: 'Cloud Security Auditor', description: 'Audit Dockerfile, Terraform, K8s, IAM', href: '/tools/security-auditor', category: 'Exercises', keywords: 'security auditor docker terraform iac k8s iam audit', icon: '🛡️' },
		{ id: 'network-calculator', title: 'VPC Subnet & Network Planner', description: 'Kalkulator CIDR IPv4, partisi 3-tier VPC & ReDoS scanner', href: '/tools/network-calculator', category: 'Exercises', keywords: 'network cidr subnet vpc ip terraform redos', icon: '🌐' },
		{ id: 'cron-visualizer', title: 'Cron & Backoff Simulator', description: 'Visualisasi jadwal cron multi-timezone & kurva retry Full Jitter', href: '/tools/cron-visualizer', category: 'Exercises', keywords: 'cron schedule scheduler jitter backoff retry distributed', icon: '⏱️' },
		{ id: 'flashcards-arch', title: 'System Design Flashcards', description: 'Active recall konsep arsitektur skala besar (Consistent Hash, Saga, Raft)', href: '/practice/flashcards-arch', category: 'Exercises', keywords: 'flashcards system design architecture consistent hashing saga raft bloom filter', icon: '🧠' },
		{ id: 'shell-validator', title: 'Shell Linter & Devcontainer', description: 'Audit skrip shell & scaffold production devcontainer', href: '/tools/shell-validator', category: 'Exercises', keywords: 'shell bash posix linter devcontainer dockerfile scaffold', icon: '🐚' },
		{ id: 'cloud-cost', title: 'Cloud Sizing & FinOps Calculator', description: 'Estimasi biaya multi-cloud (AWS vs Cloudflare vs GCP vs Hetzner) & Egress shock', href: '/tools/cloud-cost', category: 'Exercises', keywords: 'cloud cost finops aws cloudflare hetzner sizing pricing egress', icon: '💰' },
		{ id: 'git-visualizer', title: 'Interactive Git DAG Simulator', description: 'Visualisasi graph commit Git, rebase linear & 3-way merge conflict resolver', href: '/practice/git-visualizer', category: 'Exercises', keywords: 'git dag commit branch merge rebase conflict cherry pick', icon: '🌿' },
		{ id: 'trace-analyzer', title: 'OpenTelemetry Trace Waterfall', description: 'Analisis span latency microservices, N+1 query detection & critical path', href: '/tools/trace-analyzer', category: 'Exercises', keywords: 'trace tracing opentelemetry jaeger zipkin latency waterfall bottleneck', icon: '⏱️' },
		{ id: 'dns-lookup', title: 'DNS & SSL Inspector', description: 'Resolusi DNS DoH 1.1.1.1, propagasi global PoP & audit handshake TLS 1.3', href: '/tools/dns-lookup', category: 'Exercises', keywords: 'dns doh domain ssl tls certificate https doh dig lookup', icon: '🌐' },
		{ id: 'event-bus', title: 'Event Bus & DLQ Simulator', description: 'Simulasi Kafka partition hashing, consumer group lag & Dead Letter Queue', href: '/tools/event-bus', category: 'Exercises', keywords: 'kafka event bus partition dlq dead letter queue streaming consumer lag', icon: '⚡' },
		{ id: 'token-inspector', title: 'OAuth 2.0 PKCE & JWT Playground', description: 'Decode JWT claims, audit alg none attack & simulasi flow PKCE', href: '/tools/token-inspector', category: 'Exercises', keywords: 'jwt oauth pkce token auth decode security rfc7519 verify', icon: '🔐' },
		{ id: 'protocol-lab', title: 'HTTP/1.1 vs H2 vs QUIC Lab', description: 'Komparasi multiplexing, TCP HoL blocking vs HTTP/3 QUIC & WebSocket vs SSE', href: '/tools/protocol-lab', category: 'Exercises', keywords: 'http2 http3 quic udp tcp hol blocking websocket sse streaming protocol', icon: '🚀' },
		{ id: 'pipeline-builder', title: 'CI/CD Pipeline Hardener', description: 'Scaffold GitHub Actions dengan commit SHA pinning & Trivy scan', href: '/tools/pipeline-builder', category: 'Exercises', keywords: 'github actions cicd pipeline devops harden security trivy buildx', icon: '🛡️' },
		{ id: 'rate-limiter', title: 'Rate Limiter & Token Bucket', description: 'Simulasi Token Bucket, Leaky Bucket, Sliding Window & HTTP 429 Retry-After', href: '/tools/rate-limiter', category: 'Exercises', keywords: 'rate limit limiter token bucket leaky fixed sliding window 429 throttle', icon: '🚦' },
		{ id: 'cache-simulator', title: 'Cache & Stampede Simulator', description: 'Simulasi LRU/LFU cache eviksi & mitigasi thundering herd (Singleflight)', href: '/tools/cache-simulator', category: 'Exercises', keywords: 'cache stampede dog piling lru lfu singleflight xfetch redis eviction', icon: '💾' },
		{ id: 'sharding-visualizer', title: 'DB Sharding & Consistent Hashing', description: 'Visualisasi Consistent Hash Ring, Virtual Nodes & mitigasi Modulo N', href: '/tools/sharding-visualizer', category: 'Exercises', keywords: 'sharding consistent hashing ring vnodes database partition scale', icon: '☸️' },
		{ id: 'slo-calculator', title: 'SRE Error Budget & SLO Calculator', description: 'Kalkulasi downtime 99.9% SLO, multi-burn rate alerts & deployment freeze', href: '/tools/slo-calculator', category: 'Exercises', keywords: 'sre slo sli error budget burn rate downtime availability pagerduty', icon: '📊' },
		{ id: 'mtls-simulator', title: 'mTLS & Zero-Trust Simulator', description: 'Simulasi handshake TLS 1.3 dua arah, verifikasi x509 & audit sertifikat expired/revoked', href: '/tools/mtls-simulator', category: 'Exercises', keywords: 'mtls tls ssl zerotrust certificates x509 handshake security ocsp', icon: '🔐' },
		{ id: 'db-pool-simulator', title: 'DB Connection Pool Simulator', description: 'Kalkulasi HikariCP pool size, antrean thread & deteksi connection leak', href: '/tools/db-pool-simulator', category: 'Exercises', keywords: 'hikaricp connection pool pgbouncer postgres saturation timeout leak database', icon: '💾' },
		{ id: 'regex-lab', title: 'ReDoS & Backtracking Lab', description: 'Audit catastrophic backtracking O(2^n) & rewrite regex aman O(n) linear', href: '/tools/regex-lab', category: 'Exercises', keywords: 'regex redos catastrophic backtracking exponential dfa nfa security', icon: '⚡' },
		{ id: 'cdn-headers', title: 'Edge CDN & Cache-Control Lab', description: 'Komposisi header RFC 9111, stale-while-revalidate & mitigasi origin 502', href: '/tools/cdn-headers', category: 'Exercises', keywords: 'cdn cache control s-maxage stale-while-revalidate stale-if-error cloudflare edge', icon: '🌐' },
		{ id: 'circuit-breaker', title: 'Circuit Breaker & Cascading Failure Lab', description: 'Simulasi state Closed/Open/Half-Open & Bulkhead Isolation', href: '/tools/circuit-breaker', category: 'Exercises', keywords: 'circuit breaker resilience bulkhead cascading failure open closed half-open timeout', icon: '⚡' },
		{ id: 'distributed-lock', title: 'Distributed Lock & Redlock Consensus', description: 'Algoritma Redlock Quorum 3/5, GC pause & Fencing Token', href: '/tools/distributed-lock', category: 'Exercises', keywords: 'distributed lock redlock redis quorum fencing token consensus split brain', icon: '🔒' },
		{ id: 'bloom-filter', title: 'Bloom Filter & Cache Penetration Sandbox', description: 'Bit vector probabilitas, pencegahan cache penetration & kalkulasi P(False Positive)', href: '/tools/bloom-filter', category: 'Exercises', keywords: 'bloom filter probabilistic hash cache penetration false positive bit array', icon: '🔍' },
		{ id: 'csp-evaluator', title: 'CSP & CORS Preflight Security Hardener', description: 'Audit Content Security Policy anti-XSS & validasi CORS OPTIONS preflight', href: '/tools/csp-evaluator', category: 'Exercises', keywords: 'csp cors preflight xss nonce owasp security access-control header', icon: '🛡️' },
		{ id: 'raft-simulator', title: 'Raft Consensus & Leader Election', description: 'Simulasi Leader Election, Quorum 3/5, Term increment & log replication', href: '/tools/raft-simulator', category: 'Exercises', keywords: 'raft consensus leader election term log replication distributed etcd k8s', icon: '☸️' },
		{ id: 'db-isolation', title: 'Database Isolation & Anomaly Sandbox', description: 'Uji Dirty Read, Non-Repeatable Read, Phantom Read & Write Skew di 4 level ANSI SQL', href: '/tools/db-isolation', category: 'Exercises', keywords: 'database isolation dirty read phantom read write skew serializable repeatable read mvcc', icon: '🛡️' },
		{ id: 'saga-orchestrator', title: 'Saga Pattern & Distributed Tx Coordinator', description: 'Forward transactions & compensating rollback otomatis antar-microservices', href: '/tools/saga-orchestrator', category: 'Exercises', keywords: 'saga pattern distributed transactions orchestrator choreography compensation rollback microservices', icon: '🔄' },
		{ id: 'chaos-lab', title: 'Chaos Engineering & Fault Injection Lab', description: 'Injeksi latency jitter, packet loss & CPU saturation untuk mengukur MTTR dan steady state', href: '/tools/chaos-lab', category: 'Exercises', keywords: 'chaos engineering monkey fault injection latency packet drop resilience mttr game day', icon: '🐒' },
		{ id: 'money-temporal-lab', title: 'Money, Precision & Temporal Inspector', description: 'IEEE 754 bug, Minor Units, Banker\'s Rounding, Multi-currency Intl & TIMESTAMPTZ vs Epoch ms', href: '/tools/money-temporal-lab', category: 'Exercises', keywords: 'money floating point currency cents minor units bankers rounding intl localization timestamptz epoch ms iso 8601', icon: '⚖️' },
		{ id: 'db-scale-architect', title: 'DB Scale, HA & ID Strategy Architect', description: 'BigInt vs UUIDv7 vs Snowflake, Patroni HA LSN failover, STONITH & PgBouncer', href: '/tools/db-scale-architect', category: 'Exercises', keywords: 'sharding replication master slave failover lsn patroni etcd pgbouncer pgbouncer connection pool uuidv7 snowflake cqrs stonith split brain', icon: '🐘' },
		{ id: 'algo-arena', title: 'NeetCode / AlgoArena DSA Runner', description: 'Latihan DSA NeetCode 150, Big-O Complexity, in-browser runner & tracking progress D1', href: '/tools/algo-arena', category: 'Exercises', keywords: 'neetcode leetcode dsa algo arena algorithms data structures two sum lru sliding window stack heap', icon: '⚔️' },
		{ id: 'oauth-lab', title: 'OAuth 2.0, OIDC & PKCE Security Lab', description: 'Simulasi SPA Auth Code PKCE S256, State Anti-CSRF & JWT exploit sandbox', href: '/tools/oauth-lab', category: 'Exercises', keywords: 'oauth oidc pkce code challenge verifier s256 csrf jwt access token id token security', icon: '🔐' },
		{ id: 'db-migration-lab', title: 'Zero-Downtime DB Migration Lab', description: 'Expand & Contract 5-phase pipeline, dual writing & throttled async backfill', href: '/tools/db-migration-lab', category: 'Exercises', keywords: 'database migration zero downtime expand contract backfill alter table lock dual write', icon: '📦' },
		{ id: 'webhook-engine', title: 'Webhook Delivery Engine & DLQ', description: 'HMAC-SHA256 signature, Exponential Backoff Full Jitter & Dead Letter Queue redrive', href: '/tools/webhook-engine', category: 'Exercises', keywords: 'webhook hmac sha256 stripe github signature retry exponential backoff jitter dlq dead letter queue', icon: '📬' },
		{ id: 'transactional-outbox', title: 'Transactional Outbox & CDC (Debezium)', description: 'Eliminasi Dual-Write Hazard, Postgres WAL pgoutput tailing & Idempotent Consumer', href: '/tools/transactional-outbox', category: 'Exercises', keywords: 'transactional outbox cdc debezium wal pgoutput dual write kafka events idempotency', icon: '📨' },
		{ id: 'realtime-scale', title: 'Real-Time C10K/C1M Socket Scaler', description: 'Kapasitas 1M WebSockets, kernel tcp_rmem tuning, ulimit -n, Redis PubSub & Zombie Reaper', href: '/tools/realtime-scale', category: 'Exercises', keywords: 'c10k c1m websocket socket realtime pubsub redis epoll ulimit heartbeat reaper', icon: '⚡' },
		{ id: 'search-indexer', title: 'Storage Engine: LSM-Tree & Inverted Index', description: 'Write path MemTable, SSTables, Leveled Compaction vs B-Tree & Lucene BM25 scoring', href: '/tools/search-indexer', category: 'Exercises', keywords: 'lsm tree memtable sstable compaction rocksdb cassandra inverted index lucene bm25 search', icon: '🔍' },
		{ id: 'geo-routing', title: 'Geo-Routing, Anycast BGP & GSLB Lab', description: 'Anycast BGP vs GeoDNS EDNS, global latency routing & submarine cable failover', href: '/tools/geo-routing', category: 'Exercises', keywords: 'anycast bgp geodns edns gslb multi-region failover latency routing cloudflare', icon: '🌍' },
		{ id: 'consistent-hashing', title: 'Consistent Hashing & Dynamo Ring', description: 'Hash ring 0..2^32-1, vnodes & zero cache avalanche pada crash/join', href: '/tools/consistent-hashing', category: 'Exercises', keywords: 'consistent hashing dynamo ring vnodes cache avalanche sharding murmurhash', icon: '⚖️' },
		{ id: 'columnar-engine', title: 'Columnar Engine & Vectorized OLAP', description: 'Row vs Column store, Parquet, RLE & Dictionary encoding, SIMD execution', href: '/tools/columnar-engine', category: 'Exercises', keywords: 'columnar engine olap clickhouse parquet rle dictionary simd vectorized duckdb', icon: '🧊' },
		{ id: 'ddos-shield', title: 'L7 DDoS Shield & TLS Fingerprinting', description: 'JA3/JA4 fingerprinting, HTTP/2 Rapid Reset & WAF challenge ladder', href: '/tools/ddos-shield', category: 'Exercises', keywords: 'ddos l7 ja3 tls fingerprint botnet waf rapid reset cve-2023-44487 rate limit', icon: '🛡️' },
		{ id: 'service-mesh', title: 'Envoy Service Mesh & Canary Split', description: 'Canary weighted routing, Envoy outlier detection auto-rollback & W3C traceparent', href: '/tools/service-mesh', category: 'Exercises', keywords: 'service mesh envoy sidecar canary traffic split outlier detection rollback traceparent', icon: '🕸️' },
		{ id: 'data-pipeline-studio', title: 'Data Pipeline & Stream Processing Studio', description: 'Airflow DAG orchestrator, Flink windowing watermark, Avro schema evolution & dbt quality gate', href: '/tools/data-pipeline-studio', category: 'Exercises', keywords: 'data pipeline etl airflow dag flink streaming watermark avro schema evolution dbt great expectations', icon: '🏗️' },
		{ id: 'sql-sandbox', title: 'SQL Optimizer Sandbox', description: 'Query performance tuner & composite index advisor', href: '/tools/sql-sandbox', category: 'Exercises', keywords: 'sql optimizer index ddl query plan performance database', icon: '💾' },
		{ id: 'load-bench', title: 'API Load Benchmark', description: 'In-browser HTTP load testing & RPS analyzer', href: '/tools/load-bench', category: 'Exercises', keywords: 'load bench benchmark k6 autocannon stress testing rps latency', icon: '📊' },
		{ id: 'peer-reviews', title: 'Peer Review Exchange', description: 'Bedah arsitektur proyek & dapatkan XP', href: '/reviews/peer', category: 'Exercises', keywords: 'peer review teardown architecture critique exchange', icon: '🤝' },
		{ id: 'platform-status', title: 'Platform Status', description: 'Status ketersediaan & latensi edge real-time', href: '/status', category: 'Pages', keywords: 'status uptime health probe latensi cloudflare', icon: '🟢' },
		{ id: 'webhook-tester', title: 'Webhook Sandbox', description: 'Real-time HTTP & event payload inspector', href: '/tools/webhook-tester', category: 'Exercises', keywords: 'webhook sandbox test events http curl stripe github', icon: '⚡' },
		{ id: 'sre-drills', title: 'SRE Incident Simulator', description: 'Chaos engineering outage triage & post-mortem', href: '/drills', category: 'Exercises', keywords: 'sre drills incident chaos outage production troubleshooting', icon: '🚨' },
		{ id: 'weekly-challenge', title: 'Weekly Architecture Challenge', description: 'Tantangan desain sistem mingguan & AI evaluation', href: '/challenges/weekly', category: 'Exercises', keywords: 'weekly challenge architecture system design scale', icon: '🏛️' },
		{ id: 'arch-canvas', title: 'Architecture Canvas', description: 'Visual interactive cloud architecture builder', href: '/playground/canvas', category: 'Exercises', keywords: 'canvas architecture visual diagram cloud terraform', icon: '📐' },
		{ id: 'create-project', title: 'Create with AI', description: 'Rancang proyek kustom dengan AI', href: '/create', category: 'Exercises', keywords: 'create ai generator custom project nextwork buat proyek', icon: '✨' },
		{ id: 'explore-feed', title: 'Explore & Feed', description: 'Jelajahi track & Proof of Work komunitas', href: '/explore', category: 'Pages', keywords: 'explore feed learnlists proof of work komunitas show', icon: '🌐' },
		{ id: 'explore-learnlists', title: 'Explore LearnLists', description: 'Curated role roadmaps (Claude Second Brain, Cloud, AI, SRE)', href: '/explore/learnlists', category: 'Pages', keywords: 'explore learnlists roadmaps playlists claude second brain nextwork tracks', icon: '🗺️' },
		{ id: 'explore-talent', title: 'Recruiter Talent Directory', description: 'Verified builders with crypto-signed PoW & defense scores', href: '/explore/talent', category: 'Pages', keywords: 'talent recruiters hire candidates builders engineers defense scores verify', icon: '👥' },
		{ id: 'jobs-board', title: 'Jobs & Opportunities', description: 'Bursa kerja verified PoW & 1-click apply untuk builder', href: '/jobs', category: 'Pages', keywords: 'jobs karir lowongan hiring bursa kerja remote apply pow recruiter', icon: '💼' },
		{ id: 'pair-lobby', title: 'Pair Programming Lobby', description: 'Cari partner belajar & kolaborasi milestone sistem terdistribusi', href: '/lobby', category: 'Pages', keywords: 'lobby pair programming teman belajar study buddy kolaborasi room', icon: '🤝' },
		{ id: 'edge-bench', title: 'Live Edge Network Benchmark', description: 'Tes performa HTTP/3, RTT, jitter, and throughput edge', href: '/tools/edge-bench', category: 'Exercises', keywords: 'edge bench benchmark network ping rtt jitter latency quic http3', icon: '⚡' },
		{ id: 'arch-canvas', title: 'Edge Architecture Canvas', description: 'Visual node topology architect & Cloudflare systems linter', href: '/tools/arch-canvas', category: 'Exercises', keywords: 'arch architecture canvas diagram mermaid worker d1 kv r2 topology', icon: '📐' },
		{ id: 'take-home-sim', title: 'Take-Home Coding Challenge', description: 'Simulasi tes teknis bursa kerja & edge bug fixing runner', href: '/challenges/take-home', category: 'Exercises', keywords: 'challenge take-home test interview technical coding debugging', icon: '💻' },
		{ id: 'recruiter-ats', title: 'Recruiter Kanban ATS', description: 'Pipeline review pelamar kerja & verifikasi Proof of Work', href: '/recruiter/pipeline', category: 'Pages', keywords: 'recruiter ats kanban pipeline job applications interview hire', icon: '💼' },
		{ id: 'recruiter-search', title: 'Recruiter Talent Search & Shortlist', description: 'Pencarian kandidat tervalidasi PoW, defense score & export shortlist CSV', href: '/recruiter/search', category: 'Pages', keywords: 'recruiter search shortlist talent filter candidates defense csv ats', icon: '⭐' },
		{ id: 'sre-incident-drill', title: 'SRE Production Incident Drill', description: 'Live outage war room, triage actions & Post-Mortem SRE generator', href: '/drills/incident-drill', category: 'Exercises', keywords: 'drill sre incident outage war room post mortem triage logs p99 chaos', icon: '🚨' },
		{ id: 'pow-digest', title: 'Weekly PoW Community Digest', description: 'Buletin mingguan top Proof of Work & arsitektur terbaik', href: '/explore/digest', category: 'Pages', keywords: 'digest newsletter buletin weekly pow spotlight top builders', icon: '📰' },
		{ id: 'bash-terminal', title: 'Linux Bash Terminal Sandbox', description: 'Emulator Linux virtual, piping grep/awk & investigasi insiden SRE', href: '/tools/bash-terminal', category: 'Exercises', keywords: 'linux bash terminal cli shell grep awk chmod kill ps ubuntu devops sre', icon: '🖥️' },
		{ id: 'adr-generator', title: 'Architecture Decision Record (ADR) Studio', description: 'Standar MADR / Nygard format ADR, export markdown & Technical Dossier', href: '/tools/adr-generator', category: 'Exercises', keywords: 'adr architecture decision record nygard madr system design documentation', icon: '📑' },
		{ id: 'api-diff', title: 'OpenAPI Breaking Change Inspector', description: 'Deteksi kompatibilitas mundur REST API, SemVer bump & RFC 8594 Sunset Header', href: '/tools/api-diff', category: 'Exercises', keywords: 'openapi api diff breaking change semver backward compatibility schema swagger', icon: '⚡' },
		{ id: 'threat-model', title: 'STRIDE Threat Modeling Studio', description: 'Audit keamanan trust boundaries, kalkulator CVSS & mitigasi OWASP Top 10', href: '/tools/threat-model', category: 'Exercises', keywords: 'threat model stride owasp security sar cvss vulnerability attack breach', icon: '🛡️' },
		{ id: 'erd-studio', title: 'Database ERD Studio & DDL Planner', description: 'Desain visual skema tabel, normalisasi 3NF, index audit & migrasi zero-downtime', href: '/tools/erd-studio', category: 'Exercises', keywords: 'erd database schema postgres d1 mysql ddl migration foreign key table sql', icon: '🗄️' },
		{ id: 'latency-budget', title: 'Distributed Latency Budget & Waterfall', description: 'Critical path analysis, simulasi tail latency amplification & hedged requests', href: '/tools/latency-budget', category: 'Exercises', keywords: 'latency budget waterfall critical path p99 tail amplification hedged requests sla slo', icon: '⏱️' },
		{ id: 'feature-flags', title: 'Canary Rollout & Feature Flag Studio', description: 'Canary traffic split, consistent user hash, error watchdog & kill-switch 0ms', href: '/tools/feature-flags', category: 'Exercises', keywords: 'feature flags canary rollout launchdarkly unleash ab test killswitch sentry', icon: '🎛️' },
		{ id: 'git-flow', title: 'Interactive Git DAG & Merge Conflict Studio', description: 'Visual commit graph, interactive rebase, cherry-pick & 3-way conflict resolver', href: '/tools/git-flow', category: 'Exercises', keywords: 'git flow dag branch rebase cherry pick merge conflict head commit terminal git-flow', icon: '🌿' },
		{ id: 'stream-simulator', title: 'Distributed Event Stream & Kafka Simulator', description: 'Topic partitions, key hashing, consumer lag, rebalancing & Dead-Letter Queue (DLQ)', href: '/tools/stream-simulator', category: 'Exercises', keywords: 'kafka stream event driven partition consumer lag rebalance dlq dead letter poison pill', icon: '⚡' },
		{ id: 'admin-database', title: 'Admin: D1 Web SQL Console & Schema Inspector', description: 'Query SQL interaktif D1, schema explorer & visualizer tabel', href: '/admin/database', category: 'Admin', keywords: 'admin d1 sql database query console tables pragma schema', icon: '🗄️' },
		{ id: 'admin-health-probes', title: 'Admin: Edge Latency Probes & Uptime Matrix', description: 'Multi-region SLA telemetry, synthetic latency & incident drill trigger', href: '/admin/health-probes', category: 'Admin', keywords: 'admin health probes latency uptime sla edge d1 r2 synthetic sin', icon: '📡' },
		{ id: 'showcase-directory', title: 'Showcase Directory', description: 'Direktori builder & Proof of Work terverifikasi', href: '/portfolio', category: 'Pages', keywords: 'showcase portfolio direktori builder proof of work resume ats', icon: '💼' },
		{ id: 'dev-resume', title: 'ATS Dev Resume', description: 'Cetak resume 1-page terverifikasi NextWork', href: '/portfolio', category: 'Pages', keywords: 'resume cv ats dev recruiter print portofolio', icon: '📄' },
		{ id: 'ai-course', title: 'AI Course (41 Modul)', description: 'Kurikulum hands-on AI Engineering lengkap', href: '/learn/offering-ai-complete/syllabus', category: 'Modules', keywords: 'ai course kurikulum 41 modul llm agents rag prompt engineering', icon: '🤖' },
		{ id: 'builder-leaderboard', title: 'Builder Leaderboard', description: 'Hall of Fame & ranking arsitek NextWork', href: '/projects?tab=leaderboard', category: 'Pages', keywords: 'leaderboard builder top rank hall of fame xp badge champion', icon: '🏆' },
		{ id: 'videos', title: 'Videos', description: 'Video pembelajaran', href: '/videos', category: 'Pages', keywords: 'videos video belajar multimedia', icon: '🎬' },
		{ id: 'badges', title: 'Badges', description: 'Lencana prestasi', href: '/badges', category: 'Pages', keywords: 'badges lencana prestasi achievement medal', icon: '🏅' },
		{ id: 'leaderboard', title: 'Leaderboard', description: 'Papan peringkat', href: '/leaderboard', category: 'Pages', keywords: 'leaderboard papan peringkat score ranking', icon: '🏆' },
		{ id: 'glossary', title: 'Glossary', description: 'Glosarium istilah teknis', href: '/glossary', category: 'Pages', keywords: 'glossary glosarium istilah kamus definisi', icon: '📖' },
		{ id: 'insights', title: 'Insights', description: 'Wawasan & analitik', href: '/insights', category: 'Pages', keywords: 'insights wawasan analytics statistik', icon: '💡' },
		{ id: 'study', title: 'Study Timer', description: 'Timer fokus & pomodoro', href: '/study', category: 'Pages', keywords: 'study pomodoro timer fokus waktu belajar', icon: '⏱️' },
		{ id: 'profile', title: 'Profile', description: 'Profil pengguna', href: '/my/profile', category: 'Pages', keywords: 'profile profil user akun', icon: '👤' },
		{ id: 'grades', title: 'Grades', description: 'Nilai & rapor', href: '/my/grades', category: 'Pages', keywords: 'grades nilai rapor academic score', icon: '📊' },
		{ id: 'certificates', title: 'Certificates', description: 'Sertifikat kelulusan', href: '/my/certificates', category: 'Pages', keywords: 'certificates sertifikat kelulusan ijazah', icon: '🎓' },
		{ id: 'settings', title: 'Settings', description: 'Pengaturan akun', href: '/my/settings', category: 'Pages', keywords: 'settings pengaturan config preferences', icon: '⚙️' },
		{ id: 'schedule', title: 'Schedule', description: 'Jadwal pribadi', href: '/my/schedule', category: 'Pages', keywords: 'schedule jadwal agenda', icon: '📋' },
		{ id: 'practice', title: 'Practice', description: 'Latihan mandiri', href: '/my/practice', category: 'Exercises', keywords: 'practice latihan mandiri drill', icon: '✏️' },
		{ id: 'my-progress', title: 'My Progress', description: 'Detail progress pribadi', href: '/my/progress', category: 'Pages', keywords: 'my progress detail pribadi', icon: '📉' },
		{ id: 'my-dashboard', title: 'My Dashboard', description: 'Dashboard pribadi', href: '/my/dashboard', category: 'Pages', keywords: 'my dashboard pribadi custom', icon: '📊' },

		// Admin Routes
		{ id: 'admin-users', title: 'Admin: Users', description: 'Manajemen pengguna & role', href: '/admin/users', category: 'Admin', keywords: 'admin users pengguna akun roles superadmin', icon: '👥' },
		{ id: 'admin-courses', title: 'Admin: Courses', description: 'Manajemen kurikulum & kursus', href: '/admin/courses', category: 'Admin', keywords: 'admin courses kursus materi kelas offerings', icon: '📚' },
		{ id: 'admin-content', title: 'Admin: Content Blocks', description: 'Kelola content block materi', href: '/admin/content', category: 'Admin', keywords: 'admin content blocks materi lesson', icon: '🧱' },
		{ id: 'admin-attendance', title: 'Admin: Attendance', description: 'Rekap & sesi presensi', href: '/admin/attendance', category: 'Admin', keywords: 'admin attendance absensi presensi kehadiran qr', icon: '⏱️' },
		{ id: 'admin-exam', title: 'Admin: Exam Scheduler', description: 'Jadwal & ruangan ujian', href: '/admin/exam-scheduler', category: 'Admin', keywords: 'admin exam scheduler ujian jadwal ruangan', icon: '📝' },
		{ id: 'admin-gamification', title: 'Admin: Gamification', description: 'Kelola badges, quest, XP boost', href: '/admin/gamification', category: 'Admin', keywords: 'admin gamification quest badge xp level leaderboard', icon: '🎮' },
		{ id: 'admin-question-bank', title: 'Admin: Question Bank', description: 'Bank soal & generate quiz AI', href: '/admin/question-bank', category: 'Admin', keywords: 'admin questions bank soal quiz ujian evaluasi', icon: '❓' },
		{ id: 'admin-media', title: 'Admin: Media Library', description: 'Upload & kelola file media R2', href: '/admin/media', category: 'Admin', keywords: 'admin media library storage r2 assets upload gambar video', icon: '🖼️' },
		{ id: 'admin-aiedu', title: 'Admin: AI Education', description: 'Generator modul & bank prompt AI', href: '/admin/aiedu', category: 'Admin', keywords: 'admin aiedu rpp silabus soal prompt generator ai', icon: '🧠' },
		{ id: 'admin-analytics', title: 'Admin: Analytics', description: 'Laporan analitik & performa LMS', href: '/admin/analytics', category: 'Admin', keywords: 'admin analytics statistik performa grafik laporan', icon: '📊' },
		{ id: 'admin-coupons', title: 'Admin: Coupons', description: 'Kupon diskon & voucher', href: '/admin/coupons', category: 'Admin', keywords: 'admin coupons voucher promo diskon', icon: '🏷️' },
		{ id: 'admin-bundles', title: 'Admin: Bundles', description: 'Paket bundling kursus', href: '/admin/bundles', category: 'Admin', keywords: 'admin bundles paket bundling hemat', icon: '🎁' },

		// Instructor & Staff
		{ id: 'instructor-courses', title: 'Guru: Kursus & Kelas', description: 'Manajemen kelas yang diajar', href: '/instructor/courses', category: 'Instructor', keywords: 'instructor guru dosen kelas kursus ajar', icon: '🧑‍🏫' },
		{ id: 'guru-absensi', title: 'Guru: Rekap Presensi', description: 'Presensi harian siswa', href: '/guru/absensi', category: 'Instructor', keywords: 'guru absensi presensi kelas siswa kehadiran', icon: '📋' },
		{ id: 'guru-rapor', title: 'Guru: Penilaian & Rapor', description: 'Input nilai & cetak rapor siswa', href: '/guru/rapor', category: 'Instructor', keywords: 'guru rapor nilai penilaian siswa kkm', icon: '📑' },
		{ id: 'kaprodi-krs', title: 'Kaprodi: Persetujuan KRS', description: 'Validasi & approval KRS mahasiswa', href: '/kaprodi/krs', category: 'Instructor', keywords: 'kaprodi krs approval persetujuan mahasiswa rencana studi', icon: '✅' },
	];

	const categories = ['Admin', 'Instructor', 'Modules', 'Exercises', 'Quizzes', 'Pages'] as const;

	function matches(item: PaletteItem, q: string): boolean {
		if (!q.trim()) return true;
		const lq = q.toLowerCase();
		return (
			item.title.toLowerCase().includes(lq) ||
			item.description.toLowerCase().includes(lq) ||
			item.keywords.toLowerCase().includes(lq)
		);
	}

	let filteredItems = $derived(pages.filter(p => matches(p, query)));

	// Group by category preserving order
	let grouped = $derived.by(() => {
		const groups: Record<string, PaletteItem[]> = {};
		for (const cat of categories) {
			const items = filteredItems.filter(i => i.category === cat);
			if (items.length > 0) groups[cat] = items;
		}
		return groups;
	});

	// Flat list for keyboard index
	let flatItems = $derived.by(() => {
		const result: PaletteItem[] = [];
		for (const cat of categories) {
			result.push(...filteredItems.filter(i => i.category === cat));
		}
		return result;
	});

	// Reset selection when results change — store flag to allow user override
	let isUserNavigating = $state(false);

	$effect(() => {
		filteredItems;
		if (!isUserNavigating) {
			selectedIndex = 0;
		}
	});

	function handleKeydown(e: KeyboardEvent) {
		if (e.key === 'Escape') {
			e.preventDefault();
			onclose?.();
			return;
		}

		if (e.key === 'ArrowDown') {
			e.preventDefault();
			isUserNavigating = true;
			selectedIndex = Math.min(selectedIndex + 1, flatItems.length - 1);
			return;
		}

		if (e.key === 'ArrowUp') {
			e.preventDefault();
			isUserNavigating = true;
			selectedIndex = Math.max(selectedIndex - 1, 0);
			return;
		}

		if (e.key === 'Enter') {
			e.preventDefault();
			const item = flatItems[selectedIndex];
			if (item) navigateTo(item);
			return;
		}
	}

	function navigateTo(item: PaletteItem) {
		onclose?.();
		goto(item.href);
	}

	function handleOverlayClick(e: MouseEvent) {
		if (e.target === e.currentTarget) onclose?.();
	}

	function categoryLabel(cat: string): string {
		const labels: Record<string, string> = {
			Modules: 'Modul',
			Exercises: 'Latihan',
			Quizzes: 'Kuis',
			Pages: 'Halaman',
		};
		return labels[cat] || cat;
	}

	function categoryColor(cat: string): string {
		const colors: Record<string, string> = {
			Modules: 'badge-module',
			Exercises: 'badge-exercise',
			Quizzes: 'badge-quiz',
			Pages: 'badge-page',
		};
		return colors[cat] || '';
	}
</script>

{#if show}
	<!-- svelte-ignore a11y_click_events_have_key_events -->
	<!-- svelte-ignore a11y_no_static_element_interactions -->
	<div
		class="palette-overlay"
		onclick={handleOverlayClick}
		transition:fade={{ duration: 150 }}
		role="dialog"
		aria-modal="true"
		aria-label="Command palette"
	>
		<!-- svelte-ignore a11y_click_events_have_key_events -->
		<div
			class="palette-modal"
			transition:scale={{ start: 0.95, duration: 200 }}
			onclick={(e) => e.stopPropagation()}
		>
			<!-- Search input -->
			<div class="palette-search">
				<svg class="palette-search-icon" width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
					<circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>
				</svg>
				<input
					bind:this={inputEl}
					type="text"
					class="palette-input"
					placeholder="Cari halaman, modul, latihan..."
					bind:value={query}
					onkeydown={handleKeydown}
					oninput={() => { isUserNavigating = false; }}
					aria-label="Search pages and content"
					spellcheck="false"
					autocomplete="off"
				/>
				<div class="palette-input-hints">
					<kbd>Esc</kbd>
				</div>
			</div>

			<!-- Results -->
			<div class="palette-results" class:palette-results--empty={flatItems.length === 0}>
				{#if flatItems.length === 0}
					<div class="palette-empty">
						<span class="palette-empty-icon">😕</span>
						<span class="palette-empty-text">Tidak ada hasil untuk "{query}"</span>
					</div>
				{:else}
					{#each categories as cat}
						{@const items = filteredItems.filter(i => i.category === cat)}
						{#if items.length > 0}
							<div class="palette-group">
								<div class="palette-group-label">{categoryLabel(cat)}</div>
								{#each items as item (item.id)}
									{@const flatIdx = flatItems.indexOf(item)}
									<button
										class="palette-item"
										class:palette-item--selected={flatIdx === selectedIndex}
										onclick={() => navigateTo(item)}
										onmouseenter={() => { selectedIndex = flatIdx; isUserNavigating = true; }}
										type="button"
									>
										<span class="palette-item-icon">{item.icon}</span>
										<div class="palette-item-text">
											<span class="palette-item-title">{item.title}</span>
											<span class="palette-item-desc">{item.description}</span>
										</div>
										<span class="palette-item-badge {categoryColor(item.category)}">{categoryLabel(item.category)}</span>
									</button>
								{/each}
							</div>
						{/if}
					{/each}
				{/if}
			</div>

			<!-- Footer keyboard hints -->
			<div class="palette-footer">
				<div class="palette-footer-hints">
					<span><kbd>↑</kbd><kbd>↓</kbd> Navigate</span>
					<span><kbd>⏎</kbd> Open</span>
					<span><kbd>Esc</kbd> Close</span>
				</div>
				{#if query.trim()}
					<span class="palette-footer-count">{flatItems.length} hasil</span>
				{/if}
			</div>
		</div>
	</div>
{/if}

<style>
	.palette-overlay {
		position: fixed;
		inset: 0;
		background: rgba(26, 26, 46, 0.6);
		display: flex;
		align-items: flex-start;
		justify-content: center;
		z-index: 10000;
		backdrop-filter: blur(4px);
		-webkit-backdrop-filter: blur(4px);
		padding-top: 12vh;
	}

	.palette-modal {
		width: 100%;
		max-width: 580px;
		background: var(--surface);
		border: 1px solid var(--border);
		border-radius: 16px;
		box-shadow:
			0 0 0 1px var(--surface-alt),
			0 8px 32px rgba(var(--accent-rgb), 0.12),
			0 24px 64px var(--surface-alt);
		max-height: 70vh;
		display: flex;
		flex-direction: column;
		overflow: hidden;
		animation: palette-in 0.15s ease;
	}

	@keyframes palette-in {
		from { opacity: 0; transform: translateY(-8px) scale(0.97); }
		to { opacity: 1; transform: translateY(0) scale(1); }
	}

	/* ===== Search input ===== */
	.palette-search {
		position: relative;
		display: flex;
		align-items: center;
		padding: 12px 16px;
		border-bottom: 1px solid var(--border);
		flex-shrink: 0;
	}

	.palette-search-icon {
		position: absolute;
		left: 20px;
		color: var(--text-muted);
		pointer-events: none;
		flex-shrink: 0;
	}

	.palette-input {
		width: 100%;
		padding: 10px 80px 10px 36px;
		font-size: 16px;
		font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
		font-weight: 500;
		color: var(--text);
		background: transparent;
		border: none;
		outline: none;
		line-height: 1.4;
	}

	.palette-input::placeholder {
		color: var(--text-muted);
		font-weight: 400;
	}

	.palette-input-hints {
		position: absolute;
		right: 20px;
		display: flex;
		align-items: center;
		gap: 4px;
		pointer-events: none;
		flex-shrink: 0;
	}

	.palette-input-hints kbd {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 28px;
		height: 24px;
		padding: 0 6px;
		font-size: 11px;
		font-family: 'SF Mono', 'Fira Code', monospace;
		font-weight: 600;
		color: var(--text-muted);
		background: var(--surface-alt);
		border: 1px solid var(--border);
		border-radius: 5px;
		line-height: 1;
	}

	/* ===== Results ===== */
	.palette-results {
		flex: 1;
		overflow-y: auto;
		padding: 4px 0;
		scroll-behavior: smooth;
	}

	.palette-results--empty {
		display: flex;
		align-items: center;
		justify-content: center;
		min-height: 120px;
	}

	.palette-empty {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 6px;
		padding: 32px;
		color: var(--text-muted);
	}

	.palette-empty-icon {
		font-size: 28px;
	}

	.palette-empty-text {
		font-size: 14px;
		font-weight: 500;
	}

	/* ===== Category group ===== */
	.palette-group {
		padding: 4px 0;
	}

	.palette-group-label {
		font-size: 11px;
		font-weight: 600;
		color: var(--text-muted);
		text-transform: uppercase;
		letter-spacing: 0.05em;
		padding: 8px 20px 4px;
		font-feature-settings: 'cv01', 'ss03';
	}

	/* ===== Item ===== */
	.palette-item {
		display: flex;
		align-items: center;
		gap: 12px;
		width: 100%;
		padding: 8px 20px;
		border: none;
		background: transparent;
		cursor: pointer;
		text-align: left;
		transition: background 0.1s ease;
		font-family: inherit;
	}

	.palette-item:hover,
	.palette-item--selected {
		background: rgba(79, 70, 229, 0.08);
	}

	.palette-item-icon {
		font-size: 18px;
		width: 28px;
		text-align: center;
		flex-shrink: 0;
		line-height: 1;
	}

	.palette-item-text {
		flex: 1;
		min-width: 0;
		display: flex;
		flex-direction: column;
		gap: 1px;
	}

	.palette-item-title {
		font-size: 14px;
		font-weight: 590;
		color: var(--text);
		font-feature-settings: 'cv01', 'ss03';
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.palette-item-desc {
		font-size: 12px;
		color: var(--text-muted);
		font-weight: 400;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.palette-item-badge {
		flex-shrink: 0;
		font-size: 11px;
		font-weight: 500;
		padding: 2px 8px;
		border-radius: 20px;
		line-height: 1.4;
		letter-spacing: 0.01em;
	}

	.badge-module {
		background: rgba(79, 70, 229, 0.1);
		color: var(--accent);
	}

	.badge-exercise {
		background: rgba(34, 197, 94, 0.1);
		color: var(--success);
	}

	.badge-quiz {
		background: rgba(245, 158, 11, 0.1);
		color: var(--warning);
	}

	.badge-page {
		background: rgba(100, 116, 139, 0.1);
		color: var(--text-secondary);
	}

	/* ===== Footer ===== */
	.palette-footer {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 8px 20px;
		border-top: 1px solid var(--border);
		flex-shrink: 0;
	}

	.palette-footer-hints {
		display: flex;
		align-items: center;
		gap: 12px;
	}

	.palette-footer-hints span {
		display: inline-flex;
		align-items: center;
		gap: 4px;
		font-size: 11px;
		color: var(--text-muted);
	}

	.palette-footer-hints kbd {
		display: inline-flex;
		align-items: center;
		justify-content: center;
		min-width: 18px;
		height: 18px;
		padding: 0 4px;
		font-size: 10px;
		font-family: 'SF Mono', 'Fira Code', monospace;
		font-weight: 600;
		color: var(--text-muted);
		background: var(--surface-alt);
		border: 1px solid var(--border);
		border-radius: 4px;
		line-height: 1;
	}

	.palette-footer-count {
		font-size: 11px;
		color: var(--text-muted);
	}

	/* ===== Scrollbar ===== */
	.palette-results::-webkit-scrollbar {
		width: 6px;
	}
	.palette-results::-webkit-scrollbar-track {
		background: transparent;
	}
	.palette-results::-webkit-scrollbar-thumb {
		background: var(--surface-alt);
		border-radius: 3px;
	}
	.palette-results::-webkit-scrollbar-thumb:hover {
		background: var(--border);
	}

	/* ===== Mobile: fullscreen ===== */
	@media (max-width: 768px) {
		.palette-overlay {
			padding: 0;
			align-items: stretch;
			background: rgba(26, 26, 46, 0.6);
		}

		.palette-modal {
			max-width: 100%;
			max-height: 100%;
			border-radius: 0;
			border: none;
			margin-top: 60px;
			box-shadow: 0 -4px 20px rgba(var(--accent-rgb), 0.1);
		}

		.palette-input {
			font-size: 15px;
		}
	}
</style>
