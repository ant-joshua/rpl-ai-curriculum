<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';

	interface DailyMission {
		id: string;
		category: 'ARCHITECTURE_LAB' | 'ALGO_ARENA' | 'SPACED_REVIEW';
		title: string;
		targetUrl: string;
		actionLabel: string;
		description: string;
		xpReward: number;
		completed: boolean;
	}

	const todayStr = new Date().toISOString().split('T')[0];

	let missions = $state<DailyMission[]>([
		{
			id: 'm_lab_today',
			category: 'ARCHITECTURE_LAB',
			title: 'Misi Lab: Uji Split-Brain & Leader Election di Raft Simulator',
			targetUrl: '/tools/raft-simulator',
			actionLabel: 'Buka Raft Simulator →',
			description: 'Jalankan simulasi 5-node cluster, putus koneksi partisi minoritas, dan amati quorum election.',
			xpReward: 75,
			completed: false,
		},
		{
			id: 'm_algo_today',
			category: 'ALGO_ARENA',
			title: 'Misi Koding: Selesaikan 1 Soal di AlgoArena DSA Runner',
			targetUrl: '/tools/algo-arena',
			actionLabel: 'Buka AlgoArena →',
			description: 'Submit kode algoritma dan pastikan seluruh test suite lolos pada sandbox client-side.',
			xpReward: 100,
			completed: false,
		},
		{
			id: 'm_review_today',
			category: 'SPACED_REVIEW',
			title: 'Misi Teori: Review 5 Konsep Arsitektur Terjadwal',
			targetUrl: '/flashcards',
			actionLabel: 'Mulai Flashcard Review →',
			description: 'Pertahankan retensi memori jangka panjang dengan algoritma Spaced Repetition SM-2.',
			xpReward: 50,
			completed: false,
		},
	]);

	let streakCount = $state(4);
	let streakClaimed = $state(false);

	onMount(() => {
		if (browser) {
			const saved = localStorage.getItem(`daily_missions_${todayStr}`);
			if (saved) {
				try {
					const parsed = JSON.parse(saved);
					missions = missions.map((m) => ({
						...m,
						completed: !!parsed[m.id],
					}));
					streakClaimed = !!parsed.streakClaimed;
				} catch {
					// fallback
				}
			}
		}
	});

	function toggleMission(id: string) {
		missions = missions.map((m) => {
			if (m.id === id) {
				const next = !m.completed;
				if (next) {
					addToast(`✅ Misi selesai! +${m.xpReward} XP diperoleh.`, 'success');
				}
				return { ...m, completed: next };
			}
			return m;
		});

		syncStorage();
	}

	function claimDailyStreak() {
		if (streakClaimed) return;
		if (completedCount < missions.length) {
			addToast('Selesaikan semua 3 misi harian untuk mengklaim bonus streak!', 'warning');
			return;
		}

		streakCount += 1;
		streakClaimed = true;
		addToast('🔥 STREAK COMPLETED! +150 XP Bonus & Streak bertambah!', 'success');
		syncStorage();
	}

	function syncStorage() {
		if (browser) {
			const progressMap: Record<string, boolean> = {
				streakClaimed,
			};
			missions.forEach((m) => {
				if (m.completed) progressMap[m.id] = true;
			});
			localStorage.setItem(`daily_missions_${todayStr}`, JSON.stringify(progressMap));
		}
	}

	let completedCount = $derived(missions.filter((m) => m.completed).length);
	let allDone = $derived(completedCount === missions.length);
</script>

<svelte:head>
	<title>Today's Mission Companion | NextWork</title>
</svelte:head>

<div class="missions-page">
	<div class="top-nav">
		<a href="/tracks" class="btn-back">← Kembali ke Career Tracks</a>
		<div class="streak-badge mono">🔥 {streakCount} DAYS STREAK</div>
	</div>

	<header class="header">
		<div class="header-pre">DAILY DELIBERATE PRACTICE · HABIT BUILDER · DECISION FATIGUE ZERO</div>
		<h1 class="page-title">Today's Mission Companion</h1>
		<p class="page-subtitle">
			Fokus harian terpandu: selesaikan 1 simulasi arsitektur, 1 drill algoritma, dan 5 review flashcards setiap hari untuk mempertahankan *deep engineering competence*.
		</p>
	</header>

	<!-- Daily Progress Ribbon -->
	<div class="ribbon-card" class:ribbon-completed={allDone}>
		<div class="ribbon-left">
			<span class="ribbon-tag mono">TANGGAL: {todayStr}</span>
			<h2 class="ribbon-title">Progress Misi Hari Ini: {completedCount} dari {missions.length} Selesai</h2>
			<p class="ribbon-p">
				{allDone ? '🎉 Seluruh misi hari ini telah tuntas! Pertahankan ritme belajarmu besok.' : 'Selesaikan seluruh misi untuk mengklaim bonus +150 XP dan mempertahankan streak belajarmu.'}
			</p>
		</div>

		<div class="ribbon-right">
			{#if allDone && !streakClaimed}
				<button type="button" class="btn-claim-streak" onclick={claimDailyStreak}>
					🎁 Klaim +150 XP & Streak Bonus
				</button>
			{:else if streakClaimed}
				<div class="claimed-box mono">✅ BONUS XP TELAH DIKLAIM</div>
			{:else}
				<div class="pending-box mono">⏳ {missions.length - completedCount} MISI TERSISA</div>
			{/if}
		</div>
	</div>

	<!-- Daily Architecture Digest -->
	<div class="digest-card">
		<div class="digest-head">
			<span class="digest-badge mono">💡 DAILY ARCHITECTURE BRIEFING</span>
			<span class="digest-time mono">2 MINUTE READ</span>
		</div>
		<h3 class="digest-title">LSM-Tree vs B-Tree: Kenapa RocksDB Mengorbankan Read Demi Write?</h3>
		<p class="digest-body">
			B-Tree (PostgreSQL/MySQL) melakukan in-place update pada disk blocks, memicu random I/O mahal saat beban tulis tinggi. Sebaliknya, Log-Structured Merge-tree (RocksDB/Cassandra) mengubah semua write menjadi operasi sequential append ke MemTable (RAM) dan SSTable immutable. Biayanya: read amplification harus mengecek beberapa SSTables menggunakan Bloom Filter.
		</p>
	</div>

	<!-- Missions Grid -->
	<div class="missions-grid">
		{#each missions as mission, idx}
			<div class="mission-item" class:item-done={mission.completed}>
				<div class="item-head">
					<div class="head-left">
						<button
							type="button"
							class="btn-tick"
							class:tick-done={mission.completed}
							onclick={() => toggleMission(mission.id)}
						>
							{mission.completed ? '✓' : idx + 1}
						</button>
						<span class="category-tag mono">{mission.category}</span>
					</div>
					<span class="xp-tag mono">+{mission.xpReward} XP</span>
				</div>

				<h3 class="mission-title">{mission.title}</h3>
				<p class="mission-desc">{mission.description}</p>

				<div class="item-actions">
					<a href={mission.targetUrl} class="btn-mission-go">
						{mission.actionLabel}
					</a>
					<button
						type="button"
						class="btn-subtle"
						onclick={() => toggleMission(mission.id)}
					>
						{mission.completed ? 'Batal Selesai' : 'Tandai Selesai'}
					</button>
				</div>
			</div>
		{/each}
	</div>
</div>

<style>
	.missions-page {
		max-width: 1100px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.top-nav {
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

	.streak-badge {
		font-size: 0.8rem;
		font-weight: 800;
		color: #991b1b;
		background: #fef2f2;
		border: 1px solid #fecaca;
		padding: 0.3rem 0.65rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 1.5rem;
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

	/* Ribbon */
	.ribbon-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem 1.5rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1.5rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.ribbon-completed {
		background: #f0fdf4;
		border-color: #86efac;
	}

	.ribbon-tag {
		font-size: 0.68rem;
		font-weight: 700;
		color: #718096;
		display: block;
		margin-bottom: 0.25rem;
	}

	.ribbon-title {
		font-size: 1.2rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.ribbon-p {
		font-size: 0.82rem;
		color: #4a5568;
		margin: 0;
	}

	.btn-claim-streak {
		background: #22c55e;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.6rem 1.1rem;
		font-size: 0.85rem;
		font-weight: 700;
		cursor: pointer;
	}

	.claimed-box {
		background: #dcfce7;
		color: #166534;
		font-size: 0.75rem;
		font-weight: 800;
		padding: 0.4rem 0.75rem;
		border-radius: 4px;
	}

	.pending-box {
		background: #f8f6f1;
		color: #718096;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.4rem 0.75rem;
		border-radius: 4px;
	}

	/* Digest */
	.digest-card {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		margin-bottom: 2rem;
	}

	.digest-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.digest-badge {
		font-size: 0.7rem;
		font-weight: 800;
		color: #b8860b;
	}

	.digest-time {
		font-size: 0.68rem;
		color: #718096;
	}

	.digest-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.digest-body {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0;
	}

	/* Missions Grid */
	.missions-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 1.25rem;
	}

	@media (max-width: 900px) {
		.missions-grid {
			grid-template-columns: 1fr;
		}
	}

	.mission-item {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		transition: all 0.15s ease;
	}

	.item-done {
		border-color: #86efac;
		background: #fafdfb;
	}

	.item-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.head-left {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-tick {
		width: 26px;
		height: 26px;
		border-radius: 50%;
		border: 2px solid #cbd5e1;
		background: #ffffff;
		color: #64748b;
		font-size: 0.75rem;
		font-weight: 800;
		cursor: pointer;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.tick-done {
		border-color: #22c55e;
		background: #22c55e;
		color: #ffffff;
	}

	.category-tag {
		font-size: 0.62rem;
		font-weight: 800;
		color: #1e3a5f;
		background: #f8f6f1;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.xp-tag {
		font-size: 0.7rem;
		font-weight: 800;
		color: #b8860b;
	}

	.mission-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.mission-desc {
		font-size: 0.8rem;
		color: #4a5568;
		line-height: 1.4;
		margin: 0 0 1.25rem;
		flex-grow: 1;
	}

	.item-actions {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 0.5rem;
		padding-top: 0.75rem;
		border-top: 1px solid #ded8cc;
	}

	.btn-mission-go {
		font-size: 0.75rem;
		font-weight: 700;
		color: #ffffff;
		background: #1e3a5f;
		padding: 0.4rem 0.75rem;
		border-radius: 4px;
		text-decoration: none;
	}

	.btn-subtle {
		font-size: 0.7rem;
		color: #718096;
		background: none;
		border: none;
		cursor: pointer;
		text-decoration: underline;
	}

	.mono { font-family: monospace; }
</style>
