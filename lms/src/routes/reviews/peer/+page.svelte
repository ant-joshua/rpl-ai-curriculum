<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';
	import { fade } from 'svelte/transition';

	let { data } = $props();
	let peerData = $state(data.peerData);
	let documents = $derived(peerData?.documents || []);
	let recentReviews = $state(peerData?.recentReviews || []);
	let currentUserId = $derived(peerData?.currentUserId || '');

	let activeTab = $state<'documents' | 'reviews'>('documents');
	let selectedDoc = $state<any | null>(null);

	let archScore = $state(5);
	let secScore = $state(5);
	let codeScore = $state(5);
	let feedbackText = $state('');
	let isSubmitting = $state(false);

	function openReviewModal(doc: any) {
		selectedDoc = doc;
		archScore = 5;
		secScore = 5;
		codeScore = 5;
		feedbackText = `### Ringkasan Evaluasi Arsitektur
- **Kelebihan**: Pemisahan layer compute dan database sangat rapi, VPC subnet terisolasi.
- **Rekomendasi**: Pertimbangkan menambahkan retry mechanism dengan exponential backoff pada connection pool.
- **Security**: Pastikan security group ingress tidak terbuka ke 0.0.0.0/0 pada port database.`;
	}

	function closeReviewModal() {
		selectedDoc = null;
	}

	async function submitReview() {
		if (!selectedDoc || !feedbackText.trim()) {
			addToast('Tuliskan masukan teknis terlebih dahulu.', 'error');
			return;
		}

		isSubmitting = true;
		try {
			const res = await fetch('/api/reviews/peer', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					documentId: selectedDoc.id,
					projectSlug: selectedDoc.project_slug,
					authorId: selectedDoc.user_id,
					architectureScore: archScore,
					securityScore: secScore,
					codeQualityScore: codeScore,
					feedbackMarkdown: feedbackText,
				}),
			});

			const json = await res.json();
			if (json.success) {
				addToast(json.message, 'success');
				// update local reviews
				recentReviews.unshift({
					id: json.reviewId,
					project_slug: selectedDoc.project_slug,
					project_title: selectedDoc.title,
					architecture_score: archScore,
					security_score: secScore,
					code_quality_score: codeScore,
					feedback_markdown: feedbackText,
					created_at: new Date().toISOString(),
				});
				closeReviewModal();
				activeTab = 'reviews';
			} else {
				addToast(json.error || 'Gagal mengirimkan review.', 'error');
			}
		} catch (e) {
			addToast('Terjadi kesalahan jaringan.', 'error');
		} finally {
			isSubmitting = false;
		}
	}
</script>

<svelte:head>
	<title>Architecture Teardown & Peer Review | NextWork</title>
</svelte:head>

<div class="peer-page">
	<div class="nav-bar">
		<a href="/projects" class="btn-back">← Kembali ke Proyek</a>
		<div class="brand-tag">🏛️ STAFF PEER REVIEW EXCHANGE</div>
	</div>

	<header class="header">
		<div class="header-pre">COLLABORATIVE ARCHITECTURE TEARDOWN</div>
		<h1 class="page-title">Peer Review Exchange</h1>
		<p class="page-subtitle">
			Bedah arsitektur proyek rekan sesama builder, berikan review kode dan keamanan produksi, dan dapatkan <strong>+250 XP</strong> serta badge <em>Staff Reviewer</em>.
		</p>
	</header>

	<!-- Tabs Navigation -->
	<div class="tabs-row">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'documents'}
			onclick={() => (activeTab = 'documents')}
		>
			📂 Proyek Siap Direview ({documents.length})
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'reviews'}
			onclick={() => (activeTab = 'reviews')}
		>
			💬 Feed Ulasan Komunitas ({recentReviews.length})
		</button>
	</div>

	<!-- Tab 1: Documents to Review -->
	{#if activeTab === 'documents'}
		<div class="docs-grid">
			{#if documents.length === 0}
				<div class="empty-box">
					<p>Belum ada proyek publik yang membutuhkan review.</p>
				</div>
			{:else}
				{#each documents as doc}
					<div class="doc-card">
						<div class="doc-top">
							<span class="cat-pill">{doc.category.toUpperCase()}</span>
							<span class="date-text">{doc.created_at?.slice(0, 10)}</span>
						</div>
						<h3 class="doc-title">{doc.title}</h3>
						<p class="doc-summary">{doc.architecture_summary || 'Tidak ada deskripsi arsitektur.'}</p>
						<div class="doc-footer">
							<span class="author-tag">Builder: {doc.user_id.slice(0, 8)}...</span>
							<button
								type="button"
								class="btn-action"
								disabled={doc.user_id === currentUserId}
								onclick={() => openReviewModal(doc)}
							>
								{doc.user_id === currentUserId ? 'Proyek Anda' : '📝 Tulis Teardown (+250 XP)'}
							</button>
						</div>
					</div>
				{/each}
			{/if}
		</div>
	{:else}
		<!-- Tab 2: Recent Reviews Feed -->
		<div class="reviews-feed">
			{#if recentReviews.length === 0}
				<div class="empty-box">
					<p>Belum ada ulasan yang dipublikasikan.</p>
				</div>
			{:else}
				{#each recentReviews as rev}
					<div class="review-card">
						<div class="rev-header">
							<div>
								<h3 class="rev-proj-title">{rev.project_title || rev.project_slug}</h3>
								<span class="rev-date">{rev.created_at?.slice(0, 16).replace('T', ' ')}</span>
							</div>
							<div class="scores-cluster">
								<span class="score-chip">🏛️ Arch: {rev.architecture_score}/5</span>
								<span class="score-chip">🛡️ Sec: {rev.security_score}/5</span>
								<span class="score-chip">💻 Code: {rev.code_quality_score}/5</span>
							</div>
						</div>
						<div class="rev-feedback pre-wrap">{rev.feedback_markdown}</div>
					</div>
				{/each}
			{/if}
		</div>
	{/if}

	<!-- Review Teardown Modal -->
	{#if selectedDoc}
		<div class="modal-backdrop" onclick={closeReviewModal}>
			<div class="modal-card" onclick={(e) => e.stopPropagation()}>
				<div class="modal-header">
					<div>
						<span class="badge-exp">STAFF TEARDOWN REVIEW (+250 XP)</span>
						<h2 class="modal-title">Review: {selectedDoc.title}</h2>
					</div>
					<button type="button" class="btn-close" onclick={closeReviewModal}>✕</button>
				</div>

				<div class="modal-body">
					<!-- Rubric 1: Architecture -->
					<div class="rubric-group">
						<label class="rubric-label">
							🏛️ 1. Architecture Topology & Scalability:
							<span class="score-val">{archScore} / 5</span>
						</label>
						<input type="range" min="1" max="5" bind:value={archScore} class="slider" />
					</div>

					<!-- Rubric 2: Security -->
					<div class="rubric-group">
						<label class="rubric-label">
							🛡️ 2. Security Posture & Isolation:
							<span class="score-val">{secScore} / 5</span>
						</label>
						<input type="range" min="1" max="5" bind:value={secScore} class="slider" />
					</div>

					<!-- Rubric 3: Code Quality -->
					<div class="rubric-group">
						<label class="rubric-label">
							💻 3. Code Quality & Modularity:
							<span class="score-val">{codeScore} / 5</span>
						</label>
						<input type="range" min="1" max="5" bind:value={codeScore} class="slider" />
					</div>

					<!-- Feedback Markdown -->
					<div class="rubric-group">
						<label for="fb-area" class="rubric-label">
							📝 Masukan & Teardown Teknis (Markdown):
						</label>
						<textarea
							id="fb-area"
							bind:value={feedbackText}
							rows="7"
							class="textarea-box"
							placeholder="Tuliskan saran perbaikan konkret..."
						></textarea>
					</div>
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={closeReviewModal}>
						Batal
					</button>
					<button
						type="button"
						class="btn-save"
						disabled={isSubmitting}
						onclick={submitReview}
					>
						{#if isSubmitting}
							Menyimpan...
						{:else}
							🚀 Publikasikan Review (+250 XP) →
						{/if}
					</button>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.peer-page {
		max-width: 1050px;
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
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.header {
		margin-bottom: 1.75rem;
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

	/* Tabs */
	.tabs-row {
		display: flex;
		border-bottom: 1px solid #ded8cc;
		margin-bottom: 1.75rem;
	}

	.tab-btn {
		background: none;
		border: none;
		border-bottom: 2px solid transparent;
		padding: 0.75rem 1.5rem;
		font-size: 0.9rem;
		font-weight: 600;
		color: #718096;
		cursor: pointer;
	}

	.tab-btn.active {
		color: #1e3a5f;
		border-bottom-color: #1e3a5f;
		font-weight: 700;
	}

	/* Docs Grid */
	.docs-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
		gap: 1.25rem;
	}

	.doc-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
	}

	.doc-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.4rem;
	}

	.cat-pill {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.15rem 0.5rem;
		border-radius: 3px;
		color: #1e3a5f;
	}

	.date-text {
		font-size: 0.72rem;
		color: #a0aec0;
	}

	.doc-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.5rem;
	}

	.doc-summary {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.45;
		flex: 1;
		margin: 0 0 1rem;
	}

	.doc-footer {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-top: 1px solid #f1eee7;
		padding-top: 0.75rem;
	}

	.author-tag {
		font-size: 0.72rem;
		font-family: monospace;
		color: #718096;
	}

	.btn-action {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 4px;
		padding: 0.4rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 600;
		cursor: pointer;
	}

	.btn-action:disabled {
		opacity: 0.5;
		cursor: not-allowed;
		background: #a0aec0;
	}

	/* Reviews Feed */
	.reviews-feed {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.review-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem 1.5rem;
	}

	.rev-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.85rem;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.rev-proj-title {
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.2rem;
	}

	.rev-date {
		font-size: 0.72rem;
		color: #a0aec0;
	}

	.scores-cluster {
		display: flex;
		gap: 0.5rem;
	}

	.score-chip {
		font-size: 0.72rem;
		font-weight: 700;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.55rem;
		border-radius: 4px;
		color: #1e3a5f;
	}

	.rev-feedback {
		font-size: 0.85rem;
		color: #2d3748;
		line-height: 1.5;
		background: #faf9f6;
		border-left: 3px solid #1e3a5f;
		padding: 0.75rem 1rem;
		border-radius: 0 4px 4px 0;
	}

	.pre-wrap {
		white-space: pre-wrap;
	}

	/* Modal */
	.modal-backdrop {
		position: fixed;
		inset: 0;
		background: rgba(15, 23, 42, 0.6);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
		padding: 1rem;
	}

	.modal-card {
		background: #ffffff;
		border-radius: 8px;
		max-width: 650px;
		width: 100%;
		max-height: 90vh;
		overflow-y: auto;
		box-shadow: 0 10px 25px rgba(0,0,0,0.2);
	}

	.modal-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		padding: 1.25rem 1.5rem;
		border-bottom: 1px solid #ded8cc;
	}

	.badge-exp {
		font-size: 0.68rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.modal-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0.25rem 0 0;
	}

	.btn-close {
		background: none;
		border: none;
		font-size: 1.25rem;
		color: #718096;
		cursor: pointer;
	}

	.modal-body {
		padding: 1.5rem;
	}

	.rubric-group {
		margin-bottom: 1.25rem;
	}

	.rubric-label {
		display: flex;
		justify-content: space-between;
		font-size: 0.85rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.4rem;
	}

	.score-val {
		color: #2d7a4f;
	}

	.slider {
		width: 100%;
		cursor: pointer;
	}

	.textarea-box {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
		font-family: inherit;
		font-size: 0.85rem;
		line-height: 1.45;
	}

	.modal-footer {
		display: flex;
		justify-content: flex-end;
		gap: 0.75rem;
		padding: 1rem 1.5rem;
		background: #faf9f6;
		border-top: 1px solid #ded8cc;
	}

	.btn-cancel {
		background: none;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.45rem 1rem;
		font-size: 0.82rem;
		font-weight: 600;
		color: #718096;
		cursor: pointer;
	}

	.btn-save {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 4px;
		padding: 0.45rem 1.25rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.empty-box {
		padding: 3rem 1.5rem;
		text-align: center;
		color: #718096;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 8px;
	}
</style>
