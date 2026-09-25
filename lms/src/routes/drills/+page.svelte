<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface Drill {
		id: string;
		slug: string;
		title: string;
		severity: string;
		system_context: string;
		xp_reward: number;
		userStatus: string;
		userScore: number;
	}

	let drills = $state<Drill[]>([]);
	let isLoading = $state(true);

	onMount(async () => {
		try {
			const res = await fetch('/api/drills');
			if (res.ok) {
				const json = await res.json();
				if (json.success) {
					drills = json.drills;
				}
			}
		} catch (e) {
			addToast('Gagal memuat daftar incident drills.', 'error');
		} finally {
			isLoading = false;
		}
	});
</script>

<svelte:head>
	<title>SRE Incident Drills & Chaos Simulator | NextWork</title>
</svelte:head>

<div class="drills-hub">
	<div class="nav-bar">
		<a href="/projects" class="btn-back">← Kembali ke Proyek</a>
		<div class="brand-tag">🚨 SRE INCIDENT ROOM</div>
	</div>

	<header class="header">
		<div class="header-pre">PRODUCTION CHAOS ENGINEERING</div>
		<h1 class="page-title">SRE Incident Simulator</h1>
		<p class="page-subtitle">
			Hadapi skenario outage produksi dunia nyata. Analisis log stream, korelasi metric lonjakan latency, temukan akar masalah, terapkan patch, dan selesaikan post-mortem report.
		</p>
		<div style="margin-top: 16px;">
			<a href="/drills/incident-drill" class="btn-live-war-room" style="display: inline-flex; align-items: center; gap: 8px; background: #a63d40; color: #ffffff; padding: 10px 18px; font-weight: 800; font-size: 13px; text-decoration: none; border: 2px solid #0f172a;">
				🚨 Buka Live Incident War Room (SEV-1 Simulator) →
			</a>
		</div>
	</header>

	{#if isLoading}
		<div class="loading-box">
			<div class="spinner">⏳</div>
			<p>Menghubungkan ke monitoring stream...</p>
		</div>
	{:else if drills.length === 0}
		<div class="empty-box">
			<p>Tidak ada skenario insiden aktif saat ini.</p>
		</div>
	{:else}
		<div class="drills-grid">
			{#each drills as drill}
				<div class="drill-card" class:resolved={drill.userStatus === 'resolved'}>
					<div class="card-meta">
						<span class="severity-badge sev-{drill.severity.startsWith('P1') ? 'p1' : 'p2'}">
							{drill.severity}
						</span>
						{#if drill.userStatus === 'resolved'}
							<span class="status-badge resolved">✅ RESOLVED (+{drill.xp_reward} XP)</span>
						{:else}
							<span class="status-badge active">🔥 ACTIVE OUTAGE</span>
						{/if}
					</div>

					<h2 class="drill-title">{drill.title}</h2>
					<p class="drill-desc">{drill.system_context}</p>

					<div class="card-footer">
						<span class="reward-tag">🏆 +{drill.xp_reward} XP Reward</span>
						<a href="/drills/{drill.slug}" class="btn-triage">
							{drill.userStatus === 'resolved' ? 'Review Post-Mortem →' : 'Enter Incident Room →'}
						</a>
					</div>
				</div>
			{/each}
		</div>
	{/if}
</div>

<style>
	.drills-hub {
		max-width: 1000px;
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
		color: #a63d40;
		background: #fff5f5;
		border: 1px solid #fed7d7;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 2rem;
	}

	.header-pre {
		font-size: 0.72rem;
		font-weight: 700;
		color: #a63d40;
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

	.drills-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(400px, 1fr));
		gap: 1.5rem;
	}

	.drill-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		transition: border-color 0.15s;
	}

	.drill-card:hover {
		border-color: #1e3a5f;
	}

	.drill-card.resolved {
		border-left: 4px solid #2d7a4f;
	}

	.card-meta {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.severity-badge {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
	}

	.sev-p1 {
		background: #fff5f5;
		color: #a63d40;
		border: 1px solid #fed7d7;
	}

	.sev-p2 {
		background: #fffaf0;
		color: #b8860b;
		border: 1px solid #feebc8;
	}

	.status-badge {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
	}

	.status-badge.resolved {
		background: #f0fdf4;
		color: #2d7a4f;
		border: 1px solid #bbf7d0;
	}

	.status-badge.active {
		background: #fef2f2;
		color: #b91c1c;
		border: 1px solid #fecaca;
	}

	.drill-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.drill-desc {
		font-size: 0.88rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 1.25rem;
		flex: 1;
	}

	.card-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 1px solid #f1eee7;
		padding-top: 1rem;
	}

	.reward-tag {
		font-size: 0.78rem;
		font-weight: 700;
		color: #b8860b;
	}

	.btn-triage {
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 4px;
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 0.85rem;
		text-decoration: none;
	}

	.btn-triage:hover {
		background: #142841;
	}

	.loading-box, .empty-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 3rem;
		text-align: center;
		color: #718096;
	}
</style>
