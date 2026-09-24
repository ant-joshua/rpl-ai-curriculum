<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	// Cron State
	let cronExpression = $state('0 9 * * 1-5');
	let cronHumanDesc = $state('Setiap hari Senin sampai Jumat pukul 09:00 WIB');
	let nextRuns = $state<Date[]>([]);

	// Presets
	const PRESETS = [
		{ label: 'Setiap 5 Menit', cron: '*/5 * * * *', desc: 'Setiap kelipatan 5 menit' },
		{ label: 'Tengah Malam (Daily 00:00)', cron: '0 0 * * *', desc: 'Setiap hari pukul 00:00' },
		{ label: 'Hari Kerja 09:00 Pagi', cron: '0 9 * * 1-5', desc: 'Setiap hari Senin-Jumat pukul 09:00' },
		{ label: 'Awal Bulan 00:00', cron: '0 0 1 * *', desc: 'Tanggal 1 setiap bulan pukul 00:00' },
		{ label: 'Dua Kali Sehari (08:00 & 20:00)', cron: '0 8,20 * * *', desc: 'Setiap pukul 08:00 dan 20:00' },
	];

	// Exponential Backoff State
	let baseDelayMs = $state(500);
	let multiplier = $state(2);
	let maxRetries = $state(5);
	let maxCapMs = $state(16000);
	let jitterMode = $state<'full' | 'equal' | 'none'>('full');

	interface RetryStep {
		attempt: number;
		theoreticalDelay: number;
		actualDelay: number;
	}

	let retrySchedule = $state<RetryStep[]>([]);

	function parseField(field: string, min: number, max: number): number[] {
		if (field === '*') {
			return Array.from({ length: max - min + 1 }, (_, i) => min + i);
		}
		if (field.startsWith('*/')) {
			const step = parseInt(field.slice(2), 10);
			if (isNaN(step) || step <= 0) return [];
			const res: number[] = [];
			for (let i = min; i <= max; i += step) res.push(i);
			return res;
		}
		if (field.includes('-')) {
			const [start, end] = field.split('-').map((v) => parseInt(v, 10));
			if (isNaN(start) || isNaN(end)) return [];
			const res: number[] = [];
			for (let i = start; i <= end; i++) res.push(i);
			return res;
		}
		if (field.includes(',')) {
			return field
				.split(',')
				.map((v) => parseInt(v, 10))
				.filter((v) => !isNaN(v) && v >= min && v <= max);
		}
		const single = parseInt(field, 10);
		return isNaN(single) ? [] : [single];
	}

	function calculateNextRuns(cron: string) {
		const parts = cron.trim().split(/\s+/);
		if (parts.length < 5) {
			nextRuns = [];
			return;
		}

		const [minStr, hourStr, domStr, monStr, dowStr] = parts;
		const minutes = parseField(minStr, 0, 59);
		const hours = parseField(hourStr, 0, 23);
		const daysOfWeek = parseField(dowStr, 0, 6);

		if (minutes.length === 0 || hours.length === 0) {
			nextRuns = [];
			return;
		}

		const runs: Date[] = [];
		const now = new Date();
		let cursor = new Date(now.getTime() + 60000);
		cursor.setSeconds(0, 0);

		// Project next 10 occurrences
		for (let step = 0; step < 10000 && runs.length < 10; step++) {
			const m = cursor.getMinutes();
			const h = cursor.getHours();
			const dow = cursor.getDay();

			if (minutes.includes(m) && hours.includes(h) && (dowStr === '*' || daysOfWeek.includes(dow))) {
				runs.push(new Date(cursor));
			}
			cursor = new Date(cursor.getTime() + 60000);
		}

		nextRuns = runs;
	}

	function computeBackoff() {
		const steps: RetryStep[] = [];
		for (let i = 1; i <= maxRetries; i++) {
			const theoretical = Math.min(maxCapMs, baseDelayMs * Math.pow(multiplier, i - 1));
			let actual = theoretical;
			if (jitterMode === 'full') {
				actual = Math.round(Math.random() * theoretical);
			} else if (jitterMode === 'equal') {
				const half = theoretical / 2;
				actual = Math.round(half + Math.random() * half);
			}
			steps.push({
				attempt: i,
				theoreticalDelay: Math.round(theoretical),
				actualDelay: actual,
			});
		}
		retrySchedule = steps;
	}

	function loadPreset(p: typeof PRESETS[0]) {
		cronExpression = p.cron;
		cronHumanDesc = p.desc;
		calculateNextRuns(p.cron);
		addToast(`Preset ${p.label} dimuat.`, 'info');
	}

	let retrySnippet = $derived.by(() => {
		return `async function fetchWithJitterRetry<T>(
  fn: () => Promise<T>,
  maxRetries = ${maxRetries},
  baseDelay = ${baseDelayMs}
): Promise<T> {
  for (let attempt = 1; attempt <= maxRetries; attempt++) {
    try {
      return await fn();
    } catch (err) {
      if (attempt === maxRetries) throw err;
      const theoretical = Math.min(${maxCapMs}, baseDelay * Math.pow(${multiplier}, attempt - 1));
      const jitter = ${jitterMode === 'full' ? 'Math.random() * theoretical' : jitterMode === 'equal' ? 'theoretical / 2 + Math.random() * (theoretical / 2)' : 'theoretical'};
      await new Promise(r => setTimeout(r, Math.round(jitter)));
    }
  }
  throw new Error("Exhausted retries");
}`;
	});

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}

	$effect(() => {
		calculateNextRuns(cronExpression);
	});

	$effect(() => {
		computeBackoff();
	});
</script>

<svelte:head>
	<title>Cron Expression & Distributed Backoff Simulator | NextWork Tools</title>
</svelte:head>

<div class="cron-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⏱️ SCHEDULER & EVENT SIMULATOR</div>
	</div>

	<header class="header">
		<div class="header-pre">RELIABILITY ENGINEERING TOOLKIT</div>
		<h1 class="page-title">Cron & Distributed Backoff Simulator</h1>
		<p class="page-subtitle">
			Visualisasikan jadwal eksekusi cron dalam multi-timezone (WIB, UTC, PST) serta simulasikan kurva retry Full Jitter untuk mencegah Thundering Herd di sistem terdistribusi.
		</p>
	</header>

	<!-- SECTION 1: CRON VISUALIZER -->
	<section class="card">
		<h2 class="card-title">📅 1. Cron Expression Parser & Next 10 Executions</h2>

		<!-- Presets -->
		<div class="presets-row">
			<span class="preset-label">Preset:</span>
			{#each PRESETS as p}
				<button type="button" class="btn-preset" onclick={() => loadPreset(p)}>
					{p.label}
				</button>
			{/each}
		</div>

		<!-- Input -->
		<div class="cron-input-row">
			<div class="input-wrap">
				<label for="cron-input" class="field-label">Cron Expression (Minute Hour Dom Month Dow):</label>
				<input
					id="cron-input"
					type="text"
					bind:value={cronExpression}
					class="cron-input mono"
					placeholder="0 9 * * 1-5"
				/>
			</div>
		</div>

		<!-- Timeline table -->
		{#if nextRuns.length > 0}
			<div class="table-wrap">
				<table class="runs-table">
					<thead>
						<tr>
							<th>#</th>
							<th>Waktu Indonesia Barat (WIB / UTC+7)</th>
							<th>Universal Time (UTC)</th>
							<th>US Pacific Time (PST/PDT)</th>
						</tr>
					</thead>
					<tbody>
						{#each nextRuns as run, idx}
							<tr>
								<td class="idx-col">{idx + 1}</td>
								<td class="mono bold">
									{run.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta', dateStyle: 'medium', timeStyle: 'medium' })}
								</td>
								<td class="mono text-muted">
									{run.toLocaleString('en-US', { timeZone: 'UTC', dateStyle: 'medium', timeStyle: 'medium' })}
								</td>
								<td class="mono text-muted">
									{run.toLocaleString('en-US', { timeZone: 'America/Los_Angeles', dateStyle: 'medium', timeStyle: 'medium' })}
								</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		{:else}
			<div class="empty-hint">Masukkan cron syntax 5 bagian valid untuk melihat 10 jadwal mendatang.</div>
		{/if}
	</section>

	<!-- SECTION 2: JITTERED EXPONENTIAL BACKOFF SIMULATOR -->
	<section class="card">
		<div class="card-header-flex">
			<div>
				<h2 class="card-title">📈 2. Distributed Jittered Exponential Backoff Simulator</h2>
				<p class="card-desc">
					Simulasikan sebaran jeda retry request antar antrean worker untuk menghindari lonjakan beban serentak (Thundering Herd Problem).
				</p>
			</div>
			<button
				type="button"
				class="btn-copy"
				onclick={() => copyText(retrySnippet, 'TypeScript Helper')}
			>
				📋 Salin Kode TypeScript
			</button>
		</div>

		<!-- Controls Grid -->
		<div class="controls-grid">
			<div class="ctrl-group">
				<label class="ctrl-label">Initial Delay: {baseDelayMs} ms</label>
				<input type="range" min="100" max="2000" step="100" bind:value={baseDelayMs} class="slider" />
			</div>

			<div class="ctrl-group">
				<label class="ctrl-label">Multiplier: {multiplier}x</label>
				<input type="range" min="1.5" max="3" step="0.5" bind:value={multiplier} class="slider" />
			</div>

			<div class="ctrl-group">
				<label class="ctrl-label">Max Retries: {maxRetries} kali</label>
				<input type="range" min="3" max="8" bind:value={maxRetries} class="slider" />
			</div>

			<div class="ctrl-group">
				<label class="ctrl-label">Jitter Strategy:</label>
				<select bind:value={jitterMode} class="select-box">
					<option value="full">AWS Full Jitter (Rekomendasi Terbaik)</option>
					<option value="equal">Equal Jitter (Setengah Tetap + Setengah Acak)</option>
					<option value="none">No Jitter (Deterministik - Rawan Thundering Herd)</option>
				</select>
			</div>
		</div>

		<!-- Resimulate Button -->
		<div class="resim-bar">
			<button type="button" class="btn-resim" onclick={computeBackoff}>
				🎲 Re-Simulasikan Jeda Jitter
			</button>
		</div>

		<!-- Visual Bars -->
		<div class="bars-container">
			{#each retrySchedule as s}
				<div class="bar-row">
					<div class="bar-meta">
						<span class="bar-attempt">Retry #{s.attempt}</span>
						<span class="bar-delay mono">{s.actualDelay} ms</span>
						<span class="bar-theor text-muted">(Cap: {s.theoreticalDelay}ms)</span>
					</div>
					<div class="bar-track">
						<div
							class="bar-fill"
							style="width: {Math.min(100, Math.max(5, (s.actualDelay / maxCapMs) * 100))}%"
						></div>
					</div>
				</div>
			{/each}
		</div>
	</section>
</div>

<style>
	.cron-page {
		max-width: 1050px;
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
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 1.75rem;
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

	/* Card */
	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 2rem;
	}

	.card-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.card-desc {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0 0 1rem;
	}

	.card-header-flex {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.presets-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
		margin-bottom: 1.25rem;
	}

	.preset-label {
		font-size: 0.78rem;
		font-weight: 700;
		color: #718096;
	}

	.btn-preset {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.65rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.cron-input-row {
		margin-bottom: 1.5rem;
	}

	.field-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.4rem;
	}

	.cron-input {
		width: 100%;
		box-sizing: border-box;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		font-size: 1.1rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.table-wrap {
		overflow-x: auto;
	}

	.runs-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.85rem;
	}

	.runs-table th {
		text-align: left;
		padding: 0.75rem 1rem;
		background: #faf9f6;
		border-bottom: 2px solid #ded8cc;
		color: #718096;
		font-size: 0.75rem;
		font-weight: 700;
		text-transform: uppercase;
	}

	.runs-table td {
		padding: 0.75rem 1rem;
		border-bottom: 1px solid #f1eee7;
		color: #2d3748;
	}

	.idx-col {
		width: 30px;
		color: #a0aec0;
		font-weight: 700;
	}

	.mono { font-family: 'Fira Code', monospace; }
	.bold { font-weight: 700; }
	.text-muted { color: #718096; }

	.empty-hint {
		padding: 2rem;
		text-align: center;
		color: #718096;
		background: #faf9f6;
		border-radius: 6px;
	}

	/* Controls */
	.controls-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 1.25rem;
		margin-bottom: 1.25rem;
	}

	.ctrl-group {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.ctrl-label {
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.slider {
		width: 100%;
		cursor: pointer;
	}

	.select-box {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.65rem;
		font-size: 0.82rem;
		color: #1a202c;
	}

	.resim-bar {
		display: flex;
		justify-content: flex-end;
		margin-bottom: 1.5rem;
	}

	.btn-resim {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.5rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-copy {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 4px;
		padding: 0.5rem 1rem;
		font-size: 0.8rem;
		font-weight: 700;
		cursor: pointer;
	}

	/* Bars */
	.bars-container {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.bar-row {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.bar-meta {
		display: flex;
		align-items: baseline;
		gap: 0.5rem;
		font-size: 0.82rem;
	}

	.bar-attempt {
		font-weight: 700;
		color: #1e3a5f;
		min-width: 70px;
	}

	.bar-delay {
		font-weight: 800;
		color: #2d7a4f;
	}

	.bar-theor {
		font-size: 0.72rem;
	}

	.bar-track {
		height: 14px;
		background: #edf2f7;
		border-radius: 4px;
		overflow: hidden;
	}

	.bar-fill {
		height: 100%;
		background: #1e3a5f;
		border-radius: 4px;
		transition: width 0.3s ease;
	}
</style>
