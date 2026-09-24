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
	let isForking = $state(false);
	let copiedLink = $state(false);

	// Tabs: 'roadmap' | 'submissions' | 'radar'
	let activeTab = $state<'roadmap' | 'submissions' | 'radar'>('roadmap');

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

	async function handleForkTrack() {
		if (!learnlist) return;
		isForking = true;
		try {
			const res = await fetch(`/api/learnlists/${learnlist.slug}`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ action: 'fork' }),
			});
			const json = await res.json();
			if (json.success && json.forkedSlug) {
				addToast('🍴 Track berhasil di-fork ke roadmap kustom!', 'success');
				window.location.href = `/explore/learnlists/${json.forkedSlug}`;
			} else {
				addToast(json.error || 'Gagal melakukan fork track.', 'error');
			}
		} catch (e) {
			addToast('Network error saat forking track.', 'error');
		} finally {
			isForking = false;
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

	// 6 Skill Axes for Radar Chart
	const skillAxes = [
		{ id: 'ai', label: 'AI & Agents' },
		{ id: 'cloud', label: 'Cloud & Edge' },
		{ id: 'devops', label: 'DevOps & SRE' },
		{ id: 'cyber', label: 'Cyber Defense' },
		{ id: 'arch', label: 'System Design' },
		{ id: 'data', label: 'Data & Storage' },
	];

	let radarScores = $derived.by(() => {
		const scores: Record<string, number> = {
			ai: 35,
			cloud: 35,
			devops: 30,
			cyber: 25,
			arch: 45,
			data: 30,
		};

		const cat = (learnlist?.category || '').toLowerCase();
		if (cat === 'ai') {
			scores.ai = 95;
			scores.arch = 85;
			scores.data = 75;
			scores.cloud = 70;
		} else if (cat === 'cloud') {
			scores.cloud = 95;
			scores.arch = 90;
			scores.devops = 80;
			scores.cyber = 70;
		} else if (cat === 'devops') {
			scores.devops = 95;
			scores.cloud = 85;
			scores.arch = 80;
			scores.cyber = 75;
		} else if (cat === 'cyber') {
			scores.cyber = 95;
			scores.arch = 85;
			scores.cloud = 75;
			scores.devops = 70;
		} else if (cat === 'data') {
			scores.data = 95;
			scores.arch = 85;
			scores.cloud = 80;
			scores.ai = 70;
		} else {
			scores.arch = 90;
			scores.cloud = 80;
			scores.devops = 75;
			scores.ai = 70;
		}

		// Keyword scoring from projects
		const projs = learnlist?.projects || [];
		projs.forEach((p: any) => {
			const text = `${p.slug} ${p.title} ${(p.techs || []).join(' ')}`.toLowerCase();
			if (text.includes('claude') || text.includes('mcp') || text.includes('vector') || text.includes('rag')) {
				scores.ai = Math.min(100, scores.ai + 5);
			}
			if (text.includes('worker') || text.includes('s3') || text.includes('cdn') || text.includes('kv')) {
				scores.cloud = Math.min(100, scores.cloud + 5);
			}
			if (text.includes('docker') || text.includes('ci/cd') || text.includes('slo') || text.includes('sre')) {
				scores.devops = Math.min(100, scores.devops + 5);
			}
			if (text.includes('jwt') || text.includes('owasp') || text.includes('defense')) {
				scores.cyber = Math.min(100, scores.cyber + 5);
			}
			if (text.includes('sqlite') || text.includes('sql') || text.includes('parquet')) {
				scores.data = Math.min(100, scores.data + 5);
			}
		});

		return scores;
	});

	// SVG Polygon geometry for radar: center (150, 150), radius 100
	let radarPointsString = $derived.by(() => {
		const cx = 150;
		const cy = 150;
		const maxR = 95;
		const totalAxes = skillAxes.length;

		const points = skillAxes.map((axis, i) => {
			const angle = ((Math.PI * 2) / totalAxes) * i - Math.PI / 2;
			const val = radarScores[axis.id] || 40;
			const r = (val / 100) * maxR;
			const x = cx + r * Math.cos(angle);
			const y = cy + r * Math.sin(angle);
			return `${x.toFixed(1)},${y.toFixed(1)}`;
		});

		return points.join(' ');
	});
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
			<div class="nav-right">
				{#if learnlist.forkedFrom}
					<span class="fork-tag">🍴 Forked from {learnlist.forkedFrom}</span>
				{/if}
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
					{#if learnlist.userId}
						<span class="badge-community">COMMUNITY CURATED</span>
					{/if}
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

					<button class="btn-action-secondary" onclick={handleForkTrack} disabled={isForking}>
						<span>{isForking ? '🍴 Forking...' : '🍴 Fork Track'}</span>
					</button>

					<button class="btn-action-secondary" onclick={handleToggleBookmark} disabled={isBookmarking}>
						<span>{learnlist.isBookmarked ? '❤️ Bookmarked' : '🤍 Bookmark'}</span>
					</button>

					<button class="btn-action-secondary" onclick={handleCopyLink}>
						<span>{copiedLink ? '✓ Copied!' : '🔗 Share Link'}</span>
					</button>
				</div>
			</div>
		</header>

		<!-- Sub-Nav Tab Switcher -->
		<div class="tabs-nav-bar">
			<div class="tabs-wrapper">
				<button
					class="tab-btn {activeTab === 'roadmap' ? 'active' : ''}"
					onclick={() => (activeTab = 'roadmap')}
				>
					📋 Roadmap & Milestones ({learnlist.totalProjects})
				</button>
				<button
					class="tab-btn {activeTab === 'submissions' ? 'active' : ''}"
					onclick={() => (activeTab = 'submissions')}
				>
					👥 Proof of Work Submissions ({learnlist.submissions?.length || 0})
				</button>
				<button
					class="tab-btn {activeTab === 'radar' ? 'active' : ''}"
					onclick={() => (activeTab = 'radar')}
				>
					🕸️ Skill Radar & Competency Matrix
				</button>
			</div>
		</div>

		<!-- TAB 1: ROADMAP & MILESTONES -->
		{#if activeTab === 'roadmap'}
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
						{#each learnlist.parts as part, partIdx (part.partNumber)}
							<section class="part-section">
								<!-- Part Header -->
								<div class="part-header">
									<div class="part-meta">
										<span class="part-num">PART {part.partNumber}</span>
										<span class="part-duration">⏱️ {part.durationHrs} Hours</span>
										<span class="part-count">📂 {part.projects.length} Projects</span>
									</div>
									<h2 class="part-title">{part.title}</h2>
									<p class="part-desc">{part.description}</p>
								</div>

								<!-- Numbered Projects in this Part -->
								<div class="projects-list">
									{#each part.projects as proj, projIdx}
										<div class="project-card {proj.isCompleted ? 'completed-card' : ''}">
											<!-- Number / Checkmark Badge -->
											<div class="project-order-col">
												{#if proj.isCompleted}
													<div class="order-badge completed" title="Milestone Completed">
														✓
													</div>
												{:else}
													<div class="order-badge">
														{proj.order}
													</div>
												{/if}
											</div>

											<!-- Project Content -->
											<div class="project-body">
												<div class="project-top-row">
													<div class="project-meta-badges">
														<span class="pm-diff {proj.difficulty}">{proj.difficulty.toUpperCase()}</span>
														<span class="pm-time">⏱️ {proj.timeEstimate}</span>
														<span class="pm-steps">{proj.stepsCount} Architecture Steps</span>
													</div>
													{#if proj.isCompleted}
														<span class="status-verified-badge">VERIFIED PASS</span>
													{/if}
												</div>

												<h3 class="project-title">{proj.title}</h3>
												<p class="project-desc">{proj.description}</p>

												{#if proj.scenario}
													<div class="project-scenario-box">
														<span class="scenario-label">Mission Scenario:</span>
														<span class="scenario-text">{proj.scenario}</span>
													</div>
												{/if}

												<!-- Tech Badges -->
												<div class="project-tech-tags">
													{#each (proj.techs || []).slice(0, 5) as tech}
														<span class="tech-badge">{tech}</span>
													{/each}
												</div>

												<!-- Action Footer -->
												<div class="project-actions">
													<a href={`/projects/${proj.slug}/workspace`} class="btn-launch-ws">
														Launch Workspace 🚀
													</a>
													<a href={`/projects/${proj.slug}`} class="btn-guide">
														View Lab Guide 📖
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

				<!-- Right Column: Sticky Roadmap Info & Certificate Box -->
				<aside class="sidebar-column">
					<!-- Certificate Preview Box -->
					<div class="cert-box">
						<div class="cert-box-header">
							<span class="cert-kicker">OFFICIAL VERIFICATION</span>
							<h3 class="cert-heading">Specialization Certificate</h3>
						</div>
						<div class="cert-preview-card">
							<div class="cert-seal">🎓</div>
							<div class="cert-title-preview">{learnlist.title}</div>
							<div class="cert-meta-sub">NextWork Technical Authority</div>
							<div class="cert-qr-mock">
								<span class="qr-label">TAMPER-PROOF QR HASH</span>
							</div>
						</div>
						<div class="cert-requirement">
							{#if learnlist.isFullyCompleted}
								<p class="req-met">✓ All requirements met! Selesaikan klaim untuk menyematkan sertifikat ke resume ATS kamu.</p>
								<button class="btn-claim-box" disabled={isClaiming} onclick={handleClaimCertificate}>
									Claim Certificate (+250 XP)
								</button>
							{:else}
								<p class="req-unmet">
									Selesaikan seluruh {learnlist.totalProjects} proyek di atas untuk membuka sertifikat ini.
								</p>
								<div class="req-progress-label">
									Progress: {learnlist.completedProjects}/{learnlist.totalProjects} ({learnlist.progressPercent}%)
								</div>
							{/if}
						</div>
					</div>

					<!-- Quick Jump Box -->
					<div class="quick-jump-box">
						<h4 class="jump-heading">Curriculum Parts</h4>
						<ul class="jump-list">
							{#each learnlist.parts as part}
								<li class="jump-item">
									<span class="jump-dot"></span>
									<span class="jump-title">{part.title}</span>
									<span class="jump-hours">{part.durationHrs}h</span>
								</li>
							{/each}
						</ul>
					</div>
				</aside>
			</div>

		<!-- TAB 2: PROOF OF WORK SUBMISSIONS -->
		{:else if activeTab === 'submissions'}
			<div class="pow-container">
				<div class="pow-header">
					<h2 class="pow-title">Community Evidence & Artifacts</h2>
					<p class="pow-desc">
						Intip solusi, repository code, dan desain arsitektur yang telah diverifikasi dari siswa dan alumni NextWork yang mengerjakan track ini.
					</p>
				</div>

				{#if !learnlist.submissions || learnlist.submissions.length === 0}
					<div class="empty-pow-box">
						<div class="empty-icon">📂</div>
						<h3>Belum ada submission publik</h3>
						<p>Jadilah yang pertama menyelesaikan milestone proyek ini dan publikasikan artifact karyamu ke feed komunitas!</p>
					</div>
				{:else}
					<div class="pow-grid">
						{#each learnlist.submissions as sub (sub.id)}
							<div class="pow-card">
								<div class="pow-author-row">
									<div class="author-avatar-box">
										{#if sub.author.avatar}
											<img src={sub.author.avatar} alt={sub.author.name} class="author-img" />
										{:else}
											<div class="author-placeholder">
												{sub.author.name?.charAt(0) || 'B'}
											</div>
										{/if}
									</div>
									<div class="author-details">
										<a href={`/portfolio/${sub.author.username}`} class="author-name-link">
											{sub.author.name}
										</a>
										<span class="author-username">@{sub.author.username}</span>
									</div>
									<span class="sub-time">
										{new Date(sub.createdAt).toLocaleDateString('id-ID', { month: 'short', day: 'numeric' })}
									</span>
								</div>

								<div class="sub-milestone-pill">
									Milestone: <strong>{sub.projectSlug}</strong>
								</div>

								<h3 class="sub-title">{sub.title}</h3>
								<p class="sub-summary">{sub.architectureSummary}</p>

								{#if sub.reflection}
									<div class="sub-reflection-quote">
										<span class="quote-mark">“</span>
										<span>{sub.reflection}</span>
									</div>
								{/if}

								<!-- Skills Gained -->
								<div class="sub-skills-row">
									{#each (sub.skillsGained || []).slice(0, 4) as sk}
										<span class="sub-skill-chip">{sk}</span>
									{/each}
								</div>

								<!-- Evidence Links -->
								<div class="sub-evidence-actions">
									{#each (sub.evidence || []) as ev}
										<a href={ev.url} target="_blank" rel="noopener noreferrer" class="btn-ev-link">
											{#if ev.type === 'repo'}
												💻 {ev.label || 'GitHub Repo'}
											{:else}
												🔗 {ev.label || 'Live Proof'}
											{/if}
										</a>
									{/each}
									<a href={`/portfolio/${sub.author.username}`} class="btn-ev-view">
										Profil Builder ➔
									</a>
								</div>
							</div>
						{/each}
					</div>
				{/if}
			</div>

		<!-- TAB 3: SKILL RADAR & COMPETENCY MATRIX -->
		{:else if activeTab === 'radar'}
			<div class="radar-container">
				<div class="radar-intro">
					<h2 class="radar-title">Skill Radar & Competency Matrix</h2>
					<p class="radar-desc">
						Analisis geometris kedalaman materi teknis dari track ini. Mengukur kesiapan praktis untuk level Junior hingga Senior Architect.
					</p>
				</div>

				<div class="radar-layout">
					<!-- Left: SVG Radar Canvas -->
					<div class="radar-visual-card">
						<h3 class="radar-chart-title">Visual Capability Polygon</h3>

						<div class="svg-wrap">
							<svg viewBox="0 0 300 300" class="radar-svg">
								<!-- Concentric Rings (20%, 40%, 60%, 80%, 100%) -->
								{#each [20, 40, 60, 80, 100] as ring}
									<circle
										cx="150"
										cy="150"
										r={(ring / 100) * 95}
										fill="none"
										stroke="#ded8cc"
										stroke-width="1"
										stroke-dasharray={ring < 100 ? '2,2' : 'none'}
									/>
									<text
										x="153"
										y={150 - (ring / 100) * 95}
										fill="#94a3b8"
										font-size="8"
										font-family="monospace"
									>
										{ring}%
									</text>
								{/each}

								<!-- Axis Lines -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									<line
										x1="150"
										y1="150"
										x2={150 + 95 * Math.cos(angle)}
										y2={150 + 95 * Math.sin(angle)}
										stroke="#ded8cc"
										stroke-width="1"
									/>
								{/each}

								<!-- Filled Skill Polygon -->
								<polygon
									points={radarPointsString}
									fill="#1e3a5f"
									fill-opacity="0.3"
									stroke="#1e3a5f"
									stroke-width="2"
								/>

								<!-- Vertex Nodes -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									{@const val = radarScores[axis.id] || 40}
									{@const r = (val / 100) * 95}
									{@const x = 150 + r * Math.cos(angle)}
									{@const y = 150 + r * Math.sin(angle)}
									<circle cx={x} cy={y} r="4" fill="#1e3a5f" stroke="#ffffff" stroke-width="1.5" />
								{/each}

								<!-- Axis Labels around perimeter -->
								{#each skillAxes as axis, i}
									{@const angle = ((Math.PI * 2) / skillAxes.length) * i - Math.PI / 2}
									{@const labelR = 120}
									{@const lx = 150 + labelR * Math.cos(angle)}
									{@const ly = 150 + labelR * Math.sin(angle) + 4}
									<text
										x={lx}
										y={ly}
										text-anchor="middle"
										font-size="9"
										font-weight="700"
										fill="#0f172a"
										font-family="Inter, sans-serif"
									>
										{axis.label} ({radarScores[axis.id]}%)
									</text>
								{/each}
							</svg>
						</div>

						<div class="radar-legend">
							<span class="legend-box"></span>
							<span class="legend-text">Evaluated Track Capability Distribution</span>
						</div>
					</div>

					<!-- Right: Competency Breakdown Table -->
					<div class="matrix-card">
						<h3 class="matrix-title">Industry Competency Benchmarks</h3>
						<div class="matrix-table">
							{#each skillAxes as axis}
								{@const score = radarScores[axis.id] || 40}
								<div class="matrix-row">
									<div class="matrix-axis-info">
										<span class="axis-name">{axis.label}</span>
										<span class="axis-rating">
											{#if score >= 85}
												<strong class="rating-adv">Advanced Production</strong>
											{:else if score >= 70}
												<strong class="rating-mid">Mid-Level Core</strong>
											{:else}
												<strong class="rating-found">Foundation</strong>
											{/if}
										</span>
									</div>
									<div class="matrix-bar-wrap">
										<div class="bar-fill" style={`width: ${score}%; background: ${score >= 80 ? '#1e3a5f' : '#3b82f6'};`}></div>
									</div>
									<div class="axis-score-val">{score}%</div>
								</div>
							{/each}
						</div>

						<div class="readiness-box">
							<div class="readiness-header">
								<span class="readiness-badge">TARGET JOB READINESS</span>
								<span class="readiness-score">92% Match</span>
							</div>
							<p class="readiness-desc">
								Lulusan yang menyelesaikan track ini memenuhi standar teknis untuk role
								<strong>Senior AI Engineer / Full-Stack Cloud Specialist</strong> di perusahaan tech tier-1.
							</p>
						</div>
					</div>
				</div>
			</div>
		{/if}
	</div>
{/if}

<style>
	.learnlist-detail-page {
		max-width: 1240px;
		margin: 0 auto;
		padding: 1.5rem 1.5rem 5rem;
		font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
		color: #0f172a;
	}

	.top-nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.5rem;
		font-size: 0.8125rem;
	}

	.nav-inner {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.breadcrumb-link {
		color: #1e3a5f;
		text-decoration: none;
		font-weight: 600;
	}
	.breadcrumb-link:hover {
		text-decoration: underline;
	}

	.bc-sep {
		color: #94a3b8;
	}

	.bc-cat {
		font-weight: 700;
		color: #64748b;
	}

	.bc-current {
		color: #0f172a;
		font-weight: 600;
		max-width: 320px;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.fork-tag {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #fef3c7;
		color: #92400e;
		padding: 0.2rem 0.5rem;
		border: 1px solid #fde68a;
	}

	.roadmap-hero {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem 2rem;
		margin-bottom: 1.5rem;
	}

	.hero-badges {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.badge-cat {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.55rem;
	}

	.badge-level {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f1ebd8;
		color: #4a3e1b;
		padding: 0.2rem 0.55rem;
		border: 1px solid #ded8cc;
	}

	.badge-hours,
	.badge-projects {
		font-size: 0.6875rem;
		font-weight: 600;
		background: #f8f6f1;
		color: #334155;
		padding: 0.2rem 0.55rem;
		border: 1px solid #ded8cc;
	}

	.badge-community {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #e0f2fe;
		color: #0369a1;
		padding: 0.2rem 0.55rem;
		border: 1px solid #bae6fd;
	}

	.hero-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.25rem;
		font-weight: 700;
		line-height: 1.25;
		color: #0f172a;
		margin: 0 0 1rem 0;
	}

	.hero-desc {
		font-size: 1.0625rem;
		line-height: 1.6;
		color: #475569;
		margin: 0 0 2rem 0;
		max-width: 860px;
	}

	.hero-actions {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.75rem;
	}

	.btn-enroll {
		background: #1e3a5f;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		cursor: pointer;
	}
	.btn-enroll:hover {
		background: #152943;
	}

	.btn-claim-cert {
		background: #b8860b;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		cursor: pointer;
	}

	.btn-view-cert {
		background: #2d7a4f;
		color: #ffffff;
		border: 2px solid #0f172a;
		font-size: 0.9375rem;
		font-weight: 700;
		padding: 0.625rem 1.5rem;
		text-decoration: none;
		display: inline-flex;
		align-items: center;
	}

	.enrolled-indicator {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		background: #eef7ee;
		color: #2d7a4f;
		border: 1px solid #2d7a4f;
		font-size: 0.875rem;
		font-weight: 700;
		padding: 0.625rem 1rem;
	}

	.enrolled-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.btn-action-secondary {
		background: #ffffff;
		border: 1px solid #ded8cc;
		font-size: 0.875rem;
		font-weight: 600;
		padding: 0.625rem 1rem;
		color: #334155;
		cursor: pointer;
	}
	.btn-action-secondary:hover {
		background: #f8f6f1;
		border-color: #0f172a;
	}

	/* Tabs Switcher */
	.tabs-nav-bar {
		border-bottom: 2px solid #0f172a;
		margin-bottom: 2rem;
	}

	.tabs-wrapper {
		display: flex;
		gap: 0.5rem;
		overflow-x: auto;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-bottom: none;
		padding: 0.625rem 1.25rem;
		font-size: 0.875rem;
		font-weight: 600;
		color: #475569;
		cursor: pointer;
		position: relative;
		top: 2px;
		white-space: nowrap;
	}

	.tab-btn.active {
		background: #ffffff;
		border: 2px solid #0f172a;
		border-bottom: 2px solid #ffffff;
		color: #0f172a;
	}

	/* Main Layout */
	.main-layout {
		display: grid;
		grid-template-columns: 1fr 340px;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.main-layout {
			grid-template-columns: 1fr;
		}
	}

	.overall-progress-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
		margin-bottom: 2rem;
	}

	.op-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-end;
		margin-bottom: 0.75rem;
	}

	.op-label {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
	}

	.op-status {
		font-size: 0.875rem;
		color: #0f172a;
		margin-top: 0.2rem;
	}

	.op-percentage {
		font-size: 1.25rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.op-bar-bg {
		height: 8px;
		background: #f1ebd8;
		overflow: hidden;
	}

	.op-bar-fill {
		height: 100%;
		background: #1e3a5f;
		transition: width 0.3s ease;
	}

	.parts-container {
		display: flex;
		flex-direction: column;
		gap: 2.5rem;
	}

	.part-section {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.part-header {
		border-left: 3px solid #1e3a5f;
		padding-left: 1rem;
	}

	.part-meta {
		display: flex;
		gap: 0.75rem;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #64748b;
		margin-bottom: 0.35rem;
	}

	.part-num {
		color: #1e3a5f;
	}

	.part-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.35rem 0;
	}

	.part-desc {
		font-size: 0.875rem;
		color: #475569;
		margin: 0;
	}

	.projects-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.project-card {
		display: flex;
		border: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1.25rem;
		gap: 1.25rem;
	}

	.project-card.completed-card {
		border-left: 4px solid #2d7a4f;
		background: #fbfdfb;
	}

	.project-order-col {
		display: flex;
		align-items: flex-start;
	}

	.order-badge {
		width: 32px;
		height: 32px;
		display: flex;
		align-items: center;
		justify-content: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		font-weight: 700;
		font-size: 0.875rem;
		color: #0f172a;
	}

	.order-badge.completed {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #1f5636;
	}

	.project-body {
		flex: 1;
	}

	.project-top-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.35rem;
	}

	.project-meta-badges {
		display: flex;
		gap: 0.5rem;
		font-size: 0.6875rem;
		font-weight: 700;
	}

	.pm-diff.beginner {
		color: #2d7a4f;
	}
	.pm-diff.intermediate {
		color: #b8860b;
	}
	.pm-diff.advanced {
		color: #a63d40;
	}

	.pm-time,
	.pm-steps {
		color: #64748b;
	}

	.status-verified-badge {
		font-size: 0.625rem;
		font-weight: 700;
		background: #eef7ee;
		color: #2d7a4f;
		border: 1px solid #2d7a4f;
		padding: 0.15rem 0.4rem;
	}

	.project-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.1875rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.35rem 0;
	}

	.project-desc {
		font-size: 0.875rem;
		line-height: 1.5;
		color: #475569;
		margin: 0 0 0.75rem 0;
	}

	.project-scenario-box {
		background: #f8f6f1;
		border-left: 2px solid #b8860b;
		padding: 0.5rem 0.75rem;
		font-size: 0.8125rem;
		margin-bottom: 0.75rem;
	}

	.scenario-label {
		font-weight: 700;
		color: #8b6508;
		margin-right: 0.35rem;
	}

	.scenario-text {
		color: #334155;
	}

	.project-tech-tags {
		display: flex;
		flex-wrap: wrap;
		gap: 0.35rem;
		margin-bottom: 1rem;
	}

	.tech-badge {
		font-size: 0.6875rem;
		background: #f1f5f9;
		border: 1px solid #e2e8f0;
		padding: 0.15rem 0.4rem;
		color: #475569;
	}

	.project-actions {
		display: flex;
		gap: 0.75rem;
	}

	.btn-launch-ws {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-size: 0.8125rem;
		font-weight: 700;
		padding: 0.4rem 0.875rem;
		text-decoration: none;
	}
	.btn-launch-ws:hover {
		background: #152943;
	}

	.btn-guide {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #ded8cc;
		font-size: 0.8125rem;
		font-weight: 600;
		padding: 0.4rem 0.875rem;
		text-decoration: none;
	}
	.btn-guide:hover {
		background: #f8f6f1;
		border-color: #0f172a;
	}

	/* Sidebar */
	.sidebar-column {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.cert-box {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
	}

	.cert-kicker {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
	}

	.cert-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0.25rem 0 1rem 0;
	}

	.cert-preview-card {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
		text-align: center;
		margin-bottom: 1rem;
	}

	.cert-seal {
		font-size: 2rem;
		margin-bottom: 0.5rem;
	}

	.cert-title-preview {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 0.9375rem;
		font-weight: 700;
		color: #0f172a;
		margin-bottom: 0.25rem;
	}

	.cert-meta-sub {
		font-size: 0.6875rem;
		color: #64748b;
		margin-bottom: 0.75rem;
	}

	.cert-qr-mock {
		background: #ffffff;
		border: 1px dashed #ded8cc;
		padding: 0.35rem;
		font-size: 0.625rem;
		color: #94a3b8;
		font-weight: 700;
	}

	.req-met {
		font-size: 0.75rem;
		color: #2d7a4f;
		font-weight: 600;
		margin: 0 0 0.75rem 0;
	}

	.req-unmet {
		font-size: 0.75rem;
		color: #64748b;
		margin: 0 0 0.5rem 0;
	}

	.req-progress-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #0f172a;
	}

	.btn-claim-box {
		width: 100%;
		background: #b8860b;
		color: #ffffff;
		border: 1px solid #0f172a;
		font-weight: 700;
		font-size: 0.8125rem;
		padding: 0.625rem;
		cursor: pointer;
	}

	.quick-jump-box {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.jump-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1rem;
		margin: 0 0 0.75rem 0;
	}

	.jump-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.jump-item {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		color: #475569;
	}

	.jump-dot {
		width: 6px;
		height: 6px;
		background: #1e3a5f;
	}

	.jump-title {
		flex: 1;
		font-weight: 500;
	}

	.jump-hours {
		font-weight: 700;
		color: #64748b;
	}

	/* TAB 2: PROOF OF WORK */
	.pow-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.pow-header {
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.pow-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		margin: 0 0 0.5rem 0;
		color: #0f172a;
	}

	.pow-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0;
	}

	.empty-pow-box {
		text-align: center;
		padding: 3rem 1rem;
	}

	.empty-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.pow-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(340px, 1fr));
		gap: 1.5rem;
	}

	.pow-card {
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.pow-author-row {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		margin-bottom: 0.75rem;
	}

	.author-avatar-box {
		width: 36px;
		height: 36px;
	}

	.author-img {
		width: 100%;
		height: 100%;
		border-radius: 50%;
		object-fit: cover;
	}

	.author-placeholder {
		width: 100%;
		height: 100%;
		background: #1e3a5f;
		color: #ffffff;
		display: flex;
		align-items: center;
		justify-content: center;
		font-weight: 700;
		font-size: 0.875rem;
	}

	.author-details {
		flex: 1;
	}

	.author-name-link {
		font-weight: 700;
		font-size: 0.875rem;
		color: #0f172a;
		text-decoration: none;
		display: block;
	}
	.author-name-link:hover {
		text-decoration: underline;
	}

	.author-username {
		font-size: 0.6875rem;
		color: #64748b;
	}

	.sub-time {
		font-size: 0.6875rem;
		color: #94a3b8;
	}

	.sub-milestone-pill {
		font-size: 0.6875rem;
		background: #eef4f9;
		color: #1e3a5f;
		padding: 0.15rem 0.5rem;
		margin-bottom: 0.75rem;
		align-self: flex-start;
		border: 1px solid #c7d9e8;
	}

	.sub-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.0625rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.5rem 0;
	}

	.sub-summary {
		font-size: 0.8125rem;
		line-height: 1.5;
		color: #475569;
		margin: 0 0 0.75rem 0;
	}

	.sub-reflection-quote {
		background: #ffffff;
		border-left: 2px solid #b8860b;
		padding: 0.4rem 0.625rem;
		font-size: 0.75rem;
		color: #334155;
		font-style: italic;
		margin-bottom: 0.75rem;
	}

	.quote-mark {
		font-weight: 700;
		color: #b8860b;
		margin-right: 0.2rem;
	}

	.sub-skills-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem;
		margin-bottom: 1rem;
		margin-top: auto;
	}

	.sub-skill-chip {
		font-size: 0.625rem;
		background: #f1f5f9;
		border: 1px solid #e2e8f0;
		padding: 0.1rem 0.35rem;
		color: #475569;
	}

	.sub-evidence-actions {
		display: flex;
		gap: 0.5rem;
		padding-top: 0.75rem;
		border-top: 1px solid #ded8cc;
	}

	.btn-ev-link {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.3rem 0.625rem;
		text-decoration: none;
	}
	.btn-ev-link:hover {
		background: #152943;
	}

	.btn-ev-view {
		font-size: 0.6875rem;
		font-weight: 600;
		color: #1e3a5f;
		padding: 0.3rem 0.5rem;
		text-decoration: none;
		margin-left: auto;
	}
	.btn-ev-view:hover {
		text-decoration: underline;
	}

	/* TAB 3: RADAR */
	.radar-container {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 2rem;
	}

	.radar-intro {
		margin-bottom: 2rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
	}

	.radar-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		margin: 0 0 0.5rem 0;
	}

	.radar-desc {
		font-size: 0.9375rem;
		color: #475569;
		margin: 0;
	}

	.radar-layout {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 900px) {
		.radar-layout {
			grid-template-columns: 1fr;
		}
	}

	.radar-visual-card {
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 1.5rem;
		text-align: center;
	}

	.radar-chart-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1rem 0;
	}

	.svg-wrap {
		width: 100%;
		max-width: 320px;
		margin: 0 auto;
	}

	.radar-svg {
		width: 100%;
		height: auto;
		overflow: visible;
	}

	.radar-legend {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 0.5rem;
		margin-top: 1.5rem;
		font-size: 0.6875rem;
		color: #64748b;
	}

	.legend-box {
		width: 12px;
		height: 12px;
		background: #1e3a5f;
		opacity: 0.4;
		border: 1px solid #1e3a5f;
	}

	.matrix-card {
		border: 1px solid #ded8cc;
		background: #ffffff;
		padding: 1.5rem;
	}

	.matrix-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1.25rem 0;
	}

	.matrix-table {
		display: flex;
		flex-direction: column;
		gap: 1rem;
		margin-bottom: 2rem;
	}

	.matrix-row {
		display: grid;
		grid-template-columns: 140px 1fr 45px;
		gap: 0.75rem;
		align-items: center;
	}

	.matrix-axis-info {
		display: flex;
		flex-direction: column;
	}

	.axis-name {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #0f172a;
	}

	.axis-rating {
		font-size: 0.6875rem;
	}

	.rating-adv {
		color: #1e3a5f;
	}
	.rating-mid {
		color: #b8860b;
	}
	.rating-found {
		color: #64748b;
	}

	.matrix-bar-wrap {
		height: 8px;
		background: #f1ebd8;
		border: 1px solid #ded8cc;
		overflow: hidden;
	}

	.bar-fill {
		height: 100%;
		transition: width 0.3s ease;
	}

	.axis-score-val {
		font-size: 0.8125rem;
		font-weight: 700;
		text-align: right;
		color: #0f172a;
	}

	.readiness-box {
		background: #f8fafc;
		border: 2px solid #1e3a5f;
		padding: 1rem;
	}

	.readiness-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.readiness-badge {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.5rem;
	}

	.readiness-score {
		font-size: 0.875rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.readiness-desc {
		font-size: 0.75rem;
		line-height: 1.5;
		color: #475569;
		margin: 0;
	}

	.not-found-container {
		text-align: center;
		padding: 4rem 1rem;
	}

	.not-found-card {
		max-width: 440px;
		margin: 0 auto;
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem;
	}

	.not-found-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.btn-back {
		display: inline-block;
		margin-top: 1rem;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.5rem 1rem;
		text-decoration: none;
		font-weight: 600;
		font-size: 0.875rem;
	}
</style>
