<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	interface Props {
		projectSlug: string;
		activeStepTitle?: string;
		activeStepInstruction?: string;
		activeStepId?: number | string;
		scenario?: string;
	}

	let {
		projectSlug,
		activeStepTitle = '',
		activeStepInstruction = '',
		activeStepId = 1,
		scenario = '',
	}: Props = $props();

	let isOpen = $state(false);
	let userQuery = $state('');
	let userAttempt = $state('');
	let errorLog = $state('');
	let showAdvancedInputs = $state(false);
	let loading = $state(false);
	let responseText = $state<string | null>(null);

	const quickPills = [
		'💡 Beri petunjuk langkah ini',
		'🔍 Periksa error saya',
		'📐 Jelaskan arsitektur langkah ini',
		'⌨️ Command CLI apa yang cocok?',
	];

	async function askCopilot(queryText?: string) {
		const prompt = queryText || userQuery.trim() || 'Beri petunjuk untuk menyelesaikan langkah ini.';
		loading = true;
		responseText = null;

		try {
			const res = await fetch(`/api/projects/${projectSlug}/copilot`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					stepId: activeStepId,
					stepTitle: activeStepTitle,
					stepInstruction: activeStepInstruction,
					scenario,
					userQuery: prompt,
					userAttempt: userAttempt.trim(),
					errorLog: errorLog.trim(),
				}),
			});

			const json = (await res.json()) as any;
			if (json.success && json.data?.reply) {
				responseText = json.data.reply;
			} else {
				throw new Error(json.error || 'Gagal memuat bantuan copilot.');
			}
		} catch (err: any) {
			toast.error(err.message || 'Gagal terhubung ke AI Copilot.');
		} finally {
			loading = false;
		}
	}

	function handleCopy() {
		if (!responseText) return;
		navigator.clipboard.writeText(responseText);
		toast.success('Petunjuk Copilot tersalin!');
	}
</script>

<div class="copilot-container" class:open={isOpen}>
	<!-- Floating Toggle Button -->
	<button
		class="copilot-toggle-btn"
		onclick={() => (isOpen = !isOpen)}
		title="NextWork Step AI Copilot"
		type="button"
	>
		<span class="copilot-icon">🤖</span>
		<span class="copilot-btn-text">{isOpen ? 'Tutup Copilot' : 'AI Step Copilot'}</span>
		{#if !isOpen}
			<span class="copilot-pill-badge">Bantuan</span>
		{/if}
	</button>

	<!-- Copilot Drawer / Modal -->
	{#if isOpen}
		<div class="copilot-card">
			<div class="copilot-header">
				<div class="header-title">
					<span class="header-icon">⚡</span>
					<div>
						<h3>NextWork AI Copilot</h3>
						<p class="step-target">Fokus: Langkah #{activeStepId} — {activeStepTitle || 'Milestone'}</p>
					</div>
				</div>
				<button class="btn-close" onclick={() => (isOpen = false)} aria-label="Tutup">✕</button>
			</div>

			<div class="copilot-body">
				<!-- Quick Pills -->
				<div class="quick-pills-wrap">
					<div class="pills-label">Pilih topik cepat:</div>
					<div class="pills-grid">
						{#each quickPills as pill}
							<button
								type="button"
								class="pill-btn"
								onclick={() => {
									userQuery = pill;
									askCopilot(pill);
								}}
								disabled={loading}
							>
								{pill}
							</button>
						{/each}
					</div>
				</div>

				<!-- Advanced toggle for error/code pasting -->
				<div class="toggle-row">
					<button
						type="button"
						class="btn-text-toggle"
						onclick={() => (showAdvancedInputs = !showAdvancedInputs)}
					>
						{showAdvancedInputs ? '− Sembunyikan Input Error / Kode' : '+ Sertakan Pesan Error atau Kode'}
					</button>
				</div>

				{#if showAdvancedInputs}
					<div class="advanced-inputs">
						<div class="input-group">
							<label for="attempt-input">Kode / Command yang sudah dicoba:</label>
							<textarea
								id="attempt-input"
								bind:value={userAttempt}
								rows="3"
								placeholder="Contoh: aws s3 cp myfile s3://mybucket --region us-east-1"
							></textarea>
						</div>
						<div class="input-group">
							<label for="error-input">Pesan Error:</label>
							<textarea
								id="error-input"
								bind:value={errorLog}
								rows="2"
								placeholder="Contoh: AccessDenied: Access Denied when calling PutObject"
							></textarea>
						</div>
					</div>
				{/if}

				<!-- Custom Input Box -->
				<div class="ask-box">
					<input
						type="text"
						bind:value={userQuery}
						placeholder="Ajukan pertanyaan spesifik tentang langkah ini..."
						onkeydown={(e) => e.key === 'Enter' && askCopilot()}
						disabled={loading}
					/>
					<button
						type="button"
						class="btn-ask"
						onclick={() => askCopilot()}
						disabled={loading}
					>
						{loading ? 'Berpikir...' : 'Tanya Copilot'}
					</button>
				</div>

				<!-- AI Response Area -->
				{#if loading}
					<div class="copilot-loading">
						<div class="spinner"></div>
						<p>Menganalisis arsitektur dan menyiapkan petunjuk Socratic...</p>
					</div>
				{:else if responseText}
					<div class="copilot-response">
						<div class="response-header">
							<span class="response-badge">💡 Rekomendasi Langkah</span>
							<button class="btn-copy" onclick={handleCopy} type="button">📋 Salin</button>
						</div>
						<div class="response-content">
							{#each responseText.split('\n\n') as paragraph}
								{#if paragraph.startsWith('### ')}
									<h4>{paragraph.replace('### ', '')}</h4>
								{:else if paragraph.startsWith('- ')}
									<ul>
										{#each paragraph.split('\n') as item}
											{#if item.startsWith('- ')}
												<li>{item.replace('- ', '')}</li>
											{/if}
										{/each}
									</ul>
								{:else}
									<p>{paragraph}</p>
								{/if}
							{/each}
						</div>
					</div>
				{/if}
			</div>
		</div>
	{/if}
</div>

<style>
	.copilot-container {
		position: fixed;
		bottom: 24px;
		right: 24px;
		z-index: 999;
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		font-family: inherit;
	}

	.copilot-toggle-btn {
		display: flex;
		align-items: center;
		gap: 8px;
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 999px;
		padding: 10px 18px;
		font-size: 13px;
		font-weight: 600;
		cursor: pointer;
		box-shadow: 0 4px 12px rgba(30, 58, 95, 0.25);
		transition: transform 0.15s ease, background 0.15s ease;
	}

	.copilot-toggle-btn:hover {
		background: #142841;
		transform: translateY(-2px);
	}

	.copilot-pill-badge {
		background: #2d7a4f;
		color: white;
		font-size: 10px;
		padding: 2px 6px;
		border-radius: 12px;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.copilot-card {
		margin-bottom: 12px;
		width: 480px;
		max-width: calc(100vw - 32px);
		max-height: 80vh;
		display: flex;
		flex-direction: column;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 12px;
		box-shadow: 0 12px 32px rgba(0, 0, 0, 0.12);
		overflow: hidden;
	}

	.copilot-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 14px 18px;
		background: #f8f6f1;
		border-bottom: 1px solid #ded8cc;
	}

	.header-title {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.header-icon {
		font-size: 20px;
	}

	.copilot-header h3 {
		font-size: 15px;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.step-target {
		font-size: 11px;
		color: #64748b;
		margin: 2px 0 0;
		font-weight: 500;
		max-width: 320px;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.btn-close {
		background: transparent;
		border: none;
		font-size: 16px;
		cursor: pointer;
		color: #64748b;
		padding: 4px 8px;
		border-radius: 6px;
	}

	.btn-close:hover {
		background: #ded8cc;
		color: #1e3a5f;
	}

	.copilot-body {
		padding: 16px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 14px;
	}

	.pills-label {
		font-size: 11px;
		font-weight: 600;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		margin-bottom: 6px;
	}

	.pills-grid {
		display: flex;
		flex-wrap: wrap;
		gap: 6px;
	}

	.pill-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 6px 10px;
		font-size: 12px;
		color: #1e3a5f;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.pill-btn:hover:not(:disabled) {
		background: #1e3a5f;
		color: white;
		border-color: #1e3a5f;
	}

	.btn-text-toggle {
		background: transparent;
		border: none;
		font-size: 12px;
		color: #1e3a5f;
		font-weight: 600;
		cursor: pointer;
		padding: 0;
	}

	.btn-text-toggle:hover {
		text-decoration: underline;
	}

	.advanced-inputs {
		display: flex;
		flex-direction: column;
		gap: 8px;
		background: #f8f6f1;
		padding: 12px;
		border-radius: 8px;
		border: 1px solid #ded8cc;
	}

	.input-group label {
		display: block;
		font-size: 11px;
		font-weight: 600;
		color: #1e3a5f;
		margin-bottom: 4px;
	}

	.input-group textarea {
		width: 100%;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 8px;
		font-size: 12px;
		font-family: monospace;
		box-sizing: border-box;
		background: white;
	}

	.ask-box {
		display: flex;
		gap: 8px;
	}

	.ask-box input {
		flex: 1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 8px 12px;
		font-size: 13px;
		outline: none;
	}

	.ask-box input:focus {
		border-color: #1e3a5f;
	}

	.btn-ask {
		background: #1e3a5f;
		color: white;
		border: none;
		border-radius: 6px;
		padding: 8px 14px;
		font-size: 12px;
		font-weight: 600;
		cursor: pointer;
	}

	.btn-ask:hover:not(:disabled) {
		background: #142841;
	}

	.copilot-loading {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		padding: 24px;
		gap: 10px;
		color: #64748b;
		font-size: 12px;
		text-align: center;
	}

	.spinner {
		width: 24px;
		height: 24px;
		border: 2px solid #ded8cc;
		border-top-color: #1e3a5f;
		border-radius: 50%;
		animation: spin 0.6s linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	.copilot-response {
		background: #fdfdfc;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 8px;
		padding: 14px;
	}

	.response-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 10px;
		padding-bottom: 8px;
		border-bottom: 1px solid #f1eee7;
	}

	.response-badge {
		font-size: 11px;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.btn-copy {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 2px 8px;
		font-size: 11px;
		cursor: pointer;
	}

	.btn-copy:hover {
		background: #ded8cc;
	}

	.response-content h4 {
		margin: 10px 0 4px;
		font-size: 13px;
		color: #1e3a5f;
	}

	.response-content p {
		margin: 4px 0 8px;
		font-size: 12px;
		line-height: 1.5;
		color: #334155;
	}

	.response-content ul {
		margin: 4px 0 8px;
		padding-left: 18px;
		font-size: 12px;
		line-height: 1.5;
		color: #334155;
	}
</style>
