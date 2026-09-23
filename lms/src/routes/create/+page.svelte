<script lang="ts">
	import { goto } from '$app/navigation';
	import { fade } from 'svelte/transition';

	let prompt = $state('');
	let category = $state('universal');
	let difficulty = $state('intermediate');
	let timeEstimate = $state('1-2 jam');

	let isGenerating = $state(false);
	let generatedProject = $state<any>(null);
	let errorMessage = $state('');

	const promptSuggestions = [
		'Setup secure AWS S3 bucket with CloudFront CDN & OAC',
		'Build autonomous AI research agent with tool-calling in TypeScript',
		'Implement Zero-Trust JWT authentication with refresh token rotation',
		'Deploy Dockerized microservices with GitHub Actions automated CI/CD',
		'Design multi-AZ VPC architecture with public & private subnets',
		'Build embedded analytical dashboard using DuckDB and Parquet',
	];

	async function handleGenerate() {
		if (!prompt.trim() || isGenerating) return;
		isGenerating = true;
		errorMessage = '';
		generatedProject = null;

		try {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			const res = await fetch('/api/create/generate', {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					'x-device-id': deviceId,
				},
				body: JSON.stringify({
					prompt,
					category,
					difficulty,
					timeEstimate,
				}),
			});

			const json = await res.json();
			if (json.success && json.data) {
				generatedProject = json.data;
			} else {
				errorMessage = json.error || 'Gagal menghasilkan proyek. Silakan coba lagi.';
			}
		} catch (e: any) {
			errorMessage = e.message || 'Terjadi kesalahan koneksi AI.';
		} finally {
			isGenerating = false;
		}
	}
</script>

<svelte:head>
	<title>Create Project with AI - NextWork Studio</title>
</svelte:head>

<div class="create-page">
	<header class="create-header">
		<div class="badge-tag">AI PROJECT GENERATOR</div>
		<h1 class="page-title">What do you want to learn by building today?</h1>
		<p class="page-desc">
			Ketikkan topik, tools, atau arsitektur sistem apa saja. AI NextWork akan menyusun proyek hands-on lengkap dengan skenario bisnis nyata, diagram arsitektur, dan milestone verifikasi terstruktur.
		</p>
	</header>

	<div class="creator-container">
		<!-- Prompt Input Card -->
		<div class="prompt-card">
			<label class="input-label" for="project-prompt-input">
				Topik atau Ide Proyek yang Ingin Anda Bangun:
			</label>
			<textarea
				id="project-prompt-input"
				bind:value={prompt}
				rows="3"
				placeholder="Contoh: Belajar setup Prometheus dan Grafana untuk monitoring microservice SRE..."
				class="prompt-textarea"
			></textarea>

			<!-- Quick Prompt Chips -->
			<div class="suggestions-bar">
				<span class="suggestions-label">💡 Ide Cepat:</span>
				<div class="chips-row">
					{#each promptSuggestions as sugg}
						<button
							class="chip-btn"
							onclick={() => {
								prompt = sugg;
							}}
						>
							{sugg}
						</button>
					{/each}
				</div>
			</div>

			<!-- Options Grid -->
			<div class="options-grid">
				<div class="option-field">
					<label class="option-label" for="category-select">Kategori Bidang:</label>
					<select id="category-select" bind:value={category} class="select-box">
						<option value="universal">Universal / Lintas Disiplin</option>
						<option value="cloud">Cloud Architecture</option>
						<option value="cybersecurity">Cybersecurity & SecOps</option>
						<option value="ai">AI & Autonomous Agents</option>
						<option value="devops">DevOps & SRE</option>
						<option value="software">Software & Distributed Systems</option>
						<option value="data">Data Engineering</option>
					</select>
				</div>

				<div class="option-field">
					<label class="option-label" for="difficulty-select">Tingkat Kesulitan:</label>
					<select id="difficulty-select" bind:value={difficulty} class="select-box">
						<option value="beginner">Beginner (Dasar & Fundamental)</option>
						<option value="intermediate">Intermediate (Praktik Industri)</option>
						<option value="advanced">Advanced (Arsitektur Kompleks)</option>
					</select>
				</div>

				<div class="option-field">
					<label class="option-label" for="time-estimate-select">Estimasi Waktu:</label>
					<select id="time-estimate-select" bind:value={timeEstimate} class="select-box">
						<option value="45 menit">45 Menit (Sprint)</option>
						<option value="1-2 jam">1-2 Jam (Standar Lab)</option>
						<option value="3-4 jam">3-4 Jam (Deep Dive)</option>
					</select>
				</div>
			</div>

			{#if errorMessage}
				<div class="error-banner">{errorMessage}</div>
			{/if}

			<button
				class="btn-generate"
				disabled={isGenerating || !prompt.trim()}
				onclick={handleGenerate}
			>
				{#if isGenerating}
					<span>⏳ AI sedang merancang arsitektur & milestone proyek...</span>
				{:else}
					<span>✨ Generate Hands-on Project Blueprint</span>
				{/if}
			</button>
		</div>

		<!-- Result Blueprint Preview -->
		{#if generatedProject}
			<div class="result-card" in:fade={{ duration: 200 }}>
				<div class="result-badge">🎉 PROJECT BLUEPRINT READY!</div>
				<h2 class="result-title">{generatedProject.title}</h2>
				<p class="result-desc">{generatedProject.description}</p>

				{#if generatedProject.scenario}
					<div class="scenario-box">
						<strong>Business Scenario:</strong>
						<p>{generatedProject.scenario}</p>
					</div>
				{/if}

				{#if generatedProject.architectureDiag}
					<div class="arch-box">
						<strong>Architecture Blueprint:</strong>
						<pre>{generatedProject.architectureDiag}</pre>
					</div>
				{/if}

				<div class="steps-preview-box">
					<strong>Structured Milestones ({generatedProject.steps?.length || 0} steps):</strong>
					<ol class="steps-preview-list">
						{#each generatedProject.steps || [] as step}
							<li>
								<strong>{step.title}</strong>
								<span class="step-short-desc"> - {step.instruction?.slice(0, 100)}...</span>
							</li>
						{/each}
					</ol>
				</div>

				<div class="result-actions">
					<button
						class="btn-launch-lab"
						onclick={() => goto(generatedProject.url || `/projects/${generatedProject.slug}`)}
					>
						🚀 Launch Interactive Lab Now →
					</button>
				</div>
			</div>
		{/if}
	</div>
</div>

<style>
	.create-page {
		max-width: 960px;
		margin: 0 auto;
		padding: 2.5rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.create-header {
		text-align: center;
		margin-bottom: 2.5rem;
	}

	.badge-tag {
		display: inline-block;
		font-size: 0.76rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #e9f0f8;
		padding: 0.25rem 0.65rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
		margin-bottom: 0.75rem;
	}

	.page-title {
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.75rem;
		line-height: 1.25;
	}

	.page-desc {
		font-size: 1rem;
		color: #4a5568;
		max-width: 700px;
		margin: 0 auto;
		line-height: 1.55;
	}

	.creator-container {
		display: flex;
		flex-direction: column;
		gap: 2rem;
	}

	.prompt-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2rem;
	}

	.input-label {
		display: block;
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.prompt-textarea {
		width: 100%;
		padding: 0.85rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		font-size: 0.95rem;
		box-sizing: border-box;
		font-family: inherit;
		line-height: 1.5;
		margin-bottom: 1rem;
	}

	.prompt-textarea:focus {
		outline: none;
		border-color: #1e3a5f;
	}

	.suggestions-bar {
		margin-bottom: 1.5rem;
	}

	.suggestions-label {
		display: block;
		font-size: 0.78rem;
		font-weight: 600;
		color: #718096;
		margin-bottom: 0.4rem;
	}

	.chips-row {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.chip-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 20px;
		padding: 0.35rem 0.75rem;
		font-size: 0.78rem;
		color: #4a5568;
		cursor: pointer;
		text-align: left;
		transition: all 0.15s ease;
	}

	.chip-btn:hover {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.options-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1rem;
		margin-bottom: 1.75rem;
	}

	.option-label {
		display: block;
		font-size: 0.82rem;
		font-weight: 600;
		color: #2d3748;
		margin-bottom: 0.35rem;
	}

	.select-box {
		width: 100%;
		padding: 0.6rem 0.75rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		font-size: 0.88rem;
		background: #ffffff;
		color: #1a202c;
	}

	.btn-generate {
		width: 100%;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		padding: 0.95rem;
		border-radius: 6px;
		font-size: 1rem;
		font-weight: 700;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-generate:hover:not(:disabled) {
		background: #152942;
	}

	.btn-generate:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.error-banner {
		background: #fce8e6;
		color: #a63d40;
		padding: 0.75rem 1rem;
		border-radius: 6px;
		font-size: 0.88rem;
		margin-bottom: 1rem;
	}

	/* Result Card */
	.result-card {
		background: #ffffff;
		border: 2px solid #2d7a4f;
		border-radius: 8px;
		padding: 2rem;
	}

	.result-badge {
		font-size: 0.78rem;
		font-weight: 800;
		color: #2d7a4f;
		letter-spacing: 0.05em;
		margin-bottom: 0.4rem;
	}

	.result-title {
		font-size: 1.55rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.result-desc {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1.25rem;
	}

	.scenario-box {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem 1rem;
		border-radius: 0 4px 4px 0;
		margin-bottom: 1rem;
		font-size: 0.88rem;
	}

	.scenario-box p {
		margin: 0.25rem 0 0;
		color: #4a5568;
	}

	.arch-box {
		background: #1a202c;
		padding: 0.75rem 1rem;
		border-radius: 6px;
		margin-bottom: 1rem;
		font-size: 0.85rem;
		color: #e2e8f0;
	}

	.arch-box pre {
		margin: 0.35rem 0 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
		color: #68d391;
	}

	.steps-preview-box {
		margin-bottom: 1.5rem;
		font-size: 0.88rem;
	}

	.steps-preview-list {
		margin: 0.5rem 0 0;
		padding-left: 1.25rem;
	}

	.steps-preview-list li {
		margin-bottom: 0.4rem;
	}

	.step-short-desc {
		color: #718096;
		font-size: 0.82rem;
	}

	.btn-launch-lab {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		padding: 0.85rem 1.5rem;
		border-radius: 6px;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
	}

	@media (max-width: 768px) {
		.options-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
