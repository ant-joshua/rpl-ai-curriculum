<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface Props {
		stepTitle: string;
		instruction?: string;
		userCode: string;
		expectedElements?: string[];
		hint?: string;
		starterCode?: string;
		onApplySnippet?: (snippet: string) => void;
	}

	let {
		stepTitle,
		instruction = '',
		userCode = '',
		expectedElements = [],
		hint = '',
		starterCode = '',
		onApplySnippet,
	}: Props = $props();

	let diffViewMode = $state<'checklist' | 'diff'>('checklist');

	// Check which expected elements are present in userCode
	interface ElementCheck {
		token: string;
		found: boolean;
		explanation?: string;
	}

	let checks = $derived.by<ElementCheck[]>(() => {
		if (!expectedElements || expectedElements.length === 0) return [];
		const codeLower = (userCode || '').toLowerCase();
		return expectedElements.map((token) => {
			const found = codeLower.includes(token.toLowerCase());
			return {
				token,
				found,
				explanation: getExplanation(token),
			};
		});
	});

	let passedCount = $derived(checks.filter((c) => c.found).length);
	let allPassed = $derived(checks.length > 0 && passedCount === checks.length);

	function getExplanation(token: string): string {
		const t = token.toLowerCase();
		if (t.includes('s3') || t.includes('bucket')) return 'Diperlukan untuk konfigurasi bucket storage & access policies.';
		if (t.includes('lambda') || t.includes('handler')) return 'Entry point komputasi serverless untuk penanganan request event.';
		if (t.includes('flex') || t.includes('grid')) return 'Layout directive CSS untuk perataan kontainer responsif.';
		if (t.includes('var(') || t.includes(':root')) return 'Deklarasi token warna terpusat agar tema konsisten.';
		if (t.includes('authorization') || t.includes('bearer')) return 'Header pengiriman token otentikasi stateless.';
		if (t.includes('d1') || t.includes('prepare')) return 'Metode query SQLite D1 dengan parameter binding aman.';
		if (t.includes('docker') || t.includes('from')) return 'Instruksi base image kontainer OCI.';
		return `Komponen penting sesuai spesifikasi milestone ${stepTitle}.`;
	}

	function copyToClipboard(text: string) {
		if (navigator.clipboard) {
			navigator.clipboard.writeText(text);
			addToast('Snippet disalin ke clipboard', 'success');
		}
	}
</script>

<div class="diff-inspector-card">
	<!-- Header -->
	<div class="inspector-header">
		<div class="header-left">
			<span class="badge-icon">🔍</span>
			<div>
				<div class="inspector-title">Reference Pattern & Solution Diff</div>
				<div class="inspector-subtitle">Milestone: {stepTitle}</div>
			</div>
		</div>

		<div class="header-right">
			{#if expectedElements.length > 0}
				<div class="match-score" class:all-green={allPassed}>
					<span class="score-num">{passedCount}/{expectedElements.length}</span>
					<span class="score-label">Spesifikasi Terpenuhi</span>
				</div>
			{/if}
			<div class="mode-tabs">
				<button
					type="button"
					class="tab-btn"
					class:active={diffViewMode === 'checklist'}
					onclick={() => (diffViewMode = 'checklist')}
				>
					✓ Checklist Spec
				</button>
				<button
					type="button"
					class="tab-btn"
					class:active={diffViewMode === 'diff'}
					onclick={() => (diffViewMode = 'diff')}
				>
					📊 Code Comparison
				</button>
			</div>
		</div>
	</div>

	<!-- Mode 1: Requirements Checklist Matrix -->
	{#if diffViewMode === 'checklist'}
		<div class="checklist-view">
			{#if checks.length > 0}
				<div class="checks-grid">
					{#each checks as item}
						<div class="check-row" class:is-found={item.found} class:is-missing={!item.found}>
							<div class="status-marker">
								{#if item.found}
									<span class="marker-pass">✓ Ditemukan</span>
								{:else}
									<span class="marker-fail">✗ Kurang</span>
								{/if}
							</div>
							<div class="token-info">
								<code class="token-code">{item.token}</code>
								<div class="token-desc">{item.explanation}</div>
							</div>
							<div class="token-action">
								{#if !item.found}
									<button
										type="button"
										class="btn-copy-token"
										onclick={() => copyToClipboard(item.token)}
									>
										📋 Salin
									</button>
								{/if}
							</div>
						</div>
					{/each}
				</div>
			{:else}
				<p class="empty-spec-note">
					Milestone ini dievaluasi secara holistik berdasarkan screenshot/link atau instruksi panduan langkah.
				</p>
			{/if}

			{#if hint}
				<div class="hint-box">
					<div class="hint-label">💡 Petunjuk Arsitektur:</div>
					<div class="hint-text">{hint}</div>
				</div>
			{/if}
		</div>
	{:else}
		<!-- Mode 2: Side-by-Side Comparison -->
		<div class="comparison-view">
			<div class="comparison-grid">
				<div class="col-pane">
					<div class="col-title user-title">
						<span>Kode / Jawaban Anda</span>
						<span class="len-tag">{userCode.length} chars</span>
					</div>
					<pre class="code-pre user-pre">{userCode || '// Belum ada kode yang diketikkan di editor'}</pre>
				</div>
				<div class="col-pane">
					<div class="col-title ref-title">
						<span>Template Starter / Acuan</span>
						{#if starterCode}
							<button
								type="button"
								class="btn-copy-ref"
								onclick={() => copyToClipboard(starterCode)}
							>
								📋 Salin Starter
							</button>
						{/if}
					</div>
					<pre class="code-pre ref-pre">{starterCode || '// Tidak ada kode starter khusus untuk langkah ini'}</pre>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.diff-inspector-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
		margin: 1.25rem 0;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.inspector-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.header-left {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.badge-icon {
		font-size: 1.25rem;
	}

	.inspector-title {
		font-size: 0.88rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1.2;
	}

	.inspector-subtitle {
		font-size: 0.75rem;
		color: #718096;
		margin-top: 1px;
	}

	.header-right {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.match-score {
		display: flex;
		align-items: center;
		gap: 6px;
		background: #fff5f5;
		border: 1px solid #fed7d7;
		padding: 3px 8px;
		border-radius: 4px;
	}

	.match-score.all-green {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.score-num {
		font-size: 0.82rem;
		font-weight: 800;
		color: #c53030;
	}

	.match-score.all-green .score-num {
		color: #2d7a4f;
	}

	.score-label {
		font-size: 0.7rem;
		font-weight: 600;
		color: #718096;
	}

	.mode-tabs {
		display: flex;
		gap: 4px;
	}

	.tab-btn {
		font-size: 0.76rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
		cursor: pointer;
		color: #4a5568;
		transition: all 0.15s ease;
	}

	.tab-btn:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	/* Checklist View */
	.checklist-view {
		padding: 1rem 1.25rem;
		background: #ffffff;
	}

	.checks-grid {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.check-row {
		display: flex;
		align-items: center;
		justify-content: space-between;
		border: 1px solid #edf2f7;
		border-radius: 6px;
		padding: 0.55rem 0.85rem;
		background: #ffffff;
		gap: 1rem;
		transition: border-color 0.15s ease;
	}

	.check-row.is-found {
		border-left: 3px solid #2d7a4f;
		background: #fafdfb;
	}

	.check-row.is-missing {
		border-left: 3px solid #e53e3e;
		background: #fffaf9;
	}

	.status-marker {
		font-size: 0.72rem;
		font-weight: 700;
		min-width: 80px;
	}

	.marker-pass {
		color: #2d7a4f;
	}

	.marker-fail {
		color: #e53e3e;
	}

	.token-info {
		flex: 1;
		display: flex;
		flex-direction: column;
		gap: 2px;
	}

	.token-code {
		font-family: 'SFMono-Regular', Consolas, monospace;
		font-size: 0.8rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #edf2f7;
		padding: 2px 6px;
		border-radius: 3px;
		align-self: flex-start;
	}

	.token-desc {
		font-size: 0.72rem;
		color: #718096;
		line-height: 1.35;
	}

	.btn-copy-token {
		font-size: 0.72rem;
		font-weight: 600;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 3px 8px;
		cursor: pointer;
		color: #1e3a5f;
	}

	.btn-copy-token:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.hint-box {
		margin-top: 1rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
	}

	.hint-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 2px;
	}

	.hint-text {
		font-size: 0.8rem;
		line-height: 1.45;
		color: #4a5568;
	}

	.empty-spec-note {
		font-size: 0.82rem;
		color: #718096;
		font-style: italic;
		margin: 0;
	}

	/* Comparison View */
	.comparison-view {
		padding: 1rem;
		background: #f8f6f1;
	}

	.comparison-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	@media (max-width: 768px) {
		.comparison-grid {
			grid-template-columns: 1fr;
		}
	}

	.col-pane {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
		display: flex;
		flex-direction: column;
	}

	.col-title {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 0.5rem 0.85rem;
		font-size: 0.75rem;
		font-weight: 700;
		border-bottom: 1px solid #ded8cc;
		background: #fcfbf9;
	}

	.user-title {
		color: #1e3a5f;
	}

	.ref-title {
		color: #2d7a4f;
	}

	.len-tag {
		font-size: 0.68rem;
		font-weight: 500;
		color: #718096;
	}

	.btn-copy-ref {
		font-size: 0.68rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 3px;
		padding: 2px 6px;
		cursor: pointer;
		color: #1e3a5f;
	}

	.btn-copy-ref:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.code-pre {
		margin: 0;
		padding: 0.75rem 0.85rem;
		font-family: 'SFMono-Regular', Consolas, monospace;
		font-size: 0.78rem;
		line-height: 1.5;
		overflow-x: auto;
		flex: 1;
		min-height: 160px;
		max-height: 280px;
		background: #1e293b;
		color: #f8fafc;
	}

	.user-pre {
		color: #e2e8f0;
	}

	.ref-pre {
		color: #86efac;
	}
</style>
