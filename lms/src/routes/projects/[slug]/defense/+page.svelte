<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let { data } = $props();
	let defenseData = $state(data.defenseData);
	let slug = $derived(data.slug);

	let answers = $state<Record<number, string>>({});
	let isSubmitting = $state(false);
	let resultModal = $state<any>(null);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	async function submitDefense() {
		const questions = defenseData?.questions || [];
		const payloadAnswers = questions.map((q: any) => ({
			questionId: q.id,
			question: q.question,
			answer: (answers[q.id] || '').trim(),
		}));

		if (payloadAnswers.some((a: any) => a.answer.length < 15)) {
			toast.error('Harap berikan argumen teknis lengkap untuk setiap pertanyaan (minimal 15 karakter).');
			return;
		}

		isSubmitting = true;
		try {
			const res = await fetch(`/api/projects/${slug}/defense`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ answers: payloadAnswers }),
			});

			const json = (await res.json()) as any;
			if (json.success && json.data) {
				resultModal = json.data;
				toast.success(
					json.data.passed
						? `Selamat! Anda lulus pembelaan arsitektur (${json.data.score}/100)!`
						: `Hasil evaluasi: ${json.data.score}/100. Pelajari catatan untuk mencoba lagi.`
				);
				// Update state to defended
				defenseData = {
					...defenseData,
					defended: true,
					score: json.data.score,
					passed: json.data.passed,
					critique: json.data.critique,
					badgeAwarded: json.data.badge,
					answers: payloadAnswers.map((a: any) => a.answer),
				};
			} else {
				toast.error(json.error || 'Gagal memproses evaluasi pembelaan.');
			}
		} catch (err: any) {
			toast.error('Gagal terhubung ke layanan AI Defense.');
		} finally {
			isSubmitting = false;
		}
	}
</script>

<svelte:head>
	<title>Architecture Defense — {defenseData?.project?.title || slug} | NextWork</title>
</svelte:head>

<div class="defense-page">
	<!-- Top Bar -->
	<div class="nav-bar">
		<a href="/projects/{slug}" class="btn-back">
			← Kembali ke Lab Runner
		</a>
		<div class="brand-tag">
			🛡️ ARCHITECTURE DEFENSE BOARD
		</div>
	</div>

	{#if !defenseData}
		<div class="error-card">
			<h3>Gagal Memuat Sesi Defense</h3>
			<p>Pastikan proyek terdaftar dan memiliki spesifikasi arsitektur.</p>
			<a href="/projects/{slug}" class="btn-return">Kembali ke Proyek</a>
		</div>
	{:else}
		<header class="defense-header">
			<div class="header-pre">NEXTWORK TECHNICAL INTERVIEW</div>
			<h1 class="project-title">{defenseData.project?.title || slug}</h1>
			<p class="project-subtitle">
				Uji pemahaman sistem, trade-off arsitektur, dan ketahanan kegagalan solusi Anda di hadapan Dewan Evaluasi Arsitek AI.
			</p>
		</header>

		<!-- Architectural Context Box -->
		{#if defenseData.project?.architectureDiag}
			<section class="blueprint-section">
				<div class="blueprint-title">📐 Verified Architecture Blueprint</div>
				<pre class="blueprint-pre">{defenseData.project.architectureDiag}</pre>
			</section>
		{/if}

		{#if defenseData.defended}
			<!-- Already Defended Result Card -->
			<section class="result-card" in:fade={{ duration: 150 }}>
				<div class="score-row">
					<div class="score-badge" class:passed={defenseData.passed}>
						<span class="score-number">{defenseData.score}</span>
						<span class="score-label">/ 100</span>
					</div>
					<div class="verdict-info">
						<div class="verdict-status" class:passed={defenseData.passed}>
							{defenseData.passed ? '✓ ARCHITECTURE VERIFIED' : '⚠ REVISION RECOMMENDED'}
						</div>
						{#if defenseData.badgeAwarded}
							<div class="award-badge">
								🎖️ Badge: <strong>{defenseData.badgeAwarded}</strong> (+300 XP)
							</div>
						{/if}
					</div>
				</div>

				<div class="critique-box">
					<div class="critique-label">Architectural Critique & Recommendations:</div>
					<div class="critique-content">
						{#each (defenseData.critique || '').split('\n\n') as para}
							<p>{para}</p>
						{/each}
					</div>
				</div>

				<div class="recap-section">
					<h3>Rekapitulasi Pertanyaan & Argumen Anda</h3>
					{#each (defenseData.questions || []) as q, idx}
						<div class="qa-item">
							<div class="qa-q">{idx + 1}. {q.topic || 'Pertanyaan'}: {q.question || q}</div>
							<div class="qa-a">
								<strong>Argumen Anda:</strong> {defenseData.answers?.[idx] || '—'}
							</div>
						</div>
					{/each}
				</div>

				<div class="actions-footer">
					<button
						type="button"
						class="btn-retake"
						onclick={() => {
							defenseData = { ...defenseData, defended: false };
						}}
					>
						🔄 Uji Ulang Pembelaan
					</button>
					<a href="/projects/{slug}" class="btn-primary">
						Kembali ke Lab Proyek →
					</a>
				</div>
			</section>
		{:else}
			<!-- Questioning Phase -->
			<section class="defense-form-section">
				<div class="instructions-banner">
					<strong>Instruksi Ujian Arsitektur:</strong> Dewan arsitek akan menguji 4 dimensi kritis solusi Anda: Skalabilitas, Kegagalan (Resilience), Batas Keamanan, dan Trade-off Teknologi. Jawab setiap pertanyaan dengan bukti teknis spesifik.
				</div>

				<div class="questions-list">
					{#each (defenseData.questions || []) as q, idx}
						<div class="question-card">
							<div class="q-header">
								<span class="q-number">DIMENSI #{idx + 1}</span>
								<span class="q-topic">{q.topic}</span>
							</div>
							<p class="q-text">{q.question}</p>
							<label for="ans-{q.id}" class="sr-only">Jawaban Anda untuk pertanyaan {idx + 1}</label>
							<textarea
								id="ans-{q.id}"
								bind:value={answers[q.id]}
								rows="4"
								placeholder="Tuliskan analisis arsitektur, parameter teknis, atau mekanisme pertahanan Anda..."
								class="ans-textarea"
							></textarea>
						</div>
					{/each}
				</div>

				<div class="submit-row">
					<button
						type="button"
						class="btn-submit-defense"
						disabled={isSubmitting}
						onclick={submitDefense}
					>
						{isSubmitting ? 'Dewan Arsitek Sedang Menguji...' : '🛡️ Ajukan Pembelaan Arsitektur (+300 XP) →'}
					</button>
				</div>
			</section>
		{/if}
	{/if}
</div>

<style>
	.defense-page {
		max-width: 900px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.btn-back {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.btn-back:hover {
		text-decoration: underline;
	}

	.brand-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.5px;
	}

	.defense-header {
		margin-bottom: 2rem;
	}

	.header-pre {
		font-size: 0.72rem;
		font-weight: 700;
		color: #b8860b;
		letter-spacing: 1px;
		text-transform: uppercase;
		margin-bottom: 0.35rem;
	}

	.project-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
		font-weight: 700;
	}

	.project-subtitle {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	.blueprint-section {
		background: #0f172a;
		border: 1px solid #1e293b;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 2rem;
		color: #f8fafc;
	}

	.blueprint-title {
		font-size: 0.76rem;
		font-weight: 700;
		text-transform: uppercase;
		color: #38bdf8;
		letter-spacing: 0.5px;
		margin-bottom: 0.75rem;
	}

	.blueprint-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		line-height: 1.45;
		color: #cbd5e1;
		overflow-x: auto;
	}

	.instructions-banner {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		padding: 1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		line-height: 1.5;
		color: #2d3748;
		margin-bottom: 1.75rem;
	}

	.questions-list {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.question-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.q-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.q-number {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #e9f0f8;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
	}

	.q-topic {
		font-size: 0.75rem;
		font-weight: 600;
		color: #718096;
	}

	.q-text {
		font-size: 0.95rem;
		font-weight: 600;
		color: #1a202c;
		line-height: 1.45;
		margin: 0;
	}

	.ans-textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		font-family: inherit;
		font-size: 0.88rem;
		color: #1a202c;
		background: #fdfdfc;
		resize: vertical;
	}

	.ans-textarea:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.submit-row {
		margin-top: 2rem;
		display: flex;
		justify-content: flex-end;
	}

	.btn-submit-defense {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
		transition: background 0.15s;
	}

	.btn-submit-defense:hover:not(:disabled) {
		background: #142841;
	}

	.btn-submit-defense:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* Results Card */
	.result-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.score-row {
		display: flex;
		align-items: center;
		gap: 1.5rem;
		padding-bottom: 1.25rem;
		border-bottom: 1px solid #f1eee7;
	}

	.score-badge {
		background: #f8f6f1;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1.25rem;
		text-align: center;
	}

	.score-badge.passed {
		border-color: #2d7a4f;
		background: #f0fdf4;
	}

	.score-number {
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.score-badge.passed .score-number {
		color: #2d7a4f;
	}

	.score-label {
		font-size: 0.85rem;
		color: #718096;
	}

	.verdict-status {
		font-size: 1.15rem;
		font-weight: 800;
		letter-spacing: 0.5px;
		color: #b8860b;
	}

	.verdict-status.passed {
		color: #2d7a4f;
	}

	.award-badge {
		font-size: 0.85rem;
		color: #1e3a5f;
		margin-top: 0.35rem;
	}

	.critique-box {
		background: #fdfdfc;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 1rem 1.25rem;
	}

	.critique-label {
		font-size: 0.75rem;
		font-weight: 700;
		text-transform: uppercase;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.critique-content p {
		margin: 0.35rem 0;
		font-size: 0.88rem;
		line-height: 1.5;
		color: #2d3748;
	}

	.recap-section {
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.recap-section h3 {
		font-size: 0.95rem;
		color: #1e3a5f;
		margin: 0;
	}

	.qa-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.82rem;
	}

	.qa-q {
		font-weight: 600;
		color: #1e3a5f;
	}

	.qa-a {
		color: #4a5568;
		line-height: 1.45;
	}

	.actions-footer {
		display: flex;
		justify-content: flex-end;
		gap: 0.75rem;
		padding-top: 1rem;
		border-top: 1px solid #f1eee7;
	}

	.btn-retake {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 1rem;
		font-size: 0.85rem;
		font-weight: 600;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-retake:hover {
		background: #ded8cc;
	}

	.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.5rem 1.25rem;
		font-size: 0.85rem;
		font-weight: 600;
		text-decoration: none;
	}

	.btn-primary:hover {
		background: #142841;
	}

	.error-card {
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

	.sr-only {
		position: absolute;
		width: 1px;
		height: 1px;
		padding: 0;
		margin: -1px;
		overflow: hidden;
		clip: rect(0, 0, 0, 0);
		white-space: nowrap;
		border-width: 0;
	}
</style>
