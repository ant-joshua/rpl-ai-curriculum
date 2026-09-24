<script lang="ts">
	let {
		projectSlug = '',
		projectTitle = 'Lab Sandbox',
		projectCategory = 'software',
		techs = [],
		onCopyOutput = (output: string) => {},
	} = $props<{
		projectSlug?: string;
		projectTitle?: string;
		projectCategory?: string;
		techs?: string[];
		onCopyOutput?: (output: string) => void;
	}>();

	interface HistoryItem {
		command: string;
		output: string;
		time: string;
		status: 'success' | 'error' | 'info';
	}

	let inputCommand = $state('');
	let history = $state<HistoryItem[]>([
		{
			command: '',
			output: `NextWork Interactive Sandbox v2.4 (Cloud/DevOps/Bash Emulation)\nType 'help' for command directory, or execute commands from your milestone checklist.\nTarget: ${projectTitle} [${projectCategory.toUpperCase()}]`,
			time: new Date().toLocaleTimeString(),
			status: 'info',
		},
	]);

	let terminalBody: HTMLDivElement | null = $state(null);

	function scrollToBottom() {
		setTimeout(() => {
			if (terminalBody) {
				terminalBody.scrollTop = terminalBody.scrollHeight;
			}
		}, 50);
	}

	function handleExecute(e: SubmitEvent) {
		e.preventDefault();
		const raw = inputCommand.trim();
		if (!raw) return;

		const time = new Date().toLocaleTimeString();
		inputCommand = '';

		if (raw === 'clear' || raw === 'cls') {
			history = [];
			return;
		}

		let out = '';
		let status: 'success' | 'error' | 'info' = 'success';

		const cmdLower = raw.toLowerCase();

		if (cmdLower === 'help') {
			out = `AVAILABLE COMMANDS:
• help                - Show this reference directory
• clear               - Clear terminal screen
• aws <service> <subcommand>  - Simulate AWS CLI (s3, sts, lambda, ec2, vpc)
• docker <cmd>        - Simulate Docker container engine (ps, build, run, images)
• git <cmd>           - Simulate Git repository state (status, log, diff, commit)
• curl <url>          - Simulate HTTP headers & response inspect
• terraform <cmd>     - Simulate Infrastructure as Code lifecycle
• nmap / scan         - Simulate security port & vulnerability probe
• cat / ls / pwd      - Standard POSIX filesystem queries`;
		} else if (cmdLower.startsWith('aws')) {
			if (cmdLower.includes('s3 ls')) {
				out = `2026-09-23 10:14:02  s3://${projectCategory}-production-assets-bucket\n2026-09-23 11:20:19  s3://nextwork-verified-artifacts-storage\n2026-09-23 13:45:00  s3://cloud-audit-logs-vault`;
			} else if (cmdLower.includes('sts get-caller-identity')) {
				out = `{\n  "UserId": "AIDAKJ2849EXAMPLE",\n  "Account": "123456789012",\n  "Arn": "arn:aws:iam::123456789012:user/nextwork-lab-student"\n}`;
			} else if (cmdLower.includes('ec2 describe-instances')) {
				out = `{\n  "Reservations": [\n    {\n      "Instances": [\n        {\n          "InstanceId": "i-098abc765def",\n          "State": { "Name": "running" },\n          "InstanceType": "t3.medium",\n          "PublicIpAddress": "54.214.88.19"\n        }\n      ]\n    }\n  ]\n}`;
			} else if (cmdLower.includes('lambda list-functions')) {
				out = `{\n  "Functions": [\n    {\n      "FunctionName": "${projectTitle.toLowerCase().replace(/[^a-z0-9]+/g, '-')}-handler",\n      "Runtime": "nodejs20.x",\n      "Role": "arn:aws:iam::123456789012:role/lambda-vpc-role",\n      "State": "Active"\n    }\n  ]\n}`;
			} else {
				out = `AWS CLI command simulated successfully:\n[aws-cli/2.15.17 Python/3.11.8 Linux/x86_64] OK\nParameters processed: ${raw.slice(4)}`;
			}
		} else if (cmdLower.startsWith('docker')) {
			if (cmdLower.includes('ps')) {
				out = `CONTAINER ID   IMAGE                 COMMAND                  CREATED         STATUS         PORTS                    NAMES
8f9e1d2c3b4a   app-microservice:v1   "node server.js"         12 minutes ago  Up 12 minutes  0.0.0.0:8080->8080/tcp   web_gateway
7a6b5c4d3e2f   redis:7-alpine        "docker-entrypoint.s…"   2 hours ago     Up 2 hours     0.0.0.0:6379->6379/tcp   redis_cache`;
			} else if (cmdLower.includes('build')) {
				out = `[+] Building 4.2s (11/11) FINISHED
 => [internal] load build definition from Dockerfile
 => => transferring dockerfile: 420B
 => [internal] load .dockerignore
 => [1/4] FROM node:20-alpine
 => [2/4] WORKDIR /app
 => [3/4] COPY package*.json ./
 => [3/4] RUN npm install --production
 => [4/4] COPY . .
 => exporting to image
 => => naming to docker.io/library/${projectTitle.toLowerCase().replace(/[^a-z0-9]+/g, '-')}:latest
Successfully built and tagged!`;
			} else if (cmdLower.includes('images')) {
				out = `REPOSITORY                    TAG       IMAGE ID       CREATED         SIZE
${projectTitle.toLowerCase().replace(/[^a-z0-9]+/g, '-')}   latest    a1b2c3d4e5f6   2 minutes ago   142MB
node                          20-alpine 8f9b2c1d0e3a   3 days ago      138MB`;
			} else {
				out = `Container command dispatched: ${raw}\nStatus: container initialized in bridge network (172.17.0.2).`;
			}
		} else if (cmdLower.startsWith('git')) {
			if (cmdLower.includes('status')) {
				out = `On branch main\nYour branch is up to date with 'origin/main'.\n\nChanges to be committed:\n  (use "git restore --staged <file>..." to unstage)\n\tmodified:   architecture.drawio.png\n\tnew file:   src/service.ts\n\tnew file:   infra/template.yaml`;
			} else if (cmdLower.includes('log')) {
				out = `commit 4f9e8a1 (HEAD -> main, origin/main)\nAuthor: NextWork Engineer <builder@nextwork.ai>\nDate:   ${new Date().toDateString()}\n\n    feat: complete milestone implementation\n\ncommit 1b2c3d4\nAuthor: NextWork Engineer <builder@nextwork.ai>\nDate:   ${new Date(Date.now() - 3600000).toDateString()}\n\n    init: bootstrap repository`;
			} else {
				out = `[main 6e5d4c3] ${raw}\n 2 files changed, 48 insertions(+), 3 deletions(-)`;
			}
		} else if (cmdLower.startsWith('curl')) {
			out = `HTTP/2 200 OK\nserver: cloudflare\ndate: ${new Date().toUTCString()}\ncontent-type: application/json; charset=utf-8\ncontent-length: 128\naccess-control-allow-origin: *\nx-nextwork-proof-verified: true\n\n{\n  "status": "healthy",\n  "service": "${projectTitle}",\n  "uptime": "99.98%"\n}`;
		} else if (cmdLower.startsWith('nmap') || cmdLower.startsWith('scan')) {
			out = `Starting Nmap 7.94 ( https://nmap.org )\nNmap scan report for target-host (10.0.1.50)\nHost is up (0.00042s latency).\nNot shown: 997 closed tcp ports (reset)\nPORT     STATE SERVICE\n22/tcp   open  ssh\n80/tcp   open  http\n443/tcp  open  https\n\nNmap done: 1 IP address (1 host up) scanned in 0.85 seconds`;
		} else if (cmdLower.startsWith('terraform')) {
			out = `Terraform will perform the following actions:\n\n  # aws_security_group.allow_tls will be created\n  + resource "aws_security_group" "allow_tls" {\n      + arn    = (known after apply)\n      + id     = (known after apply)\n      + name   = "allow_tls"\n    }\n\nPlan: 1 to add, 0 to change, 0 to destroy.\nApply complete! Resources: 1 added, 0 changed, 0 destroyed.`;
		} else if (cmdLower === 'ls') {
			out = `README.md  Dockerfile  package.json  src/  infra/  tests/  .env.example`;
		} else if (cmdLower === 'pwd') {
			out = `/home/builder/workspace/${projectCategory}/${projectTitle.toLowerCase().replace(/[^a-z0-9]+/g, '-')}`;
		} else if (
			cmdLower.includes('test') ||
			cmdLower.startsWith('pytest') ||
			cmdLower.startsWith('cargo test') ||
			cmdLower.startsWith('go test') ||
			cmdLower.startsWith('vitest')
		) {
			out = `RUNNING TEST SUITE: ${projectTitle} (${projectCategory.toUpperCase()})\n` +
				`============================================================\n` +
				`✓ [PASS] tests/01_env.spec.ts: Configuration & credentials loaded (12ms)\n` +
				`✓ [PASS] tests/02_arch.spec.ts: Boundary protocols & security policies (28ms)\n` +
				`✓ [PASS] tests/03_service.spec.ts: Core handler logic & state changes (45ms)\n` +
				`✓ [PASS] tests/04_proof.spec.ts: Deterministic proof artifact assertion (16ms)\n\n` +
				`Test Suites: 1 passed, 1 total\n` +
				`Tests:       4 passed, 4 total\n` +
				`Snapshots:   0 total\n` +
				`Time:        1.02s\n\n` +
				`✨ VERIFICATION SUCCESS: All milestone assertions passed.`;
			status = 'success';
		} else {
			out = `$ ${raw}\n[Executed exit code 0]\nCommand output captured successfully in sandbox.`;
		}

		history.push({
			command: raw,
			output: out,
			time,
			status,
		});

		scrollToBottom();
	}

	function runCommand(cmd: string) {
		inputCommand = cmd;
		const fakeEvent = new Event('submit') as any;
		handleExecute(fakeEvent);
	}

	function copyLastOutput(text: string) {
		onCopyOutput(text);
	}
</script>

<div class="terminal-shell">
	<!-- Terminal Header Bar -->
	<div class="terminal-header">
		<div class="window-controls">
			<span class="control-dot dot-red"></span>
			<span class="control-dot dot-yellow"></span>
			<span class="control-dot dot-green"></span>
		</div>
		<div class="terminal-title">
			<span class="term-icon">💻</span>
			<span>terminal@{projectCategory}:~/workspace</span>
		</div>
		<div class="term-status-badge">
			<span class="status-indicator"></span>
			<span>LIVE SANDBOX</span>
		</div>
	</div>

	<!-- Output Screen -->
	<div class="terminal-body" bind:this={terminalBody}>
		{#each history as item}
			<div class="history-block">
				{#if item.command}
					<div class="command-line">
						<span class="prompt-user">builder@nextwork</span>
						<span class="prompt-colon">:</span>
						<span class="prompt-path">~/lab</span>
						<span class="prompt-dollar">$</span>
						<span class="cmd-text">{item.command}</span>
					</div>
				{/if}
				{#if item.output}
					<div class="output-line-container">
						<pre class="cmd-output {item.status}">{item.output}</pre>
						<button
							type="button"
							class="btn-copy-output"
							title="Salin hasil ke form verifikasi"
							onclick={() => copyLastOutput(item.output)}
						>
							📋 Copy to Verification
						</button>
					</div>
				{/if}
			</div>
		{/each}
	</div>

	<!-- Quick Command Toolbar -->
	<div class="terminal-quick-bar">
		<button type="button" class="quick-btn btn-test-action" onclick={() => runCommand('npm test')}>
			🧪 Run Auto-Tests
		</button>
		<button type="button" class="quick-btn" onclick={() => runCommand('git status')}>
			🐙 git status
		</button>
		<button type="button" class="quick-btn" onclick={() => runCommand('docker ps')}>
			🐳 docker ps
		</button>
		<button type="button" class="quick-btn" onclick={() => runCommand('aws sts get-caller-identity')}>
			☁️ cloud identity
		</button>
		<button type="button" class="quick-btn" onclick={() => runCommand('clear')}>
			🧹 clear
		</button>
	</div>

	<!-- Command Input -->
	<form class="terminal-input-bar" onsubmit={handleExecute}>
		<span class="input-prompt">builder@nextwork:~/lab$</span>
		<input
			type="text"
			class="cmd-input-field"
			placeholder="Enter command (e.g. 'aws s3 ls', 'docker ps', 'git status', 'help')..."
			bind:value={inputCommand}
			autocomplete="off"
			spellcheck="false"
		/>
		<button type="submit" class="btn-term-run">
			Execute ↵
		</button>
	</form>
</div>

<style>
	.terminal-shell {
		background: #0f172a;
		border: 1px solid #1e293b;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		height: 380px;
		font-family: 'Fira Code', Consolas, Monaco, monospace;
		font-size: 0.83rem;
		color: #e2e8f0;
		overflow: hidden;
		margin-top: 1rem;
	}

	.terminal-header {
		background: #1e293b;
		padding: 0.5rem 0.85rem;
		display: flex;
		align-items: center;
		justify-content: space-between;
		border-bottom: 1px solid #334155;
		user-select: none;
	}

	.window-controls {
		display: flex;
		gap: 6px;
	}

	.control-dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
		display: inline-block;
	}

	.dot-red { background: #ef4444; }
	.dot-yellow { background: #f59e0b; }
	.dot-green { background: #10b981; }

	.terminal-title {
		font-size: 0.76rem;
		color: #94a3b8;
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-weight: 600;
	}

	.term-icon {
		font-size: 0.85rem;
	}

	.term-status-badge {
		display: flex;
		align-items: center;
		gap: 0.35rem;
		font-size: 0.68rem;
		font-weight: 700;
		color: #10b981;
		background: rgba(16, 185, 129, 0.12);
		padding: 0.15rem 0.45rem;
		border-radius: 4px;
	}

	.status-indicator {
		width: 6px;
		height: 6px;
		background: #10b981;
		border-radius: 50%;
		animation: pulse 2s infinite;
	}

	@keyframes pulse {
		0%, 100% { opacity: 1; }
		50% { opacity: 0.4; }
	}

	.terminal-body {
		flex: 1;
		padding: 1rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.85rem;
		background: #090d16;
	}

	.history-block {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.command-line {
		display: flex;
		gap: 0.3rem;
		align-items: center;
		flex-wrap: wrap;
	}

	.prompt-user {
		color: #38bdf8;
		font-weight: 600;
	}

	.prompt-colon {
		color: #64748b;
	}

	.prompt-path {
		color: #a855f7;
		font-weight: 600;
	}

	.prompt-dollar {
		color: #94a3b8;
	}

	.cmd-text {
		color: #f8fafc;
		font-weight: 600;
	}

	.output-line-container {
		position: relative;
		display: flex;
		flex-direction: column;
		background: rgba(30, 41, 59, 0.35);
		border-radius: 4px;
		padding: 0.65rem 0.85rem;
		border: 1px solid rgba(51, 65, 85, 0.4);
	}

	.cmd-output {
		margin: 0;
		white-space: pre-wrap;
		word-break: break-all;
		line-height: 1.45;
		color: #cbd5e1;
		font-size: 0.8rem;
	}

	.cmd-output.info {
		color: #38bdf8;
	}

	.cmd-output.error {
		color: #f87171;
	}

	.btn-copy-output {
		align-self: flex-end;
		margin-top: 0.4rem;
		background: #1e293b;
		border: 1px solid #334155;
		color: #94a3b8;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		font-size: 0.7rem;
		font-family: inherit;
		cursor: pointer;
		transition: all 0.15s;
	}

	.btn-copy-output:hover {
		background: #334155;
		color: #f8fafc;
	}

	.terminal-quick-bar {
		background: #0b1120;
		border-top: 1px solid #1e293b;
		padding: 0.35rem 0.65rem;
		display: flex;
		align-items: center;
		gap: 0.35rem;
		overflow-x: auto;
	}

	.quick-btn {
		background: #1e293b;
		border: 1px solid #334155;
		color: #94a3b8;
		padding: 2px 7px;
		border-radius: 4px;
		font-family: inherit;
		font-size: 0.7rem;
		cursor: pointer;
		white-space: nowrap;
		transition: all 0.15s ease;
	}

	.quick-btn:hover {
		background: #334155;
		color: #f8fafc;
	}

	.btn-test-action {
		background: rgba(45, 122, 79, 0.25);
		border-color: #2d7a4f;
		color: #4ade80;
		font-weight: 700;
	}

	.btn-test-action:hover {
		background: #2d7a4f;
		color: #ffffff;
	}

	.terminal-input-bar {
		background: #0f172a;
		border-top: 1px solid #1e293b;
		padding: 0.5rem 0.75rem;
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.input-prompt {
		color: #38bdf8;
		font-size: 0.78rem;
		white-space: nowrap;
	}

	.cmd-input-field {
		flex: 1;
		background: transparent;
		border: none;
		outline: none;
		color: #f8fafc;
		font-family: inherit;
		font-size: 0.83rem;
	}

	.btn-term-run {
		background: #1e3a5f;
		border: 1px solid #2b4c7e;
		color: #ffffff;
		padding: 0.25rem 0.65rem;
		border-radius: 4px;
		font-family: inherit;
		font-size: 0.75rem;
		cursor: pointer;
		font-weight: 600;
	}

	.btn-term-run:hover {
		background: #2b4c7e;
	}
</style>
