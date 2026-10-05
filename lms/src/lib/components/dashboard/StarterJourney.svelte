<script lang="ts">
	/**
	 * 3-Step Starter Journey — shown only while the student has little/no activity.
	 * Prevents choice paralysis right after signup: pick a goal, try one thing,
	 * publish one proof of work. Dismissed state persists in localStorage.
	 */
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';
	import Icon from '$lib/components/ui/Icon.svelte';

	let {
		totalEnrollments = 0,
		completedCount = 0,
	}: { totalEnrollments?: number; completedCount?: number } = $props();

	// Hidden on SSR, revealed on mount only if not previously dismissed — avoids flash for returning users.
	let dismissed = $state(true);
	let step = $state(0);

	const steps = [
		{
			key: 'goal',
			title: 'Pilih Target Karir',
			desc: 'Tentukan jalur belajar: Frontend, Backend, DevOps, Data, atau AI.',
			cta: 'Buka Career Tracks',
			href: '/tracks',
			icon: 'compass',
		},
		{
			key: 'try',
			title: 'Coba Satu Modul AI',
			desc: '41 modul AI lengkap — teori, latihan, sampai capstone project.',
			cta: 'Mulai AI Course',
			href: '/learn/offering-ai-complete/syllabus',
			icon: 'graduation-cap',
		},
		{
			key: 'publish',
			title: 'Terbitkan Proof of Work',
			desc: 'Publikasikan hasil belajarmu ke portfolio. Recruiter bisa langsung lihat.',
			cta: 'Buka Showcase Hub',
			href: '/portfolio',
			icon: 'award',
		},
	];

	// Journey is only relevant for fresh accounts: nothing enrolled, nothing completed.
	const isFresh = $derived(totalEnrollments === 0 && completedCount === 0);

	onMount(() => {
		if (!browser) return;
		dismissed = localStorage.getItem('starter-journey-dismissed') === '1';
	});

	function dismiss() {
		dismissed = true;
		if (browser) localStorage.setItem('starter-journey-dismissed', '1');
	}
</script>

{#if isFresh && !dismissed}
	<section class="journey" aria-label="Starter Journey">
		<div class="journey-head">
			<div>
				<h2>Mulai dalam 3 Langkah</h2>
				<p>Baru gabung? Ikuti alur singkat ini dulu.</p>
			</div>
			<button type="button" class="journey-close" onclick={dismiss} aria-label="Tutup panduan">
				✕
			</button>
		</div>

		<ol class="journey-steps">
			{#each steps as s, i}
				<li class:done={i < step} class:current={i === step}>
					<button
						type="button"
						class="step-btn"
						onclick={() => (step = i)}
						aria-current={i === step ? 'step' : undefined}
					>
						<span class="step-index">
							{#if i < step}
								✓
							{:else}
								{i + 1}
							{/if}
						</span>
						<span class="step-text">
							<span class="step-title">{s.title}</span>
							<span class="step-desc">{s.desc}</span>
						</span>
					</button>

					{#if i === step}
						<div class="step-action">
							<a href={s.href} class="step-cta">
								<Icon name={s.icon} size={16} />
								{s.cta}
							</a>
							{#if i < steps.length - 1}
								<button type="button" class="step-next" onclick={() => (step = i + 1)}>
									Lanjut →
								</button>
							{/if}
						</div>
					{/if}
				</li>
			{/each}
		</ol>
	</section>
{/if}

<style>
	.journey {
		border: 1.5px solid var(--border, #0f172a);
		border-radius: 2px;
		background: var(--surface, #fff);
		padding: 16px 18px;
		margin-bottom: 16px;
	}

	.journey-head {
		display: flex;
		align-items: flex-start;
		justify-content: space-between;
		gap: 12px;
		margin-bottom: 14px;
	}

	.journey-head h2 {
		font-size: 17px;
		font-weight: 600;
		margin: 0 0 2px;
		color: var(--text, #111);
		letter-spacing: -0.01em;
	}

	.journey-head p {
		font-size: 13px;
		margin: 0;
		color: var(--text-secondary, #555);
	}

	.journey-close {
		border: 1.5px solid var(--border, #0f172a);
		background: transparent;
		border-radius: 2px;
		width: 26px;
		height: 26px;
		line-height: 1;
		cursor: pointer;
		color: var(--text-secondary, #555);
		font-size: 13px;
		flex-shrink: 0;
		transition: all 0.15s ease;
	}

	.journey-close:hover {
		background: var(--surface-alt, #f6f4ef);
		color: var(--text, #111);
	}

	.journey-steps {
		list-style: none;
		margin: 0;
		padding: 0;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.journey-steps li {
		border: 1.5px solid var(--border, #0f172a);
		border-radius: 2px;
		background: var(--surface, #fff);
		overflow: hidden;
	}

	.journey-steps li.current {
		border-color: var(--accent, #1e3a5f);
	}

	.step-btn {
		width: 100%;
		display: flex;
		align-items: flex-start;
		gap: 12px;
		padding: 12px 14px;
		background: transparent;
		border: 0;
		cursor: pointer;
		text-align: left;
		font-family: inherit;
		transition: background 0.15s ease;
	}

	.step-btn:hover {
		background: var(--surface-alt, #f6f4ef);
	}

	.step-index {
		width: 26px;
		height: 26px;
		flex-shrink: 0;
		border: 1.5px solid var(--border, #0f172a);
		border-radius: 2px;
		display: grid;
		place-items: center;
		font-size: 12px;
		font-weight: 700;
		color: var(--text, #111);
		background: var(--surface, #fff);
	}

	li.current .step-index {
		background: var(--accent, #1e3a5f);
		border-color: var(--accent, #1e3a5f);
		color: #fff;
	}

	li.done .step-index {
		background: #1f7a4d;
		border-color: #1f7a4d;
		color: #fff;
	}

	.step-text {
		display: flex;
		flex-direction: column;
		gap: 2px;
		min-width: 0;
	}

	.step-title {
		font-size: 14px;
		font-weight: 600;
		color: var(--text, #111);
	}

	.step-desc {
		font-size: 12.5px;
		line-height: 1.45;
		color: var(--text-secondary, #555);
	}

	.step-action {
		display: flex;
		align-items: center;
		gap: 8px;
		padding: 0 14px 12px 52px;
		flex-wrap: wrap;
	}

	.step-cta {
		display: inline-flex;
		align-items: center;
		gap: 7px;
		padding: 7px 13px;
		background: var(--accent, #1e3a5f);
		color: #fff;
		border: 1.5px solid var(--accent, #1e3a5f);
		border-radius: 2px;
		font-size: 13px;
		font-weight: 600;
		text-decoration: none;
		transition: all 0.15s ease;
	}

	.step-cta:hover {
		opacity: 0.88;
	}

	.step-next {
		padding: 7px 13px;
		background: transparent;
		border: 1.5px solid var(--border, #0f172a);
		border-radius: 2px;
		font-size: 13px;
		font-weight: 600;
		color: var(--text-secondary, #555);
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.step-next:hover {
		background: var(--surface-alt, #f6f4ef);
		color: var(--text, #111);
	}

	@media (max-width: 560px) {
		.step-action {
			padding-left: 14px;
		}
	}
</style>
