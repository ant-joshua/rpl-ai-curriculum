<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ConsideredOption {
		name: string;
		description: string;
		pros: string[];
		cons: string[];
	}

	interface AdrPreset {
		id: string;
		number: string;
		title: string;
		status: 'PROPOSED' | 'ACCEPTED' | 'SUPERSEDED' | 'REJECTED';
		context: string;
		drivers: string[];
		options: ConsideredOption[];
		chosenOption: string;
		justification: string;
		positiveConsequences: string[];
		negativeConsequences: string[];
	}

	const PRESETS: AdrPreset[] = [
		{
			id: 'adr-outbox',
			number: 'ADR-001',
			title: 'Adopsi Transactional Outbox Pattern untuk Event Publishing Lintas Microservices',
			status: 'ACCEPTED',
			context:
				'Ketika user menyelesaikan transaksi checkout, sistem harus mendebet saldo akun dan menerbitkan event ke Apache Kafka. Pendekatan naive (update database lalu publish Kafka) rawan dual-write failure bila koneksi Kafka terputus di tengah jalan, menyebabkan inkonsistensi saldo.',
			drivers: [
				'Zero data loss & guaranteed at-least-once delivery',
				'Menghindari locking berat Two-Phase Commit (2PC / XA) yang menurunkan throughput',
				'Isolasi ACID lokal di level database transaksi'
			],
			options: [
				{
					name: 'Pilihan A: Direct Dual-Write (DB Commit + Kafka Produce)',
					description: 'Aplikasi melakukan DB commit lalu memanggil Kafka producer secara berurutan.',
					pros: ['Sederhana tanpa tabel tambahan', 'Latensi rendah jika tidak ada kegagalan'],
					cons: ['Rentan silent failure bila Kafka down setelah DB commit', 'Menyebabkan data orphan']
				},
				{
					name: 'Pilihan B: Two-Phase Commit (2PC / XA Coordinator)',
					description: 'Menggunakan distributed lock & transaction coordinator antar DB dan Message Broker.',
					pros: ['Guaranteed atomic across systems'],
					cons: ['Single point of failure pada coordinator', 'Throughput drop drastis hingga 80%']
				},
				{
					name: 'Pilihan C: Transactional Outbox Pattern dengan CDC Debezium',
					description: 'Simpan event ke tabel `outbox_events` di dalam transaksi DB yang sama, lalu CDC tailing binlog mempublikasikannya ke Kafka.',
					pros: [
						'ACID guarantees lokal tanpa distributed locking',
						'Throughput tinggi dan decoupled dari ketersediaan Kafka',
						'Mudah di-retry secara idempoten'
					],
					cons: ['Perlu mengelola CDC worker (Debezium/Kafka Connect)', 'Eventual consistency (ada lag sub-detik)']
				}
			],
			chosenOption: 'Pilihan C: Transactional Outbox Pattern dengan CDC Debezium',
			justification:
				'Memberikan konsistensi data 100% tanpa risiko split-brain atau latency overhead yang dihasilkan oleh distributed 2PC.',
			positiveConsequences: [
				'Zero data loss pada kegagalan jaringan downstream',
				'Layanan Checkout tetap menerima order meski cluster Kafka maintenance',
				'Dukungan replay event historis langsung dari database outbox'
			],
			negativeConsequences: [
				'Menambahkan overhead storage untuk tabel outbox yang harus di-prune berkala',
				'Konsumen event harus menangani idempoten karena semantik at-least-once'
			]
		},
		{
			id: 'adr-caching',
			number: 'ADR-002',
			title: 'Strategi Distributed Caching Menggunakan Redis Cluster dengan Consistent Hashing',
			status: 'ACCEPTED',
			context:
				'Peningkatan traffic harian dari 2.000 RPS ke 50.000 RPS menyebabkan database primer kehabisan connection pool. Diperlukan caching layer terdistribusi dengan zero cache avalanche dan penambahan node transparan.',
			drivers: [
				'Sub-millisecond read latency (< 5ms)',
				'Zero downtime saat penambahan node redis baru',
				'Mitigasi hotkey dan cache stampede'
			],
			options: [
				{
					name: 'Pilihan A: Single Large Redis Instance',
					description: 'Satu server Redis berspesifikasi memori jumbo 128GB.',
					pros: ['Konfigurasi nol kerumitan', 'Transaksi MULTI/EXEC didukung penuh'],
					cons: ['Single point of failure', 'Batas vertikal network interface card (NIC)']
				},
				{
					name: 'Pilihan B: Redis Cluster dengan Consistent Hashing Ring (16384 Slots)',
					description: 'Cluster Redis sharded dengan partisi key otomatis berbasis hash slot.',
					pros: ['Skalabilitas horizontal tanpa batas', 'Rebalancing data transparan'],
					cons: ['Multi-key query lintas shard memerlukan hash tags `{user_id}`']
				}
			],
			chosenOption: 'Pilihan B: Redis Cluster dengan Consistent Hashing Ring (16384 Slots)',
			justification: 'Menjamin ketersediaan tinggi dan load balancing merata tanpa single bottleneck.',
			positiveConsequences: [
				'90% beban query diserap cache layer',
				'P99 latency stabil di bawah 15ms'
			],
			negativeConsequences: [
				'Perlu standardisasi format key `{tenant:id}` untuk operasi batch'
			]
		}
	];

	// Form State
	let selectedPreset = $state<string>('adr-outbox');
	let adrNumber = $state('ADR-001');
	let title = $state(PRESETS[0].title);
	let status = $state<'PROPOSED' | 'ACCEPTED' | 'SUPERSEDED' | 'REJECTED'>(PRESETS[0].status);
	let deciders = $state('Principal Architect, Lead SRE, Core Backend Team');
	let dateStr = $state(new Date().toISOString().split('T')[0]);
	let context = $state(PRESETS[0].context);
	let driversInput = $state(PRESETS[0].drivers.join('\n'));
	let chosenOption = $state(PRESETS[0].chosenOption);
	let justification = $state(PRESETS[0].justification);
	let posConsInput = $state(PRESETS[0].positiveConsequences.join('\n'));
	let negConsInput = $state(PRESETS[0].negativeConsequences.join('\n'));

	let options = $state<ConsideredOption[]>(JSON.parse(JSON.stringify(PRESETS[0].options)));

	function loadPreset(presetId: string) {
		const p = PRESETS.find((item) => item.id === presetId);
		if (!p) return;
		selectedPreset = p.id;
		adrNumber = p.number;
		title = p.title;
		status = p.status;
		context = p.context;
		driversInput = p.drivers.join('\n');
		options = JSON.parse(JSON.stringify(p.options));
		chosenOption = p.chosenOption;
		justification = p.justification;
		posConsInput = p.positiveConsequences.join('\n');
		negConsInput = p.negativeConsequences.join('\n');
		addToast(`Template ${p.number} berhasil dimuat!`, 'success');
	}

	let markdownOutput = $derived.by(() => {
		const driversList = driversInput
			.split('\n')
			.map((d) => d.trim())
			.filter(Boolean)
			.map((d) => `* ${d}`)
			.join('\n');

		const posList = posConsInput
			.split('\n')
			.map((d) => d.trim())
			.filter(Boolean)
			.map((d) => `* ${d}`)
			.join('\n');

		const negList = negConsInput
			.split('\n')
			.map((d) => d.trim())
			.filter(Boolean)
			.map((d) => `* ${d}`)
			.join('\n');

		const optionsMd = options
			.map(
				(opt) => `### ${opt.name}
${opt.description}

* **Kelebihan (Pros):**
${opt.pros.map((p) => `  * Good, because ${p}`).join('\n')}
* **Kekurangan (Cons):**
${opt.cons.map((c) => `  * Bad, because ${c}`).join('\n')}`
			)
			.join('\n\n');

		return `# ${adrNumber}: ${title}

* Status: **${status}**
* Tanggal: ${dateStr}
* Pembuat Keputusan: ${deciders}

## Context and Problem Statement
${context}

## Decision Drivers
${driversList || '* Belum ada driver spesifik'}

## Considered Options
${optionsMd}

## Decision Outcome
Chosen option: **${chosenOption}**, because ${justification}

### Positive Consequences
${posList || '* N/A'}

### Negative Consequences & Mitigations
${negList || '* N/A'}

## Validation & Verification
1. Arsitektur diverifikasi pada simulasi canvas NextWork Whiteboard.
2. Load testing p99 < 300ms diverifikasi via k6 Load Bench.
3. Post-mortem mitigasi terdokumentasi dalam Engineering Runbook.`;
	});

	function copyMarkdown() {
		navigator.clipboard.writeText(markdownOutput);
		addToast('Dokumen ADR disalin ke clipboard!', 'success');
	}

	function downloadMarkdown() {
		const blob = new Blob([markdownOutput], { type: 'text/markdown;charset=utf-8;' });
		const url = URL.createObjectURL(blob);
		const link = document.createElement('a');
		link.href = url;
		link.setAttribute('download', `${adrNumber.toLowerCase()}-${title.toLowerCase().replace(/[^a-z0-9]+/g, '-')}.md`);
		document.body.appendChild(link);
		link.click();
		document.body.removeChild(link);
		addToast('File markdown ADR diunduh!', 'success');
	}
</script>

<svelte:head>
	<title>Architecture Decision Record (ADR) Studio | NextWork</title>
</svelte:head>

<div class="adr-page">
	<!-- Top Bar -->
	<header class="top-nav">
		<div class="nav-left">
			<a href="/whiteboard" class="btn-back">← Kembali ke Whiteboard</a>
			<span class="tool-tag mono">STAFF ARCHITECTURE TOOLKIT</span>
		</div>
		<div class="nav-title">
			<span class="icon">📑</span>
			<strong>Architecture Decision Record (ADR) Studio</strong>
		</div>
		<div class="nav-right">
			<span class="spec-pill mono">MADR 3.0 / Nygard Standard</span>
		</div>
	</header>

	<!-- Preset Selector -->
	<div class="preset-selector-bar">
		<span class="preset-lbl mono">TEMPLATE PERUSAHAAN:</span>
		{#each PRESETS as p}
			<button
				type="button"
				class="btn-preset mono"
				class:active={selectedPreset === p.id}
				onclick={() => loadPreset(p.id)}
			>
				{p.number}: {p.title.slice(0, 32)}...
			</button>
		{/each}
	</div>

	<!-- Two Column Workspace: Editor vs Live Markdown Preview -->
	<div class="workspace-grid">
		<!-- Left: Form Editor -->
		<section class="editor-pane">
			<div class="pane-header">
				<h3 class="pane-title">✏️ Input Parameter Keputusan Arsitektur</h3>
			</div>

			<div class="form-body">
				<!-- Meta Row -->
				<div class="form-row meta-row">
					<div class="field-col flex-1">
						<label for="adr-num" class="lbl mono">NOMOR ADR</label>
						<input id="adr-num" type="text" class="input-flat mono" bind:value={adrNumber} />
					</div>
					<div class="field-col flex-2">
						<label for="adr-title" class="lbl mono">JUDUL KEPUTUSAN</label>
						<input id="adr-title" type="text" class="input-flat" bind:value={title} />
					</div>
					<div class="field-col flex-1">
						<label for="adr-status" class="lbl mono">STATUS</label>
						<select id="adr-status" class="input-flat mono" bind:value={status}>
							<option value="PROPOSED">PROPOSED</option>
							<option value="ACCEPTED">ACCEPTED</option>
							<option value="SUPERSEDED">SUPERSEDED</option>
							<option value="REJECTED">REJECTED</option>
						</select>
					</div>
				</div>

				<!-- Deciders & Date -->
				<div class="form-row">
					<div class="field-col flex-2">
						<label for="adr-deciders" class="lbl mono">PEMBUAT KEPUTUSAN (DECIDERS)</label>
						<input id="adr-deciders" type="text" class="input-flat" bind:value={deciders} />
					</div>
					<div class="field-col flex-1">
						<label for="adr-date" class="lbl mono">TANGGAL</label>
						<input id="adr-date" type="date" class="input-flat mono" bind:value={dateStr} />
					</div>
				</div>

				<!-- Context & Problem Statement -->
				<div class="form-col">
					<label for="adr-context" class="lbl mono">CONTEXT & PROBLEM STATEMENT</label>
					<textarea id="adr-context" class="textarea-flat" rows="3" bind:value={context}></textarea>
				</div>

				<!-- Decision Drivers -->
				<div class="form-col">
					<label for="adr-drivers" class="lbl mono">DECISION DRIVERS (1 PER BARIS)</label>
					<textarea id="adr-drivers" class="textarea-flat mono" rows="3" bind:value={driversInput}></textarea>
				</div>

				<!-- Considered Options -->
				<div class="form-col">
					<div class="lbl-row">
						<span class="lbl mono">OPSI YANG DIPERTIMBANGKAN ({options.length})</span>
					</div>

					<div class="options-accordion">
						{#each options as opt, i}
							<div class="opt-card">
								<strong class="opt-name mono">{opt.name}</strong>
								<p class="opt-desc">{opt.description}</p>
								<div class="opt-tags">
									<span class="badge-pro mono">Pros: {opt.pros.length}</span>
									<span class="badge-con mono">Cons: {opt.cons.length}</span>
								</div>
							</div>
						{/each}
					</div>
				</div>

				<!-- Decision Outcome -->
				<div class="form-col highlight-col">
					<label for="adr-choice" class="lbl mono">CHOSEN OPTION (KEPUTUSAN AKHIR)</label>
					<input id="adr-choice" type="text" class="input-flat font-bold" bind:value={chosenOption} />

					<label for="adr-just" class="lbl mono mt-2">JUSTIFICATION (ALASAN UTAMA)</label>
					<textarea id="adr-just" class="textarea-flat" rows="2" bind:value={justification}></textarea>
				</div>

				<!-- Consequences -->
				<div class="form-row">
					<div class="field-col flex-1">
						<label for="adr-pos" class="lbl mono">POSITIVE CONSEQUENCES</label>
						<textarea id="adr-pos" class="textarea-flat" rows="3" bind:value={posConsInput}></textarea>
					</div>
					<div class="field-col flex-1">
						<label for="adr-neg" class="lbl mono">NEGATIVE CONSEQUENCES / RISKS</label>
						<textarea id="adr-neg" class="textarea-flat" rows="3" bind:value={negConsInput}></textarea>
					</div>
				</div>
			</div>
		</section>

		<!-- Right: Live Markdown Output & Actions -->
		<section class="preview-pane">
			<div class="pane-header">
				<h3 class="pane-title">📄 Preview Format Markdown MADR</h3>
				<div class="header-actions">
					<button type="button" class="btn-action" onclick={copyMarkdown}>
						📋 Salin Markdown
					</button>
					<button type="button" class="btn-action primary" onclick={downloadMarkdown}>
						⬇️ Unduh .md
					</button>
				</div>
			</div>

			<div class="preview-body">
				<pre class="markdown-view mono">{markdownOutput}</pre>
			</div>

			<div class="preview-footer">
				<span class="path-hint mono">Simpan ke: <code>.github/adr/{adrNumber.toLowerCase()}.md</code></span>
			</div>
		</section>
	</div>
</div>

<style>
	.adr-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 1.5rem 1rem 4rem;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.top-nav {
		display: flex;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 1rem;
		padding-bottom: 0.75rem;
		border-bottom: 1px solid #ded8cc;
	}

	.nav-left {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.btn-back {
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.tool-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		color: #1e3a5f;
	}

	.nav-title {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 1.1rem;
		color: #1e3a5f;
	}

	.spec-pill {
		font-size: 0.72rem;
		background: #e2e8f0;
		color: #334155;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #cbd5e1;
	}

	.preset-selector-bar {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
		overflow-x: auto;
		padding-bottom: 0.25rem;
	}

	.preset-lbl {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-preset {
		background: #fff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-preset.active {
		background: #1e3a5f;
		color: #fff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	.editor-pane, .preview-pane {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		height: 780px;
		overflow: hidden;
	}

	.pane-header {
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.pane-title {
		font-size: 0.92rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.header-actions {
		display: flex;
		gap: 0.5rem;
	}

	.btn-action {
		font-size: 0.75rem;
		font-weight: 700;
		background: #fff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-action.primary {
		background: #1e3a5f;
		color: #fff;
		border-color: #1e3a5f;
	}

	.form-body {
		padding: 1rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
	}

	.form-row {
		display: flex;
		gap: 0.75rem;
	}

	.field-col {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.form-col {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.flex-1 { flex: 1; }
	.flex-2 { flex: 2; }

	.lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #555;
	}

	.input-flat {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.65rem;
		font-size: 0.85rem;
		color: #1e3a5f;
		outline: none;
	}
	.input-flat:focus {
		border-color: #1e3a5f;
		background: #fff;
	}

	.textarea-flat {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 0.65rem;
		font-size: 0.82rem;
		color: #334155;
		outline: none;
		resize: vertical;
		line-height: 1.4;
	}
	.textarea-flat:focus {
		border-color: #1e3a5f;
		background: #fff;
	}

	.options-accordion {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.opt-card {
		background: #fdfdfd;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem;
	}

	.opt-name {
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.opt-desc {
		font-size: 0.75rem;
		color: #475569;
		margin: 0.25rem 0 0.4rem;
	}

	.opt-tags {
		display: flex;
		gap: 0.4rem;
	}

	.badge-pro {
		font-size: 0.65rem;
		background: #dcfce7;
		color: #166534;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.badge-con {
		font-size: 0.65rem;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.highlight-col {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		border-radius: 6px;
		padding: 0.75rem;
	}

	.preview-body {
		flex: 1;
		padding: 1rem;
		overflow-y: auto;
		background: #fdfdfd;
	}

	.markdown-view {
		font-size: 0.82rem;
		line-height: 1.5;
		color: #1e293b;
		white-space: pre-wrap;
		margin: 0;
	}

	.preview-footer {
		background: #f8f6f1;
		border-top: 1px solid #ded8cc;
		padding: 0.5rem 1rem;
		font-size: 0.75rem;
		color: #64748b;
	}

	.mono { font-family: 'Fira Code', monospace; }

	@media (max-width: 900px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
		.editor-pane, .preview-pane {
			height: auto;
			min-height: 500px;
		}
	}
</style>
