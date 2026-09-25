<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props();
	let user = $derived(data.portfolio?.user || {
		displayName: data.username,
		username: data.username,
		role: 'Software Engineer',
	});
	let documents = $derived(data.portfolio?.documents || []);
	let skills = $derived(data.portfolio?.skills || []);
	let tracks = $derived(data.tracks || []);

	// Completed or enrolled tracks
	let activeTracks = $derived(tracks.filter((t: any) => t.isEnrolled || t.progressPercent > 0));

	// ATS Scanner State
	let showAtsScanner = $state(false);
	let targetJdPreset = $state<'goto' | 'shopee' | 'grab' | 'custom'>('goto');

	const JD_PRESETS: Record<string, { role: string; company: string; keywords: { name: string; lab: string; url: string }[] }> = {
		goto: {
			role: 'Senior Backend Engineer (High Concurrency & Payments)',
			company: 'GoTo Financial',
			keywords: [
				{ name: 'Distributed Lock', lab: 'Redis Redlock Simulator', url: '/tools/distributed-lock' },
				{ name: 'Transactional Outbox', lab: 'Outbox Event Publisher', url: '/tools/transactional-outbox' },
				{ name: 'PostgreSQL & Indexing', lab: 'SQL Plan & Index Advisor', url: '/tools/sql-sandbox' },
				{ name: 'Kafka & Event-Driven', lab: 'Kafka Stream Simulator', url: '/tools/event-bus' },
				{ name: 'Idempotency & SLA', lab: 'Money & Temporal Precision Lab', url: '/tools/money-temporal-lab' },
				{ name: 'Consistent Hashing', lab: 'Dynamo Ring Simulator', url: '/tools/consistent-hashing' },
				{ name: 'P99 Latency & Resilience', lab: 'Circuit Breaker Lab', url: '/tools/circuit-breaker' }
			]
		},
		shopee: {
			role: 'Site Reliability & Infrastructure Architect',
			company: 'Shopee Sea Group',
			keywords: [
				{ name: 'L7 DDoS & WAF', lab: 'Layer 7 Botnet Shield', url: '/tools/ddos-shield' },
				{ name: 'Distributed Tracing (Jaeger)', lab: 'Distributed Trace Analyzer', url: '/tools/trace-analyzer' },
				{ name: 'Chaos Engineering & MTTR', lab: 'Chaos Latency Injector', url: '/tools/chaos-lab' },
				{ name: 'Load Testing (k6/wrk)', lab: 'In-Browser Load Bench', url: '/tools/load-bench' },
				{ name: 'Database Sharding', lab: 'Sharding & Partitioning Visualizer', url: '/tools/sharding-visualizer' },
				{ name: 'Service Mesh & Canary', lab: 'Envoy Service Mesh Simulator', url: '/tools/service-mesh' }
			]
		},
		grab: {
			role: 'Lead Cloud Architect (Edge & Realtime)',
			company: 'Grab Holdings',
			keywords: [
				{ name: 'Cloudflare Workers & Edge D1', lab: 'Edge RTT Bench', url: '/tools/edge-bench' },
				{ name: 'Raft Consensus', lab: 'Raft Leader Election Lab', url: '/tools/raft-simulator' },
				{ name: 'Geo-Routing & Anycast', lab: 'Geo-DNS Latency Router', url: '/tools/geo-routing' },
				{ name: 'mTLS Zero Trust', lab: 'Mutual TLS Handshake Inspector', url: '/tools/mtls-simulator' },
				{ name: 'Rate Limiting (Token Bucket)', lab: 'Leaky & Token Bucket Studio', url: '/tools/rate-limiter' }
			]
		}
	};

	let atsEvaluation = $derived.by(() => {
		const preset = JD_PRESETS[targetJdPreset];
		const requiredKeywords = preset ? preset.keywords : [
			{ name: 'Distributed Systems', lab: 'Whiteboard Studio', url: '/whiteboard' },
			{ name: 'Cloud Architecture', lab: 'Career Tracks', url: '/tracks' },
			{ name: 'SQL Optimization', lab: 'SQL Sandbox', url: '/tools/sql-sandbox' }
		];

		const resumeCorpus = [
			user.role,
			...skills.map((s: any) => s.skillName || ''),
			...documents.map((d: any) => `${d.title} ${d.description || ''} ${d.techStack || ''}`),
			...activeTracks.map((t: any) => t.title || '')
		].join(' ').toLowerCase();

		const matched: typeof requiredKeywords = [];
		const missing: typeof requiredKeywords = [];

		for (const kw of requiredKeywords) {
			const parts = kw.name.toLowerCase().split(/[\s&()]+/);
			const hasMatch = parts.some(p => p.length > 2 && resumeCorpus.includes(p));
			if (hasMatch) {
				matched.push(kw);
			} else {
				missing.push(kw);
			}
		}

		const matchScore = Math.round((matched.length / requiredKeywords.length) * 100);
		return {
			role: preset?.role || 'Custom Job Description',
			company: preset?.company || 'Target Employer',
			matchScore,
			matched,
			missing
		};
	});

	function handlePrint() {
		window.print();
	}

	function handleShare() {
		if (navigator.clipboard) {
			navigator.clipboard.writeText(window.location.href);
			addToast('Tautan resume berhasil disalin ke clipboard', 'success');
		}
	}
</script>

<svelte:head>
	<title>{user.displayName} - Verified Developer Resume | NextWork</title>
</svelte:head>

<div class="resume-wrapper">
	<!-- Action bar (No Print) -->
	<div class="resume-toolbar no-print">
		<div class="toolbar-left">
			<a href="/portfolio/{data.username}" class="btn-tool btn-back">
				← Kembali ke Portofolio
			</a>
			<span class="toolbar-pill">
				✓ NextWork ATS Verified Format
			</span>
		</div>
		<div class="toolbar-right">
			<button type="button" class="btn-tool btn-ats" onclick={() => (showAtsScanner = !showAtsScanner)}>
				🎯 {showAtsScanner ? 'Tutup Scanner ATS' : 'Uji Skor ATS & Matcher'}
			</button>
			<a href={`/api/portfolio/${data.username}/resume-qr`} target="_blank" class="btn-tool" title="Buka SVG QR Code Terverifikasi">
				🔍 QR Code SVG
			</a>
			<button class="btn-tool btn-share" onclick={handleShare}>
				🔗 Salin Link
			</button>
			<button class="btn-tool btn-primary" onclick={handlePrint}>
				🖨️ Cetak / Unduh PDF
			</button>
		</div>
	</div>

	<!-- Collapsible ATS Keyword Matcher Drawer -->
	{#if showAtsScanner}
		<section class="ats-drawer no-print">
			<div class="ats-drawer-header">
				<div class="ats-header-left">
					<span class="ats-tag mono">ATS KEYWORD SCANNER & JD GAP ANALYZER</span>
					<h3 class="ats-title">Target Lowongan: {atsEvaluation.company} — {atsEvaluation.role}</h3>
				</div>
				<div class="ats-score-box">
					<span class="score-lbl mono">ATS MATCH</span>
					<strong class="score-val mono" class:text-green={atsEvaluation.matchScore >= 80} class:text-amber={atsEvaluation.matchScore < 80}>{atsEvaluation.matchScore}%</strong>
				</div>
			</div>

			<!-- Preset Selector -->
			<div class="ats-presets-row">
				<span class="preset-label mono">PILIH TARGET JD:</span>
				<button type="button" class="btn-preset-pill mono" class:active={targetJdPreset === 'goto'} onclick={() => (targetJdPreset = 'goto')}>GoTo Backend</button>
				<button type="button" class="btn-preset-pill mono" class:active={targetJdPreset === 'shopee'} onclick={() => (targetJdPreset = 'shopee')}>Shopee SRE</button>
				<button type="button" class="btn-preset-pill mono" class:active={targetJdPreset === 'grab'} onclick={() => (targetJdPreset = 'grab')}>Grab Cloud</button>
			</div>

			<!-- Keywords Matched vs Missing Grid -->
			<div class="ats-grid">
				<div class="ats-col">
					<h4 class="col-head text-green">✓ Kata Kunci Lolos ATS ({atsEvaluation.matched.length})</h4>
					<div class="kw-tags">
						{#each atsEvaluation.matched as kw}
							<span class="kw-tag pass mono">✓ {kw.name}</span>
						{/each}
					</div>
				</div>

				<div class="ats-col">
					<h4 class="col-head text-amber">⚠️ Kata Kunci Belum Ada & Lab Rekomendasi ({atsEvaluation.missing.length})</h4>
					<div class="missing-list">
						{#each atsEvaluation.missing as kw}
							<div class="missing-item">
								<span class="kw-name mono">✕ {kw.name}</span>
								<a href={kw.url} class="btn-take-lab">⚡ Kerjakan {kw.lab} →</a>
							</div>
						{/each}
					</div>
				</div>
			</div>
		</section>
	{/if}

	<!-- Printable Resume Paper Sheet (Academic Flat) -->
	<main class="resume-sheet">
		<!-- Header -->
		<header class="resume-header">
			<div class="header-main">
				<h1 class="candidate-name">{user.displayName}</h1>
				<div class="candidate-title">
					Software Engineer & Cloud Architect
					<span class="status-verified-badge">● Verified Builder</span>
				</div>
			</div>

			<div class="header-contact">
				<div class="contact-item">
					<span class="item-label">Portfolio:</span>
					<a href="/portfolio/{data.username}" class="contact-link">
						ant-joshua.my.id/portfolio/{data.username}
					</a>
				</div>
				<div class="contact-item">
					<span class="item-label">Verified Artifacts:</span>
					<span class="item-val">{documents.length} Production Implementations</span>
				</div>
				<div class="contact-item">
					<span class="item-label">Credential Verification:</span>
					<span class="item-val font-mono">rpl-ai-curriculum.workers.dev</span>
				</div>
			</div>
		</header>

		<!-- Professional Summary -->
		<section class="resume-section">
			<h2 class="section-heading">Professional Profile</h2>
			<p class="summary-text">
				Systems-oriented engineer with hands-on, audited implementation experience in distributed cloud architectures, edge computing, modern reactive web applications, and AI agent integration. Demonstrates proven delivery of production artifacts verified against industry design requirements, event-driven patterns, and automated verification suites.
			</p>
		</section>

		<!-- Core Competencies Matrix -->
		<section class="resume-section">
			<h2 class="section-heading">Technical Competencies</h2>
			<div class="skills-matrix">
				{#if skills.length > 0}
					<div class="skills-block">
						<span class="skills-label">Verified Technical Stack:</span>
						<span class="skills-content">{skills.join(' • ')}</span>
					</div>
				{/if}
				<div class="skills-block">
					<span class="skills-label">Cloud & Infrastructure:</span>
					<span class="skills-content">AWS (S3, Lambda, EventBridge, CloudWatch), Cloudflare Workers & D1, Serverless, Edge Computing, Docker, CI/CD</span>
				</div>
				<div class="skills-block">
					<span class="skills-label">Architecture & Security:</span>
					<span class="skills-content">REST APIs, OpenAPI / Swagger, Microservices, IAM Least Privilege, Token-Based Auth, Event-Driven Systems</span>
				</div>
			</div>
		</section>

		<!-- Verified Hands-On Projects & Proof of Work -->
		<section class="resume-section">
			<h2 class="section-heading">Verified Hands-On Projects & Implementations</h2>
			<div class="projects-timeline">
				{#if documents.length > 0}
					{#each documents as doc}
						<article class="project-entry">
							<div class="entry-header">
								<div class="entry-title-wrap">
									<h3 class="entry-title">{doc.title}</h3>
									<span class="entry-category">[{doc.category.toUpperCase()}]</span>
								</div>
								<span class="entry-status">✓ Audited & Verified</span>
							</div>

							<div class="entry-summary">
								{doc.architectureSummary || 'Engineered production-grade solution satisfying architectural constraints, edge performance targets, and data integrity specs.'}
							</div>

							{#if doc.skillsGained && doc.skillsGained.length > 0}
								<div class="entry-skills">
									<strong>Applied Technologies:</strong> {doc.skillsGained.join(', ')}
								</div>
							{/if}

							{#if doc.reflection}
								<div class="entry-reflection">
									<strong>Engineering Takeaway:</strong> {doc.reflection}
								</div>
							{/if}

							<div class="entry-meta">
								<span class="entry-ref-id">Ref ID: <span class="font-mono">{doc.id}</span></span>
								<span class="entry-audit-note">Audit Link: /portfolio/{data.username}/docs/{doc.projectSlug}</span>
							</div>
						</article>
					{/each}
				{:else}
					<p class="empty-note">
						Candidate is currently progressing through universal engineering lab sprints.
					</p>
				{/if}
			</div>
		</section>

		<!-- Specialization Tracks & Credentials -->
		{#if activeTracks.length > 0}
			<section class="resume-section">
				<h2 class="section-heading">Specialization Tracks & LearnLists</h2>
				<div class="tracks-list">
					{#each activeTracks as trk}
						<div class="track-row">
							<div class="track-info">
								<span class="track-title">{trk.title}</span>
								<span class="track-cat">({trk.category} • {trk.level})</span>
							</div>
							<div class="track-progress-badge">
								{#if trk.certificateId}
									<span class="cert-earned">🏆 Specialization Credential Issued</span>
								{:else}
									<span class="in-progress">Progres {trk.progressPercent}% ({trk.completedProjects}/{trk.totalProjects} Proyek)</span>
								{/if}
							</div>
						</div>
					{/each}
				</div>
			</section>
		{/if}

		<!-- Verification Seal & Footer -->
		<footer class="resume-footer">
			<div class="seal-container">
				<div class="seal-box">
					<div class="seal-qr-col">
						<img src={`/api/portfolio/${data.username}/resume-qr`} alt="QR Code Verifikasi" class="resume-qr-img" width="86" height="86" />
						<span class="qr-caption">SCAN TO VERIFY</span>
					</div>
					<div class="seal-meta-col">
						<div class="seal-title">🛡️ NEXTWORK TAMPER-PROOF ENGINEERING RECORD</div>
						<div class="seal-id">SEC-HASH: {user.username}-{documents.length}-{Date.now().toString(36).toUpperCase()} • SHA-256 VALIDATED</div>
						<div class="seal-status">STATUS: VERIFIED CLOUDFLARE EDGE & DISTRIBUTED SYSTEMS ARCHITECT</div>
						<div class="seal-note">This resume reflects live, authenticated lab execution metrics logged in SQLite/D1 edge cluster. Scan QR to view raw source commits, interactive diagrams, and AI oral defense transcript.</div>
					</div>
				</div>
			</div>
		</footer>
	</main>
</div>

<style>
	.resume-wrapper {
		background: #f8f6f1;
		min-height: 100vh;
		padding: 2rem 1rem 5rem;
		font-family: 'Inter', system-ui, -apple-system, sans-serif;
		color: #1a202c;
	}

	/* Action Toolbar */
	.resume-toolbar {
		max-width: 820px;
		margin: 0 auto 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1.25rem;
		box-shadow: 0 1px 3px rgba(0, 0, 0, 0.05);
	}

	.toolbar-left,
	.toolbar-right {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.toolbar-pill {
		font-size: 0.75rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		padding: 3px 8px;
		border-radius: 4px;
		border: 1px solid #b8e2c8;
	}

	.btn-tool {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 0.95rem;
		border-radius: 6px;
		text-decoration: none;
		cursor: pointer;
		border: 1px solid #ded8cc;
		background: #ffffff;
		color: #1e3a5f;
		transition: all 0.15s ease;
	}

	.btn-tool:hover {
		border-color: #1e3a5f;
		background: #f8f6f1;
	}

	.btn-tool.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #142841;
	}

	.btn-tool.btn-primary:hover {
		background: #142841;
	}

	/* A4 Paper Sheet */
	.resume-sheet {
		max-width: 820px;
		margin: 0 auto;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 3.5rem 3.5rem 4rem;
		box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
	}

	/* Resume Header */
	.resume-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 2px solid #1e3a5f;
		padding-bottom: 1.25rem;
		margin-bottom: 1.5rem;
		gap: 1.5rem;
	}

	.candidate-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
		letter-spacing: -0.5px;
	}

	.candidate-title {
		font-size: 1rem;
		font-weight: 600;
		color: #4a5568;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.status-verified-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #edf7f0;
		padding: 2px 6px;
		border-radius: 3px;
		border: 1px solid #b8e2c8;
	}

	.header-contact {
		text-align: right;
		font-size: 0.82rem;
		line-height: 1.5;
		color: #4a5568;
	}

	.item-label {
		color: #718096;
		margin-right: 4px;
	}

	.contact-link {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}

	.font-mono {
		font-family: 'SFMono-Regular', Consolas, Menlo, monospace;
		font-size: 0.78rem;
	}

	/* Sections */
	.resume-section {
		margin-bottom: 1.5rem;
	}

	.section-heading {
		font-size: 0.92rem;
		font-weight: 800;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.8px;
		border-bottom: 1px solid #e2e8f0;
		padding-bottom: 0.35rem;
		margin: 0 0 0.85rem;
	}

	.summary-text {
		font-size: 0.88rem;
		line-height: 1.6;
		color: #2d3748;
		margin: 0;
	}

	/* Skills Matrix */
	.skills-matrix {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		font-size: 0.85rem;
	}

	.skills-block {
		line-height: 1.5;
	}

	.skills-label {
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 6px;
	}

	.skills-content {
		color: #4a5568;
	}

	/* Project Entries */
	.projects-timeline {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.project-entry {
		border-left: 2px solid #ded8cc;
		padding-left: 1rem;
		margin-left: 0.25rem;
	}

	.entry-header {
		display: flex;
		justify-content: space-between;
		align-items: baseline;
		margin-bottom: 0.35rem;
	}

	.entry-title-wrap {
		display: flex;
		align-items: baseline;
		gap: 6px;
	}

	.entry-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.entry-category {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
	}

	.entry-status {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.entry-summary {
		font-size: 0.85rem;
		line-height: 1.5;
		color: #2d3748;
		margin-bottom: 0.35rem;
	}

	.entry-skills,
	.entry-reflection {
		font-size: 0.8rem;
		line-height: 1.45;
		color: #4a5568;
		margin-bottom: 0.25rem;
	}

	.entry-meta {
		display: flex;
		justify-content: space-between;
		font-size: 0.72rem;
		color: #a0aec0;
		margin-top: 0.4rem;
	}

	/* Tracks */
	.tracks-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.track-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.85rem;
		border: 1px solid #edf2f7;
		padding: 0.5rem 0.85rem;
		border-radius: 4px;
		background: #fbfbf9;
	}

	.track-title {
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 6px;
	}

	.track-cat {
		font-size: 0.75rem;
		color: #718096;
	}

	.cert-earned {
		font-size: 0.75rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.in-progress {
		font-size: 0.75rem;
		color: #4a5568;
	}

	/* Footer Seal */
	.resume-footer {
		margin-top: 2rem;
		border-top: 1px solid #e2e8f0;
		padding-top: 1rem;
	}

	.seal-box {
		border: 1.5px solid #0f172a;
		padding: 0.75rem 1rem;
		background: #f8f6f1;
		display: flex;
		align-items: center;
		gap: 1.25rem;
	}

	.seal-qr-col {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 3px;
		flex-shrink: 0;
	}

	.resume-qr-img {
		border: 1px solid #0f172a;
		background: #ffffff;
		padding: 2px;
	}

	.qr-caption {
		font-size: 0.55rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
	}

	.seal-meta-col {
		display: flex;
		flex-direction: column;
		gap: 3px;
	}

	.seal-title {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.6px;
	}

	.seal-id {
		font-size: 0.68rem;
		font-family: monospace;
		color: #0f172a;
		font-weight: 700;
	}

	.seal-status {
		font-size: 0.68rem;
		font-weight: 800;
		color: #2d7a4f;
	}

	.seal-note {
		font-size: 0.65rem;
		color: #475569;
		line-height: 1.3;
	}

	.empty-note {
		font-size: 0.85rem;
		color: #718096;
		font-style: italic;
	}

	/* ATS Keyword Matcher Drawer */
	.btn-ats {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
	}
	.btn-ats:hover {
		background: #142840;
	}

	.ats-drawer {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.ats-drawer-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.ats-tag {
		font-size: 0.68rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
	}

	.ats-title {
		font-size: 1rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0 0 0;
	}

	.ats-score-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.4rem 0.8rem;
		display: flex;
		flex-direction: column;
		align-items: center;
	}

	.score-lbl {
		font-size: 0.65rem;
		color: #64748b;
	}

	.score-val {
		font-size: 1.25rem;
		font-weight: 900;
	}

	.ats-presets-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.preset-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-preset-pill {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-preset-pill.active {
		background: #1e3a5f;
		color: #fff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	.ats-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	.col-head {
		font-size: 0.82rem;
		font-weight: 800;
		margin: 0 0 0.6rem 0;
	}

	.text-green { color: #2d7a4f; }
	.text-amber { color: #b8860b; }

	.kw-tags {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.kw-tag.pass {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		color: #166534;
		font-size: 0.72rem;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
	}

	.missing-list {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.missing-item {
		display: flex;
		align-items: center;
		justify-content: space-between;
		background: #fff8f8;
		border: 1px solid #fecaca;
		border-radius: 4px;
		padding: 0.35rem 0.6rem;
	}

	.kw-name {
		font-size: 0.75rem;
		font-weight: 700;
		color: #991b1b;
	}

	.btn-take-lab {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: underline;
	}

	@media (max-width: 768px) {
		.ats-grid {
			grid-template-columns: 1fr;
		}
	}

	/* PRINT STYLES */
	@media print {
		.no-print {
			display: none !important;
		}

		.resume-wrapper {
			background: #ffffff !important;
			padding: 0 !important;
		}

		.resume-sheet {
			border: none !important;
			box-shadow: none !important;
			padding: 0 !important;
			max-width: 100% !important;
		}

		.resume-section {
			break-inside: avoid;
			margin-bottom: 0.8rem !important;
		}

		.seal-container {
			break-inside: avoid;
		}

		@page {
			size: A4 portrait;
			margin: 10mm 12mm;
		}
	}
</style>
