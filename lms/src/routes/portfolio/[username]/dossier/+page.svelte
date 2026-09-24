<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props();
	let portfolio = $derived(data.portfolioData);
	let username = $derived(data.username);

	let user = $derived(portfolio?.user);
	let documents = $derived(portfolio?.documents || []);
	let certificates = $derived(portfolio?.certificates || []);
	let defenses = $derived(portfolio?.defenses || []);
	let drills = $derived(portfolio?.drills || []);
	let skills = $derived(portfolio?.skills || []);

	function triggerPrint() {
		if (typeof window !== 'undefined') {
			window.print();
		}
	}

	function copyDossierLink() {
		if (typeof window !== 'undefined') {
			navigator.clipboard.writeText(window.location.href);
			addToast('Tautan Dossier untuk Recruiter disalin ke clipboard!', 'success');
		}
	}
</script>

<svelte:head>
	<title>Technical Engineering Dossier — {user?.displayName || username} | NextWork</title>
</svelte:head>

<div class="dossier-wrapper">
	<!-- Screen-only action toolbar -->
	<div class="screen-toolbar no-print">
		<a href="/portfolio/{username}" class="btn-back">← Kembali ke Profil Portofolio</a>
		<div class="actions">
			<button type="button" class="btn-tool" onclick={copyDossierLink}>
				📋 Salin Link untuk Recruiter
			</button>
			<button type="button" class="btn-print" onclick={triggerPrint}>
				🖨️ Cetak / Unduh PDF
			</button>
		</div>
	</div>

	<!-- Printable Dossier Sheet -->
	<article class="dossier-paper">
		<!-- Header / Executive Meta -->
		<header class="dossier-header">
			<div class="header-seal">
				<div class="seal-icon">🏛️</div>
				<div class="seal-text">
					<div class="seal-org">NEXTWORK VERIFIED CREDENTIALS</div>
					<div class="seal-sub">TECHNICAL PRODUCTION DOSSIER</div>
				</div>
			</div>
			<div class="header-verification">
				<span class="verif-tag">VERIFIED BY PROOF-OF-WORK</span>
				<span class="verif-date">Date: {new Date().toLocaleDateString('id-ID', { year: 'numeric', month: 'long', day: 'numeric' })}</span>
			</div>
		</header>

		<!-- Candidate Summary -->
		<section class="candidate-summary">
			<div class="summary-main">
				<h1 class="candidate-name">{user?.displayName || username}</h1>
				<div class="candidate-meta">
					<span class="handle">@{user?.username || username}</span>
					<span class="bullet">•</span>
					<span class="role-badge">{user?.role?.toUpperCase() || 'ENGINEER'}</span>
					<span class="bullet">•</span>
					<span class="xp-val">{user?.xp || 0} Verified XP (Level {user?.level || 1})</span>
				</div>
			</div>
			<div class="summary-badge-box">
				<div class="stat-number">{documents.length}</div>
				<div class="stat-label">Verified Labs</div>
			</div>
		</section>

		<!-- Section: Specialization Certificates -->
		{#if certificates.length > 0}
			<section class="dossier-section">
				<h2 class="section-title">Specialization Track Certifications</h2>
				<div class="certs-table-wrap">
					<table class="dossier-table">
						<thead>
							<tr>
								<th>Track Specialization</th>
								<th>Credential ID</th>
								<th>Issued Date</th>
								<th>Status</th>
							</tr>
						</thead>
						<tbody>
							{#each certificates as cert}
								<tr>
									<td class="bold">{cert.track_title}</td>
									<td class="monospace">{cert.certificate_id}</td>
									<td>{cert.issued_at?.slice(0, 10) || '-'}</td>
									<td><span class="status-pill">VERIFIED</span></td>
								</tr>
							{/each}
						</tbody>
					</table>
				</div>
			</section>
		{/if}

		<!-- Section: Production Engineering & Architecture Defense -->
		{#if defenses.length > 0 || drills.length > 0}
			<section class="dossier-section">
				<h2 class="section-title">Production Readiness & Architecture Defense Badges</h2>
				<div class="badges-grid">
					{#each defenses as def}
						<div class="badge-card">
							<div class="badge-icon">🛡️</div>
							<div class="badge-content">
								<div class="badge-title">{def.badge || 'System Architect Verified'}</div>
								<div class="badge-desc">
									Proyek: <strong>{def.project_slug}</strong> (Defended with Score: {def.score}/100)
								</div>
							</div>
						</div>
					{/each}
					{#each drills as drill}
						<div class="badge-card sre">
							<div class="badge-icon">🚨</div>
							<div class="badge-content">
								<div class="badge-title">Production SRE Certified</div>
								<div class="badge-desc">
									Insiden: <strong>{drill.drill_slug}</strong> (Triage & Post-Mortem Resolved)
								</div>
							</div>
						</div>
					{/each}
				</div>
			</section>
		{/if}

		<!-- Section: Verified Proof of Work Projects -->
		<section class="dossier-section">
			<h2 class="section-title">Verified Proof-of-Work Projects ({documents.length})</h2>
			{#if documents.length === 0}
				<p class="empty-text">Belum ada proyek yang dipublikasikan dalam portofolio.</p>
			{:else}
				<div class="projects-list">
					{#each documents as doc}
						<div class="project-item">
							<div class="proj-header">
								<h3 class="proj-title">{doc.title}</h3>
								<span class="proj-cat">{doc.category.toUpperCase()}</span>
							</div>

							{#if doc.architectureSummary}
								<p class="proj-summary">{doc.architectureSummary}</p>
							{/if}

							<div class="skills-row">
								<span class="skills-label">Skills:</span>
								{#each doc.skillsGained as sk}
									<span class="skill-pill">{sk}</span>
								{/each}
							</div>

							{#if doc.evidenceUrls && doc.evidenceUrls.length > 0}
								<div class="evidence-row">
									<span class="ev-label">Evidence Links:</span>
									{#each doc.evidenceUrls as ev}
										<a href={ev.url} target="_blank" rel="noopener noreferrer" class="ev-link">
											🔗 {ev.label || ev.type} ({ev.url})
										</a>
									{/each}
								</div>
							{/if}

							{#if doc.reflection}
								<blockquote class="proj-reflection">
									"{doc.reflection}"
								</blockquote>
							{/if}
						</div>
					{/each}
				</div>
			{/if}
		</section>

		<!-- Section: Validated Technical Skill Matrix -->
		{#if skills.length > 0}
			<section class="dossier-section">
				<h2 class="section-title">Validated Technical Competency Matrix</h2>
				<div class="skills-matrix">
					{#each skills as sk}
						<span class="matrix-pill">✓ {sk}</span>
					{/each}
				</div>
			</section>
		{/if}

		<!-- Verification Footer -->
		<footer class="dossier-footer">
			<div class="footer-left">
				<div class="foot-title">Digital Signature & Cryptographic Verification</div>
				<div class="foot-desc">
					Dokumen ini diverifikasi secara independen oleh sistem LMS NextWork. Bukti kode dan milestone proyek dapat diakses publik melalui:
				</div>
				<div class="foot-url">https://rpl-ai-curriculum.couple-romance.workers.dev/portfolio/{username}</div>
			</div>
			<div class="footer-stamp">
				<div class="stamp-border">
					<div class="stamp-org">NEXTWORK</div>
					<div class="stamp-status">AUTHENTICATED</div>
				</div>
			</div>
		</footer>
	</article>
</div>

<style>
	.dossier-wrapper {
		max-width: 900px;
		margin: 0 auto;
		padding: 2rem 1.5rem 5rem;
		font-family: 'Inter', system-ui, sans-serif;
		color: #1a202c;
	}

	.screen-toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1.25rem;
	}

	.btn-back {
		font-size: 0.85rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.actions {
		display: flex;
		gap: 0.75rem;
	}

	.btn-tool {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.5rem 0.85rem;
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-print {
		background: #1e3a5f;
		border: 1px solid #142841;
		border-radius: 6px;
		padding: 0.5rem 1rem;
		font-size: 0.82rem;
		font-weight: 700;
		color: #ffffff;
		cursor: pointer;
	}

	/* Dossier Paper */
	.dossier-paper {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 3rem 2.5rem;
		box-shadow: 0 4px 12px rgba(0,0,0,0.03);
	}

	.dossier-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 2px solid #1e3a5f;
		padding-bottom: 1.25rem;
		margin-bottom: 2rem;
	}

	.header-seal {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.seal-icon {
		font-size: 2rem;
	}

	.seal-org {
		font-size: 0.85rem;
		font-weight: 800;
		letter-spacing: 1px;
		color: #1e3a5f;
	}

	.seal-sub {
		font-size: 0.72rem;
		font-weight: 600;
		color: #718096;
		letter-spacing: 0.5px;
	}

	.header-verification {
		display: flex;
		flex-direction: column;
		align-items: flex-end;
		gap: 0.2rem;
	}

	.verif-tag {
		font-size: 0.7rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.15rem 0.5rem;
		border-radius: 3px;
	}

	.verif-date {
		font-size: 0.72rem;
		color: #718096;
	}

	/* Candidate Summary */
	.candidate-summary {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2.25rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1.5rem;
	}

	.candidate-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		color: #1e3a5f;
		margin: 0 0 0.35rem;
		font-weight: 700;
	}

	.candidate-meta {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.88rem;
		color: #4a5568;
	}

	.handle {
		font-family: monospace;
		font-weight: 600;
	}

	.role-badge {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
		font-size: 0.72rem;
		font-weight: 700;
	}

	.xp-val {
		font-weight: 600;
		color: #b8860b;
	}

	.summary-badge-box {
		text-align: center;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1.25rem;
		border-radius: 6px;
	}

	.stat-number {
		font-size: 1.8rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1;
	}

	.stat-label {
		font-size: 0.7rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	/* Sections */
	.dossier-section {
		margin-bottom: 2.25rem;
	}

	.section-title {
		font-size: 1rem;
		font-weight: 800;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		color: #1e3a5f;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 0.4rem;
		margin: 0 0 1rem;
	}

	/* Table */
	.certs-table-wrap {
		overflow-x: auto;
	}

	.dossier-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.82rem;
	}

	.dossier-table th {
		text-align: left;
		background: #faf9f6;
		border-bottom: 1px solid #ded8cc;
		padding: 0.5rem 0.75rem;
		font-weight: 700;
		color: #4a5568;
	}

	.dossier-table td {
		padding: 0.55rem 0.75rem;
		border-bottom: 1px solid #f1eee7;
	}

	.bold {
		font-weight: 700;
		color: #1e3a5f;
	}

	.monospace {
		font-family: 'Fira Code', monospace;
		font-size: 0.78rem;
	}

	.status-pill {
		font-size: 0.68rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	/* Badges Grid */
	.badges-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 0.85rem;
	}

	.badge-card {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.badge-card.sre {
		border-left: 3px solid #a63d40;
	}

	.badge-icon {
		font-size: 1.5rem;
	}

	.badge-title {
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.badge-desc {
		font-size: 0.75rem;
		color: #4a5568;
	}

	/* Projects List */
	.projects-list {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.project-item {
		background: #fdfdfc;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.proj-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.proj-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.proj-cat {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.15rem 0.5rem;
		border-radius: 3px;
		color: #4a5568;
	}

	.proj-summary {
		font-size: 0.85rem;
		color: #4a5568;
		line-height: 1.45;
		margin: 0 0 0.75rem;
	}

	.skills-row, .evidence-row {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		flex-wrap: wrap;
		margin-bottom: 0.5rem;
	}

	.skills-label, .ev-label {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
	}

	.skill-pill {
		font-size: 0.7rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.1rem 0.45rem;
		border-radius: 3px;
		color: #1e3a5f;
	}

	.ev-link {
		font-size: 0.72rem;
		font-family: monospace;
		color: #1e3a5f;
		text-decoration: underline;
	}

	.proj-reflection {
		margin: 0.75rem 0 0;
		padding: 0.5rem 0.85rem;
		background: #faf9f6;
		border-left: 2px solid #b8860b;
		font-size: 0.8rem;
		font-style: italic;
		color: #4a5568;
	}

	/* Skills Matrix */
	.skills-matrix {
		display: flex;
		flex-wrap: wrap;
		gap: 0.45rem;
	}

	.matrix-pill {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.25rem 0.6rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
	}

	/* Footer */
	.dossier-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 2px solid #ded8cc;
		padding-top: 1.5rem;
		margin-top: 2rem;
	}

	.foot-title {
		font-size: 0.78rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.2rem;
	}

	.foot-desc {
		font-size: 0.72rem;
		color: #718096;
		max-width: 480px;
		line-height: 1.4;
		margin-bottom: 0.25rem;
	}

	.foot-url {
		font-size: 0.72rem;
		font-family: monospace;
		color: #1e3a5f;
		font-weight: 600;
	}

	.stamp-border {
		border: 2px dashed #2d7a4f;
		padding: 0.5rem 0.85rem;
		text-align: center;
		border-radius: 4px;
		transform: rotate(-3deg);
	}

	.stamp-org {
		font-size: 0.75rem;
		font-weight: 900;
		letter-spacing: 1px;
		color: #2d7a4f;
	}

	.stamp-status {
		font-size: 0.65rem;
		font-weight: 800;
		color: #2d7a4f;
		letter-spacing: 0.5px;
	}

	.empty-text {
		color: #718096;
		font-size: 0.85rem;
	}

	/* Print Stylesheet */
	@media print {
		.no-print {
			display: none !important;
		}

		.dossier-wrapper {
			max-width: 100% !important;
			padding: 0 !important;
		}

		.dossier-paper {
			border: none !important;
			box-shadow: none !important;
			padding: 0 !important;
		}

		.project-item {
			break-inside: avoid;
		}

		body {
			background: #ffffff !important;
			color: #000000 !important;
		}
	}
</style>
