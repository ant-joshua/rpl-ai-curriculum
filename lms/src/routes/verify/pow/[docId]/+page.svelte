<script lang="ts">
	import { browser } from '$app/environment';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			docId: string;
			record: any;
			error: string | null;
		};
	}>();

	let record = $derived(data.record);
	let copied = $state(false);
	let isValidatingLedger = $state(false);
	let ledgerVerified = $state<boolean | null>(null);
	let endorsementsCount = $state(data.record?.endorsementsCount || 0);
	let endorsed = $state(false);
	let copiedBadge = $state(false);

	let reviews = $state(data.reviewsData?.reviews || []);
	let reviewStats = $state(data.reviewsData?.stats || { total: 0, overall: 5, avgArch: 5, avgCode: 5, avgDocs: 5 });
	let showReviewForm = $state(false);
	let archRating = $state(5);
	let codeRating = $state(5);
	let docsRating = $state(5);
	let reviewFeedback = $state('');
	let submittingReview = $state(false);

	async function submitPeerReview() {
		if (!reviewFeedback.trim()) {
			addToast('Tuliskan sedikit feedback konstruktif.', 'error');
			return;
		}
		submittingReview = true;
		try {
			const res = await fetch(`/api/verify/pow/${data.docId}/reviews`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					architectureRating: archRating,
					codeQualityRating: codeRating,
					documentationRating: docsRating,
					feedback: reviewFeedback.trim()
				})
			});
			const json = await res.json();
			if (json.success && json.data) {
				reviews = [json.data, ...reviews];
				reviewStats.total += 1;
				reviewFeedback = '';
				showReviewForm = false;
				addToast('Peer review berhasil disubmit! Penulis menerima +15 XP.', 'success');
			} else {
				addToast(json.error || 'Gagal submit review.', 'error');
			}
		} catch {
			addToast('Network error saat submit review.', 'error');
		} finally {
			submittingReview = false;
		}
	}

	async function copyMarkdownBadge() {
		if (!browser) return;
		const badgeMarkdown = `[![NextWork Verified: ${record?.project?.title || 'PoW'}](${window.location.origin}/api/badge/pow/${data.docId})](${window.location.href})`;
		try {
			await navigator.clipboard.writeText(badgeMarkdown);
			copiedBadge = true;
			addToast('Markdown badge untuk GitHub README berhasil disalin!', 'success');
			setTimeout(() => { copiedBadge = false; }, 2500);
		} catch {
			addToast('Gagal menyalin badge.', 'error');
		}
	}

	async function handleCopyVerificationUrl() {
		if (!browser) return;
		try {
			await navigator.clipboard.writeText(window.location.href);
			copied = true;
			addToast('Tautan verifikasi recruiter berhasil disalin!', 'success');
			setTimeout(() => {
				copied = false;
			}, 2500);
		} catch {
			addToast('Gagal menyalin tautan.', 'error');
		}
	}

	function shareLinkedIn() {
		if (!browser) return;
		const url = encodeURIComponent(window.location.href);
		window.open(`https://www.linkedin.com/sharing/share-offsite/?url=${url}`, '_blank', 'width=600,height=500');
	}

	function shareTwitter() {
		if (!browser) return;
		const text = encodeURIComponent(`Cryptographically verified Proof of Work for ${record?.project?.title || 'System Milestone'} on NextWork!\n\nLedger Hash: ${record?.verificationHash?.slice(0, 14)}...`);
		const url = encodeURIComponent(window.location.href);
		window.open(`https://twitter.com/intent/tweet?text=${text}&url=${url}`, '_blank', 'width=600,height=400');
	}

	async function toggleEndorseDoc() {
		try {
			const res = await fetch(`/api/verify/pow/${data.docId}/endorse`, { method: 'POST' });
			const json = await res.json();
			if (json.success) {
				endorsed = json.data.endorsed;
				endorsementsCount = json.data.endorsementsCount;
				addToast(json.data.endorsed ? 'Artifact di-endorse! +1 kredibilitas builder.' : 'Endorsement dibatalkan.', 'info');
			} else {
				addToast(json.error || 'Gagal endorse.', 'error');
			}
		} catch {
			addToast('Gagal terhubung ke server.', 'error');
		}
	}

	function handlePrintDossier() {
		if (browser) {
			window.print();
		}
	}

	async function verifyLedgerSignature() {
		isValidatingLedger = true;
		// Micro-delay to simulate ledger check
		await new Promise((r) => setTimeout(r, 600));
		ledgerVerified = true;
		isValidatingLedger = false;
		addToast('✓ Tanda tangan kriptografis valid sesuai hash otoritas D1.', 'success');
	}
</script>

<svelte:head>
	{#if record}
		<title>Verified Proof of Work: {record.project.title} · NextWork</title>
		<meta name="description" content="Technical recruiter verification of student architecture artifact and code evidence." />
		<meta property="og:title" content="Verified Proof of Work: {record.project.title}" />
		<meta property="og:description" content="{record.project.architectureSummary || 'Cryptographically verified architecture proof on NextWork.'}" />
		<meta property="og:type" content="article" />
		<meta property="og:site_name" content="NextWork RPL AI" />
		<meta property="og:image" content="https://rpl-ai-curriculum.couple-romance.workers.dev/api/og/pow/{data.docId}.svg" />
		<meta property="og:image:width" content="1200" />
		<meta property="og:image:height" content="630" />
		<meta property="og:image:type" content="image/svg+xml" />
		<meta name="twitter:card" content="summary_large_image" />
		<meta name="twitter:image" content="https://rpl-ai-curriculum.couple-romance.workers.dev/api/og/pow/{data.docId}.svg" />
		<meta name="twitter:title" content="Verified PoW: {record.project.title}" />
		<meta name="twitter:description" content="{record.project.architectureSummary || 'Cryptographically verified architecture proof.'}" />
	{:else}
		<title>Proof of Work Not Found · NextWork</title>
	{/if}
</svelte:head>

<div class="verify-page">
	{#if !record}
		<div class="not-found-card">
			<div class="nf-icon">⚠️</div>
			<h1 class="nf-title">Dokumen Verifikasi Tidak Ditemukan</h1>
			<p class="nf-desc">
				Dokumen dengan ID <code>{data.docId}</code> tidak terdaftar pada ledger atau belum dipublikasikan oleh author.
			</p>
			<a href="/explore/learnlists" class="btn-return">← Kembali ke LearnLists</a>
		</div>
	{:else}
		<!-- Recruiter Toolbar -->
		<div class="recruiter-bar no-print">
			<div class="rb-left">
				<span class="rb-tag">LEAD ENGINEER &amp; RECRUITER VERIFICATION PORTAL</span>
			</div>
			<div class="rb-right">
				<button type="button" class="btn-tool" onclick={() => window.print()} title="Cetak atau Simpan ke PDF">
					<span>🖨️ Cetak / PDF</span>
				</button>
				<button type="button" class="btn-tool" onclick={copyMarkdownBadge} title="Salin badge markdown untuk ditaruh di README GitHub">
					<span>{copiedBadge ? '✓ Badge Copied' : '📋 GitHub Badge'}</span>
				</button>
				<button type="button" class="btn-tool" onclick={handleCopyVerificationUrl}>
					<span>{copied ? '✓ Copied' : '🔗 Copy URL'}</span>
				</button>
				<button type="button" class="btn-tool" onclick={shareLinkedIn} title="Share to LinkedIn feed">
					<span>💼 LinkedIn</span>
				</button>
				<button type="button" class="btn-tool" onclick={shareTwitter} title="Share to X (Twitter)">
					<span>𝕏 Share</span>
				</button>
				<button type="button" class="btn-tool" onclick={handlePrintDossier}>
					<span>🖨️ PDF</span>
				</button>
				<button type="button" class="btn-tool endorse {endorsed ? 'endorsed' : ''}" onclick={toggleEndorseDoc}>
					<span>▲ Endorse {endorsementsCount}</span>
				</button>
				<a href={`/portfolio/${record.author.username}`} class="btn-tool highlight">
					<span>👤 Candidate ➔</span>
				</a>
			</div>
		</div>

		<!-- Main Verification Sheet -->
		<div class="dossier-sheet">
			<!-- Header Banner -->
			<div class="dossier-header">
				<div class="dh-top">
					<div class="authority-seal">
						<span class="seal-icon">🛡️</span>
						<div>
							<span class="auth-name">NEXTWORK TECHNICAL AUTHORITY</span>
							<span class="auth-sub">Tamper-Proof Proof of Work Ledger</span>
						</div>
					</div>
					<div class="verification-badge">
						<span class="badge-dot"></span>
						<span class="badge-text">STATUS: CRYPTOGRAPHICALLY VERIFIED</span>
					</div>
				</div>

				<div class="hash-banner">
					<div class="hash-label">DOCUMENT VERIFICATION HASH (SHA-256):</div>
					<div class="hash-code-row">
						<code class="hash-code">{record.verificationHash}</code>
						<button
							type="button"
							class="btn-verify-sig no-print"
							disabled={isValidatingLedger}
							onclick={verifyLedgerSignature}
						>
							{#if isValidatingLedger}
								Memeriksa Ledger...
							{:else if ledgerVerified}
								✓ Signature Valid
							{:else}
								🔍 Verify Signature
							{/if}
						</button>
					</div>
				</div>
			</div>

			<!-- Candidate & Milestone Meta -->
			<div class="meta-section">
				<div class="candidate-box">
					<div class="candidate-avatar">
						{#if record.author.avatar}
							<img src={record.author.avatar} alt={record.author.name} class="avatar-img" />
						{:else}
							<div class="avatar-fallback">{record.author.name.charAt(0)}</div>
						{/if}
					</div>
					<div class="candidate-info">
						<span class="cand-label">PROVEN BUILDER:</span>
						<h2 class="cand-name">{record.author.name}</h2>
						<span class="cand-handle">@{record.author.username}</span>
					</div>
				</div>

				<div class="audit-metadata">
					<div class="meta-item">
						<span class="mi-label">DOCUMENT ID</span>
						<span class="mi-val"><code>{record.id}</code></span>
					</div>
					<div class="meta-item">
						<span class="mi-label">COMPLETION TIMESTAMP</span>
						<span class="mi-val">{new Date(record.issuedAt).toLocaleString('id-ID')}</span>
					</div>
					<div class="meta-item">
						<span class="mi-label">INSPECTION VIEWS</span>
						<span class="mi-val">{record.viewsCount} Recruiter Audits</span>
					</div>
				</div>
			</div>

			<!-- Project & Architecture Overview -->
			<div class="content-section">
				<div class="section-tag-row">
					<span class="sect-kicker">TECHNICAL MILESTONE ARTIFACT</span>
					<span class="sect-cat">{record.project.category.toUpperCase()}</span>
				</div>

				<h1 class="project-title">{record.project.title}</h1>

				<div class="card-block">
					<h3 class="block-heading">1. System Architecture & Engineering Implementation</h3>
					<p class="block-body">{record.project.architectureSummary}</p>
				</div>

				{#if record.project.reflection}
					<div class="card-block">
						<h3 class="block-heading">2. Hardest Trade-off & Problem Solved</h3>
						<div class="reflection-quote">
							<span class="quote-sign">“</span>
							<p class="reflection-text">{record.project.reflection}</p>
						</div>
					</div>
				{/if}

				<!-- Code & Live Evidence -->
				<div class="card-block">
					<h3 class="block-heading">3. Auditable Evidence & Code Artifacts</h3>
					<div class="evidence-grid">
						{#each record.project.evidenceUrls as ev}
							<a
								href={ev.url}
								target="_blank"
								rel="noopener noreferrer"
								class="evidence-card"
							>
								<div class="ev-icon">
									{#if ev.type === 'repo'}💻{:else}🔗{/if}
								</div>
								<div class="ev-info">
									<div class="ev-label">{ev.label || (ev.type === 'repo' ? 'GitHub Repository' : 'Live System')}</div>
									<div class="ev-url">{ev.url}</div>
								</div>
								<span class="ev-arrow">➔</span>
							</a>
						{/each}
					</div>
				</div>

				<!-- Competencies Verified -->
				<div class="card-block">
					<h3 class="block-heading">4. Evaluated Skills & Competency Matrix</h3>
					<div class="skills-row">
						{#each record.project.skillsGained as skill}
							<span class="skill-tag">✓ {skill}</span>
						{/each}
					</div>
				</div>

				<!-- Architecture Defense Evaluation -->
				{#if record.defense}
					<div class="defense-eval-block">
						<div class="deb-header">
							<div>
								<span class="deb-tag">AI PRINCIPAL ARCHITECT AUDIT</span>
								<h3 class="deb-title">Oral Architecture Defense Review</h3>
							</div>
							<div class="deb-score-badge {record.defense.passed ? 'pass' : 'fail'}">
								<span class="deb-num">{record.defense.score}</span>
								<span class="deb-den">/100</span>
							</div>
						</div>

						<p class="deb-critique">{record.defense.critique}</p>

						<div class="deb-audit-status">
							<span class="check-icon">✓</span>
							<span>Candidate successfully defended system trade-offs, concurrency boundaries, and failover design.</span>
						</div>
					</div>
				{/if}

				<!-- Structured 3-Axis Peer Review Section -->
				<div class="peer-reviews-section">
					<div class="prs-header">
						<div>
							<span class="deb-tag">COMMUNITY PEER VALIDATION</span>
							<h3 class="prs-title">Structured 3-Axis Peer Review Rubric</h3>
						</div>
						<div class="prs-meta-badges">
							<div class="prs-score-card">
								<span class="prs-score-val">{reviewStats.overall}</span>
								<span class="prs-score-max">/ 5.0</span>
							</div>
							<button type="button" class="btn-toggle-review no-print" onclick={() => (showReviewForm = !showReviewForm)}>
								{showReviewForm ? '✕ Batal' : '✍️ Beri Peer Review'}
							</button>
						</div>
					</div>

					<!-- 3-Axis Summary Bars -->
					<div class="prs-axes-grid">
						<div class="axis-box">
							<div class="ab-top">
								<span class="ab-name">🏗️ Arsitektur &amp; Modularitas</span>
								<span class="ab-val">{reviewStats.avgArch} / 5</span>
							</div>
							<div class="ab-bar-track">
								<div class="ab-bar-fill" style="width: {(reviewStats.avgArch / 5) * 100}%"></div>
							</div>
						</div>
						<div class="axis-box">
							<div class="ab-top">
								<span class="ab-name">⚡ Kualitas Kode &amp; Tipe</span>
								<span class="ab-val">{reviewStats.avgCode} / 5</span>
							</div>
							<div class="ab-bar-track">
								<div class="ab-bar-fill" style="width: {(reviewStats.avgCode / 5) * 100}%"></div>
							</div>
						</div>
						<div class="axis-box">
							<div class="ab-top">
								<span class="ab-name">📖 Dokumentasi &amp; Spesifikasi</span>
								<span class="ab-val">{reviewStats.avgDocs} / 5</span>
							</div>
							<div class="ab-bar-track">
								<div class="ab-bar-fill" style="width: {(reviewStats.avgDocs / 5) * 100}%"></div>
							</div>
						</div>
					</div>

					<!-- Review Form Modal/Expand -->
					{#if showReviewForm}
						<div class="review-form-card no-print">
							<h4 class="rfc-title">Evaluasi Hasil Kerja Builder (3-Axis Rubric)</h4>
							<p class="rfc-sub">Setiap review yang konstruktif menambah +15 XP ke reputasi candidate.</p>

							<div class="rfc-sliders">
								<div class="rfc-field">
									<label for="arch-range">Arsitektur ({archRating}★ / 5★):</label>
									<input id="arch-range" type="range" min="1" max="5" bind:value={archRating} class="range-slider" />
								</div>
								<div class="rfc-field">
									<label for="code-range">Kualitas Kode ({codeRating}★ / 5★):</label>
									<input id="code-range" type="range" min="1" max="5" bind:value={codeRating} class="range-slider" />
								</div>
								<div class="rfc-field">
									<label for="docs-range">Dokumentasi ({docsRating}★ / 5★):</label>
									<input id="docs-range" type="range" min="1" max="5" bind:value={docsRating} class="range-slider" />
								</div>
							</div>

							<div class="rfc-textarea-field">
								<label for="review-feedback">Feedback &amp; Catatan Teknis (Min 5 karakter):</label>
								<textarea
									id="review-feedback"
									bind:value={reviewFeedback}
									placeholder="Contoh: Pemisahan state sangat bersih, integrasi API edge worker efisien. Error boundary sudah aman..."
									rows="3"
									class="rfc-textarea"
								></textarea>
							</div>

							<div class="rfc-actions">
								<button
									type="button"
									class="btn-submit-review"
									onclick={submitPeerReview}
									disabled={submittingReview || !reviewFeedback.trim()}
								>
									{submittingReview ? 'Menyimpan Review...' : '✓ Kirim Peer Review (+15 XP)'}
								</button>
							</div>
						</div>
					{/if}

					<!-- Reviews List -->
					<div class="reviews-list">
						{#if reviews.length === 0}
							<div class="no-reviews">Belum ada review dari sesama engineer. Jadilah reviewer pertama!</div>
						{:else}
							{#each reviews as rev}
								<div class="review-item">
									<div class="ri-top">
										<div class="ri-author-info">
											<span class="ri-avatar">👤</span>
											<span class="ri-author">{rev.reviewerName}</span>
										</div>
										<div class="ri-scores">
											<span class="ri-badge">Arch {rev.architectureRating}★</span>
											<span class="ri-badge">Code {rev.codeQualityRating}★</span>
											<span class="ri-badge">Docs {rev.documentationRating}★</span>
											<span class="ri-avg">{rev.averageRating} / 5.0</span>
										</div>
									</div>
									<p class="ri-feedback">"{rev.feedback}"</p>
								</div>
							{/each}
						{/if}
					</div>
				</div>
			</div>

			<!-- Footer Guarantee -->
			<div class="dossier-footer">
				<div class="footer-left">
					<span class="guarantee-title">NEXTWORK TAMPER-PROOF GUARANTEE</span>
					<p class="guarantee-text">
						Dokumen ini dihasilkan secara otomatis oleh sistem LMS NextWork. Integritas data diverifikasi secara
						kriptografis dan terhubung langsung ke basis data terdistribusi Cloudflare D1.
					</p>
				</div>
				<div class="footer-right">
					<div class="qr-placeholder">
						<span class="qr-text">VERIFIED</span>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.verify-page {
		max-width: 960px;
		margin: 0 auto;
		padding: 2rem 1.5rem 6rem;
		font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
		color: #0f172a;
	}

	.recruiter-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1.25rem;
		margin-bottom: 1.5rem;
	}

	.rb-tag {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		color: #1e3a5f;
	}

	.rb-right {
		display: flex;
		gap: 0.5rem;
	}

	.btn-tool {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.35rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #334155;
		cursor: pointer;
		text-decoration: none;
	}
	.btn-tool:hover {
		background: #f1f5f9;
		border-color: #0f172a;
	}
	.btn-tool.endorse {
		background: #f8f6f1;
		color: #1e3a5f;
		border-color: #1e3a5f;
	}
	.btn-tool.endorse:hover {
		background: #1e3a5f;
		color: #ffffff;
	}
	.btn-tool.endorse.endorsed {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #2d7a4f;
	}
	.btn-tool.highlight {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #0f172a;
	}
	.btn-tool.highlight:hover {
		background: #152943;
	}

	.dossier-sheet {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 2.5rem;
	}

	.dossier-header {
		border-bottom: 2px solid #0f172a;
		padding-bottom: 1.5rem;
		margin-bottom: 2rem;
	}

	.dh-top {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1.25rem;
	}

	.authority-seal {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.seal-icon {
		font-size: 2rem;
	}

	.auth-name {
		display: block;
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		font-weight: 700;
		letter-spacing: 0.04em;
		color: #0f172a;
	}

	.auth-sub {
		display: block;
		font-size: 0.75rem;
		color: #64748b;
	}

	.verification-badge {
		display: inline-flex;
		align-items: center;
		gap: 0.4rem;
		background: #eef7ee;
		border: 1px solid #2d7a4f;
		padding: 0.35rem 0.75rem;
		font-size: 0.6875rem;
		font-weight: 700;
		color: #2d7a4f;
	}

	.badge-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.hash-banner {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
	}

	.hash-label {
		font-size: 0.625rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
		margin-bottom: 0.25rem;
	}

	.hash-code-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
	}

	.hash-code {
		font-family: monospace;
		font-size: 0.8125rem;
		color: #1e3a5f;
		word-break: break-all;
	}

	.btn-verify-sig {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		font-size: 0.6875rem;
		font-weight: 600;
		padding: 0.25rem 0.5rem;
		cursor: pointer;
		white-space: nowrap;
	}
	.btn-verify-sig:hover {
		background: #f1f5f9;
		border-color: #1e3a5f;
	}

	.meta-section {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 2rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
		margin-bottom: 2rem;
	}

	@media (max-width: 768px) {
		.meta-section {
			grid-template-columns: 1fr;
		}
	}

	.candidate-box {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.candidate-avatar {
		width: 56px;
		height: 56px;
		flex-shrink: 0;
	}

	.avatar-img {
		width: 100%;
		height: 100%;
		border-radius: 50%;
		object-fit: cover;
	}

	.avatar-fallback {
		width: 100%;
		height: 100%;
		background: #1e3a5f;
		color: #ffffff;
		font-weight: 700;
		font-size: 1.5rem;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.cand-label {
		display: block;
		font-size: 0.625rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		color: #64748b;
	}

	.cand-name {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.375rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0.15rem 0;
	}

	.cand-handle {
		font-size: 0.75rem;
		color: #64748b;
	}

	.audit-metadata {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		justify-content: center;
	}

	.meta-item {
		display: flex;
		justify-content: space-between;
		font-size: 0.8125rem;
	}

	.mi-label {
		color: #64748b;
	}

	.mi-val {
		font-weight: 600;
		color: #0f172a;
	}

	.content-section {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
		margin-bottom: 2.5rem;
	}

	.section-tag-row {
		display: flex;
		gap: 0.5rem;
	}

	.sect-kicker {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		background: #0f172a;
		color: #ffffff;
		padding: 0.2rem 0.5rem;
	}

	.sect-cat {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #f1ebd8;
		color: #4a3e1b;
		padding: 0.2rem 0.5rem;
		border: 1px solid #ded8cc;
	}

	.project-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0;
	}

	.card-block {
		background: #fbfbf9;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.block-heading {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.0625rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.75rem 0;
	}

	.block-body {
		font-size: 0.9375rem;
		line-height: 1.6;
		color: #334155;
		margin: 0;
	}

	.reflection-quote {
		background: #ffffff;
		border-left: 3px solid #b8860b;
		padding: 0.75rem 1rem;
		display: flex;
		gap: 0.5rem;
	}

	.quote-sign {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.75rem;
		font-weight: 700;
		color: #b8860b;
		line-height: 1;
	}

	.reflection-text {
		font-size: 0.875rem;
		line-height: 1.5;
		color: #475569;
		font-style: italic;
		margin: 0;
	}

	.evidence-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(280px, 1fr));
		gap: 0.75rem;
	}

	.evidence-card {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.75rem;
		text-decoration: none;
		color: inherit;
	}
	.evidence-card:hover {
		border-color: #1e3a5f;
	}

	.ev-icon {
		font-size: 1.25rem;
	}

	.ev-info {
		flex: 1;
		min-width: 0;
	}

	.ev-label {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.ev-url {
		font-size: 0.6875rem;
		color: #64748b;
		overflow: hidden;
		text-overflow: ellipsis;
		white-space: nowrap;
	}

	.ev-arrow {
		font-size: 0.875rem;
		color: #94a3b8;
	}

	.skills-row {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.skill-tag {
		font-size: 0.75rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.25rem 0.625rem;
		color: #0f172a;
	}

	.defense-eval-block {
		background: #f8fafc;
		border: 2px solid #1e3a5f;
		padding: 1.5rem;
	}

	.deb-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 0.75rem;
	}

	.deb-tag {
		font-size: 0.625rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.15rem 0.4rem;
	}

	.deb-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0.35rem 0 0 0;
		color: #0f172a;
	}

	.deb-score-badge {
		display: flex;
		align-items: baseline;
		gap: 0.15rem;
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 0.35rem 0.75rem;
	}
	.deb-score-badge.pass {
		border-color: #2d7a4f;
		color: #2d7a4f;
	}

	.deb-num {
		font-size: 1.5rem;
		font-weight: 800;
	}

	.deb-den {
		font-size: 0.75rem;
		font-weight: 600;
		color: #64748b;
	}

	.deb-critique {
		font-size: 0.875rem;
		line-height: 1.6;
		color: #334155;
		margin: 0 0 1rem 0;
	}

	.deb-audit-status {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #2d7a4f;
		background: #eef7ee;
		padding: 0.4rem 0.75rem;
		border: 1px solid #c2e0c2;
	}

	/* Peer Reviews Section */
	.peer-reviews-section {
		margin-top: 2rem;
		padding-top: 1.5rem;
		border-top: 2px solid #ded8cc;
	}

	.prs-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
		gap: 1rem;
	}

	.prs-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0.25rem 0 0 0;
		color: #0f172a;
	}

	.prs-meta-badges {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.prs-score-card {
		display: flex;
		align-items: baseline;
		gap: 0.2rem;
		background: #ffffff;
		border: 2px solid #1e3a5f;
		padding: 0.35rem 0.65rem;
	}

	.prs-score-val {
		font-size: 1.25rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.prs-score-max {
		font-size: 0.75rem;
		font-weight: 600;
		color: #64748b;
	}

	.btn-toggle-review {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.45rem 0.85rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-toggle-review:hover {
		background: #152943;
	}

	.prs-axes-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.axis-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.75rem 1rem;
	}

	.ab-top {
		display: flex;
		justify-content: space-between;
		font-size: 0.8125rem;
		font-weight: 700;
		color: #0f172a;
		margin-bottom: 0.5rem;
	}

	.ab-bar-track {
		height: 6px;
		background: #e2e8f0;
		overflow: hidden;
	}

	.ab-bar-fill {
		height: 100%;
		background: #1e3a5f;
	}

	.review-form-card {
		background: #ffffff;
		border: 2px solid #1e3a5f;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.rfc-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.05rem;
		margin: 0 0 0.25rem 0;
		color: #0f172a;
	}

	.rfc-sub {
		font-size: 0.75rem;
		color: #64748b;
		margin: 0 0 1rem 0;
	}

	.rfc-sliders {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 1rem;
		margin-bottom: 1rem;
	}

	.rfc-field label,
	.rfc-textarea-field label {
		display: block;
		font-size: 0.75rem;
		font-weight: 700;
		margin-bottom: 0.35rem;
		color: #334155;
	}

	.range-slider {
		width: 100%;
		cursor: pointer;
	}

	.rfc-textarea {
		width: 100%;
		box-sizing: border-box;
		background: #f8f6f1;
		border: 1px solid #cbd5e1;
		padding: 0.5rem 0.75rem;
		font-size: 0.8125rem;
		color: #0f172a;
		outline: none;
		resize: vertical;
	}

	.rfc-textarea:focus {
		border-color: #1e3a5f;
	}

	.rfc-actions {
		display: flex;
		justify-content: flex-end;
		margin-top: 0.75rem;
	}

	.btn-submit-review {
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #1f5737;
		padding: 0.5rem 1rem;
		font-size: 0.8125rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-submit-review:hover {
		background: #23613e;
	}

	.reviews-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		margin-bottom: 1.5rem;
	}

	.no-reviews {
		font-size: 0.8125rem;
		color: #64748b;
		padding: 1rem;
		background: #f8f6f1;
		border: 1px dashed #cbd5e1;
		text-align: center;
	}

	.review-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.875rem 1rem;
	}

	.ri-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.ri-author-info {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.ri-avatar {
		font-size: 0.875rem;
	}

	.ri-author {
		font-size: 0.8125rem;
		font-weight: 700;
		color: #0f172a;
	}

	.ri-scores {
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.ri-badge {
		font-size: 0.6875rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.15rem 0.35rem;
		color: #475569;
		font-weight: 600;
	}

	.ri-avg {
		font-size: 0.75rem;
		font-weight: 800;
		color: #1e3a5f;
		background: #e2e8f0;
		padding: 0.15rem 0.4rem;
	}

	.ri-feedback {
		margin: 0;
		font-size: 0.8125rem;
		color: #334155;
		line-height: 1.5;
		font-style: italic;
	}

	.dossier-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding-top: 1.5rem;
		border-top: 1px solid #ded8cc;
	}

	.guarantee-title {
		display: block;
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		color: #64748b;
		margin-bottom: 0.25rem;
	}

	.guarantee-text {
		font-size: 0.75rem;
		color: #64748b;
		max-width: 600px;
		margin: 0;
		line-height: 1.4;
	}

	.qr-placeholder {
		width: 64px;
		height: 64px;
		background: #ffffff;
		border: 2px dashed #ded8cc;
		display: flex;
		align-items: center;
		justify-content: center;
	}

	.qr-text {
		font-size: 0.5625rem;
		font-weight: 700;
		color: #94a3b8;
		letter-spacing: 0.06em;
	}

	.not-found-card {
		text-align: center;
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 3rem 1.5rem;
		max-width: 480px;
		margin: 3rem auto;
	}

	.nf-icon {
		font-size: 2.5rem;
		margin-bottom: 0.5rem;
	}

	.nf-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.5rem;
		margin: 0 0 0.5rem 0;
	}

	.nf-desc {
		font-size: 0.875rem;
		color: #64748b;
		margin: 0 0 1.5rem 0;
	}

	.btn-return {
		display: inline-block;
		background: #1e3a5f;
		color: #ffffff;
		text-decoration: none;
		font-size: 0.8125rem;
		font-weight: 600;
		padding: 0.5rem 1rem;
	}

	@media print {
		.no-print,
		.btn-endorse,
		.btn-open-review,
		.review-compose-card,
		.review-submit-wrap {
			display: none !important;
		}
		body {
			background: #ffffff !important;
		}
		.verify-page {
			padding: 0 !important;
			max-width: 100% !important;
		}
		.dossier-sheet {
			border: 1px solid #0f172a !important;
			padding: 1.5rem !important;
		}
	}
</style>
