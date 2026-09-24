<script lang="ts">
	import { goto } from '$app/navigation';
	import { addToast } from '$lib/stores/toast.svelte';

	let { data } = $props<{
		data: {
			projects: any[];
		};
	}>();

	let projects = $derived(data?.projects || []);

	// Active mode: 'ai' | 'manual'
	let activeMode = $state<'ai' | 'manual'>('ai');

	// AI Roadmapper State
	let aiPrompt = $state('');
	let isGenerating = $state(false);

	// Track Metadata State
	let title = $state('');
	let description = $state('');
	let category = $state('ai');
	let level = $state('Intermediate');
	let icon = $state('compass');

	// Parts State
	interface PartDraft {
		id: string;
		title: string;
		description: string;
		durationHours: number;
		projectSlugs: string[];
	}

	let parts = $state<PartDraft[]>([
		{
			id: 'part-1',
			title: 'Part 1: Architectural Foundations',
			description: 'Fondasi arsitektur, setup protokol, dan komponen inti.',
			durationHours: 2.5,
			projectSlugs: [],
		},
		{
			id: 'part-2',
			title: 'Part 2: Core Engineering & Systems',
			description: 'Implementasi logic sistem, state management, dan API integration.',
			durationHours: 3,
			projectSlugs: [],
		},
	]);

	// Project search filter for manual assignment
	let searchQuery = $state('');
	let selectedCategoryFilter = $state('all');
	let activeTargetPartIndex = $state(0);
	let isPublishing = $state(false);

	const categories = [
		{ id: 'all', label: 'All Projects' },
		{ id: 'ai', label: 'AI & ML' },
		{ id: 'cloud', label: 'Cloud Architecture' },
		{ id: 'devops', label: 'DevOps & SRE' },
		{ id: 'cyber', label: 'Cyber Defense' },
		{ id: 'fullstack', label: 'Fullstack' },
		{ id: 'data', label: 'Data Lakehouse' },
	];

	let filteredProjects = $derived.by(() => {
		let list = projects;
		if (selectedCategoryFilter !== 'all') {
			list = list.filter((p: any) => p.category === selectedCategoryFilter);
		}
		if (searchQuery.trim()) {
			const q = searchQuery.toLowerCase().trim();
			list = list.filter(
				(p: any) =>
					p.title.toLowerCase().includes(q) ||
					p.slug.toLowerCase().includes(q) ||
					(p.techs || []).some((t: string) => t.toLowerCase().includes(q))
			);
		}
		return list;
	});

	// Metrics
	let totalSelectedProjects = $derived.by(() => {
		const set = new Set<string>();
		parts.forEach((p) => p.projectSlugs.forEach((s) => set.add(s)));
		return set.size;
	});

	let totalCalculatedHours = $derived.by(() => {
		return parts.reduce((sum, p) => sum + (Number(p.durationHours) || 0), 0);
	});

	function addPart() {
		const nextNum = parts.length + 1;
		parts.push({
			id: `part-${Date.now()}`,
			title: `Part ${nextNum}: Production Hardening & Scale`,
			description: 'Hardening sistem, automated verification, dan deployment.',
			durationHours: 2.5,
			projectSlugs: [],
		});
		activeTargetPartIndex = parts.length - 1;
	}

	function removePart(index: number) {
		if (parts.length <= 1) {
			addToast('Roadmap minimal harus memiliki 1 part.', 'error');
			return;
		}
		parts.splice(index, 1);
		if (activeTargetPartIndex >= parts.length) {
			activeTargetPartIndex = parts.length - 1;
		}
	}

	function toggleProjectInPart(partIndex: number, slug: string) {
		const part = parts[partIndex];
		if (!part) return;

		const exists = part.projectSlugs.indexOf(slug);
		if (exists >= 0) {
			part.projectSlugs.splice(exists, 1);
		} else {
			part.projectSlugs.push(slug);
		}
	}

	function removeProjectFromPart(partIndex: number, slugIndex: number) {
		parts[partIndex].projectSlugs.splice(slugIndex, 1);
	}

	// 1-Click AI Generation
	async function handleGenerateWithAi() {
		if (!aiPrompt.trim() || aiPrompt.trim().length < 5) {
			addToast('Tuliskan role target atau paste deskripsi pekerjaan minimal 5 karakter.', 'error');
			return;
		}

		isGenerating = true;
		try {
			const res = await fetch('/api/learnlists/ai-generate', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ prompt: aiPrompt }),
			});
			const result: any = await res.json();

			if (!res.ok || !result.success) {
				throw new Error(result.error || 'Gagal generate roadmap dengan AI.');
			}

			const plan = result.data;
			title = plan.title || title;
			description = plan.description || description;
			category = plan.category || category;
			level = plan.level || level;

			if (Array.isArray(plan.parts) && plan.parts.length > 0) {
				parts = plan.parts.map((p: any, idx: number) => ({
					id: `part-ai-${idx + 1}`,
					title: p.title || `Part ${idx + 1}`,
					description: p.description || '',
					durationHours: Number(p.durationHours) || 2.5,
					projectSlugs: Array.isArray(p.projectSlugs) ? p.projectSlugs : [],
				}));
			}

			addToast('✨ AI Role Roadmap berhasil disusun! Silakan sesuaikan dan publikasikan.', 'success');
			activeMode = 'manual'; // switch to review & tweak
		} catch (err: any) {
			addToast(err.message || 'Error saat menghubungi AI Gateway.', 'error');
		} finally {
			isGenerating = false;
		}
	}

	// Publish Track
	async function handlePublish() {
		if (!title.trim() || title.trim().length < 3) {
			addToast('Judul roadmap minimal 3 karakter.', 'error');
			return;
		}
		if (!description.trim() || description.trim().length < 10) {
			addToast('Deskripsi roadmap minimal 10 karakter.', 'error');
			return;
		}
		if (totalSelectedProjects === 0) {
			addToast('Tambahkan minimal 1 proyek hands-on ke dalam part.', 'error');
			return;
		}

		isPublishing = true;
		try {
			const payload = {
				title: title.trim(),
				description: description.trim(),
				category,
				level,
				icon,
				parts: parts.map((p: any, idx: number) => ({
					partNumber: idx + 1,
					title: p.title,
					description: p.description,
					durationHours: p.durationHours,
					projectSlugs: p.projectSlugs,
				})),
			};

			const res = await fetch('/api/learnlists/create', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify(payload),
			});
			const result: any = await res.json();

			if (!res.ok || !result.success) {
				throw new Error(result.error || 'Gagal mempublikasikan roadmap.');
			}

			addToast('🎉 Roadmap kustom berhasil dipublikasikan!', 'success');
			goto(`/explore/learnlists/${result.data.slug}`);
		} catch (err: any) {
			addToast(err.message || 'Terjadi kesalahan sistem.', 'error');
		} finally {
			isPublishing = false;
		}
	}

	function getProjectBySlug(slug: string) {
		return projects.find((p) => p.slug === slug);
	}
</script>

<svelte:head>
	<title>Create Custom LearnList Roadmap · NextWork</title>
</svelte:head>

<div class="creator-container">
	<!-- Top Navigation -->
	<div class="nav-bar">
		<a href="/explore/learnlists" class="back-link">
			<span class="arrow">←</span> Kembali ke Explore LearnLists
		</a>
		<div class="nav-meta">
			<span class="badge-role">ROADMAP ARCHITECT</span>
		</div>
	</div>

	<!-- Hero Header -->
	<header class="header-section">
		<div class="badge-row">
			<span class="meta-tag">CURATE & PUBLISH</span>
			<span class="meta-tag blue">ROLE-BASED CURRICULUM</span>
		</div>
		<h1 class="main-title">Build a Custom LearnList Track</h1>
		<p class="subtitle">
			Rancang jalur kurikulum berbasis hands-on projects dari katalog NextWork. Gunakan AI Roadmapper untuk
			mengonversi deskripsi pekerjaan menjadi playlist siap belajar, atau kurasi sendiri tahap demi tahap.
		</p>

		<!-- Mode Tabs -->
		<div class="mode-tabs">
			<button
				class="mode-btn {activeMode === 'ai' ? 'active' : ''}"
				onclick={() => (activeMode = 'ai')}
			>
				<span class="mode-icon">✨</span> AI Role Roadmapper (Prompt/Job Description)
			</button>
			<button
				class="mode-btn {activeMode === 'manual' ? 'active' : ''}"
				onclick={() => (activeMode = 'manual')}
			>
				<span class="mode-icon">🛠️</span> Manual Curator & Parts Arranger
			</button>
		</div>
	</header>

	<!-- AI Generator Card -->
	{#if activeMode === 'ai'}
		<div class="ai-box">
			<div class="ai-header">
				<div class="ai-badge">9ROUTER AI GATEWAY</div>
				<h2 class="ai-title">Prompt to LearnList Generator</h2>
				<p class="ai-desc">
					Tuliskan target role impianmu atau paste requirement lowongan kerja (LinkedIn/Jobstreet/Glints). AI akan membedah kualifikasi dan menyusun 4-part milestone yang paling relevan dari 21+ lab riil di sistem kita.
				</p>
			</div>

			<div class="ai-input-area">
				<textarea
					bind:value={aiPrompt}
					placeholder="Contoh: Senior AI & Infrastructure Engineer yang menguasai Anthropic Claude MCP, RAG Semantic Vector Search, Cloudflare Workers, dan Observability SRE..."
					rows="4"
					class="prompt-textarea"
				></textarea>

				<div class="prompt-quick-tags">
					<span class="quick-label">Contoh Cepat:</span>
					<button
						type="button"
						class="quick-pill"
						onclick={() => (aiPrompt = 'Senior AI Platform Engineer (RAG, MCP Server, Vector DB, Cloudflare Workers)')}
					>
						🤖 AI Platform Engineer
					</button>
					<button
						type="button"
						class="quick-pill"
						onclick={() => (aiPrompt = 'DevOps & Site Reliability Engineer (Docker, CI/CD, Alertmanager, SLO Downtime)')}
					>
						⚡ DevOps & SRE
					</button>
					<button
						type="button"
						class="quick-pill"
						onclick={() => (aiPrompt = 'Application Security & DevSecOps Specialist (OWASP Web Defense, JWT PKCE, Threat Modeling)')}
					>
						🛡️ Cyber Defense
					</button>
				</div>

				<div class="ai-action-row">
					<button
						class="btn-generate"
						disabled={isGenerating}
						onclick={handleGenerateWithAi}
					>
						{#if isGenerating}
							<span class="spinner"></span> Menganalisis Role & Membedah Katalog...
						{:else}
							✨ Susun 4-Part Roadmap Otomatis ➔
						{/if}
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- Creator Main Workspace -->
	<div class="workspace-grid">
		<!-- Left: Track Metadata & Parts Arranger -->
		<div class="main-column">
			<!-- Section 1: Basic Information -->
			<div class="card-section">
				<h2 class="section-title">1. Track Information</h2>
				<div class="form-grid">
					<div class="form-group full-width">
						<label for="track-title" class="form-label">Roadmap Title *</label>
						<input
							id="track-title"
							type="text"
							bind:value={title}
							placeholder="e.g. Production AI Agent & Knowledge Engineer"
							class="input-text"
						/>
					</div>

					<div class="form-group full-width">
						<label for="track-desc" class="form-label">Track Objective & Description *</label>
						<textarea
							id="track-desc"
							bind:value={description}
							placeholder="Jelaskan apa yang akan dibangun dan kompetensi apa yang dibuktikan..."
							rows="3"
							class="input-text"
						></textarea>
					</div>

					<div class="form-group">
						<label for="track-cat" class="form-label">Category</label>
						<select id="track-cat" bind:value={category} class="input-text">
							<option value="ai">AI & Machine Learning</option>
							<option value="cloud">Cloud Architecture</option>
							<option value="devops">DevOps & SRE</option>
							<option value="cyber">Cyber Defense</option>
							<option value="fullstack">Fullstack Architecture</option>
							<option value="data">Data Lakehouse</option>
						</select>
					</div>

					<div class="form-group">
						<label for="track-level" class="form-label">Difficulty Level</label>
						<select id="track-level" bind:value={level} class="input-text">
							<option value="Beginner">Beginner</option>
							<option value="Intermediate">Intermediate</option>
							<option value="Advanced">Advanced</option>
						</select>
					</div>
				</div>
			</div>

			<!-- Section 2: Sequential Parts Arranger -->
			<div class="card-section">
				<div class="section-header-row">
					<div>
						<h2 class="section-title">2. Curriculum Parts Breakdown</h2>
						<p class="section-desc">Bagi pembelajaran ke dalam bab berurutan. Tiap bab dapat berisi 1–3 proyek praktis.</p>
					</div>
					<button type="button" class="btn-secondary" onclick={addPart}>
						+ Tambah Part Baru
					</button>
				</div>

				<div class="parts-container">
					{#each parts as part, partIdx (part.id)}
						<div class="part-item {activeTargetPartIndex === partIdx ? 'active-part' : ''}">
							<div class="part-header-bar">
								<div class="part-label-group">
									<span class="part-badge">PART {partIdx + 1}</span>
									<input
										type="text"
										bind:value={part.title}
										placeholder="Judul Bagian ini..."
										class="part-title-input"
									/>
								</div>
								<div class="part-header-actions">
									<div class="duration-input-wrap">
										<input
											type="number"
											bind:value={part.durationHours}
											step="0.5"
											min="0.5"
											class="duration-input"
										/>
										<span class="duration-label">Jam</span>
									</div>
									<button
										type="button"
										class="btn-delete"
										title="Hapus Part"
										onclick={() => removePart(partIdx)}
									>
										✕
									</button>
								</div>
							</div>

							<div class="part-desc-wrap">
								<input
									type="text"
									bind:value={part.description}
									placeholder="Fokus capaian dan target kompetensi part ini..."
									class="part-desc-input"
								/>
							</div>

							<!-- Assigned Projects in this part -->
							<div class="assigned-projects-zone">
								<div class="zone-header">
									<span class="zone-label">Proyek Terpilih ({part.projectSlugs.length}):</span>
									<button
										type="button"
										class="btn-select-target {activeTargetPartIndex === partIdx ? 'selected' : ''}"
										onclick={() => (activeTargetPartIndex = partIdx)}
									>
										{activeTargetPartIndex === partIdx ? '✓ Menambahkan ke Part Ini' : '+ Pilih Part Ini untuk Menambah'}
									</button>
								</div>

								{#if part.projectSlugs.length === 0}
									<div class="empty-drop">
										Belum ada proyek terpilih di Part {partIdx + 1}. Klik proyek di kolom kanan untuk memasukkannya ke part ini.
									</div>
								{:else}
									<div class="assigned-chips-list">
										{#each part.projectSlugs as slug, sIdx}
											{@const p = getProjectBySlug(slug)}
											<div class="assigned-chip">
												<span class="chip-num">{sIdx + 1}.</span>
												<span class="chip-title">{p?.title || slug}</span>
												<span class="chip-cat">{p?.category || 'lab'}</span>
												<button
													type="button"
													class="chip-remove"
													onclick={() => removeProjectFromPart(partIdx, sIdx)}
												>
													✕
												</button>
											</div>
										{/each}
									</div>
								{/if}
							</div>
						</div>
					{/each}
				</div>
			</div>
		</div>

		<!-- Right: Catalog Picker & Live Publish Sidebar -->
		<div class="side-column">
			<!-- Publish Card -->
			<div class="summary-card">
				<h3 class="summary-title">Roadmap Overview</h3>
				<div class="summary-stats">
					<div class="stat-row">
						<span class="stat-label">Total Projects</span>
						<span class="stat-value">{totalSelectedProjects} Proyek</span>
					</div>
					<div class="stat-row">
						<span class="stat-label">Estimasi Waktu</span>
						<span class="stat-value">{totalCalculatedHours} Jam Belajar</span>
					</div>
					<div class="stat-row">
						<span class="stat-label">Jumlah Tahapan</span>
						<span class="stat-value">{parts.length} Parts</span>
					</div>
					<div class="stat-row">
						<span class="stat-label">Target Level</span>
						<span class="stat-value">{level}</span>
					</div>
				</div>

				<div class="publish-action-box">
					<button
						class="btn-publish"
						disabled={isPublishing || totalSelectedProjects === 0}
						onclick={handlePublish}
					>
						{#if isPublishing}
							<span class="spinner"></span> Menerbitkan...
						{:else}
							🚀 Publikasikan LearnList
						{/if}
					</button>
					<p class="publish-note">
						Roadmap akan langsung tayang di katalog publik dan terhubung ke profil builder kamu.
					</p>
				</div>
			</div>

			<!-- Project Catalog Picker -->
			<div class="catalog-picker-card">
				<div class="picker-header">
					<h3 class="picker-title">Katalog Lab Hands-on</h3>
					<p class="picker-sub">
						Pilih proyek untuk dimasukkan ke <strong class="target-highlight">Part {activeTargetPartIndex + 1}</strong>:
					</p>
				</div>

				<!-- Search & Filter -->
				<div class="filter-box">
					<input
						type="text"
						bind:value={searchQuery}
						placeholder="Cari proyek atau teknologi (MCP, RAG, Docker)..."
						class="search-mini"
					/>
					<div class="cat-pill-scroll">
						{#each categories as cat}
							<button
								type="button"
								class="cat-mini-pill {selectedCategoryFilter === cat.id ? 'active' : ''}"
								onclick={() => (selectedCategoryFilter = cat.id)}
							>
								{cat.label}
							</button>
						{/each}
					</div>
				</div>

				<!-- Project Items List -->
				<div class="catalog-items-list">
					{#each filteredProjects as p (p.slug)}
						{@const isSelectedInActive = parts[activeTargetPartIndex]?.projectSlugs.includes(p.slug)}
						<div class="catalog-item {isSelectedInActive ? 'item-selected' : ''}">
							<div class="item-main">
								<div class="item-badges">
									<span class="item-cat">{p.category}</span>
									<span class="item-diff">{p.difficulty}</span>
									<span class="item-time">{p.timeEstimate || '2 jam'}</span>
								</div>
								<h4 class="item-title">{p.title}</h4>
								<p class="item-desc">{p.description}</p>
								<div class="item-techs">
									{#each (p.techs || []).slice(0, 3) as tech}
										<span class="tech-tag">{tech}</span>
									{/each}
								</div>
							</div>
							<button
								type="button"
								class="btn-toggle-proj {isSelectedInActive ? 'active' : ''}"
								onclick={() => toggleProjectInPart(activeTargetPartIndex, p.slug)}
							>
								{isSelectedInActive ? '✓ Terpilih' : '+ Masukkan'}
							</button>
						</div>
					{/each}
				</div>
			</div>
		</div>
	</div>
</div>

<style>
	.creator-container {
		max-width: 1320px;
		margin: 0 auto;
		padding: 2rem 1.5rem 6rem;
		font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
		color: #0f172a;
	}

	.nav-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 2rem;
		padding-bottom: 1rem;
		border-bottom: 1px solid #ded8cc;
	}

	.back-link {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.875rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}
	.back-link:hover {
		text-decoration: underline;
	}

	.badge-role {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.08em;
		background: #f1ebd8;
		color: #554422;
		padding: 0.25rem 0.625rem;
		border: 1px solid #d4c8aa;
	}

	.header-section {
		margin-bottom: 2.5rem;
	}

	.badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.75rem;
	}

	.meta-tag {
		font-size: 0.6875rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		padding: 0.2rem 0.5rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #334155;
	}

	.meta-tag.blue {
		background: #eef4f9;
		border-color: #c7d9e8;
		color: #1e3a5f;
	}

	.main-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.25rem;
		font-weight: 700;
		color: #0f172a;
		margin: 0 0 0.75rem 0;
		letter-spacing: -0.02em;
	}

	.subtitle {
		font-size: 1rem;
		line-height: 1.6;
		color: #475569;
		max-width: 820px;
		margin: 0 0 1.5rem 0;
	}

	.mode-tabs {
		display: flex;
		gap: 0.5rem;
		border-bottom: 2px solid #0f172a;
		padding-bottom: 0;
	}

	.mode-btn {
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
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
	}

	.mode-btn.active {
		background: #ffffff;
		border: 2px solid #0f172a;
		border-bottom: 2px solid #ffffff;
		color: #0f172a;
	}

	.ai-box {
		background: #f8fafc;
		border: 2px solid #1e3a5f;
		padding: 1.5rem;
		margin-bottom: 2.5rem;
	}

	.ai-header {
		margin-bottom: 1rem;
	}

	.ai-badge {
		display: inline-block;
		font-size: 0.6875rem;
		font-weight: 700;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.5rem;
		margin-bottom: 0.5rem;
	}

	.ai-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.375rem;
		margin: 0 0 0.35rem 0;
		color: #0f172a;
	}

	.ai-desc {
		font-size: 0.875rem;
		color: #475569;
		margin: 0;
		line-height: 1.5;
	}

	.prompt-textarea {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #cbd5e1;
		padding: 0.75rem 1rem;
		font-size: 0.9375rem;
		line-height: 1.5;
		margin-top: 1rem;
		background: #ffffff;
		color: #0f172a;
		font-family: inherit;
		resize: vertical;
	}

	.prompt-textarea:focus {
		outline: 2px solid #1e3a5f;
	}

	.prompt-quick-tags {
		display: flex;
		flex-wrap: wrap;
		align-items: center;
		gap: 0.5rem;
		margin-top: 0.75rem;
	}

	.quick-label {
		font-size: 0.75rem;
		font-weight: 600;
		color: #64748b;
	}

	.quick-pill {
		background: #ffffff;
		border: 1px solid #cbd5e1;
		font-size: 0.75rem;
		font-weight: 500;
		padding: 0.25rem 0.625rem;
		cursor: pointer;
		color: #334155;
	}
	.quick-pill:hover {
		border-color: #1e3a5f;
		color: #1e3a5f;
	}

	.ai-action-row {
		display: flex;
		justify-content: flex-end;
		margin-top: 1rem;
	}

	.btn-generate {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #0f172a;
		padding: 0.75rem 1.5rem;
		font-size: 0.875rem;
		font-weight: 600;
		cursor: pointer;
	}
	.btn-generate:hover:not(:disabled) {
		background: #152943;
	}
	.btn-generate:disabled {
		opacity: 0.7;
		cursor: not-allowed;
	}

	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 380px;
		gap: 2rem;
		align-items: start;
	}

	@media (max-width: 1024px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
	}

	.card-section {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.5rem;
		margin-bottom: 2rem;
	}

	.section-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.25rem;
		font-weight: 700;
		margin: 0 0 1rem 0;
		color: #0f172a;
	}

	.section-header-row {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1.25rem;
	}

	.section-desc {
		font-size: 0.875rem;
		color: #64748b;
		margin: 0.25rem 0 0 0;
	}

	.form-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1rem;
	}

	.form-group.full-width {
		grid-column: 1 / -1;
	}

	.form-label {
		display: block;
		font-size: 0.75rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.04em;
		color: #475569;
		margin-bottom: 0.35rem;
	}

	.input-text {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 0.625rem 0.875rem;
		font-size: 0.875rem;
		color: #0f172a;
		font-family: inherit;
	}

	.input-text:focus {
		outline: 2px solid #1e3a5f;
		background: #ffffff;
	}

	.btn-secondary {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.4rem 0.875rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}
	.btn-secondary:hover {
		background: #eee8d8;
	}

	.parts-container {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.part-item {
		border: 1px solid #ded8cc;
		background: #fbfbf9;
		padding: 1.25rem;
		transition: border-color 0.15s ease;
	}

	.part-item.active-part {
		border: 2px solid #1e3a5f;
		background: #ffffff;
	}

	.part-header-bar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		margin-bottom: 0.75rem;
	}

	.part-label-group {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		flex: 1;
	}

	.part-badge {
		font-size: 0.6875rem;
		font-weight: 700;
		background: #0f172a;
		color: #ffffff;
		padding: 0.2rem 0.5rem;
		white-space: nowrap;
	}

	.part-title-input {
		flex: 1;
		font-weight: 600;
		font-size: 0.9375rem;
		border: 1px solid #ded8cc;
		padding: 0.4rem 0.625rem;
		background: #ffffff;
	}

	.part-header-actions {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.duration-input-wrap {
		display: flex;
		align-items: center;
		gap: 0.25rem;
	}

	.duration-input {
		width: 48px;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.4rem;
		text-align: center;
		font-size: 0.8125rem;
		font-weight: 600;
	}

	.duration-label {
		font-size: 0.75rem;
		color: #64748b;
	}

	.btn-delete {
		background: transparent;
		border: 1px solid #e2e8f0;
		color: #a63d40;
		cursor: pointer;
		font-size: 0.875rem;
		padding: 0.25rem 0.5rem;
	}
	.btn-delete:hover {
		background: #fee2e2;
		border-color: #fca5a5;
	}

	.part-desc-input {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #e2e8f0;
		padding: 0.4rem 0.625rem;
		font-size: 0.8125rem;
		color: #475569;
		margin-bottom: 0.75rem;
	}

	.assigned-projects-zone {
		background: #f8fafc;
		border: 1px dashed #cbd5e1;
		padding: 0.75rem;
	}

	.zone-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.zone-label {
		font-size: 0.75rem;
		font-weight: 700;
		color: #475569;
	}

	.btn-select-target {
		font-size: 0.6875rem;
		font-weight: 600;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.25rem 0.5rem;
		cursor: pointer;
		color: #475569;
	}

	.btn-select-target.selected {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #0f172a;
	}

	.empty-drop {
		font-size: 0.75rem;
		color: #94a3b8;
		font-style: italic;
		text-align: center;
		padding: 0.75rem 0;
	}

	.assigned-chips-list {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.assigned-chip {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.35rem 0.625rem;
		font-size: 0.75rem;
	}

	.chip-num {
		font-weight: 700;
		color: #1e3a5f;
	}

	.chip-title {
		flex: 1;
		font-weight: 600;
		color: #0f172a;
	}

	.chip-cat {
		font-size: 0.6875rem;
		color: #64748b;
		background: #f1f5f9;
		padding: 0.1rem 0.35rem;
	}

	.chip-remove {
		background: none;
		border: none;
		color: #94a3b8;
		cursor: pointer;
		font-size: 0.75rem;
	}
	.chip-remove:hover {
		color: #a63d40;
	}

	/* Side Column */
	.summary-card {
		background: #ffffff;
		border: 2px solid #0f172a;
		padding: 1.5rem;
		margin-bottom: 1.5rem;
	}

	.summary-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 1rem 0;
		color: #0f172a;
	}

	.summary-stats {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1rem;
		margin-bottom: 1rem;
	}

	.stat-row {
		display: flex;
		justify-content: space-between;
		font-size: 0.8125rem;
	}

	.stat-label {
		color: #64748b;
	}

	.stat-value {
		font-weight: 700;
		color: #0f172a;
	}

	.btn-publish {
		width: 100%;
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #1f5636;
		padding: 0.75rem 1rem;
		font-size: 0.875rem;
		font-weight: 700;
		cursor: pointer;
	}
	.btn-publish:hover:not(:disabled) {
		background: #256641;
	}
	.btn-publish:disabled {
		opacity: 0.6;
		cursor: not-allowed;
	}

	.publish-note {
		font-size: 0.6875rem;
		color: #64748b;
		text-align: center;
		margin: 0.75rem 0 0 0;
		line-height: 1.4;
	}

	.catalog-picker-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 1.25rem;
	}

	.picker-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.125rem;
		margin: 0 0 0.25rem 0;
	}

	.picker-sub {
		font-size: 0.75rem;
		color: #64748b;
		margin: 0 0 0.75rem 0;
	}

	.target-highlight {
		color: #1e3a5f;
	}

	.filter-box {
		margin-bottom: 1rem;
	}

	.search-mini {
		width: 100%;
		box-sizing: border-box;
		border: 1px solid #cbd5e1;
		padding: 0.4rem 0.625rem;
		font-size: 0.75rem;
		margin-bottom: 0.5rem;
	}

	.cat-pill-scroll {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem;
	}

	.cat-mini-pill {
		font-size: 0.6875rem;
		padding: 0.15rem 0.4rem;
		background: #f1f5f9;
		border: 1px solid #e2e8f0;
		color: #475569;
		cursor: pointer;
	}

	.cat-mini-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #0f172a;
	}

	.catalog-items-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
		max-height: 520px;
		overflow-y: auto;
		padding-right: 0.25rem;
	}

	.catalog-item {
		border: 1px solid #e2e8f0;
		background: #fbfbf9;
		padding: 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.catalog-item.item-selected {
		border-color: #2d7a4f;
		background: #f0fdf4;
	}

	.item-badges {
		display: flex;
		gap: 0.35rem;
		font-size: 0.625rem;
		font-weight: 700;
		margin-bottom: 0.25rem;
	}

	.item-cat {
		background: #e2e8f0;
		padding: 0.1rem 0.35rem;
		color: #334155;
	}

	.item-diff {
		background: #fef3c7;
		padding: 0.1rem 0.35rem;
		color: #92400e;
	}

	.item-time {
		color: #64748b;
	}

	.item-title {
		font-size: 0.8125rem;
		font-weight: 700;
		margin: 0 0 0.25rem 0;
		color: #0f172a;
		line-height: 1.3;
	}

	.item-desc {
		font-size: 0.6875rem;
		color: #64748b;
		margin: 0 0 0.35rem 0;
		line-height: 1.35;
		display: -webkit-box;
		-webkit-line-clamp: 2;
		-webkit-box-orient: vertical;
		overflow: hidden;
	}

	.item-techs {
		display: flex;
		flex-wrap: wrap;
		gap: 0.25rem;
	}

	.tech-tag {
		font-size: 0.5625rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		padding: 0.05rem 0.3rem;
		color: #475569;
	}

	.btn-toggle-proj {
		align-self: flex-start;
		font-size: 0.6875rem;
		font-weight: 600;
		padding: 0.25rem 0.5rem;
		background: #ffffff;
		border: 1px solid #cbd5e1;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-toggle-proj.active {
		background: #2d7a4f;
		color: #ffffff;
		border-color: #1f5636;
	}

	.spinner {
		display: inline-block;
		width: 12px;
		height: 12px;
		border: 2px solid rgba(255, 255, 255, 0.4);
		border-top-color: #ffffff;
		border-radius: 50%;
		animation: spin 0.6s linear infinite;
		vertical-align: middle;
		margin-right: 0.35rem;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}
</style>
