<script lang="ts">
	let { data } = $props<{ data: { currentIssue: any; archive: any[] } }>();

	let issue = $derived(data?.currentIssue || null);
	let archive = $derived(data?.archive || []);

	let copiedType = $state<'discord' | 'md' | null>(null);

	function getDiscordAnnouncement(): string {
		if (!issue) return '';
		return `📢 **${issue.title}**\n\n${issue.summary}\n\n🏆 **Top Proof of Work Mingguan:**\n` +
			(issue.top_pows || []).slice(0, 3).map((p: any, i: number) => `${i + 1}. **${p.title}** oleh @${p.author_username} (${p.endorsements_count} upvotes)`).join('\n') +
			`\n\n🛡️ **Top Oral Defense Architects:**\n` +
			(issue.top_defenders || []).slice(0, 3).map((d: any, i: number) => `⭐ **${d.defender_name}** (@${d.defender_username}) — Skor ${d.score}/100`).join('\n') +
			`\n\n💼 **Lowongan Aktif Terpopuler:**\n` +
			(issue.featured_jobs || []).slice(0, 2).map((j: any) => `• ${j.title} di **${j.company_name}** (${j.location_type})`).join('\n') +
			`\n\n👉 Baca edisi lengkap di: https://rpl-ai-curriculum.couple-romance.workers.dev/explore/digest?issue=${issue.issue_number}`;
	}

	function getMarkdownNewsletter(): string {
		if (!issue) return '';
		return `# ${issue.title}
*Published on ${issue.published_at ? new Date(issue.published_at).toLocaleDateString('id-ID', { dateStyle: 'long' }) : 'September 2026'}*

${issue.summary}

## 📊 Community Pulse
- **Total Verified PoWs**: ${issue.stats?.totalPows || 0}
- **Community Endorsements**: ${issue.stats?.totalEndorsements || 0}
- **Active Edge Positions**: ${issue.stats?.activeJobs || 0}

---

## 🏆 Top Community Proof of Work
${(issue.top_pows || []).map((p: any, i: number) => `### ${i + 1}. ${p.title}
- **Author**: ${p.author_name} (@${p.author_username})
- **Upvotes**: ${p.endorsements_count} ⭐
- **Integrity**: \`${p.sha256_hash ? p.sha256_hash.substring(0, 16) + '...' : 'Verified'}\`
- **Link**: https://rpl-ai-curriculum.couple-romance.workers.dev/verify/pow/${p.id}
`).join('\n')}

---

## 🛡️ Top Architecture Defense Champions
${(issue.top_defenders || []).map((d: any, i: number) => `- **${d.defender_name}** (@${d.defender_username}) — Skor: **${d.score}/100**
  *Critique*: ${d.critique ? d.critique.substring(0, 120) + '...' : 'Lulus verifikasi arsitektur edge tanpa catatan kritis.'}
`).join('\n')}

---

## 💼 Featured Engineering Roles
${(issue.featured_jobs || []).map((j: any) => `- **${j.title}** di **${j.company_name}** (${j.location_type})
  Min Defense Score: ${j.min_defense_score}/100 | Kompensasi: ${j.salary_range || 'Kompetitif'}
  Apply 1-Click: https://rpl-ai-curriculum.couple-romance.workers.dev/jobs
`).join('\n')}

---
*NextWork LMS Weekly Digest — Open Edge Architecture Curriculum*`;
	}

	function copyText(text: string, type: 'discord' | 'md') {
		navigator.clipboard.writeText(text);
		copiedType = type;
		setTimeout(() => { copiedType = null; }, 2500);
	}
</script>

<svelte:head>
	<title>{issue ? issue.title : 'Weekly PoW Community Digest'} — NextWork</title>
</svelte:head>

<div class="digest-page">
	<!-- Top Navigation Banner -->
	<header class="digest-header">
		<div class="digest-container">
			<div class="breadcrumb">
				<a href="/explore/learnlists">← LearnLists</a>
				<span>/</span>
				<span>Komunitas</span>
				<span>/</span>
				<span class="active">Weekly Digest</span>
			</div>

			{#if issue}
				<div class="header-main">
					<div class="header-titles">
						<div class="issue-pill">EDISI #{issue.issue_number}</div>
						<h1>{issue.title}</h1>
						<p class="subtitle">{issue.summary}</p>
						<span class="pub-date">
							📅 Diterbitkan pada: {issue.published_at ? new Date(issue.published_at).toLocaleDateString('id-ID', { dateStyle: 'full' }) : '25 September 2026'}
						</span>
					</div>

					<div class="broadcast-actions">
						<button
							type="button"
							class="btn btn-discord"
							onclick={() => copyText(getDiscordAnnouncement(), 'discord')}
						>
							{copiedType === 'discord' ? '✓ Disalin ke Clipboard!' : '💬 Copy Discord Broadcast'}
						</button>
						<button
							type="button"
							class="btn btn-md"
							onclick={() => copyText(getMarkdownNewsletter(), 'md')}
						>
							{copiedType === 'md' ? '✓ Disalin ke Clipboard!' : '📑 Copy MD Newsletter'}
						</button>
					</div>
				</div>

				<!-- Stats Bar -->
				<div class="pulse-bar">
					<div class="pulse-item">
						<span class="pulse-val">{issue.stats?.totalPows || 0}</span>
						<span class="pulse-lbl">Proof of Work Terverifikasi</span>
					</div>
					<div class="pulse-item">
						<span class="pulse-val">{issue.stats?.totalEndorsements || 0}</span>
						<span class="pulse-lbl">Total Peer Endorsements</span>
					</div>
					<div class="pulse-item">
						<span class="pulse-val">{issue.stats?.activeJobs || 0}</span>
						<span class="pulse-lbl">Lowongan Edge Aktif</span>
					</div>
					<div class="pulse-item">
						<span class="pulse-val">0ms</span>
						<span class="pulse-lbl">Workers V8 Cold-Start</span>
					</div>
				</div>
			{/if}
		</div>
	</header>

	<main class="digest-container content-wrapper">
		{#if !issue}
			<div class="empty-digest">
				<p>Belum ada edisi buletin mingguan yang diterbitkan.</p>
			</div>
		{:else}
			<div class="digest-layout">
				<!-- Main Column -->
				<div class="digest-body">
					<!-- Section 1: Top Proof of Work -->
					<section class="digest-section">
						<div class="section-head">
							<span class="sec-num">01</span>
							<h2>🏆 Top Community Proof of Work (PoW)</h2>
						</div>

						<div class="pow-cards-list">
							{#each issue.top_pows || [] as pow, idx}
								<div class="pow-card">
									<div class="pow-rank">#{idx + 1}</div>
									<div class="pow-content">
										<div class="pow-title-row">
											<h3 class="pow-title">{pow.title}</h3>
											<span class="upvote-badge">⭐ {pow.endorsements_count} Upvotes</span>
										</div>

										<div class="pow-meta-row">
											<div class="author-info">
												{#if pow.author_avatar}
													<img src={pow.author_avatar} alt={pow.author_name} class="avatar" />
												{:else}
													<div class="avatar-fallback">{(pow.author_name || 'U').charAt(0)}</div>
												{/if}
												<span class="author-name">{pow.author_name}</span>
												<span class="author-handle">@{pow.author_username}</span>
											</div>

											{#if pow.sha256_hash}
												<span class="hash-tag">
													🔒 {pow.sha256_hash.substring(0, 14)}...
												</span>
											{/if}
										</div>
									</div>

									<div class="pow-actions">
										<a href="/verify/pow/{pow.id}" target="_blank" class="btn-inspect">
											Verifikasi PoW ↗
										</a>
									</div>
								</div>
							{/each}
						</div>
					</section>

					<!-- Section 2: Oral Defense Champions -->
					<section class="digest-section">
						<div class="section-head">
							<span class="sec-num">02</span>
							<h2>🛡️ Architecture Defense Champions</h2>
						</div>

						<div class="defenders-grid">
							{#each issue.top_defenders || [] as def}
								<div class="defender-card">
									<div class="def-head">
										<div class="def-user">
											<span class="def-name">{def.defender_name}</span>
											<span class="def-username">@{def.defender_username}</span>
										</div>
										<div class="score-box">
											<span class="score-val">{def.score}</span>
											<span class="score-max">/100</span>
										</div>
									</div>

									<p class="def-critique">
										"{def.critique || 'Lulus evaluasi AI Oral Defense dengan pemahaman solid terkait V8 isolates, micro-caching, dan transaksi D1 ACID.'}"
									</p>

									<div class="def-footer">
										<a href="/portfolio/{def.defender_username}" class="def-link">
											Lihat Portofolio Lengkap →
										</a>
									</div>
								</div>
							{/each}
						</div>
					</section>

					<!-- Section 3: Featured Jobs -->
					<section class="digest-section">
						<div class="section-head">
							<span class="sec-num">03</span>
							<h2>💼 Lowongan Edge & Distributed Systems</h2>
						</div>

						<div class="jobs-list">
							{#each issue.featured_jobs || [] as job}
								<div class="job-card">
									<div class="job-info">
										<h3 class="job-title">{job.title}</h3>
										<div class="job-company-row">
											<span class="comp-name">{job.company_name}</span>
											<span class="loc-badge">{job.location_type}</span>
											{#if job.salary_range}
												<span class="salary-tag">{job.salary_range}</span>
											{/if}
										</div>
									</div>

									<div class="job-req">
										<span class="defense-req">Min Defense: <strong>{job.min_defense_score}/100</strong></span>
										<a href="/jobs" class="btn-apply-job">
											1-Click Apply →
										</a>
									</div>
								</div>
							{/each}
						</div>
					</section>
				</div>

				<!-- Sidebar Archive -->
				<aside class="digest-sidebar">
					<div class="sidebar-box">
						<h3>Arsip Edisi Mingguan</h3>
						{#if archive.length === 0}
							<p class="empty-archive">Belum ada arsip edisi lain.</p>
						{:else}
							<div class="archive-list">
								{#each archive as arch}
									<a
										href="/explore/digest?issue={arch.issue_number}"
										class="archive-item"
										class:current={arch.issue_number === issue.issue_number}
									>
										<span class="arch-issue">Edisi #{arch.issue_number}</span>
										<span class="arch-title">{arch.title}</span>
										<span class="arch-date">
											{arch.published_at ? new Date(arch.published_at).toLocaleDateString('id-ID', { month: 'short', day: 'numeric' }) : ''}
										</span>
									</a>
								{/each}
							</div>
						{/if}
					</div>

					<div class="sidebar-box subscribe-box">
						<h3>Sindikasi Konten</h3>
						<p>Dapatkan feed data talent dan Proof of Work terverifikasi untuk parser recruiter internal:</p>
						<div class="syndicate-links">
							<a href="/api/explore/talent/feed.json" target="_blank" class="syn-link">
								📡 JSON Feed v1.1
							</a>
							<a href="/api/explore/talent/feed.xml" target="_blank" class="syn-link">
								📰 RSS 2.0 XML
							</a>
						</div>
					</div>
				</aside>
			</div>
		{/if}
	</main>
</div>

<style>
	:global(:root) {
		--academic-blue: #1E3A5F;
		--academic-cream: #F8F6F1;
		--academic-khaki: #DED8CC;
		--academic-green: #2D7A4F;
		--academic-warning: #B8860B;
		--academic-brick: #A63D40;
		--academic-border: #0F172A;
		--academic-text: #0F172A;
		--academic-muted: #556270;
	}

	.digest-page {
		background-color: var(--academic-cream);
		min-height: 100vh;
		color: var(--academic-text);
		font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
		padding-bottom: 60px;
	}

	.digest-container {
		max-width: 1300px;
		margin: 0 auto;
		padding: 0 24px;
	}

	.digest-header {
		background: #ffffff;
		border-bottom: 2px solid var(--academic-border);
		padding: 24px 0 0;
	}

	.breadcrumb {
		font-size: 13px;
		color: var(--academic-muted);
		display: flex;
		gap: 8px;
		margin-bottom: 12px;
	}

	.breadcrumb a {
		color: var(--academic-blue);
		text-decoration: none;
		font-weight: 600;
	}

	.breadcrumb .active {
		font-weight: 700;
		color: var(--academic-text);
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 20px;
		flex-wrap: wrap;
		margin-bottom: 20px;
	}

	.issue-pill {
		font-size: 11px;
		font-weight: 800;
		background: var(--academic-blue);
		color: #ffffff;
		display: inline-block;
		padding: 3px 8px;
		letter-spacing: 0.5px;
		margin-bottom: 6px;
	}

	.header-titles h1 {
		font-size: 26px;
		font-weight: 800;
		color: var(--academic-blue);
		margin: 0 0 6px 0;
		letter-spacing: -0.5px;
	}

	.subtitle {
		font-size: 14px;
		color: var(--academic-muted);
		margin: 0 0 6px 0;
		max-width: 760px;
		line-height: 1.4;
	}

	.pub-date {
		font-size: 12px;
		color: var(--academic-muted);
		font-weight: 600;
	}

	.broadcast-actions {
		display: flex;
		gap: 10px;
		flex-wrap: wrap;
	}

	.btn {
		display: inline-flex;
		align-items: center;
		gap: 6px;
		padding: 8px 14px;
		font-size: 13px;
		font-weight: 700;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		color: var(--academic-text);
		text-decoration: none;
		cursor: pointer;
		border-radius: 0;
	}

	.btn-discord {
		background: #5865f2;
		color: #ffffff;
		border-color: #5865f2;
	}

	.btn-discord:hover {
		background: #4752c4;
	}

	.btn-md:hover {
		background: #ece7dc;
	}

	/* Pulse Bar */
	.pulse-bar {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		border-top: 1px solid var(--academic-khaki);
		margin-top: 16px;
	}

	@media (max-width: 768px) {
		.pulse-bar {
			grid-template-columns: 1fr 1fr;
		}
	}

	.pulse-item {
		padding: 12px 16px;
		border-right: 1px solid var(--academic-khaki);
		display: flex;
		flex-direction: column;
	}

	.pulse-item:last-child {
		border-right: none;
	}

	.pulse-val {
		font-size: 20px;
		font-weight: 900;
		color: var(--academic-blue);
	}

	.pulse-lbl {
		font-size: 11px;
		color: var(--academic-muted);
		font-weight: 700;
	}

	/* Content Layout */
	.content-wrapper {
		margin-top: 24px;
	}

	.digest-layout {
		display: grid;
		grid-template-columns: 1fr 340px;
		gap: 24px;
		align-items: start;
	}

	@media (max-width: 960px) {
		.digest-layout {
			grid-template-columns: 1fr;
		}
	}

	.digest-body {
		display: flex;
		flex-direction: column;
		gap: 24px;
	}

	.digest-section {
		background: #ffffff;
		border: 2px solid var(--academic-border);
		padding: 20px;
	}

	.section-head {
		display: flex;
		align-items: center;
		gap: 12px;
		margin-bottom: 16px;
		border-bottom: 2px solid var(--academic-border);
		padding-bottom: 10px;
	}

	.sec-num {
		font-size: 14px;
		font-weight: 900;
		background: var(--academic-blue);
		color: #ffffff;
		padding: 2px 8px;
	}

	.section-head h2 {
		font-size: 16px;
		font-weight: 800;
		margin: 0;
		color: var(--academic-blue);
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	/* PoW Card */
	.pow-cards-list {
		display: flex;
		flex-direction: column;
		gap: 12px;
	}

	.pow-card {
		display: flex;
		align-items: center;
		gap: 14px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 12px;
	}

	.pow-rank {
		font-size: 18px;
		font-weight: 900;
		color: var(--academic-blue);
		width: 32px;
		text-align: center;
	}

	.pow-content {
		flex: 1;
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.pow-title-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 10px;
	}

	.pow-title {
		font-size: 14px;
		font-weight: 800;
		margin: 0;
		color: var(--academic-text);
	}

	.upvote-badge {
		font-size: 11px;
		font-weight: 700;
		background: #fef3c7;
		color: #92400e;
		border: 1px solid #d97706;
		padding: 2px 6px;
		white-space: nowrap;
	}

	.pow-meta-row {
		display: flex;
		align-items: center;
		gap: 12px;
		flex-wrap: wrap;
	}

	.author-info {
		display: flex;
		align-items: center;
		gap: 6px;
	}

	.avatar {
		width: 20px;
		height: 20px;
		border-radius: 0;
		border: 1px solid var(--academic-border);
	}

	.avatar-fallback {
		width: 20px;
		height: 20px;
		background: var(--academic-khaki);
		font-size: 11px;
		font-weight: 800;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.author-name {
		font-size: 12px;
		font-weight: 700;
	}

	.author-handle {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.hash-tag {
		font-family: monospace;
		font-size: 11px;
		background: #ffffff;
		border: 1px solid var(--academic-khaki);
		padding: 1px 4px;
		color: var(--academic-muted);
	}

	.btn-inspect {
		font-size: 12px;
		font-weight: 700;
		padding: 6px 10px;
		border: 1px solid var(--academic-border);
		background: #ffffff;
		color: var(--academic-blue);
		text-decoration: none;
		white-space: nowrap;
	}

	.btn-inspect:hover {
		background: var(--academic-blue);
		color: #ffffff;
	}

	/* Defenders Grid */
	.defenders-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 12px;
	}

	@media (max-width: 640px) {
		.defenders-grid {
			grid-template-columns: 1fr;
		}
	}

	.defender-card {
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 12px;
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.def-head {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
	}

	.def-user {
		display: flex;
		flex-direction: column;
	}

	.def-name {
		font-size: 13px;
		font-weight: 800;
	}

	.def-username {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.score-box {
		background: #e8f5e9;
		border: 1px solid var(--academic-green);
		padding: 2px 6px;
	}

	.score-val {
		font-size: 14px;
		font-weight: 900;
		color: var(--academic-green);
	}

	.score-max {
		font-size: 10px;
		color: var(--academic-muted);
	}

	.def-critique {
		font-size: 12px;
		font-style: italic;
		color: var(--academic-text);
		margin: 0;
		line-height: 1.4;
	}

	.def-footer {
		margin-top: auto;
		padding-top: 4px;
	}

	.def-link {
		font-size: 11px;
		font-weight: 700;
		color: var(--academic-blue);
		text-decoration: underline;
	}

	/* Jobs List */
	.jobs-list {
		display: flex;
		flex-direction: column;
		gap: 10px;
	}

	.job-card {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 14px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		padding: 12px;
		flex-wrap: wrap;
	}

	.job-title {
		font-size: 14px;
		font-weight: 800;
		margin: 0 0 4px 0;
	}

	.job-company-row {
		display: flex;
		gap: 8px;
		align-items: center;
		font-size: 12px;
	}

	.comp-name { font-weight: 700; color: var(--academic-blue); }

	.loc-badge {
		font-size: 10px;
		font-weight: 700;
		background: #ffffff;
		border: 1px solid var(--academic-khaki);
		padding: 1px 5px;
	}

	.salary-tag {
		font-size: 11px;
		color: var(--academic-green);
		font-weight: 700;
	}

	.job-req {
		display: flex;
		align-items: center;
		gap: 10px;
	}

	.defense-req {
		font-size: 11px;
		color: var(--academic-muted);
	}

	.btn-apply-job {
		font-size: 12px;
		font-weight: 800;
		background: var(--academic-blue);
		color: #ffffff;
		text-decoration: none;
		padding: 6px 12px;
		border: 1px solid var(--academic-border);
	}

	/* Sidebar */
	.digest-sidebar {
		display: flex;
		flex-direction: column;
		gap: 16px;
	}

	.sidebar-box {
		background: #ffffff;
		border: 2px solid var(--academic-border);
		padding: 16px;
	}

	.sidebar-box h3 {
		font-size: 13px;
		font-weight: 800;
		margin: 0 0 12px 0;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		border-bottom: 1px solid var(--academic-khaki);
		padding-bottom: 6px;
	}

	.archive-list {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.archive-item {
		display: flex;
		flex-direction: column;
		padding: 8px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-khaki);
		text-decoration: none;
		color: var(--academic-text);
	}

	.archive-item:hover,
	.archive-item.current {
		background: #ffffff;
		border-color: var(--academic-border);
		border-left: 4px solid var(--academic-blue);
	}

	.arch-issue {
		font-size: 10px;
		font-weight: 800;
		color: var(--academic-blue);
	}

	.arch-title {
		font-size: 12px;
		font-weight: 700;
	}

	.arch-date {
		font-size: 10px;
		color: var(--academic-muted);
		margin-top: 2px;
	}

	.subscribe-box p {
		font-size: 12px;
		color: var(--academic-muted);
		margin: 0 0 10px 0;
		line-height: 1.4;
	}

	.syndicate-links {
		display: flex;
		flex-direction: column;
		gap: 6px;
	}

	.syn-link {
		font-size: 12px;
		font-weight: 700;
		padding: 6px;
		background: var(--academic-cream);
		border: 1px solid var(--academic-border);
		color: var(--academic-blue);
		text-decoration: none;
	}

	.syn-link:hover {
		background: #ece7dc;
	}

	.empty-digest,
	.empty-archive {
		font-size: 13px;
		color: var(--academic-muted);
		text-align: center;
		padding: 20px;
	}
</style>
