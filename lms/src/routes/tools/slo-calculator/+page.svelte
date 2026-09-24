<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let targetSlo = $state(99.9); // 99.9%
	let monthlyRequests = $state(50); // Millions of requests
	let actualAvailability = $state(99.82); // Current actual measured uptime
	let currentBurnRate = $state(2.4); // Current burn rate multiplier

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	// 30 days = 43,200 minutes
	let totalMinutes = 30 * 24 * 60; // 43,200m

	let allowedDowntimeMinutes = $derived.by(() => {
		const unavailPct = (100 - targetSlo) / 100;
		return Number((totalMinutes * unavailPct).toFixed(1));
	});

	let allowedFailedRequests = $derived.by(() => {
		const total = monthlyRequests * 1_000_000;
		const unavailPct = (100 - targetSlo) / 100;
		return Math.round(total * unavailPct);
	});

	// Budget consumed calculation
	let errorBudgetConsumedPct = $derived.by(() => {
		const targetBad = 100 - targetSlo;
		const actualBad = Math.max(0, 100 - actualAvailability);
		const pct = (actualBad / targetBad) * 100;
		return Math.min(200, Math.round(pct));
	});

	let errorBudgetRemainingPct = $derived.by(() => {
		return Math.max(0, 100 - errorBudgetConsumedPct);
	});

	// Alert evaluation
	let alertStatus = $derived.by(() => {
		if (currentBurnRate >= 14.4) {
			return {
				level: 'P1 - CRITICAL PAGE',
				action: 'Page on-call engineer immediately via PagerDuty (2% budget consumed in 1 hour)',
				type: 'danger',
			};
		}
		if (currentBurnRate >= 6.0) {
			return {
				level: 'P2 - HIGH WARNING',
				action: 'Ticket filed to team on-call slack channel (5% budget consumed in 6 hours)',
				type: 'warning',
			};
		}
		if (currentBurnRate > 1.0) {
			return {
				level: 'P3 - ELEVATED BURN',
				action: 'Burn rate exceeds nominal 1.0x rate. Monitor during regular business hours.',
				type: 'info',
			};
		}
		return {
			level: 'NOMINAL',
			action: 'System operating within acceptable error budget boundaries.',
			type: 'safe',
		};
	});

	function copyPolicyYaml() {
		const yaml = [
			`# Google SRE Service Level Objective (SLO)`,
			`apiVersion: monitoring.coreos.com/v1`,
			`kind: PrometheusRule`,
			`metadata:`,
			`  name: slo-alerts-prod`,
			`spec:`,
			`  groups:`,
			`    - name: slo-availability`,
			`      rules:`,
			`        - alert: ErrorBudgetFastBurn`,
			`          expr: (rate(http_requests_total{status=~"5.."}[1h]) / rate(http_requests_total[1h])) > (1 - ${targetSlo / 100}) * 14.4`,
			`          labels:`,
			`            severity: critical`,
			`            tier: tier-1-oncall`,
			`          annotations:`,
			`            summary: Fast Error Budget Burn (14.4x over 1 hour)`,
		].join('\n');

		navigator.clipboard.writeText(yaml);
		toast.success('Prometheus SLO Alert Rule YAML disalin!');
	}
</script>

<svelte:head>
	<title>SRE Error Budget & Multi-Burn-Rate Calculator | NextWork</title>
</svelte:head>

<div class="slo-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">📊 SITE RELIABILITY ENGINEERING</div>
	</div>

	<header class="header">
		<div class="header-pre">GOOGLE SRE STANDARD & ALERTING STRATEGY</div>
		<h1 class="page-title">SRE Error Budget & Multi-Burn-Rate Calculator</h1>
		<p class="page-subtitle">
			Kalkulasi batas toleransi downtime berdasarkan <strong>Service Level Objective (SLO)</strong>, pantau konsumsi <strong>Error Budget</strong>, dan atur kebijakan <strong>Deployment Freeze</strong>.
		</p>
	</header>

	<!-- Main Grid: Input Parameters & SRE Budget Breakdown -->
	<div class="main-grid">
		<!-- Left: SLO Configuration -->
		<div class="config-card">
			<h3 class="card-title">⚙️ Konfigurasi Target Keandalan</h3>

			<div class="inputs-grp">
				<div class="input-row">
					<label for="slo-select">Target Availability SLO: <strong>{targetSlo}%</strong></label>
					<div class="slo-pills">
						<button type="button" class="btn-slo" class:active={targetSlo === 99.0} onclick={() => (targetSlo = 99.0)}>99.0% (Two 9s)</button>
						<button type="button" class="btn-slo" class:active={targetSlo === 99.9} onclick={() => (targetSlo = 99.9)}>99.9% (Three 9s)</button>
						<button type="button" class="btn-slo" class:active={targetSlo === 99.95} onclick={() => (targetSlo = 99.95)}>99.95%</button>
						<button type="button" class="btn-slo" class:active={targetSlo === 99.99} onclick={() => (targetSlo = 99.99)}>99.99% (Four 9s)</button>
					</div>
				</div>

				<div class="input-row">
					<label for="monthly-req">Volume Permintaan Bulanan: <strong>{monthlyRequests} Juta Requests</strong></label>
					<input id="monthly-req" type="range" min="1" max="500" bind:value={monthlyRequests} />
				</div>

				<div class="input-row">
					<label for="actual-uptime">Actual Measured Availability: <strong>{actualAvailability}%</strong></label>
					<input id="actual-uptime" type="range" min="99.0" max="100.0" step="0.01" bind:value={actualAvailability} />
				</div>

				<div class="input-row">
					<label for="burn-rate">Current Burn Rate Multiplier: <strong>{currentBurnRate}x</strong></label>
					<input id="burn-rate" type="range" min="0.5" max="20.0" step="0.1" bind:value={currentBurnRate} />
				</div>
			</div>

			<!-- Google SRE Downtime Reference Table -->
			<div class="downtime-table-box">
				<h4>⏱️ Toleransi Downtime Bulanan (30 Hari)</h4>
				<div class="downtime-val mono">
					{allowedDowntimeMinutes} Menit / Bulan
				</div>
				<span class="sub-downtime">Maksimal {allowedFailedRequests.toLocaleString()} request HTTP 5xx gagal diizinkan</span>
			</div>
		</div>

		<!-- Right: Error Budget Gauge & Deployment Policy -->
		<div class="budget-card">
			<h3 class="card-title">Error Budget Consumption & Release Policy</h3>

			<!-- Budget Progress Gauge -->
			<div class="gauge-wrap">
				<div class="gauge-head">
					<span>Sisa Error Budget</span>
					<strong class="gauge-val mono" class:depleted={errorBudgetRemainingPct === 0}>
						{errorBudgetRemainingPct}% Tersisa
					</strong>
				</div>
				<div class="gauge-track">
					<div
						class="gauge-bar"
						class:safe={errorBudgetRemainingPct > 30}
						class:warning={errorBudgetRemainingPct <= 30 && errorBudgetRemainingPct > 0}
						class:danger={errorBudgetRemainingPct === 0}
						style="width: {errorBudgetRemainingPct}%"
					></div>
				</div>
			</div>

			<!-- Deployment Freeze Recommendation Card -->
			<div class="policy-box" class:freeze={errorBudgetRemainingPct === 0} class:normal={errorBudgetRemainingPct > 0}>
				{#if errorBudgetRemainingPct === 0}
					<div class="policy-head">🚨 DEPLOYMENT FREEZE ENFORCED</div>
					<p class="policy-desc">
						Error budget untuk siklus 30 hari telah habis (Over-budget). Seluruh peluncuran fitur baru ditangguhkan. Tim engineering wajib memprioritaskan perbaikan stabilitas, bug fixing, dan ketahanan infrastruktur.
					</p>
				{:else}
					<div class="policy-head">✅ SAFE TO SHIP (NORMAL VELOCITY)</div>
					<p class="policy-desc">
						Error budget mencukupi ({errorBudgetRemainingPct}% tersisa). Tim dapat melanjutkan deployment fitur baru dan eksperimen tanpa memicu pembatasan rilis.
					</p>
				{/if}
			</div>

			<!-- Multi-Burn-Rate Alert Evaluation Box -->
			<div class="alert-box alert-{alertStatus.type}">
				<div class="alert-head">
					<span class="alert-lvl">{alertStatus.level}</span>
					<span class="alert-rate mono">{currentBurnRate}x Burn</span>
				</div>
				<p class="alert-action">{alertStatus.action}</p>
			</div>

			<button type="button" class="btn-export-yaml" onclick={copyPolicyYaml}>
				📋 Salin Prometheus Alerting Rule YAML
			</button>
		</div>
	</div>
</div>

<style>
	.slo-page {
		max-width: 1240px;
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

	.main-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.config-card, .budget-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1.25rem;
	}

	.inputs-grp {
		display: flex;
		flex-direction: column;
		gap: 1.1rem;
		margin-bottom: 1.5rem;
	}

	.input-row {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		font-size: 0.8rem;
		color: #4a5568;
	}

	.slo-pills {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
	}

	.btn-slo {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-slo.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.downtime-table-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		text-align: center;
	}

	.downtime-table-box h4 {
		margin: 0 0 0.5rem;
		font-size: 0.8rem;
		color: #718096;
	}

	.downtime-val {
		font-size: 1.5rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.sub-downtime {
		font-size: 0.72rem;
		color: #718096;
	}

	.gauge-wrap {
		margin-bottom: 1.25rem;
	}

	.gauge-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.82rem;
		margin-bottom: 0.4rem;
	}

	.gauge-val {
		font-size: 0.95rem;
		color: #2d7a4f;
	}

	.gauge-val.depleted {
		color: #a63d40;
	}

	.gauge-track {
		height: 12px;
		background: #f8f6f1;
		border-radius: 6px;
		overflow: hidden;
		border: 1px solid #ded8cc;
	}

	.gauge-bar {
		height: 100%;
		border-radius: 6px;
		transition: width 0.3s ease-out;
	}

	.gauge-bar.safe { background: #2d7a4f; }
	.gauge-bar.warning { background: #b8860b; }
	.gauge-bar.danger { background: #a63d40; }

	.policy-box {
		padding: 1rem;
		border-radius: 6px;
		margin-bottom: 1.25rem;
		border: 1px solid #ded8cc;
	}

	.policy-box.normal {
		background: #e6f4ea;
		border-color: #a3d9b5;
	}

	.policy-box.freeze {
		background: #fee2e2;
		border-color: #fca5a5;
	}

	.policy-head {
		font-size: 0.82rem;
		font-weight: 800;
		margin-bottom: 0.35rem;
	}

	.policy-box.normal .policy-head { color: #2d7a4f; }
	.policy-box.freeze .policy-head { color: #a63d40; }

	.policy-desc {
		font-size: 0.78rem;
		line-height: 1.45;
		margin: 0;
		color: #4a5568;
	}

	.alert-box {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1.25rem;
	}

	.alert-danger { background: #fff5f5; border-color: #feb2b2; }
	.alert-warning { background: #fffaf0; border-color: #fbd38d; }
	.alert-info { background: #ebf8ff; border-color: #bee3f8; }
	.alert-safe { background: #f0fff4; border-color: #9ae6b4; }

	.alert-head {
		display: flex;
		justify-content: space-between;
		font-size: 0.78rem;
		font-weight: 700;
		margin-bottom: 0.3rem;
	}

	.alert-danger .alert-head { color: #c53030; }
	.alert-warning .alert-head { color: #c05621; }
	.alert-info .alert-head { color: #2b6cb0; }
	.alert-safe .alert-head { color: #276749; }

	.alert-action {
		font-size: 0.75rem;
		margin: 0;
		line-height: 1.4;
		color: #4a5568;
	}

	.btn-export-yaml {
		width: 100%;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.55rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.mono { font-family: monospace; }
</style>
