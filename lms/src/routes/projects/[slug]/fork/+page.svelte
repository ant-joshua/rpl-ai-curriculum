<script lang="ts">
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let { data } = $props();
	let forkData = $state(data.forkData);
	let slug = $derived(data.slug);
	let project = $derived(forkData?.project);

	let targetStack = $state('Cloudflare Workers + D1 + R2');
	let customPrompt = $state('');
	let isForking = $state(false);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	const STACK_PRESETS = [
		{
			title: '⚡ Cloudflare Edge Stack',
			stack: 'Cloudflare Workers + D1 + R2 + Queues',
			desc: 'Deploy arsitektur serverless edge global dengan latency mendekati 0ms.',
		},
		{
			title: '🐹 Go Chi Microservices',
			stack: 'Go (Golang) + Chi Router + PostgreSQL + Docker',
			desc: 'Kompilasi native binary performa tinggi dengan concurrency goroutines.',
		},
		{
			title: '🐍 FastAPI Async Pipeline',
			stack: 'Python FastAPI + Redis + Celery + PostgreSQL',
			desc: 'Arsitektur async background worker untuk data processing & AI microservices.',
		},
		{
			title: '☸️ Kubernetes Cloud-Native',
			stack: 'Kubernetes + Docker + Helm + Prometheus',
			desc: 'Orkestrasi kontainer dengan automated scaling, service mesh, dan telemetry.',
		},
		{
			title: '🦀 Rust Axum Ultra-Fast',
			stack: 'Rust + Axum + Tokio + SQLite / Turso',
			desc: 'Memory-safe zero-overhead backend untuk reliability tingkat militer.',
		},
	];

	function selectPreset(preset: typeof STACK_PRESETS[0]) {
		targetStack = preset.stack;
	}

	async function submitFork() {
		if (!targetStack.trim()) {
			toast.error('Pilih atau ketik target teknologi terlebih dahulu.');
			return;
		}

		isForking = true;
		try {
			const res = await fetch(`/api/projects/${slug}/fork`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					targetStack,
					customPrompt,
				}),
			});

			const json = (await res.json()) as any;
			if (json.success && json.data) {
				toast.success(`Berhasil mem-fork proyek! Mengarahkan ke lab baru...`);
				setTimeout(() => {
					goto(json.data.projectUrl);
				}, 600);
			} else {
				toast.error(json.error || 'Gagal mem-fork proyek.');
				isForking = false;
			}
		} catch (e: any) {
			toast.error('Gagal terhubung ke AI Remixer.');
			isForking = false;
		}
	}
</script>

<svelte:head>
	<title>Fork & Remix — {project?.title || slug} | NextWork</title>
</svelte:head>

<div class="fork-page">
	<div class="nav-bar">
		<a href="/projects/{slug}" class="btn-back">← Kembali ke Proyek Asal</a>
		<div class="brand-tag">🔀 NEXTWORK STACK REMIXER</div>
	</div>

	{#if !forkData || !project}
		<div class="error-box">
			<h3>Proyek Tidak Ditemukan</h3>
			<p>Tidak dapat memuat detail proyek untuk di-fork.</p>
			<a href="/projects" class="btn-return">Kembali ke Daftar Proyek</a>
		</div>
	{:else}
		<header class="header">
			<div class="header-pre">REPLACE THE STACK, KEEP THE SCENARIO</div>
			<h1 class="page-title">Fork & Remix: {project.title}</h1>
			<p class="page-subtitle">
				AI kami akan mengubah seluruh milestone teknis, konfigurasi, dan blueprint arsitektur proyek ini ke stack teknologi pilihan Anda secara otomatis.
			</p>
		</header>

		<!-- Original Project Snapshot Card -->
		<div class="source-card">
			<div class="source-meta-row">
				<span class="source-label">PROYEK ASAL</span>
				<span class="fork-badge">🍴 {forkData.forkCount} kali di-fork</span>
			</div>
			<h2 class="source-title">{project.title}</h2>
			<p class="source-desc">{project.description}</p>
			<div class="source-techs">
				<span class="tech-label">Original Techs:</span>
				{#each project.techs as t}
					<span class="tech-tag">{t}</span>
				{/each}
			</div>
		</div>

		<!-- Remix Configuration Section -->
		<section class="remix-section">
			<h3 class="section-title">1. Pilih Preset Target Stack</h3>
			<div class="presets-grid">
				{#each STACK_PRESETS as preset}
					<button
						type="button"
						class="preset-card"
						class:selected={targetStack === preset.stack}
						onclick={() => selectPreset(preset)}
					>
						<div class="preset-title">{preset.title}</div>
						<div class="preset-stack">{preset.stack}</div>
						<div class="preset-desc">{preset.desc}</div>
					</button>
				{/each}
			</div>

			<h3 class="section-title mt-4">2. Atau Kustomisasi Target Stack Anda</h3>
			<div class="form-group">
				<label for="custom-stack-input">Target Technology Stack (Ketik bebas):</label>
				<input
					id="custom-stack-input"
					type="text"
					bind:value={targetStack}
					placeholder="Contoh: Elixir Phoenix + PostgreSQL + Tailwind"
					class="input-text"
				/>
			</div>

			<div class="form-group">
				<label for="custom-notes-input">Instruksi Tambahan untuk AI (Opsional):</label>
				<textarea
					id="custom-notes-input"
					bind:value={customPrompt}
					rows="3"
					placeholder="Contoh: Gunakan microservices architecture dengan message queue, atau fokus pada zero-downtime deployment..."
					class="textarea"
				></textarea>
			</div>

			<div class="action-footer">
				<button
					type="button"
					class="btn-fork-submit"
					disabled={isForking}
					onclick={submitFork}
				>
					{#if isForking}
						<span class="spinner">⏳</span> AI Sedang Mem-remix Arsitektur & Milestone...
					{:else}
						🔀 Fork & Buat Lab Remixed Sekarang →
					{/if}
				</button>
			</div>
		</section>
	{/if}
</div>

<style>
	.fork-page {
		max-width: 900px;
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
		margin-bottom: 2rem;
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

	.source-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem 1.5rem;
		margin-bottom: 2rem;
	}

	.source-meta-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.source-label {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		letter-spacing: 0.5px;
	}

	.fork-badge {
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
	}

	.source-title {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
	}

	.source-desc {
		font-size: 0.88rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 0.85rem;
	}

	.source-techs {
		display: flex;
		gap: 0.4rem;
		align-items: center;
		flex-wrap: wrap;
	}

	.tech-label {
		font-size: 0.75rem;
		font-weight: 600;
		color: #718096;
	}

	.tech-tag {
		background: #ffffff;
		border: 1px solid #ded8cc;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
	}

	.remix-section {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
	}

	.section-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.mt-4 {
		margin-top: 1.75rem;
	}

	.presets-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
		gap: 0.85rem;
	}

	.preset-card {
		text-align: left;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		cursor: pointer;
		transition: all 0.15s;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.preset-card:hover {
		border-color: #1e3a5f;
		background: #f0f4f8;
	}

	.preset-card.selected {
		border-color: #1e3a5f;
		background: #e9f0f8;
		box-shadow: 0 0 0 1px #1e3a5f;
	}

	.preset-title {
		font-size: 0.88rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.preset-stack {
		font-size: 0.78rem;
		font-weight: 600;
		color: #b8860b;
	}

	.preset-desc {
		font-size: 0.76rem;
		color: #718096;
		line-height: 1.35;
	}

	.form-group {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		margin-bottom: 1.25rem;
	}

	.form-group label {
		font-size: 0.82rem;
		font-weight: 600;
		color: #4a5568;
	}

	.input-text, .textarea {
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

	.input-text:focus, .textarea:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.action-footer {
		margin-top: 1.75rem;
		display: flex;
		justify-content: flex-end;
	}

	.btn-fork-submit {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.75rem 1.5rem;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
		display: flex;
		align-items: center;
		gap: 0.5rem;
		transition: background 0.15s;
	}

	.btn-fork-submit:hover:not(:disabled) {
		background: #142841;
	}

	.btn-fork-submit:disabled {
		opacity: 0.6;
		cursor: not-allowed;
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
