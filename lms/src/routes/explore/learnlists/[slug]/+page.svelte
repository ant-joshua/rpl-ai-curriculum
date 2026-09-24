<script lang="ts">
	import { browser } from '$app/environment';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			learnlist: any;
		};
	}>();

	let learnlist = $state(data.learnlist);
	let isEnrolling = $state(false);
	let isClaiming = $state(false);
	let isBookmarking = $state(false);
	let copiedLink = $state(false);

	async function handleEnroll() {
		if (!learnlist) return;
		isEnrolling = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'enroll' }),
			});
			const json = await res.json();
			if (json.success) {
				learnlist.enrollment.isEnrolled = true;
				addToast(`Enrolled in ${learnlist.title}!`, 'success');
			} else {
				addToast(json.error || 'Failed to enroll.', 'error');
			}
		} catch (e) {
			addToast('Network error enrolling in track.', 'error');
		} finally {
			isEnrolling = false;
		}
	}

	async function handleToggleBookmark() {
		if (!learnlist) return;
		isBookmarking = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'bookmark' }),
			});
			const json = await res.json();
			if (json.success) {
				learnlist.isBookmarked = json.isBookmarked;
				addToast(json.message, 'success');
			} else {
				addToast(json.error || 'Failed to bookmark.', 'error');
			}
		} catch (e) {
			addToast('Network error.', 'error');
		} finally {
			isBookmarking = false;
		}
	}

	async function handleCopyLink() {
		if (!browser) return;
		try {
			await navigator.clipboard.writeText(window.location.href);
			copiedLink = true;
			addToast('Shareable link copied to clipboard!', 'success');
			setTimeout(() => {
				copiedLink = false;
			}, 2500);
		} catch (e) {
			addToast('Failed to copy link.', 'error');
		}
	}

	async function handleClaimCertificate() {
		if (!learnlist) return;
		isClaiming = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'claim_certificate' }),
			});
			const json = await res.json();
			if (json.success && json.data) {
				learnlist.enrollment.certificateId = json.data.certificateId;
				addToast('Specialization Certificate Claimed! (+250 XP)', 'success');
				window.location.href = `/certificates/track/${json.data.certificateId}`;
			} else {
				addToast(json.error || 'Failed to claim certificate.', 'error');
			}
		} catch (e) {
			addToast('Network error claiming certificate.', 'error');
		} finally {
			isClaiming = false;
		}
	}
</script>

<svelte:head>
	{#if learnlist}
		<title>{learnlist.title} — LearnList Roadmap | NextWork</title>
		<meta name="description" content={learnlist.description} />
	{:else}
		<title>LearnList Not Found | NextWork</title>
	{/if}
</svelte:head>

{#if !learnlist}
	<div class="not-found-container">
		<div class="not-found-card">
			<div class="not-found-icon">🔍</div>
			<h1>LearnList Not Found</h1>
			<p>Track yang kamu cari tidak ditemukan atau telah diarsipkan.</p>
			<a href="/explore/learnlists" class="btn-back">← Back to All LearnLists</a>
		</div>
	</div>
{:else}
	<div class="learnlist-detail-page">
		<!-- Top Breadcrumbs -->
		<div class="top-nav-bar">
			<div class="nav-inner">
				<a href="/explore/learnlists" class="breadcrumb-link">← All LearnLists</a>
				<span class="bc-sep">/</span>
				<span class="bc-cat">{learnlist.category.toUpperCase()}</span>
				<span class="bc-sep">/</span>
				<span class="bc-current">{learnlist.title}</span>
			</div>
		</div>

		<!-- Hero Section -->
		<header class="roadmap-hero">
			<div class="hero-content">
				<div class="hero-badges">
					<span class="badge-cat">{learnlist.category.toUpperCase()} ROADMAP</span>
					<span class="badge-level">{learnlist.level}</span>
					<span class="badge-hours">⏱️ {learnlist.estimatedHours} Hours Total</span>
					<span class="badge-projects">📦 {learnlist.totalProjects} Projects</span>
				</div>

				<h1 class="hero-title">{learnlist.title}</h1>
				<p class="hero-desc">{learnlist.description}</p>

				<!-- Action Buttons -->
				<div class="hero-actions">
					{#if learnlist.isFullyCompleted && !learnlist.enrollment.certificateId}
						<button class="btn-claim-cert" disabled={isClaiming} onclick={handleClaimCertificate}>
							<span>🎓 Claim Verified Certificate (+250 XP)</span>
						</button>
					{:else if learnlist.enrollment.certificateId}
						<a href={`/certificates/track/${learnlist.enrollment.certificateId}`} class="btn-view-cert">
							<span>🏆 View Verified Certificate</span>
						</a>
					{:else if !learnlist.enrollment.isEnrolled}
						<button class="btn-enroll" disabled={isEnrolling} onclick={handleEnroll}>
							<span>⚡ Enroll in Track (+50 XP)</span>
						</button>
					{:else}
						<div class="enrolled-indicator">
							<span class="enrolled-dot"></span>
							<span>Enrolled in Track</span>
						</div>
					{/if}

					<button class="btn-action-secondary" onclick={handleToggleBookmark} disabled={isBookmarking}>
						<span>{learnlist.isBookmarked ? '❤️ Bookmarked' : '🤍 Bookmark'}</span>
					</button>

					<button class="btn-action-secondary" onclick={handleCopyLink}>
						<span>{copiedLink ? '✓ Copied!' : '🔗 Share Link'}</span>
					</button>
				</div>
			</div>
		</header>

		<!-- Main Layout: Parts & Sidebar -->
		<div class="main-layout">
			<!-- Left Column: Parts & Project Roadmap -->
			<div class="roadmap-column">
				<!-- Overall Progress Banner -->
				<div class="overall-progress-card">
					<div class="op-header">
						<div>
							<div class="op-label">TRACK PROGRESS</div>
							<div class="op-status">
								<strong>{learnlist.completedProjects}</strong> of <strong>{learnlist.totalProjects}</strong> milestones completed
							</div>
						</div>
						<div class="op-percentage">{learnlist.progressPercent}%</div>
					</div>
					<div class="op-bar-bg">
						<div class="op-bar-fill" style={`width: ${learnlist.progressPercent}%`}></div>
					</div>
				</div>

				<!-- Parts List -->
				<div class="parts-container">
					{#each learnlist.parts as part, pIdx}
						<section class="part-section">
							<!-- Part Section Header -->
							<div class="part-header">
								<div class="part-meta-row">
									<span class="part-num">Part {part.partNumber}</span>
									<span class="part-dot">·</span>
									<span class="part-count">{part.projects.length} {part.projects.length === 1 ? 'Project' : 'Projects'}</span>
									<span class="part-dot">·</span>
									<span class="part-hours">{part.durationHrs} Hours</span>
								</div>
								<h2 class="part-title">{part.title}</h2>
								{#if part.description}
									<p class="part-desc">{part.description}</p>
								{/if}
							</div>

							<!-- Part Projects List -->
							<div class="projects-list">
								{#each part.projects as proj}
									<div class="project-item-card" class:completed={proj.isCompleted}>
										<!-- Number / Checkmark Badge -->
										<div class="item-number-col">
											{#if proj.isCompleted}
												<div class="num-badge check-badge" title="Milestone Verified">✓</div>
											{:else}
												<div class="num-badge">{proj.order}</div>
											{/if}
										</div>

										<!-- Project Details -->
										<div class="item-content-col">
											<div class="item-top-row">
												<span class="item-difficulty">{proj.difficulty.toUpperCase()}</span>
												<span class="item-time">⏱️ {proj.timeEstimate}</span>
												{#if proj.isCompleted}
													<span class="item-verified-tag">✓ VERIFIED EVIDENCE</span>
												{/if}
											</div>

											<h3 class="item-title">
												<a href={`/projects/${proj.slug}`}>{proj.title}</a>
											</h3>

											<p class="item-desc">{proj.description}</p>

											{#if proj.scenario}
												<div class="item-scenario-box">
													<span class="sc-label">Mission:</span>
													<span class="sc-text">{proj.scenario}</span>
												</div>
											{/if}

											<!-- Tech Tags -->
											{#if proj.techs && proj.techs.length > 0}
												<div class="item-techs">
													{#each proj.techs as tech}
														<span class="tech-chip">{tech}</span>
													{/each}
												</div>
											{/if}

											<!-- Action Row -->
											<div class="item-actions-row">
												<a href={`/projects/${proj.slug}/workspace`} class="btn-launch-ws">
													<span>Launch Workspace</span>
													<span>💻</span>
												</a>
												<a href={`/projects/${proj.slug}`} class="btn-view-lab">
													<span>View Lab Specs</span>
													<span>📖</span>
												</a>
											</div>
										</div>
									</div>
								{/each}
							</div>
						</section>
					{/each}
				</div>
			</div>

			<!-- Right Column: Sticky Sidebar -->
			<aside class="sidebar-column">
				<!-- Specialization Certificate Card -->
				<div class="sidebar-card cert-card">
					<div class="cert-card-badge">VERIFIED CREDENTIAL</div>
					<h3 class="cert-card-title">Specialization Certificate</h3>
					<p class="cert-card-desc">
						Selesaikan seluruh proyek dalam track ini untuk menerbitkan sertifikat spesialisasi digital permanen dengan cryptographic verification ID.
					</p>

					<div class="cert-preview-box">
						<div class="cp-header">
							<span class="cp-seal">🎓</span>
							<span class="cp-issuer">NEXTWORK VERIFIED</span>
						</div>
						<div class="cp-track">{learnlist.title}</div>
						<div class="cp-footer">
							<span class="cp-req">{learnlist.completedProjects}/{learnlist.totalProjects} Complete</span>
							<span class="cp-status">{learnlist.isFullyCompleted ? 'UNLOCKED' : 'LOCKED'}</span>
						</div>
					</div>

					{#if learnlist.enrollment.certificateId}
						<a href={`/certificates/track/${learnlist.enrollment.certificateId}`} class="btn-cert-active">
							View Issued Certificate ➔
						</a>
					{:else if learnlist.isFullyCompleted}
						<button class="btn-cert-active" onclick={handleClaimCertificate} disabled={isClaiming}>
							Claim Certificate Now (+250 XP) ➔
						</button>
					{:else}
						<div class="cert-lock-note">
							🔒 Complete all {learnlist.totalProjects} milestones to claim
						</div>
					{/if}
				</div>

				<!-- Track Metadata Card -->
				<div class="sidebar-card">
					<h4 class="card-section-heading">Track Specifications</h4>
					<dl class="specs-list">
						<div class="spec-row">
							<dt>Category</dt>
							<dd>{learnlist.category.toUpperCase()}</dd>
						</div>
						<div class="spec-row">
							<dt>Difficulty</dt>
							<dd>{learnlist.level}</dd>
						</div>
						<div class="spec-row">
							<dt>Estimated Time</dt>
							<dd>{learnlist.estimatedHours} Hours</dd>
						</div>
						<div class="spec-row">
							<dt>Hands-on Labs</dt>
							<dd>{learnlist.totalProjects} Projects</dd>
						</div>
						<div class="spec-row">
							<dt>Reward XP</dt>
							<dd>+250 XP on completion</dd>
						</div>
					</dl>
				</div>

				<!-- Quick Links -->
				<div class="sidebar-card">
					<h4 class="card-section-heading">Developer Tools</h4>
					<ul class="quick-tools-list">
						<li><a href="/whiteboard">📐 Architecture Whiteboard & Chaos Sim</a></li>
						<li><a href="/projects">📁 Raw Engineering Projects Catalog</a></li>
						<li><a href="/portfolio">🏆 Builder Hall of Fame & Portfolios</a></li>
					</ul>
				</div>
			</aside>
		</div>
	</div>
{/if}

<style>
	.learnlist-detail-page {
		min-height: 100vh;
		background: #f8f6f1;
		color: #0f172a;
		padding-bottom: 6rem;
		font-family: 'Inter', -apple-system, sans-serif;
	}

	.top-nav-bar {
		background: #ffffff;
		border-bottom: 1px solid #ded8cc;
		padding: 0.75rem 1.5rem;
	}

	.nav-inner {
		max-width: 1140px;
		margin: 0 auto;
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.85rem;
	}

	.breadcrumb-link {
		color: #1e3a5f;
		font-weight: 600;
		text-decoration: none;
	}

	.breadcrumb-link:hover {
		text-decoration: underline;
	}

	.bc-sep {
		color: #94a3b8;
	}

	.bc-cat {
		font-weight: 600;
		color: #64748b;
	}

	.bc-current {
		color: #0f172a;
		font-weight: 600;
		white-space: nowrap;
		overflow: hidden;
		text-overflow: ellipsis;
	}

	.roadmap-hero {
		background: #ffffff;
		border-bottom: 2px solid #ded8cc;
		padding: 3rem 1.5rem;
	}

	.hero-content {
		max-width: 1140px;
		margin: 0 auto;
	}

	.hero-badges {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.badge-cat {
		background: #f1ede4;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.25rem 0.65rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.badge-level, .badge-hours, .badge-projects {
		background: #f8f6f1;
		border: 1px solid #e2e8f0;
		color: #475569;
		font-size: 0.75rem;
		font-weight: 600;
		padding: 0.25rem 0.65rem;
		border-radius: 4px;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.5rem;
		line-height: 1.2;
		color: #0f172a;
		margin: 0 0 1rem;
		letter-spacing: -0.02em;
	}

	.hero-desc {
		font-size: 1.125rem;
		line-height: 1.6;
		color: #475569;
		max-width: 820px;
		margin: 0 0 2rem;
	}

	.hero-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.85rem;
	}

	.btn-enroll, .btn-claim-cert, .btn-view-cert {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		padding: 0.75rem 1.4rem;
		border-radius: 6px;
		font-size: 0.95rem;
		font-weight: 600;
		text-decoration: none;
		cursor: pointer;
		transition: background 0.15s ease;
	}

	.btn-claim-cert {
		background: #2d7a4f;
		border-color: #2d7a4f;
	}

	.btn-enroll:hover {
		background: #152943;
	}

	.btn-claim-cert:hover {
		background: #246340;
	}

	.btn-action-secondary {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #334155;
		padding: 0.75rem 1.1rem;
		border-radius: 6px;
		font-size: 0.9rem;
		font-weight: 600;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.btn-action-secondary:hover {
		border-color: #0f172a;
		background: #f8f6f1;
	}

	.enrolled-indicator {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		background: #eef7ee;
		border: 1px solid #c2e2c2;
		color: #2d7a4f;
		padding: 0.75rem 1.1rem;
		border-radius: 6px;
		font-size: 0.9rem;
		font-weight: 600;
	}

	.enrolled-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.main-layout {
		max-width: 1140px;
		margin: 2.5rem auto 0;
		padding: 0 1.5rem;
		display: grid;
		grid-template-columns: 1fr 340px;
		gap: 2.5rem;
		align-items: start;
	}

	.overall-progress-card {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 2.5rem;
	}

	.op-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
	}

	.op-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.25rem;
	}

	.op-status {
		font-size: 0.95rem;
		color: #475569;
	}

	.op-percentage {
		font-size: 1.5rem;
		font-weight: 800;
		color: #2d7a4f;
	}

	.op-bar-bg {
		height: 8px;
		background: #e2e8f0;
		border-radius: 999px;
		overflow: hidden;
	}

	.op-bar-fill {
		height: 100%;
		background: #2d7a4f;
		border-radius: 999px;
		transition: width 0.4s ease;
	}

	.parts-container {
		display: flex;
		flex-direction: column;
		gap: 3rem;
	}

	.part-section {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		overflow: hidden;
	}

	.part-header {
		padding: 1.75rem 2rem 1.25rem;
		border-bottom: 1px solid #ded8cc;
		background: #fbfaf8;
	}

	.part-meta-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		font-weight: 700;
		color: #1e3a5f;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		margin-bottom: 0.5rem;
	}

	.part-dot {
		color: #94a3b8;
	}

	.part-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.5rem;
	}

	.part-desc {
		font-size: 0.925rem;
		color: #475569;
		margin: 0;
		line-height: 1.5;
	}

	.projects-list {
		display: flex;
		flex-direction: column;
	}

	.project-item-card {
		display: flex;
		padding: 2rem;
		border-bottom: 1px solid #ded8cc;
		gap: 1.5rem;
		transition: background 0.15s ease;
	}

	.project-item-card:last-child {
		border-bottom: none;
	}

	.project-item-card:hover {
		background: #faf9f6;
	}

	.project-item-card.completed {
		background: #f9fbf9;
	}

	.num-badge {
		width: 40px;
		height: 40px;
		border-radius: 8px;
		border: 2px solid #0f172a;
		display: flex;
		align-items: center;
		justify-content: center;
		font-size: 1.1rem;
		font-weight: 800;
		color: #0f172a;
		background: #ffffff;
	}

	.check-badge {
		border-color: #2d7a4f;
		background: #2d7a4f;
		color: #ffffff;
	}

	.item-content-col {
		flex: 1;
	}

	.item-top-row {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		margin-bottom: 0.5rem;
		font-size: 0.75rem;
	}

	.item-difficulty {
		font-weight: 700;
		color: #64748b;
	}

	.item-time {
		color: #64748b;
	}

	.item-verified-tag {
		background: #eef7ee;
		color: #2d7a4f;
		border: 1px solid #c2e2c2;
		border-radius: 4px;
		padding: 0.15rem 0.45rem;
		font-weight: 700;
		font-size: 0.7rem;
	}

	.item-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0 0 0.5rem;
	}

	.item-title a {
		color: #0f172a;
		text-decoration: none;
	}

	.item-title a:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}

	.item-desc {
		font-size: 0.9rem;
		color: #475569;
		line-height: 1.5;
		margin: 0 0 0.85rem;
	}

	.item-scenario-box {
		background: #f1ede4;
		border-left: 3px solid #1e3a5f;
		padding: 0.6rem 0.85rem;
		border-radius: 0 4px 4px 0;
		font-size: 0.85rem;
		margin-bottom: 1rem;
	}

	.sc-label {
		font-weight: 700;
		color: #1e3a5f;
		margin-right: 0.4rem;
	}

	.sc-text {
		color: #334155;
	}

	.item-techs {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
		margin-bottom: 1.25rem;
	}

	.tech-chip {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		font-size: 0.75rem;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		color: #334155;
		font-weight: 600;
	}

	.item-actions-row {
		display: flex;
		gap: 0.75rem;
	}

	.btn-launch-ws {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		padding: 0.5rem 0.85rem;
		border-radius: 6px;
		font-size: 0.85rem;
		font-weight: 600;
		text-decoration: none;
		transition: background 0.15s ease;
	}

	.btn-launch-ws:hover {
		background: #152943;
	}

	.btn-view-lab {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #334155;
		padding: 0.5rem 0.85rem;
		border-radius: 6px;
		font-size: 0.85rem;
		font-weight: 600;
		text-decoration: none;
		transition: background 0.15s ease;
	}

	.btn-view-lab:hover {
		border-color: #0f172a;
		background: #f8f6f1;
	}

	.sidebar-column {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.sidebar-card {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
	}

	.cert-card {
		border-top: 4px solid #1e3a5f;
	}

	.cert-card-badge {
		font-size: 0.7rem;
		font-weight: 700;
		color: #1e3a5f;
		letter-spacing: 0.05em;
		margin-bottom: 0.5rem;
	}

	.cert-card-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0 0 0.5rem;
	}

	.cert-card-desc {
		font-size: 0.85rem;
		color: #475569;
		line-height: 1.5;
		margin: 0 0 1.25rem;
	}

	.cert-preview-box {
		background: #fbfaf8;
		border: 2px dashed #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		text-align: center;
		margin-bottom: 1.25rem;
	}

	.cp-header {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 0.4rem;
		margin-bottom: 0.5rem;
	}

	.cp-seal {
		font-size: 1.25rem;
	}

	.cp-issuer {
		font-size: 0.7rem;
		font-weight: 800;
		color: #1e3a5f;
		letter-spacing: 0.05em;
	}

	.cp-track {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1rem;
		font-weight: 700;
		color: #0f172a;
		margin-bottom: 0.75rem;
	}

	.cp-footer {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
		color: #64748b;
		border-top: 1px solid #ded8cc;
		padding-top: 0.5rem;
	}

	.cp-status {
		font-weight: 700;
		color: #2d7a4f;
	}

	.btn-cert-active {
		display: block;
		text-align: center;
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #2d7a4f;
		padding: 0.65rem 1rem;
		border-radius: 6px;
		font-size: 0.875rem;
		font-weight: 600;
		text-decoration: none;
		cursor: pointer;
		width: 100%;
		transition: background 0.15s ease;
	}

	.btn-cert-active:hover {
		background: #246340;
	}

	.cert-lock-note {
		text-align: center;
		font-size: 0.8rem;
		color: #64748b;
		padding: 0.5rem 0;
	}

	.card-section-heading {
		font-size: 0.85rem;
		font-weight: 700;
		color: #0f172a;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		margin: 0 0 1rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.5rem;
	}

	.specs-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin: 0;
	}

	.spec-row {
		display: flex;
		justify-content: space-between;
		font-size: 0.85rem;
	}

	.spec-row dt {
		color: #64748b;
	}

	.spec-row dd {
		margin: 0;
		font-weight: 600;
		color: #0f172a;
	}

	.quick-tools-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
		font-size: 0.85rem;
	}

	.quick-tools-list a {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}

	.quick-tools-list a:hover {
		text-decoration: underline;
	}

	.not-found-container {
		min-height: 70vh;
		display: flex;
		align-items: center;
		justify-content: center;
		padding: 2rem;
	}

	.not-found-card {
		background: #ffffff;
		border: 2px solid #ded8cc;
		border-radius: 8px;
		padding: 3rem 2rem;
		text-align: center;
		max-width: 500px;
	}

	.not-found-icon {
		font-size: 3rem;
		margin-bottom: 1rem;
	}

	.btn-back {
		display: inline-block;
		margin-top: 1.5rem;
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.9rem;
		font-weight: 600;
		text-decoration: none;
	}

	@media (max-width: 900px) {
		.main-layout {
			grid-template-columns: 1fr;
		}
		.hero-title {
			font-size: 2rem;
		}
	}

	@media (max-width: 640px) {
		.project-item-card {
			flex-direction: column;
			gap: 1rem;
			padding: 1.25rem;
		}
		.item-actions-row {
			flex-direction: column;
		}
	}
</style>
