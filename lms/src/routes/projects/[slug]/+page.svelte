<script lang="ts">
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { fade } from 'svelte/transition';
	import { goto } from '$app/navigation';
	import { toast } from '$lib/components/ui';
	import ProjectCopilot from '$lib/components/ProjectCopilot.svelte';
	import TerminalSimulator from '$lib/components/TerminalSimulator.svelte';
	import ArchitectureVisualizer from '$lib/components/ArchitectureVisualizer.svelte';
	import SolutionDiffInspector from '$lib/components/SolutionDiffInspector.svelte';

	let { data } = $props();
	let project = $derived(data.project);

	let currentStepIdx = $state(0);
	let completedSteps = $state<number[]>([]);
	let isCompleted = $state(false);
	let username = $state('builder');
	let isSubmitting = $state(false);
	let showTerminal = $state(false);
	let showDiffInspector = $state(false);
	let verificationStatus = $state<{ passed?: boolean; message?: string } | null>(null);

	// Verification inputs
	let verificationType = $state<'text' | 'link' | 'screenshot' | 'code'>('text');
	let proofText = $state('');
	let proofUrl = $state('');
	let proofCode = $state('');

	// Final completion inputs
	let finalReflection = $state('');
	let finalRepoUrl = $state('');
	let finalLiveUrl = $state('');
	let completingProject = $state(false);

	let activeStep = $derived(project.steps[currentStepIdx] || project.steps[0]);

	onMount(async () => {
		await loadProjectState();
	});

	async function loadProjectState() {
		if (!browser) return;
		try {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			const res = await fetch('/api/projects/universal', {
				headers: { 'x-device-id': deviceId },
			});
			if (res.ok) {
				const json = await res.json();
				if (json.success && json.data) {
					if (json.data.user?.username) {
						username = json.data.user.username;
					}
					const currentP = (json.data.projects || []).find((p: any) => p.slug === project.slug);
					if (currentP?.userProgress) {
						completedSteps = currentP.userProgress.completedSteps || [];
						isCompleted = currentP.userProgress.isCompleted || false;
						if (currentP.userProgress.currentStep > 0 && !isCompleted) {
							const stepNumber = currentP.userProgress.currentStep;
							const idx = project.steps.findIndex((s: any) => Number(s.id) === stepNumber);
							if (idx !== -1) currentStepIdx = idx;
						}
					}
				}
			}
		} catch (e) {
			console.error('Failed to load project state:', e);
		}
	}

	async function verifyCurrentStep() {
		if (!browser || isSubmitting) return;
		isSubmitting = true;
		verificationStatus = null;

		try {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			const res = await fetch(`/api/projects/${project.slug}/verify`, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					'x-device-id': deviceId,
				},
				body: JSON.stringify({
					stepId: activeStep.id,
					verificationType,
					proofText,
					proofUrl,
					code: proofCode,
				}),
			});

			const json = await res.json();
			if (json.success && json.passed) {
				verificationStatus = { passed: true, message: json.message };
				const stepNum = Number(activeStep.id);
				if (!completedSteps.includes(stepNum)) {
					completedSteps = [...completedSteps, stepNum];
				}
				if (json.data?.isCompleted) {
					isCompleted = true;
				} else if (currentStepIdx < project.steps.length - 1) {
					setTimeout(() => {
						currentStepIdx += 1;
						verificationStatus = null;
						proofText = '';
						proofUrl = '';
						proofCode = '';
					}, 1200);
				}
			} else {
				verificationStatus = {
					passed: false,
					message: json.message || json.error || 'Verifikasi belum terpenuhi. Silakan periksa kembali instruksi.',
				};
			}
		} catch (e: any) {
			verificationStatus = { passed: false, message: e.message || 'Terjadi kesalahan sistem' };
		} finally {
			isSubmitting = false;
		}
	}

	async function generateProofOfWork() {
		if (!browser || completingProject) return;
		completingProject = true;

		try {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			const res = await fetch(`/api/projects/${project.slug}/complete`, {
				method: 'POST',
				headers: {
					'Content-Type': 'application/json',
					'x-device-id': deviceId,
				},
				body: JSON.stringify({
					reflection: finalReflection,
					repoUrl: finalRepoUrl,
					liveUrl: finalLiveUrl,
				}),
			});

			const json = await res.json();
			if (json.success && json.data?.publicUrl) {
				goto(json.data.publicUrl);
			} else {
				toast.error(json.error || 'Gagal membuat dokumen portfolio.');
			}
		} catch (e: any) {
			toast.error('Error: ' + e.message);
		} finally {
			completingProject = false;
		}
	}

	function isStepDone(id: number | string) {
		return completedSteps.includes(Number(id));
	}
</script>

<svelte:head>
	<title>{project.title} - NextWork Hands-on Lab</title>
</svelte:head>

<div class="lab-runner-page">
	<!-- Top Navigation Bar -->
	<header class="lab-navbar">
		<div class="nav-breadcrumbs">
			<a href="/projects" class="back-link">← All Projects</a>
			<span class="sep">/</span>
			<span class="cat-crumb">{project.category}</span>
			<span class="sep">/</span>
			<span class="title-crumb">{project.title}</span>
		</div>
		<div class="nav-status">
			<span class="badge diff-{project.difficulty}">{project.difficulty}</span>
			<span class="badge time-badge">⏱ {project.timeEstimate}</span>
			<a href="/projects/{project.slug}/defense" class="btn-defense-link" title="Test architecture defense against AI board">
				🛡️ Defend Architecture
			</a>
			<a href="/projects/{project.slug}/fork" class="btn-fork-link" title="Fork and remix tech stack with AI">
				🔀 Fork & Remix
			</a>
			{#if isCompleted}
				<a href="/portfolio/{username}/docs/{project.slug}" class="btn-view-proof">
					📜 View Verified Proof
				</a>
			{/if}
		</div>
	</header>

	<!-- Project Overview Header -->
	<div class="project-header-panel">
		<div class="panel-main">
			<div class="category-tag">{project.category.toUpperCase()}</div>
			<h1 class="project-title">{project.title}</h1>
			<p class="project-summary">{project.description}</p>

			{#if project.scenario}
				<div class="scenario-card">
					<div class="scenario-title">🏢 Business Scenario & Context:</div>
					<p class="scenario-body">{project.scenario}</p>
				</div>
			{/if}

			{#if project.architectureDiag}
				<ArchitectureVisualizer
					diagramString={project.architectureDiag}
					category={project.category}
					techs={project.techs}
				/>
			{/if}

			<div class="tech-pills">
				{#each project.techs as tech}
					<span class="tech-pill">{tech}</span>
				{/each}
			</div>
		</div>

		<!-- Progress Snapshot Box -->
		<div class="progress-box">
			<div class="progress-label">Milestone Progress</div>
			<div class="progress-percent">
				{Math.round((completedSteps.length / project.steps.length) * 100)}%
			</div>
			<div class="progress-count">
				{completedSteps.length} of {project.steps.length} milestones verified
			</div>
			<div class="bar-outer">
				<div
					class="bar-inner"
					style="width: {(completedSteps.length / project.steps.length) * 100}%"
				></div>
			</div>
		</div>
	</div>

	<!-- Interactive Milestones Workspace -->
	<div class="workspace-grid">
		<!-- Left: Milestones Navigation List -->
		<aside class="milestones-sidebar">
			<div class="sidebar-header">
				<h3 class="sidebar-title">Milestone Roadmap</h3>
			</div>
			<div class="milestones-nav">
				{#each project.steps as step, idx}
					<button
						class="step-nav-btn"
						class:active={currentStepIdx === idx}
						class:done={isStepDone(step.id)}
						onclick={() => (currentStepIdx = idx)}
					>
						<div class="step-indicator">
							{#if isStepDone(step.id)}
								<span class="check-icon">✓</span>
							{:else}
								<span>{idx + 1}</span>
							{/if}
						</div>
						<div class="step-nav-info">
							<span class="step-nav-title">{step.title}</span>
							<span class="step-nav-sub">
								{isStepDone(step.id) ? 'Verified (+50 XP)' : `Milestone ${idx + 1}`}
							</span>
						</div>
					</button>
				{/each}
			</div>
		</aside>

		<!-- Right: Active Milestone Lab Instruction & Verification -->
		<main class="lab-main-pane">
			<div class="step-card">
				<div class="step-top-meta">
					<span class="step-tag">MILESTONE {currentStepIdx + 1} OF {project.steps.length}</span>
					{#if isStepDone(activeStep.id)}
						<span class="status-verified-badge">✅ Milestone Verified</span>
					{/if}
				</div>

				<h2 class="active-step-title">{activeStep.title}</h2>

				<div class="instruction-body">
					<p>{activeStep.instruction}</p>
				</div>

				{#if activeStep.expectedElements && activeStep.expectedElements.length > 0}
					<div class="deliverables-box">
						<div class="deliverables-title">🎯 Key Verification Criteria:</div>
						<ul class="deliverables-list">
							{#each activeStep.expectedElements as elem}
								<li><code>{elem}</code></li>
							{/each}
						</ul>
					</div>
				{/if}

				{#if activeStep.hint}
					<details class="hint-details">
						<summary class="hint-summary">💡 Need a hint or guidance?</summary>
						<p class="hint-content">{activeStep.hint}</p>
					</details>
				{/if}

				<!-- Verification Checkpoint Box -->
				<div class="verification-checkpoint">
					<div class="checkpoint-header">
						<h3 class="checkpoint-title">⚡ Verification Checkpoint</h3>
						<p class="checkpoint-desc">
							Kirimkan bukti implementasi Anda untuk memvalidasi milestone ini dan menghasilkan Proof of Work.
						</p>
					</div>

					<!-- Verification Mode Switcher -->
					<div class="verification-tabs">
						<button
							class="tab-btn"
							class:active={verificationType === 'text'}
							onclick={() => (verificationType = 'text')}
						>
							✍️ Technical Reflection
						</button>
						<button
							class="tab-btn"
							class:active={verificationType === 'link'}
							onclick={() => (verificationType = 'link')}
						>
							🔗 Repo / Live URL
						</button>
						<button
							class="tab-btn"
							class:active={verificationType === 'screenshot'}
							onclick={() => (verificationType = 'screenshot')}
						>
							📸 Screenshot Proof
						</button>
						<button
							class="tab-btn"
							class:active={verificationType === 'code'}
							onclick={() => (verificationType = 'code')}
						>
							💻 Code Snippet
						</button>
						<button
							type="button"
							class="tab-btn term-toggle-tab"
							class:active={showTerminal}
							onclick={() => (showTerminal = !showTerminal)}
						>
							⚡ Terminal Sandbox
						</button>
					</div>

					<!-- Form according to mode -->
					<div class="verification-form">
						{#if verificationType === 'text'}
							<label class="form-label" for="proof-text-input">
								Jelaskan arsitektur, konfigurasi, atau perintah yang Anda jalankan:
							</label>
							<textarea
								id="proof-text-input"
								bind:value={proofText}
								rows="4"
								placeholder="Tuliskan analisis teknis Anda (min 25 karakter)..."
								class="input-textarea"
							></textarea>
						{:else if verificationType === 'link'}
							<label class="form-label" for="proof-url-input">
								Tautan GitHub Repository, Commit, atau Live Deployment:
							</label>
							<input
								id="proof-url-input"
								type="url"
								bind:value={proofUrl}
								placeholder="https://github.com/username/repo atau https://app.example.com"
								class="input-text"
							/>
						{:else if verificationType === 'screenshot'}
							<label class="form-label" for="proof-screenshot-input">
								URL Gambar Bukti (Cloudinary, Imgur, S3, atau Direct Link):
							</label>
							<input
								id="proof-screenshot-input"
								type="url"
								bind:value={proofUrl}
								placeholder="https://i.imgur.com/... atau https://my-bucket.s3.../screenshot.png"
								class="input-text"
							/>
						{:else if verificationType === 'code'}
							<label class="form-label" for="proof-code-input">
								Paste cuplikan kode, file config YAML/JSON, atau script yang dibuat:
							</label>
							<textarea
								id="proof-code-input"
								bind:value={proofCode}
								rows="5"
								placeholder="Paste code or config here..."
								class="input-textarea font-mono"
							></textarea>
						{/if}

						{#if verificationStatus}
							<div
								class="status-banner"
								class:success={verificationStatus.passed}
								class:error={!verificationStatus.passed}
							>
								{verificationStatus.message}
							</div>
						{/if}

						<div class="verify-action-row">
							<button
								class="btn-verify"
								disabled={isSubmitting}
								onclick={verifyCurrentStep}
							>
								{isSubmitting ? 'Memverifikasi...' : 'Verify Milestone (+50 XP) →'}
							</button>
							<button
								type="button"
								class="btn-inspect-diff"
								onclick={() => (showDiffInspector = !showDiffInspector)}
							>
								{showDiffInspector ? '✕ Sembunyikan Diff' : '🔍 Compare Pattern'}
							</button>
						</div>
					</div>
				</div>

				{#if showDiffInspector}
					<div class="diff-inspector-wrapper" in:fade={{ duration: 150 }}>
						<SolutionDiffInspector
							stepTitle={activeStep?.title || 'Milestone'}
							instruction={activeStep?.instruction || ''}
							userCode={verificationType === 'code' ? proofCode : proofText}
							expectedElements={activeStep?.expectedElements || []}
							hint={activeStep?.hint || ''}
							starterCode={activeStep?.starterCode || ''}
							onApplySnippet={(snippet) => {
								if (verificationType === 'code') {
									proofCode = (proofCode ? proofCode + '\n' : '') + snippet;
								} else {
									proofText = (proofText ? proofText + '\n' : '') + snippet;
								}
							}}
						/>
					</div>
				{/if}

				{#if showTerminal}
					<div class="terminal-wrapper" in:fade={{ duration: 150 }}>
						<TerminalSimulator
							projectSlug={project.slug}
							projectTitle={project.title}
							techs={project.techs}
							onCopyOutput={(out) => {
								proofText = (proofText ? proofText + '\n\n' : '') + '```bash\n' + out + '\n```';
								verificationType = 'text';
							}}
						/>
					</div>
				{/if}

				<!-- All Steps Finished: Generate Proof of Work -->
				{#if completedSteps.length >= project.steps.length}
					<div class="completion-box" in:fade={{ duration: 200 }}>
						<div class="completion-badge">🏆 ALL MILESTONES COMPLETED!</div>
						<h3 class="completion-title">Hasilkan NextWork Proof of Work Document</h3>
						<p class="completion-desc">
							Selamat! Anda telah menyelesaikan seluruh arsitektur proyek. Hasilkan dokumen portofolio resmi terverifikasi untuk dibagikan ke LinkedIn, CV, atau rekruter.
						</p>

						<div class="final-form">
							<div class="form-group">
								<label for="final-repo-input">Repository URL (Opsional):</label>
								<input
									id="final-repo-input"
									type="url"
									bind:value={finalRepoUrl}
									placeholder="https://github.com/..."
									class="input-text"
								/>
							</div>
							<div class="form-group">
								<label for="final-live-input">Live Deployment URL (Opsional):</label>
								<input
									id="final-live-input"
									type="url"
									bind:value={finalLiveUrl}
									placeholder="https://..."
									class="input-text"
								/>
							</div>
							<div class="form-group">
								<label for="final-reflection-input">Learner Key Takeaways & Reflection:</label>
								<textarea
									id="final-reflection-input"
									bind:value={finalReflection}
									rows="3"
									placeholder="Apa tantangan terbesar dan wawasan utama yang Anda dapatkan saat membangun sistem ini?"
									class="input-textarea"
								></textarea>
							</div>

							<button
								class="btn-generate-portfolio"
								disabled={completingProject}
								onclick={generateProofOfWork}
							>
								{completingProject
									? 'Membuat Dokumen Portofolio...'
									: '🚀 Generate Proof of Work Document (+200 XP)'}
							</button>
						</div>
					</div>
				{/if}
			</div>
		</main>
	</div>
</div>

<ProjectCopilot
	projectSlug={project.slug}
	activeStepTitle={activeStep?.title}
	activeStepInstruction={activeStep?.instruction}
	activeStepId={activeStep?.id || (currentStepIdx + 1)}
	scenario={project.scenario || project.description}
/>

<style>
	.lab-runner-page {
		max-width: 1200px;
		margin: 0 auto;
		padding: 1.5rem 1.5rem 4rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	/* Navbar */
	.lab-navbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.nav-breadcrumbs {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.86rem;
		color: #718096;
	}

	.back-link {
		color: #1e3a5f;
		font-weight: 600;
		text-decoration: none;
	}

	.cat-crumb {
		text-transform: capitalize;
		font-weight: 500;
	}

	.title-crumb {
		color: #1a202c;
		font-weight: 600;
	}

	.nav-status {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.badge {
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.diff-beginner { background: #e6f4ea; color: #2d7a4f; }
	.diff-intermediate { background: #fef7e0; color: #b8860b; }
	.diff-advanced { background: #fce8e6; color: #a63d40; }

	.time-badge {
		background: #f0ece3;
		color: #4a5568;
	}

	.btn-view-proof {
		background: #2d7a4f;
		color: #ffffff;
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.btn-defense-link {
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		text-decoration: none;
		transition: background 0.15s;
	}

	.btn-defense-link:hover {
		background: #e9f0f8;
		border-color: #1e3a5f;
	}

	.btn-fork-link {
		background: #f8f6f1;
		color: #4a5568;
		border: 1px solid #ded8cc;
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		text-decoration: none;
		transition: background 0.15s;
	}

	.btn-fork-link:hover {
		background: #f1eee7;
		color: #1a202c;
	}

	/* Project Overview Panel */
	.project-header-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 2rem;
		display: grid;
		grid-template-columns: 1fr 240px;
		gap: 2rem;
	}

	.category-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.25rem;
	}

	.project-title {
		font-size: 1.65rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.project-summary {
		font-size: 0.95rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1rem;
	}

	.scenario-card {
		background: #f8f6f1;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem 1rem;
		border-radius: 0 4px 4px 0;
		margin-bottom: 1rem;
	}

	.scenario-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.scenario-body {
		font-size: 0.86rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0;
	}

	.architecture-card {
		background: #1a202c;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		margin-bottom: 1rem;
	}

	.arch-header {
		font-size: 0.75rem;
		font-weight: 700;
		color: #e2e8f0;
		margin-bottom: 0.35rem;
	}

	.arch-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
		color: #68d391;
		white-space: pre-wrap;
		line-height: 1.4;
	}

	.tech-pills {
		display: flex;
		gap: 0.35rem;
		flex-wrap: wrap;
	}

	.tech-pill {
		background: #f0ece3;
		color: #2d3748;
		font-size: 0.74rem;
		padding: 0.15rem 0.5rem;
		border-radius: 4px;
		font-weight: 500;
	}

	/* Progress Box */
	.progress-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		justify-content: center;
		align-items: center;
		text-align: center;
	}

	.progress-label {
		font-size: 0.75rem;
		font-weight: 600;
		color: #718096;
		text-transform: uppercase;
		margin-bottom: 0.25rem;
	}

	.progress-percent {
		font-size: 2.25rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
	}

	.progress-count {
		font-size: 0.78rem;
		color: #718096;
		margin-bottom: 0.75rem;
	}

	.bar-outer {
		width: 100%;
		height: 8px;
		background: #e2e8f0;
		border-radius: 4px;
		overflow: hidden;
	}

	.bar-inner {
		height: 100%;
		background: #2d7a4f;
		border-radius: 4px;
		transition: width 0.3s ease;
	}

	/* Workspace Grid */
	.workspace-grid {
		display: grid;
		grid-template-columns: 280px 1fr;
		gap: 1.5rem;
	}

	.milestones-sidebar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		height: fit-content;
	}

	.sidebar-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.milestones-nav {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.step-nav-btn {
		display: flex;
		align-items: flex-start;
		gap: 0.75rem;
		padding: 0.75rem;
		background: transparent;
		border: 1px solid transparent;
		border-radius: 6px;
		cursor: pointer;
		text-align: left;
		transition: all 0.15s ease;
	}

	.step-nav-btn:hover {
		background: #f8f6f1;
	}

	.step-nav-btn.active {
		background: #f8f6f1;
		border-color: #1e3a5f;
	}

	.step-indicator {
		width: 24px;
		height: 24px;
		border-radius: 50%;
		background: #e2e8f0;
		color: #4a5568;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.75rem;
		font-weight: 700;
		flex-shrink: 0;
	}

	.step-nav-btn.active .step-indicator {
		background: #1e3a5f;
		color: #ffffff;
	}

	.step-nav-btn.done .step-indicator {
		background: #2d7a4f;
		color: #ffffff;
	}

	.step-nav-info {
		display: flex;
		flex-direction: column;
	}

	.step-nav-title {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1a202c;
		line-height: 1.3;
	}

	.step-nav-sub {
		font-size: 0.72rem;
		color: #718096;
		margin-top: 0.15rem;
	}

	/* Main Lab Pane */
	.step-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 2rem;
	}

	.step-top-meta {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.step-tag {
		font-size: 0.72rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
	}

	.status-verified-badge {
		font-size: 0.78rem;
		font-weight: 600;
		color: #2d7a4f;
		background: #e6f4ea;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.active-step-title {
		font-size: 1.45rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
	}

	.instruction-body {
		font-size: 0.95rem;
		line-height: 1.6;
		color: #2d3748;
		margin-bottom: 1.5rem;
	}

	.deliverables-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		margin-bottom: 1.5rem;
	}

	.deliverables-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.5rem;
	}

	.deliverables-list {
		margin: 0;
		padding-left: 1.25rem;
		font-size: 0.85rem;
	}

	.deliverables-list li {
		margin-bottom: 0.25rem;
	}

	.hint-details {
		margin-bottom: 1.5rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.6rem 0.85rem;
		background: #fafaf8;
	}

	.hint-summary {
		font-size: 0.84rem;
		font-weight: 600;
		color: #b8860b;
		cursor: pointer;
	}

	.hint-content {
		font-size: 0.84rem;
		color: #4a5568;
		margin: 0.5rem 0 0;
		line-height: 1.45;
	}

	/* Verification Checkpoint */
	.verification-checkpoint {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-top: 2rem;
	}

	.checkpoint-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.checkpoint-desc {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0 0 1rem;
	}

	.verification-tabs {
		display: flex;
		gap: 0.4rem;
		margin-bottom: 1rem;
		flex-wrap: wrap;
	}

	.tab-btn {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.75rem;
		font-size: 0.82rem;
		font-weight: 500;
		color: #4a5568;
		cursor: pointer;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.tab-btn.term-toggle-tab {
		border-color: #38bdf8;
		color: #0369a1;
		background: #f0f9ff;
	}

	.tab-btn.term-toggle-tab.active {
		background: #0f172a;
		color: #38bdf8;
		border-color: #0f172a;
	}

	.terminal-wrapper {
		margin: 1.5rem 0;
	}

	.form-label {
		display: block;
		font-size: 0.84rem;
		font-weight: 600;
		color: #2d3748;
		margin-bottom: 0.4rem;
	}

	.input-textarea {
		width: 100%;
		padding: 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		font-size: 0.88rem;
		box-sizing: border-box;
		font-family: inherit;
		background: #ffffff;
	}

	.input-textarea.font-mono {
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
	}

	.input-text {
		width: 100%;
		padding: 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		font-size: 0.88rem;
		box-sizing: border-box;
		background: #ffffff;
	}

	.verify-action-row {
		margin-top: 1rem;
		display: flex;
		justify-content: flex-end;
		align-items: center;
		gap: 0.75rem;
		flex-wrap: wrap;
	}

	.btn-inspect-diff {
		background: #f8f6f1;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		padding: 0.65rem 1.1rem;
		border-radius: 6px;
		font-weight: 600;
		font-size: 0.88rem;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.btn-inspect-diff:hover {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #152942;
	}

	.diff-inspector-wrapper {
		margin-top: 1.25rem;
	}

	.btn-verify {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		padding: 0.65rem 1.25rem;
		border-radius: 6px;
		font-weight: 600;
		font-size: 0.88rem;
		cursor: pointer;
	}

	.btn-verify:hover:not(:disabled) {
		background: #152942;
	}

	.status-banner {
		padding: 0.65rem 0.85rem;
		border-radius: 6px;
		font-size: 0.84rem;
		margin-top: 0.75rem;
	}

	.status-banner.success {
		background: #e6f4ea;
		color: #2d7a4f;
		border: 1px solid #c6e7d2;
	}

	.status-banner.error {
		background: #fce8e6;
		color: #a63d40;
		border: 1px solid #fad2cf;
	}

	/* Completion Box */
	.completion-box {
		background: #e9f0f8;
		border: 2px solid #1e3a5f;
		border-radius: 8px;
		padding: 2rem;
		margin-top: 2rem;
	}

	.completion-badge {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.5rem;
	}

	.completion-title {
		font-size: 1.4rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.completion-desc {
		font-size: 0.92rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1.5rem;
	}

	.final-form {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.form-group label {
		display: block;
		font-size: 0.84rem;
		font-weight: 600;
		color: #2d3748;
		margin-bottom: 0.35rem;
	}

	.btn-generate-portfolio {
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		padding: 0.85rem 1.5rem;
		border-radius: 6px;
		font-size: 0.95rem;
		font-weight: 700;
		cursor: pointer;
		margin-top: 0.5rem;
	}

	@media (max-width: 860px) {
		.project-header-panel {
			grid-template-columns: 1fr;
		}
		.workspace-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
