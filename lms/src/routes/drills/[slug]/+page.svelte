<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let { data } = $props();
	let drillData = $state(data.drillData);
	let slug = $derived(data.slug);
	let drill = $derived(drillData?.drill);
	let attempt = $state(drillData?.attempt);

	let selectedCauseId = $state(attempt?.selected_cause || '');
	let remediationPatch = $state(attempt?.remediation_patch || '');
	let logFilter = $state('');
	let isSubmitting = $state(false);

	let isResolved = $derived(attempt?.status === 'resolved');

	let filteredLogs = $derived.by(() => {
		if (!drill?.logs_stream) return [];
		if (!logFilter.trim()) return drill.logs_stream;
		const q = logFilter.toLowerCase();
		return drill.logs_stream.filter(
			(l: any) =>
				l.msg.toLowerCase().includes(q) ||
				l.svc.toLowerCase().includes(q) ||
				l.level.toLowerCase().includes(q)
		);
	});

	async function submitDiagnosis() {
		if (!selectedCauseId) {
			addToast('Pilih hipotesis akar masalah terlebih dahulu.', 'error');
			return;
		}

		isSubmitting = true;
		try {
			const res = await fetch(`/api/drills/${slug}/submit`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					selectedCauseId,
					remediationPatch,
				}),
			});

			const json = await res.json();
			if (json.success && json.resolved) {
				attempt = {
					status: 'resolved',
					selected_cause: selectedCauseId,
					remediation_patch: remediationPatch,
					post_mortem: json.postMortem,
					score: 100,
				};
				addToast(json.message || 'Insiden berhasil dimitigasi!', 'success');
			} else {
				addToast(json.message || json.error || 'Diagnosa belum tepat.', 'error');
			}
		} catch (e) {
			addToast('Gagal mengirimkan verifikasi mitigasi.', 'error');
		} finally {
			isSubmitting = false;
		}
	}
</script>

<svelte:head>
	<title>{drill?.title || 'SRE Incident Room'} | NextWork</title>
</svelte:head>

<div class="incident-page">
	<div class="nav-bar">
		<a href="/drills" class="btn-back">← Kembali ke Hub SRE Drills</a>
		<div class="brand-tag">🚨 LIVE INCIDENT ROOM</div>
	</div>

	{#if !drillData || !drill}
		<div class="error-box">
			<h3>Insiden Tidak Ditemukan</h3>
			<p>Tidak dapat memuat data skenario insiden.</p>
			<a href="/drills" class="btn-return">Kembali ke Daftar Drills</a>
		</div>
	{:else}
		<!-- Incident Status Header -->
		<div class="status-banner" class:resolved={isResolved}>
			<div class="banner-icon">{isResolved ? '✅' : '🔥'}</div>
			<div class="banner-body">
				<div class="banner-badge">
					{isResolved ? 'INCIDENT MITIGATED & RESOLVED' : 'INCIDENT ACTIVE - PRODUCTION IMPACT'}
				</div>
				<h1 class="incident-title">{drill.title}</h1>
				<p class="incident-context">{drill.system_context}</p>
			</div>
			<div class="banner-reward">
				<span class="sev-tag sev-{drill.severity.startsWith('P1') ? 'p1' : 'p2'}">{drill.severity}</span>
				<span class="xp-val">+{drill.xp_reward} XP</span>
			</div>
		</div>

		<!-- Telemetry & Metrics Stream -->
		<section class="section-card">
			<div class="section-header">
				<h2 class="section-title">📊 Live Telemetry & Time-Series Metrics</h2>
				<span class="refresh-pill">● Polling 1s</span>
			</div>
			<div class="metrics-grid">
				{#each drill.metrics_data as m}
					<div class="metric-col">
						<div class="metric-time">{m.time}</div>
						<div class="metric-stat">
							<span class="stat-label">P99 Latency:</span>
							<span class="stat-val" class:alert={m.p99 > 1000}>{m.p99}ms</span>
						</div>
						<div class="metric-stat">
							<span class="stat-label">Error Rate:</span>
							<span class="stat-val" class:alert={m.errorRate > 5}>{m.errorRate}%</span>
						</div>
						<div class="metric-stat">
							<span class="stat-label">Active Conns:</span>
							<span class="stat-val" class:alert={m.activeConns >= 95}>{m.activeConns}</span>
						</div>
						<div class="metric-bar-wrap">
							<div
								class="metric-bar"
								class:bar-red={m.errorRate > 10}
								style="width: {Math.min(100, Math.max(8, m.errorRate * 1.5))}%"
							></div>
						</div>
					</div>
				{/each}
			</div>
		</section>

		<!-- Log Stream Terminal -->
		<section class="section-card terminal-card">
			<div class="terminal-toolbar">
				<div class="term-dots">
					<span class="dot red"></span>
					<span class="dot yellow"></span>
					<span class="dot green"></span>
					<span class="term-title">k8s-pod-stdout-stream (tail -f)</span>
				</div>
				<input
					type="text"
					bind:value={logFilter}
					placeholder="Filter logs by keyword / service / level..."
					class="log-filter-input"
				/>
			</div>

			<div class="log-stream">
				{#if filteredLogs.length === 0}
					<div class="no-logs">Tidak ada log yang cocok dengan filter "{logFilter}".</div>
				{:else}
					{#each filteredLogs as log}
						<div class="log-line">
							<span class="log-ts">{log.ts}</span>
							<span class="log-level lvl-{log.level.toLowerCase()}">[{log.level}]</span>
							<span class="log-svc">&lt;{log.svc}&gt;</span>
							<span class="log-msg">{log.msg}</span>
						</div>
					{/each}
				{/if}
			</div>
		</section>

		<!-- Triage & Root Cause Form OR Post-Mortem -->
		{#if isResolved}
			<section class="section-card postmortem-card">
				<div class="postmortem-header">
					<div class="badge-sre">🎖️ Production SRE Certified</div>
					<h2 class="postmortem-title">Incident Post-Mortem Report</h2>
				</div>
				<div class="postmortem-body">
					<pre class="markdown-preview">{attempt?.post_mortem}</pre>
				</div>
				<div class="postmortem-footer">
					<a href="/drills" class="btn-more-drills">Kembali ke Daftar Skenario Lainnya →</a>
				</div>
			</section>
		{:else}
			<section class="section-card triage-card">
				<h2 class="section-title">🛠️ Root Cause Diagnosis & Remediation Plan</h2>
				<p class="section-desc">
					Tentukan hipotesis akar masalah yang paling sesuai berdasarkan korelasi telemetri dan log di atas.
				</p>

				<div class="causes-list">
					{#each drill.root_cause_options as opt}
						<label class="cause-label" class:selected={selectedCauseId === opt.id}>
							<input
								type="radio"
								name="root-cause"
								value={opt.id}
								bind:group={selectedCauseId}
							/>
							<span class="cause-text">{opt.label}</span>
						</label>
					{/each}
				</div>

				<div class="patch-box">
					<label for="patch-input" class="patch-label">
						Catatan Remediasi / Hotfix Command (Opsional):
					</label>
					<textarea
						id="patch-input"
						bind:value={remediationPatch}
						rows="3"
						placeholder="Contoh: Tambahkan conn.release() di blok finally dan naikkan idle timeout RDS proxy..."
						class="textarea"
					></textarea>
				</div>

				<div class="action-row">
					<button
						type="button"
						class="btn-submit-triage"
						disabled={isSubmitting}
						onclick={submitDiagnosis}
					>
						{#if isSubmitting}
							<span class="spinner">⏳</span> Menjalankan Verifikasi Remediasi...
						{:else}
							🚨 Terapkan Remediasi & Redakan Insiden (+{drill.xp_reward} XP) →
						{/if}
					</button>
				</div>
			</section>
		{/if}
	{/if}
</div>

<style>
	.incident-page {
		max-width: 1100px;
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
		color: #a63d40;
		background: #fff5f5;
		border: 1px solid #fed7d7;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.status-banner {
		background: #fff5f5;
		border: 1px solid #fed7d7;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		align-items: flex-start;
		gap: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.status-banner.resolved {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.banner-icon {
		font-size: 2.2rem;
		line-height: 1;
	}

	.banner-body {
		flex: 1;
	}

	.banner-badge {
		font-size: 0.72rem;
		font-weight: 800;
		letter-spacing: 0.5px;
		color: #a63d40;
		margin-bottom: 0.25rem;
	}

	.status-banner.resolved .banner-badge {
		color: #2d7a4f;
	}

	.incident-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
		font-weight: 700;
	}

	.incident-context {
		font-size: 0.88rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0;
	}

	.banner-reward {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 0.4rem;
	}

	.sev-tag {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.sev-p1 {
		background: #fff5f5;
		color: #a63d40;
		border: 1px solid #fed7d7;
	}

	.sev-p2 {
		background: #fffaf0;
		color: #b8860b;
		border: 1px solid #feebc8;
	}

	.xp-val {
		font-size: 0.82rem;
		font-weight: 700;
		color: #b8860b;
	}

	.section-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}

	.section-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.section-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.section-desc {
		font-size: 0.85rem;
		color: #718096;
		margin: 0.25rem 0 1rem;
	}

	.refresh-pill {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #f0fdf4;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
	}

	/* Telemetry Metrics */
	.metrics-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(160px, 1fr));
		gap: 0.75rem;
	}

	.metric-col {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
	}

	.metric-time {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		margin-bottom: 0.5rem;
		border-bottom: 1px solid #f1eee7;
		padding-bottom: 0.25rem;
	}

	.metric-stat {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		margin-bottom: 0.25rem;
	}

	.stat-label {
		color: #4a5568;
	}

	.stat-val {
		font-weight: 700;
		color: #2d7a4f;
	}

	.stat-val.alert {
		color: #a63d40;
	}

	.metric-bar-wrap {
		height: 4px;
		background: #e2e8f0;
		border-radius: 2px;
		margin-top: 0.4rem;
		overflow: hidden;
	}

	.metric-bar {
		height: 100%;
		background: #2d7a4f;
	}

	.metric-bar.bar-red {
		background: #a63d40;
	}

	/* Terminal Styling */
	.terminal-card {
		background: #0f172a;
		border: 1px solid #1e293b;
		padding: 0;
		overflow: hidden;
	}

	.terminal-toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.6rem 1rem;
		background: #1e293b;
		border-bottom: 1px solid #334155;
	}

	.term-dots {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
	}

	.dot.red { background: #ef4444; }
	.dot.yellow { background: #f59e0b; }
	.dot.green { background: #10b981; }

	.term-title {
		margin-left: 0.5rem;
		font-size: 0.75rem;
		color: #94a3b8;
		font-family: monospace;
	}

	.log-filter-input {
		background: #0f172a;
		border: 1px solid #334155;
		color: #f8fafc;
		font-size: 0.75rem;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		width: 260px;
	}

	.log-stream {
		padding: 1rem;
		max-height: 280px;
		overflow-y: auto;
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
		line-height: 1.5;
	}

	.log-line {
		display: flex;
		gap: 0.6rem;
		margin-bottom: 0.35rem;
		word-break: break-all;
	}

	.log-ts {
		color: #64748b;
	}

	.log-level {
		font-weight: 700;
	}

	.lvl-info { color: #38bdf8; }
	.lvl-warn { color: #facc15; }
	.lvl-error { color: #f87171; }
	.lvl-fatal { color: #dc2626; font-weight: 800; }

	.log-svc {
		color: #a855f7;
	}

	.log-msg {
		color: #e2e8f0;
	}

	.no-logs {
		color: #64748b;
		text-align: center;
		padding: 2rem;
	}

	/* Triage Options */
	.causes-list {
		display: flex;
		flex-direction: column;
		gap: 0.65rem;
		margin-bottom: 1.25rem;
	}

	.cause-label {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		cursor: pointer;
		transition: all 0.15s;
	}

	.cause-label:hover {
		background: #f0f4f8;
		border-color: #1e3a5f;
	}

	.cause-label.selected {
		background: #e9f0f8;
		border-color: #1e3a5f;
	}

	.cause-text {
		font-size: 0.88rem;
		color: #1a202c;
		font-weight: 500;
	}

	.patch-box {
		margin-bottom: 1.5rem;
	}

	.patch-label {
		display: block;
		font-size: 0.82rem;
		font-weight: 600;
		color: #4a5568;
		margin-bottom: 0.35rem;
	}

	.textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		font-family: inherit;
		font-size: 0.88rem;
		color: #1a202c;
		background: #fdfdfc;
	}

	.action-row {
		display: flex;
		justify-content: flex-end;
	}

	.btn-submit-triage {
		background: #a63d40;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-submit-triage:hover:not(:disabled) {
		background: #87282b;
	}

	.btn-submit-triage:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	/* Post-Mortem Report */
	.postmortem-card {
		background: #fdfdfc;
		border-left: 4px solid #2d7a4f;
	}

	.postmortem-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.75rem;
	}

	.badge-sre {
		font-size: 0.75rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.postmortem-title {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.markdown-preview {
		font-family: inherit;
		white-space: pre-wrap;
		font-size: 0.9rem;
		line-height: 1.6;
		color: #2d3748;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
		border-radius: 6px;
	}

	.postmortem-footer {
		margin-top: 1.5rem;
		display: flex;
		justify-content: flex-end;
	}

	.btn-more-drills {
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.6rem 1.2rem;
		border-radius: 6px;
		font-size: 0.85rem;
		font-weight: 600;
		text-decoration: none;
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
