<script lang="ts">
	import { toast } from '$lib/components/ui';

	interface Props {
		projectSlug?: string;
		projectTitle?: string;
		techs?: string[];
		onCopyOutput?: (output: string) => void;
	}

	let {
		projectSlug = 'cloud-lab',
		projectTitle = 'Hands-On Project',
		techs = [],
		onCopyOutput,
	}: Props = $props();

	interface HistoryItem {
		command: string;
		output: string;
		timestamp: string;
		isError?: boolean;
	}

	let inputVal = $state('');
	let commandHistory = $state<string[]>([]);
	let historyIdx = $state(-1);
	let logs = $state<HistoryItem[]>([
		{
			command: '',
			output: `NextWork Cloud & Systems Terminal Sandbox v2.4 (x86_64-linux-gnu)\nActive Target: ${projectTitle} (${projectSlug})\nType 'help' for supported AWS CLI, Docker, K8s, and Linux commands.`,
			timestamp: new Date().toLocaleTimeString('id-ID'),
		},
	]);

	let terminalScrollElem: HTMLElement | null = null;

	function scrollBottom() {
		setTimeout(() => {
			if (terminalScrollElem) {
				terminalScrollElem.scrollTop = terminalScrollElem.scrollHeight;
			}
		}, 30);
	}

	function runCommand(cmdToRun?: string) {
		const raw = (cmdToRun !== undefined ? cmdToRun : inputVal).trim();
		if (!raw) return;

		commandHistory.push(raw);
		historyIdx = -1;
		inputVal = '';

		const time = new Date().toLocaleTimeString('id-ID');
		const tokens = raw.split(/\s+/);
		const base = tokens[0].toLowerCase();
		const sub1 = tokens[1]?.toLowerCase();
		const sub2 = tokens[2]?.toLowerCase();

		let out = '';
		let isErr = false;

		if (base === 'clear') {
			logs = [];
			return;
		}

		if (base === 'help') {
			out = `Supported Sandbox Commands:
  Linux / General:
    ls, ls -la, pwd, whoami, date, echo <msg>, cat <file>, clear
  AWS CLI:
    aws sts get-caller-identity
    aws s3 ls
    aws s3 mb s3://<bucket-name>
    aws lambda list-functions
    aws iam list-roles
    aws configure
  Docker:
    docker ps, docker images, docker build -t <tag> ., docker run <tag>
  Kubernetes:
    kubectl get pods, kubectl get nodes, kubectl get services, kubectl apply -f <file>
  DevOps / Git:
    git status, git commit -m "<msg>", git push, curl -I <url>, terraform plan`;
		} else if (base === 'pwd') {
			out = `/home/builder/projects/${projectSlug}`;
		} else if (base === 'whoami') {
			out = 'builder';
		} else if (base === 'date') {
			out = new Date().toUTCString();
		} else if (base === 'echo') {
			out = tokens.slice(1).join(' ');
		} else if (base === 'ls') {
			if (tokens.includes('-la') || tokens.includes('-l')) {
				out = `total 32
drwxr-xr-x 5 builder builder 4096 Sep 24 01:10 .
drwxr-xr-x 3 builder builder 4096 Sep 24 00:00 ..
-rw-r--r-- 1 builder builder  220 Sep 24 01:02 Dockerfile
-rw-r--r-- 1 builder builder 1420 Sep 24 01:05 architecture.yaml
-rw-r--r-- 1 builder builder  640 Sep 24 01:04 deployment.yaml
-rw-r--r-- 1 builder builder  980 Sep 24 01:08 index.ts
-rw-r--r-- 1 builder builder  512 Sep 24 01:09 README.md`;
			} else {
				out = 'Dockerfile  architecture.yaml  deployment.yaml  index.ts  README.md';
			}
		} else if (base === 'cat') {
			const filename = tokens[1] || '';
			if (filename === 'Dockerfile') {
				out = `FROM node:20-alpine\nWORKDIR /app\nCOPY package*.json ./\nRUN npm install --production\nCOPY . .\nEXPOSE 8080\nCMD ["npm", "start"]`;
			} else if (filename === 'architecture.yaml') {
				out = `apiVersion: nextwork.ai/v1\nkind: ArchitectureSpec\nmetadata:\n  name: ${projectSlug}\nspec:\n  tier: high-availability\n  monitoring: prometheus-grafana`;
			} else if (filename === 'deployment.yaml') {
				out = `apiVersion: apps/v1\nkind: Deployment\nmetadata:\n  name: ${projectSlug}-app\nspec:\n  replicas: 3\n  template:\n    spec:\n      containers:\n      - name: web\n        image: nextwork-registry.local/${projectSlug}:v1`;
			} else {
				out = `cat: ${filename}: No such file or directory. Try: cat Dockerfile or cat deployment.yaml`;
				isErr = true;
			}
		} else if (base === 'aws') {
			if (sub1 === 'sts' && sub2 === 'get-caller-identity') {
				out = JSON.stringify(
					{
						UserId: 'AIDASAMPLE7890NEXTWORK',
						Account: '123456789012',
						Arn: 'arn:aws:iam::123456789012:user/builder-nextwork',
					},
					null,
					2
				);
			} else if (sub1 === 's3' && sub2 === 'ls') {
				out = `2026-09-24 00:15:22 nextwork-${projectSlug}-artifacts\n2026-09-24 00:18:40 nextwork-production-logs-bucket\n2026-09-24 00:22:11 nextwork-static-assets-cdn`;
			} else if (sub1 === 's3' && sub2 === 'mb') {
				const bName = tokens[3] || 's3://new-bucket';
				out = `make_bucket: ${bName} (us-east-1) [OK]`;
			} else if (sub1 === 'lambda' && sub2 === 'list-functions') {
				out = JSON.stringify(
					{
						Functions: [
							{
								FunctionName: `${projectSlug}-event-handler`,
								Runtime: 'nodejs20.x',
								Role: 'arn:aws:iam::123456789012:role/lambda-vpc-execution-role',
								Handler: 'index.handler',
								CodeSize: 1048576,
								Timeout: 30,
								MemorySize: 256,
								LastModified: new Date().toISOString(),
							},
						],
					},
					null,
					2
				);
			} else if (sub1 === 'iam' && sub2 === 'list-roles') {
				out = JSON.stringify(
					{
						Roles: [
							{
								RoleName: 'NextWorkCloudRole',
								Arn: 'arn:aws:iam::123456789012:role/NextWorkCloudRole',
								CreateDate: '2026-09-24T00:00:00Z',
							},
						],
					},
					null,
					2
				);
			} else if (sub1 === 'configure') {
				out = `AWS Access Key ID [****************ABCD]:\nAWS Secret Access Key [****************WXYZ]:\nDefault region name [us-east-1]:\nDefault output format [json]:\nSuccessfully configured credentials for builder-profile.`;
			} else {
				out = `aws: subcommand '${tokens.slice(1).join(' ')}' completed.\nStatus: 200 OK. AWS CLI sandbox active.`;
			}
		} else if (base === 'docker') {
			if (sub1 === 'ps') {
				out = `CONTAINER ID   IMAGE                 COMMAND                  CREATED         STATUS         PORTS                    NAMES\na1b2c3d4e5f6   ${projectSlug}:v1      "docker-entrypoint.s…"   2 minutes ago   Up 2 minutes   0.0.0.0:8080->80/tcp     ${projectSlug}-svc`;
			} else if (sub1 === 'images') {
				out = `REPOSITORY           TAG       IMAGE ID       CREATED         SIZE\n${projectSlug}        v1        9f8e7d6c5b4a   5 minutes ago   142MB\nnode                 20-alpine e3b0c44298fc   2 weeks ago     178MB`;
			} else if (sub1 === 'build') {
				out = `[+] Building 3.8s (8/8) FINISHED\n => [internal] load build definition from Dockerfile\n => => transferring dockerfile: 240B\n => [internal] load .dockerignore\n => [1/4] FROM docker.io/library/node:20-alpine\n => [2/4] WORKDIR /app\n => [3/4] COPY package*.json ./\n => [4/4] COPY . .\n => exporting to image\n => => naming to docker.io/library/${tokens[3] || 'app:v1'}\nSuccessfully tagged ${tokens[3] || 'app:v1'}`;
			} else if (sub1 === 'run') {
				out = `b7a8c9d0e1f2 (Container started in background on port 8080)`;
			} else {
				out = `docker ${tokens.slice(1).join(' ')}: executed successfully.`;
			}
		} else if (base === 'kubectl') {
			if (sub1 === 'get' && sub2 === 'pods') {
				out = `NAME                               READY   STATUS    RESTARTS   AGE\n${projectSlug}-deploy-7f89d4-1a2b3   1/1     Running   0          4m12s\n${projectSlug}-deploy-7f89d4-4c5d6   1/1     Running   0          4m12s\n${projectSlug}-deploy-7f89d4-7e8f9   1/1     Running   0          4m12s`;
			} else if (sub1 === 'get' && sub2 === 'nodes') {
				out = `NAME                          STATUS   ROLES           AGE   VERSION\nip-10-0-1-12.ec2.internal     Ready    control-plane   12d   v1.29.2\nip-10-0-2-34.ec2.internal     Ready    worker          12d   v1.29.2\nip-10-0-2-56.ec2.internal     Ready    worker          12d   v1.29.2`;
			} else if (sub1 === 'get' && sub2 === 'services') {
				out = `NAME         TYPE           CLUSTER-IP      EXTERNAL-IP     PORT(S)        AGE\nkubernetes   ClusterIP      10.96.0.1       <none>          443/TCP        12d\n${projectSlug}-svc LoadBalancer  10.100.200.50   198.51.100.24   80:31234/TCP   4m`;
			} else if (sub1 === 'apply') {
				out = `deployment.apps/${projectSlug}-deploy configured\nservice/${projectSlug}-svc configured`;
			} else {
				out = `kubectl ${tokens.slice(1).join(' ')}: resources verified.`;
			}
		} else if (base === 'git') {
			if (sub1 === 'status') {
				out = `On branch main\nYour branch is up to date with 'origin/main'.\n\nChanges to be committed:\n  (use "git restore --staged <file>..." to unstage)\n\tmodified:   architecture.yaml\n\tmodified:   deployment.yaml\n\nno changes added to commit (use "git add" to track)`;
			} else if (sub1 === 'commit') {
				out = `[main 4f9e12a] ${tokens.slice(2).join(' ') || 'feat: update infrastructure spec'}\n 2 files changed, 48 insertions(+), 6 deletions(-)`;
			} else if (sub1 === 'push') {
				out = `Enumerating objects: 7, done.\nCounting objects: 100% (7/7), done.\nWriting objects: 100% (4/4), 1.2 KiB | 1.2 MiB/s, done.\nTo https://github.com/builder/${projectSlug}.git\n   2c3d4e5..4f9e12a  main -> main`;
			} else {
				out = `git: command executed successfully.`;
			}
		} else if (base === 'curl') {
			if (tokens.includes('-I') || tokens.includes('-i')) {
				out = `HTTP/2 200 OK\ndate: ${new Date().toUTCString()}\ncontent-type: application/json; charset=utf-8\nserver: cloudflare\nx-nextwork-verification: verified-pass\ncache-control: public, max-age=3600`;
			} else {
				out = `{"status":"healthy","service":"${projectSlug}","uptime":99.98,"timestamp":"${new Date().toISOString()}"}`;
			}
		} else if (base === 'terraform') {
			out = `Terraform will perform the following actions:\n  # aws_s3_bucket.artifacts will be created\n  + resource "aws_s3_bucket" "artifacts" {\n      + bucket = "nextwork-${projectSlug}-bucket"\n      + region = "us-east-1"\n    }\nPlan: 1 to add, 0 to change, 0 to destroy.`;
		} else {
			out = `bash: command not found: ${base}. Type 'help' to see supported commands.`;
			isErr = true;
		}

		logs.push({
			command: raw,
			output: out,
			timestamp: time,
			isError: isErr,
		});

		scrollBottom();
	}

	function handleKeydown(e: KeyboardEvent) {
		if (e.key === 'Enter') {
			runCommand();
		} else if (e.key === 'ArrowUp') {
			e.preventDefault();
			if (commandHistory.length === 0) return;
			if (historyIdx === -1) {
				historyIdx = commandHistory.length - 1;
			} else if (historyIdx > 0) {
				historyIdx--;
			}
			inputVal = commandHistory[historyIdx] || '';
		} else if (e.key === 'ArrowDown') {
			e.preventDefault();
			if (historyIdx === -1) return;
			if (historyIdx < commandHistory.length - 1) {
				historyIdx++;
				inputVal = commandHistory[historyIdx] || '';
			} else {
				historyIdx = -1;
				inputVal = '';
			}
		}
	}

	function copyOutput(text: string) {
		navigator.clipboard.writeText(text);
		toast.success('Output terminal disalin!');
		if (onCopyOutput) onCopyOutput(text);
	}
</script>

<div class="terminal-card">
	<!-- Terminal Header Bar -->
	<div class="term-header">
		<div class="traffic-lights">
			<span class="light red"></span>
			<span class="light yellow"></span>
			<span class="light green"></span>
		</div>
		<div class="term-title">
			<span class="host-pill">builder@nextwork-sandbox:~/projects/{projectSlug}</span>
		</div>
		<div class="term-actions">
			<button class="btn-term-mini" onclick={() => runCommand('clear')}>Clear</button>
			<button class="btn-term-mini" onclick={() => runCommand('help')}>Help</button>
		</div>
	</div>

	<!-- Quick Launch Commands Toolbar -->
	<div class="quick-commands-bar">
		<span class="quick-label">⚡ Shortcuts:</span>
		<button class="btn-quick-cmd" onclick={() => runCommand('aws sts get-caller-identity')}>aws sts</button>
		<button class="btn-quick-cmd" onclick={() => runCommand('aws s3 ls')}>aws s3 ls</button>
		<button class="btn-quick-cmd" onclick={() => runCommand('docker ps')}>docker ps</button>
		<button class="btn-quick-cmd" onclick={() => runCommand('kubectl get pods')}>kubectl get pods</button>
		<button class="btn-quick-cmd" onclick={() => runCommand('curl -I localhost:8080')}>curl -I</button>
		<button class="btn-quick-cmd" onclick={() => runCommand('git status')}>git status</button>
	</div>

	<!-- Output Screen -->
	<div class="term-screen" bind:this={terminalScrollElem}>
		{#each logs as item}
			{#if item.command}
				<div class="cmd-line">
					<span class="prompt-symbol">builder@nextwork:~$</span>
					<span class="cmd-text">{item.command}</span>
				</div>
			{/if}
			{#if item.output}
				<div class="output-line" class:err-line={item.isError}>
					<pre>{item.output}</pre>
					{#if !item.isError && item.command}
						<button
							type="button"
							class="btn-copy-output"
							onclick={() => copyOutput(item.output)}
							title="Salin output ini untuk bukti verifikasi"
						>
							📋 Salin ke Bukti
						</button>
					{/if}
				</div>
			{/if}
		{/each}

		<!-- Active Prompt Line -->
		<div class="active-line">
			<span class="prompt-symbol">builder@nextwork:~$</span>
			<input
				type="text"
				bind:value={inputVal}
				onkeydown={handleKeydown}
				placeholder="Ketik perintah (contoh: aws s3 ls, docker ps, help)..."
				class="term-input"
				spellcheck="false"
				autocomplete="off"
			/>
		</div>
	</div>
</div>

<style>
	.terminal-card {
		background: #0f172a;
		border: 1px solid #1e293b;
		border-radius: 10px;
		overflow: hidden;
		display: flex;
		flex-direction: column;
		box-shadow: 0 8px 24px rgba(0, 0, 0, 0.25);
		font-family: 'JetBrains Mono', 'Fira Code', Menlo, Monaco, Consolas, monospace;
		margin-top: 1.5rem;
	}

	.term-header {
		display: flex;
		align-items: center;
		justify-content: space-between;
		padding: 8px 14px;
		background: #1e293b;
		border-bottom: 1px solid #334155;
	}

	.traffic-lights {
		display: flex;
		gap: 6px;
	}

	.light {
		width: 10px;
		height: 10px;
		border-radius: 50%;
		display: inline-block;
	}

	.light.red {
		background: #ef4444;
	}
	.light.yellow {
		background: #f59e0b;
	}
	.light.green {
		background: #10b981;
	}

	.term-title {
		font-size: 11px;
		color: #94a3b8;
		font-weight: 500;
	}

	.host-pill {
		background: #0f172a;
		padding: 2px 8px;
		border-radius: 4px;
		border: 1px solid #334155;
	}

	.term-actions {
		display: flex;
		gap: 6px;
	}

	.btn-term-mini {
		background: #0f172a;
		border: 1px solid #334155;
		color: #94a3b8;
		font-size: 10px;
		padding: 2px 6px;
		border-radius: 4px;
		cursor: pointer;
	}

	.btn-term-mini:hover {
		background: #334155;
		color: #f8fafc;
	}

	.quick-commands-bar {
		display: flex;
		align-items: center;
		gap: 6px;
		padding: 6px 12px;
		background: #151e2e;
		border-bottom: 1px solid #1e293b;
		overflow-x: auto;
		white-space: nowrap;
	}

	.quick-label {
		font-size: 10px;
		color: #64748b;
		text-transform: uppercase;
		letter-spacing: 0.5px;
	}

	.btn-quick-cmd {
		background: #1e293b;
		border: 1px solid #334155;
		color: #38bdf8;
		font-size: 10px;
		padding: 2px 7px;
		border-radius: 4px;
		cursor: pointer;
		font-family: inherit;
		transition: all 0.15s ease;
	}

	.btn-quick-cmd:hover {
		background: #38bdf8;
		color: #0f172a;
		border-color: #38bdf8;
	}

	.term-screen {
		padding: 14px;
		min-height: 220px;
		max-height: 380px;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 6px;
		font-size: 12px;
		line-height: 1.5;
	}

	.cmd-line {
		display: flex;
		align-items: center;
		gap: 8px;
	}

	.prompt-symbol {
		color: #10b981;
		font-weight: 600;
		flex-shrink: 0;
	}

	.cmd-text {
		color: #f8fafc;
	}

	.output-line {
		position: relative;
		margin: 2px 0 6px;
		background: rgba(15, 23, 42, 0.6);
		padding: 6px 10px;
		border-radius: 6px;
		border-left: 2px solid #38bdf8;
	}

	.output-line pre {
		margin: 0;
		color: #cbd5e1;
		white-space: pre-wrap;
		word-break: break-all;
		font-family: inherit;
	}

	.output-line.err-line {
		border-left-color: #ef4444;
	}

	.output-line.err-line pre {
		color: #fca5a5;
	}

	.btn-copy-output {
		position: absolute;
		top: 6px;
		right: 8px;
		background: #1e293b;
		border: 1px solid #334155;
		color: #94a3b8;
		font-size: 10px;
		padding: 2px 6px;
		border-radius: 4px;
		cursor: pointer;
		opacity: 0.7;
		transition: opacity 0.15s ease;
	}

	.output-line:hover .btn-copy-output {
		opacity: 1;
	}

	.btn-copy-output:hover {
		background: #38bdf8;
		color: #0f172a;
		border-color: #38bdf8;
	}

	.active-line {
		display: flex;
		align-items: center;
		gap: 8px;
		margin-top: 4px;
	}

	.term-input {
		flex: 1;
		background: transparent;
		border: none;
		outline: none;
		color: #f8fafc;
		font-family: inherit;
		font-size: 12px;
		padding: 0;
	}

	.term-input::placeholder {
		color: #475569;
	}
</style>
