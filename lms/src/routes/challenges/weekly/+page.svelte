<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let { data } = $props();
	let challengeData = $state(data.challengeData);
	let challenge = $derived(challengeData?.challenge);
	let submission = $state(challengeData?.submission);
	let topSubmissions = $derived(challengeData?.topSubmissions || []);

	let asciiDiagram = $state(
		submission?.ascii_diagram ||
			`+------------------+       HTTPS / REST       +-----------------------+
|   Client App     | -----------------------> | Global Edge Anycast   |
| (Mobile / Web)   |                          | (Cloudflare / CloudFr)|
+------------------+                          +-----------------------+
                                                          |
                                                          | Internal VPC
                                                          v
                                              +-----------------------+
                                              | Regional API Gateway  |
                                              +-----------------------+
                                                          |
                                         +----------------+----------------+
                                         |                                 |
                                         v                                 v
                              +--------------------+             +--------------------+
                              | Local Redis Cache  |             | Async Kafka Broker |
                              | (Sliding Window)   |             | (Batch Cross-Sync) |
                              +--------------------+             +--------------------+`
	);

	let architectureSpec = $state(
		submission?.architecture_spec ||
			`1. Local Edge Redis Cluster: Token-bucket counter in-memory per region (<2ms lookup).
2. Edge Proxy: Memeriksa local counter sebelum meneruskan request ke core backend.
3. Asynchronous Batch Sync: Background daemon mengirimkan selisih agregasi token setiap 500ms via Kafka/EventBridge.
4. Fallback Mode: Jika koneksi inter-region terputus, edge beralih ke local quota conservative limit (safe partition resilience).`
	);

	let tradeoffRationale = $state(
		submission?.tradeoff_rationale ||
			`Trade-off terpilih: Eventual Consistency atas Strict Consistency.
Alasan: Mengharuskan 2-Phase Commit antar region pada SETIAP request akan menambahkan latency >150ms lintas benua, merusak user experience.
Dengan toleransi burst 5-10% selama sinkronisasi 500ms, sistem menjamin availability 99.999% dan latency critical path di bawah 3ms.`
	);

	let isSubmitting = $state(false);

	async function submitSolution() {
		if (!asciiDiagram.trim() || !architectureSpec.trim() || !tradeoffRationale.trim()) {
			addToast('Lengkapi diagram ASCII, spesifikasi, dan trade-off terlebih dahulu.', 'error');
			return;
		}

		isSubmitting = true;
		try {
			const res = await fetch('/api/challenges/weekly', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					challengeId: challenge.id,
					asciiDiagram,
					architectureSpec,
					tradeoffRationale,
				}),
			});

			const json = await res.json();
			if (json.success) {
				submission = {
					ascii_diagram: asciiDiagram,
					architecture_spec: architectureSpec,
					tradeoff_rationale: tradeoffRationale,
					score: json.score,
					feedback: json.feedback,
				};
				addToast(json.message, json.passed ? 'success' : 'info');
			} else {
				addToast(json.error || 'Gagal mengirimkan solusi.', 'error');
			}
		} catch (e) {
			addToast('Terjadi kesalahan koneksi evaluasi.', 'error');
		} finally {
			isSubmitting = false;
		}
	}
</script>

<svelte:head>
	<title>{challenge?.title || 'Weekly Architecture Challenge'} | NextWork</title>
</svelte:head>

<div class="challenge-page">
	<div class="nav-bar">
		<a href="/projects" class="btn-back">← Kembali ke Proyek</a>
		<div class="brand-tag">🏆 WEEKLY ARCHITECTURE CHALLENGE</div>
	</div>

	{#if !challengeData || !challenge}
		<div class="error-box">
			<h3>Tantangan Tidak Aktif</h3>
			<p>Belum ada tantangan arsitektur mingguan yang sedang berjalan.</p>
			<a href="/projects" class="btn-return">Kembali ke Daftar Proyek</a>
		</div>
	{:else}
		<!-- Challenge Briefing Card -->
		<header class="challenge-hero">
			<div class="hero-top">
				<span class="week-pill">MINGGU KE-{challenge.week_number}</span>
				<span class="xp-pill">🏆 +{challenge.xp_reward} XP Reward</span>
			</div>
			<h1 class="challenge-title">{challenge.title}</h1>
			<p class="problem-statement">{challenge.problem_statement}</p>

			<div class="constraints-grid">
				<div class="spec-card">
					<div class="spec-label">📈 Skala Trafik:</div>
					<div class="spec-value">{challenge.traffic_scale}</div>
				</div>
				<div class="spec-card">
					<div class="spec-label">⚡ Batasan Sistem:</div>
					<div class="spec-value pre-wrap">{challenge.constraints}</div>
				</div>
				<div class="spec-card">
					<div class="spec-label">🎯 Rubrik Evaluasi:</div>
					<div class="spec-value">{challenge.evaluation_rubric}</div>
				</div>
			</div>
		</header>

		<!-- Prior Submission Score Card (if evaluated) -->
		{#if submission && typeof submission.score === 'number'}
			<div class="review-banner" class:passed={submission.score >= 70}>
				<div class="score-dial">
					<span class="score-num">{submission.score}</span>
					<span class="score-max">/100</span>
				</div>
				<div class="review-text-wrap">
					<div class="review-status">
						{submission.score >= 70 ? '✅ ARCHITECTURE APPROVED (PASSED)' : '⚠️ REVISION REQUESTED'}
					</div>
					<div class="review-critique">{submission.feedback}</div>
				</div>
			</div>
		{/if}

		<!-- Submission Form -->
		<section class="solution-card">
			<h2 class="form-title">📝 Ajukan Desain Arsitektur Anda</h2>
			<p class="form-subtitle">
				Rancang topologi sistem, tentukan komponen, dan jelaskan argumen trade-off konsistensi vs latency.
			</p>

			<div class="form-group">
				<label for="ascii-input" class="field-label">
					1. Diagram Topologi Arsitektur (Format ASCII Box):
				</label>
				<textarea
					id="ascii-input"
					bind:value={asciiDiagram}
					rows="12"
					class="textarea monospace"
				></textarea>
			</div>

			<div class="form-group">
				<label for="spec-input" class="field-label">
					2. Spesifikasi Komponen & Data Flow:
				</label>
				<textarea
					id="spec-input"
					bind:value={architectureSpec}
					rows="6"
					class="textarea"
				></textarea>
			</div>

			<div class="form-group">
				<label for="tradeoff-input" class="field-label">
					3. Analisis Trade-off & Mitigasi Network Partition (CAP Theorem):
				</label>
				<textarea
					id="tradeoff-input"
					bind:value={tradeoffRationale}
					rows="5"
					class="textarea"
				></textarea>
			</div>

			<div class="action-footer">
				<button
					type="button"
					class="btn-submit"
					disabled={isSubmitting}
					onclick={submitSolution}
				>
					{#if isSubmitting}
						<span class="spinner">⏳</span> Menghubungkan ke Principal Architect Evaluator...
					{:else}
						🚀 Kirimkan Desain untuk Evaluasi AI (+{challenge.xp_reward} XP) →
					{/if}
				</button>
			</div>
		</section>

		<!-- Top Community Architects Leaderboard -->
		{#if topSubmissions.length > 0}
			<section class="leaderboard-card">
				<h3 class="lb-title">🏛️ Architect Hall of Fame — Minggu Ini</h3>
				<div class="lb-list">
					{#each topSubmissions as sub, idx}
						<div class="lb-item">
							<span class="lb-rank">#{idx + 1}</span>
							<span class="lb-user">Architect {sub.user_id.slice(0, 8)}...</span>
							<span class="lb-score">{sub.score}/100</span>
						</div>
					{/each}
				</div>
			</section>
		{/if}
	{/if}
</div>

<style>
	.challenge-page {
		max-width: 1000px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.nav-bar {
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
		color: #b8860b;
		background: #fdfaf0;
		border: 1px solid #feebc8;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.challenge-hero {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 1.5rem;
	}

	.hero-top {
		display: flex;
		gap: 0.6rem;
		margin-bottom: 0.5rem;
	}

	.week-pill {
		font-size: 0.72rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
	}

	.xp-pill {
		font-size: 0.72rem;
		font-weight: 700;
		background: #f0fdf4;
		color: #2d7a4f;
		border: 1px solid #bbf7d0;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
	}

	.challenge-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		font-weight: 700;
	}

	.problem-statement {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.55;
		margin: 0 0 1.5rem;
	}

	.constraints-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
		gap: 1rem;
	}

	.spec-card {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.spec-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #718096;
		margin-bottom: 0.35rem;
	}

	.spec-value {
		font-size: 0.82rem;
		color: #2d3748;
		line-height: 1.4;
	}

	.pre-wrap {
		white-space: pre-wrap;
	}

	/* Review Banner */
	.review-banner {
		background: #fffaf0;
		border: 1px solid #feebc8;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		align-items: center;
		gap: 1.5rem;
		margin-bottom: 1.5rem;
	}

	.review-banner.passed {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.score-dial {
		background: #ffffff;
		border: 2px solid #1e3a5f;
		border-radius: 50%;
		width: 70px;
		height: 70px;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		flex-shrink: 0;
	}

	.score-num {
		font-size: 1.4rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1;
	}

	.score-max {
		font-size: 0.65rem;
		color: #718096;
	}

	.review-text-wrap {
		flex: 1;
	}

	.review-status {
		font-size: 0.78rem;
		font-weight: 800;
		color: #2d7a4f;
		margin-bottom: 0.35rem;
	}

	.review-banner:not(.passed) .review-status {
		color: #b8860b;
	}

	.review-critique {
		font-size: 0.88rem;
		color: #2d3748;
		line-height: 1.45;
	}

	/* Solution Card */
	.solution-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 1.5rem;
	}

	.form-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.form-subtitle {
		font-size: 0.85rem;
		color: #718096;
		margin: 0 0 1.5rem;
	}

	.form-group {
		margin-bottom: 1.5rem;
	}

	.field-label {
		display: block;
		font-size: 0.82rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.4rem;
	}

	.textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 0.85rem;
		font-family: inherit;
		font-size: 0.88rem;
		color: #1a202c;
		background: #fdfdfc;
		line-height: 1.45;
	}

	.textarea.monospace {
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
		background: #0f172a;
		color: #f8fafc;
	}

	.action-footer {
		display: flex;
		justify-content: flex-end;
		margin-top: 1.5rem;
	}

	.btn-submit {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-submit:hover:not(:disabled) {
		background: #142841;
	}

	.btn-submit:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* Leaderboard */
	.leaderboard-card {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem 1.5rem;
	}

	.lb-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.85rem;
	}

	.lb-list {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.lb-item {
		display: flex;
		align-items: center;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem 0.75rem;
		font-size: 0.82rem;
	}

	.lb-rank {
		font-weight: 800;
		color: #b8860b;
		width: 32px;
	}

	.lb-user {
		flex: 1;
		color: #4a5568;
		font-family: monospace;
	}

	.lb-score {
		font-weight: 700;
		color: #2d7a4f;
	}

	.error-box {
		background: #fff5f5;
		border: 1px solid #fed7d7;
		padding: 2rem;
		border-radius: 8px;
		text-align: center;
	}

	.btn-return {
		display: inline-block;
		margin-top: 1rem;
		background: #1e3a5f;
		color: white;
		padding: 0.5rem 1rem;
		border-radius: 6px;
		text-decoration: none;
		font-size: 0.85rem;
	}
</style>
