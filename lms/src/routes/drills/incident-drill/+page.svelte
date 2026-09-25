<script lang="ts">
	import { onMount, onDestroy } from 'svelte';

	let { data } = $props<{
		data: {
			scenario: any;
			availableScenarios: any[];
		};
	}>();

	let currentScenario = $state(data.scenario);
	let availableScenarios = $state(data.availableScenarios || []);

	// Active incident state
	let metrics = $state({
		p99: currentScenario?.initialMetrics?.p99LatencyMs || 4850,
		errorRate: currentScenario?.initialMetrics?.errorRatePercent || 52.4,
		connections: currentScenario?.initialMetrics?.activeConnections || 980,
		status: 'firing'
	});

	let executedCommands = $state<string[]>([]);
	let logTerminal = $state<Array<{ timestamp: string; level: 'ERROR' | 'WARN' | 'INFO'; message: string; colo: string }>>([]);
	let triageFeedback = $state<string | null>(null);

	// Timer state
	let elapsedSeconds = $state(0);
	let timerInterval: any = null;
	let logInterval: any = null;
	let isResolved = $state(false);
	let isSubmitting = $state(false);
	let resolutionResult = $state<any>(null);

	// Post-Mortem editor
	let showPostMortemModal = $state(false);
	let customPostMortem = $state(currentScenario?.standardPostMortem || '');
	let copiedPostMortem = $state(false);

	// Log stream generation
	function addIncidentLog() {
		const now = new Date();
		const timeStr = now.toTimeString().split(' ')[0] + '.' + String(now.getMilliseconds()).padStart(3, '0');
		const colos = ['SIN', 'NRT', 'HKG', 'SYD', 'LHR', 'SFO'];
		const colo = colos[Math.floor(Math.random() * colos.length)];

		if (metrics.errorRate > 5) {
			const errorMsgs = [
				`[HTTP/504] RayID: 8fa92b${Math.floor(Math.random() * 10000)} - D1 query timeout after 5000ms`,
				`[D1_POOL] Connection pool exhausted (980/1000 active handles in use)`,
				`[P99_SPIKE] Latency threshold violated: observed ${Math.round(metrics.p99)}ms > 50ms SLA`,
				`[CIRCUIT] Storage circuit breaker half-open; requests degraded to origin fallback`
			];
			logTerminal.unshift({
				timestamp: timeStr,
				level: 'ERROR',
				message: errorMsgs[Math.floor(Math.random() * errorMsgs.length)],
				colo
			});
		} else {
			const normalMsgs = [
				`[HTTP/200] RayID: 8fa92c${Math.floor(Math.random() * 10000)} - Cache HIT / In-memory microcache served in 4ms`,
				`[D1_STATS] Composite index scan used; rows examined: 42, latency: 12ms`,
				`[HEALTH] Health check ping returned 200 OK from colo ${colo}`
			];
			logTerminal.unshift({
				timestamp: timeStr,
				level: 'INFO',
				message: normalMsgs[Math.floor(Math.random() * normalMsgs.length)],
				colo
			});
		}

		if (logTerminal.length > 50) {
			logTerminal.pop();
		}
	}

	onMount(() => {
		// Populate initial logs
		for (let i = 0; i < 5; i++) {
			addIncidentLog();
		}

		timerInterval = setInterval(() => {
			if (!isResolved) {
				elapsedSeconds++;
			}
		}, 1000);

		logInterval = setInterval(() => {
			if (!isResolved) {
				addIncidentLog();
			}
		}, 2500);
	});

	onDestroy(() => {
		if (timerInterval) clearInterval(timerInterval);
		if (logInterval) clearInterval(logInterval);
	});

	function formatTime(sec: number): string {
		const m = Math.floor(sec / 60);
		const s = sec % 60;
		return `${String(m).padStart(2, '0')}:${String(s).padStart(2, '0')}`;
	}

	let targetTimeLeft = $derived(Math.max(0, (currentScenario?.targetMttrSeconds || 600) - elapsedSeconds));

	async function executeTriage(cmd: string) {
		if (executedCommands.includes(cmd)) return;

		try {
			const res = await fetch('/api/drills/incident-drill', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'triage',
					scenarioId: currentScenario.id,
					triageCommand: cmd
				})
			});
			const json = await res.json();
			if (json.success && json.actionDef) {
				executedCommands.push(cmd);
				const delta = json.actionDef.metricDelta;
				metrics.p99 = Math.max(12, Math.round(metrics.p99 + delta.p99LatencyMs));
				metrics.errorRate = Math.max(0.1, Number((metrics.errorRate + delta.errorRatePercent).toFixed(1)));
				metrics.connections = Math.max(30, Math.round(metrics.connections * 0.4));
				triageFeedback = json.actionDef.effect;

				// Add to terminal
				const now = new Date();
				const timeStr = now.toTimeString().split(' ')[0];
				logTerminal.unshift({
					timestamp: timeStr,
					level: json.actionDef.isCorrectSequence > 0 ? 'INFO' : 'WARN',
					message: `[COMMAND EXECUTED] ${cmd} -> ${json.actionDef.effect}`,
					colo: 'CORE'
				});

				// Auto-check if resolved
				const required = currentScenario.triageActions
					.filter((a: any) => a.isCorrectSequence > 0)
					.map((a: any) => a.command);
				const allDone = required.every((c: string) => executedCommands.includes(c));
				if (allDone) {
					metrics.status = 'resolved';
					isResolved = true;
				}
			}
		} catch (e: any) {
			triageFeedback = 'Gagal mengeksekusi mitigasi: ' + e.message;
		}
	}

	async function submitResolution() {
		isSubmitting = true;
		try {
			const res = await fetch('/api/drills/incident-drill', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					action: 'resolve',
					scenarioId: currentScenario.id,
					actionsTaken: executedCommands,
					elapsedSeconds,
					customPostMortem
				})
			});
			const json = await res.json();
			if (json.success) {
				resolutionResult = json;
				isResolved = true;
				showPostMortemModal = true;
			}
		} catch (e: any) {
			alert('Kendala koneksi saat submit post-mortem: ' + e.message);
		} finally {
			isSubmitting = false;
		}
	}

	function switchScenario(scId: string) {
		window.location.href = `/drills/incident-drill?scenario=${scId}`;
	}

	function copyPostMortemMarkdown() {
		const text = customPostMortem || currentScenario.standardPostMortem;
		navigator.clipboard.writeText(text);
		copiedPostMortem = true;
		setTimeout(() => (copiedPostMortem = false), 2500);
	}
</script>

<svelte:head>
	<title>{currentScenario?.title || 'Production Incident Drill'} — SRE War Room</title>
</svelte:head>

<div class="drill-page">
	<!-- Top Bar -->
	<header class="drill-header">
		<div class="header-left">
			<a href="/drills" class="btn-back">← SRE Drills</a>
			<div class="live-pill" class:firing={metrics.status === 'firing'} class:healthy={metrics.status === 'resolved'}>
				<span class="dot"></span>
				{metrics.status === 'firing' ? 'OUTAGE IN PROGRESS' : 'SYSTEM HEALTHY / MITIGATED'}
			</div>
			<span class="incident-id">{currentScenario?.severity || 'SEV-1'}</span>
		</div>

		<div class="scenario-selector">
			<label for="sc-select">Skenario Insiden:</label>
			<select id="sc-select" value={currentScenario?.id} onchange={(e) => switchScenario((e.target as HTMLSelectElement).value)}>
				{#each availableScenarios as sc}
					<option value={sc.id}>{sc.title}</option>
				{/each}
			</select>
		</div>
	</header>

	<main class="drill-content">
		<!-- Hero Alert Banner -->
		<div class="incident-banner" class:resolved-banner={isResolved}>
			<div class="banner-main">
				<h1 class="incident-title">{currentScenario?.title}</h1>
				<p class="incident-service">Komponen Terpengaruh: <strong>{currentScenario?.service}</strong></p>
				<ul class="symptoms-list">
					{#each currentScenario?.symptoms || [] as sym}
						<li>⚠️ {sym}</li>
					{/each}
				</ul>
			</div>

			<!-- MTTR SLA Countdown Widget -->
			<div class="sla-card">
				<div class="sla-label">TARGET MTTR (SLA)</div>
				<div class="sla-countdown" class:urgent={targetTimeLeft < 120 && !isResolved}>
					{formatTime(targetTimeLeft)}
				</div>
				<div class="sla-elapsed">
					Waktu Berjalan: <strong>{formatTime(elapsedSeconds)}</strong>
				</div>
				{#if isResolved}
					<div class="sla-badge-met">✅ MTTR TARGET MET</div>
				{/if}
			</div>
		</div>

		<!-- Telemetry Dashboard -->
		<div class="metrics-grid">
			<div class="metric-card" class:bad={metrics.p99 > 200}>
				<div class="metric-head">P99 RESPONSE LATENCY</div>
				<div class="metric-val">{metrics.p99} <span class="unit">ms</span></div>
				<div class="metric-sub">SLA Threshold: &lt; 50ms</div>
			</div>

			<div class="metric-card" class:bad={metrics.errorRate > 1.0}>
				<div class="metric-head">HTTP ERROR RATE (5xx)</div>
				<div class="metric-val">{metrics.errorRate}%</div>
				<div class="metric-sub">Target Ketersediaan: 99.9%</div>
			</div>

			<div class="metric-card">
				<div class="metric-head">ACTIVE EDGE CONNS</div>
				<div class="metric-val">{metrics.connections}</div>
				<div class="metric-sub">Pool Saturation: {Math.min(100, Math.round((metrics.connections / 1000) * 100))}%</div>
			</div>

			<div class="metric-card">
				<div class="metric-head">TRIAGE STEPS COMPLETED</div>
				<div class="metric-val">
					{executedCommands.filter(c => currentScenario?.triageActions.find((a: any) => a.command === c && a.isCorrectSequence > 0)).length} / 
					{currentScenario?.triageActions.filter((a: any) => a.isCorrectSequence > 0).length}
				</div>
				<div class="metric-sub">Mitigasi Terverifikasi</div>
			</div>
		</div>

		<!-- Triage Console & Live Logs Split -->
		<div class="war-room-split">
			<!-- Left: Incident Commander Triage Actions -->
			<div class="panel triage-panel">
				<div class="panel-header">
					<h2>🛠️ Triage Actions & Remediation CLI</h2>
					<span class="panel-tag">Incident Commander Control</span>
				</div>

				<div class="panel-body">
					<p class="triage-intro">Pilih dan terapkan langkah mitigasi secara berurutan untuk memulihkan performa sistem edge:</p>

					<div class="action-buttons-list">
						{#each currentScenario?.triageActions || [] as act}
							{@const isDone = executedCommands.includes(act.command)}
							<div class="action-card" class:done={isDone} class:wrong={isDone && act.isCorrectSequence === 0}>
								<div class="act-header">
									<code class="act-cmd">$ {act.command}</code>
									{#if isDone}
										<span class="badge-done">{act.isCorrectSequence > 0 ? 'APPLIED ✅' : 'INEFFECTIVE ⚠️'}</span>
									{/if}
								</div>
								<div class="act-title">{act.label}</div>
								{#if isDone}
									<div class="act-effect">{act.effect}</div>
								{:else}
									<button class="btn-execute" onclick={() => executeTriage(act.command)} disabled={isResolved}>
										Eksekusi Mitigasi
									</button>
								{/if}
							</div>
						{/each}
					</div>

					{#if triageFeedback}
						<div class="feedback-alert">
							<strong>Telemetry Signal:</strong> {triageFeedback}
						</div>
					{/if}

					<!-- Bottom Action Finish -->
					<div class="finish-section">
						<button class="btn-finish" onclick={submitResolution} disabled={isSubmitting}>
							{isSubmitting ? 'Memproses Verifikasi SRE...' : isResolved ? '📄 Lihat & Export Post-Mortem' : 'Selesaikan & Submit Post-Mortem'}
						</button>
					</div>
				</div>
			</div>

			<!-- Right: Live Log Stream Terminal -->
			<div class="panel logs-panel">
				<div class="panel-header">
					<h2>📡 Live Edge Telemetry Log Stream</h2>
					<span class="panel-tag">Tail: 50 lines (Auto-Scroll)</span>
				</div>

				<div class="terminal-body">
					{#each logTerminal as log}
						<div class="log-line" class:log-err={log.level === 'ERROR'} class:log-warn={log.level === 'WARN'} class:log-info={log.level === 'INFO'}>
							<span class="log-time">{log.timestamp}</span>
							<span class="log-colo">[{log.colo}]</span>
							<span class="log-lvl">[{log.level}]</span>
							<span class="log-msg">{log.message}</span>
						</div>
					{/each}
				</div>

				<!-- 5 Whys Quick Reference -->
				<div class="five-whys-box">
					<div class="whys-title">🔍 SRE 5-Whys Analysis Preview</div>
					<ol class="whys-list">
						{#each currentScenario?.fiveWhys || [] as why}
							<li>{why}</li>
						{/each}
					</ol>
				</div>
			</div>
		</div>
	</main>

	<!-- Post-Mortem Modal -->
	{#if showPostMortemModal}
		<div class="modal-backdrop">
			<div class="modal-card">
				<div class="modal-header">
					<h2>📑 SRE Incident Post-Mortem Report</h2>
					<button class="btn-close" onclick={() => (showPostMortemModal = false)}>✕</button>
				</div>

				<div class="modal-body">
					{#if resolutionResult}
						<div class="result-score-bar" class:pass={resolutionResult.resolved}>
							<div class="score-num">{resolutionResult.score} / 100</div>
							<div class="score-desc">
								<strong>{resolutionResult.message}</strong>
								<span>MTTR: {Math.floor(resolutionResult.mttrSeconds / 60)} menit {resolutionResult.mttrSeconds % 60} detik (Target: {Math.floor(resolutionResult.targetMttrSeconds / 60)} menit)</span>
							</div>
						</div>
					{/if}

					<div class="pm-editor-group">
						<label for="pm-area">Dokumen Post-Mortem (Markdown Standar SRE):</label>
						<textarea id="pm-area" bind:value={customPostMortem} rows="14"></textarea>
					</div>

					<div class="modal-actions">
						<button class="btn-copy" onclick={copyPostMortemMarkdown}>
							{copiedPostMortem ? '✅ Disalin ke Clipboard!' : '📋 Copy Post-Mortem Markdown'}
						</button>
						<button class="btn-primary" onclick={() => (showPostMortemModal = false)}>
							Selesai & Simpan
						</button>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.drill-page {
		min-height: 100vh;
		background: #f8f6f1;
		color: #0f172a;
		font-family: -apple-system, BlinkMacSystemFont, 'Inter', 'Segoe UI', Roboto, sans-serif;
		padding-bottom: 60px;
	}

	.drill-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 12px 24px;
		background: #ffffff;
		border-bottom: 2px solid #0f172a;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 12px;
	}

	.btn-back {
		font-size: 13px;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
		border: 1px solid #0f172a;
		padding: 5px 12px;
		background: #f8f6f1;
	}

	.live-pill {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		font-size: 11px;
		font-weight: 800;
		letter-spacing: 0.05em;
		padding: 4px 10px;
		border: 1px solid #0f172a;
	}

	.live-pill.firing {
		background: #fee2e2;
		color: #991b1b;
	}

	.live-pill.healthy {
		background: #dcfce7;
		color: #166534;
	}

	.dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: currentColor;
	}

	.incident-id {
		font-size: 11px;
		font-weight: 800;
		padding: 4px 8px;
		background: #0f172a;
		color: #ffffff;
	}

	.scenario-selector {
		display: flex;
		align-items: center;
		gap: 8px;
		font-size: 13px;
		font-weight: 600;
	}

	.scenario-selector select {
		padding: 6px 12px;
		font-size: 13px;
		font-weight: 600;
		border: 1px solid #0f172a;
		background: #ffffff;
		outline: none;
	}

	.drill-content {
		max-width: 1320px;
		margin: 24px auto;
		padding: 0 20px;
		display: flex;
		flex-direction: column;
		gap: 20px;
	}

	/* Incident Banner */
	.incident-banner {
		background: #ffffff;
		border: 2px solid #0f172a;
		border-left: 8px solid #a63d40;
		padding: 20px 24px;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 24px;
	}

	.incident-banner.resolved-banner {
		border-left-color: #2d7a4f;
	}

	.incident-title {
		margin: 0 0 6px;
		font-size: 22px;
		font-weight: 800;
		letter-spacing: -0.02em;
	}

	.incident-service {
		margin: 0 0 10px;
		font-size: 14px;
		color: #475569;
	}

	.symptoms-list {
		margin: 0;
		padding-left: 20px;
		font-size: 13px;
		color: #a63d40;
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	/* SLA Card */
	.sla-card {
		background: #f8f6f1;
		border: 1px solid #0f172a;
		padding: 16px 20px;
		text-align: center;
		min-width: 220px;
	}

	.sla-label {
		font-size: 11px;
		font-weight: 800;
		letter-spacing: 0.08em;
		color: #64748b;
		margin-bottom: 4px;
	}

	.sla-countdown {
		font-size: 32px;
		font-weight: 900;
		font-family: monospace;
		color: #0f172a;
	}

	.sla-countdown.urgent {
		color: #a63d40;
		animation: pulse 1s infinite;
	}

	.sla-elapsed {
		font-size: 12px;
		margin-top: 4px;
		color: #475569;
	}

	.sla-badge-met {
		margin-top: 8px;
		font-size: 11px;
		font-weight: 800;
		background: #2d7a4f;
		color: #ffffff;
		padding: 4px;
	}

	/* Metrics Grid */
	.metrics-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 16px;
	}

	.metric-card {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 16px 20px;
	}

	.metric-card.bad {
		border-top: 4px solid #a63d40;
		background: #fffafa;
	}

	.metric-head {
		font-size: 11px;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.05em;
		margin-bottom: 6px;
	}

	.metric-val {
		font-size: 28px;
		font-weight: 900;
		font-family: monospace;
		color: #0f172a;
	}

	.metric-val .unit {
		font-size: 16px;
		font-weight: 600;
		color: #64748b;
	}

	.metric-sub {
		font-size: 12px;
		color: #475569;
		margin-top: 4px;
	}

	/* Split Panels */
	.war-room-split {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 20px;
	}

	.panel {
		background: #ffffff;
		border: 1px solid #0f172a;
		display: flex;
		flex-direction: column;
	}

	.panel-header {
		background: #ded8cc;
		border-bottom: 1px solid #0f172a;
		padding: 12px 18px;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.panel-header h2 {
		margin: 0;
		font-size: 15px;
		font-weight: 800;
	}

	.panel-tag {
		font-size: 11px;
		font-weight: 700;
		background: #0f172a;
		color: #ffffff;
		padding: 2px 8px;
	}

	.panel-body {
		padding: 18px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.triage-intro {
		margin: 0;
		font-size: 13px;
		color: #475569;
		line-height: 1.5;
	}

	.action-buttons-list {
		display: flex;
		flex-direction: column;
		gap: 12px;
	}

	.action-card {
		border: 1px solid #0f172a;
		padding: 12px 14px;
		background: #f8f6f1;
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.action-card.done {
		background: #f0fdf4;
		border-color: #2d7a4f;
	}

	.action-card.wrong {
		background: #fff1f2;
		border-color: #a63d40;
	}

	.act-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.act-cmd {
		font-size: 12px;
		font-family: monospace;
		font-weight: 700;
		background: #ffffff;
		padding: 3px 6px;
		border: 1px solid #cbd5e1;
	}

	.badge-done {
		font-size: 11px;
		font-weight: 800;
		color: #2d7a4f;
	}

	.act-title {
		font-size: 13px;
		font-weight: 700;
		color: #0f172a;
	}

	.act-effect {
		font-size: 12px;
		color: #334155;
		background: #ffffff;
		padding: 6px 10px;
		border-left: 3px solid #0f172a;
	}

	.btn-execute {
		align-self: flex-start;
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 6px 14px;
		font-size: 12px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-execute:hover {
		background: #0f172a;
	}

	.btn-execute:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	.feedback-alert {
		background: #eff6ff;
		border: 1px solid #93c5fd;
		padding: 10px 14px;
		font-size: 13px;
		color: #1e3a5f;
	}

	.finish-section {
		margin-top: 8px;
		border-top: 1px solid #cbd5e1;
		padding-top: 16px;
	}

	.btn-finish {
		width: 100%;
		background: #0f172a;
		color: #ffffff;
		border: none;
		padding: 12px;
		font-size: 14px;
		font-weight: 800;
		cursor: pointer;
	}

	.btn-finish:hover {
		background: #1e3a5f;
	}

	/* Terminal Logs */
	.terminal-body {
		background: #0f172a;
		color: #f8fafc;
		font-family: 'SFMono-Regular', Consolas, 'Liberation Mono', Menlo, monospace;
		font-size: 11px;
		padding: 14px;
		height: 380px;
		overflow-y: auto;
		display: flex;
		flex-direction: column-reverse;
		gap: 6px;
	}

	.log-line {
		line-height: 1.4;
		word-break: break-all;
	}

	.log-time {
		color: #94a3b8;
		margin-right: 6px;
	}

	.log-colo {
		color: #38bdf8;
		font-weight: 700;
		margin-right: 6px;
	}

	.log-lvl {
		font-weight: 800;
		margin-right: 6px;
	}

	.log-err .log-lvl { color: #f87171; }
	.log-err .log-msg { color: #fca5a5; }

	.log-warn .log-lvl { color: #fbbf24; }
	.log-warn .log-msg { color: #fde68a; }

	.log-info .log-lvl { color: #4ade80; }
	.log-info .log-msg { color: #cbd5e1; }

	/* 5 Whys Box */
	.five-whys-box {
		padding: 14px 18px;
		background: #f8f6f1;
		border-top: 1px solid #0f172a;
	}

	.whys-title {
		font-size: 12px;
		font-weight: 800;
		margin-bottom: 8px;
		color: #1e3a5f;
	}

	.whys-list {
		margin: 0;
		padding-left: 20px;
		font-size: 12px;
		color: #334155;
		display: flex;
		flex-direction: column;
		gap: 4px;
	}

	/* Modal */
	.modal-backdrop {
		position: fixed;
		inset: 0;
		background: rgba(15, 23, 42, 0.6);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
		padding: 20px;
	}

	.modal-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		max-width: 760px;
		width: 100%;
		max-height: 90vh;
		display: flex;
		flex-direction: column;
	}

	.modal-header {
		background: #ded8cc;
		border-bottom: 2px solid #0f172a;
		padding: 14px 20px;
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.modal-header h2 {
		margin: 0;
		font-size: 16px;
		font-weight: 800;
	}

	.btn-close {
		background: none;
		border: none;
		font-size: 18px;
		font-weight: 800;
		cursor: pointer;
	}

	.modal-body {
		padding: 20px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.result-score-bar {
		display: flex;
		align-items: center;
		gap: 16px;
		padding: 14px 18px;
		border: 1px solid #0f172a;
		background: #f8f6f1;
	}

	.result-score-bar.pass {
		background: #f0fdf4;
		border-color: #2d7a4f;
	}

	.score-num {
		font-size: 32px;
		font-weight: 900;
		font-family: monospace;
		color: #2d7a4f;
	}

	.score-desc {
		display: flex;
		flex-direction: column;
		gap: 4px;
		font-size: 13px;
	}

	.pm-editor-group {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.pm-editor-group label {
		font-size: 13px;
		font-weight: 700;
	}

	.pm-editor-group textarea {
		width: 100%;
		border: 1px solid #0f172a;
		padding: 12px;
		font-family: 'SFMono-Regular', Consolas, monospace;
		font-size: 12px;
		background: #f8fafc;
		resize: vertical;
		outline: none;
	}

	.modal-actions {
		display: flex;
		justify-content: flex-end;
		gap: 12px;
	}

	.btn-copy {
		background: #ffffff;
		border: 1px solid #0f172a;
		padding: 10px 18px;
		font-size: 13px;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-primary {
		background: #0f172a;
		color: #ffffff;
		border: none;
		padding: 10px 18px;
		font-size: 13px;
		font-weight: 700;
		cursor: pointer;
	}

	@media (max-width: 900px) {
		.war-room-split {
			grid-template-columns: 1fr;
		}
		.metrics-grid {
			grid-template-columns: 1fr 1fr;
		}
		.incident-banner {
			flex-direction: column;
			align-items: flex-start;
		}
	}
</style>
