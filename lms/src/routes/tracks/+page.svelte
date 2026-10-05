<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';

	interface Milestone {
		id: string;
		title: string;
		type: 'THEORY' | 'SIMULATOR' | 'DRILL' | 'CAPSTONE';
		moduleRef?: string;
		toolUrl?: string;
		drillUrl?: string;
		capstoneUrl?: string;
		description: string;
		xp: number;
		completed: boolean;
	}

	interface CareerTrack {
		id: string;
		title: string;
		role: string;
		icon: string;
		accentColor: string;
		badge: string;
		estimatedWeeks: number;
		description: string;
		milestones: Milestone[];
	}

	const tracksData: CareerTrack[] = [
		{
			id: 'backend-distributed',
			title: 'Backend & Distributed Systems Architect',
			role: 'Principal Backend Engineer / Systems Architect',
			icon: '🏛️',
			accentColor: '#1E3A5F',
			badge: 'DISTRIBUTED_SYSTEMS_MASTER',
			estimatedWeeks: 12,
			description: 'Kuasai arsitektur backend skala masif: database isolation, partition sharding, consistent hashing, Raft consensus, dan zero-downtime database migrations.',
			milestones: [
				{
					id: 'm_sys_1',
					title: 'Modul 11: System Design Fundamentals & Scalability',
					type: 'THEORY',
					moduleRef: '/learn/11-system-design',
					description: 'Pahami throughput, horizontal vs vertical scaling, CAP/PACELC theorem, dan bottleneck profiling.',
					xp: 100,
					completed: false,
				},
				{
					id: 'm_sys_2',
					title: 'Lab: Database Transaction Isolation Levels',
					type: 'SIMULATOR',
					toolUrl: '/tools/db-isolation',
					description: 'Uji fenomena Dirty Read, Non-Repeatable Read, dan Phantom Read pada Read Committed vs Serializable.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_sys_3',
					title: 'Lab: Database Sharding & Partition Strategy',
					type: 'SIMULATOR',
					toolUrl: '/tools/sharding-visualizer',
					description: 'Simulasi Range, Hash, dan Directory Sharding serta mitigasi Resharding data skew.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_sys_4',
					title: 'Lab: Consistent Hashing & Dynamo Ring',
					type: 'SIMULATOR',
					toolUrl: '/tools/consistent-hashing',
					description: 'Distribusi key dengan Virtual Nodes (vnodes) pada cincin 2^32-1 dan zero cache avalanche.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_sys_5',
					title: 'Lab: Raft Consensus & Split-Brain Mitigation',
					type: 'SIMULATOR',
					toolUrl: '/tools/raft-simulator',
					description: 'Simulasi quorum leader election, log replication, dan handling network partition.',
					xp: 250,
					completed: false,
				},
				{
					id: 'm_sys_sql',
					title: 'Lab: SQL Query Plan & Index Advisor (EXPLAIN Tree)',
					type: 'SIMULATOR',
					toolUrl: '/tools/sql-sandbox',
					description: 'Analisis cost EXPLAIN execution tree, eliminasi Seq Scan O(N), dan rancang composite index.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_sys_paperdraw',
					title: 'Paperdraw: The Hug of Death 50K RPS Survival',
					type: 'SIMULATOR',
					toolUrl: '/whiteboard?mode=challenge&challenge=hug-of-death',
					description: 'Selesaikan tantangan arsitektur mitigasi 50k RPS traffic spike dengan Redis & Edge CDN.',
					xp: 250,
					completed: false,
				},
				{
					id: 'm_sys_6',
					title: 'Capstone: E-Commerce Flash Sale Architecture Defense',
					type: 'CAPSTONE',
					capstoneUrl: '/projects/flash-sale-architecture',
					description: 'Rancang arsitektur checkout 100k RPS dengan zero overselling & publish Proof of Work terverifikasi.',
					xp: 500,
					completed: false,
				},
			],
		},
		{
			id: 'data-platform',
			title: 'Data Platform & Streaming Engineer',
			role: 'Staff Data Engineer / Stream Processing Specialist',
			icon: '🌊',
			accentColor: '#0E7490',
			badge: 'STREAM_PLATFORM_HERO',
			estimatedWeeks: 10,
			description: 'Bangun infrastruktur data real-time berlatensi rendah: Kafka lag analysis, transactional outbox Debezium, Apache Flink watermarking, dan Columnar OLAP engine.',
			milestones: [
				{
					id: 'm_data_1',
					title: 'Modul 16: Real-time Architecture & Event Sourcing',
					type: 'THEORY',
					moduleRef: '/learn/16-realtime-apps',
					description: 'Konsep message broker pub/sub, consumer offset tracking, dan event streaming guarantee.',
					xp: 100,
					completed: false,
				},
				{
					id: 'm_data_2',
					title: 'Lab: Kafka Partition Rebalance & Consumer Lag',
					type: 'SIMULATOR',
					toolUrl: '/tools/kafka-simulator',
					description: 'Amati poison pill, broker rebalance overhead, dan perhitungan commit lag.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_data_3',
					title: 'Lab: Transactional Outbox & CDC (Debezium/WAL)',
					type: 'SIMULATOR',
					toolUrl: '/tools/transactional-outbox',
					description: 'Eliminasi dual-write hazard lewat Postgres WAL tailing dan deduplication consumer idempotency.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_data_4',
					title: 'Lab: Data Pipeline & Stream Processing Studio',
					type: 'SIMULATOR',
					toolUrl: '/tools/data-pipeline-studio',
					description: 'Eksekusi DAG Airflow, windowing Flink watermark, Avro schema evolution, dan dbt quality gate.',
					xp: 250,
					completed: false,
				},
				{
					id: 'm_data_5',
					title: 'Lab: Columnar Engine & Vectorized OLAP (Parquet/ClickHouse)',
					type: 'SIMULATOR',
					toolUrl: '/tools/columnar-engine',
					description: 'Uji efisiensi RLE & Dictionary encoding serta SIMD vectorized scanning 100k baris.',
					xp: 200,
					completed: false,
				},
			],
		},
		{
			id: 'sre-security',
			title: 'SRE, Cloud & Application Security',
			role: 'Site Reliability Engineer / Cloud Security Architect',
			icon: '🛡️',
			accentColor: '#991B1B',
			badge: 'RESILIENCE_DEFENDER',
			estimatedWeeks: 10,
			description: 'Proteksi infrastruktur cloud dari kegagalan sistem dan serangan siber: L7 DDoS TLS fingerprinting, Envoy Service Mesh, Mutual TLS (mTLS), dan Chaos Injection.',
			milestones: [
				{
					id: 'm_sre_1',
					title: 'Modul 14: Cybersecurity & Secure Architecture',
					type: 'THEORY',
					moduleRef: '/learn/14-cybersecurity',
					description: 'OWASP Top 10, Zero-Trust model, autentikasi kriptografi, dan defensif perimeter.',
					xp: 100,
					completed: false,
				},
				{
					id: 'm_sre_2',
					title: 'Lab: L7 DDoS Shield & JA3 TLS Fingerprinting',
					type: 'SIMULATOR',
					toolUrl: '/tools/ddos-shield',
					description: 'Identifikasi botnet melintasi proxy dinamis, mitigasi HTTP/2 Rapid Reset & WAF Challenge.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_sre_3',
					title: 'Lab: Envoy Service Mesh & Canary Split',
					type: 'SIMULATOR',
					toolUrl: '/tools/service-mesh',
					description: 'Atur canary routing weight, deteksi outlier otomatis rollback, dan pelacakan W3C traceparent.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_sre_4',
					title: 'Lab: Mutual TLS (mTLS) Handshake Inspector',
					type: 'SIMULATOR',
					toolUrl: '/tools/mtls-simulator',
					description: 'Validasi X.509 dual-certificate verification pada zero-trust microservice perimeter.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_sre_5',
					title: 'Lab: Chaos Engineering & Latency Injection',
					type: 'SIMULATOR',
					toolUrl: '/tools/chaos-lab',
					description: 'Simulasikan network blackhole, cascading timeout, dan uji circuit breaker resilience.',
					xp: 250,
					completed: false,
				},
				{
					id: 'm_sre_6',
					title: 'Lab: In-Browser Load Bench & Concurrency Stress Test',
					type: 'SIMULATOR',
					toolUrl: '/tools/load-bench',
					description: 'Uji throughput RPS, p50/p90/p99 latency distribution, dan ekspor runnable script k6.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_sre_7',
					title: 'Paperdraw: Layer 7 Botnet Flood Defense',
					type: 'SIMULATOR',
					toolUrl: '/whiteboard?mode=challenge&challenge=botnet-flood',
					description: 'Tangkis 120.000 req/sec botnet flood menggunakan WAF perimeter di whiteboard.',
					xp: 250,
					completed: false,
				},
			],
		},
		{
			id: 'fullstack-ai',
			title: 'Fullstack AI & Production Systems',
			role: 'AI Systems Engineer / Senior Fullstack Architect',
			icon: '🤖',
			accentColor: '#166534',
			badge: 'AI_PRODUCTION_ARCHITECT',
			estimatedWeeks: 8,
			description: 'Integrasikan model AI ke dalam alur produksi andal: Mastra AI agent workflows, AlgoArena DSA runner, Webhook delivery DLQ, dan RFC 7636 OAuth PKCE.',
			milestones: [
				{
					id: 'm_ai_1',
					title: 'AI Course: 41 Modul Komprehensif AI Engineering',
					type: 'THEORY',
					moduleRef: '/learn/offering-ai-complete/syllabus',
					description: 'Prinsip LLM orchestration, structured output, prompt engineering, dan multi-agent RAG.',
					xp: 200,
					completed: false,
				},
				{
					id: 'm_ai_2',
					title: 'Drill: AlgoArena Data Structures & Algorithm Runner',
					type: 'DRILL',
					drillUrl: '/tools/algo-arena',
					description: 'Pecahkan 8 soal DSA klasik langsung di sandbox in-browser berlatensi 0ms.',
					xp: 250,
					completed: false,
				},
				{
					id: 'm_ai_3',
					title: 'Lab: OAuth 2.0 PKCE & JWT Vulnerability Exploit',
					type: 'SIMULATOR',
					toolUrl: '/tools/oauth-lab',
					description: 'Implementasi S256 code challenge, token binding anti-CSRF, dan blokir alg:none exploits.',
					xp: 150,
					completed: false,
				},
				{
					id: 'm_ai_4',
					title: 'Lab: Webhook Delivery Engine & Dead Letter Queue (DLQ)',
					type: 'SIMULATOR',
					toolUrl: '/tools/webhook-engine',
					description: 'Tanda tangani HMAC-SHA256, atur Exponential Backoff Full Jitter, dan lakukan DLQ manual redrive.',
					xp: 200,
					completed: false,
				},
			],
		},
	];

	let selectedTrackId = $state<string>('backend-distributed');
	let tracks = $state<CareerTrack[]>(tracksData);
	let activeTrack = $derived(tracks.find((t) => t.id === selectedTrackId) || tracks[0]);

	// Load completion states from localStorage if available
	onMount(() => {
		if (browser) {
			const saved = localStorage.getItem('career_tracks_progress');
			if (saved) {
				try {
					const parsed = JSON.parse(saved);
					tracks = tracks.map((track) => ({
						...track,
						milestones: track.milestones.map((m) => ({
							...m,
							completed: !!parsed[m.id],
						})),
					}));
				} catch {
					// fallback
				}
			}
			const savedActive = localStorage.getItem('active_career_track');
			if (savedActive) {
				selectedTrackId = savedActive;
			}
		}
	});

	function toggleMilestone(milestoneId: string) {
		tracks = tracks.map((track) => ({
			...track,
			milestones: track.milestones.map((m) => {
				if (m.id === milestoneId) {
					const next = !m.completed;
					if (next) {
						addToast(`🎯 Milestone diselesaikan! +${m.xp} XP ditambahkan.`, 'success');
					}
					return { ...m, completed: next };
				}
				return m;
			}),
		}));

		if (browser) {
			const progressMap: Record<string, boolean> = {};
			tracks.forEach((tr) => {
				tr.milestones.forEach((m) => {
					if (m.completed) progressMap[m.id] = true;
				});
			});
			localStorage.setItem('career_tracks_progress', JSON.stringify(progressMap));
		}
	}

	function setActiveTrack(trackId: string) {
		selectedTrackId = trackId;
		if (browser) {
			localStorage.setItem('active_career_track', trackId);
		}
		addToast(`Jalur karir aktif diganti ke: ${activeTrack.title}`, 'info');
	}

	let trackProgress = $derived.by(() => {
		const total = activeTrack.milestones.length;
		const done = activeTrack.milestones.filter((m) => m.completed).length;
		const pct = Math.round((done / Math.max(1, total)) * 100);
		return { total, done, pct };
	});
</script>

<svelte:head>
	<title>Role-Based Career Tracks Hub | NextWork</title>
</svelte:head>

<div class="tracks-page">
	<div class="top-nav">
		<a href="/dashboard" class="btn-back">← Kembali ke Dashboard</a>
		<div class="quick-links">
			<a href="/tracks/missions" class="btn-missions">🎯 Today's Mission Companion →</a>
		</div>
	</div>

	<header class="header">
		<div class="header-pre">PROFESSIONAL ROADMAPS · GUIDED QUESTLINES · ZERO CONFUSION</div>
		<h1 class="page-title">Role-Based Career Tracks Hub</h1>
		<p class="page-subtitle">
			Hentikan kebingungan memilih dari puluhan materi dan tools yang terpisah. Jalani kurikulum bertahap: <strong>[Teori Fundamental]</strong> $\to$ <strong>[Simulator Interaktif]</strong> $\to$ <strong>[Koding Drill]</strong> $\to$ <strong>[Capstone Proof of Work]</strong>.
		</p>
	</header>

	<!-- Track Selector Pills -->
	<div class="track-pills">
		{#each tracks as tr}
			{@const doneCount = tr.milestones.filter((m) => m.completed).length}
			{@const pct = Math.round((doneCount / tr.milestones.length) * 100)}
			<button
				type="button"
				class="track-pill-btn"
				class:pill-active={tr.id === selectedTrackId}
				onclick={() => selectedTrackId = tr.id}
			>
				<span class="pill-icon">{tr.icon}</span>
				<div class="pill-content">
					<div class="pill-title">{tr.title}</div>
					<div class="pill-meta">{doneCount}/{tr.milestones.length} Milestones ({pct}%)</div>
				</div>
			</button>
		{/each}
	</div>

	<!-- Active Track Card Overview -->
	<div class="active-track-banner" style="border-left-color: {activeTrack.accentColor}">
		<div class="banner-top">
			<div>
				<span class="track-role mono">{activeTrack.role}</span>
				<h2 class="active-track-title">{activeTrack.icon} {activeTrack.title}</h2>
			</div>
			<div class="banner-right">
				<button
					type="button"
					class="btn-set-primary"
					onclick={() => setActiveTrack(activeTrack.id)}
				>
					⭐ Jadikan Fokus Karir Utama
				</button>
			</div>
		</div>
		<p class="active-track-desc">{activeTrack.description}</p>

		<!-- Progress Bar -->
		<div class="track-progress-container">
			<div class="progress-labels">
				<span class="lbl-prog">Kemajuan Jalur Karir:</span>
				<strong class="val-prog mono">{trackProgress.done} dari {trackProgress.total} Selesai ({trackProgress.pct}%)</strong>
			</div>
			<div class="progress-bar-bg">
				<div class="progress-bar-fill" style="width: {trackProgress.pct}%; background-color: {activeTrack.accentColor};"></div>
			</div>
		</div>
	</div>

	<!-- Milestones Roadmap Section -->
	<div class="milestones-section">
		<h3 class="section-heading">Milestone Questline ({activeTrack.milestones.length} Langkah Terpandu)</h3>

		<div class="milestones-timeline">
			{#each activeTrack.milestones as milestone, idx}
				<div class="milestone-card" class:card-done={milestone.completed}>
					<div class="milestone-status-col">
						<button
							type="button"
							class="btn-check"
							class:check-done={milestone.completed}
							onclick={() => toggleMilestone(milestone.id)}
							title={milestone.completed ? 'Tandai belum selesai' : 'Tandai selesai'}
						>
							{milestone.completed ? '✓' : idx + 1}
						</button>
						{#if idx < activeTrack.milestones.length - 1}
							<div class="timeline-line"></div>
						{/if}
					</div>

					<div class="milestone-body">
						<div class="milestone-header">
							<div class="tag-row">
								<span class="type-badge badge-{milestone.type.toLowerCase()} mono">{milestone.type}</span>
								<span class="xp-badge mono">+{milestone.xp} XP</span>
							</div>
							<h4 class="milestone-title">{milestone.title}</h4>
						</div>

						<p class="milestone-desc">{milestone.description}</p>

						<div class="milestone-actions">
							{#if milestone.moduleRef}
								<a href={milestone.moduleRef} class="btn-action-primary">
									📖 Buka Materi Teori →
								</a>
							{/if}
							{#if milestone.toolUrl}
								<a href={milestone.toolUrl} class="btn-action-accent">
									⚡ Masuk ke Simulator Lab →
								</a>
							{/if}
							{#if milestone.drillUrl}
								<a href={milestone.drillUrl} class="btn-action-accent">
									💻 Kerjakan Coding Drill →
								</a>
							{/if}
							{#if milestone.capstoneUrl}
								<a href={milestone.capstoneUrl} class="btn-action-capstone">
									🏆 Mulai Capstone PoW →
								</a>
							{/if}

							<button
								type="button"
								class="btn-toggle-subtle"
								onclick={() => toggleMilestone(milestone.id)}
							>
								{milestone.completed ? 'Tandai Belum' : 'Selesai'}
							</button>
						</div>
					</div>
				</div>
			{/each}
		</div>

		<!-- Cryptographic Proof of Work & Technical Dossier Banner -->
		<div class="pow-dossier-banner">
			<div class="pow-banner-icon">📜</div>
			<div class="pow-banner-content">
				<div class="pow-tag mono">RECRUITER-VERIFIABLE PROOF OF WORK</div>
				<h3 class="pow-title">Technical Engineering Dossier & ATS Resume</h3>
				<p class="pow-desc">
					Setiap milestone track, oral defense exam, dan lab yang Anda selesaikan otomatis tercatat dalam dokumen <strong>Technical Dossier</strong> dengan tanda tangan kriptografi SHA-256 yang dapat diverifikasi publik oleh recruiter.
				</p>
			</div>
			<div class="pow-banner-actions">
				<a href="/portfolio" class="btn-dossier-primary">
					📋 Buka Direktori & Dossier Profil
				</a>
				<a href="/verify/pow" class="btn-dossier-secondary">
					🔍 Halaman Verifikasi PoW
				</a>
			</div>
		</div>
	</div>
</div>

<style>
	.tracks-page {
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

	.btn-missions {
		font-size: 0.82rem;
		font-weight: 700;
		color: #ffffff;
		background: #1e3a5f;
		padding: 0.4rem 0.75rem;
		border-radius: 4px;
		text-decoration: none;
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

	/* Track pills */
	.track-pills {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	@media (max-width: 900px) {
		.track-pills {
			grid-template-columns: repeat(2, 1fr);
		}
	}

	@media (max-width: 550px) {
		.track-pills {
			grid-template-columns: 1fr;
		}
	}

	.track-pill-btn {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.85rem;
		display: flex;
		align-items: center;
		gap: 0.75rem;
		cursor: pointer;
		text-align: left;
		transition: all 0.15s ease;
	}

	.track-pill-btn:hover {
		border-color: #1e3a5f;
	}

	.pill-active {
		border-color: #1e3a5f;
		background: #f8f6f1;
		box-shadow: 0 2px 4px rgba(0, 0, 0, 0.04);
	}

	.pill-icon { font-size: 1.5rem; }
	.pill-title { font-size: 0.82rem; font-weight: 700; color: #1e3a5f; margin-bottom: 0.2rem; }
	.pill-meta { font-size: 0.68rem; color: #718096; }

	/* Active Track Banner */
	.active-track-banner {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left-width: 5px;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 2rem;
	}

	.banner-top {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1rem;
		margin-bottom: 0.5rem;
		flex-wrap: wrap;
	}

	.track-role {
		font-size: 0.72rem;
		font-weight: 800;
		color: #b8860b;
		text-transform: uppercase;
		display: block;
		margin-bottom: 0.2rem;
	}

	.active-track-title {
		font-size: 1.4rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.btn-set-primary {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.8rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		cursor: pointer;
	}

	.active-track-desc {
		font-size: 0.88rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1.25rem;
	}

	.track-progress-container {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.progress-labels {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		margin-bottom: 0.4rem;
	}

	.lbl-prog { color: #4a5568; font-weight: 600; }
	.val-prog { color: #1e3a5f; }

	.progress-bar-bg {
		height: 8px;
		background: #e2e8f0;
		border-radius: 4px;
		overflow: hidden;
	}

	.progress-bar-fill {
		height: 100%;
		border-radius: 4px;
		transition: width 0.3s ease;
	}

	/* Milestones Timeline */
	.section-heading {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.milestones-timeline {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.milestone-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		gap: 1.25rem;
		transition: all 0.15s ease;
	}

	.card-done {
		border-color: #86efac;
		background: #fdfdfd;
	}

	.milestone-status-col {
		display: flex;
		flex-direction: column;
		align-items: center;
		padding-top: 0.15rem;
	}

	.btn-check {
		width: 32px;
		height: 32px;
		border-radius: 50%;
		border: 2px solid #cbd5e1;
		background: #ffffff;
		color: #64748b;
		font-size: 0.85rem;
		font-weight: 800;
		cursor: pointer;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.check-done {
		border-color: #22c55e;
		background: #22c55e;
		color: #ffffff;
	}

	.timeline-line {
		width: 2px;
		flex-grow: 1;
		background: #ded8cc;
		margin-top: 0.5rem;
	}

	.milestone-body {
		flex-grow: 1;
	}

	.milestone-header {
		margin-bottom: 0.4rem;
	}

	.tag-row {
		display: flex;
		gap: 0.5rem;
		align-items: center;
		margin-bottom: 0.25rem;
	}

	.type-badge {
		font-size: 0.62rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.badge-theory { background: #e0e7ff; color: #3730a3; }
	.badge-simulator { background: #fef3c7; color: #92400e; }
	.badge-drill { background: #dcfce7; color: #166534; }
	.badge-capstone { background: #fee2e2; color: #991b1b; }

	.xp-badge {
		font-size: 0.65rem;
		font-weight: 700;
		color: #b8860b;
	}

	.milestone-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.milestone-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0 0 1rem;
	}

	.milestone-actions {
		display: flex;
		flex-wrap: wrap;
		gap: 0.6rem;
		align-items: center;
	}

	.btn-action-primary {
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		background: #1e3a5f;
		padding: 0.45rem 0.85rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.btn-action-accent {
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		background: #0284c7;
		padding: 0.45rem 0.85rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.btn-action-capstone {
		font-size: 0.78rem;
		font-weight: 700;
		color: #ffffff;
		background: #dc2626;
		padding: 0.45rem 0.85rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.btn-toggle-subtle {
		font-size: 0.72rem;
		color: #718096;
		background: none;
		border: 1px dashed #cbd5e1;
		border-radius: 4px;
		padding: 0.4rem 0.65rem;
		cursor: pointer;
	}

	.mono { font-family: monospace; }

	/* Proof of Work & Technical Dossier Banner */
	.pow-dossier-banner {
		margin-top: 3rem;
		background: #fff;
		border: 1px solid #ded8cc;
		border-left: 5px solid #1e3a5f;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		align-items: center;
		gap: 1.5rem;
	}

	.pow-banner-icon {
		font-size: 2.5rem;
		line-height: 1;
		flex-shrink: 0;
	}

	.pow-banner-content {
		flex: 1;
	}

	.pow-tag {
		font-size: 0.68rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.25rem;
	}

	.pow-title {
		font-size: 1.15rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.4rem 0;
	}

	.pow-desc {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	.pow-banner-actions {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		flex-shrink: 0;
	}

	.btn-dossier-primary {
		font-size: 0.82rem;
		font-weight: 700;
		color: #ffffff;
		background: #1e3a5f;
		padding: 0.55rem 1rem;
		border-radius: 4px;
		text-decoration: none;
		text-align: center;
	}

	.btn-dossier-secondary {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.55rem 1rem;
		border-radius: 4px;
		text-decoration: none;
		text-align: center;
	}

	@media (max-width: 768px) {
		.pow-dossier-banner {
			flex-direction: column;
			align-items: flex-start;
		}
		.pow-banner-actions {
			width: 100%;
		}
	}
</style>
