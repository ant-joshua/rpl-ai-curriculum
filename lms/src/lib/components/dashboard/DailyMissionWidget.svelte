<script lang="ts">
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface MiniMission {
		id: string;
		label: string;
		url: string;
		tag: string;
		completed: boolean;
	}

	const todayKey = new Date().toISOString().split('T')[0];

	let missions = $state<MiniMission[]>([
		{ id: 'm_lab_today', label: 'Uji Split-Brain di Raft Simulator', url: '/tools/raft-simulator', tag: 'LAB', completed: false },
		{ id: 'm_algo_today', label: 'Submit 1 Solusi di AlgoArena DSA', url: '/tools/algo-arena', tag: 'ALGO', completed: false },
		{ id: 'm_review_today', label: 'Review 5 Konsep Arsitektur Terjadwal', url: '/flashcards', tag: 'REVIEW', completed: false },
	]);

	let activeTrackTitle = $state('Backend & Distributed Systems Architect');
	let activeTrackUrl = $state('/tracks');

	onMount(() => {
		if (browser) {
			const saved = localStorage.getItem(`daily_missions_${todayKey}`);
			if (saved) {
				try {
					const parsed = JSON.parse(saved);
					missions = missions.map((m) => ({
						...m,
						completed: !!parsed[m.id],
					}));
				} catch {
					// fallback
				}
			}

			const savedTrack = localStorage.getItem('active_career_track');
			if (savedTrack === 'data-platform') {
				activeTrackTitle = 'Data Platform & Streaming Engineer';
			} else if (savedTrack === 'sre-security') {
				activeTrackTitle = 'SRE, Cloud & Application Security';
			} else if (savedTrack === 'fullstack-ai') {
				activeTrackTitle = 'Fullstack AI & Production Systems';
			}
		}
	});

	function toggleMission(id: string) {
		missions = missions.map((m) => {
			if (m.id === id) {
				const next = !m.completed;
				if (next) {
					addToast('Misi harian selesai! Cek Daily Mission Hub untuk klaim XP.', 'success');
				}
				return { ...m, completed: next };
			}
			return m;
		});

		if (browser) {
			const map: Record<string, boolean> = {};
			missions.forEach((m) => {
				if (m.completed) map[m.id] = true;
			});
			localStorage.setItem(`daily_missions_${todayKey}`, JSON.stringify(map));
		}
	}

	let completedCount = $derived(missions.filter((m) => m.completed).length);
</script>

<div class="mission-widget">
	<div class="widget-header">
		<div class="header-left">
			<span class="badge-tag mono">🎯 TODAY'S FOCUS MISSION</span>
			<h3 class="widget-title">Daily Deliberate Practice</h3>
		</div>
		<div class="header-right">
			<a href="/tracks/missions" class="link-more">Buka Mission Hub →</a>
		</div>
	</div>

	<!-- Active Track Quick Bar -->
	<div class="active-track-bar">
		<div class="track-left">
			<span class="track-lbl">JALUR KARIR AKTIF:</span>
			<strong class="track-name">{activeTrackTitle}</strong>
		</div>
		<a href="/tracks" class="btn-track-go">Buka Roadmap →</a>
	</div>

	<!-- 3 Daily Tasks List -->
	<div class="tasks-list">
		{#each missions as m}
			<div class="task-row" class:task-done={m.completed}>
				<button
					type="button"
					class="btn-check"
					class:check-done={m.completed}
					onclick={() => toggleMission(m.id)}
				>
					{m.completed ? '✓' : ''}
				</button>
				<div class="task-content">
					<span class="task-tag mono tag-{m.tag.toLowerCase()}">{m.tag}</span>
					<a href={m.url} class="task-link">{m.label}</a>
				</div>
			</div>
		{/each}
	</div>

	<div class="widget-footer">
		<span class="footer-stat mono">Progress: {completedCount}/{missions.length} Selesai</span>
		{#if completedCount === missions.length}
			<span class="footer-done mono">🎉 Siap Klaim Bonus +150 XP!</span>
		{/if}
	</div>
</div>

<style>
	.mission-widget {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.widget-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
	}

	.badge-tag {
		font-size: 0.65rem;
		font-weight: 800;
		color: #b8860b;
		margin-bottom: 0.2rem;
		display: block;
	}

	.widget-title {
		font-size: 1.1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.link-more {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		text-decoration: none;
	}

	.active-track-bar {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.track-left {
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
	}

	.track-lbl { font-size: 0.62rem; color: #718096; font-weight: 700; }
	.track-name { font-size: 0.85rem; color: #1e3a5f; }

	.btn-track-go {
		font-size: 0.72rem;
		font-weight: 700;
		color: #ffffff;
		background: #1e3a5f;
		padding: 0.35rem 0.65rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.tasks-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		margin-bottom: 0.85rem;
	}

	.task-row {
		display: flex;
		align-items: center;
		gap: 0.65rem;
		padding: 0.5rem 0.65rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #ffffff;
		transition: all 0.15s ease;
	}

	.task-done {
		background: #f0fdf4;
		border-color: #86efac;
	}

	.btn-check {
		width: 22px;
		height: 22px;
		border-radius: 4px;
		border: 1px solid #cbd5e1;
		background: #ffffff;
		cursor: pointer;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 0.75rem;
		font-weight: 800;
		color: #166534;
		padding: 0;
	}

	.check-done {
		border-color: #22c55e;
		background: #22c55e;
		color: #ffffff;
	}

	.task-content {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-grow: 1;
		flex-wrap: wrap;
	}

	.task-tag {
		font-size: 0.6rem;
		font-weight: 800;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
	}

	.tag-lab { background: #fef3c7; color: #92400e; }
	.tag-algo { background: #dcfce7; color: #166534; }
	.tag-review { background: #e0e7ff; color: #3730a3; }

	.task-link {
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.widget-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.75rem;
		border-top: 1px solid #ded8cc;
		padding-top: 0.65rem;
	}

	.footer-stat { color: #718096; }
	.footer-done { color: #166534; font-weight: 700; }

	.mono { font-family: monospace; }
</style>
