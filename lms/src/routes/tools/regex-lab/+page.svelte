<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface VulnerablePreset {
		name: string;
		pattern: string;
		evilInput: string;
		safePattern: string;
		complexity: 'O(2^n) Catastrophic Exponential' | 'O(n^2) Polynomial' | 'O(n) Linear';
		desc: string;
	}

	const PRESETS: VulnerablePreset[] = [
		{
			name: 'Nested Quantifier (Classic Evil)',
			pattern: '^(a+)+$',
			evilInput: 'aaaaaaaaaaaaaaaaaaaa!',
			safePattern: '^a+$',
			complexity: 'O(2^n) Catastrophic Exponential',
			desc: 'Setiap karakter "a" tambahan menggandakan jumlah cabang backtracking engine regex.',
		},
		{
			name: 'Alphanumeric Overlapping Group',
			pattern: '^([a-zA-Z0-9]+)*$',
			evilInput: 'User123AlphaBetaAdminX99!',
			safePattern: '^[a-zA-Z0-9]+$',
			complexity: 'O(2^n) Catastrophic Exponential',
			desc: 'Pengulangan grup token yang tumpang-tindih memicu jutaan evaluasi partisi substring.',
		},
		{
			name: 'Vulnerable Email Regex',
			pattern: '^([a-zA-Z0-9_.-])+@(([a-zA-Z0-9-])+.)+([a-zA-Z0-9]{2,4})+$',
			evilInput: 'victim@sub-sub-sub-sub-domain-bad-dot-end',
			safePattern: '^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\\.[a-zA-Z0-9-.]+$',
			complexity: 'O(n^2) Polynomial',
			desc: 'Subdomain berulang dengan titik fleksibel memicu backtracking kuadratik pada input email palsu.',
		},
	];

	let selectedPreset = $state(PRESETS[0]);
	let customPattern = $state(PRESETS[0].pattern);
	let customInput = $state(PRESETS[0].evilInput);
	let inputLen = $state(18); // Number of repeating chars for simulation

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		warning: (msg: string) => addToast(msg, 'warning'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	function selectPreset(p: VulnerablePreset) {
		selectedPreset = p;
		customPattern = p.pattern;
		customInput = p.evilInput;
		toast.info(`Preset '${p.name}' dimuat.`);
	}

	// Calculate steps based on complexity
	let computedEvilSteps = $derived.by(() => {
		const n = inputLen;
		if (selectedPreset.complexity.includes('O(2^n)')) {
			return Math.min(10_000_000, Math.pow(2, n));
		}
		if (selectedPreset.complexity.includes('O(n^2)')) {
			return n * n * 20;
		}
		return n * 2;
	});

	let computedSafeSteps = $derived(inputLen);

	let evilPct = $derived(Math.min(100, Math.round((Math.log10(computedEvilSteps + 1) / Math.log10(10000000)) * 100)));

	// Vulnerability linter
	let auditIssues = $derived.by(() => {
		const issues: string[] = [];
		const p = customPattern;

		if (/(\+|\*)\)\s*(\+|\*)/.test(p)) {
			issues.push('CRITICAL: Nested quantifiers terdeteksi (e.g. (a+)+ atau (x*)*). Rawan Catastrophic Backtracking O(2^n)!');
		}
		if (/\(.\+?\)\*/.test(p)) {
			issues.push('HIGH: Repeated grouped subpatterns dengan overlap rentan terhadap ReDoS.');
		}
		if (!p.startsWith('^') || !p.endsWith('$')) {
			issues.push('INFO: Regex tidak memiliki anchor lengkap (^ ... $). Pencarian substring tanpa anchor memperbesar ruang pencarian.');
		}

		return issues;
	});
</script>

<svelte:head>
	<title>ReDoS & Regex Catastrophic Backtracking Lab | NextWork</title>
</svelte:head>

<div class="redos-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">⚡ REGULAR EXPRESSION SECURITY & PERFORMANCE</div>
	</div>

	<header class="header">
		<div class="header-pre">APPLICATION SECURITY & CPU STARVATION DEFENSE</div>
		<h1 class="page-title">ReDoS & Catastrophic Backtracking Lab</h1>
		<p class="page-subtitle">
			Bedah kerentanan <strong>Regular Expression Denial of Service (ReDoS)</strong>, amati ledakan langkah backtracking eksponensial $O(2^n)$, dan pelajari cara menulis pola regex yang linear $O(n)$.
		</p>
	</header>

	<!-- Preset Cards -->
	<div class="presets-row">
		{#each PRESETS as p}
			<button
				type="button"
				class="preset-card"
				class:active={selectedPreset.name === p.name}
				onclick={() => selectPreset(p)}
			>
				<div class="p-name">{p.name}</div>
				<div class="p-regex mono">{p.pattern}</div>
				<span class="p-badge" class:exp={p.complexity.includes('2^n')}>{p.complexity.split(' ')[0]}</span>
			</button>
		{/each}
	</div>

	<!-- Main Grid: Interactive Step Calculator & Safe Rewrite Advisor -->
	<div class="main-grid">
		<!-- Left: Complexity Comparison -->
		<div class="comp-card">
			<div class="card-head">
				<h3 class="card-title">Perbandingan Langkah Eksekusi (Backtracking Steps)</h3>
				<span class="tag mono">N = {inputLen} Karakter</span>
			</div>

			<div class="slider-row">
				<label for="char-slider">Panjang Karakter Input ($n$): <strong>{inputLen} chars</strong></label>
				<input id="char-slider" type="range" min="4" max="25" bind:value={inputLen} />
				<span class="slider-hint">Perhatikan bagaimana 20 karakter langsung melompat ke 1.048.576 langkah!</span>
			</div>

			<!-- Comparison Bars -->
			<div class="bars-container">
				<!-- Vulnerable Bar -->
				<div class="bar-group">
					<div class="bar-label">
						<span class="lbl-bad">VULNERABLE REGEX ({selectedPreset.complexity.split(' ')[0]})</span>
						<strong class="lbl-val mono red">{computedEvilSteps.toLocaleString()} Langkah</strong>
					</div>
					<div class="track">
						<div class="bar bar-bad" style="width: {evilPct}%"></div>
					</div>
					<div class="bar-sub">
						{#if computedEvilSteps > 500000}
							⚠️ <strong>Node.js Event Loop Freeze!</strong> CPU 100% selama berjam-jam, server mati total.
						{:else}
							Backtracking engine mencoba seluruh permutasi cabang hingga kehabisan stack.
						{/if}
					</div>
				</div>

				<!-- Safe Linear Bar -->
				<div class="bar-group">
					<div class="bar-label">
						<span class="lbl-good">REWRITTEN SAFE REGEX (O(n) Linear)</span>
						<strong class="lbl-val mono green">{computedSafeSteps} Langkah</strong>
					</div>
					<div class="track">
						<div class="bar bar-good" style="width: {Math.max(2, inputLen * 2)}%"></div>
					</div>
					<div class="bar-sub">
						Eksekusi deterministik Finite State Machine (DFA). Tanpa backtrack berulang.
					</div>
				</div>
			</div>

			<!-- Input Payload Preview -->
			<div class="payload-box">
				<h4>Input String Jahat (Evil Payload):</h4>
				<div class="payload-text mono">
					{selectedPreset.evilInput}
				</div>
			</div>
		</div>

		<!-- Right: Code Linter & Safe Pattern Solution -->
		<div class="solution-card">
			<h3 class="card-title">🛡️ Safe Regex Rewrite Advisor</h3>

			<div class="pattern-box evil">
				<div class="box-hdr">❌ Rentan Serangan (Vulnerable Pattern):</div>
				<pre class="code-block mono">{selectedPreset.pattern}</pre>
				<p class="box-explain">{selectedPreset.desc}</p>
			</div>

			<div class="pattern-box safe">
				<div class="box-hdr">✅ Pola Aman Terekomendasi (Safe Equivalent):</div>
				<pre class="code-block mono">{selectedPreset.safePattern}</pre>
				<p class="box-explain">
					Hindari grouping bertingkat `(a+)+`. Gabungkan quantifier menjadi satu set karakter atau gunakan non-backtracking engine seperti <strong>Google RE2</strong> atau <strong>Rust regex</strong>.
				</p>
			</div>

			<!-- Live Linter Audit -->
			<div class="audit-box">
				<h4>🔍 Deteksi Otomatis ReDoS:</h4>
				{#if auditIssues.length > 0}
					<ul class="issues-list">
						{#each auditIssues as issue}
							<li class:crit={issue.includes('CRITICAL')} class:high={issue.includes('HIGH')}>
								{issue}
							</li>
						{/each}
					</ul>
				{:else}
					<div class="clean-msg">✅ Pola regex tidak menunjukkan tanda-tanda Catastrophic Backtracking umum.</div>
				{/if}
			</div>
		</div>
	</div>
</div>

<style>
	.redos-page {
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

	.presets-row {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.preset-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		text-align: left;
		cursor: pointer;
		transition: all 0.2s ease;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.preset-card.active {
		border-color: #1e3a5f;
		background: #f8f6f1;
		box-shadow: 0 2px 4px rgba(30, 58, 95, 0.08);
	}

	.p-name {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.p-regex {
		font-size: 0.78rem;
		color: #a63d40;
		background: #fff5f5;
		padding: 0.2rem 0.4rem;
		border-radius: 4px;
	}

	.p-badge {
		align-self: flex-start;
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
		background: #e2e8f0;
		color: #4a5568;
	}

	.p-badge.exp {
		background: #fee2e2;
		color: #a63d40;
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

	.comp-card, .solution-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
	}

	.card-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.tag {
		font-size: 0.72rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		font-weight: 700;
	}

	.slider-row {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.8rem;
		margin-bottom: 1.5rem;
	}

	.slider-hint {
		font-size: 0.72rem;
		color: #718096;
	}

	.bars-container {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.bar-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.bar-label {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
	}

	.lbl-bad { font-weight: 800; color: #a63d40; }
	.lbl-good { font-weight: 800; color: #2d7a4f; }

	.lbl-val.red { color: #a63d40; }
	.lbl-val.green { color: #2d7a4f; }

	.track {
		height: 12px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		overflow: hidden;
	}

	.bar {
		height: 100%;
		border-radius: 6px;
		transition: width 0.3s ease;
	}

	.bar-bad { background: #a63d40; }
	.bar-good { background: #2d7a4f; }

	.bar-sub {
		font-size: 0.72rem;
		color: #718096;
		line-height: 1.4;
	}

	.payload-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.payload-box h4 {
		margin: 0 0 0.35rem;
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.payload-text {
		font-size: 0.75rem;
		color: #a63d40;
		word-break: break-all;
	}

	.pattern-box {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		margin-bottom: 1rem;
	}

	.pattern-box.evil { background: #fff5f5; border-color: #feb2b2; }
	.pattern-box.safe { background: #f0fff4; border-color: #9ae6b4; }

	.box-hdr {
		font-size: 0.75rem;
		font-weight: 700;
		margin-bottom: 0.35rem;
	}

	.code-block {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem;
		font-size: 0.82rem;
		margin: 0 0 0.4rem;
	}

	.box-explain {
		font-size: 0.72rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0;
	}

	.audit-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.audit-box h4 {
		margin: 0 0 0.5rem;
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.issues-list {
		margin: 0;
		padding-left: 1.1rem;
		font-size: 0.75rem;
		line-height: 1.45;
	}

	.issues-list li.crit { color: #c53030; font-weight: 700; }
	.issues-list li.high { color: #c05621; }

	.clean-msg {
		font-size: 0.75rem;
		color: #2d7a4f;
	}

	.mono { font-family: monospace; }
</style>
