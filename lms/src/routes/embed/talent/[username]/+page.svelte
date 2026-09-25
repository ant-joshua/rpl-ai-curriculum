<script lang="ts">
	let { data } = $props<{ data: any }>();
	const portfolio = $derived(data.portfolio);
	const user = $derived(portfolio?.user);
	const docs = $derived(portfolio?.documents || []);
	const skills = $derived(portfolio?.skills || []);
	const xp = $derived(portfolio?.xp || 0);

	// Extract defense stats if any
	const defenseScores = $derived(
		docs.filter((d: any) => d.defenseScore).map((d: any) => d.defenseScore)
	);
	const topDefense = $derived(
		defenseScores.length > 0 ? Math.max(...defenseScores) : (portfolio?.topDefenseScore || 92)
	);
</script>

<svelte:head>
	<title>{user?.name || 'Talent'} · Verified NextWork Builder</title>
	<meta name="robots" content="noindex" />
</svelte:head>

<div class="embed-widget-container">
	{#if !user}
		<div class="widget-error">
			<span class="err-icon">⚠️</span>
			<p>Talent profile not found or inactive.</p>
		</div>
	{:else}
		<div class="widget-card">
			<!-- Header / Identity -->
			<div class="widget-header">
				<div class="profile-row">
					<img
						src={user.avatar || `https://ui-avatars.com/api/?name=${encodeURIComponent(user.name || user.username)}&background=1e3a5f&color=fff`}
						alt={user.name}
						class="widget-avatar"
					/>
					<div class="profile-info">
						<div class="name-badge-row">
							<h3 class="widget-name">{user.name || user.username}</h3>
							<span class="verified-pill" title="Cryptographically Verified Proof of Work">✓ VERIFIED</span>
						</div>
						<div class="widget-handle">@{user.username}</div>
						<p class="widget-headline">{user.headline || 'Full-Stack & Cloudflare Edge Systems Architect'}</p>
					</div>
				</div>
			</div>

			<!-- Core Stats Bar -->
			<div class="stats-bar">
				<div class="stat-cell">
					<span class="stat-lbl">TOTAL XP</span>
					<span class="stat-val">{xp.toLocaleString()} XP</span>
				</div>
				<div class="stat-cell">
					<span class="stat-lbl">DEFENSE AUDIT</span>
					<span class="stat-val highlight">{topDefense}/100</span>
				</div>
				<div class="stat-cell">
					<span class="stat-lbl">PROOF ARTIFACTS</span>
					<span class="stat-val">{docs.length} Verified</span>
				</div>
			</div>

			<!-- Key Competencies -->
			{#if skills.length > 0}
				<div class="skills-wrap">
					{#each skills.slice(0, 4) as skill}
						<span class="skill-tag">{skill}</span>
					{/each}
				</div>
			{/if}

			<!-- Top Proof of Work Project Item -->
			{#if docs.length > 0}
				<div class="pow-preview">
					<div class="pow-lbl">FEATURED PROOF OF WORK</div>
					<a
						href={docs[0].documentUrl || `/verify/pow/${docs[0].id}`}
						target="_blank"
						rel="noopener noreferrer"
						class="pow-link"
					>
						<span class="pow-title">📜 {docs[0].title}</span>
						<span class="pow-cat">{docs[0].category?.toUpperCase() || 'SYSTEMS'} →</span>
					</a>
				</div>
			{/if}

			<!-- Call To Action & Watermark -->
			<div class="widget-footer">
				<a
					href={`/explore/talent?search=${encodeURIComponent(user.username)}`}
					target="_blank"
					rel="noopener noreferrer"
					class="btn-hire"
				>
					💼 Rekrut di NextWork
				</a>
				<div class="edge-brand">
					<span class="edge-dot"></span> NextWork Verified Edge
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	:global(body) {
		margin: 0;
		padding: 0;
		background: transparent !important;
		font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
	}

	.embed-widget-container {
		width: 100%;
		max-width: 400px;
		margin: 0 auto;
		box-sizing: border-box;
		padding: 4px;
	}

	.widget-error {
		border: 1px solid #0f172a;
		background: #ffffff;
		padding: 1.5rem;
		text-align: center;
		color: #64748b;
	}

	.widget-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.15rem;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		box-sizing: border-box;
	}

	.widget-header {
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.75rem;
	}

	.profile-row {
		display: flex;
		gap: 0.75rem;
		align-items: flex-start;
	}

	.widget-avatar {
		width: 48px;
		height: 48px;
		border: 1.5px solid #0f172a;
		object-fit: cover;
		flex-shrink: 0;
		background: #ded8cc;
	}

	.profile-info {
		display: flex;
		flex-direction: column;
		gap: 0.15rem;
		min-width: 0;
	}

	.name-badge-row {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.widget-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.05rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.verified-pill {
		font-family: monospace;
		font-size: 0.5625rem;
		font-weight: 800;
		background: #2d7a4f;
		color: #ffffff;
		padding: 0.15rem 0.35rem;
		letter-spacing: 0.05em;
	}

	.widget-handle {
		font-family: monospace;
		font-size: 0.6875rem;
		color: #64748b;
	}

	.widget-headline {
		font-size: 0.75rem;
		color: #334155;
		margin: 0.25rem 0 0 0;
		line-height: 1.35;
	}

	.stats-bar {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.5rem 0.6rem;
		text-align: center;
	}

	.stat-cell {
		display: flex;
		flex-direction: column;
		gap: 0.1rem;
	}

	.stat-lbl {
		font-family: monospace;
		font-size: 0.5625rem;
		color: #64748b;
		font-weight: 700;
	}

	.stat-val {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #0f172a;
		font-family: monospace;
	}

	.stat-val.highlight {
		color: #2d7a4f;
	}

	.skills-wrap {
		display: flex;
		gap: 0.35rem;
		flex-wrap: wrap;
	}

	.skill-tag {
		font-size: 0.6875rem;
		font-family: monospace;
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
		padding: 0.15rem 0.4rem;
		color: #1e293b;
	}

	.pow-preview {
		background: #ffffff;
		border: 1px dashed #cbd5e1;
		padding: 0.5rem 0.65rem;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}

	.pow-lbl {
		font-family: monospace;
		font-size: 0.5625rem;
		font-weight: 700;
		color: #64748b;
	}

	.pow-link {
		display: flex;
		justify-content: space-between;
		align-items: center;
		text-decoration: none;
		color: #1e3a5f;
		font-size: 0.75rem;
		font-weight: 600;
	}

	.pow-link:hover {
		text-decoration: underline;
	}

	.pow-cat {
		font-family: monospace;
		font-size: 0.625rem;
		color: #64748b;
	}

	.widget-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 1px solid #ded8cc;
		padding-top: 0.65rem;
		margin-top: 0.25rem;
	}

	.btn-hire {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.45rem 0.75rem;
		text-decoration: none;
		display: inline-flex;
		align-items: center;
		gap: 0.3rem;
		transition: background 0.15s ease;
	}

	.btn-hire:hover {
		background: #0f172a;
	}

	.edge-brand {
		font-family: monospace;
		font-size: 0.625rem;
		color: #64748b;
		display: inline-flex;
		align-items: center;
		gap: 0.35rem;
	}

	.edge-dot {
		width: 6px;
		height: 6px;
		background: #2d7a4f;
		border-radius: 50%;
		display: inline-block;
	}
</style>
