<script lang="ts">
	let { data } = $props<{ data: { challenges: any[]; submissions: any[] } }>();

	let challenges = $state(data?.challenges || []);
	let submissions = $state(data?.submissions || []);

	let selectedIndex = $state(0);
	let activeChallenge = $derived(challenges[selectedIndex] || null);

	let userCode = $state(challenges[0]?.starterCode || '');
	let isSubmitting = $state(false);
	let runOutput = $state<{
		passed: boolean;
		score: number;
		testResults: { name: string; passed: boolean; message: string }[];
		badgeEarned: string | null;
	} | null>(null);

	function selectChallenge(idx: number) {
		selectedIndex = idx;
		userCode = challenges[idx]?.starterCode || '';
		runOutput = null;
	}

	function resetCode() {
		if (activeChallenge) {
			userCode = activeChallenge.starterCode;
			runOutput = null;
		}
	}

	function loadReferenceSolution() {
		if (!activeChallenge) return;
		if (activeChallenge.id === 'ch-cache-stampede') {
			userCode = `// In-memory flight registry for active requests
const inFlight = new Map<string, Promise<string>>();

export async function fetchWithSingleflight(
    key: string,
    fetchOrigin: () => Promise<string>
): Promise<string> {
    const existing = inFlight.get(key);
    if (existing) {
        return existing;
    }

    const promise = (async () => {
        try {
            return await fetchOrigin();
        } finally {
            inFlight.delete(key);
        }
    })();

    inFlight.set(key, promise);
    return promise;
}`;
		} else if (activeChallenge.id === 'ch-token-bucket') {
			userCode = `interface BucketState {
    tokens: number;
    lastRefillMs: number;
}

const buckets = new Map<string, BucketState>();
const CAPACITY = 10;
const REFILL_RATE_PER_SEC = 2;

export function allowRequest(ip: string, nowMs: number): { allowed: boolean; remainingTokens: number } {
    let bucket = buckets.get(ip);
    if (!bucket) {
        bucket = { tokens: CAPACITY, lastRefillMs: nowMs };
        buckets.set(ip, bucket);
    } else {
        const elapsedSec = (nowMs - bucket.lastRefillMs) / 1000;
        if (elapsedSec > 0) {
            bucket.tokens = Math.min(CAPACITY, bucket.tokens + elapsedSec * REFILL_RATE_PER_SEC);
            bucket.lastRefillMs = nowMs;
        }
    }

    if (bucket.tokens >= 1) {
        bucket.tokens -= 1;
        return { allowed: true, remainingTokens: Math.floor(bucket.tokens) };
    }

    return { allowed: false, remainingTokens: 0 };
}`;
		} else if (activeChallenge.id === 'ch-outbox-batch') {
			userCode = `export function processEvent(
    eventId: string,
    payload: any,
    processedLog: Set<string>
): { duplicate: boolean; result: string } {
    if (processedLog.has(eventId)) {
        return { duplicate: true, result: 'SKIPPED' };
    }
    processedLog.add(eventId);
    return { duplicate: false, result: 'PROCESSED' };
}`;
		}
	}

	async function submitSolution() {
		if (!activeChallenge) return;
		isSubmitting = true;
		runOutput = null;

		try {
			const res = await fetch(`/api/challenges/take-home/${activeChallenge.id}/submit`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ code: userCode })
			});

			const json = await res.json();
			if (json.success) {
				runOutput = {
					passed: json.passed,
					score: json.score,
					testResults: json.testResults,
					badgeEarned: json.badgeEarned
				};

				// Update submissions list
				submissions = [
					{
						challenge_id: activeChallenge.id,
						status: json.passed ? 'passed' : 'failed',
						score: json.score,
						created_at: json.submittedAt || new Date().toISOString()
					},
					...submissions
				];
			} else {
				alert(json.error || 'Submission gagal dievaluasi.');
			}
		} catch (e: any) {
			alert('Network error: ' + e.message);
		} finally {
			isSubmitting = false;
		}
	}
</script>

<svelte:head>
	<title>Take-Home Challenge Simulator — NextWork</title>
</svelte:head>

<div class="challenge-page">
	<!-- Top Navigation Banner -->
	<header class="page-header">
		<div class="header-container">
			<div class="breadcrumb">
				<a href="/jobs">← Bursa Kerja</a>
				<span>/</span>
				<span>Sistem Seleksi Teknis</span>
				<span>/</span>
				<span class="active">Take-Home Simulator</span>
			</div>

			<div class="header-main">
				<div>
					<h1>Take-Home Coding Challenge Simulator</h1>
					<p class="subtitle">
						Simulasi tes teknis arsitektur sistem edge dari tim engineering mitra. Kerjakan tantangan bug fix, eksekusi test runner in-browser sandbox, dan dapatkan lencana <strong>Verified Bug Hunter</strong>.
					</p>
				</div>
				<div class="header-actions">
					<a href="/jobs" class="btn btn-secondary">
						<span>💼</span> Lihat Lowongan Kerja
					</a>
					<a href="/tools/arch-canvas" class="btn btn-secondary">
						<span>📐</span> Architecture Canvas
					</a>
				</div>
			</div>

			<!-- Challenge Tabs -->
			<div class="challenge-tabs">
				{#each challenges as ch, idx}
					{@const pastSub = submissions.find((s: any) => s.challenge_id === ch.id && s.status === 'passed')}
					<button
						type="button"
						class="tab-btn"
						class:active={selectedIndex === idx}
						onclick={() => selectChallenge(idx)}
					>
						<span class="tab-status-icon">{pastSub ? '✓' : '⚡'}</span>
						<span class="tab-title">{ch.title}</span>
						<span class="diff-badge {ch.difficulty.toLowerCase()}">{ch.difficulty}</span>
					</button>
				{/each}
			</div>
		</div>
	</header>

	{#if activeChallenge}
		<main class="challenge-container">
			<div class="challenge-grid">
				<!-- Left: Problem Description & Requirements -->
				<div class="problem-panel">
					<div class="panel-header">
						<span class="company-badge">{activeChallenge.company}</span>
						<span class="track-tag">{activeChallenge.track}</span>
					</div>

					<h2 class="problem-title">{activeChallenge.title}</h2>

					<div class="problem-desc">
						<p>{activeChallenge.description}</p>
					</div>

					<div class="test-specs-box">
						<h3>Kriteria Test Suite</h3>
						<ul>
							{#each activeChallenge.testCases as tc}
								<li>
									<strong>{tc.name}</strong>
									<span class="expected-val">Ekspektasi: <code>{tc.expected}</code></span>
								</li>
							{/each}
						</ul>
					</div>

					<div class="challenge-rewards-box">
						<h4>Hadiah Kelulusan</h4>
						<div class="rewards-row">
							<div class="reward-pill xp">
								<span class="icon">⭐</span>
								<strong>+100 XP</strong>
							</div>
							<div class="reward-pill badge">
								<span class="icon">🛡️</span>
								<strong>Badge: Verified Bug Hunter</strong>
							</div>
						</div>
						<p class="reward-note">
							Hasil lolos otomatis tersinkronisasi ke profil dan memperkuat skor seleksi lamaran kerja di bursa /jobs.
						</p>
					</div>
				</div>

				<!-- Right: Code Editor & Test Console -->
				<div class="editor-panel">
					<div class="editor-toolbar">
						<div class="toolbar-left">
							<span class="file-name">solution.ts</span>
							<span class="runtime-tag">Edge Runtime (V8)</span>
						</div>
						<div class="toolbar-right">
							<button type="button" class="btn-tool" onclick={loadReferenceSolution} title="Muat Solusi Referensi">
								💡 Solusi Referensi
							</button>
							<button type="button" class="btn-tool" onclick={resetCode} title="Reset Kode">
								↺ Reset
							</button>
							<button
								type="button"
								class="btn-run"
								onclick={submitSolution}
								disabled={isSubmitting}
							>
								{isSubmitting ? 'Mengevaluasi...' : '▶ Jalankan Tes & Submit'}
							</button>
						</div>
					</div>

					<div class="code-area-wrapper">
						<textarea
							class="code-textarea"
							bind:value={userCode}
							rows="16"
							spellcheck="false"
						></textarea>
					</div>

					<!-- Test Output Console -->
					<div class="console-box">
						<div class="console-header">
							<span>Test Runner Output</span>
							{#if runOutput}
								<span class="console-status" class:passed={runOutput.passed}>
									{runOutput.passed ? 'ALL TESTS PASSED (100%)' : `FAILED (${runOutput.score}%)`}
								</span>
							{/if}
						</div>

						<div class="console-body">
							{#if !runOutput}
								<div class="console-placeholder">
									Klik <strong>"Jalankan Tes & Submit"</strong> untuk mengevaluasi kode Anda pada Edge Sandbox.
								</div>
							{:else}
								{#if runOutput.passed}
									<div class="passed-banner">
										<div class="banner-title">🎉 Luar Biasa! Semua Pengujian Berhasil Lolos.</div>
										<p class="banner-desc">
											Solusi Anda memenuhi standar ketahanan edge sistem. +100 XP dan badge <strong>{runOutput.badgeEarned}</strong> berhasil disimpan ke profil!
										</p>
									</div>
								{/if}

								<div class="test-results-list">
									{#each runOutput.testResults as test}
										<div class="test-item" class:passed={test.passed} class:failed={!test.passed}>
											<span class="status-sym">{test.passed ? '✓' : '✕'}</span>
											<div class="test-info">
												<strong class="test-name">{test.name}</strong>
												<span class="test-msg">{test.message}</span>
											</div>
										</div>
									{/each}
								</div>
							{/if}
						</div>
					</div>
				</div>
			</div>
		</main>
	{/if}
</div>

<style>
	:global(:root) {
		--academic-blue: #1E3A5F;
		--academic-cream: #F8F6F1;
		--academic-khaki: #DED8CC;
		--academic-green: #2D7A4F;
		--academic-warning: #B8860B;
		--academic-brick: #A63D40;
		--academic-border: #0F172A;
		--academic-text: #0F172A;
		--academic-muted: #556270;
	}

	.challenge-page {
		background-color: var(--academic-cream);
		min-height: 100vh;
		color: var(--academic-text);
		font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
		padding-bottom: 60px;
	}

	.header-container,
	.challenge-container {
		max-width: 1400px;
		margin: 0 auto;
		padding: 0 24px;
	}

	.page-header {
		background: #ffffff;
		border-bottom: 2px solid var(--academic-border);
		padding: 24px 0 0;
	}

	.breadcrumb {
		font-size: 13px;
		color: var(--academic-muted);
		display: flex;
		gap: 8px;
		margin-bottom: 12px;
	}

	.breadcrumb a {
		color: var(--academic-blue);
		text-decoration: none;
		font-weight: 600;
	}

	.breadcrumb .active {
		font-weight: 700;
		color: var(--academic-text);
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 20px;
		flex-wrap: wrap;
		margin-bottom: 20px;
	}

	.header-main h1 {
		font-size: 26px;
		font-weight: 800;
		color: var(--academic-blue);
		margin: 0 0 6px 0;
		letter-spacing: -0.5px;
	}

	.subtitle {
		font-size: 14px;
		color: var(--academic-muted);
		margin: 0;
		max-width: 760px;
		line-height: 1.4;
	}

	.header-actions {
		display: flex;
		gap: 10px;
	}

	.btn {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		padding: 8px 14px;
		font-size: 13px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		color: var(--academic-text);
		text-decoration: none;
		cursor: pointer;
		border-radius: 0;
	}

	.btn:hover {
		background: #ece7dc;
	}

	.challenge-tabs {
		display: flex;
		gap: 4px;
		overflow-x: auto;
		margin-top: 14px;
	}

	.tab-btn {
		display: flex;
		align-items: center;
		gap: 8px;
		padding: 10px 16px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		border-bottom: none;
		font-size: 13px;
		font-weight: 700;
		cursor: pointer;
		color: var(--academic-text);
		border-radius: 0;
	}

	.tab-btn.active {
		background: #ffffff;
		border-top: 3px solid var(--academic-blue);
		margin-bottom: -1px;
		padding-bottom: 11px;
	}

	.tab-status-icon {
		font-size: 12px;
		font-weight: 900;
		color: var(--academic-blue);
	}

	.diff-badge {
		font-size: 10px;
		font-weight: 800;
		padding: 2px 6px;
		border: 1px solid var(--academic-border);
	}

	.diff-badge.hard { background: #fee2e2; color: var(--academic-brick); }
	.diff-badge.medium { background: #fef3c7; color: #92400e; }

	/* Main Grid */
	.challenge-grid {
		display: grid;
		grid-template-columns: 460px 1fr;
		gap: 24px;
		margin-top: 24px;
		align-items: start;
	}

	@media (max-width: 960px) {
		.challenge-grid {
			grid-template-columns: 1fr;
		}
	}

	/* Problem Panel */
	.problem-panel {
		background: #ffffff;
		border: 2px solid var(--academic-border);
		padding: 20px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.panel-header {
		display: flex;
		gap: 8px;
		align-items: center;
		flex-wrap: wrap;
	}

	.company-badge {
		font-size: 12px;
		font-weight: 800;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 3px 8px;
		color: var(--academic-blue);
	}

	.track-tag {
		font-size: 11px;
		color: var(--academic-muted);
		font-weight: 600;
	}

	.problem-title {
		font-size: 18px;
		font-weight: 800;
		margin: 0;
		color: var(--academic-blue);
	}

	.problem-desc {
		font-size: 13px;
		line-height: 1.6;
		color: var(--academic-text);
		white-space: pre-line;
	}

	.test-specs-box {
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 14px;
	}

	.test-specs-box h3 {
		font-size: 13px;
		font-weight: 800;
		margin: 0 0 10px 0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.test-specs-box ul {
		margin: 0;
		padding-left: 18px;
		display: flex;
		flex-direction: column;
		gap: 8px;
		font-size: 12px;
	}

	.expected-val {
		display: block;
		font-size: 11px;
		color: var(--academic-muted);
		margin-top: 2px;
	}

	.expected-val code {
		background: #ffffff;
		padding: 2px 4px;
		border: 1px solid var(--academic-khaki);
	}

	.challenge-rewards-box {
		border-top: 1px solid var(--academic-khaki);
		padding-top: 14px;
	}

	.challenge-rewards-box h4 {
		margin: 0 0 8px 0;
		font-size: 12px;
		font-weight: 800;
		text-transform: uppercase;
	}

	.rewards-row {
		display: flex;
		gap: 8px;
		flex-wrap: wrap;
	}

	.reward-pill {
		display: flex;
		align-items: center;
		gap: 6px;
		font-size: 12px;
		padding: 6px 10px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
	}

	.reward-pill.xp {
		border-left: 4px solid var(--academic-warning);
	}

	.reward-pill.badge {
		border-left: 4px solid var(--academic-green);
	}

	.reward-note {
		font-size: 11px;
		color: var(--academic-muted);
		margin: 8px 0 0 0;
		line-height: 1.4;
	}

	/* Editor Panel */
	.editor-panel {
		background: #ffffff;
		border: 2px solid var(--academic-border);
		display: flex;
		flex-direction: column;
	}

	.editor-toolbar {
		padding: 10px 14px;
		background: #fdfcf9;
		border-bottom: 2px solid var(--academic-border);
		display: flex;
		justify-content: space-between;
		align-items: center;
		flex-wrap: wrap;
		gap: 10px;
	}

	.toolbar-left {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.file-name {
		font-size: 13px;
		font-weight: 800;
		font-family: monospace;
	}

	.runtime-tag {
		font-size: 11px;
		color: var(--academic-muted);
		background: var(--academic-cream);
		border: 1px solid var(--academic-khaki);
		padding: 2px 6px;
	}

	.toolbar-right {
		display: flex;
		gap: 8px;
	}

	.btn-tool {
		font-size: 12px;
		font-weight: 700;
		padding: 6px 10px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		cursor: pointer;
	}

	.btn-tool:hover {
		background: #ece7dc;
	}

	.btn-run {
		font-size: 12px;
		font-weight: 800;
		padding: 6px 14px;
		border: 1px solid var(--academic-border);
		background: var(--academic-blue);
		color: #ffffff;
		cursor: pointer;
	}

	.btn-run:hover:not(:disabled) {
		background: #142842;
	}

	.code-area-wrapper {
		background: #0f172a;
	}

	.code-textarea {
		width: 100%;
		box-sizing: border-box;
		background: #0f172a;
		color: #f8fafc;
		font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, monospace;
		font-size: 13px;
		line-height: 1.6;
		padding: 14px;
		border: none;
		outline: none;
		resize: vertical;
	}

	/* Console Box */
	.console-box {
		border-top: 2px solid var(--academic-border);
		background: #fdfcf9;
	}

	.console-header {
		padding: 8px 14px;
		background: var(--academic-cream);
		border-bottom: 1px solid var(--academic-khaki);
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 12px;
		font-weight: 800;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.console-status {
		font-size: 11px;
		padding: 2px 6px;
		border: 1px solid var(--academic-border);
		background: #fee2e2;
		color: var(--academic-brick);
	}

	.console-status.passed {
		background: #dcfce7;
		color: var(--academic-green);
	}

	.console-body {
		padding: 14px;
		min-height: 120px;
	}

	.console-placeholder {
		font-size: 12px;
		color: var(--academic-muted);
		text-align: center;
		padding: 30px 10px;
	}

	.passed-banner {
		background: #e8f5e9;
		border: 1px solid var(--academic-green);
		padding: 12px;
		margin-bottom: 14px;
	}

	.banner-title {
		font-size: 13px;
		font-weight: 800;
		color: var(--academic-green);
	}

	.banner-desc {
		font-size: 12px;
		margin: 4px 0 0 0;
		color: var(--academic-text);
	}

	.test-results-list {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.test-item {
		display: flex;
		align-items: flex-start;
		gap: 10px;
		padding: 8px 10px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
	}

	.test-item.passed {
		border-left: 4px solid var(--academic-green);
	}

	.test-item.failed {
		border-left: 4px solid var(--academic-brick);
	}

	.status-sym {
		font-weight: 900;
		font-size: 13px;
	}

	.test-item.passed .status-sym { color: var(--academic-green); }
	.test-item.failed .status-sym { color: var(--academic-brick); }

	.test-info {
		display: flex;
		flex-direction: column;
		gap: 2px;
	}

	.test-name {
		font-size: 12px;
	}

	.test-msg {
		font-size: 11px;
		color: var(--academic-muted);
	}
</style>
