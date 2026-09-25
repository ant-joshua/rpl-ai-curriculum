<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface FeatureFlag {
		id: string;
		key: string;
		name: string;
		description: string;
		state: 'ACTIVE' | 'CANARY' | 'DISABLED';
		percentage: number; // 0 to 100
		targetCohort: 'ALL' | 'BETA_TESTERS' | 'INTERNAL_STAFF';
		killSwitchTripped: boolean;
		errorRate: number; // simulated current error rate in %
	}

	const INITIAL_FLAGS: FeatureFlag[] = [
		{
			id: 'ff-1',
			key: 'v2-one-click-checkout',
			name: 'V2 One-Click Checkout & Apple Pay',
			description: 'Redesigned payment drawer bypassing shopping cart page',
			state: 'CANARY',
			percentage: 20,
			targetCohort: 'ALL',
			killSwitchTripped: false,
			errorRate: 0.2
		},
		{
			id: 'ff-2',
			key: 'ai-smart-recs-v3',
			name: 'Vector Search Recommendations V3',
			description: 'HNSW vector embedding similarity in recommendation feed',
			state: 'CANARY',
			percentage: 50,
			targetCohort: 'BETA_TESTERS',
			killSwitchTripped: false,
			errorRate: 0.8
		},
		{
			id: 'ff-3',
			key: 'kafka-order-stream-pipeline',
			name: 'Kafka Direct Event Ingestion',
			description: 'Direct ingestion replacing legacy RabbitMQ queue',
			state: 'ACTIVE',
			percentage: 100,
			targetCohort: 'ALL',
			killSwitchTripped: false,
			errorRate: 0.05
		}
	];

	let flags = $state<FeatureFlag[]>(JSON.parse(JSON.stringify(INITIAL_FLAGS)));
	let selectedFlagId = $state<string>(flags[0].id);

	let activeFlag = $derived(flags.find(f => f.id === selectedFlagId) || flags[0]);

	// Hashing & Cohort Evaluation Engine
	function evaluateUser(userId: string, flag: FeatureFlag): boolean {
		if (flag.killSwitchTripped || flag.state === 'DISABLED') return false;
		if (flag.state === 'ACTIVE' || flag.percentage === 100) return true;

		// Simple deterministic hash
		let hash = 0;
		const str = `${userId}:${flag.key}`;
		for (let i = 0; i < str.length; i++) {
			hash = (hash << 5) - hash + str.charCodeAt(i);
			hash |= 0;
		}
		const bucket = Math.abs(hash) % 100;
		return bucket < flag.percentage;
	}

	// Simulated Cohort evaluation for 100 sample users
	let sampleEvaluation = $derived.by(() => {
		const sampleUsers = Array.from({ length: 100 }, (_, i) => `user_${(1000 + i)}`);
		let variantA = 0; // Legacy
		let variantB = 0; // Canary (New)

		for (const u of sampleUsers) {
			if (evaluateUser(u, activeFlag)) {
				variantB++;
			} else {
				variantA++;
			}
		}

		return { total: 100, variantA, variantB };
	});

	// Trigger emergency kill-switch
	function toggleKillSwitch(flag: FeatureFlag) {
		flag.killSwitchTripped = !flag.killSwitchTripped;
		if (flag.killSwitchTripped) {
			flag.state = 'DISABLED';
			addToast(`🚨 EMERGENCY KILL-SWITCH ACTIVATED: '${flag.key}' rolled back to 0% in 0ms!`, 'error');
		} else {
			flag.state = 'CANARY';
			addToast(`Kill-switch disarmed for '${flag.key}'. Restored to ${flag.percentage}% canary traffic.`, 'info');
		}
	}

	// Simulate error spike
	function simulateErrorSpike(flag: FeatureFlag) {
		flag.errorRate = 4.8; // Breach 2.0% threshold
		flag.killSwitchTripped = true;
		flag.state = 'DISABLED';
		addToast(`🚨 HEALTH SENTRY: Error rate spiked to 4.8% (>2.0% SLA). Auto-tripped kill-switch for '${flag.key}'!`, 'error');
	}

	function resetErrorRate(flag: FeatureFlag) {
		flag.errorRate = 0.2;
		flag.killSwitchTripped = false;
		flag.state = 'CANARY';
		addToast(`Health metrics normal. Sentry armed for '${flag.key}'.`, 'success');
	}

	// Export LaunchDarkly / Unleash format JSON config
	let sdkJsonExport = $derived.by(() => {
		const exportPayload = {
			version: '2.0.0',
			updatedAt: new Date().toISOString(),
			flags: flags.map(f => ({
				key: f.key,
				enabled: !f.killSwitchTripped && f.state !== 'DISABLED',
				rolloutPercentage: f.killSwitchTripped ? 0 : f.percentage,
				strategy: f.percentage === 100 ? 'default' : 'gradualRolloutUserId',
				targeting: {
					cohort: f.targetCohort
				}
			}))
		};
		return JSON.stringify(exportPayload, null, 2);
	});

	function copyJson() {
		navigator.clipboard.writeText(sdkJsonExport);
		addToast('LaunchDarkly / Unleash SDK JSON config disalin!', 'success');
	}
</script>

<svelte:head>
	<title>Canary Rollout & Dynamic Feature Flag Studio | NextWork Engineering</title>
</svelte:head>

<div class="tool-page">
	<header class="tool-header">
		<div class="header-breadcrumb">
			<a href="/tracks" class="crumb-link">Career Tracks</a>
			<span class="crumb-sep">/</span>
			<a href="/tools/pipeline-builder" class="crumb-link">Release Engineering</a>
			<span class="crumb-sep">/</span>
			<span class="crumb-current">Canary Rollout & Feature Flag Studio</span>
		</div>

		<div class="header-main">
			<div>
				<div class="badge-row">
					<span class="staff-badge mono">STAFF RELEASE ARCHITECT</span>
					<span class="version-tag mono">ZERO-DOWNTIME CANARY / KILL-SWITCH</span>
				</div>
				<h1 class="tool-title">Canary Rollout & Dynamic Feature Flag Studio</h1>
				<p class="tool-subtitle">
					Kontrol rilis fitur bertahap (1% → 10% → 100%) dengan consistent hashing user bucket, pantau error rate real-time, dan aktifkan automated emergency kill-switch rollback dalam 0ms.
				</p>
			</div>

			<div class="header-actions">
				<button class="btn-action btn-copy" onclick={copyJson}>
					📋 Salin SDK Config (JSON)
				</button>
			</div>
		</div>
	</header>

	<div class="workspace-grid">
		<!-- Left: Flags List & Configuration -->
		<section class="flags-manager">
			<div class="section-head">
				<h3 class="section-title mono">ACTIVE FEATURE FLAGS ({flags.length})</h3>
			</div>

			<div class="flags-list">
				{#each flags as flag (flag.id)}
					<button
						type="button"
						class="flag-card text-left"
						class:active={activeFlag.id === flag.id}
						class:tripped={flag.killSwitchTripped}
						onclick={() => (selectedFlagId = flag.id)}
					>
						<div class="flag-top">
							<span class="flag-key mono">{flag.key}</span>
							<span class="status-pill mono" class:pill-active={flag.state === 'ACTIVE'} class:pill-canary={flag.state === 'CANARY'} class:pill-tripped={flag.killSwitchTripped}>
								{flag.killSwitchTripped ? '🚨 KILLED' : flag.state}
							</span>
						</div>
						<h4 class="flag-name">{flag.name}</h4>
						<div class="flag-meta-row">
							<span class="pct-badge mono">{flag.killSwitchTripped ? '0' : flag.percentage}% Traffic</span>
							<span class="err-badge mono" class:text-red={flag.errorRate > 2.0}>Error: {flag.errorRate}%</span>
						</div>
					</button>
				{/each}
			</div>

			<!-- Active Flag Detail Editor -->
			{#if activeFlag}
				<div class="active-editor-card">
					<div class="editor-head">
						<h3 class="editor-title mono">CONFIGURING: {activeFlag.key}</h3>
						<button
							type="button"
							class="btn-kill mono"
							class:tripped={activeFlag.killSwitchTripped}
							onclick={() => toggleKillSwitch(activeFlag)}
						>
							{activeFlag.killSwitchTripped ? 'DISARM KILL-SWITCH' : '🚨 EMERGENCY KILL-SWITCH (0ms)'}
						</button>
					</div>

					<div class="editor-body">
						<div class="form-group">
							<label for="slider-traffic" class="form-label mono">
								CANARY TRAFFIC SPLIT: <strong>{activeFlag.killSwitchTripped ? '0 (OVERRIDDEN BY KILL-SWITCH)' : `${activeFlag.percentage}%`}</strong>
							</label>
							<input
								id="slider-traffic"
								type="range"
								min="0"
								max="100"
								step="5"
								bind:value={activeFlag.percentage}
								disabled={activeFlag.killSwitchTripped}
							/>
							<div class="split-presets mono">
								<button type="button" class="btn-pct" onclick={() => (activeFlag.percentage = 1)}>1% (Dark Launch)</button>
								<button type="button" class="btn-pct" onclick={() => (activeFlag.percentage = 10)}>10% (Canary Alpha)</button>
								<button type="button" class="btn-pct" onclick={() => (activeFlag.percentage = 50)}>50% (A/B Test)</button>
								<button type="button" class="btn-pct" onclick={() => (activeFlag.percentage = 100)}>100% (Full Rollout)</button>
							</div>
						</div>

						<div class="form-group">
							<label for="cohort-select" class="form-label mono">TARGET COHORT:</label>
							<select id="cohort-select" class="form-select mono" bind:value={activeFlag.targetCohort}>
								<option value="ALL">ALL USERS (Deterministic Hash)</option>
								<option value="BETA_TESTERS">BETA TESTERS ONLY</option>
								<option value="INTERNAL_STAFF">INTERNAL STAFF EMAIL DOMAIN</option>
							</select>
						</div>

						<!-- Sentry Health Watchdog Controls -->
						<div class="sentry-box">
							<div class="sentry-head">
								<strong class="sentry-title mono">AUTOMATED HEALTH SENTRY WATCHDOG</strong>
								<span class="sentry-status mono" class:text-green={activeFlag.errorRate <= 2.0} class:text-red={activeFlag.errorRate > 2.0}>
									{activeFlag.errorRate <= 2.0 ? 'HEALTHY (<2.0% SLA)' : 'CRITICAL BREACH (>2.0%)'}
								</span>
							</div>
							<p class="sentry-desc">
								Jika metrik error 5xx melebihi ambang batas 2.0%, Sentry secara otomatis memicu circuit breaker dan membatalkan canary rollout kembali ke 0%.
							</p>
							<div class="sentry-actions">
								<button type="button" class="btn-simulate-spike mono" onclick={() => simulateErrorSpike(activeFlag)}>
									⚠️ Simulasikan Lonjakan Error (4.8%)
								</button>
								<button type="button" class="btn-reset-sentry mono" onclick={() => resetErrorRate(activeFlag)}>
									✓ Pulihkan Metrik Normal (0.2%)
								</button>
							</div>
						</div>
					</div>
				</div>
			{/if}
		</section>

		<!-- Right: Live Hash Traffic Distribution & JSON SDK Payload -->
		<aside class="right-pane">
			<!-- Traffic Distribution Card -->
			<div class="distribution-card">
				<h4 class="card-head mono">DETERMINISTIC CONSISTENT HASH SPLIT (100 SAMPLE USERS)</h4>
				<div class="split-stats-row">
					<div class="split-col">
						<span class="col-lbl mono">VARIANT A (LEGACY CODE)</span>
						<strong class="col-val mono">{sampleEvaluation.variantA}%</strong>
					</div>
					<div class="split-col text-right">
						<span class="col-lbl mono">VARIANT B (CANARY V2)</span>
						<strong class="col-val mono text-green">{sampleEvaluation.variantB}%</strong>
					</div>
				</div>

				<!-- Visual Traffic Bar -->
				<div class="traffic-bar-wrapper">
					<div class="bar-part bar-a" style="width: {sampleEvaluation.variantA}%"></div>
					<div class="bar-part bar-b" style="width: {sampleEvaluation.variantB}%"></div>
				</div>

				<p class="hash-note">
					Setiap user selalu mendarat pada varian yang sama secara konsisten via formula <code>hash(userId + flagKey) % 100</code> tanpa perlu session database lookup.
				</p>
			</div>

			<!-- SDK Config JSON Output -->
			<div class="sdk-card">
				<div class="sdk-head">
					<span class="sdk-badge mono">CLIENT SDK MANIFEST (LAUNCHDARKLY / UNLEASH)</span>
				</div>
				<pre class="sdk-code mono"><code>{sdkJsonExport}</code></pre>
			</div>
		</aside>
	</div>
</div>

<style>
	.tool-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		background: #f8f6f1;
		min-height: 100vh;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.tool-header {
		margin-bottom: 1.5rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
	}

	.header-breadcrumb {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8rem;
		margin-bottom: 1rem;
		color: #64748b;
	}

	.crumb-link {
		color: #64748b;
		text-decoration: none;
	}
	.crumb-link:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}
	.crumb-sep {
		color: #94a3b8;
	}
	.crumb-current {
		font-weight: 600;
		color: #1e3a5f;
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.staff-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.version-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.tool-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0 0.5rem 0;
	}

	.tool-subtitle {
		font-size: 0.95rem;
		color: #475569;
		max-width: 820px;
		line-height: 1.5;
		margin: 0;
	}

	.btn-action {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.6rem 1.2rem;
		border-radius: 4px;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-copy {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
	}
	.btn-copy:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Workspace Grid */
	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 480px;
		gap: 1.5rem;
		align-items: start;
	}

	.section-title {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.8rem 0;
	}

	.flags-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.flag-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
		cursor: pointer;
		transition: all 0.15s ease;
		width: 100%;
	}
	.flag-card.active {
		border-color: #1e3a5f;
		background: #fdfdfd;
		box-shadow: 0 0 0 1px #1e3a5f;
	}
	.flag-card.tripped {
		border-left: 4px solid #dc2626;
	}

	.flag-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.flag-key {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.status-pill {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}
	.pill-active { background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; }
	.pill-canary { background: #eff6ff; color: #1e40af; border: 1px solid #bfdbfe; }
	.pill-tripped { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }

	.flag-name {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.flag-meta-row {
		display: flex;
		gap: 0.8rem;
		font-size: 0.72rem;
	}

	.pct-badge {
		color: #475569;
		background: #f1f5f9;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.err-badge {
		color: #64748b;
	}

	/* Active Flag Editor Card */
	.active-editor-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.editor-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-bottom: 0.75rem;
		border-bottom: 1px solid #f1f5f9;
		margin-bottom: 1rem;
		flex-wrap: wrap;
		gap: 0.6rem;
	}

	.editor-title {
		font-size: 0.85rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.btn-kill {
		background: #fee2e2;
		color: #991b1b;
		border: 1px solid #fca5a5;
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-kill.tripped {
		background: #dcfce7;
		color: #166534;
		border-color: #86efac;
	}

	.editor-body {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.form-label {
		font-size: 0.72rem;
		color: #64748b;
	}

	.form-label strong {
		color: #1e3a5f;
	}

	.split-presets {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
		margin-top: 0.3rem;
	}

	.btn-pct {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		color: #334155;
		font-size: 0.68rem;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
		cursor: pointer;
	}
	.btn-pct:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.form-select {
		padding: 0.4rem 0.6rem;
		border: 1px solid #cbd5e1;
		border-radius: 4px;
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	/* Sentry Box */
	.sentry-box {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-left: 4px solid #1e3a5f;
		border-radius: 4px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.sentry-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.sentry-title {
		font-size: 0.75rem;
		color: #1e3a5f;
	}

	.sentry-status {
		font-size: 0.7rem;
		font-weight: 800;
	}

	.sentry-desc {
		font-size: 0.72rem;
		color: #64748b;
		margin: 0;
		line-height: 1.4;
	}

	.sentry-actions {
		display: flex;
		gap: 0.6rem;
		flex-wrap: wrap;
		margin-top: 0.3rem;
	}

	.btn-simulate-spike {
		background: #fff7ed;
		border: 1px solid #fed7aa;
		color: #c2410c;
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.35rem 0.7rem;
		border-radius: 3px;
		cursor: pointer;
	}

	.btn-reset-sentry {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		color: #166534;
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.35rem 0.7rem;
		border-radius: 3px;
		cursor: pointer;
	}

	/* Right Pane */
	.right-pane {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.distribution-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.8rem;
	}

	.card-head {
		font-size: 0.75rem;
		color: #1e3a5f;
		font-weight: 800;
		margin: 0;
	}

	.split-stats-row {
		display: flex;
		justify-content: space-between;
	}

	.col-lbl {
		font-size: 0.68rem;
		color: #64748b;
		display: block;
	}

	.col-val {
		font-size: 1.5rem;
		font-weight: 900;
	}

	.traffic-bar-wrapper {
		height: 18px;
		background: #e2e8f0;
		border-radius: 3px;
		display: flex;
		overflow: hidden;
	}

	.bar-a {
		background: #1e3a5f;
		transition: width 0.2s ease;
	}
	.bar-b {
		background: #10b981;
		transition: width 0.2s ease;
	}

	.hash-note {
		font-size: 0.72rem;
		color: #64748b;
		margin: 0;
		line-height: 1.4;
	}

	.hash-note code {
		background: #f1f5f9;
		padding: 0.1rem 0.3rem;
		border-radius: 2px;
	}

	/* SDK Code Card */
	.sdk-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
	}

	.sdk-head {
		background: #f1f5f9;
		border-bottom: 1px solid #e2e8f0;
		padding: 0.6rem 1rem;
	}

	.sdk-badge {
		font-size: 0.68rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.sdk-code {
		margin: 0;
		padding: 1rem;
		background: #1e293b;
		color: #f8fafc;
		font-size: 0.74rem;
		line-height: 1.45;
		max-height: 400px;
		overflow-y: auto;
		white-space: pre-wrap;
	}

	.text-green { color: #2d7a4f; }
	.text-red { color: #dc2626; }
	.text-right { text-align: right; }

	@media (max-width: 1024px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
