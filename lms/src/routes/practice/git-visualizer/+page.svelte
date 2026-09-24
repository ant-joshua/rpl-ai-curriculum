<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface CommitNode {
		hash: string;
		branch: string;
		message: string;
		parentHashes: string[];
		x: number;
		y: number;
		color: string;
	}

	interface BranchRef {
		name: string;
		headCommitHash: string;
		color: string;
	}

	let branches = $state<BranchRef[]>([
		{ name: 'main', headCommitHash: 'c2', color: '#1e3a5f' },
		{ name: 'feature/auth', headCommitHash: 'c4', color: '#2d7a4f' },
	]);

	let currentBranch = $state('feature/auth');
	let commitMessage = $state('feat: implement JWT verification');
	let isConflictOpen = $state(false);
	let conflictResolution = $state('both'); // 'current' | 'incoming' | 'both' | 'custom'
	let customConflictCode = $state(`export const API_CONFIG = {
  baseUrl: "https://api.v2.internal",
  timeoutMs: 5000,
  enableSsl: true,
};`);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		info: (msg: string) => addToast(msg, 'info'),
		error: (msg: string) => addToast(msg, 'error'),
	};

	let commits = $state<CommitNode[]>([
		{ hash: 'c1', branch: 'main', message: 'Initial project boilerplate', parentHashes: [], x: 60, y: 150, color: '#1e3a5f' },
		{ hash: 'c2', branch: 'main', message: 'Add database pool config', parentHashes: ['c1'], x: 180, y: 150, color: '#1e3a5f' },
		{ hash: 'c3', branch: 'feature/auth', message: 'Add bcrypt user hashing', parentHashes: ['c2'], x: 280, y: 70, color: '#2d7a4f' },
		{ hash: 'c4', branch: 'feature/auth', message: 'Add session store redis', parentHashes: ['c3'], x: 400, y: 70, color: '#2d7a4f' },
	]);

	function getActiveHeadCommit(): CommitNode | undefined {
		const b = branches.find((item) => item.name === currentBranch);
		if (!b) return undefined;
		return commits.find((c) => c.hash === b.headCommitHash);
	}

	function handleNewCommit() {
		if (!commitMessage.trim()) {
			toast.error('Pesan commit tidak boleh kosong.');
			return;
		}

		const head = getActiveHeadCommit();
		const newHash = `c${commits.length + 1}`;
		const currentB = branches.find((b) => b.name === currentBranch);
		const branchColor = currentB ? currentB.color : '#4a5568';
		const nextX = (head ? head.x : 50) + 110;
		const nextY = head ? head.y : 150;

		const newCommit: CommitNode = {
			hash: newHash,
			branch: currentBranch,
			message: commitMessage.trim(),
			parentHashes: head ? [head.hash] : [],
			x: nextX,
			y: nextY,
			color: branchColor,
		};

		commits = [...commits, newCommit];
		if (currentB) {
			currentB.headCommitHash = newHash;
		}

		toast.success(`[${newHash}] ${commitMessage}`);
		commitMessage = '';
	}

	function switchBranch(targetName: string) {
		currentBranch = targetName;
		toast.info(`Switched to branch '${targetName}'`);
	}

	function createBranch(name: string) {
		const clean = name.trim().replace(/\s+/g, '-');
		if (!clean) return;
		if (branches.some((b) => b.name === clean)) {
			toast.error('Nama branch sudah ada.');
			return;
		}
		const head = getActiveHeadCommit();
		const palette = ['#b8860b', '#7c3aed', '#0284c7', '#dc2626'];
		const color = palette[branches.length % palette.length];

		branches = [...branches, { name: clean, headCommitHash: head ? head.hash : 'c1', color }];
		currentBranch = clean;
		toast.success(`Branch baru '${clean}' dibuat.`);
	}

	function triggerMergeConflictSimulation() {
		isConflictOpen = true;
	}

	function resolveAndCompleteMerge() {
		const targetB = branches.find((b) => b.name === 'main');
		const head = getActiveHeadCommit();
		if (!targetB || !head) return;

		const newHash = `c${commits.length + 1}`;
		const mergeCommit: CommitNode = {
			hash: newHash,
			branch: currentBranch,
			message: `Merge branch 'main' into ${currentBranch} (Resolved conflict)`,
			parentHashes: [head.hash, targetB.headCommitHash],
			x: Math.max(head.x, 300) + 120,
			y: head.y,
			color: '#7c3aed',
		};

		commits = [...commits, mergeCommit];
		const currentB = branches.find((b) => b.name === currentBranch);
		if (currentB) currentB.headCommitHash = newHash;

		isConflictOpen = false;
		toast.success(`Merge berhasil diselesaikan! Commit ${newHash} terbentuk.`);
	}

	function runRebase() {
		const mainBranch = branches.find((b) => b.name === 'main');
		if (!mainBranch) return;
		const mainHead = commits.find((c) => c.hash === mainBranch.headCommitHash);
		if (!mainHead) return;

		// Replay feature commits linearly on top of main
		const featureCommits = commits.filter((c) => c.branch === currentBranch);
		let currentParent = mainHead.hash;
		let startX = mainHead.x + 110;

		featureCommits.forEach((fc) => {
			fc.parentHashes = [currentParent];
			fc.x = startX;
			fc.y = mainHead.y; // Linear on the same plane
			currentParent = fc.hash;
			startX += 110;
		});

		commits = [...commits];
		toast.success(`git rebase main: Branch ${currentBranch} di-rebase secara linear di atas main.`);
	}

	function resetWorkspace() {
		branches = [
			{ name: 'main', headCommitHash: 'c2', color: '#1e3a5f' },
			{ name: 'feature/auth', headCommitHash: 'c4', color: '#2d7a4f' },
		];
		currentBranch = 'feature/auth';
		commits = [
			{ hash: 'c1', branch: 'main', message: 'Initial project boilerplate', parentHashes: [], x: 60, y: 150, color: '#1e3a5f' },
			{ hash: 'c2', branch: 'main', message: 'Add database pool config', parentHashes: ['c1'], x: 180, y: 150, color: '#1e3a5f' },
			{ hash: 'c3', branch: 'feature/auth', message: 'Add bcrypt user hashing', parentHashes: ['c2'], x: 280, y: 70, color: '#2d7a4f' },
			{ hash: 'c4', branch: 'feature/auth', message: 'Add session store redis', parentHashes: ['c3'], x: 400, y: 70, color: '#2d7a4f' },
		];
		isConflictOpen = false;
		toast.info('Workspace Git direset ke kondisi awal.');
	}
</script>

<svelte:head>
	<title>Interactive Git DAG & Merge Conflict Simulator | NextWork</title>
</svelte:head>

<div class="git-page">
	<div class="top-nav">
		<a href="/practice" class="btn-back">← Kembali ke Practice</a>
		<div class="brand-tag">🌿 GIT DAG ARCHITECTURE LAB</div>
	</div>

	<header class="header">
		<div class="header-pre">DIRECTED ACYCLIC GRAPH & VERSION CONTROL SANDBOX</div>
		<h1 class="page-title">Interactive Git DAG & Conflict Simulator</h1>
		<p class="page-subtitle">
			Pahami struktur internal Git Directed Acyclic Graph (DAG), simulasi <strong>rebase vs 3-way merge</strong>, dan selesaikan <strong>merge conflicts</strong> secara interaktif.
		</p>
	</header>

	<!-- Action Controls Toolbar -->
	<div class="toolbar">
		<div class="tool-section">
			<span class="label">Branch Aktif:</span>
			{#each branches as b}
				<button
					type="button"
					class="btn-branch"
					class:active={currentBranch === b.name}
					style="--b-color: {b.color}"
					onclick={() => switchBranch(b.name)}
				>
					🌿 {b.name}
				</button>
			{/each}
			<button
				type="button"
				class="btn-add-branch"
				onclick={() => {
					const name = prompt('Masukkan nama branch baru:');
					if (name) createBranch(name);
				}}
			>
				+ New Branch
			</button>
		</div>

		<div class="tool-section actions">
			<button type="button" class="btn-tool" onclick={runRebase}>
				⚡ git rebase main
			</button>
			<button type="button" class="btn-tool warning" onclick={triggerMergeConflictSimulation}>
				⚠️ Simulate Merge Conflict
			</button>
			<button type="button" class="btn-tool danger" onclick={resetWorkspace}>
				🔄 Reset DAG
			</button>
		</div>
	</div>

	<!-- Commit Input Bar -->
	<div class="commit-bar">
		<span class="git-prompt">git commit -m</span>
		<input
			type="text"
			bind:value={commitMessage}
			placeholder="Tulis pesan commit baru..."
			class="commit-input"
			onkeydown={(e) => {
				if (e.key === 'Enter') handleNewCommit();
			}}
		/>
		<button type="button" class="btn-commit" onclick={handleNewCommit}>
			Commit ke {currentBranch}
		</button>
	</div>

	<!-- Interactive DAG Visualization Stage -->
	<div class="dag-stage">
		<svg class="dag-svg" width="100%" height="280">
			<!-- Render Edges (Parents to Commits) -->
			{#each commits as c}
				{#each c.parentHashes as pHash}
					{@const parent = commits.find((item) => item.hash === pHash)}
					{#if parent}
						<path
							d="M {parent.x} {parent.y} C {parent.x + 40} {parent.y}, {c.x - 40} {c.y}, {c.x} {c.y}"
							fill="none"
							stroke={c.color}
							stroke-width="3"
							stroke-dasharray={c.message.includes('Merge') ? '4 2' : 'none'}
						/>
					{/if}
				{/each}
			{/each}

			<!-- Render Commit Nodes -->
			{#each commits as c}
				{@const isHead = branches.some((b) => b.headCommitHash === c.hash && b.name === currentBranch)}
				<g class="commit-node-g" transform="translate({c.x}, {c.y})">
					<circle
						r={isHead ? 18 : 14}
						fill="#ffffff"
						stroke={c.color}
						stroke-width={isHead ? 4 : 3}
					/>
					<text
						text-anchor="middle"
						dy="4"
						font-family="monospace"
						font-size="11"
						font-weight="bold"
						fill="#1a202c"
					>
						{c.hash}
					</text>

					<!-- Branch / HEAD indicator tags -->
					{#each branches.filter((b) => b.headCommitHash === c.hash) as bRef, i}
						<g transform="translate(0, {26 + i * 18})">
							<rect
								x="-35"
								y="-8"
								width="70"
								height="16"
								rx="3"
								fill={bRef.color}
							/>
							<text
								text-anchor="middle"
								dy="3.5"
								font-size="9"
								font-weight="700"
								fill="#ffffff"
							>
								{bRef.name}
							</text>
						</g>
					{/each}
				</g>
			{/each}
		</svg>

		<div class="dag-legend">
			<span class="legend-item"><span class="dot main"></span> main branch</span>
			<span class="legend-item"><span class="dot feature"></span> feature branch</span>
			<span class="legend-item"><span class="dot merge"></span> merge commit</span>
			<span class="legend-item">📌 Garis putus-putus = 3-way merge commit dual-parents</span>
		</div>
	</div>

	<!-- Interactive Merge Conflict Modal Sandbox -->
	{#if isConflictOpen}
		<div class="conflict-modal">
			<div class="modal-card">
				<div class="modal-head">
					<div class="head-title">⚠️ CONFLICT (content): Merge conflict in src/config.ts</div>
					<button type="button" class="btn-close" onclick={() => (isConflictOpen = false)}>×</button>
				</div>
				<p class="modal-desc">
					Terjadi tabrakan perubahan baris pada <code>src/config.ts</code> antara branch <code>HEAD ({currentBranch})</code> dan branch <code>main</code>. Pilih strategi resolusi atau edit kodenya secara langsung.
				</p>

				<!-- Conflict Resolution Options -->
				<div class="conflict-actions">
					<button
						type="button"
						class="btn-opt"
						class:active={conflictResolution === 'current'}
						onclick={() => (conflictResolution = 'current')}
					>
						Accept Current Change (HEAD)
					</button>
					<button
						type="button"
						class="btn-opt"
						class:active={conflictResolution === 'incoming'}
						onclick={() => (conflictResolution = 'incoming')}
					>
						Accept Incoming Change (main)
					</button>
					<button
						type="button"
						class="btn-opt"
						class:active={conflictResolution === 'both'}
						onclick={() => (conflictResolution = 'both')}
					>
						Accept Both Changes
					</button>
				</div>

				<!-- Code Diff Viewer -->
				<div class="diff-viewer">
					<div class="diff-line marker">&lt;&lt;&lt;&lt;&lt;&lt;&lt; HEAD ({currentBranch})</div>
					<div class="diff-line current" class:dimmed={conflictResolution === 'incoming'}>
						+ baseUrl: "https://api.v2.internal", // New Auth API endpoint
					</div>
					<div class="diff-line marker">=======</div>
					<div class="diff-line incoming" class:dimmed={conflictResolution === 'current'}>
						+ timeoutMs: 5000, enableSsl: true, // Database timeout pool config
					</div>
					<div class="diff-line marker">&gt;&gt;&gt;&gt;&gt;&gt;&gt; main</div>
				</div>

				<!-- Result Code Sandbox Preview -->
				<div class="resolved-preview">
					<div class="preview-label">File yang Dihasilkan (Final Clean File):</div>
					<textarea
						bind:value={customConflictCode}
						rows="5"
						class="code-editor"
					></textarea>
				</div>

				<div class="modal-footer">
					<button type="button" class="btn-cancel" onclick={() => (isConflictOpen = false)}>
						Batalkan Merge (git merge --abort)
					</button>
					<button type="button" class="btn-resolve" onclick={resolveAndCompleteMerge}>
						✅ Resolve Conflict & Selesaikan Merge
					</button>
				</div>
			</div>
		</div>
	{/if}

	<!-- Commit Log History List -->
	<div class="log-card">
		<h3 class="log-title">📜 Git Commit Log (DAG History)</h3>
		<div class="log-list">
			{#each commits.slice().reverse() as c}
				<div class="log-item">
					<span class="commit-hash" style="color: {c.color}">{c.hash}</span>
					<span class="commit-branch" style="background: {c.color}15; color: {c.color}">{c.branch}</span>
					<span class="commit-msg">{c.message}</span>
					<span class="commit-parents">parents: {c.parentHashes.join(', ') || 'root'}</span>
				</div>
			{/each}
		</div>
	</div>
</div>

<style>
	.git-page {
		max-width: 1180px;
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

	.toolbar {
		display: flex;
		justify-content: space-between;
		align-items: center;
		flex-wrap: wrap;
		gap: 1rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.75rem 1rem;
		margin-bottom: 1.25rem;
	}

	.tool-section {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-branch {
		font-size: 0.8rem;
		font-weight: 700;
		padding: 0.35rem 0.75rem;
		border-radius: 6px;
		border: 1px solid #ded8cc;
		background: #ffffff;
		color: var(--b-color);
		cursor: pointer;
	}

	.btn-branch.active {
		background: var(--b-color);
		color: #ffffff;
		border-color: var(--b-color);
	}

	.btn-add-branch {
		font-size: 0.78rem;
		font-weight: 600;
		padding: 0.35rem 0.65rem;
		border-radius: 6px;
		border: 1px dashed #718096;
		background: transparent;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-tool {
		font-size: 0.8rem;
		font-weight: 600;
		padding: 0.4rem 0.75rem;
		border-radius: 6px;
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-tool.warning {
		color: #b8860b;
		border-color: #fef3c7;
		background: #fffbeb;
	}

	.btn-tool.danger {
		color: #a63d40;
		border-color: #fee2e2;
		background: #fef2f2;
	}

	.commit-bar {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 0.5rem 0.75rem;
		margin-bottom: 1.5rem;
	}

	.git-prompt {
		font-family: monospace;
		font-size: 0.85rem;
		font-weight: 700;
		color: #718096;
	}

	.commit-input {
		flex: 1;
		font-size: 0.85rem;
		border: none;
		outline: none;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.btn-commit {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.45rem 1rem;
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		cursor: pointer;
	}

	.dag-stage {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem 1rem;
		margin-bottom: 1.5rem;
		overflow-x: auto;
	}

	.dag-legend {
		display: flex;
		align-items: center;
		gap: 1.25rem;
		font-size: 0.78rem;
		color: #718096;
		margin-top: 1rem;
		border-top: 1px solid #f0eee6;
		padding-top: 0.75rem;
	}

	.legend-item {
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}

	.dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
	}

	.dot.main { background: #1e3a5f; }
	.dot.feature { background: #2d7a4f; }
	.dot.merge { background: #7c3aed; }

	.conflict-modal {
		position: fixed;
		inset: 0;
		background: rgba(0, 0, 0, 0.5);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 50;
		padding: 1rem;
	}

	.modal-card {
		background: #ffffff;
		border-radius: 8px;
		max-width: 680px;
		width: 100%;
		padding: 1.5rem;
		box-shadow: 0 10px 25px rgba(0, 0, 0, 0.2);
	}

	.modal-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.75rem;
	}

	.head-title {
		font-family: monospace;
		font-size: 0.95rem;
		font-weight: 700;
		color: #a63d40;
	}

	.btn-close {
		font-size: 1.25rem;
		background: transparent;
		border: none;
		cursor: pointer;
	}

	.modal-desc {
		font-size: 0.85rem;
		color: #4a5568;
		margin-bottom: 1rem;
		line-height: 1.45;
	}

	.conflict-actions {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.btn-opt {
		flex: 1;
		font-size: 0.78rem;
		font-weight: 600;
		padding: 0.5rem;
		border: 1px solid #ded8cc;
		background: #f8f6f1;
		border-radius: 6px;
		cursor: pointer;
	}

	.btn-opt.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.diff-viewer {
		background: #1a202c;
		border-radius: 6px;
		padding: 0.75rem;
		font-family: monospace;
		font-size: 0.8rem;
		margin-bottom: 1rem;
	}

	.diff-line {
		padding: 0.2rem 0.4rem;
		border-radius: 3px;
	}

	.diff-line.marker {
		color: #a0aec0;
	}

	.diff-line.current {
		background: rgba(45, 122, 79, 0.3);
		color: #68d391;
	}

	.diff-line.incoming {
		background: rgba(30, 58, 95, 0.4);
		color: #90cdf4;
	}

	.diff-line.dimmed {
		opacity: 0.3;
	}

	.preview-label {
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		margin-bottom: 0.35rem;
	}

	.code-editor {
		width: 100%;
		font-family: monospace;
		font-size: 0.8rem;
		padding: 0.6rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		box-sizing: border-box;
	}

	.modal-footer {
		display: flex;
		justify-content: flex-end;
		gap: 0.75rem;
		margin-top: 1.25rem;
	}

	.btn-cancel {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.5rem 1rem;
		border: 1px solid #ded8cc;
		background: #ffffff;
		border-radius: 6px;
		cursor: pointer;
	}

	.btn-resolve {
		font-size: 0.82rem;
		font-weight: 600;
		padding: 0.5rem 1rem;
		background: #2d7a4f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		cursor: pointer;
	}

	.log-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.log-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
		border-bottom: 1px solid #f0eee6;
		padding-bottom: 0.5rem;
	}

	.log-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.log-item {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		font-size: 0.82rem;
		padding: 0.4rem 0.5rem;
		border-radius: 4px;
		background: #f8f6f1;
	}

	.commit-hash {
		font-family: monospace;
		font-weight: 700;
	}

	.commit-branch {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.commit-msg {
		flex: 1;
		color: #2d3748;
	}

	.commit-parents {
		font-family: monospace;
		font-size: 0.75rem;
		color: #718096;
	}
</style>
