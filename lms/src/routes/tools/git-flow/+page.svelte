<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface CommitNode {
		hash: string;
		message: string;
		branch: string;
		parents: string[];
		x: number;
		y: number;
		color: string;
	}

	interface BranchInfo {
		name: string;
		tip: string;
		color: string;
	}

	let activeBranch = $state('main');
	let headCommit = $state('c4');
	let commitMsgInput = $state('');
	let terminalCmd = $state('');
	let commandHistory = $state<string[]>([
		'$ git status',
		'On branch main. Working tree clean.',
		'$ git log --oneline --graph'
	]);

	// Interactive 3-way Conflict Resolver State
	let inConflict = $state(false);
	let conflictFile = $state('src/config/auth-strategy.ts');
	let conflictCurrent = $state("export const AUTH_PROVIDER = 'JWT_COOKIE_SECURE';\nexport const SESSION_TTL = 7 * 86400;");
	let conflictIncoming = $state("export const AUTH_PROVIDER = 'OAUTH2_PKCE_WITH_ROTATION';\nexport const SESSION_TTL = 3600; // 1 hr rotation");
	let resolvedCode = $state('');
	let conflictResolved = $state(false);
	let earnedXp = $state(0);

	let branches = $state<BranchInfo[]>([
		{ name: 'main', tip: 'c4', color: '#1e3a5f' },
		{ name: 'feat/oauth-login', tip: 'c6', color: '#2d7a4f' },
		{ name: 'hotfix/leak-patch', tip: 'c7', color: '#dc2626' }
	]);

	let commits = $state<CommitNode[]>([
		{ hash: 'c1', message: 'Initial repository scaffold', branch: 'main', parents: [], x: 60, y: 150, color: '#1e3a5f' },
		{ hash: 'c2', message: 'Add SQLite D1 database helper', branch: 'main', parents: ['c1'], x: 180, y: 150, color: '#1e3a5f' },
		{ hash: 'c3', message: 'Implement RBAC middleware', branch: 'main', parents: ['c2'], x: 300, y: 150, color: '#1e3a5f' },
		{ hash: 'c4', message: 'Enforce rate-limiting on login', branch: 'main', parents: ['c3'], x: 420, y: 150, color: '#1e3a5f' },
		{ hash: 'c5', message: 'Add OAuth PKCE client state', branch: 'feat/oauth-login', parents: ['c2'], x: 300, y: 70, color: '#2d7a4f' },
		{ hash: 'c6', message: 'Add token rotation callback', branch: 'feat/oauth-login', parents: ['c5'], x: 420, y: 70, color: '#2d7a4f' },
		{ hash: 'c7', message: 'Fix token header leak in logs', branch: 'hotfix/leak-patch', parents: ['c3'], x: 420, y: 230, color: '#dc2626' }
	]);

	function runCommand(cmd?: string) {
		const raw = (cmd || terminalCmd).trim();
		if (!raw) return;

		commandHistory = [...commandHistory, `$ ${raw}`];
		terminalCmd = '';

		const parts = raw.split(/\s+/);
		if (parts[0] !== 'git') {
			commandHistory = [...commandHistory, `zsh: command not found: ${parts[0]}`];
			return;
		}

		const sub = parts[1];
		if (sub === 'checkout' || sub === 'switch') {
			const target = parts[2];
			const b = branches.find(item => item.name === target);
			if (b) {
				activeBranch = b.name;
				headCommit = b.tip;
				commandHistory = [...commandHistory, `Switched to branch '${b.name}'`];
				addToast(`Switched branch: ${b.name}`, 'info');
			} else {
				commandHistory = [...commandHistory, `error: pathspec '${target}' did not match any file(s) known to git`];
			}
		} else if (sub === 'commit') {
			const mIdx = raw.indexOf('-m');
			const msg = mIdx !== -1 ? raw.slice(mIdx + 2).replace(/["']/g, '').trim() : 'Manual commit';
			createCommit(msg || 'WIP commit');
		} else if (sub === 'merge') {
			const target = parts[2];
			if (target === 'feat/oauth-login' && activeBranch === 'main') {
				triggerMergeConflict();
			} else {
				commandHistory = [...commandHistory, `Merge made by the 'ort' strategy with ${target}`];
				createCommit(`Merge branch '${target}' into ${activeBranch}`);
			}
		} else if (sub === 'rebase') {
			const target = parts[2];
			commandHistory = [...commandHistory, `Successfully rebased and updated refs/heads/${activeBranch} on top of ${target}`];
			addToast(`Rebased ${activeBranch} onto ${target} (Linear DAG achieved)`, 'success');
		} else if (sub === 'cherry-pick') {
			const targetHash = parts[2];
			const found = commits.find(c => c.hash === targetHash);
			if (found) {
				createCommit(`[cherry-pick] ${found.message}`);
				commandHistory = [...commandHistory, `[${activeBranch} ${found.hash}] ${found.message}`];
				addToast(`Cherry-picked commit ${found.hash} cleanly`, 'success');
			} else {
				commandHistory = [...commandHistory, `error: commit '${targetHash}' not found`];
			}
		} else {
			commandHistory = [...commandHistory, `Git command executed: ${raw}`];
		}
	}

	function createCommit(msg: string) {
		const nextId = `c${commits.length + 1}`;
		const currentBranchObj = branches.find(b => b.name === activeBranch);
		const lastNode = commits.find(c => c.hash === headCommit);
		const nextX = lastNode ? lastNode.x + 110 : 500;
		const nextY = lastNode ? lastNode.y : 150;

		const newCommit: CommitNode = {
			hash: nextId,
			message: msg,
			branch: activeBranch,
			parents: [headCommit],
			x: nextX,
			y: nextY,
			color: currentBranchObj?.color || '#1e3a5f'
		};

		commits = [...commits, newCommit];
		headCommit = nextId;
		if (currentBranchObj) {
			currentBranchObj.tip = nextId;
		}

		commandHistory = [...commandHistory, `[${activeBranch} ${nextId}] ${msg}`];
		addToast(`Commit ${nextId} created: "${msg}"`, 'success');
	}

	function triggerMergeConflict() {
		inConflict = true;
		conflictResolved = false;
		resolvedCode = `<<<<<<< HEAD (${activeBranch})\n${conflictCurrent}\n=======\n${conflictIncoming}\n>>>>>>> feat/oauth-login`;
		commandHistory = [
			...commandHistory,
			'Auto-merging src/config/auth-strategy.ts',
			'CONFLICT (content): Merge conflict in src/config/auth-strategy.ts',
			'Automatic merge failed; fix conflicts and then commit the result.'
		];
		addToast('🚨 MERGE CONFLICT DETECTED! Resolve markers below.', 'warning');
	}

	function acceptCurrent() {
		resolvedCode = conflictCurrent;
		conflictResolved = true;
	}

	function acceptIncoming() {
		resolvedCode = conflictIncoming;
		conflictResolved = true;
	}

	function acceptHybrid() {
		resolvedCode = `// Production Hybrid Auth Strategy\nexport const AUTH_PROVIDER = 'OAUTH2_PKCE_WITH_ROTATION';\nexport const FALLBACK_AUTH = 'JWT_COOKIE_SECURE';\nexport const SESSION_TTL = 7 * 86400;\nexport const REFRESH_ROTATION_TTL = 3600;`;
		conflictResolved = true;
	}

	function finalizeConflictResolution() {
		if (!conflictResolved) return;
		inConflict = false;
		createCommit(`Merge branch 'feat/oauth-login' into main (resolved conflict in ${conflictFile})`);
		earnedXp += 100;
		commandHistory = [
			...commandHistory,
			`$ git add ${conflictFile}`,
			`$ git commit -m "Merge branch 'feat/oauth-login' into main"`,
			`[main] Resolved 3-way merge conflict cleanly. +100 PoW XP Awarded!`
		];
		addToast('🎉 Conflict resolved & committed! +100 XP gained!', 'success');
	}

	function loadScenario(type: string) {
		if (type === 'rebase') {
			runCommand('git checkout feat/oauth-login');
			runCommand('git rebase main');
		} else if (type === 'cherrypick') {
			runCommand('git checkout main');
			runCommand('git cherry-pick c7');
		} else if (type === 'conflict') {
			runCommand('git checkout main');
			triggerMergeConflict();
		}
	}
</script>

<svelte:head>
	<title>Interactive Git DAG & Merge Conflict Studio | NextWork Tools</title>
</svelte:head>

<div class="git-studio-page">
	<header class="studio-header">
		<div>
			<div class="breadcrumb-strip mono">
				<a href="/tracks">LMS & STUDIOS</a>
				<span class="sep">/</span>
				<span>GIT DAG & CONFLICT RESOLVER</span>
			</div>
			<h1 class="page-title">Interactive Git DAG & Merge Conflict Studio</h1>
			<p class="page-sub">
				Simulator visual Directed Acyclic Graph (DAG) commit git, latihan interaktif git rebase, cherry-pick, dan resolusi konflik 3-way level Staff Engineer.
			</p>
		</div>

		<div class="header-badges">
			<span class="badge mono">HEAD: {headCommit} ({activeBranch})</span>
			<span class="badge xp-badge mono">POW XP: +{earnedXp}</span>
		</div>
	</header>

	<!-- Scenarios Selector Bar -->
	<section class="scenario-bar">
		<span class="scen-label mono">STAFF DRILL SCENARIOS:</span>
		<div class="scen-buttons">
			<button type="button" class="btn-scen mono" onclick={() => loadScenario('conflict')}>
				⚡ 1. Resolve 3-Way Merge Conflict (P0)
			</button>
			<button type="button" class="btn-scen mono" onclick={() => loadScenario('rebase')}>
				🔄 2. Interactive Feature Rebase on Main
			</button>
			<button type="button" class="btn-scen mono" onclick={() => loadScenario('cherrypick')}>
				🍒 3. Cherry-Pick Hotfix to Main
			</button>
		</div>
	</section>

	<!-- Visual SVG DAG Canvas -->
	<section class="dag-canvas-card">
		<div class="dag-head">
			<div class="dag-title mono">VISUAL COMMIT GRAPH (DAG)</div>
			<div class="dag-legend mono">
				{#each branches as b}
					<span class="legend-item">
						<span class="dot" style="background: {b.color}"></span>
						<span>{b.name}</span>
					</span>
				{/each}
			</div>
		</div>

		<div class="svg-viewport">
			<svg width="100%" height="280" viewBox="0 0 780 280">
				<!-- Connecting Edges -->
				{#each commits as node}
					{#each node.parents as pHash}
						{@const pNode = commits.find(c => c.hash === pHash)}
						{#if pNode}
							<line
								x1={pNode.x}
								y1={pNode.y}
								x2={node.x}
								y2={node.y}
								stroke="#cbd5e1"
								stroke-width="2.5"
								stroke-dasharray={node.y !== pNode.y ? "4,4" : "none"}
							/>
						{/if}
					{/each}
				{/each}

				<!-- Commit Nodes -->
				{#each commits as node}
					<g class="commit-group" onclick={() => { headCommit = node.hash; addToast(`Inspecting commit ${node.hash}`, 'info'); }}>
						<!-- Outer Halo if HEAD -->
						{#if headCommit === node.hash}
							<circle cx={node.x} cy={node.y} r="18" fill="none" stroke="#2563eb" stroke-width="2.5" stroke-dasharray="3,3" />
						{/if}

						<circle
							cx={node.x}
							cy={node.y}
							r="12"
							fill={node.color}
							stroke="#ffffff"
							stroke-width="2"
							class="commit-circle"
						/>
						<text
							x={node.x}
							y={node.y + 4}
							text-anchor="middle"
							fill="#ffffff"
							font-size="9"
							font-weight="bold"
							font-family="monospace"
						>
							{node.hash.toUpperCase()}
						</text>

						<text
							x={node.x}
							y={node.y > 150 ? node.y + 24 : node.y - 20}
							text-anchor="middle"
							fill="#475569"
							font-size="9.5"
							font-family="sans-serif"
							font-weight="500"
						>
							{node.message.length > 22 ? node.message.slice(0, 20) + '..' : node.message}
						</text>
					</g>
				{/each}
			</svg>
		</div>
	</section>

	<!-- Split Columns: Conflict Resolver OR Quick Controls + Terminal -->
	<div class="studio-split-grid">
		<!-- Left: Conflict Resolver Drawer OR Git Action Bar -->
		<div class="left-action-column">
			{#if inConflict}
				<section class="conflict-panel">
					<div class="conflict-head">
						<div>
							<span class="conflict-badge mono">⚠️ MERGE CONFLICT DETECTED</span>
							<h3 class="conflict-filename mono">{conflictFile}</h3>
						</div>
						<span class="conflict-note mono">Select strategy below</span>
					</div>

					<div class="conflict-strategies">
						<button type="button" class="btn-strat mono" onclick={acceptCurrent}>
							👈 Accept Current (HEAD / main)
						</button>
						<button type="button" class="btn-strat mono" onclick={acceptIncoming}>
							👉 Accept Incoming (feat/oauth-login)
						</button>
						<button type="button" class="btn-strat mono btn-primary" onclick={acceptHybrid}>
							⭐ Staff Hybrid Architecture
						</button>
					</div>

					<div class="code-editor-area">
						<label class="editor-lbl mono">RESOLVED FILE CONTENT (PREVIEW):</label>
						<textarea
							bind:value={resolvedCode}
							class="conflict-textarea mono"
							rows="7"
						></textarea>
					</div>

					<div class="conflict-footer">
						<button
							type="button"
							class="btn-finalize mono"
							disabled={!conflictResolved}
							onclick={finalizeConflictResolution}
						>
							✓ MARK RESOLVED & COMMIT TO MAIN (+100 XP)
						</button>
					</div>
				</section>
			{:else}
				<section class="controls-panel">
					<h3 class="controls-title mono">⚡ FAST GIT ACTIONS</h3>
					<div class="branch-switch-row">
						<span class="ctrl-lbl mono">ACTIVE BRANCH:</span>
						<div class="branch-pill-group">
							{#each branches as b}
								<button
									type="button"
									class="btn-branch-pill mono"
									class:active={activeBranch === b.name}
									onclick={() => runCommand(`git checkout ${b.name}`)}
								>
									{b.name}
								</button>
							{/each}
						</div>
					</div>

					<div class="commit-form-row">
						<input
							type="text"
							bind:value={commitMsgInput}
							placeholder="Pesan commit baru..."
							class="commit-input mono"
						/>
						<button
							type="button"
							class="btn-commit-now mono"
							onclick={() => { if (commitMsgInput.trim()) { runCommand(`git commit -m "${commitMsgInput.trim()}"`); commitMsgInput = ''; } }}
						>
							git commit
						</button>
					</div>

					<div class="quick-git-btns">
						<button type="button" class="btn-quick-git mono" onclick={() => runCommand('git merge feat/oauth-login')}>
							🔀 git merge feat/oauth-login
						</button>
						<button type="button" class="btn-quick-git mono" onclick={() => runCommand('git rebase main')}>
							📐 git rebase main
						</button>
						<button type="button" class="btn-quick-git mono" onclick={() => runCommand('git cherry-pick c7')}>
							🍒 git cherry-pick c7 (hotfix)
						</button>
					</div>
				</section>
			{/if}
		</div>

		<!-- Right: Interactive Terminal Shell -->
		<aside class="right-terminal-column">
			<section class="terminal-card">
				<div class="term-head">
					<div class="term-dots">
						<span class="tdot red"></span>
						<span class="tdot yellow"></span>
						<span class="tdot green"></span>
					</div>
					<span class="term-title mono">nextwork-git-shell — zsh</span>
				</div>

				<div class="term-body mono">
					{#each commandHistory as line}
						<div class="term-line" class:cmd-line={line.startsWith('$')}>{line}</div>
					{/each}
				</div>

				<div class="term-input-row">
					<span class="term-prompt mono">$</span>
					<input
						type="text"
						bind:value={terminalCmd}
						onkeydown={(e) => { if (e.key === 'Enter') runCommand(); }}
						placeholder="Ketik command (contoh: git status, git merge...)"
						class="term-input mono"
					/>
				</div>
			</section>
		</aside>
	</div>
</div>

<style>
	.git-studio-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 1.5rem;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.studio-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		border-bottom: 1px solid #ded8cc;
		padding-bottom: 1.25rem;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
		gap: 1.5rem;
	}

	.breadcrumb-strip {
		font-size: 0.72rem;
		color: #64748b;
		margin-bottom: 0.3rem;
		display: flex;
		gap: 0.4rem;
	}
	.breadcrumb-strip a {
		color: #1e3a5f;
		font-weight: 700;
		text-decoration: none;
	}

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2rem;
		font-weight: 800;
		margin: 0 0 0.2rem 0;
	}

	.page-sub {
		font-size: 0.9rem;
		color: #64748b;
		margin: 0;
		max-width: 820px;
	}

	.header-badges {
		display: flex;
		gap: 0.5rem;
	}

	.badge {
		font-size: 0.72rem;
		font-weight: 800;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
	}
	.xp-badge {
		background: #dcfce7;
		color: #166534;
		border-color: #86efac;
	}

	/* Scenario Bar */
	.scenario-bar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1.25rem;
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.25rem;
		flex-wrap: wrap;
	}

	.scen-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.scen-buttons {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.btn-scen {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.35rem 0.75rem;
		border-radius: 4px;
		color: #1e3a5f;
		cursor: pointer;
	}
	.btn-scen:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* DAG Canvas */
	.dag-canvas-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		margin-bottom: 1.5rem;
	}

	.dag-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		border-bottom: 1px solid #f1f5f9;
		padding-bottom: 0.6rem;
		margin-bottom: 0.5rem;
	}

	.dag-title {
		font-size: 0.8rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.dag-legend {
		display: flex;
		gap: 1rem;
		font-size: 0.7rem;
		color: #64748b;
	}

	.legend-item {
		display: flex;
		align-items: center;
		gap: 0.3rem;
	}

	.dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
	}

	.svg-viewport {
		overflow-x: auto;
		background: #fdfbf7;
		border: 1px solid #f1f5f9;
		border-radius: 4px;
	}

	.commit-group {
		cursor: pointer;
	}
	.commit-circle:hover {
		transform: scale(1.1);
	}

	/* Split Grid */
	.studio-split-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 1.5rem;
	}

	/* Controls & Conflict */
	.controls-panel, .conflict-panel {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}
	.conflict-panel {
		border-left: 4px solid #dc2626;
	}

	.controls-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.branch-switch-row {
		display: flex;
		align-items: center;
		gap: 0.8rem;
		flex-wrap: wrap;
	}

	.ctrl-lbl {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.branch-pill-group {
		display: flex;
		gap: 0.4rem;
	}

	.btn-branch-pill {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		font-size: 0.72rem;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		cursor: pointer;
		color: #334155;
	}
	.btn-branch-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.commit-form-row {
		display: flex;
		gap: 0.5rem;
	}

	.commit-input {
		flex: 1;
		padding: 0.45rem 0.65rem;
		font-size: 0.78rem;
		border: 1px solid #cbd5e1;
		border-radius: 4px;
	}

	.btn-commit-now {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #1e3a5f;
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.45rem 0.9rem;
		border-radius: 4px;
		cursor: pointer;
	}

	.quick-git-btns {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.btn-quick-git {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		padding: 0.5rem 0.75rem;
		border-radius: 4px;
		font-size: 0.75rem;
		color: #1e3a5f;
		text-align: left;
		cursor: pointer;
		font-weight: 600;
	}
	.btn-quick-git:hover {
		background: #f1f5f9;
	}

	/* Conflict UI */
	.conflict-head {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
	}

	.conflict-badge {
		font-size: 0.65rem;
		font-weight: 800;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}

	.conflict-filename {
		font-size: 0.9rem;
		color: #1e3a5f;
		margin: 0.3rem 0 0 0;
	}

	.conflict-note {
		font-size: 0.7rem;
		color: #64748b;
	}

	.conflict-strategies {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.btn-strat {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		font-size: 0.75rem;
		padding: 0.45rem 0.75rem;
		border-radius: 4px;
		text-align: left;
		cursor: pointer;
		color: #334155;
	}
	.btn-strat.btn-primary {
		background: #dbeafe;
		border-color: #93c5fd;
		color: #1e40af;
		font-weight: 700;
	}
	.btn-strat:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.code-editor-area {
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.editor-lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
	}

	.conflict-textarea {
		width: 100%;
		box-sizing: border-box;
		background: #0f172a;
		color: #f1f5f9;
		border: 1px solid #1e293b;
		border-radius: 4px;
		padding: 0.6rem;
		font-size: 0.78rem;
		line-height: 1.45;
		resize: vertical;
	}

	.btn-finalize {
		width: 100%;
		background: #2d7a4f;
		color: #ffffff;
		border: 1px solid #2d7a4f;
		font-size: 0.78rem;
		font-weight: 800;
		padding: 0.6rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-finalize:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	/* Terminal Shell */
	.terminal-card {
		background: #0f172a;
		border: 1px solid #1e293b;
		border-radius: 6px;
		overflow: hidden;
		display: flex;
		flex-direction: column;
		height: 380px;
	}

	.term-head {
		background: #1e293b;
		padding: 0.5rem 0.8rem;
		display: flex;
		align-items: center;
		gap: 0.6rem;
	}

	.term-dots {
		display: flex;
		gap: 4px;
	}

	.tdot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
	}
	.tdot.red { background: #ef4444; }
	.tdot.yellow { background: #f59e0b; }
	.tdot.green { background: #10b981; }

	.term-title {
		font-size: 0.68rem;
		color: #94a3b8;
	}

	.term-body {
		flex: 1;
		padding: 0.8rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
		font-size: 0.75rem;
		color: #cbd5e1;
	}

	.term-line.cmd-line {
		color: #38bdf8;
		font-weight: 700;
	}

	.term-input-row {
		display: flex;
		align-items: center;
		padding: 0.5rem 0.8rem;
		border-top: 1px solid #1e293b;
		background: #090d16;
	}

	.term-prompt {
		color: #38bdf8;
		font-weight: bold;
		margin-right: 0.5rem;
		font-size: 0.8rem;
	}

	.term-input {
		flex: 1;
		background: transparent;
		border: none;
		outline: none;
		color: #f1f5f9;
		font-size: 0.78rem;
	}

	@media (max-width: 1024px) {
		.studio-split-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
