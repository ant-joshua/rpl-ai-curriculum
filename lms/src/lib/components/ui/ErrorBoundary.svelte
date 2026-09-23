<script lang="ts">
	import type { Snippet } from 'svelte';
	import Button from './Button.svelte';

	interface Props {
		error?: Error | string | null;
		title?: string;
		message?: string;
		retry?: () => void | Promise<void>;
		children?: Snippet;
		fallback?: Snippet<[{ error: Error | string; retry?: () => void | Promise<void> }]>;
	}

	let {
		error = null,
		title = 'Terjadi Kesalahan',
		message = 'Gagal memuat bagian ini. Silakan coba lagi atau muat ulang halaman.',
		retry,
		children,
		fallback,
	}: Props = $props();

	let retrying = $state(false);

	async function handleRetry() {
		if (!retry) return;
		retrying = true;
		try {
			await retry();
		} finally {
			retrying = false;
		}
	}
</script>

{#if error}
	{#if fallback}
		{@render fallback({ error, retry: handleRetry })}
	{:else}
		<div class="error-boundary-card" role="alert">
			<div class="error-boundary-header">
				<span class="error-icon" aria-hidden="true">⚠️</span>
				<h3 class="error-title">{title}</h3>
			</div>

			<p class="error-desc">
				{typeof error === 'string' ? error : (error?.message || message)}
			</p>

			{#if retry}
				<div class="error-actions">
					<Button variant="secondary" size="sm" onclick={handleRetry} disabled={retrying}>
						{retrying ? '🔄 Memuat Ulang...' : '🔄 Coba Lagi'}
					</Button>
				</div>
			{/if}
		</div>
	{/if}
{:else}
	{@render children?.()}
{/if}

<style>
	.error-boundary-card {
		background: var(--surface, #FFFFFF);
		border: 1.5px solid var(--brick, #A63D40);
		border-radius: 8px;
		padding: 24px;
		margin: 16px 0;
		color: var(--text, #1E293B);
	}

	.error-boundary-header {
		display: flex;
		align-items: center;
		gap: 10px;
		margin-bottom: 8px;
	}

	.error-icon {
		font-size: 1.25rem;
		line-height: 1;
	}

	.error-title {
		font-family: var(--font-heading, 'Inter', sans-serif);
		font-size: 1.05rem;
		font-weight: 700;
		color: var(--brick, #A63D40);
		margin: 0;
	}

	.error-desc {
		font-family: var(--font-body, 'Inter', sans-serif);
		font-size: 0.9rem;
		line-height: 1.5;
		color: var(--text-secondary, #64748B);
		margin: 0 0 16px 0;
	}

	.error-actions {
		display: flex;
		align-items: center;
		gap: 8px;
	}
</style>
