<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ApiIssue {
		path: string;
		type: 'BREAKING' | 'DANGEROUS' | 'SAFE';
		category: string;
		message: string;
		remediation: string;
	}

	interface ApiScenario {
		id: string;
		name: string;
		description: string;
		v1: string;
		v2: string;
	}

	const SCENARIOS: ApiScenario[] = [
		{
			id: 'order-api',
			name: 'E-Commerce Order API (P0 Breaking Changes)',
			description: 'Deteksi perubahan destruktif: penghapusan field `customer_email`, mutasi tipe `amount`, dan penambahan field wajib baru.',
			v1: JSON.stringify(
				{
					openapi: '3.0.0',
					info: { title: 'Order Service API', version: '1.4.0' },
					paths: {
						'/api/v1/orders': {
							post: {
								summary: 'Create new customer order',
								parameters: [
									{ name: 'X-Idempotency-Key', in: 'header', required: false, schema: { type: 'string' } }
								],
								requestBody: {
									required: true,
									content: {
										'application/json': {
											schema: {
												type: 'object',
												required: ['items', 'customer_email'],
												properties: {
													items: { type: 'array', items: { type: 'string' } },
													customer_email: { type: 'string', format: 'email' },
													amount: { type: 'integer', description: 'Amount in minor units (cents)' },
													currency: { type: 'string', default: 'IDR' }
												}
											}
										}
									}
								},
								responses: {
									'201': {
										description: 'Order created',
										content: {
											'application/json': {
												schema: {
													type: 'object',
													properties: {
														order_id: { type: 'string' },
														status: { type: 'string', enum: ['PENDING', 'PAID', 'CANCELLED'] }
													}
												}
											}
										}
									}
								}
							}
						}
					}
				},
				null,
				2
			),
			v2: JSON.stringify(
				{
					openapi: '3.0.0',
					info: { title: 'Order Service API', version: '2.0.0-rc1' },
					paths: {
						'/api/v2/orders': {
							post: {
								summary: 'Create new customer order',
								parameters: [
									{ name: 'X-Idempotency-Key', in: 'header', required: true, schema: { type: 'string' } } // BREAKING: now required!
								],
								requestBody: {
									required: true,
									content: {
										'application/json': {
											schema: {
												type: 'object',
												required: ['items', 'shipping_postal_code'], // BREAKING: postal_code required, customer_email removed!
												properties: {
													items: { type: 'array', items: { type: 'string' } },
													amount: { type: 'string', description: 'Amount formatted as decimal string' }, // BREAKING: type changed from integer to string!
													currency: { type: 'string', default: 'IDR' },
													shipping_postal_code: { type: 'string' }
												}
											}
										}
									}
								},
								responses: {
									'201': {
										description: 'Order created',
										content: {
											'application/json': {
												schema: {
													type: 'object',
													properties: {
														order_id: { type: 'string' },
														status: { type: 'string', enum: ['PENDING', 'PAID', 'EXPIRED'] } // BREAKING: CANCELLED removed, EXPIRED added
													}
												}
											}
										}
									}
								}
							}
						}
					}
				},
				null,
				2
			)
		},
		{
			id: 'webhook-api',
			name: 'Payment Webhook Spec (Non-Breaking Additive Extension)',
			description: 'Evolusi API yang aman: penambahan field opsional `metadata` dan enum status baru tanpa mengubah kontrak eksisting.',
			v1: JSON.stringify(
				{
					openapi: '3.0.0',
					info: { title: 'Payment Webhook', version: '1.0.0' },
					paths: {
						'/webhooks/payment': {
							post: {
								requestBody: {
									content: {
										'application/json': {
											schema: {
												type: 'object',
												required: ['payment_id', 'status'],
												properties: {
													payment_id: { type: 'string' },
													status: { type: 'string', enum: ['SUCCESS', 'FAILED'] }
												}
											}
										}
									}
								}
							}
						}
					}
				},
				null,
				2
			),
			v2: JSON.stringify(
				{
					openapi: '3.0.0',
					info: { title: 'Payment Webhook', version: '1.1.0' },
					paths: {
						'/webhooks/payment': {
							post: {
								requestBody: {
									content: {
										'application/json': {
											schema: {
												type: 'object',
												required: ['payment_id', 'status'],
												properties: {
													payment_id: { type: 'string' },
													status: { type: 'string', enum: ['SUCCESS', 'FAILED', 'PARTIAL_REFUND'] },
													metadata: { type: 'object', description: 'Custom tenant metadata' } // SAFE: optional addition
												}
											}
										}
									}
								}
							}
						}
					}
				},
				null,
				2
			)
		}
	];

	let selectedScenario = $state<string>('order-api');
	let specV1Input = $state(SCENARIOS[0].v1);
	let specV2Input = $state(SCENARIOS[0].v2);

	let issues = $state<ApiIssue[]>([]);
	let compatibilityScore = $state(100);
	let semverRecommendation = $state('PATCH');

	function loadScenario(scId: string) {
		const s = SCENARIOS.find((item) => item.id === scId);
		if (!s) return;
		selectedScenario = s.id;
		specV1Input = s.v1;
		specV2Input = s.v2;
		analyzeDiff();
	}

	function analyzeDiff() {
		try {
			const v1 = JSON.parse(specV1Input);
			const v2 = JSON.parse(specV2Input);
			const detected: ApiIssue[] = [];

			const paths1 = Object.keys(v1.paths || {});
			const paths2 = Object.keys(v2.paths || {});

			// 1. Check Deleted Endpoints
			for (const p of paths1) {
				if (!paths2.includes(p)) {
					detected.push({
						path: p,
						type: 'BREAKING',
						category: 'Endpoint Removed',
						message: `Endpoint '${p}' telah dihapus atau diubah rutenya pada V2.`,
						remediation: 'Pertahankan endpoint lama dengan status Deprecated (RFC 8594 Sunset Header) selama masa grace period.'
					});
				}
			}

			// 2. Check Added Endpoints
			for (const p of paths2) {
				if (!paths1.includes(p)) {
					detected.push({
						path: p,
						type: 'SAFE',
						category: 'New Endpoint',
						message: `Endpoint baru '${p}' ditambahkan.`,
						remediation: 'Pastikan dokumentasi dan unit test endpoint baru sudah lengkap.'
					});
				}
			}

			// 3. Deep compare payload schema in shared or single primary endpoints
			const p1 = paths1[0];
			const p2 = paths2[0];
			const schema1 = v1.paths?.[p1]?.post?.requestBody?.content?.['application/json']?.schema?.properties || {};
			const schema2 = v2.paths?.[p2]?.post?.requestBody?.content?.['application/json']?.schema?.properties || {};
			const req1 = v1.paths?.[p1]?.post?.requestBody?.content?.['application/json']?.schema?.required || [];
			const req2 = v2.paths?.[p2]?.post?.requestBody?.content?.['application/json']?.schema?.required || [];

			// Check deleted fields in payload
			for (const prop of Object.keys(schema1)) {
				if (!schema2[prop]) {
					detected.push({
						path: `requestBody.properties.${prop}`,
						type: 'BREAKING',
						category: 'Field Removed',
						message: `Field '${prop}' dihapus dari payload request. Klien lama yang mengirimkan field ini berisiko ditolak oleh strict schema parser.`,
						remediation: 'Pertahankan field sebagai optional/deprecated sebelum benar-benar di-purge.'
					});
				} else if (schema1[prop].type !== schema2[prop].type) {
					detected.push({
						path: `requestBody.properties.${prop}.type`,
						type: 'BREAKING',
						category: 'Type Mutation',
						message: `Tipe data field '${prop}' berubah dari '${schema1[prop].type}' menjadi '${schema2[prop].type}'. Klien otomatis crash saat de-serialisasi.`,
						remediation: 'Buat field baru dengan nama berbeda atau terapkan transformer serializer.'
					});
				}
			}

			// Check newly required fields
			for (const r of req2) {
				if (!req1.includes(r)) {
					detected.push({
						path: `requestBody.required[${r}]`,
						type: 'BREAKING',
						category: 'New Required Field',
						message: `Field '${r}' sekarang diwajibkan (mandatory). Seluruh klien V1 yang memanggil API tanpa field ini akan menerima error HTTP 400 Bad Request.`,
						remediation: 'Jadikan field bernilai opsional atau berikan default value di sisi server.'
					});
				}
			}

			// Check added optional fields
			for (const prop of Object.keys(schema2)) {
				if (!schema1[prop] && !req2.includes(prop)) {
					detected.push({
						path: `requestBody.properties.${prop}`,
						type: 'SAFE',
						category: 'New Optional Field',
						message: `Field baru '${prop}' bersifat opsional. Klien lama tetap berjalan normal tanpa interupsi.`,
						remediation: 'Aman untuk dirilis.'
					});
				}
			}

			// Header checks
			const h1 = v1.paths?.[p1]?.post?.parameters || [];
			const h2 = v2.paths?.[p2]?.post?.parameters || [];
			for (const param of h2) {
				const oldParam = h1.find((p: any) => p.name === param.name);
				if (param.required && (!oldParam || !oldParam.required)) {
					detected.push({
						path: `header.${param.name}`,
						type: 'BREAKING',
						category: 'Mandatory Header Added',
						message: `Header '${param.name}' sekarang wajib dikirimkan oleh klien.`,
						remediation: 'Berikan fallback default atau buat header opsional.'
					});
				}
			}

			// Calculate Score
			const breakingCount = detected.filter((d) => d.type === 'BREAKING').length;
			const dangerousCount = detected.filter((d) => d.type === 'DANGEROUS').length;

			if (breakingCount > 0) {
				semverRecommendation = 'MAJOR (v2.0.0)';
				compatibilityScore = Math.max(10, 100 - breakingCount * 25);
			} else if (dangerousCount > 0) {
				semverRecommendation = 'MINOR (v1.1.0)';
				compatibilityScore = 80;
			} else {
				semverRecommendation = 'PATCH / SAFE MINOR';
				compatibilityScore = 100;
			}

			issues = detected;
		} catch (err: any) {
			addToast(`Gagal mem-parsing spesifikasi JSON: ${err.message}`, 'error');
		}
	}

	$effect(() => {
		analyzeDiff();
	});
</script>

<svelte:head>
	<title>OpenAPI & API Breaking Change Diff Inspector | NextWork Tools</title>
</svelte:head>

<div class="api-diff-page">
	<!-- Top Navigation -->
	<header class="top-nav">
		<div class="nav-left">
			<a href="/tools/adr-generator" class="btn-back">← Kembali ke ADR Studio</a>
			<span class="tool-tag mono">API CONTRACT GUARDIAN</span>
		</div>
		<div class="nav-title">
			<span class="icon">⚡</span>
			<strong>OpenAPI & API Breaking Change Diff Inspector</strong>
		</div>
		<div class="nav-right">
			<span class="spec-pill mono">RFC 8594 / SemVer Compliant</span>
		</div>
	</header>

	<!-- Preset Scenario Bar -->
	<div class="scenario-bar">
		<span class="sc-lbl mono">PILIH SKENARIO PENGUJIAN:</span>
		{#each SCENARIOS as sc}
			<button
				type="button"
				class="btn-scenario mono"
				class:active={selectedScenario === sc.id}
				onclick={() => loadScenario(sc.id)}
			>
				{sc.name}
			</button>
		{/each}
	</div>

	<!-- Top Metric Summary Grid -->
	<div class="metrics-grid">
		<div class="metric-card">
			<span class="m-lbl mono">COMPATIBILITY SCORE</span>
			<strong
				class="m-val mono"
				class:text-green={compatibilityScore >= 90}
				class:text-amber={compatibilityScore >= 70 && compatibilityScore < 90}
				class:text-red={compatibilityScore < 70}
			>
				{compatibilityScore}%
			</strong>
			<span class="m-sub">{compatibilityScore < 70 ? 'High Risk of Client Outage' : 'Safe to Deploy'}</span>
		</div>

		<div class="metric-card">
			<span class="m-lbl mono">BREAKING CHANGES (P0)</span>
			<strong class="m-val mono text-red">
				{issues.filter((i) => i.type === 'BREAKING').length}
			</strong>
			<span class="m-sub">Menyebabkan request 4xx/5xx langsung</span>
		</div>

		<div class="metric-card">
			<span class="m-lbl mono">SAFE EXTENSIONS (P2)</span>
			<strong class="m-val mono text-green">
				{issues.filter((i) => i.type === 'SAFE').length}
			</strong>
			<span class="m-sub">Field opsional & penambahan aman</span>
		</div>

		<div class="metric-card">
			<span class="m-lbl mono">RECOMMENDED SEMVER BUMP</span>
			<strong class="m-val mono text-blue">{semverRecommendation}</strong>
			<span class="m-sub">Berdasarkan prinsip Semantic Versioning</span>
		</div>
	</div>

	<!-- Main Workspace: Dual Specs Editor & Diff Inspector -->
	<div class="workspace-grid">
		<!-- Left: Input V1 & V2 Editors -->
		<section class="spec-editor-col">
			<div class="editor-subpanel">
				<div class="panel-header">
					<span class="panel-tag mono text-blue">V1 (BASE CURRENT SPEC)</span>
					<span class="panel-meta mono">Production Active</span>
				</div>
				<textarea class="code-area mono" bind:value={specV1Input}></textarea>
			</div>

			<div class="editor-subpanel">
				<div class="panel-header">
					<span class="panel-tag mono text-amber">V2 (CANDIDATE SPEC)</span>
					<span class="panel-meta mono">Proposed Release</span>
				</div>
				<textarea class="code-area mono" bind:value={specV2Input}></textarea>
			</div>
		</section>

		<!-- Right: Detected Contract Breaking Issues List -->
		<section class="report-col">
			<div class="report-header">
				<h3 class="rep-title">🔍 Hasil Audit Kompatibilitas Mundur</h3>
				<button type="button" class="btn-rescan mono" onclick={analyzeDiff}>
					↻ Analisis Ulang
				</button>
			</div>

			<div class="issues-list">
				{#if issues.length === 0}
					<div class="empty-box mono">Tidak ditemukan perbedaan kontrak antar versi API.</div>
				{:else}
					{#each issues as issue}
						<div class="issue-card issue-{issue.type.toLowerCase()}">
							<div class="issue-top">
								<span class="badge-type mono badge-{issue.type.toLowerCase()}">{issue.type}</span>
								<strong class="issue-cat mono">{issue.category}</strong>
								<span class="issue-path mono">{issue.path}</span>
							</div>
							<p class="issue-msg">{issue.message}</p>
							<div class="issue-remed mono">
								<span class="rem-lbl">MITIGASI ARSITEK:</span> {issue.remediation}
							</div>
						</div>
					{/each}
				{/if}
			</div>

			<!-- Sunset / Deprecation Policy Reference -->
			<div class="policy-box">
				<h4 class="pol-title">📜 Kebijakan Deprecating API Standar Industri (RFC 8594)</h4>
				<p class="pol-desc">
					Jangan pernah menghapus field aktif tanpa masa transisi minimal 6 bulan. Kirimkan header <code>Deprecation: true</code> dan <code>Sunset: Wed, 25 Mar 2027 00:00:00 GMT</code> agar klien memiliki waktu untuk bermigrasi.
				</p>
			</div>
		</section>
	</div>
</div>

<style>
	.api-diff-page {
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

	.scenario-bar {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 1rem;
		overflow-x: auto;
		padding-bottom: 0.25rem;
	}

	.sc-lbl {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-scenario {
		background: #fff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-scenario.active {
		background: #1e3a5f;
		color: #fff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	.metrics-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 0.75rem;
		margin-bottom: 1.25rem;
	}

	.metric-card {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.m-lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.04em;
	}

	.m-val {
		font-size: 1.5rem;
		font-weight: 900;
		line-height: 1.1;
	}

	.m-sub {
		font-size: 0.72rem;
		color: #64748b;
	}

	.text-green { color: #2d7a4f; }
	.text-amber { color: #b8860b; }
	.text-red { color: #a63d40; }
	.text-blue { color: #1e3a5f; }

	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.25rem;
	}

	.spec-editor-col {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.editor-subpanel {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		height: 340px;
		overflow: hidden;
	}

	.panel-header {
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.5rem 0.85rem;
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.panel-tag {
		font-size: 0.75rem;
		font-weight: 800;
	}

	.panel-meta {
		font-size: 0.68rem;
		color: #64748b;
	}

	.code-area {
		flex: 1;
		background: #0f172a;
		color: #38bdf8;
		padding: 0.75rem;
		font-size: 0.78rem;
		line-height: 1.45;
		border: none;
		outline: none;
		resize: none;
	}

	.report-col {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		height: 695px;
		overflow: hidden;
	}

	.report-header {
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.rep-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.btn-rescan {
		background: #fff;
		border: 1px solid #ded8cc;
		font-size: 0.72rem;
		padding: 0.25rem 0.55rem;
		border-radius: 4px;
		color: #1e3a5f;
		font-weight: 700;
		cursor: pointer;
	}

	.issues-list {
		flex: 1;
		padding: 1rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.issue-card {
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.issue-breaking {
		border-left: 4px solid #a63d40;
		background: #fffbfb;
	}

	.issue-dangerous {
		border-left: 4px solid #b8860b;
		background: #fffdf9;
	}

	.issue-safe {
		border-left: 4px solid #2d7a4f;
		background: #f7fcf9;
	}

	.issue-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.badge-type {
		font-size: 0.65rem;
		font-weight: 900;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.badge-breaking { background: #fee2e2; color: #991b1b; }
	.badge-dangerous { background: #fef3c7; color: #92400e; }
	.badge-safe { background: #dcfce7; color: #166534; }

	.issue-cat {
		font-size: 0.8rem;
		color: #1e3a5f;
	}

	.issue-path {
		font-size: 0.72rem;
		color: #64748b;
		margin-left: auto;
	}

	.issue-msg {
		font-size: 0.8rem;
		color: #334155;
		margin: 0;
		line-height: 1.4;
	}

	.issue-remed {
		font-size: 0.72rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
		color: #475569;
	}

	.rem-lbl {
		font-weight: 800;
		color: #1e3a5f;
	}

	.policy-box {
		background: #f8f6f1;
		border-top: 1px solid #ded8cc;
		padding: 0.85rem 1rem;
	}

	.pol-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.3rem 0;
	}

	.pol-desc {
		font-size: 0.75rem;
		color: #475569;
		margin: 0;
		line-height: 1.4;
	}

	.empty-box {
		text-align: center;
		padding: 2rem;
		color: #64748b;
		font-size: 0.85rem;
	}

	.mono { font-family: 'Fira Code', monospace; }

	@media (max-width: 900px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
		.metrics-grid {
			grid-template-columns: repeat(2, 1fr);
		}
		.report-col {
			height: auto;
			min-height: 480px;
		}
	}
</style>
