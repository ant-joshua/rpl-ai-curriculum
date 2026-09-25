<script lang="ts">
	import { t } from '$lib/stores/i18n';
	import { projectsStore, type Project, type Step } from '$lib/stores/projects.svelte';
	import { browser } from '$app/environment';
	import CodeSandbox from '$lib/components/CodeSandbox.svelte';
	import ServerPreview from '$lib/components/ServerPreview.svelte';
	import CodeEditor from '$lib/components/CodeEditor.svelte';
	import { auth } from '$lib/stores/auth.svelte';
	import { addToast } from '$lib/stores/toast.svelte';
	import { Button, ConfirmDialog } from '$lib/components/ui';
	import { useConfirmDialog } from '$lib/composables';
	import SolutionDiffInspector from '$lib/components/SolutionDiffInspector.svelte';
	import ArchitectureVisualizer from '$lib/components/ArchitectureVisualizer.svelte';

	let { data } = $props();
	let project = $state<any>(data.project);
	let currentStepIdx = $state(0);
	let code = $state('');
	let showHint = $state(false);
	let showDiff = $state(false);
	let showAiMentor = $state(false);
	let aiQuery = $state('');
	let aiLoading = $state(false);
	let aiGuidance = $state<{
		explanation: string;
		clues?: string[];
		guidingQuestions?: string[];
		relevantDocs?: string;
	} | null>(null);
	let verifyResult = $state<{passed: boolean; checks: any[]; message: string} | null>(null);
	let activeTab = $state<'code' | 'preview' | 'architecture'>('code');
	let mobileTab = $state<'instructions' | 'code' | 'preview'>('instructions');
	let verifying = $state(false);
	let saving = $state(false);
	let completedSteps = $state<number[]>([]);
	let projectCompleted = $state(false);
	let loading = $state(true);
	let error = $state<string | null>(null);

	const browserPreviewProjects = ['portfolio-site', 'interactive-quiz', 'component-gallery', 'fullstack-blog'];
	let isBrowserProject = $derived(browserPreviewProjects.includes(project?.slug));
	let editorLang = $derived.by(() => {
		const techs = project?.techs || [];
		if (techs.some((t: string) => /html/i.test(t))) return 'html';
		if (techs.some((t: string) => /typescript|ts/i.test(t))) return 'typescript';
		if (techs.some((t: string) => /javascript|js/i.test(t))) return 'javascript';
		if (techs.some((t: string) => /css/i.test(t))) return 'css';
		return 'html';
	});

	$effect(() => {
		if (browser) loadProgress();
	});

	async function loadProgress() {
		if (!project || !browser) {
			if (!project) error = 'Project tidak ditemukan.';
			loading = false;
			return;
		}
		loading = true;
		error = null;
		try {
			await projectsStore.loadProgress(project.slug);
			const p = projectsStore.progress;
			if (p) {
				completedSteps = p.completedSteps || [];
				if (p.completed) projectCompleted = true;
				let stepToLoad = 0;
				for (let i = 0; i < project.steps.length; i++) {
					if (!completedSteps.includes(project.steps[i].id)) {
						stepToLoad = i;
						break;
					}
				}
				currentStepIdx = stepToLoad;
				code = project.steps[stepToLoad]?.starterCode || '';
				if (p.codeState && p.codeState[project.steps[stepToLoad]?.id]) {
					code = p.codeState[project.steps[stepToLoad].id];
				}
			}
		} catch (e) {
			console.error('Failed to load progress:', e);
			error = 'Gagal memuat progress. Coba refresh halaman.';
		} finally {
			loading = false;
		}
	}

	let currentStep = $derived(project?.steps[currentStepIdx] || null);
	let totalSteps = $derived(project?.steps.length || 0);
	let progressPct = $derived(totalSteps > 0 ? Math.round((completedSteps.length / totalSteps) * 100) : 0);

	function goToStep(index: number) {
		if (index < 0 || index >= totalSteps) return;
		currentStepIdx = index;
		const step = project.steps[index];
		const savedCode = projectsStore.progress.codeState?.[step.id];
		code = savedCode || step.starterCode || '';
		verifyResult = null;
		showHint = false;
		showDiff = false;
		showAiMentor = false;
		aiGuidance = null;
		activeTab = 'code';
	}

	function getAuthHeaders(): Record<string, string> {
		const headers: Record<string, string> = { 'Content-Type': 'application/json' };
		if (auth.authToken) {
			headers['Authorization'] = `Bearer ${auth.authToken}`;
		} else {
			const deviceId = localStorage.getItem('device_id') || 'anonymous';
			headers['x-device-id'] = deviceId;
		}
		return headers;
	}

	async function askAiMentor() {
		if (!currentStep) return;
		aiLoading = true;
		try {
			const res = await fetch(`/api/projects/${project.slug}/ask-ai`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					stepTitle: currentStep.title,
					stepInstructions: currentStep.instruction,
					userCode: code,
					question: aiQuery.trim() || undefined,
					lang: editorLang
				})
			});
			const json = await res.json();
			if (json.success && json.data) {
				aiGuidance = json.data;
			} else {
				addToast('AI Mentor gagal memberikan respon.', 'error');
			}
		} catch {
			addToast('Network error menghubungi AI Mentor.', 'error');
		} finally {
			aiLoading = false;
		}
	}

	async function verifyStep() {
		if (!currentStep) return;
		verifying = true;
		try {
			const res = await fetch(`/api/project/${project.slug}/verify`, {
				method: 'POST',
				headers: getAuthHeaders(),
				body: JSON.stringify({ code, stepId: currentStep.id }),
			});
			verifyResult = await res.json();
			if (verifyResult.passed) {
				addToast('Verifikasi berhasil!', 'success');
			} else {
				addToast(verifyResult.message || 'Verifikasi gagal. Coba lagi.', 'error');
			}
		} catch {
			verifyResult = { passed: false, checks: [], message: 'Gagal verifikasi. Coba lagi.' };
			addToast('Gagal verifikasi. Coba lagi.', 'error');
		} finally {
			verifying = false;
		}
	}

	async function saveProgress() {
		if (!project || !browser) return;
		saving = true;
		projectsStore.saveCode(currentStep.id, code);
		try {
			await fetch(`/api/project/${project.slug}/progress`, {
				method: 'POST',
				headers: getAuthHeaders(),
				body: JSON.stringify({
					current_step: currentStep.id,
					completed_steps: completedSteps,
					code_state: projectsStore.progress.codeState,
				}),
			});
			addToast('Progress tersimpan', 'success');
		} catch {
			addToast('Gagal menyimpan progress', 'error');
		} finally {
			saving = false;
		}
	}

	let autoSaveTimer: ReturnType<typeof setTimeout> | undefined;

	async function completeStep() {
		if (!project) return;
		const ok = await projectsStore.completeStep(project.slug, currentStep.id);
		if (ok) {
			if (!completedSteps.includes(currentStep.id)) {
				completedSteps = [...completedSteps, currentStep.id];
			}
			projectsStore.saveCode(currentStep.id, code);
			await saveProgress();
			if (currentStepIdx < totalSteps - 1) {
				addToast('Langkah selesai!', 'success');
				goToStep(currentStepIdx + 1);
			} else {
				projectCompleted = true;
				const gam = (await import('$lib/stores/gamification.svelte')).gamification;
				gam.addXp(50);
				addToast(`🎉 Project "${project.title}" selesai! +50 XP`, 'success');
			}
		} else {
			addToast('Gagal menyelesaikan langkah', 'error');
		}
	}

	const resetConfirm = useConfirmDialog({
		title: 'Reset Progress Project?',
		message: 'Reset semua progress project ini? Anda akan mengulang dari langkah pertama.',
		confirmText: '🔄 Reset Progress',
		variant: 'danger',
		onConfirm: async () => {
			if (!project) return;
			completedSteps = [];
			projectCompleted = false;
			currentStepIdx = 0;
			code = project.steps[0]?.starterCode || '';
			verifyResult = null;
			showHint = false;
			await fetch(`/api/project/${project.slug}/progress`, {
				method: 'POST',
				headers: getAuthHeaders(),
				body: JSON.stringify({ current_step: 0, completed_steps: [], code_state: {} }),
			});
			addToast('Progress berhasil direset', 'info');
		}
	});
</script>

<svelte:head>
	<title>Studio: {project?.title} - RPL AI LMS</title>
</svelte:head>

<div class="workspace">
	<div class="workspace-header">
		<div class="header-left">
			<a href="/projects/{project?.slug}" class="back-link">←</a>
			<span class="project-title">{project?.title}</span>
			<span class="step-counter">Langkah {currentStepIdx + 1}/{totalSteps}</span>
		</div>
		<div class="header-center">
			<div class="progress-steps">
				{#each project?.steps || [] as step, i}
					<Button
						variant="ghost"
						size="sm"
						class="step-dot{i === currentStepIdx ? ' active' : ''}{completedSteps.includes(step.id) ? ' done' : ''}{i > currentStepIdx ? ' future' : ''}"
						onclick={() => goToStep(i)}
						title={step.title}
					>{i + 1}</Button>
				{/each}
			</div>
		</div>
		<div class="header-right">
			<span class="progress-pct">{progressPct}%</span>
			<Button variant="ghost" size="sm" class="reset-btn" onclick={() => resetConfirm.ask(project)} title="Reset progress">🔄</Button>
		</div>
	</div>

	<div class="progress-bar-track">
		<div class="progress-bar-fill" style="width: {progressPct}%"></div>
	</div>

	{#if loading}
		<div class="workspace-loading">
			<div class="loading-skeleton">
				<div class="skeleton-block skeleton-title"></div>
				<div class="skeleton-block skeleton-line skeleton-line--short"></div>
				<div class="skeleton-block skeleton-line"></div>
				<div class="skeleton-block skeleton-line"></div>
				<div class="skeleton-block skeleton-line skeleton-line--medium"></div>
				<div class="skeleton-block skeleton-editor"></div>
			</div>
			<p class="loading-text">Memuat studio...</p>
		</div>
	{:else if error}
		<div class="workspace-error">
			<span class="error-icon">❌</span>
			<h2>Gagal Memuat Project</h2>
			<p>{error}</p>
			<Button variant="primary" onclick={() => loadProgress()}>🔄 Coba Lagi</Button>
			<a href="/projects" class="action-btn secondary">← Kembali ke Project Studio</a>
		</div>
	{:else if projectCompleted}
		<div class="completed-banner">
			<h2>🎉 Selamat! Kamu menyelesaikan {project.title}!</h2>
			<p>+50 XP telah diberikan.</p>
			<div class="completed-actions">
				<a href="/projects" class="action-btn">← Kembali ke Project Studio</a>
				<Button variant="secondary" onclick={() => resetConfirm.ask(project)}>🔄 Ulangi Project</Button>
			</div>
		</div>
	{:else}
		<div class="workspace-body">
			<!-- Mobile tab bar (hidden on desktop) -->
			<div class="mobile-tab-bar">
				<Button
					variant="ghost"
					size="sm"
					class="mobile-tab{mobileTab === 'instructions' ? ' active' : ''}"
					onclick={() => (mobileTab = 'instructions')}
				>📝 Instruksi</Button>
				<Button
					variant="ghost"
					size="sm"
					class="mobile-tab{mobileTab === 'code' ? ' active' : ''}"
					onclick={() => { mobileTab = 'code'; activeTab = 'code'; }}
				>✏️ Code</Button>
				<Button
					variant="ghost"
					size="sm"
					class="mobile-tab{mobileTab === 'preview' ? ' active' : ''}"
					onclick={() => { mobileTab = 'preview'; activeTab = 'preview'; }}
				>👁️ Preview</Button>
			</div>

			<div class="instruction-panel" class:mobile-show={mobileTab === 'instructions'}>
				<div class="step-header">
					<span class="step-badge">Langkah {currentStep.id}/{totalSteps}</span>
					<h2>{currentStep.title}</h2>
				</div>
				<div class="instruction-content">
					{currentStep.instruction}
				</div>
				{#if showHint}
					<div class="hint-box">
						<strong>💡 Petunjuk:</strong>
						<p>{currentStep.hint}</p>
					</div>
				{/if}
				<div class="hints-actions-row">
					<Button variant="outline" size="sm" class="hint-btn" onclick={() => (showHint = !showHint)}>
						{showHint ? '🙈 Sembunyikan' : '💡 Petunjuk'}
					</Button>
					<Button variant="outline" size="sm" class="diff-btn" onclick={() => (showDiff = !showDiff)}>
						{showDiff ? '✕ Tutup Diff' : '🔍 Pattern Diff'}
					</Button>
					<Button variant="outline" size="sm" class="ai-mentor-btn" onclick={() => (showAiMentor = !showAiMentor)}>
						{showAiMentor ? '✕ Tutup AI Mentor' : '🤖 Tanya AI Mentor'}
					</Button>
				</div>

				{#if showAiMentor}
					<div class="ai-mentor-panel">
						<div class="mentor-header">
							<span class="mentor-badge">SOCRATIC AI CO-PILOT</span>
							<span class="mentor-title">Tanya Mentor Arsitektur &amp; Koding</span>
						</div>
						<p class="mentor-desc">
							Mentor akan membantu menelusuri logika dan debugging tanpa langsung membocorkan jawaban kode.
						</p>

						<div class="mentor-input-row">
							<input
								type="text"
								bind:value={aiQuery}
								onkeydown={(e) => e.key === 'Enter' && askAiMentor()}
								placeholder="Tanya hal spesifik (cth: kenapa return value undefined?)..."
								class="mentor-input"
							/>
							<Button size="sm" class="mentor-send-btn" onclick={askAiMentor} disabled={aiLoading} loading={aiLoading}>
								{aiLoading ? 'Menganalisis...' : 'Kirim'}
							</Button>
						</div>

						{#if aiGuidance}
							<div class="mentor-guidance">
								<div class="guidance-explanation">
									<strong>💡 Panduan Logika:</strong>
									<p>{aiGuidance.explanation}</p>
								</div>

								{#if aiGuidance.clues && aiGuidance.clues.length > 0}
									<div class="guidance-clues">
										<strong>🔍 Clues &amp; Syntax Pointers:</strong>
										<ul>
											{#each aiGuidance.clues as clue}
												<li>{clue}</li>
											{/each}
										</ul>
									</div>
								{/if}

								{#if aiGuidance.guidingQuestions && aiGuidance.guidingQuestions.length > 0}
									<div class="guidance-questions">
										<strong>🤔 Pertanyaan Pemicu:</strong>
										<ul>
											{#each aiGuidance.guidingQuestions as q}
												<li>{q}</li>
											{/each}
										</ul>
									</div>
								{/if}

								{#if aiGuidance.relevantDocs}
									<div class="guidance-docs">
										📚 Rekomendasi konsep: <code>{aiGuidance.relevantDocs}</code>
									</div>
								{/if}
							</div>
						{/if}
					</div>
				{/if}

				{#if showDiff}
					<SolutionDiffInspector
						stepTitle={currentStep.title}
						instruction={currentStep.instruction}
						userCode={code}
						expectedElements={currentStep.expectedElements || []}
						hint={currentStep.hint}
						starterCode={currentStep.starterCode}
						onApplySnippet={(snippet) => {
							code = (code ? code + '\n' : '') + snippet;
						}}
					/>
				{/if}

				<div class="mobile-verify-row">
					<Button variant="outline" size="sm" class="verify-btn" onclick={verifyStep} disabled={verifying || !code.trim()} loading={verifying}>
						{verifying ? 'Mengecek...' : '✅ Verifikasi'}
					</Button>
				</div>
			</div>

			<div class="code-panel" class:mobile-show={mobileTab === 'code' || mobileTab === 'preview'}>
				<div class="panel-tabs">
					<Button
						variant="ghost"
						size="sm"
						class="panel-tab{activeTab === 'code' ? ' active' : ''}"
						onclick={() => (activeTab = 'code')}
					>✏️ Editor</Button>
					<Button
						variant="ghost"
						size="sm"
						class="panel-tab{activeTab === 'preview' ? ' active' : ''}"
						onclick={() => (activeTab = 'preview')}
					>👁️ Preview</Button>
					<Button
						variant="ghost"
						size="sm"
						class="panel-tab{activeTab === 'architecture' ? ' active' : ''}"
						onclick={() => (activeTab = 'architecture')}
					>📐 Topology</Button>
				</div>

				<div class="panel-content">
					{#if activeTab === 'code'}
						<CodeEditor
							bind:value={code}
							lang={editorLang}
							onchange={(v) => {
								code = v;
								projectsStore.saveCode(currentStep.id, v);
								clearTimeout(autoSaveTimer);
								autoSaveTimer = setTimeout(saveProgress, 2000);
							}}
						/>
					{:else if activeTab === 'preview'}
						{#if isBrowserProject}
							<CodeSandbox bind:code />
						{:else}
							<ServerPreview
								projectSlug={project?.slug}
								techs={project?.techs}
								stepTitle={currentStep?.title}
								stepInstruction={currentStep?.instruction}
								starterCode={code}
							/>
						{/if}
					{:else if activeTab === 'architecture'}
						<div class="workspace-arch-wrapper">
							<div class="arch-top-bar">
								<span class="arch-badge">⚡ LIVE SYSTEM DESIGN TOPOLOGY</span>
								<a href="/whiteboard" target="_blank" rel="noopener noreferrer" class="btn-open-whiteboard">
									Buka Full Whiteboard ↗
								</a>
							</div>
							<ArchitectureVisualizer
								diagramString={project?.architectureDiag}
								category={project?.category}
								techs={project?.techs || []}
							/>
						</div>
					{/if}
				</div>
			</div>
		</div>

		<div class="workspace-footer">
			<div class="footer-left">
				{#if verifyResult}
					<div class="verify-result" class:passed={verifyResult.passed} class:failed={!verifyResult.passed}>
						<span class="verify-icon">{verifyResult.passed ? '✅' : '❌'}</span>
						<span>{verifyResult.message}</span>
					</div>
				{/if}
				<span class="save-status">{saving ? 'Menyimpan...' : ''}</span>
			</div>
			<div class="footer-actions">
				<Button variant="outline" size="sm" class="verify-btn" onclick={verifyStep} disabled={verifying || !code.trim()} loading={verifying}>
					{verifying ? 'Mengecek...' : '✅ Verifikasi'}
				</Button>
				<Button
					variant="primary"
					class="next-btn"
					onclick={completeStep}
					disabled={!verifyResult?.passed}
				>
					{currentStepIdx < totalSteps - 1 ? '➡️ Langkah Selanjutnya' : '🏁 Selesaikan Project'}
				</Button>
			</div>
		</div>
	{/if}
</div>

<ConfirmDialog {...resetConfirm.dialogProps} />

<style>
	.workspace {
		display: flex;
		flex-direction: column;
		height: 100dvh;
		background: var(--bg);
		overflow: hidden;
	}
	.workspace-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 0.75rem 1rem;
		background: var(--surface);
		border-bottom: 1px solid var(--border);
		gap: 1rem;
	}
	.header-left { display: flex; align-items: center; gap: 0.75rem; }
	.back-link { color: var(--accent); text-decoration: none; font-size: 1.2rem; }
	.project-title { font-weight: 600; font-size: 0.95rem; }
	.step-counter { color: var(--muted); font-size: 0.85rem; }
	.header-center { flex: 1; display: flex; justify-content: center; }
	.progress-steps { display: flex; gap: 4px; }
	.step-dot {
		width: 28px; height: 28px; border-radius: 50%;
		border: 2px solid var(--border); background: var(--surface);
		color: var(--muted); font-size: 0.75rem; font-weight: 600;
		cursor: pointer; transition: all 0.15s;
		display: flex; align-items: center; justify-content: center;
	}
	.step-dot.active { border-color: var(--accent); background: var(--accent); color: white; }
	.step-dot.done { border-color: var(--success); background: var(--success); color: var(--success); }
	.step-dot.future { opacity: 0.5; }
	.step-dot:hover { opacity: 1; }
	.header-right { display: flex; align-items: center; gap: 0.5rem; }
	.progress-pct { font-size: 0.85rem; color: var(--muted); font-weight: 600; }
	.reset-btn { background: none; border: none; cursor: pointer; font-size: 1rem; color: var(--muted); padding: 0.25rem; border-radius: 4px; }
	.reset-btn:hover { background: var(--hover); }
	.progress-bar-track { height: 3px; background: var(--border); }
	.progress-bar-fill { height: 100%; background: var(--accent); transition: width 0.3s; }

	.workspace-loading {
		flex: 1; display: flex; flex-direction: column;
		align-items: center; justify-content: center;
		padding: 3rem 2rem; gap: 1.5rem;
	}
	.loading-skeleton { width: 100%; max-width: 600px; display: flex; flex-direction: column; gap: 0.75rem; }
	.skeleton-block {
		background: var(--surface);
		background-size: 200% 100%; animation: shimmer 1.5s ease-in-out infinite; border-radius: 6px;
	}
	@keyframes shimmer {
		0% { background-position: 200% 0; }
		100% { background-position: -200% 0; }
	}
	.skeleton-title { height: 22px; width: 60%; }
	.skeleton-line { height: 14px; width: 100%; }
	.skeleton-line--short { width: 40%; }
	.skeleton-line--medium { width: 75%; }
	.skeleton-editor { height: 200px; width: 100%; border-radius: 8px; margin-top: 0.5rem; }
	.loading-text { color: var(--muted); font-size: 0.9rem; }

	.workspace-error {
		flex: 1; display: flex; flex-direction: column;
		align-items: center; justify-content: center;
		padding: 4rem 2rem; text-align: center; gap: 1rem;
	}
	.error-icon { font-size: 3rem; }
	.workspace-error h2 { font-size: 1.3rem; }
	.workspace-error p { color: var(--text-secondary); max-width: 400px; }
	.workspace-error .action-btn {
		background: var(--accent); color: white; border: none; border-radius: 8px;
		padding: 0.75rem 1.5rem; font-size: 0.95rem; font-weight: 600; cursor: pointer;
		text-decoration: none; display: inline-block;
	}
	.workspace-error .action-btn.secondary { background: var(--surface); color: var(--text); border: 1px solid var(--border); }
	.workspace-error .action-btn:hover { opacity: 0.9; }

	.completed-banner {
		display: flex; flex-direction: column; align-items: center; justify-content: center;
		padding: 4rem 2rem; text-align: center; gap: 1rem; flex: 1;
	}
	.completed-banner h2 { font-size: 1.5rem; }
	.completed-banner p { color: var(--text-secondary); }
	.completed-actions { display: flex; gap: 1rem; margin-top: 1rem; }
	.action-btn {
		background: var(--accent); color: white; border: none; border-radius: 8px;
		padding: 0.75rem 1.5rem; font-size: 0.95rem; font-weight: 600; cursor: pointer;
		text-decoration: none; display: inline-block;
	}
	.action-btn.secondary { background: var(--surface); color: var(--text); border: 1px solid var(--border); }

	.workspace-body { display: flex; flex: 1; overflow: hidden; }

	.instruction-panel {
		width: 40%; min-width: 320px;
		overflow-y: auto; padding: 1.5rem;
		border-right: 1px solid var(--border); background: var(--surface);
	}
	.step-header { margin-bottom: 1rem; }
	.step-badge {
		display: inline-block; background: var(--accent-dim); color: var(--accent);
		padding: 0.2rem 0.6rem; border-radius: 4px; font-size: 0.78rem; font-weight: 600;
		margin-bottom: 0.5rem;
	}
	.step-header h2 { font-size: 1.2rem; font-weight: 600; }
	.instruction-content { font-size: 0.92rem; line-height: 1.7; color: var(--text-secondary); }
	.hint-box {
		background: var(--success); border: 1px solid var(--success); border-radius: 8px;
		padding: 1rem; margin: 1rem 0; font-size: 0.9rem;
	}
	.hints-actions-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin: 0.75rem 0;
	}

	.hint-btn, .diff-btn, .ai-mentor-btn {
		background: none; border: 1px solid var(--border); color: var(--text-secondary);
		padding: 0.5rem 1rem; border-radius: 6px; cursor: pointer; font-size: 0.85rem;
	}
	.hint-btn:hover, .diff-btn:hover, .ai-mentor-btn:hover { border-color: var(--accent); }
	.ai-mentor-btn {
		background: #f8f6f1;
		color: #1e3a5f;
		border-color: #1e3a5f;
		font-weight: 600;
	}

	.ai-mentor-panel {
		background: #ffffff;
		border: 1px solid #1e3a5f;
		padding: 1rem;
		margin: 1rem 0;
	}
	.mentor-header {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-bottom: 0.35rem;
	}
	.mentor-badge {
		font-size: 0.625rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.4rem;
	}
	.mentor-title {
		font-size: 0.875rem;
		font-weight: 700;
		color: #0f172a;
	}
	.mentor-desc {
		font-size: 0.8125rem;
		color: #475569;
		margin: 0 0 0.75rem 0;
		line-height: 1.4;
	}
	.mentor-input-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.75rem;
	}
	.mentor-input {
		flex: 1;
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 0.4rem 0.6rem;
		font-size: 0.8125rem;
		color: #0f172a;
		outline: none;
	}
	.mentor-input:focus {
		border-color: #1e3a5f;
	}
	:global(.mentor-send-btn) {
		background: #1e3a5f !important;
		color: #ffffff !important;
		border: 1px solid #0f172a !important;
		font-size: 0.75rem !important;
		font-weight: 700 !important;
	}
	.mentor-guidance {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.875rem;
		font-size: 0.8125rem;
		display: flex;
		flex-direction: column;
		gap: 0.625rem;
	}
	.guidance-explanation strong,
	.guidance-clues strong,
	.guidance-questions strong {
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.25rem;
		font-size: 0.8125rem;
	}
	.guidance-explanation p {
		margin: 0;
		color: #334155;
		line-height: 1.5;
	}
	.guidance-clues ul,
	.guidance-questions ul {
		margin: 0;
		padding-left: 1.25rem;
		color: #334155;
	}
	.guidance-clues li,
	.guidance-questions li {
		margin-bottom: 0.25rem;
		line-height: 1.4;
	}
	.guidance-docs {
		font-size: 0.75rem;
		color: #64748b;
		padding-top: 0.25rem;
		border-top: 1px dashed #cbd5e1;
	}
	.guidance-docs code {
		font-family: monospace;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.1rem 0.3rem;
		color: #0f172a;
	}

	.code-panel { flex: 1; display: flex; flex-direction: column; }
	.panel-tabs { display: flex; border-bottom: 1px solid var(--border); background: var(--surface); }
	.panel-tab {
		padding: 0.6rem 1.2rem; background: none; border: none;
		color: var(--muted); font-size: 0.85rem; cursor: pointer;
		border-bottom: 2px solid transparent; transition: all 0.15s;
	}
	.panel-tab.active { color: var(--accent); border-bottom-color: var(--accent); }
	.panel-content { flex: 1; display: flex; overflow: hidden; }

	.workspace-footer {
		display: flex; align-items: center; justify-content: space-between;
		padding: 0.75rem 1rem; background: var(--surface);
		border-top: 1px solid var(--border); gap: 1rem;
	}
	.footer-left { display: flex; align-items: center; gap: 0.75rem; flex: 1; }
	.verify-result {
		padding: 0.4rem 0.8rem; border-radius: 6px; font-size: 0.85rem;
		display: flex; align-items: center; gap: 0.4rem;
	}
	.verify-result.passed { background: var(--success); color: var(--success); }
	.verify-result.failed { background: var(--text); color: var(--danger); }
	.save-status { font-size: 0.8rem; color: var(--muted); }
	.footer-actions { display: flex; gap: 0.5rem; }
	.verify-btn, .next-btn {
		padding: 0.5rem 1.2rem; border: none; border-radius: 8px;
		font-size: 0.85rem; font-weight: 600; cursor: pointer; transition: opacity 0.15s;
	}
	.verify-btn { background: var(--accent-dim); color: var(--accent); }
	.verify-btn:disabled { opacity: 0.5; cursor: not-allowed; }
	.next-btn { background: var(--accent); color: white; }
	.next-btn:disabled { opacity: 0.4; cursor: not-allowed; }
	.verify-btn:hover:not(:disabled), .next-btn:hover:not(:disabled) { opacity: 0.9; }

	/* Mobile tab bar — hidden on desktop */
	.mobile-tab-bar { display: none; }
	.mobile-verify-row { display: none; }

	@media (max-width: 768px) {
		.workspace-body { flex-direction: column; position: relative; }

		.mobile-tab-bar {
			display: flex;
			background: var(--surface);
			border-bottom: 1px solid var(--border);
			flex-shrink: 0;
			position: sticky;
			top: 0;
			z-index: 10;
		}

		.mobile-tab {
			flex: 1;
			padding: 0.75rem 0.5rem;
			min-height: 44px;
			background: none;
			border: none;
			border-bottom: 2px solid transparent;
			color: var(--muted);
			font-size: 0.85rem;
			font-weight: 600;
			cursor: pointer;
			transition: all 0.15s;
			text-align: center;
			font-family: inherit;
		}

		.mobile-tab.active { color: var(--accent); border-bottom-color: var(--accent); }
		.mobile-tab:active { background: var(--hover); }

		.instruction-panel {
			width: 100%; min-width: 0;
			border-right: none; border-bottom: 1px solid var(--border);
			display: none; overflow-y: auto; flex: 1;
		}
		.instruction-panel.mobile-show { display: block; }

		.code-panel { display: none; flex: 1; }
		.code-panel.mobile-show { display: flex; flex-direction: column; }

		.mobile-verify-row { display: block; margin-top: 1rem; }

		.mobile-verify-row .verify-btn {
			width: 100%; padding: 0.75rem 1.2rem;
			min-height: 44px;
			background: var(--accent-dim); color: var(--accent);
			border: none; border-radius: 8px;
			font-size: 0.9rem; font-weight: 600; cursor: pointer;
			font-family: inherit; transition: opacity 0.15s;
		}
		.mobile-verify-row .verify-btn:disabled { opacity: 0.5; cursor: not-allowed; }
		.mobile-verify-row .verify-btn:hover:not(:disabled) { opacity: 0.9; }

		.header-center { display: none; }
		.step-dot { width: 24px; height: 24px; font-size: 0.7rem; }

		.verify-btn, .next-btn { min-height: 44px; padding: 0.6rem 1rem; }
	}

	.workspace-arch-wrapper {
		display: flex;
		flex-direction: column;
		height: 100%;
		overflow-y: auto;
		background: #ffffff;
		padding: 1rem;
		gap: 0.75rem;
	}
	.arch-top-bar {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding-bottom: 0.5rem;
		border-bottom: 1px solid var(--border);
	}
	.arch-badge {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
	}
	.btn-open-whiteboard {
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
		padding: 0.25rem 0.55rem;
		border: 1px solid var(--border);
		border-radius: 4px;
		background: var(--surface);
	}
	.btn-open-whiteboard:hover {
		background: var(--hover);
	}
</style>
