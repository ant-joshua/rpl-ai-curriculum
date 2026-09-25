<script lang="ts">
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			learnlist: any;
		};
	}>();

	let learnlist = $state(data.learnlist);
	let isEnrolling = $state(false);
	let isClaiming = $state(false);
	let isBookmarking = $state(false);
	let isForking = $state(false);
	let copiedLink = $state(false);

	// Tabs: 'roadmap' | 'defense' | 'resume' | 'submissions' | 'radar' | 'adr'
	let activeTab = $state<'roadmap' | 'defense' | 'resume' | 'submissions' | 'radar' | 'adr'>('roadmap');

	// --- ADR Matrix State ---
	let adrFilter = $state<'all' | 'compute' | 'storage' | 'ai' | 'cache'>('all');
	let adrCopied = $state(false);

	const adrDecisions = [
		{
			id: 'ADR-001',
			title: 'Edge V8 Isolates vs Containerized Node.js',
			category: 'compute',
			status: 'Accepted (Production Standard)',
			context: 'Kebutuhan response time p95 di bawah 30ms secara global tanpa cold start lag pada ribuan edge POP.',
			decision: 'Gunakan Cloudflare Workers (V8 Isolates) untuk routing & SSR, bukan Docker/Node container di region tunggal.',
			consequences: [
				'✅ 0ms cold start latency di 300+ edge locations',
				'✅ Zero egress cost model dibanding AWS ECS/Fargate',
				'⚠️ 128MB RAM dan 30s CPU limit per request (heavy background processing diarahkan ke Cloudflare Queues)'
			],
			metrics: {
				coldStart: '0-5 ms vs 450-2500 ms',
				p95Latency: '14 ms global edge',
				bandwidthCost: '$0.00 / GB Egress'
			}
		},
		{
			id: 'ADR-002',
			title: 'Edge SQLite (Cloudflare D1) vs Centralized PostgreSQL',
			category: 'storage',
			status: 'Accepted (Hybrid Read-Replicated)',
			context: 'Database latency round-trip lintas benua memperlambat TTFB jika queries menembus single-region Postgres.',
			decision: 'Deploy Cloudflare D1 (SQLite serverless) dengan automated read-replication di edge untuk data materi dan profil.',
			consequences: [
				'✅ Microsecond local read queries via micro-cache (cachedDbFirst)',
				'✅ Biaya operasional $0.75 per million write rows tanpa biaya idle server',
				'⚠️ Single primary write sequencer; query analitik berat dipecah via batching'
			],
			metrics: {
				coldStart: '0 ms',
				p95Latency: '3 ms read / 45 ms write',
				bandwidthCost: 'Included in D1 compute'
			}
		},
		{
			id: 'ADR-003',
			title: 'Edge 9router Gateway vs External Third-Party SaaS API',
			category: 'ai',
			status: 'Accepted (Edge-Colocated Gateway)',
			context: 'Interaksi Socratic AI Co-pilot dan evaluasi defense butuh latency stabil tanpa lonjakan network round-trip 800ms.',
			decision: 'Manfaatkan 9router edge gateway dengan model deepseek-v4-flash dan fallback deterministik terenkapsulasi.',
			consequences: [
				'✅ Co-located edge subrequest latency (<25ms ke upstream gateway)',
				'✅ Resilient fallback otomatis saat rate limit atau upstream anomaly',
				'⚠️ Token budget dikontrol ketat via sliding window edge rate limiter'
			],
			metrics: {
				coldStart: 'Sub-millisecond connection',
				p95Latency: '320 ms Time To First Token',
				bandwidthCost: 'Local edge loopback'
			}
		},
		{
			id: 'ADR-004',
			title: 'Cloudflare R2 Blob & KV vs AWS S3 & Redis Cluster',
			category: 'cache',
			status: 'Accepted (Zero-Egress Tier)',
			context: 'Distribusi video materi, slide presentasi, dan artefak Proof of Work PDF memakan kuota bandwidth egress masif.',
			decision: 'Penyimpanan berkas menggunakan R2 Object Storage dan KV Cache bertingkat.',
			consequences: [
				'✅ $0.00 Egress fees permanen (S3 membebankan ~$0.09/GB)',
				'✅ Native integration via platform.env.ASSETS_BUCKET',
				'⚠️ KV memiliki sifat eventually consistent (konvergensi 60 detik secara global)'
			],
			metrics: {
				coldStart: 'Instant HTTP Range',
				p95Latency: '18 ms media fetch',
				bandwidthCost: '$0.00 Egress Bandwidth'
			}
		}
	];

	let filteredAdrs = $derived(
		adrFilter === 'all' ? adrDecisions : adrDecisions.filter((a) => a.category === adrFilter)
	);

	function copyAdrMarkdown() {
		const md = filteredAdrs
			.map(
				(a) =>
					`# ${a.id}: ${a.title}\n**Status:** ${a.status}\n**Category:** ${a.category.toUpperCase()}\n\n### Context\n${a.context}\n\n### Decision\n${a.decision}\n\n### Key Metrics\n- Cold Start: ${a.metrics.coldStart}\n- p95 Latency: ${a.metrics.p95Latency}\n- Cost Profile: ${a.metrics.bandwidthCost}\n\n### Consequences\n${a.consequences.join('\n')}\n`
			)
			.join('\n---\n\n');
		navigator.clipboard.writeText(md);
		adrCopied = true;
		setTimeout(() => (adrCopied = false), 3000);
	}

	// --- Architecture Cost Calculator State ---
	let calcRps = $state(1500);
	let calcReadPct = $state(85);
	let calcStorageGb = $state(80);
	let calcAiQueriesPerDay = $state(5000);
	let calcReportCopied = $state(false);

	let calcMetrics = $derived.by(() => {
		const totalMonthlyReqs = calcRps * 86400 * 30;
		const totalReqMillions = totalMonthlyReqs / 1_000_000;
		const writeReqMillions = (totalMonthlyReqs * ((100 - calcReadPct) / 100)) / 1_000_000;
		const estBandwidthGb = (totalMonthlyReqs * 2.5) / (1024 * 1024);

		// Cloudflare Edge Stack (with 70% Edge Cache Hit Ratio)
		const cfWorkers = 5 + Math.max(0, (totalReqMillions - 10) * 0.35);
		const cfD1 = writeReqMillions * 0.50; // D1 micro-cached reads
		const cfR2 = calcStorageGb * 0.015; // zero egress fee
		const cfAi = calcAiQueriesPerDay * 30 * 0.0002;
		const cfTotal = Math.round(cfWorkers + cfD1 + cfR2 + cfAi);

		// AWS Traditional Multi-AZ Stack (40 RPS sustained per container task)
		const awsAlb = 58;
		const ecsTasks = Math.max(2, Math.ceil(calcRps / 40));
		const awsEcs = ecsTasks * 38;
		const awsRds = 220 + writeReqMillions * 0.25;
		const awsEgress = estBandwidthGb * 0.09; // AWS $0.09/GB egress fee
		const awsAi = calcAiQueriesPerDay * 30 * 0.002;
		const awsTotal = Math.round(awsAlb + awsEcs + awsRds + awsEgress + awsAi);

		const savings = Math.max(0, awsTotal - cfTotal);
		const savingsPct = awsTotal > 0 ? Math.round((savings / awsTotal) * 100) : 0;

		return {
			totalReqMillions: totalReqMillions.toFixed(1),
			estBandwidthGb: Math.round(estBandwidthGb),
			cfTotal,
			cfWorkers: Math.round(cfWorkers),
			cfD1: Math.round(cfD1),
			cfR2: Math.round(cfR2),
			cfAi: Math.round(cfAi),
			awsTotal,
			awsAlb: Math.round(awsAlb),
			awsEcs: Math.round(awsEcs),
			awsRds: Math.round(awsRds),
			awsEgress: Math.round(awsEgress),
			awsAi: Math.round(awsAi),
			savings,
			savingsPct
		};
	});

	function copyCostAnalysisMarkdown() {
		const m = calcMetrics;
		const md = `### 📊 Architecture Cost & Latency Benchmark Report
**Target Load:** ${calcRps.toLocaleString()} RPS (~${m.totalReqMillions}M reqs/mo)
**Read / Write Ratio:** ${calcReadPct}% Read / ${100 - calcReadPct}% Write
**Persistent Storage:** ${calcStorageGb} GB
**AI Co-Pilot Invocations:** ${(calcAiQueriesPerDay * 30).toLocaleString()} / month

#### ☁️ Cloudflare Edge Architecture: $${m.cfTotal.toLocaleString()} / mo
- Workers Compute (300+ Edge POPs): $${m.cfWorkers.toLocaleString()}
- Cloudflare D1 Edge SQLite: $${m.cfD1.toLocaleString()}
- R2 Object Storage (Zero Egress): $${m.cfR2.toLocaleString()}
- Edge 9router Inference: $${m.cfAi.toLocaleString()}
- **Estimated p95 Global Latency:** 14-25 ms

#### 🏢 AWS Multi-Region Container Architecture: $${m.awsTotal.toLocaleString()} / mo
- ALB + WAF Ingress: $${m.awsAlb.toLocaleString()}
- ECS Fargate Compute Tasks: $${m.awsEcs.toLocaleString()}
- RDS Multi-AZ PostgreSQL: $${m.awsRds.toLocaleString()}
- CloudFront / S3 Data Egress ($0.09/GB): $${m.awsEgress.toLocaleString()}
- External OpenAI API: $${m.awsAi.toLocaleString()}
- **Estimated p95 Global Latency:** 120-220 ms

---
**Net Monthly Savings:** $${m.savings.toLocaleString()} / month (${m.savingsPct}% Cost Reduction)
*Generated via NextWork LMS Architecture Decision Lab*`;

		navigator.clipboard.writeText(md);
		calcReportCopied = true;
		setTimeout(() => (calcReportCopied = false), 3000);
	}

	// --- AI Architecture Defense State ---
	let defenseLoading = $state(false);
	let defenseSubmitting = $state(false);
	let defenseQuestions = $state<any[]>([]);
	let defenseAnswers = $state<string[]>(['', '', '']);
	let defenseEvaluation = $state<any>(null);
	let hasDefended = $state(false);
	let isMockDefense = $state(false);

	// --- ATS Resume Exporter State ---
	let resumeFormat = $state<'plain' | 'markdown' | 'latex'>('plain');
	let copiedResume = $state(false);

	// --- Track Syllabus & Reimbursement Proposal Modal State ---
	let showReimbursementModal = $state(false);
	let copiedReimbursementProposal = $state(false);

	function copyReimbursementProposalMarkdown() {
		const partsSummary = (learnlist.parts || [])
			.map(
				(p: any, idx: number) =>
					`**Part ${idx + 1}: ${p.title}** (${p.durationHrs} Jam)\n` +
					(p.projects || []).map((pr: any) => `  - Milestone: ${pr.title} (\`${pr.slug}\`) - ${pr.skills?.join(', ') || 'Systems'}`).join('\n')
			)
			.join('\n\n');

		const md = `### 📑 Curriculum Syllabus & Professional Training Reimbursement Proposal
**Document Ref:** NW-REIMB-${(learnlist.slug || 'track').toUpperCase()}-2026
**Curriculum Track:** ${learnlist.title}
**Difficulty / Scope:** ${learnlist.level || 'Intermediate / Advanced'} Systems Architecture
**Total Estimated Learning Time:** ${learnlist.estimatedHours || 40} Jam (${(learnlist.parts || []).length} Parts, ${learnlist.totalProjects || 4} Production Milestones)
**Verification Method:** Cryptographic Proof of Work + AI Architecture Defense (Threshold: >= 75/100)

#### 🎯 Executive Objective & Business Value
This specialization curriculum directly equips engineering personnel with practical competence in edge systems design, V8 isolates concurrency, transactional data pipelines, and production co-pilot development. The course incorporates hands-on milestone verification rather than passive video lectures.

#### 📚 Detailed Modular Curriculum Syllabus
${partsSummary}

#### 🛡️ Rigorous Technical Verification Standard
- **Code Artifacts Verification:** Students commit real repositories evaluated on cryptographic integrity.
- **Oral Architecture Defense:** Real-time AI Principal Architect evaluation covering failure modes, latency budgets, and trade-off matrices.
- **Accreditation:** Specialization Certificate and OpenGraph Badge published to public registry.

---
**Applicant Sign-off:** ___________________________   **Date:** 2026-09-25
**Manager Approval:**  ___________________________   **Status:** [ APPROVED / PENDING ]
*Generated via NextWork LMS Accreditation Portal*`;

		navigator.clipboard.writeText(md);
		copiedReimbursementProposal = true;
		setTimeout(() => (copiedReimbursementProposal = false), 2500);
	}

	onMount(async () => {
		if (learnlist?.slug) {
			checkDefenseStatus();
		}
	});

	async function checkDefenseStatus() {
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}/defense`);
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.defense) {
					hasDefended = Boolean(json.defense.passed);
					defenseEvaluation = json.defense;
				}
			}
		} catch {
			// Non-blocking
		}
	}

	async function loadDefenseQuestions() {
		defenseLoading = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}/defense`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'generate' })
			});
			const json = await res.json();
			if (json.success && Array.isArray(json.questions)) {
				defenseQuestions = json.questions;
				defenseAnswers = json.questions.map(() => '');
			} else {
				addToast(json.error || 'Gagal memuat pertanyaan defense.', 'error');
			}
		} catch {
			addToast('Network error memuat defense.', 'error');
		} finally {
			defenseLoading = false;
		}
	}

	async function submitDefenseAnswers() {
		const unanswered = defenseAnswers.some((a) => !a.trim());
		if (unanswered) {
			addToast('Harap jawab ketiga pertanyaan arsitektur secara lengkap.', 'error');
			return;
		}

		defenseSubmitting = true;
		try {
			const payload = defenseQuestions.map((q, idx) => ({
				questionId: q.id,
				category: q.category,
				question: q.question,
				answer: defenseAnswers[idx] || ''
			}));

			const res = await fetch(`/api/learnlists/${learnlist.slug}/defense`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'evaluate', answers: payload, isMock: isMockDefense })
			});
			const json = await res.json();

			if (json.success && json.evaluation) {
				defenseEvaluation = json.evaluation;
				if (isMockDefense) {
					addToast(`🧪 Hasil Latihan Mock Defense: ${json.evaluation.score}/100 (${json.evaluation.verdict}). Latihan tidak memengaruhi status sertifikasi.`, 'info');
				} else {
					hasDefended = Boolean(json.evaluation.passed);
					if (hasDefended) {
						addToast(`🎉 Selamat! Kamu lulus Architecture Defense (Skor: ${json.evaluation.score}/100, +${json.evaluation.awardedXp} XP)!`, 'success');
					} else {
						addToast(`⚠️ Skor Defense: ${json.evaluation.score}/100. Diperlukan revisi teknis untuk mencapai batas 75.`, 'warning');
					}
				}
			} else {
				addToast(json.error || 'Evaluasi defense gagal.', 'error');
			}
		} catch {
			addToast('Network error saat evaluasi defense.', 'error');
		} finally {
			defenseSubmitting = false;
		}
	}

	async function handleEnroll() {
		if (!learnlist) return;
		isEnrolling = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'enroll' }),
			});
			const json = await res.json();
			if (json.success) {
				learnlist.enrollment.isEnrolled = true;
				addToast(`Enrolled in ${learnlist.title}!`, 'success');
			} else {
				addToast(json.error || 'Failed to enroll.', 'error');
			}
		} catch {
			addToast('Network error enrolling in track.', 'error');
		} finally {
			isEnrolling = false;
		}
	}

	async function handleToggleBookmark() {
		if (!learnlist) return;
		isBookmarking = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'bookmark' }),
			});
			const json = await res.json();
			if (json.success) {
				learnlist.isBookmarked = json.isBookmarked;
				addToast(json.message, 'success');
			} else {
				addToast(json.error || 'Failed to bookmark.', 'error');
			}
		} catch {
			addToast('Network error.', 'error');
		} finally {
			isBookmarking = false;
		}
	}

	async function handleForkTrack() {
		if (!learnlist) return;
		isForking = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'fork' }),
			});
			const json = await res.json();
			if (json.success && json.forkedSlug) {
				addToast('🍴 Track berhasil di-fork ke roadmap kustom!', 'success');
				window.location.href = `/explore/learnlists/${json.forkedSlug}`;
			} else {
				addToast(json.error || 'Gagal melakukan fork track.', 'error');
			}
		} catch {
			addToast('Network error saat forking track.', 'error');
		} finally {
			isForking = false;
		}
	}

	async function handleCopyLink() {
		if (!browser) return;
		try {
			await navigator.clipboard.writeText(window.location.href);
			copiedLink = true;
			addToast('Shareable link copied to clipboard!', 'success');
			setTimeout(() => {
				copiedLink = false;
			}, 2500);
		} catch {
			addToast('Failed to copy link.', 'error');
		}
	}

	async function handleClaimCertificate() {
		if (!learnlist) return;

		// Check if defense passed
		if (!hasDefended) {
			addToast('Luluskan Oral Architecture Defense terlebih dahulu (skor >= 75) sebelum klaim sertifikat.', 'warning');
			activeTab = 'defense';
			if (defenseQuestions.length === 0) {
				loadDefenseQuestions();
			}
			return;
		}

		isClaiming = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'claim_certificate' }),
			});
			const json = await res.json();
			if (json.success && json.data) {
				learnlist.enrollment.certificateId = json.data.certificateId;
				addToast('Specialization Certificate Claimed! (+250 XP)', 'success');
				window.location.href = `/certificates/track/${json.data.certificateId}`;
			} else {
				addToast(json.error || 'Failed to claim certificate.', 'error');
			}
		} catch {
			addToast('Network error claiming certificate.', 'error');
		} finally {
			isClaiming = false;
		}
	}

	async function toggleEndorse(sub: any) {
		try {
			const res = await fetch(`/api/verify/pow/${sub.id}/endorse`, { method: 'POST' });
			const json = await res.json();
			if (json.success) {
				sub.endorsed = json.data.endorsed;
				sub.endorsementsCount = json.data.endorsementsCount;
				addToast(json.data.endorsed ? 'Artifact di-endorse! +1 kredibilitas builder.' : 'Endorsement dibatalkan.', 'info');
			} else {
				addToast(json.error || 'Gagal endorse.', 'error');
			}
		} catch {
			addToast('Gagal terhubung ke server.', 'error');
		}
	}

	// 6 Skill Axes for Radar Chart
	const skillAxes = [
		{ id: 'ai', label: 'AI & Agents' },
		{ id: 'cloud', label: 'Cloud & Edge' },
		{ id: 'devops', label: 'DevOps & SRE' },
		{ id: 'cyber', label: 'Cyber Defense' },
		{ id: 'arch', label: 'System Design' },
		{ id: 'data', label: 'Data & Storage' },
	];

	let radarScores = $derived.by(() => {
		const scores: Record<string, number> = {
			ai: 35,
			cloud: 35,
			devops: 30,
			cyber: 25,
			arch: 45,
			data: 30,
		};

		const cat = (learnlist?.category || '').toLowerCase();
		if (cat === 'ai') {
			scores.ai = 95;
			scores.arch = 85;
			scores.data = 75;
			scores.cloud = 70;
		} else if (cat === 'cloud') {
			scores.cloud = 95;
			scores.arch = 90;
			scores.devops = 80;
			scores.cyber = 70;
		} else if (cat === 'devops') {
			scores.devops = 95;
			scores.cloud = 85;
			scores.arch = 80;
			scores.cyber = 75;
		} else if (cat === 'cyber') {
			scores.cyber = 95;
			scores.arch = 85;
			scores.cloud = 75;
			scores.devops = 70;
		} else if (cat === 'data') {
			scores.data = 95;
			scores.arch = 85;
			scores.cloud = 80;
			scores.ai = 70;
		} else {
			scores.arch = 90;
			scores.cloud = 80;
			scores.devops = 75;
			scores.ai = 70;
		}

		// Keyword scoring from projects
		const projs = learnlist?.projects || [];
		projs.forEach((p: any) => {
			const text = `${p.slug} ${p.title} ${(p.techs || []).join(' ')}`.toLowerCase();
			if (text.includes('claude') || text.includes('mcp') || text.includes('vector') || text.includes('rag')) {
				scores.ai = Math.min(100, scores.ai + 5);
			}
			if (text.includes('worker') || text.includes('s3') || text.includes('cdn') || text.includes('kv')) {
				scores.cloud = Math.min(100, scores.cloud + 5);
			}
			if (text.includes('docker') || text.includes('ci/cd') || text.includes('slo') || text.includes('sre')) {
				scores.devops = Math.min(100, scores.devops + 5);
			}
			if (text.includes('jwt') || text.includes('owasp') || text.includes('defense')) {
				scores.cyber = Math.min(100, scores.cyber + 5);
			}
			if (text.includes('sqlite') || text.includes('sql') || text.includes('parquet')) {
				scores.data = Math.min(100, scores.data + 5);
			}
		});

		return scores;
	});

	// SVG Polygon geometry for radar: center (150, 150), radius 100
	let radarPointsString = $derived.by(() => {
		const cx = 150;
		const cy = 150;
		const maxR = 95;
		const totalAxes = skillAxes.length;

		const points = skillAxes.map((axis, i) => {
			const angle = ((Math.PI * 2) / totalAxes) * i - Math.PI / 2;
			const val = radarScores[axis.id] || 40;
			const r = (val / 100) * maxR;
			const x = cx + r * Math.cos(angle);
			const y = cy + r * Math.sin(angle);
			return `${x.toFixed(1)},${y.toFixed(1)}`;
		});

		return points.join(' ');
	});

	// --- Google XYZ ATS Resume Bullets Generator ---
	let resumeBullets = $derived.by(() => {
		const projs = learnlist?.projects || [];
		return projs.map((p: any) => {
			const slug = p.slug || '';
			let plain = '';
			let latex = '';

			if (slug === 'claude-mcp-knowledge-vault') {
				plain = 'Architected a local Model Context Protocol (MCP) server in TypeScript, enabling LLM access to markdown vaults with sub-15ms latency while enforcing AST-based file isolation.';
				latex = '\\resumeItem{Architected a local \\textbf{Model Context Protocol (MCP)} server in TypeScript, enabling LLM access to markdown vaults with \\textbf{sub-15ms latency} while enforcing \\textbf{AST-based file isolation}.}';
			} else if (slug === 'obsidian-semantic-search') {
				plain = 'Engineered an Obsidian semantic search engine utilizing 1536-dim vector embeddings and SQLite vector extension, accelerating cross-vault knowledge retrieval by 4.2x over regex grep.';
				latex = '\\resumeItem{Engineered an Obsidian \\textbf{semantic search engine} utilizing 1536-dim vector embeddings and SQLite vector extension, accelerating cross-vault knowledge retrieval by \\textbf{4.2x over regex grep}.}';
			} else if (slug === 'rag-vector-knowledge-base') {
				plain = 'Implemented an enterprise hybrid RAG pipeline fusing BM25 lexical ranking and dense vector cosine similarity, boosting semantic recall to 94.6% across 5,000+ technical notes.';
				latex = '\\resumeItem{Implemented an enterprise \\textbf{hybrid RAG pipeline} fusing BM25 lexical ranking and dense vector cosine similarity, boosting semantic recall to \\textbf{94.6\\%} across 5,000+ technical notes.}';
			} else if (slug === 'claude-second-brain-daemon') {
				plain = 'Deployed an autonomous background knowledge daemon with bi-directional wikilink graph resolution and auto-tagging, eliminating manual note categorization overhead by 100%.';
				latex = '\\resumeItem{Deployed an autonomous background knowledge daemon with \\textbf{bi-directional wikilink graph resolution} and auto-tagging, eliminating manual note categorization overhead by \\textbf{100\\%}.}';
			} else {
				plain = `Architected and deployed ${p.title} adhering to distributed production standards, achieving 99.9% uptime by implementing resilient architecture patterns and automated test suites.`;
				latex = `\\resumeItem{Architected and deployed \\textbf{${p.title}} adhering to distributed production standards, achieving \\textbf{99.9\\% uptime} by implementing resilient architecture patterns and automated test suites.}`;
			}

			return {
				slug: p.slug,
				title: p.title,
				category: p.category,
				techs: p.techs || [],
				plain,
				markdown: `- **${p.title}**: ${plain}`,
				latex
			};
		});
	});

	let aggregatedResumeText = $derived.by(() => {
		if (resumeFormat === 'plain') {
			return resumeBullets.map((b: any) => `• ${b.plain}`).join('\n\n');
		} else if (resumeFormat === 'markdown') {
			return `### ${learnlist?.title || 'Specialization Track'} (NextWork Technical Authority)\n\n` +
				resumeBullets.map((b: any) => b.markdown).join('\n');
		} else {
			return `\\resumeSubheading\n  {${learnlist?.title || 'Specialization Track'}}{NextWork Authority}\n  {Full-Stack & Cloud Architecture Project Portfolio}{Verified Credential}\n  \\resumeItemListStart\n` +
				resumeBullets.map((b: any) => `    ${b.latex}`).join('\n') +
				`\n  \\resumeItemListEnd`;
		}
	});

	async function handleCopyResume() {
		if (!browser) return;
		try {
			await navigator.clipboard.writeText(aggregatedResumeText);
			copiedResume = true;
			addToast(`Resume bullets (${resumeFormat.toUpperCase()}) berhasil disalin!`, 'success');
			setTimeout(() => {
				copiedResume = false;
			}, 2500);
		} catch {
			addToast('Gagal menyalin teks resume.', 'error');
		}
	}
</script>

<svelte:head>
	{#if learnlist}
		<title>{learnlist.title} — LearnList Roadmap | NextWork</title>
		<meta name="description" content={learnlist.description} />
	{:else}
		<title>LearnList Not Found | NextWork</title>
	{/if}
</svelte:head>

{#if !learnlist}
	<div class="not-found-container">
		<div class="not-found-card">
			<div class="not-found-icon">🔍</div>
			<h1>LearnList Not Found</h1>
			<p>Track yang kamu cari tidak ditemukan atau telah diarsipkan.</p>
			<a href="/explore/learnlists" class="btn-back">← Back to All LearnLists</a>
		</div>
	</div>
{:else}
	<div class="learnlist-detail-page">
		<!-- Top Breadcrumbs -->
		<div class="top-nav-bar">
			<div class="nav-inner">
				<a href="/explore/learnlists" class="breadcrumb-link">← All LearnLists</a>
				<span class="bc-sep">/</span>
				<span class="bc-cat">{learnlist.category.toUpperCase()}</span>
				<span class="bc-sep">/</span>
				<span class="bc-current">{learnlist.title}</span>
			</div>
			<div class="nav-right">
				{#if learnlist.forkedFrom}
					<span class="fork-tag">🍴 Forked from {learnlist.forkedFrom}</span>
				{/if}
			</div>
		</div>

		<!-- Hero Section -->
		<header class="roadmap-hero">
			<div class="hero-content">
				<div class="hero-badges">
					<span class="badge-cat">{learnlist.category.toUpperCase()} ROADMAP</span>
					<span class="badge-level">{learnlist.level}</span>
					<span class="badge-hours">⏱️ {learnlist.estimatedHours} Hours Total</span>
					<span class="badge-projects">📦 {learnlist.totalProjects} Projects</span>
					{#if hasDefended}
						<span class="badge-defense-passed">DEFENSE PASSED ({defenseEvaluation?.score || 85}%)</span>
					{/if}
					{#if learnlist.userId}
						<span class="badge-community">COMMUNITY CURATED</span>
					{/if}
				</div>

				<h1 class="hero-title">{learnlist.title}</h1>
				<p class="hero-desc">{learnlist.description}</p>

				<!-- Action Buttons -->
				<div class="hero-actions">
					{#if learnlist.isFullyCompleted && !learnlist.enrollment.certificateId}
						<button class="btn-claim-cert" disabled={isClaiming} onclick={handleClaimCertificate}>
							<span>🎓 Claim Verified Certificate (+250 XP)</span>
						</button>
					{:else if learnlist.enrollment.certificateId}
						<a href={`/certificates/track/${learnlist.enrollment.certificateId}`} class="btn-view-cert">
							<span>🏆 View Verified Certificate</span>
						</a>
					{:else if !learnlist.enrollment.isEnrolled}
						<button class="btn-enroll" disabled={isEnrolling} onclick={handleEnroll}>
							<span>⚡ Enroll in Track (+50 XP)</span>
						</button>
					{:else}
						<div class="enrolled-indicator">
							<span class="enrolled-dot"></span>
							<span>Enrolled in Track</span>
						</div>
					{/if}

					<button class="btn-action-secondary" onclick={() => (activeTab = 'defense')}>
						<span>{hasDefended ? '🛡️ Defense Passed' : '🛡️ Oral Defense'}</span>
					</button>

					<button class="btn-action-secondary" onclick={() => (activeTab = 'resume')}>
						<span>📄 ATS Resume Bullets</span>
					</button>

					<button class="btn-action-secondary" onclick={handleForkTrack} disabled={isForking}>
						<span>{isForking ? '🍴 Forking...' : '🍴 Fork Track'}</span>
					</button>

					<button class="btn-action-secondary" onclick={handleToggleBookmark} disabled={isBookmarking}>
						<span>{learnlist.isBookmarked ? '❤️ Bookmarked' : '🤍 Bookmark'}</span>
					</button>

					<button class="btn-action-secondary" onclick={handleCopyLink}>
						<span>{copiedLink ? '✓ Copied!' : '🔗 Share Link'}</span>
					</button>

					<button class="btn-action-secondary btn-reimbursement" onclick={() => (showReimbursementModal = true)} title="Buka Dokumen Resmi Silabus & Proposal Reimbursement Pelatihan Kantor">
						<span>📑 Silabus & Reimbursement</span>
					</button>
				</div>
			</div>
		</header>

		<!-- Sub-Nav Tab Switcher -->
		<div class="tabs-nav-bar">
			<div class="tabs-wrapper">
				<button
					class="tab-btn {activeTab === 'roadmap' ? 'active' : ''}"
					onclick={() => (activeTab = 'roadmap')}
				>
					📋 Roadmap & Milestones ({learnlist.totalProjects})
				</button>
				<button
					class="tab-btn {activeTab === 'defense' ? 'active' : ''}"
					onclick={() => {
						activeTab = 'defense';
						if (defenseQuestions.length === 0 && !hasDefended) {
							loadDefenseQuestions();
						}
					}}
				>
					🛡️ Architecture Defense {hasDefended ? '✓' : ''}
				</button>
				<button
					class="tab-btn {activeTab === 'resume' ? 'active' : ''}"
					onclick={() => (activeTab = 'resume')}
				>
					📄 ATS Resume Exporter (Google XYZ)
				</button>
				<button
					class="tab-btn {activeTab === 'submissions' ? 'active' : ''}"
					onclick={() => (activeTab = 'submissions')}
				>
					👥 Proof of Work Submissions ({learnlist.submissions?.length || 0})
				</button>
				<button
					class="tab-btn {activeTab === 'radar' ? 'active' : ''}"
					onclick={() => (activeTab = 'radar')}
				>
					🕸️ Skill Radar & Competency Matrix
				</button>
				<button
					class="tab-btn {activeTab === 'adr' ? 'active' : ''}"
					onclick={() => (activeTab = 'adr')}
				>
					⚖️ ADR Trade-Off Matrix
				</button>
			</div>
		</div>

		<!-- TAB 1: ROADMAP & MILESTONES -->
		{#if activeTab === 'roadmap'}
			<div class="main-layout">
				<!-- Left Column: Parts & Project Roadmap -->
				<div class="roadmap-column">
					<!-- Overall Progress Banner -->
					<div class="overall-progress-card">
						<div class="op-header">
							<div>
								<div class="op-label">TRACK PROGRESS</div>
								<div class="op-status">
									<strong>{learnlist.completedProjects}</strong> of <strong>{learnlist.totalProjects}</strong> milestones completed
								</div>
							</div>
							<div class="op-percentage">{learnlist.progressPercent}%</div>
						</div>
						<div class="op-bar-bg">
							<div class="op-bar-fill" style={`width: ${learnlist.progressPercent}%`}></div>
						</div>
					</div>

					<!-- Parts List -->
					<div class="parts-container">
						{#each learnlist.parts as part (part.partNumber)}
							<section class="part-section">
								<!-- Part Header -->
								<div class="part-header">
									<div class="part-meta">
										<span class="part-num">PART {part.partNumber}</span>
										<span class="part-duration">⏱️ {part.durationHrs} Hours</span>
										<span class="part-count">📂 {part.projects.length} Projects</span>
									</div>
									<h2 class="part-title">{part.title}</h2>
									<p class="part-desc">{part.description}</p>
								</div>

								<!-- Numbered Projects in this Part -->
								<div class="projects-list">
									{#each part.projects as proj}
										<div class="project-card {proj.isCompleted ? 'completed-card' : ''}">
											<!-- Number / Checkmark Badge -->
											<div class="project-order-col">
												{#if proj.isCompleted}
													<div class="order-badge completed" title="Milestone Completed">
														✓
													</div>
												{:else}
													<div class="order-badge">
														{proj.order}
													</div>
												{/if}
											</div>

											<!-- Project Content -->
											<div class="project-body">
												<div class="project-top-row">
													<div class="project-meta-badges">
														<span class="pm-diff {proj.difficulty}">{proj.difficulty.toUpperCase()}</span>
														<span class="pm-time">⏱️ {proj.timeEstimate}</span>
														<span class="pm-steps">{proj.stepsCount} Architecture Steps</span>
													</div>
													{#if proj.isCompleted}
														<span class="status-verified-badge">VERIFIED PASS</span>
													{/if}
												</div>

												<h3 class="project-title">{proj.title}</h3>
												<p class="project-desc">{proj.description}</p>

												{#if proj.scenario}
													<div class="project-scenario-box">
														<span class="scenario-label">Mission Scenario:</span>
														<span class="scenario-text">{proj.scenario}</span>
													</div>
												{/if}

												<!-- Tech Badges -->
												<div class="project-tech-tags">
													{#each (proj.techs || []).slice(0, 5) as tech}
														<span class="tech-badge">{tech}</span>
													{/each}
												</div>

												<!-- Action Footer -->
												<div class="project-actions">
													<a href={`/projects/${proj.slug}/workspace`} class="btn-launch-ws">
														Launch Workspace 🚀
													</a>
													<a href={`/projects/${proj.slug}`} class="btn-guide">
														View Lab Guide 📖
													</a>
												</div>
											</div>
										</div>
									{/each}
								</div>
							</section>
						{/each}
					</div>
				</div>

				<!-- Right Column: Sticky Roadmap Info & Certificate Box -->
				<aside class="sidebar-column">
					<!-- Certificate Preview Box -->
					<div class="cert-box">
						<div class="cert-box-header">
							<span class="cert-kicker">OFFICIAL VERIFICATION</span>
							<h3 class="cert-heading">Specialization Certificate</h3>
						</div>
						<div class="cert-preview-card">
							<div class="cert-seal">🎓</div>
							<div class="cert-title-preview">{learnlist.title}</div>
							<div class="cert-meta-sub">NextWork Technical Authority</div>
							<div class="cert-qr-mock">
								<span class="qr-label">TAMPER-PROOF QR HASH</span>
							</div>
						</div>
						<div class="cert-requirement">
							<!-- Gatekeeper Defense Status -->
							<div class="defense-gate-status {hasDefended ? 'gate-passed' : 'gate-pending'}">
								<span class="gate-icon">{hasDefended ? '✅' : '🛡️'}</span>
								<div class="gate-info">
									<strong class="gate-title">Architecture Defense Gate</strong>
									<span class="gate-sub">
										{hasDefended
											? `Passed (Score: ${defenseEvaluation?.score || 85}/100)`
											: 'Oral defense required before certificate claim.'}
									</span>
								</div>
								{#if !hasDefended}
									<button
										type="button"
										class="btn-gate-link"
										onclick={() => {
											activeTab = 'defense';
											if (defenseQuestions.length === 0) loadDefenseQuestions();
										}}
									>
										Defend ➔
									</button>
								{/if}
							</div>

							{#if learnlist.isFullyCompleted && hasDefended}
								<p class="req-met">✓ All projects & oral defense cleared! Klaim sertifikat untuk resume ATS kamu.</p>
								<button class="btn-claim-box" disabled={isClaiming} onclick={handleClaimCertificate}>
									Claim Certificate (+250 XP)
								</button>
							{:else}
								<p class="req-unmet">
									Selesaikan seluruh {learnlist.totalProjects} proyek dan luluskan Oral Architecture Defense untuk membuka sertifikat ini.
								</p>
								<div class="req-progress-label">
									Progress: {learnlist.completedProjects}/{learnlist.totalProjects} ({learnlist.progressPercent}%)
								</div>
							{/if}
						</div>
					</div>

					<!-- Track Hall of Fame / Top Defenders -->
					{#if learnlist.topDefenders && learnlist.topDefenders.length > 0}
						<div class="hof-box">
							<div class="hof-box-header">
								<span class="hof-kicker">VERIFIED ARCHITECTS</span>
								<h3 class="hof-heading">🏆 Track Hall of Fame</h3>
							</div>
							<div class="hof-list">
								{#each learnlist.topDefenders as def, idx}
									<a href={`/portfolio/${def.username}`} class="hof-item">
										<div class="hof-left">
											<span class="hof-rank {idx === 0 ? 'gold' : ''}">#{idx + 1}</span>
											<span class="hof-name">{def.display_name || def.username}</span>
										</div>
										<span class="hof-score">{def.score}/100</span>
									</a>
								{/each}
							</div>
						</div>
					{/if}

					<!-- Quick Jump Box -->
					<div class="quick-jump-box">
						<h4 class="jump-heading">Curriculum Parts</h4>
						<ul class="jump-list">
							{#each learnlist.parts as part}
								<li class="jump-item">
									<span class="jump-dot"></span>
									<span class="jump-title">{part.title}</span>
									<span class="jump-hours">{part.durationHrs}h</span>
								</li>
							{/each}
						</ul>
					</div>
				</aside>
			</div>

		<!-- TAB 2: AI ARCHITECTURE DEFENSE GATEKEEPER -->
		{:else if activeTab === 'defense'}
			<div class="defense-container">
				<div class="defense-header">
					<div class="dh-kicker">NEXTWORK TECHNICAL INTERVIEW & GATEKEEPER</div>
					<h2 class="dh-title">Oral Architecture Defense</h2>
					<p class="dh-desc">
						Pertahankan keputusan desain sistem dan pertimbangan trade-off arsitektur kamu di hadapan AI Principal Architect (9router).
						Lulusan dengan skor minimal <strong>75/100</strong> berhak mengklaim Specialization Credential.
					</p>
				</div>

				{#if defenseLoading}
					<div class="loading-box">
						<span class="spinner-large"></span>
						<p>AI Principal Architect sedang menganalisis arsitektur track dan menyusun pertanyaan oral defense...</p>
					</div>
				{:else if hasDefended && defenseEvaluation}
					<!-- Completed / Defended View -->
					<div class="defense-passed-card">
						<div class="dpc-header">
							<div class="dpc-score-ring">
								<span class="ring-val">{defenseEvaluation.score}</span>
								<span class="ring-den">/100</span>
							</div>
							<div class="dpc-summary">
								<span class="dpc-badge">DEFENSE CERTIFIED</span>
								<h3 class="dpc-title">Arsitektur Terverifikasi Siap Produksi</h3>
								<p class="dpc-critique">{defenseEvaluation.feedback || defenseEvaluation.critique}</p>
							</div>
						</div>

						{#if defenseEvaluation.strengths && defenseEvaluation.strengths.length > 0}
							<div class="rubric-block">
								<h4 class="rubric-heading">Point Kekuatan Arsitektur:</h4>
								<ul class="rubric-list strengths">
									{#each defenseEvaluation.strengths as st}
										<li>✓ {st}</li>
									{/each}
								</ul>
							</div>
						{/if}

						<div class="dpc-actions">
							<button class="btn-claim-cert" disabled={isClaiming} onclick={handleClaimCertificate}>
								🎓 Lanjutkan Klaim Sertifikat Spesialisasi (+250 XP) ➔
							</button>
							<button class="btn-retake" onclick={loadDefenseQuestions}>
								🔄 Ulangi Ujian Defense
							</button>
						</div>
					</div>
				{:else}
					<!-- Defense Questions Form -->
					{#if defenseQuestions.length === 0}
						<div class="defense-intro-card">
							<div class="di-icon">🏛️</div>
							<h3 class="di-title">Siap Mempertahankan Keputusan Arsitekturmu?</h3>
							<p class="di-desc">
								Ujian ini terdiri dari 3 pertanyaan praktis seputar Protocol Isolation, Concurrency Bottleneck, dan High Availability / Failover.
							</p>
							<button class="btn-start-defense" onclick={loadDefenseQuestions}>
								Mulai Oral Architecture Defense ➔
							</button>
						</div>
					{:else}
						<!-- Mode Selector Toggle -->
						<div class="defense-mode-toggle">
							<button
								type="button"
								class="mode-toggle-btn {!isMockDefense ? 'active' : ''}"
								onclick={() => (isMockDefense = false)}
							>
								⚡ Ujian Resmi (Batas Sertifikasi)
							</button>
							<button
								type="button"
								class="mode-toggle-btn {isMockDefense ? 'active' : ''}"
								onclick={() => (isMockDefense = true)}
							>
								🧪 Mode Latihan Bebas (Mock Defense)
							</button>
						</div>

						{#if isMockDefense}
							<div class="mock-defense-alert">
								<span class="mda-icon">🧪</span>
								<div class="mda-text">
									<strong>Mode Latihan Bebas Aktif:</strong> Jawabanmu akan dievaluasi langsung oleh AI Principal Architect untuk latihan tanpa memengaruhi rekor atau cooldown sertifikasi resmi.
								</div>
							</div>
						{/if}

						<form class="defense-form" onsubmit={(e) => { e.preventDefault(); submitDefenseAnswers(); }}>
							<div class="questions-stack">
								{#each defenseQuestions as q, idx (q.id || idx)}
									<div class="q-card">
										<div class="q-header">
											<span class="q-pill">PERTANYAAN {idx + 1}</span>
											<span class="q-cat">{q.category}</span>
										</div>
										<p class="q-text">{q.question}</p>
										{#if q.hint}
											<div class="q-hint">
												<span class="hint-label">💡 Petunjuk Arsitektur:</span> {q.hint}
											</div>
										{/if}
										<textarea
											bind:value={defenseAnswers[idx]}
											placeholder="Tuliskan penjelasan teknis, protokol yang digunakan, serta analisis trade-off..."
											rows="4"
											class="q-textarea"
										></textarea>
									</div>
								{/each}
							</div>

							<div class="form-submit-row">
								<button type="submit" class="btn-submit-defense" disabled={defenseSubmitting}>
									{#if defenseSubmitting}
										<span class="spinner"></span> AI Principal Architect sedang mengevaluasi...
									{:else}
										Kirim Jawaban ke AI Principal Architect ➔
									{/if}
								</button>
							</div>
						</form>
					{/if}
				{/if}
			</div>

		<!-- TAB 3: ATS RESUME EXPORTER -->
		{:else if activeTab === 'resume'}
			<div class="resume-container">
				<div class="resume-header">
					<div class="rh-meta">
						<span class="rh-pill">CAREER LAUNCHPAD</span>
						<span class="rh-pill blue">GOOGLE XYZ FORMULA</span>
					</div>
					<h2 class="rh-title">ATS Resume Bullet Points Exporter</h2>
					<p class="rh-desc">
						Konversi hasil hands-on project di track ini menjadi format bullet point resume standar industri
						("Accomplished [X] as measured by [Y] by doing [Z]"). Siap di-paste ke resume ATS, profil LinkedIn, atau CV LaTeX.
					</p>

					<!-- Format Switcher -->
					<div class="format-switcher">
						<button
							type="button"
							class="btn-format {resumeFormat === 'plain' ? 'active' : ''}"
							onclick={() => (resumeFormat = 'plain')}
						>
							Standard Plain Text (ATS)
						</button>
						<button
							type="button"
							class="btn-format {resumeFormat === 'markdown' ? 'active' : ''}"
							onclick={() => (resumeFormat = 'markdown')}
						>
							Markdown (GitHub / Notion)
						</button>
						<button
							type="button"
							class="btn-format {resumeFormat === 'latex' ? 'active' : ''}"
							onclick={() => (resumeFormat = 'latex')}
						>
							LaTeX (\resumeItem)
						</button>

						<button type="button" class="btn-copy-all" onclick={handleCopyResume}>
							<span>{copiedResume ? '✓ Copied to Clipboard!' : '📋 Copy All Bullets'}</span>
						</button>
					</div>
				</div>

				<!-- Preview Box -->
				<div class="resume-preview-box">
					<pre class="code-preview"><code>{aggregatedResumeText}</code></pre>
				</div>

				<!-- Individual Bullets Breakdown -->
				<div class="bullets-breakdown-card">
					<h3 class="bb-title">Milestone Breakdown ({resumeBullets.length} Proyek)</h3>
					<div class="bullets-list">
						{#each resumeBullets as b, bIdx}
							<div class="bullet-card">
								<div class="bc-top">
									<span class="bc-num">{bIdx + 1}.</span>
									<span class="bc-proj">{b.title}</span>
									<div class="bc-techs">
										{#each b.techs.slice(0, 3) as t}
											<span class="bc-tag">{t}</span>
										{/each}
									</div>
								</div>
								<p class="bc-text">
									{resumeFormat === 'latex' ? b.latex : b.plain}
								</p>
							</div>
						{/each}
					</div>
				</div>
			</div>

		<!-- TAB 4: PROOF OF WORK SUBMISSIONS -->
		{:else if activeTab === 'submissions'}
			<div class="pow-container">
				<div class="pow-header">
					<h2 class="pow-title">Community Evidence & Artifacts</h2>
					<p class="pow-desc">
						Intip solusi, repository code, dan desain arsitektur yang telah diverifikasi dari siswa dan alumni NextWork yang mengerjakan track ini.
					</p>
				</div>

				{#if !learnlist.submissions || learnlist.submissions.length === 0}
					<div class="empty-pow-box">
						<div class="empty-icon">📂</div>
						<h3>Belum ada submission publik</h3>
						<p>Jadilah yang pertama menyelesaikan milestone proyek ini dan publikasikan artifact karyamu ke feed komunitas!</p>
					</div>
				{:else}
					<div class="pow-grid">
						{#each learnlist.submissions as sub (sub.id)}
							<div class="pow-card">
								<div class="pow-author-row">
									<div class="author-avatar-box">
										{#if sub.author.avatar}
											<img src={sub.author.avatar} alt={sub.author.name} class="author-img" />
										{:else}
											<div class="author-placeholder">
												{sub.author.name?.charAt(0) || 'B'}
											</div>
										{/if}
									</div>
									<div class="author-details">
										<a href={`/portfolio/${sub.author.username}`} class="author-name-link">
											{sub.author.name}
										</a>
										<span class="author-username">@{sub.author.username}</span>
									</div>
									<span class="sub-time">
										{new Date(sub.createdAt).toLocaleDateString('id-ID', { month: 'short', day: 'numeric' })}
									</span>
								</div>

								<div class="sub-milestone-pill">
									Milestone: <strong>{sub.projectSlug}</strong>
								</div>

								<h3 class="sub-title">{sub.title}</h3>
								<p class="sub-summary">{sub.architectureSummary}</p>

								{#if sub.reflection}
									<div class="sub-reflection-quote">
										<span class="quote-mark">“</span>
										<span>{sub.reflection}</span>
									</div>
								{/if}

								<!-- Skills Gained -->
								<div class="sub-skills-row">
									{#each (sub.skillsGained || []).slice(0, 4) as sk}
										<span class="sub-skill-chip">{sk}</span>
									{/each}
								</div>

								<!-- Evidence Links -->
								<div class="sub-evidence-actions">
									<button 
										type="button" 
										class="btn-ev-endorse {sub.endorsed ? 'endorsed' : ''}" 
										onclick={() => toggleEndorse(sub)}
										title="Peer verify and endorse this builder submission"
									>
										▲ Endorse <span class="endorse-badge">{sub.endorsementsCount || 0}</span>
									</button>
									{#each (sub.evidence || []) as ev}
										<a href={ev.url} target="_blank" rel="noopener noreferrer" class="btn-ev-link">
											{#if ev.type === 'repo'}
												💻 {ev.label || 'GitHub Repo'}
											{:else}
												🔗 {ev.label || 'Live Proof'}
											{/if}
										</a>
									{/each}
									<a href={`/verify/pow/${sub.id}`} class="btn-ev-inspect">
										🔍 Recruiter Dossier ➔
									</a>
								</div>
							</div>
						{/each}
					</div>
				{/if}
			</div>

		<!-- TAB 5: SKILL RADAR & COMPETENCY MATRIX -->
		{:else if activeTab === 'radar'}
			<div class="radar-container">
				<div class="radar-intro">
					<h2 class="radar-title">Skill Radar & Competency Matrix</h2>
					<p class="radar-desc">
						Analisis geometris kedalaman materi teknis dari track ini. Mengukur kesiapan praktis untuk level Junior hingga Senior Architect.
					</p>
				</div>

				<div class="radar-layout">
					<!-- Left: SVG Radar Canvas -->
					<div class="radar-visual-card">
						<h3 class="radar-chart-title">Visual Capability Polygon</h3>

						<div class="svg-wrap">
							<svg viewBox="0 0 300 300" class="radar-svg">
								<!-- Concentric Rings (20%, 40%, 60%, 80%, 100%) -->
								{#each [20, 40, 60, 80, 100] as ring}
									<circle
										cx="150"
										cy="150"
										r={(ring / 100) * 95}
										fill="none"
										stroke="#ded8cc"
										stroke-width="1"
										stroke-dasharray={ring < 100 ? '2,2' : 'none'}
									/>
									<text
										x="153"
										y={150 - (ring / 100) * 95}
										fill="#94a3b8"
										font-size="8"
										font-family="monospace"
									>
										{ring}%
									</text>
								{/each}

								<!-- Axis Lines -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									<line
										x1="150"
										y1="150"
										x2={150 + 95 * Math.cos(angle)}
										y2={150 + 95 * Math.sin(angle)}
										stroke="#ded8cc"
										stroke-width="1"
									/>
								{/each}

								<!-- Filled Skill Polygon -->
								<polygon
									points={radarPointsString}
									fill="#1e3a5f"
									fill-opacity="0.3"
									stroke="#1e3a5f"
									stroke-width="2"
								/>

								<!-- Vertex Nodes -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									{@const val = radarScores[axis.id] || 40}
									{@const r = (val / 100) * 95}
									{@const x = 150 + r * Math.cos(angle)}
									{@const y = 150 + r * Math.sin(angle)}
									<circle cx={x} cy={y} r="4" fill="#1e3a5f" stroke="#ffffff" stroke-width="1.5" />
								{/each}

								<!-- Axis Labels around perimeter -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									{@const labelR = 120}
									{@const lx = 150 + labelR * Math.cos(angle)}
									{@const ly = 150 + labelR * Math.sin(angle) + 4}
									<text
										x={lx}
										y={ly}
										text-anchor="middle"
										font-size="9"
										font-weight="700"
										fill="#0f172a"
										font-family="Inter, sans-serif"
									>
										{axis.label} ({radarScores[axis.id]}%)
									</text>
								{/each}
							</svg>
						</div>

						<div class="radar-legend">
							<span class="legend-box"></span>
							<span class="legend-text">Evaluated Track Capability Distribution</span>
						</div>
					</div>

					<!-- Right: Competency Breakdown Table -->
					<div class="matrix-card">
						<h3 class="matrix-title">Industry Competency Benchmarks</h3>
						<div class="matrix-table">
							{#each skillAxes as axis}
								{@const score = radarScores[axis.id] || 40}
								<div class="matrix-row">
									<div class="matrix-axis-info">
										<span class="axis-name">{axis.label}</span>
										<span class="axis-rating">
											{#if score >= 85}
												<strong class="rating-adv">Advanced Production</strong>
											{:else if score >= 70}
												<strong class="rating-mid">Mid-Level Core</strong>
											{:else}
												<strong class="rating-found">Foundation</strong>
											{/if}
										</span>
									</div>
									<div class="matrix-bar-wrap">
										<div class="bar-fill" style={`width: ${score}%; background: ${score >= 80 ? '#1e3a5f' : '#3b82f6'};`}></div>
									</div>
									<div class="axis-score-val">{score}%</div>
								</div>
							{/each}
						</div>

						<div class="readiness-box">
							<div class="readiness-header">
								<span class="readiness-badge">TARGET JOB READINESS</span>
								<span class="readiness-score">92% Match</span>
							</div>
							<p class="readiness-desc">
								Lulusan yang menyelesaikan track ini memenuhi standar teknis untuk role
								<strong>Senior AI Engineer / Full-Stack Cloud Specialist</strong> di perusahaan tech tier-1.
							</p>
						</div>
					</div>
				</div>
			</div>
		{:else if activeTab === 'adr'}
			<div class="adr-container">
				<div class="adr-intro-bar">
					<div>
						<div class="adr-kicker">ENGINEERING SPECIFICATION</div>
						<h2 class="adr-title">Architecture Decision Records & Trade-Off Matrix</h2>
						<p class="adr-desc">
							Dokumentasi keputusan arsitektural resmi yang digunakan di track ini. Setiap keputusan diuji berdasarkan latency riil, profil biaya egress, dan batas toleransi kegagalan.
						</p>
					</div>
					<button type="button" class="btn-copy-adr" onclick={copyAdrMarkdown}>
						{adrCopied ? '✓ Disalin ke Clipboard!' : '📋 Copy All ADRs (Markdown)'}
					</button>
				</div>

				<!-- Category Filter Chips -->
				<div class="adr-filters">
					{#each [
						{ id: 'all', label: 'Semua Kategori' },
						{ id: 'compute', label: '⚡ Compute & Runtime' },
						{ id: 'storage', label: '💾 Database & Storage' },
						{ id: 'ai', label: '🧠 AI Gateway & Inference' },
						{ id: 'cache', label: '📦 Caching & Blobs' }
					] as filterItem}
						<button
							type="button"
							class="adr-filter-chip {adrFilter === filterItem.id ? 'active' : ''}"
							onclick={() => (adrFilter = filterItem.id as any)}
						>
							{filterItem.label}
						</button>
					{/each}
				</div>

				<!-- Interactive Architecture Cost & Scenario Calculator -->
				<div class="cost-calc-panel">
					<div class="calc-header">
						<div>
							<span class="calc-badge">SYSTEMS BENCHMARK & SIMULATOR</span>
							<h3 class="calc-title">Interactive Architecture Cost & Latency Calculator</h3>
							<p class="calc-desc">
								Simulasikan beban traffic riil dan bandingkan profil biaya Cloudflare Edge vs AWS Traditional Multi-Region.
							</p>
						</div>
						<button type="button" class="btn-copy-calc" onclick={copyCostAnalysisMarkdown}>
							{calcReportCopied ? '✓ Disalin ke Clipboard!' : '📑 Copy Cost Report (MD)'}
						</button>
					</div>

					<div class="calc-inputs-grid">
						<div class="calc-input-group">
							<div class="calc-label-row">
								<span class="calc-label">Target Traffic (RPS)</span>
								<span class="calc-val-pill">{calcRps.toLocaleString()} req/s</span>
							</div>
							<input
								type="range"
								min="100"
								max="20000"
								step="100"
								bind:value={calcRps}
								class="calc-range"
							/>
							<span class="calc-subtext">~{calcMetrics.totalReqMillions} Juta request/bulan</span>
						</div>

						<div class="calc-input-group">
							<div class="calc-label-row">
								<span class="calc-label">Rasio Read vs Write</span>
								<span class="calc-val-pill">{calcReadPct}% Read / {100 - calcReadPct}% Write</span>
							</div>
							<input
								type="range"
								min="50"
								max="98"
								step="1"
								bind:value={calcReadPct}
								class="calc-range"
							/>
							<span class="calc-subtext">D1 gratis read, bayar write row</span>
						</div>

						<div class="calc-input-group">
							<div class="calc-label-row">
								<span class="calc-label">Storage & Static Assets</span>
								<span class="calc-val-pill">{calcStorageGb} GB</span>
							</div>
							<input
								type="range"
								min="10"
								max="1000"
								step="10"
								bind:value={calcStorageGb}
								class="calc-range"
							/>
							<span class="calc-subtext">Est. bandwidth ~{calcMetrics.estBandwidthGb.toLocaleString()} GB/bulan</span>
						</div>

						<div class="calc-input-group">
							<div class="calc-label-row">
								<span class="calc-label">AI Co-Pilot Invocations</span>
								<span class="calc-val-pill">{calcAiQueriesPerDay.toLocaleString()} req/hari</span>
							</div>
							<input
								type="range"
								min="500"
								max="50000"
								step="500"
								bind:value={calcAiQueriesPerDay}
								class="calc-range"
							/>
							<span class="calc-subtext">{(calcAiQueriesPerDay * 30).toLocaleString()} inferensi/bulan</span>
						</div>
					</div>

					<div class="calc-results-grid">
						<!-- Cloudflare Stack -->
						<div class="calc-card cf-stack">
							<div class="calc-card-badge">RECOMMENDED · EDGE NATIVE</div>
							<h4 class="calc-card-name">Cloudflare Edge Architecture</h4>
							<div class="calc-card-price">
								<span class="currency">$</span>
								<span class="amount">{calcMetrics.cfTotal.toLocaleString()}</span>
								<span class="period">/ bulan</span>
							</div>

							<div class="calc-breakdown">
								<div class="breakdown-row">
									<span>Workers Compute (300+ POPs)</span>
									<strong>${calcMetrics.cfWorkers}</strong>
								</div>
								<div class="breakdown-row">
									<span>D1 SQLite (writes only)</span>
									<strong>${calcMetrics.cfD1}</strong>
								</div>
								<div class="breakdown-row">
									<span>R2 Storage (0 Egress!)</span>
									<strong>${calcMetrics.cfR2}</strong>
								</div>
								<div class="breakdown-row">
									<span>Edge 9router AI</span>
									<strong>${calcMetrics.cfAi}</strong>
								</div>
							</div>

							<div class="calc-metric-highlight cf">
								<span>⚡ p95 Latency:</span>
								<strong>14-25 ms (Global Edge)</strong>
							</div>
						</div>

						<!-- AWS Stack -->
						<div class="calc-card aws-stack">
							<div class="calc-card-badge aws">TRADITIONAL · MULTI-REGION</div>
							<h4 class="calc-card-name">AWS Fargate + RDS Stack</h4>
							<div class="calc-card-price">
								<span class="currency">$</span>
								<span class="amount">{calcMetrics.awsTotal.toLocaleString()}</span>
								<span class="period">/ bulan</span>
							</div>

							<div class="calc-breakdown">
								<div class="breakdown-row">
									<span>ALB + WAF Ingress</span>
									<strong>${calcMetrics.awsAlb}</strong>
								</div>
								<div class="breakdown-row">
									<span>ECS Fargate Tasks</span>
									<strong>${calcMetrics.awsEcs}</strong>
								</div>
								<div class="breakdown-row">
									<span>RDS Multi-AZ Postgres</span>
									<strong>${calcMetrics.awsRds}</strong>
								</div>
								<div class="breakdown-row">
									<span>S3/CloudFront Egress ($0.09/GB)</span>
									<strong>${calcMetrics.awsEgress}</strong>
								</div>
								<div class="breakdown-row">
									<span>External OpenAI API</span>
									<strong>${calcMetrics.awsAi}</strong>
								</div>
							</div>

							<div class="calc-metric-highlight aws">
								<span>⏱️ p95 Latency:</span>
								<strong>120-220 ms (Single Region / WAN)</strong>
							</div>
						</div>

						<!-- Savings Callout -->
						<div class="calc-card savings-summary">
							<div class="savings-kicker">NET SAVINGS IMPACT</div>
							<div class="savings-pct">{calcMetrics.savingsPct}%</div>
							<div class="savings-text">
								Hemat hingga <strong>${calcMetrics.savings.toLocaleString()}</strong> per bulan dengan latensi 6x lebih cepat dan zero cold start.
							</div>
							<div class="savings-features">
								<div class="feat-item">✓ Zero egress fee trap</div>
								<div class="feat-item">✓ Auto-scale instan ke 300+ kota</div>
								<div class="feat-item">✓ D1 local SQLite micro-cache</div>
							</div>
						</div>
					</div>
				</div>

				<!-- ADR Cards Grid -->
				<div class="adr-grid">
					{#each filteredAdrs as adr}
						<div class="adr-card">
							<div class="adr-card-top">
								<div class="adr-card-meta">
									<span class="adr-id">{adr.id}</span>
									<span class="adr-cat-badge">{adr.category.toUpperCase()}</span>
								</div>
								<span class="adr-status-badge">{adr.status}</span>
							</div>

							<h3 class="adr-card-title">{adr.title}</h3>

							<div class="adr-section">
								<h4 class="adr-sub-title">📌 Konteks Masalah</h4>
								<p class="adr-text">{adr.context}</p>
							</div>

							<div class="adr-section">
								<h4 class="adr-sub-title">💡 Keputusan Arsitektur</h4>
								<p class="adr-text decision">{adr.decision}</p>
							</div>

							<div class="adr-metrics-bar">
								<div class="adr-metric-item">
									<span class="metric-lbl">COLD START</span>
									<span class="metric-val">{adr.metrics.coldStart}</span>
								</div>
								<div class="adr-metric-item">
									<span class="metric-lbl">P95 LATENCY</span>
									<span class="metric-val">{adr.metrics.p95Latency}</span>
								</div>
								<div class="adr-metric-item">
									<span class="metric-lbl">COST IMPACT</span>
									<span class="metric-val">{adr.metrics.bandwidthCost}</span>
								</div>
							</div>

							<div class="adr-section consequences">
								<h4 class="adr-sub-title">⚖️ Dampak & Konsekuensi</h4>
								<ul class="consequences-list">
									{#each adr.consequences as cons}
										<li>{cons}</li>
									{/each}
								</ul>
							</div>
						</div>
					{/each}
				</div>
			</div>
		{/if}
	</div>

	<!-- Modal Silabus & Reimbursement Proposal -->
	{#if showReimbursementModal}
		<div class="modal-backdrop" onclick={() => (showReimbursementModal = false)}>
			<div class="reimb-modal-card" onclick={(e) => e.stopPropagation()}>
				<!-- Header Actions (Print / Copy / Close) -->
				<div class="reimb-toolbar no-print">
					<div class="rt-left">
						<span class="rt-badge">ACADEMIC & CORPORATE SPECIFICATION</span>
						<span class="rt-ref">REF: NW-REIMB-{(learnlist.slug || 'TRACK').toUpperCase()}-2026</span>
					</div>
					<div class="rt-right">
						<button type="button" class="btn-rt print" onclick={() => window.print()} title="Cetak atau Simpan sebagai PDF">
							🖨️ Cetak / Simpan PDF
						</button>
						<button type="button" class="btn-rt copy" onclick={copyReimbursementProposalMarkdown} title="Salin Proposal Format Markdown untuk Notion / Slack / Email">
							{copiedReimbursementProposal ? '✓ Disalin!' : '📋 Salin Markdown'}
						</button>
						<button type="button" class="btn-rt close" onclick={() => (showReimbursementModal = false)}>
							✕ Tutup
						</button>
					</div>
				</div>

				<!-- Printable Document Body -->
				<div class="reimb-document-body" id="reimbursement-document">
					<div class="doc-header">
						<div class="doc-brand">
							<span class="doc-logo">🏛️ NEXTWORK ENGINEERING REGISTRY</span>
							<span class="doc-meta-right">DOCUMENT NO: NW-PROP-2026-{(learnlist.slug || 'DEF').toUpperCase()}</span>
						</div>
						<h1 class="doc-title">{learnlist.title}</h1>
						<p class="doc-subtitle">Syllabus Spesifikasi Teknis & Pengajuan Anggaran Pelatihan Profesional (Reimbursement / Akreditasi)</p>
						
						<div class="doc-meta-table">
							<div class="dmt-col">
								<span class="dmt-label">TOTAL ESTIMASI WAKTU</span>
								<span class="dmt-val">{learnlist.estimatedHours || 40} Jam Belajar Efektif</span>
							</div>
							<div class="dmt-col">
								<span class="dmt-label">JUMLAH PART / MODUL</span>
								<span class="dmt-val">{(learnlist.parts || []).length} Bagian ({learnlist.totalProjects || 4} Milestones)</span>
							</div>
							<div class="dmt-col">
								<span class="dmt-label">LEVEL KOMPETENSI</span>
								<span class="dmt-val">{learnlist.level || 'Intermediate / Advanced'}</span>
							</div>
							<div class="dmt-col">
								<span class="dmt-label">SYARAT AKREDITASI</span>
								<span class="dmt-val">Oral Defense AI ≥ 75/100</span>
							</div>
						</div>
					</div>

					<!-- Section 1: Executive Purpose -->
					<div class="doc-section">
						<h3 class="sec-heading">1. Ringkasan Eksekutif & Justifikasi Bisnis</h3>
						<p class="sec-text">
							Kurikulum ini dirancang khusus untuk meningkatkan kapabilitas rekayasa perangkat lunak tim engineering dalam membangun sistem terdistribusi, edge compute, dan model AI production-ready. Pelatihan ini berbasis <em>Proof of Work (PoW)</em> aktif dan menuntut implementasi nyata pada infrastruktur edge, bukan pembelajaran pasif.
						</p>
					</div>

					<!-- Section 2: Detailed Modular Syllabus -->
					<div class="doc-section">
						<h3 class="sec-heading">2. Rincian Silabus & Deliverables Proyek</h3>
						<div class="syllabus-parts-grid">
							{#each (learnlist.parts || []) as part, pIdx}
								<div class="syllabus-part-card">
									<div class="spc-header">
										<span class="spc-idx">PART 0{pIdx + 1}</span>
										<span class="spc-hours">{part.durationHrs} Jam</span>
									</div>
									<h4 class="spc-title">{part.title}</h4>
									<p class="spc-desc">{part.description}</p>
									{#if part.projects && part.projects.length > 0}
										<div class="spc-projects">
											<span class="spc-proj-lbl">Milestone Proyek:</span>
											{#each part.projects as proj}
												<div class="spc-proj-item">
													<span class="proj-bullet">▪</span>
													<strong>{proj.title}</strong>
													{#if proj.skills && proj.skills.length > 0}
														<span class="proj-skills">({proj.skills.slice(0, 3).join(', ')})</span>
													{/if}
												</div>
											{/each}
										</div>
									{/if}
								</div>
							{/each}
						</div>
					</div>

					<!-- Section 3: Evaluation Criteria -->
					<div class="doc-section">
						<h3 class="sec-heading">3. Standar Evaluasi & Integritas Bukti</h3>
						<ul class="criteria-list">
							<li><strong>Kriptografis Terverifikasi:</strong> Setiap submission proyek di-audit dan di-hash SHA-256 untuk menjamin keaslian pengerjaan.</li>
							<li><strong>Oral Architecture Defense:</strong> Siswa diuji secara interaktif mengenai trade-off arsitektur, p95 latency budget, dan penanganan failure modes (ambang batas kelulusan: 75/100).</li>
							<li><strong>Kredensial Resmi:</strong> Sertifikat spesialisasi dan verifikasi badge dapat diverifikasi publik oleh recruiter atau atasan perusahaan.</li>
						</ul>
					</div>

					<!-- Section 4: Sign-Off Block -->
					<div class="doc-section signoff-section">
						<h3 class="sec-heading">4. Kolom Persetujuan & Tanda Tangan Anggaran (Reimbursement Sign-off)</h3>
						<div class="signoff-grid">
							<div class="signoff-box">
								<span class="so-lbl">PEMOHON / KARYAWAN</span>
								<div class="so-line">Nama: __________________________________</div>
								<div class="so-line">Jabatan: _________________________________</div>
								<div class="so-line">Tanggal: ________________________________</div>
								<div class="so-sig-space">Tanda Tangan:</div>
							</div>
							<div class="signoff-box">
								<span class="so-lbl">ATASAN / HEAD OF ENGINEERING / HR</span>
								<div class="so-line">Status: [ &nbsp; ] DISETUJUI &nbsp;&nbsp; [ &nbsp; ] DITOLAK</div>
								<div class="so-line">Nama Approver: _________________________</div>
								<div class="so-line">Tanggal: ________________________________</div>
								<div class="so-sig-space">Tanda Tangan & Cap Perusahaan:</div>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}
{/if}

<style>
	.learnlist-detail-page {
		max-width: 1240px;
		margin: 0 auto;
		padding: 1.5rem 1.5rem 5rem;
		font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
		color: #0f172a;
	}

	.top-nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		font-size: 0.8125rem;
	}

	.nav-inner {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.breadcrumb-link {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}
	.breadcrumb-link:hover {
		text-decoration: underline;
	}

	.bc-sep {
		color: #94a3b8;
	}

	.bc-cat {
		font-weight: 700;
		color: #64748b;
	}

	.bc-current {
		color: #0f172a;
		font-weight: 600;
		max-width: 320px;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.fork-tag {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #fef3c7;
		color: #92400e;
		padding: 0.2rem 0.5rem;
		border: 1px solid #fde68a;
	}

	.roadmap-hero {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem 2rem;
		margin-bottom: 1.5rem;
	}

	.hero-badges {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.badge-cat {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.55rem;
	}

	.badge-level {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f1ebd8;
		color: #4a3e1b;
		padding: 0.2rem 0.55rem;
		border: 1px solid #ded8cc;
	}

	.badge-hours,
	.badge-projects {
		font-size: 0.6875rem;
		font-weight: 600;
		background: #f8f6f1;
		color: #334155;
		padding: 0.2rem 0.55rem;
		border: 1px solid #ded8cc;
	}

	.badge-defense-passed {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #eef7ee;
		color: #2d7a4f;
		padding: 0.2rem 0.55rem;
		border: 1px solid #2d7a4f;
	}

	.badge-community {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #e0f2fe;
		color: #0369a1;
		padding: 0.2rem 0.55rem;
		border: 1px solid #bae6fd;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.25rem;
		font-weight: 700;
		line-height: 1.25;
		color: #0f172a;
		margin: 0 0 1rem 0;
	}

	.hero-desc {
		font-size: 1.0625rem;
		line-height: 1.6;
		color: #475569;
		margin: 0 0 2rem 0;
		max-width: 860px;
	}

	.hero-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.75rem;
	}

	.btn-enroll {
		background: #1e3a5f;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		cursor: pointer;
	}
	.btn-enroll:hover {
		background: #152943;
	}

	.btn-claim-cert {
		background: #b8860b;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		cursor: pointer;
	}

	.btn-view-cert {
		background: #2d7a4f;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		text-decoration: none;
		display: inline-flex;
		align-items: center;
	}

	.enrolled-indicator {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		background: #eef7ee;
		color: #2d7a4f;
		border: 1px solid #2d7a4f;
		font-size: 0.875rem;
		font-weight: 700;
		padding: 0.625rem 1rem;
	}

	.enrolled-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.btn-action-secondary {
		background: #ffffff;
		border: 1px solid #ded8cc;
		font-size: 0.875rem;
		font-weight: 600;
		padding: 0.625rem 1rem;
		color: #334155;
		cursor: pointer;
	}
	.btn-action-secondary:hover {
		background: #f8f6f1;
		border-color: #0f172a;
	}

	/* Tabs Switcher */
	.tabs-nav-bar {
		border-bottom: 2px solid #0f172a;
		margin-bottom: 2rem;
	}

	.tabs-wrapper {
		display: flex;
		gap: 0.5rem;
		overflow-x: auto;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-bottom: none;
		padding: 0.625rem 1.25rem;
		font-size: 0.875rem;
		font-weight: 600;
		color: #475569;
		cursor: pointer;
		position: relative;
		top: 2px;
		white-space: nowrap;
	}

	.tab-btn.active {
		background: #ffffff;
		border: 2px solid #0f172a;
		border-bottom: 2px solid #ffffff;
		color: #0f172a;
	}

	/* Main Layout */
	.main-layout {
		display: grid;
		grid-template-columns: 1fr 340px;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.main-layout {
			grid-template-columns: 1fr;
		}
	}

	.overall-progress-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
		margin-bottom: 2rem;
	}

	.op-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		margin-bottom: 0.75rem;
	}

	.op-label {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
	}

	.op-status {
		font-size: 0.875rem;
		color: #0f172a;
		margin-top: 0.2rem;
	}

	.op-percentage {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.op-bar-bg {
		height: 8px;
		background: #f1ebd8;
		overflow: hidden;
	}

	.op-bar-fill {
		height: 100%;
		background: #1e3a5f;
		transition: width 0.3s ease;
	}

	.parts-container {
		display: flex;
		flex-direction: column;
		gap: 2.5rem;
	}

	.part-section {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.part-header {
		border-left: 3px solid #1e3a5f;
		padding-left: 1rem;
	}

	.part-meta {
		display: flex;
		gap: 0.75rem;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #64748b;
		margin-bottom: 0.35rem;
	}

	.part-num {
		color: #1e3a5f;
	}

	.part-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.35rem 0;
	}

	.part-desc {
		font-size: 0.875rem;
		color: #475569;
		margin: 0;
	}

	.projects-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.project-card {
		display: flex;
		border: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1.25rem;
		gap: 1.25rem;
	}

	.project-card.completed-card {
		border-left: 4px solid #2d7a4f;
		background: #fbfdfb;
	}

	.project-order-col {
		display: flex;
		align-items: flex-start;
	}

	.order-badge {
		width: 32px;
		height: 32px;
		display: flex;
		align-items: center;
		justify-content: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		font-weight: 700;
		font-size: 0.875rem;
		color: #0f172a;
	}

	.order-badge.completed {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #1f5636;
	}

	.project-body {
		flex: 1;
	}

	.project-top-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.35rem;
	}

	.project-meta-badges {
		display: flex;
		gap: 0.5rem;
		font-size: 0.6875rem;
		font-weight: 700;
	}

	.pm-diff.beginner {
		color: #2d7a4f;
	}
	.pm-diff.intermediate {
		color: #b8860b;
	}
	.pm-diff.advanced {
		color: #a63d40;
	}

	.pm-time,
	.pm-steps {
		color: #64748b;
	}

	.status-verified-badge {
		font-size: 0.625rem;
		font-weight: 700;
		background: #eef7ee;
		color: #2d7a4f;
		border: 1px solid #2d7a4f;
		padding: 0.15rem 0.4rem;
	}

	.project-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.1875rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.35rem 0;
	}

	.project-desc {
		font-size: 0.875rem;
		line-height: 1.5;
		color: #475569;
		margin: 0 0 0.75rem 0;
	}

	.project-scenario-box {
		background: #f8f6f1;
		border-left: 2px solid #b8860b;
		padding: 0.5rem 0.75rem;
		font-size: 0.8125rem;
		margin-bottom: 0.75rem;
	}

	.scenario-label {
		font-weight: 700;
		color: #8b6508;
		margin-right: 0.35rem;
	}

	.scenario-text {
		color: #334155;
	}

	.project-tech-tags {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		margin-bottom: 1rem;
	}

	.tech-badge {
		font-size: 0.6875rem;
		background: #f1f5f9;
		border: 1px solid #e2e8f0;
		padding: 0.15rem 0.4rem;
		color: #475569;
	}

	.project-actions {
		display: flex;
		gap: 0.75rem;
	}

	.btn-launch-ws {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.4rem 0.875rem;
		text-decoration: none;
	}
	.btn-launch-ws:hover {
		background: #152943;
	}

	.btn-guide {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		font-size: 0.8125rem;
		font-weight: 600;
		padding: 0.4rem 0.875rem;
		text-decoration: none;
	}
	.btn-guide:hover {
		background: #f8f6f1;
		border-color: #0f172a;
	}

	/* Sidebar */
	.sidebar-column {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.cert-box {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
	}

	.cert-kicker {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
	}

	.cert-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0.25rem 0 1rem 0;
	}

	.cert-preview-card {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
		text-align: center;
		margin-bottom: 1rem;
	}

	.cert-seal {
		font-size: 2rem;
		margin-bottom: 0.5rem;
	}

	.cert-title-preview {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 0.9375rem;
		font-weight: 700;
		color: #0f172a;
		margin-bottom: 0.25rem;
	}

	.cert-meta-sub {
		font-size: 0.6875rem;
		color: #64748b;
		margin-bottom: 0.75rem;
	}

	.cert-qr-mock {
		background: #ffffff;
		border: 1px dashed #ded8cc;
		padding: 0.35rem;
		font-size: 0.625rem;
		color: #94a3b8;
		font-weight: 700;
	}

	.defense-gate-status {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		padding: 0.5rem 0.75rem;
		margin-bottom: 1rem;
		border: 1px solid #ded8cc;
		background: #fbfbf9;
	}

	.defense-gate-status.gate-passed {
		border-color: #2d7a4f;
		background: #f0fdf4;
	}

	.defense-gate-status.gate-pending {
		border-color: #d97706;
		background: #fffbeb;
	}

	.gate-icon {
		font-size: 1.25rem;
	}

	.gate-info {
		flex: 1;
		display: flex;
		flex-direction: column;
	}

	.gate-title {
		font-size: 0.75rem;
		color: #0f172a;
	}

	.gate-sub {
		font-size: 0.6875rem;
		color: #64748b;
	}

	.btn-gate-link {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		font-size: 0.6875rem;
		font-weight: 700;
		padding: 0.25rem 0.5rem;
		cursor: pointer;
	}

	.req-met {
		font-size: 0.75rem;
		color: #2d7a4f;
		font-weight: 600;
		margin: 0 0 0.75rem 0;
	}

	.req-unmet {
		font-size: 0.75rem;
		color: #64748b;
		margin: 0 0 0.5rem 0;
	}

	.req-progress-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
	}

	.btn-claim-box {
		width: 100%;
		background: #b8860b;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-weight: 700;
		font-size: 0.8125rem;
		padding: 0.625rem;
		cursor: pointer;
	}

	.quick-jump-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.jump-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1rem;
		margin: 0 0 0.75rem 0;
	}

	.jump-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.jump-item {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		color: #475569;
	}

	.jump-dot {
		width: 6px;
		height: 6px;
		background: #1e3a5f;
	}

	.jump-title {
		flex: 1;
		font-weight: 500;
	}

	.jump-hours {
		font-weight: 700;
		color: #64748b;
	}

	/* Hall of Fame Box */
	.hof-box {
		border: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.hof-box-header {
		margin-bottom: 0.75rem;
	}

	.hof-kicker {
		font-size: 0.625rem;
		font-weight: 800;
		letter-spacing: 0.08em;
		color: #b8860b;
	}

	.hof-heading {
		font-size: 1rem;
		font-weight: 800;
		margin: 0.2rem 0 0 0;
		color: #0f172a;
	}

	.hof-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.hof-item {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.4rem 0.6rem;
		border: 1px solid #e2e8f0;
		background: #f8fafc;
		text-decoration: none;
		color: inherit;
		transition: background 0.15s;
	}

	.hof-item:hover {
		background: #f1f5f9;
		border-color: #cbd5e1;
	}

	.hof-left {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.hof-rank {
		font-size: 0.75rem;
		font-weight: 800;
		color: #64748b;
	}

	.hof-rank.gold {
		color: #b8860b;
	}

	.hof-name {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.hof-score {
		font-size: 0.75rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #eaf4ed;
		padding: 0.15rem 0.4rem;
	}

	/* Defense Mode Switcher & Alert */
	.defense-mode-toggle {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.mode-toggle-btn {
		flex: 1;
		padding: 0.6rem 1rem;
		font-size: 0.8125rem;
		font-weight: 700;
		border: 1px solid #0f172a;
		background: #f8f6f1;
		color: #0f172a;
		cursor: pointer;
	}

	.mode-toggle-btn.active {
		background: #1e3a5f;
		color: #ffffff;
	}

	.mock-defense-alert {
		display: flex;
		gap: 0.75rem;
		background: #e0f2fe;
		border: 1px solid #0284c7;
		padding: 0.75rem 1rem;
		margin-bottom: 1.5rem;
		font-size: 0.8125rem;
		color: #0369a1;
		align-items: center;
	}

	.mda-icon {
		font-size: 1.25rem;
	}

	/* TAB 2: DEFENSE GATEKEEPER */
	.defense-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.defense-header {
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.dh-kicker {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		color: #1e3a5f;
	}

	.dh-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		color: #0f172a;
		margin: 0.25rem 0 0.5rem 0;
	}

	.dh-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0;
		max-width: 800px;
	}

	.defense-passed-card {
		background: #fbfbf9;
		border: 2px solid #2d7a4f;
		padding: 2rem;
	}

	.dpc-header {
		display: flex;
		gap: 1.5rem;
		align-items: center;
		margin-bottom: 1.5rem;
	}

	.dpc-score-ring {
		width: 88px;
		height: 88px;
		border: 3px solid #2d7a4f;
		border-radius: 50%;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		background: #ffffff;
	}

	.ring-val {
		font-size: 1.75rem;
		font-weight: 800;
		color: #2d7a4f;
		line-height: 1;
	}

	.ring-den {
		font-size: 0.6875rem;
		font-weight: 700;
		color: #64748b;
	}

	.dpc-badge {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		background: #2d7a4f;
		color: #ffffff;
		padding: 0.15rem 0.5rem;
	}

	.dpc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		color: #0f172a;
		margin: 0.35rem 0;
	}

	.dpc-critique {
		font-size: 0.875rem;
		line-height: 1.5;
		color: #334155;
		margin: 0;
	}

	.rubric-block {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1rem;
		margin-bottom: 1.5rem;
	}

	.rubric-heading {
		font-size: 0.8125rem;
		font-weight: 700;
		margin: 0 0 0.5rem 0;
	}

	.rubric-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.8125rem;
	}

	.rubric-list.strengths {
		color: #2d7a4f;
	}

	.dpc-actions {
		display: flex;
		gap: 1rem;
	}

	.btn-retake {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.625rem 1rem;
		font-size: 0.875rem;
		font-weight: 600;
		cursor: pointer;
	}

	.defense-intro-card {
		text-align: center;
		padding: 3rem 1rem;
		background: #fbfbf9;
		border: 1px dashed #cbd5e1;
	}

	.di-icon {
		font-size: 3rem;
		margin-bottom: 0.5rem;
	}

	.di-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		margin: 0 0 0.5rem 0;
	}

	.di-desc {
		font-size: 0.9375rem;
		color: #64748b;
		max-width: 560px;
		margin: 0 auto 1.5rem;
	}

	.btn-start-defense {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.75rem 1.5rem;
		font-size: 0.9375rem;
		font-weight: 700;
		cursor: pointer;
	}

	.questions-stack {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
		margin-bottom: 2rem;
	}

	.q-card {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.q-header {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.q-pill {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #0f172a;
		color: #ffffff;
		padding: 0.15rem 0.4rem;
	}

	.q-cat {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #eef4f9;
		color: #1e3a5f;
		padding: 0.15rem 0.4rem;
	}

	.q-text {
		font-size: 0.9375rem;
		font-weight: 600;
		color: #0f172a;
		line-height: 1.5;
		margin: 0 0 0.5rem 0;
	}

	.q-hint {
		background: #fffbeb;
		border-left: 2px solid #d97706;
		padding: 0.4rem 0.625rem;
		font-size: 0.75rem;
		color: #78350f;
		margin-bottom: 0.75rem;
	}

	.hint-label {
		font-weight: 700;
	}

	.q-textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #cbd5e1;
		padding: 0.625rem;
		font-size: 0.875rem;
		font-family: inherit;
		resize: vertical;
	}

	.form-submit-row {
		display: flex;
		justify-content: flex-end;
	}

	.btn-submit-defense {
		background: #1e3a5f;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.75rem 1.5rem;
		cursor: pointer;
	}
	.btn-submit-defense:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* TAB 3: RESUME EXPORTER */
	.resume-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.resume-header {
		margin-bottom: 1.5rem;
	}

	.rh-meta {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.rh-pill {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		background: #0f172a;
		color: #ffffff;
		padding: 0.15rem 0.5rem;
	}

	.rh-pill.blue {
		background: #eef4f9;
		color: #1e3a5f;
		border: 1px solid #cbd5e1;
	}

	.rh-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		margin: 0 0 0.5rem 0;
	}

	.rh-desc {
		font-size: 0.9375rem;
		color: #475569;
		line-height: 1.5;
		margin: 0 0 1.25rem 0;
		max-width: 820px;
	}

	.format-switcher {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		border-top: 1px solid #ded8cc;
		padding-top: 1rem;
	}

	.btn-format {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.4rem 0.85rem;
		font-size: 0.8125rem;
		font-weight: 600;
		color: #475569;
		cursor: pointer;
	}

	.btn-format.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #0f172a;
	}

	.btn-copy-all {
		margin-left: auto;
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #1f5636;
		padding: 0.4rem 1rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.resume-preview-box {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		padding: 1.25rem;
		margin-bottom: 2rem;
		overflow-x: auto;
	}

	.code-preview {
		margin: 0;
		font-family: 'SFMono-Regular', Consolas, Monaco, monospace;
		font-size: 0.8125rem;
		line-height: 1.6;
		color: #0f172a;
		white-space: pre-wrap;
	}

	.bullets-breakdown-card {
		border-top: 1px solid #ded8cc;
		padding-top: 1.5rem;
	}

	.bb-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1rem 0;
	}

	.bullets-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.bullet-card {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 1rem;
	}

	.bc-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.4rem;
	}

	.bc-num {
		font-weight: 700;
		color: #1e3a5f;
	}

	.bc-proj {
		font-weight: 700;
		font-size: 0.875rem;
	}

	.bc-techs {
		display: flex;
		gap: 0.25rem;
		margin-left: auto;
	}

	.bc-tag {
		font-size: 0.625rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.05rem 0.35rem;
	}

	.bc-text {
		font-size: 0.8125rem;
		line-height: 1.5;
		color: #334155;
		margin: 0;
	}

	/* TAB 4: PROOF OF WORK */
	.pow-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.pow-header {
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.pow-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		margin: 0 0 0.5rem 0;
		color: #0f172a;
	}

	.pow-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0;
	}

	.empty-pow-box {
		text-align: center;
		padding: 3rem 1rem;
	}

	.empty-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.pow-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
		gap: 1.5rem;
	}

	.pow-card {
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.pow-author-row {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		margin-bottom: 0.75rem;
	}

	.author-avatar-box {
		width: 36px;
		height: 36px;
	}

	.author-img {
		width: 100%;
		height: 100%;
		border-radius: 50%;
		object-fit: cover;
	}

	.author-placeholder {
		width: 100%;
		height: 100%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 700;
		font-size: 0.875rem;
	}

	.author-details {
		flex: 1;
	}

	.author-name-link {
		font-weight: 700;
		font-size: 0.875rem;
		color: #0f172a;
		text-decoration: none;
		display: block;
	}
	.author-name-link:hover {
		text-decoration: underline;
	}

	.author-username {
		font-size: 0.6875rem;
		color: #64748b;
	}

	.sub-time {
		font-size: 0.6875rem;
		color: #94a3b8;
	}

	.sub-milestone-pill {
		font-size: 0.6875rem;
		background: #eef4f9;
		color: #1e3a5f;
		padding: 0.15rem 0.5rem;
		margin-bottom: 0.75rem;
		align-self: flex-start;
		border: 1px solid #c7d9e8;
	}

	.sub-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.0625rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
	}

	.sub-summary {
		font-size: 0.8125rem;
		line-height: 1.5;
		color: #475569;
		margin: 0 0 0.75rem 0;
	}

	.sub-reflection-quote {
		background: #ffffff;
		border-left: 2px solid #b8860b;
		padding: 0.4rem 0.625rem;
		font-size: 0.75rem;
		color: #334155;
		font-style: italic;
		margin-bottom: 0.75rem;
	}

	.quote-mark {
		font-weight: 700;
		color: #b8860b;
		margin-right: 0.2rem;
	}

	.sub-skills-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem;
		margin-bottom: 1rem;
		margin-top: auto;
	}

	.sub-skill-chip {
		font-size: 0.625rem;
		background: #f1f5f9;
		border: 1px solid #e2e8f0;
		padding: 0.1rem 0.35rem;
		color: #475569;
	}

	.sub-evidence-actions {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		padding-top: 0.75rem;
		border-top: 1px solid #ded8cc;
	}

	.btn-ev-link {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f8f6f1;
		color: #1e3a5f;
		padding: 0.3rem 0.5rem;
		border: 1px solid #ded8cc;
		text-decoration: none;
	}
	.btn-ev-link:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.btn-ev-endorse {
		font-family: inherit;
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
		padding: 0.25rem 0.5rem;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.35rem;
	}
	.btn-ev-endorse:hover {
		background: #1e3a5f;
		color: #ffffff;
	}
	.btn-ev-endorse.endorsed {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #2d7a4f;
	}
	.endorse-badge {
		background: #ded8cc;
		color: #0f172a;
		font-size: 0.625rem;
		padding: 0.05rem 0.35rem;
		font-weight: 800;
	}
	.btn-ev-endorse.endorsed .endorse-badge {
		background: #ffffff;
		color: #2d7a4f;
	}

	.btn-ev-inspect {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.3rem 0.625rem;
		text-decoration: none;
		margin-left: auto;
	}
	.btn-ev-inspect:hover {
		background: #152943;
	}

	/* TAB 5: RADAR */
	.radar-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.radar-intro {
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.radar-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		margin: 0 0 0.5rem 0;
	}

	.radar-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0;
	}

	.radar-layout {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 900px) {
		.radar-layout {
			grid-template-columns: 1fr;
		}
	}

	.radar-visual-card {
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 1.5rem;
		text-align: center;
	}

	.radar-chart-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1rem 0;
	}

	.svg-wrap {
		width: 100%;
		max-width: 320px;
		margin: 0 auto;
	}

	.radar-svg {
		width: 100%;
		height: auto;
		overflow: visible;
	}

	.radar-legend {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 0.5rem;
		margin-top: 1.5rem;
		font-size: 0.6875rem;
		color: #64748b;
	}

	.legend-box {
		width: 12px;
		height: 12px;
		background: #1e3a5f;
		opacity: 0.4;
		border: 1px solid #1e3a5f;
	}

	.matrix-card {
		border: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1.5rem;
	}

	.matrix-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1.25rem 0;
	}

	.matrix-table {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		margin-bottom: 2rem;
	}

	.matrix-row {
		display: grid;
		grid-template-columns: 140px 1fr 45px;
		gap: 0.75rem;
		align-items: center;
	}

	.matrix-axis-info {
		display: flex;
		flex-direction: column;
	}

	.axis-name {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #0f172a;
	}

	.axis-rating {
		font-size: 0.6875rem;
	}

	.rating-adv {
		color: #1e3a5f;
	}
	.rating-mid {
		color: #b8860b;
	}
	.rating-found {
		color: #64748b;
	}

	.matrix-bar-wrap {
		height: 8px;
		background: #f1ebd8;
		border: 1px solid #ded8cc;
		overflow: hidden;
	}

	.bar-fill {
		height: 100%;
		transition: width 0.3s ease;
	}

	.axis-score-val {
		font-size: 0.8125rem;
		font-weight: 700;
		text-align: right;
		color: #0f172a;
	}

	.readiness-box {
		background: #f8fafc;
		border: 2px solid #1e3a5f;
		padding: 1rem;
	}

	.readiness-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.readiness-badge {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.5rem;
	}

	.readiness-score {
		font-size: 0.875rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.readiness-desc {
		font-size: 0.75rem;
		line-height: 1.5;
		color: #475569;
		margin: 0;
	}

	.not-found-container {
		text-align: center;
		padding: 4rem 1rem;
	}

	.not-found-card {
		max-width: 440px;
		margin: 0 auto;
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem;
	}

	.not-found-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.btn-back {
		display: inline-block;
		margin-top: 1rem;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.5rem 1rem;
		text-decoration: none;
		font-weight: 600;
		font-size: 0.875rem;
	}

	.spinner {
		display: inline-block;
		width: 12px;
		height: 12px;
		border: 2px solid rgba(255, 255, 255, 0.4);
		border-top-color: #ffffff;
		border-radius: 50%;
		animation: spin 0.6s linear infinite;
		vertical-align: middle;
		margin-right: 0.35rem;
	}

	.loading-box {
		text-align: center;
		padding: 3rem 1rem;
		color: #64748b;
		font-size: 0.875rem;
	}

	.spinner-large {
		display: inline-block;
		width: 32px;
		height: 32px;
		border: 3px solid #cbd5e1;
		border-top-color: #1e3a5f;
		border-radius: 50%;
		animation: spin 0.7s linear infinite;
		margin-bottom: 1rem;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	/* TAB: ADR TRADE-OFF MATRIX */
	.adr-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
		margin-top: 1rem;
	}

	.adr-intro-bar {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1.5rem;
		border-bottom: 2px solid #0f172a;
		padding-bottom: 1.5rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.adr-kicker {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.25rem;
	}

	.adr-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
	}

	.adr-desc {
		font-size: 0.875rem;
		color: #475569;
		margin: 0;
		max-width: 780px;
		line-height: 1.5;
	}

	.btn-copy-adr {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.625rem 1.25rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
		white-space: nowrap;
	}

	.adr-filters {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
		margin-bottom: 1.5rem;
	}

	.adr-filter-chip {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.375rem 0.875rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #334155;
		cursor: pointer;
	}

	.adr-filter-chip.active {
		background: #0f172a;
		color: #ffffff;
		border-color: #0f172a;
	}

	.adr-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(500px, 1fr));
		gap: 1.5rem;
	}

	@media (max-width: 640px) {
		.adr-grid {
			grid-template-columns: 1fr;
		}
	}

	.adr-card {
		border: 1px solid #0f172a;
		background: #f8fafc;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.adr-card-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 0.75rem;
	}

	.adr-card-meta {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.adr-id {
		font-family: monospace;
		font-weight: 700;
		font-size: 0.8125rem;
		color: #1e3a5f;
	}

	.adr-cat-badge {
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 700;
		background: #e2e8f0;
		color: #334155;
		padding: 0.125rem 0.375rem;
	}

	.adr-status-badge {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 600;
		color: #166534;
		background: #dcfce7;
		padding: 0.125rem 0.5rem;
		border: 1px solid #86efac;
	}

	.adr-card-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0;
	}

	.adr-section {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.adr-sub-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #64748b;
		margin: 0;
		text-transform: uppercase;
		letter-spacing: 0.05em;
	}

	.adr-text {
		font-size: 0.8125rem;
		color: #334155;
		line-height: 1.45;
		margin: 0;
	}

	.adr-text.decision {
		font-weight: 600;
		color: #0f172a;
		background: #f1f5f9;
		padding: 0.5rem 0.75rem;
		border-left: 3px solid #1e3a5f;
	}

	.adr-metrics-bar {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.5rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.625rem;
	}

	.adr-metric-item {
		display: flex;
		flex-direction: column;
		gap: 0.125rem;
	}

	.metric-lbl {
		font-family: monospace;
		font-size: 0.5625rem;
		color: #64748b;
		font-weight: 700;
	}

	.metric-val {
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
	}

	.consequences-list {
		margin: 0;
		padding-left: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.consequences-list li {
		font-size: 0.75rem;
		color: #334155;
		line-height: 1.4;
	}

	/* INTERACTIVE ARCHITECTURE COST CALCULATOR */
	.cost-calc-panel {
		background: #f8f6f1;
		border: 2px solid #0f172a;
		padding: 1.5rem;
		margin-bottom: 2rem;
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.calc-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.calc-badge {
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 800;
		letter-spacing: 0.08em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.5rem;
		display: inline-block;
		margin-bottom: 0.4rem;
	}

	.calc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.25rem 0;
	}

	.calc-desc {
		font-size: 0.8125rem;
		color: #475569;
		margin: 0;
	}

	.btn-copy-calc {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
		padding: 0.5rem 0.875rem;
		font-size: 0.75rem;
		font-weight: 700;
		cursor: pointer;
		white-space: nowrap;
		transition: all 0.15s ease;
	}

	.btn-copy-calc:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.calc-inputs-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.calc-input-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.calc-label-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.calc-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e293b;
	}

	.calc-val-pill {
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #e2e8f0;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.calc-range {
		width: 100%;
		accent-color: #1e3a5f;
		cursor: pointer;
	}

	.calc-subtext {
		font-size: 0.6875rem;
		color: #64748b;
	}

	.calc-results-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
		gap: 1rem;
	}

	.calc-card {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		position: relative;
	}

	.calc-card.cf-stack {
		border-top: 4px solid #2d7a4f;
	}

	.calc-card.aws-stack {
		border-top: 4px solid #b8860b;
	}

	.calc-card.savings-summary {
		background: #1e3a5f;
		color: #ffffff;
		border-top: 4px solid #f59e0b;
		justify-content: center;
		text-align: center;
	}

	.calc-card-badge {
		font-family: monospace;
		font-size: 0.5625rem;
		font-weight: 800;
		letter-spacing: 0.08em;
		color: #2d7a4f;
		margin-bottom: 0.25rem;
	}

	.calc-card-badge.aws {
		color: #b8860b;
	}

	.calc-card-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.05rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
	}

	.calc-card-price {
		display: flex;
		align-items: baseline;
		gap: 0.2rem;
		margin-bottom: 1rem;
		padding-bottom: 0.75rem;
		border-bottom: 1px dashed #cbd5e1;
	}

	.calc-card-price .currency {
		font-size: 1rem;
		font-weight: 700;
		color: #0f172a;
	}

	.calc-card-price .amount {
		font-family: monospace;
		font-size: 1.85rem;
		font-weight: 800;
		color: #0f172a;
	}

	.calc-card-price .period {
		font-size: 0.75rem;
		color: #64748b;
	}

	.calc-breakdown {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		margin-bottom: 1rem;
		flex-grow: 1;
	}

	.breakdown-row {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		color: #475569;
	}

	.breakdown-row strong {
		font-family: monospace;
		color: #0f172a;
	}

	.calc-metric-highlight {
		padding: 0.5rem;
		font-size: 0.75rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f1f5f9;
		border-left: 3px solid #64748b;
	}

	.calc-metric-highlight.cf {
		background: #f0fdf4;
		border-left-color: #2d7a4f;
		color: #166534;
	}

	.calc-metric-highlight.aws {
		background: #fffbeb;
		border-left-color: #b8860b;
		color: #92400e;
	}

	.savings-kicker {
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 800;
		letter-spacing: 0.1em;
		color: #f59e0b;
		margin-bottom: 0.25rem;
	}

	.savings-pct {
		font-family: monospace;
		font-size: 3rem;
		font-weight: 900;
		color: #ffffff;
		line-height: 1;
		margin-bottom: 0.5rem;
	}

	.savings-text {
		font-size: 0.8125rem;
		color: #e2e8f0;
		line-height: 1.4;
		margin-bottom: 1rem;
	}

	.savings-features {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
		text-align: left;
		background: rgba(255, 255, 255, 0.1);
		padding: 0.75rem;
	}

	.feat-item {
		font-size: 0.75rem;
		color: #f8f6f1;
		font-family: monospace;
	}

	/* REIMBURSEMENT PROPOSAL MODAL */
	.btn-reimbursement {
		background: #f8f6f1;
		border-color: #1e3a5f;
		color: #1e3a5f;
		font-weight: 700;
	}

	.btn-reimbursement:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.reimb-modal-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		max-width: 860px;
		width: 100%;
		max-height: 90vh;
		display: flex;
		flex-direction: column;
		overflow: hidden;
	}

	.reimb-toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.75rem 1.25rem;
		background: #f8f6f1;
		border-bottom: 2px solid #0f172a;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.rt-left {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.rt-badge {
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.5rem;
	}

	.rt-ref {
		font-family: monospace;
		font-size: 0.6875rem;
		color: #64748b;
	}

	.rt-right {
		display: flex;
		gap: 0.5rem;
	}

	.btn-rt {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.4rem 0.75rem;
		border: 1px solid #0f172a;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.35rem;
	}

	.btn-rt.print {
		background: #2d7a4f;
		color: #ffffff;
	}

	.btn-rt.copy {
		background: #1e3a5f;
		color: #ffffff;
	}

	.btn-rt.close {
		background: #ffffff;
		color: #0f172a;
	}

	.reimb-document-body {
		padding: 2.25rem 2.5rem;
		overflow-y: auto;
		background: #ffffff;
		color: #0f172a;
		font-family: 'Source Serif 4', Georgia, serif;
		line-height: 1.6;
	}

	.doc-header {
		border-bottom: 2px solid #0f172a;
		padding-bottom: 1.5rem;
		margin-bottom: 1.75rem;
	}

	.doc-brand {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.6875rem;
		font-weight: 800;
		color: #64748b;
		margin-bottom: 1rem;
		border-bottom: 1px dashed #ded8cc;
		padding-bottom: 0.5rem;
	}

	.doc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		font-weight: 800;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
		line-height: 1.25;
	}

	.doc-subtitle {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0 0 1.25rem 0;
		font-style: italic;
	}

	.doc-meta-table {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 0.75rem;
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 0.85rem 1rem;
	}

	.dmt-col {
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.dmt-label {
		font-family: monospace;
		font-size: 0.5625rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.05em;
	}

	.dmt-val {
		font-family: monospace;
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
	}

	.doc-section {
		margin-bottom: 1.75rem;
	}

	.sec-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		font-weight: 700;
		color: #1e3a5f;
		border-bottom: 1px solid #cbd5e1;
		padding-bottom: 0.35rem;
		margin: 0 0 0.75rem 0;
	}

	.sec-text {
		font-size: 0.875rem;
		color: #334155;
		margin: 0;
	}

	.syllabus-parts-grid {
		display: grid;
		grid-template-columns: repeat(2, 1fr);
		gap: 1rem;
	}

	.syllabus-part-card {
		background: #fcfbf9;
		border: 1px solid #cbd5e1;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.spc-header {
		display: flex;
		justify-content: space-between;
		font-family: monospace;
		font-size: 0.625rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.spc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 0.9375rem;
		font-weight: 700;
		margin: 0;
		color: #0f172a;
	}

	.spc-desc {
		font-size: 0.75rem;
		color: #475569;
		margin: 0;
		line-height: 1.4;
	}

	.spc-projects {
		margin-top: 0.35rem;
		border-top: 1px dashed #e2e8f0;
		padding-top: 0.4rem;
	}

	.spc-proj-lbl {
		font-family: monospace;
		font-size: 0.5625rem;
		font-weight: 700;
		color: #64748b;
		display: block;
		margin-bottom: 0.2rem;
	}

	.spc-proj-item {
		font-size: 0.75rem;
		color: #1e293b;
		line-height: 1.35;
	}

	.proj-bullet {
		color: #2d7a4f;
		font-size: 0.6875rem;
		margin-right: 0.25rem;
	}

	.proj-skills {
		font-family: monospace;
		font-size: 0.625rem;
		color: #64748b;
	}

	.criteria-list {
		margin: 0;
		padding-left: 1.25rem;
		font-size: 0.8125rem;
		color: #334155;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.signoff-section {
		border-top: 2px solid #0f172a;
		padding-top: 1.25rem;
		margin-top: 2rem;
	}

	.signoff-grid {
		display: grid;
		grid-template-columns: repeat(2, 1fr);
		gap: 1.5rem;
		margin-top: 1rem;
	}

	.signoff-box {
		border: 1px solid #0f172a;
		background: #f8f6f1;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
		font-family: monospace;
		font-size: 0.75rem;
	}

	.so-lbl {
		font-weight: 800;
		color: #1e3a5f;
		border-bottom: 1px solid #cbd5e1;
		padding-bottom: 0.25rem;
		margin-bottom: 0.25rem;
	}

	.so-line {
		color: #334155;
	}

	.so-sig-space {
		margin-top: 1.5rem;
		color: #64748b;
		border-top: 1px dashed #cbd5e1;
		padding-top: 0.25rem;
	}

	/* PRINT STYLES FOR REIMBURSEMENT PROPOSAL */
	@media print {
		:global(body) {
			background: #ffffff !important;
			color: #000000 !important;
		}

		.no-print,
		.top-nav-bar,
		.track-header,
		.tabs-nav-bar,
		.roadmap-layout,
		.defense-container,
		.resume-export-container,
		.pow-container,
		.radar-tab-container,
		.adr-container,
		:global(header),
		:global(footer),
		:global(nav) {
			display: none !important;
		}

		.modal-backdrop {
			position: static !important;
			background: none !important;
			padding: 0 !important;
			inset: auto !important;
		}

		.reimb-modal-card {
			max-width: 100% !important;
			max-height: none !important;
			border: none !important;
			overflow: visible !important;
		}

		.reimb-document-body {
			padding: 0 !important;
			overflow: visible !important;
		}

		.doc-title {
			font-size: 1.5rem !important;
		}

		.syllabus-parts-grid {
			page-break-inside: avoid;
		}

		.signoff-section {
			page-break-inside: avoid;
		}
	}
</style>
