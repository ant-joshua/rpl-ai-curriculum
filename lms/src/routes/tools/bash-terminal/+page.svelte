<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface FileNode {
		name: string;
		type: 'file' | 'dir';
		content?: string;
		perms: string;
		owner: string;
		size: number;
		modified: string;
	}

	interface ProcessNode {
		pid: number;
		user: string;
		cpu: number;
		mem: number;
		command: string;
	}

	interface SreChallenge {
		id: string;
		title: string;
		severity: 'P0' | 'P1' | 'P2';
		goal: string;
		hint: string;
		completed: boolean;
		verify: () => boolean;
	}

	// Virtual File System State
	let vfs = $state<Record<string, FileNode>>({
		'/': { name: '/', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/var': { name: 'var', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/var/log': { name: 'log', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/var/log/nginx': { name: 'nginx', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/var/log/nginx/access.log': {
			name: 'access.log',
			type: 'file',
			perms: '-rw-r--r--',
			owner: 'www-data',
			size: 14200,
			modified: 'Sep 25 07:15',
			content: `192.168.1.10 - - [25/Sep/2026:07:00:01] "GET /api/v1/health HTTP/1.1" 200 45 "-" "UptimeBot/1.0"
198.51.100.42 - - [25/Sep/2026:07:00:02] "POST /api/checkout HTTP/1.1" 502 124 "-" "BadBot/2.4"
198.51.100.42 - - [25/Sep/2026:07:00:03] "POST /api/checkout HTTP/1.1" 502 124 "-" "BadBot/2.4"
198.51.100.42 - - [25/Sep/2026:07:00:04] "POST /api/checkout HTTP/1.1" 502 124 "-" "BadBot/2.4"
198.51.100.42 - - [25/Sep/2026:07:00:05] "POST /api/checkout HTTP/1.1" 502 124 "-" "BadBot/2.4"
10.0.4.15 - - [25/Sep/2026:07:00:06] "GET /catalog/items HTTP/1.1" 200 3480 "-" "Mozilla/5.0"
198.51.100.42 - - [25/Sep/2026:07:00:07] "POST /api/checkout HTTP/1.1" 504 150 "-" "BadBot/2.4"
198.51.100.42 - - [25/Sep/2026:07:00:08] "POST /api/checkout HTTP/1.1" 502 124 "-" "BadBot/2.4"
172.16.0.8 - - [25/Sep/2026:07:00:09] "GET /profile/me HTTP/1.1" 200 890 "-" "Mozilla/5.0"`
		},
		'/etc': { name: 'etc', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/etc/nginx': { name: 'nginx', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/etc/nginx/nginx.conf': {
			name: 'nginx.conf',
			type: 'file',
			perms: '-rw-r--r--',
			owner: 'root',
			size: 1024,
			modified: 'Sep 25 04:00',
			content: `events { worker_connections 1024; }
http {
  upstream app_cluster {
    server 10.0.1.10:3000 max_fails=3 fail_timeout=10s;
  }
  server {
    listen 80;
    server_name api.nextwork.internal;
    location / { proxy_pass http://app_cluster; }
  }
}`
		},
		'/etc/nginx/ssl': { name: 'ssl', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/etc/nginx/ssl/server.key': {
			name: 'server.key',
			type: 'file',
			perms: '-rwxrwxrwx', // Insecure permission challenge!
			owner: 'root',
			size: 1675,
			modified: 'Sep 25 05:20',
			content: `-----BEGIN RSA PRIVATE KEY-----
MIIEowIBAAKCAQEA0wM...[REDACTED PRIVATE KEY]...
-----END RSA PRIVATE KEY-----`
		},
		'/home': { name: 'home', type: 'dir', perms: 'drwxr-xr-x', owner: 'root', size: 4096, modified: 'Sep 25 04:00' },
		'/home/engineer': { name: 'engineer', type: 'dir', perms: 'drwxr-xr-x', owner: 'engineer', size: 4096, modified: 'Sep 25 04:00' },
		'/home/engineer/runbook.md': {
			name: 'runbook.md',
			type: 'file',
			perms: '-rw-r--r--',
			owner: 'engineer',
			size: 512,
			modified: 'Sep 25 06:00',
			content: `# Production Runbook
1. Cek log 502/504 di /var/log/nginx/access.log
2. Amankan permission SSL key di /etc/nginx/ssl/server.key jadi 600
3. Matikan runaway CPU miner process via ps aux dan kill -9 <PID>`
		}
	});

	// Running Processes State
	let processes = $state<ProcessNode[]>([
		{ pid: 1, user: 'root', cpu: 0.1, mem: 0.8, command: '/sbin/init splash' },
		{ pid: 142, user: 'systemd', cpu: 0.0, mem: 0.4, command: '/lib/systemd/systemd-journald' },
		{ pid: 820, user: 'www-data', cpu: 2.1, mem: 4.2, command: 'nginx: worker process' },
		{ pid: 905, user: 'node', cpu: 14.5, mem: 18.2, command: 'node /app/dist/server.js' },
		{ pid: 1337, user: 'nobody', cpu: 98.4, mem: 34.0, command: '/tmp/.hidden/xmrig -o stratum+tcp://xmr.pool:3333' }
	]);

	// Interactive Shell Session
	let cwd = $state('/home/engineer');
	let commandInput = $state('');
	let commandHistory = $state<string[]>([]);
	let historyIndex = $state<number>(-1);
	let terminalLines = $state<Array<{ type: 'input' | 'output' | 'error' | 'system'; text: string }>>([
		{ type: 'system', text: 'Linux prod-bastion-01 6.6.0-cloud-amd64 #1 SMP PREEMPT_DYNAMIC x86_64' },
		{ type: 'system', text: 'Selamat datang di NextWork Virtual Linux Shell. Ketik "help" untuk melihat perintah yang didukung.' },
		{ type: 'system', text: 'Selesaikan 3 Tantangan SRE di panel sebelah kanan untuk mendapatkan +450 XP.' }
	]);

	let terminalInputRef: HTMLInputElement;

	// Challenges
	let challenges = $state<SreChallenge[]>([
		{
			id: 'ch-ddos',
			title: '1. Investigasi IP Penyerang DDoS (HTTP 502)',
			severity: 'P0',
			goal: 'Temukan IP yang membanjiri Nginx dengan error 502 di /var/log/nginx/access.log.',
			hint: 'Gunakan grep 502 /var/log/nginx/access.log atau piping cat + grep.',
			completed: false,
			verify: () => true
		},
		{
			id: 'ch-perms',
			title: '2. Audit File Permission Kritis (chmod 600)',
			severity: 'P0',
			goal: 'Ubah permission /etc/nginx/ssl/server.key dari 777 yang berbahaya menjadi 600.',
			hint: 'Jalankan chmod 600 /etc/nginx/ssl/server.key',
			completed: false,
			verify: () => {
				const key = vfs['/etc/nginx/ssl/server.key'];
				return key && (key.perms === '-rw-------' || key.perms === '600');
			}
		},
		{
			id: 'ch-miner',
			title: '3. Hentikan Rogue CPU Miner Process (kill -9)',
			severity: 'P0',
			goal: 'Temukan PID yang memakai CPU 98% di ps aux dan bunuh prosesnya.',
			hint: 'Cek ps aux, lalu jalankan kill -9 1337',
			completed: false,
			verify: () => !processes.some((p) => p.pid === 1337)
		}
	]);

	function resolvePath(p: string): string {
		if (p.startsWith('/')) {
			return p.replace(/\/+/g, '/').replace(/\/$/, '') || '/';
		}
		const base = cwd === '/' ? '' : cwd;
		const full = `${base}/${p}`;
		const parts = full.split('/').filter(Boolean);
		const resolved: string[] = [];
		for (const part of parts) {
			if (part === '.') continue;
			if (part === '..') {
				resolved.pop();
			} else {
				resolved.push(part);
			}
		}
		return '/' + resolved.join('/');
	}

	function executeCommand(raw: string) {
		const trimmed = raw.trim();
		if (!trimmed) return;

		commandHistory.push(trimmed);
		historyIndex = -1;

		terminalLines.push({
			type: 'input',
			text: `engineer@prod-bastion-01:${cwd}$ ${trimmed}`
		});

		// Check piping
		if (trimmed.includes('|')) {
			handlePipeline(trimmed);
			return;
		}

		const tokens = trimmed.split(/\s+/);
		const cmd = tokens[0];
		const args = tokens.slice(1);

		switch (cmd) {
			case 'help':
				terminalLines.push({
					type: 'output',
					text: `Perintah yang didukung:
  ls [-la] [dir]    : Tampilkan daftar file & direktori
  cd <dir>          : Berpindah direktori
  pwd               : Tampilkan direktori aktif saat ini
  cat <file>        : Baca konten file teks
  grep <str> [file] : Cari baris teks yang cocok
  head [-n] [file]  : Tampilkan N baris pertama
  tail [-n] [file]  : Tampilkan N baris terakhir
  wc [-l] [file]    : Hitung jumlah baris/kata
  chmod <mode> <f>  : Ubah izin akses file (misal 600, 644)
  ps [aux]          : Tampilkan proses sistem yang sedang berjalan
  kill -9 <pid>     : Hentikan paksa proses berdasarkan PID
  whoami            : engineer
  uptime            : Uptime server & load average
  clear             : Bersihkan layar terminal`
				});
				break;

			case 'clear':
				terminalLines = [];
				break;

			case 'pwd':
				terminalLines.push({ type: 'output', text: cwd });
				break;

			case 'whoami':
				terminalLines.push({ type: 'output', text: 'engineer' });
				break;

			case 'uptime':
				terminalLines.push({ type: 'output', text: '07:22:14 up 42 days, 3 users, load average: 1.84, 1.25, 0.95' });
				break;

			case 'cd': {
				const target = args[0] || '/home/engineer';
				const resolved = resolvePath(target);
				if (vfs[resolved] && vfs[resolved].type === 'dir') {
					cwd = resolved;
				} else {
					terminalLines.push({ type: 'error', text: `cd: no such file or directory: ${target}` });
				}
				break;
			}

			case 'ls': {
				const isLong = args.includes('-l') || args.includes('-la') || args.includes('-al');
				const targetArg = args.find((a) => !a.startsWith('-')) || '.';
				const targetDir = resolvePath(targetArg);

				if (!vfs[targetDir] || vfs[targetDir].type !== 'dir') {
					terminalLines.push({ type: 'error', text: `ls: cannot access '${targetArg}': No such file or directory` });
					break;
				}

				const prefix = targetDir === '/' ? '/' : targetDir + '/';
				const entries = Object.keys(vfs).filter((k) => {
					if (k === targetDir) return false;
					if (!k.startsWith(prefix)) return false;
					const rest = k.slice(prefix.length);
					return !rest.includes('/');
				});

				if (isLong) {
					const lines = entries.map((k) => {
						const f = vfs[k];
						return `${f.perms} 1 ${f.owner} ${f.owner} ${String(f.size).padStart(6)} ${f.modified} ${f.name}`;
					});
					terminalLines.push({ type: 'output', text: lines.join('\n') });
				} else {
					const names = entries.map((k) => vfs[k].name);
					terminalLines.push({ type: 'output', text: names.join('  ') });
				}
				break;
			}

			case 'cat': {
				if (!args[0]) {
					terminalLines.push({ type: 'error', text: 'cat: missing file operand' });
					break;
				}
				const filePath = resolvePath(args[0]);
				const file = vfs[filePath];
				if (!file) {
					terminalLines.push({ type: 'error', text: `cat: ${args[0]}: No such file or directory` });
				} else if (file.type === 'dir') {
					terminalLines.push({ type: 'error', text: `cat: ${args[0]}: Is a directory` });
				} else {
					terminalLines.push({ type: 'output', text: file.content || '' });
				}
				break;
			}

			case 'grep': {
				const pattern = args[0];
				const targetFile = args[1];
				if (!pattern) {
					terminalLines.push({ type: 'error', text: 'grep: missing pattern' });
					break;
				}
				if (!targetFile) {
					terminalLines.push({ type: 'error', text: 'grep: missing file operand (piping is supported: cat file | grep pattern)' });
					break;
				}
				const fPath = resolvePath(targetFile);
				const file = vfs[fPath];
				if (!file || file.type !== 'file') {
					terminalLines.push({ type: 'error', text: `grep: ${targetFile}: No such file` });
					break;
				}
				const lines = (file.content || '').split('\n').filter((l) => l.includes(pattern));
				if (lines.length > 0) {
					terminalLines.push({ type: 'output', text: lines.join('\n') });
					if (pattern === '502' || pattern === '198.51.100.42') {
						checkChallengeProgress('ch-ddos');
					}
				}
				break;
			}

			case 'chmod': {
				const mode = args[0];
				const targetFile = args[1];
				if (!mode || !targetFile) {
					terminalLines.push({ type: 'error', text: 'chmod: missing operand. Usage: chmod 600 <file>' });
					break;
				}
				const fPath = resolvePath(targetFile);
				const file = vfs[fPath];
				if (!file) {
					terminalLines.push({ type: 'error', text: `chmod: cannot access '${targetFile}': No such file` });
					break;
				}
				if (mode === '600') {
					file.perms = '-rw-------';
					terminalLines.push({ type: 'output', text: `Changed mode of '${targetFile}' to 0600 (drw-------)` });
					checkChallengeProgress('ch-perms');
				} else if (mode === '644') {
					file.perms = '-rw-r--r--';
					terminalLines.push({ type: 'output', text: `Changed mode of '${targetFile}' to 0644 (-rw-r--r--)` });
				} else if (mode === '755') {
					file.perms = '-rwxr-xr-x';
					terminalLines.push({ type: 'output', text: `Changed mode of '${targetFile}' to 0755 (-rwxr-xr-x)` });
				} else {
					file.perms = mode;
					terminalLines.push({ type: 'output', text: `Mode updated to ${mode}` });
				}
				break;
			}

			case 'ps': {
				const headers = 'USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND';
				const rows = processes.map((p) => {
					return `${p.user.padEnd(8)} ${String(p.pid).padStart(5)} ${p.cpu.toFixed(1).padStart(4)} ${p.mem.toFixed(1).padStart(4)} 108420 28410 ?        Sl   04:00   0:14 ${p.command}`;
				});
				terminalLines.push({ type: 'output', text: [headers, ...rows].join('\n') });
				break;
			}

			case 'kill': {
				const isSignal9 = args.includes('-9');
				const pidStr = args.find((a) => !a.startsWith('-'));
				const pid = parseInt(pidStr || '0', 10);
				const pIndex = processes.findIndex((p) => p.pid === pid);
				if (pIndex === -1) {
					terminalLines.push({ type: 'error', text: `kill: (${pid}) - No such process` });
				} else {
					const killed = processes[pIndex];
					processes.splice(pIndex, 1);
					terminalLines.push({ type: 'output', text: `Process [PID ${killed.pid}] (${killed.command}) terminated with SIGKILL.` });
					checkChallengeProgress('ch-miner');
				}
				break;
			}

			default:
				terminalLines.push({ type: 'error', text: `bash: ${cmd}: command not found. Ketik 'help' untuk daftar perintah.` });
		}
	}

	function handlePipeline(pipelineStr: string) {
		const stages = pipelineStr.split('|').map((s) => s.trim().split(/\s+/));
		let currentData = '';

		// Stage 1
		const s1Cmd = stages[0][0];
		const s1Args = stages[0].slice(1);
		if (s1Cmd === 'cat') {
			const fPath = resolvePath(s1Args[0] || '');
			const file = vfs[fPath];
			if (!file) {
				terminalLines.push({ type: 'error', text: `cat: ${s1Args[0]}: No such file` });
				return;
			}
			currentData = file.content || '';
		} else if (s1Cmd === 'ps') {
			currentData = processes.map((p) => `${p.user} ${p.pid} ${p.cpu} ${p.command}`).join('\n');
		} else {
			terminalLines.push({ type: 'error', text: `Pipeline initial command ${s1Cmd} not supported yet` });
			return;
		}

		// Subsequent stages
		for (let i = 1; i < stages.length; i++) {
			const cmd = stages[i][0];
			const args = stages[i].slice(1);
			const lines = currentData.split('\n').filter((l) => l.trim().length > 0);

			if (cmd === 'grep') {
				const pattern = args[0] || '';
				currentData = lines.filter((l) => l.includes(pattern)).join('\n');
				if (pattern === '502' || pattern === '198.51.100.42') {
					checkChallengeProgress('ch-ddos');
				}
			} else if (cmd === 'wc') {
				if (args.includes('-l') || args.length === 0) {
					currentData = String(lines.length);
				}
			} else if (cmd === 'head') {
				const n = parseInt(args[1] || '10', 10);
				currentData = lines.slice(0, n).join('\n');
			} else if (cmd === 'tail') {
				const n = parseInt(args[1] || '10', 10);
				currentData = lines.slice(-n).join('\n');
			} else if (cmd === 'awk') {
				// simple awk '{print $1}'
				currentData = lines
					.map((l) => {
						const parts = l.trim().split(/\s+/);
						return parts[0] || '';
					})
					.join('\n');
			} else if (cmd === 'sort') {
				currentData = lines.sort().join('\n');
			} else if (cmd === 'uniq') {
				const counts: Record<string, number> = {};
				for (const l of lines) {
					counts[l] = (counts[l] || 0) + 1;
				}
				if (args.includes('-c')) {
					currentData = Object.entries(counts)
						.map(([val, cnt]) => `   ${cnt} ${val}`)
						.join('\n');
				} else {
					currentData = Object.keys(counts).join('\n');
				}
			}
		}

		terminalLines.push({ type: 'output', text: currentData || '(empty output)' });
	}

	function checkChallengeProgress(chId: string) {
		const ch = challenges.find((c) => c.id === chId);
		if (ch && !ch.completed && ch.verify()) {
			ch.completed = true;
			addToast(`🎉 TANTANGAN SELESAI: ${ch.title}! (+150 XP SRE)`, 'success');
		}
	}

	function handleKeyDown(e: KeyboardEvent) {
		if (e.key === 'Enter') {
			const cmd = commandInput;
			commandInput = '';
			executeCommand(cmd);
		} else if (e.key === 'ArrowUp') {
			if (commandHistory.length > 0) {
				if (historyIndex === -1) historyIndex = commandHistory.length - 1;
				else if (historyIndex > 0) historyIndex--;
				commandInput = commandHistory[historyIndex];
			}
		} else if (e.key === 'ArrowDown') {
			if (historyIndex !== -1) {
				if (historyIndex < commandHistory.length - 1) {
					historyIndex++;
					commandInput = commandHistory[historyIndex];
				} else {
					historyIndex = -1;
					commandInput = '';
				}
			}
		}
	}

	onMount(() => {
		terminalInputRef?.focus();
	});
</script>

<svelte:head>
	<title>Interactive Linux Shell & SRE Incident Terminal | NextWork</title>
</svelte:head>

<div class="terminal-page">
	<!-- Top Navigation Bar -->
	<header class="top-nav">
		<div class="nav-left">
			<a href="/tracks" class="btn-back">← Kembali ke Career Tracks</a>
			<span class="tool-tag mono">CLI LINUX ENGINE</span>
		</div>
		<div class="nav-title">
			<span class="icon">🖥️</span>
			<strong>Virtual Linux & Bash Terminal Sandbox</strong>
		</div>
		<div class="nav-right">
			<span class="host-pill mono">prod-bastion-01 (Ubuntu 24.04 LTS)</span>
		</div>
	</header>

	<!-- Main Two-Column Layout -->
	<div class="workspace-grid">
		<!-- Left: Interactive Web Terminal -->
		<section class="terminal-card">
			<div class="terminal-bar">
				<div class="term-dots">
					<span class="dot red"></span>
					<span class="dot yellow"></span>
					<span class="dot green"></span>
				</div>
				<div class="term-title mono">engineer@prod-bastion-01: {cwd}</div>
				<button type="button" class="btn-term-clear" onclick={() => (terminalLines = [])}>
					Clear Screen
				</button>
			</div>

			<!-- Terminal Output Stream -->
			<div class="terminal-screen" onclick={() => terminalInputRef?.focus()}>
				{#each terminalLines as line}
					{#if line.type === 'input'}
						<div class="term-line term-input mono">{line.text}</div>
					{:else if line.type === 'error'}
						<div class="term-line term-error mono">{line.text}</div>
					{:else if line.type === 'system'}
						<div class="term-line term-system mono">{line.text}</div>
					{:else}
						<pre class="term-line term-output mono">{line.text}</pre>
					{/if}
				{/each}

				<!-- Interactive Prompt Input Line -->
				<div class="prompt-input-row mono">
					<span class="prompt-prefix">engineer@prod-bastion-01:{cwd}$</span>
					<input
						bind:this={terminalInputRef}
						bind:value={commandInput}
						onkeydown={handleKeyDown}
						type="text"
						class="term-input-field mono"
						autocomplete="off"
						spellcheck="false"
					/>
				</div>
			</div>

			<!-- Quick Command Bar -->
			<div class="quick-commands">
				<span class="quick-label mono">PINTASAN CEPAT:</span>
				<button
					type="button"
					class="quick-pill mono"
					onclick={() => executeCommand('cat /var/log/nginx/access.log | grep 502')}
				>
					Log 502 DDoS
				</button>
				<button
					type="button"
					class="quick-pill mono"
					onclick={() => executeCommand('ps aux')}
				>
					ps aux
				</button>
				<button
					type="button"
					class="quick-pill mono"
					onclick={() => executeCommand('ls -la /etc/nginx/ssl')}
				>
					ls -la SSL
				</button>
				<button
					type="button"
					class="quick-pill mono"
					onclick={() => executeCommand('cat /home/engineer/runbook.md')}
				>
					Runbook
				</button>
			</div>
		</section>

		<!-- Right: SRE Incident Missions Sidebar -->
		<aside class="sidebar-card">
			<div class="sidebar-header">
				<h3 class="side-title">🚨 Misi Investigasi SRE (Production P0)</h3>
				<p class="side-subtitle">
					Gunakan perintah terminal Linux standar untuk menyelesaikan skenario insiden on-call.
				</p>
			</div>

			<div class="challenges-list">
				{#each challenges as ch}
					<div class="challenge-item" class:is-done={ch.completed}>
						<div class="ch-top">
							<span class="sev-tag mono sev-{ch.severity.toLowerCase()}">{ch.severity}</span>
							<strong class="ch-title">{ch.title}</strong>
							{#if ch.completed}
								<span class="badge-done mono">✓ SELESAI (+150 XP)</span>
							{/if}
						</div>
						<p class="ch-goal">{ch.goal}</p>
						<div class="ch-hint-box mono">
							<span class="hint-lbl">HINT:</span> {ch.hint}
						</div>
					</div>
				{/each}
			</div>

			<!-- Quick Reference Box -->
			<div class="reference-box">
				<h4 class="ref-title">📖 SRE Linux Cheatsheet</h4>
				<ul class="ref-list mono">
					<li><strong>grep "502" file</strong> : Filter log error</li>
					<li><strong>chmod 600 file</strong> : Izin baca/tulis owner saja</li>
					<li><strong>kill -9 &lt;PID&gt;</strong> : Paksa terminate process</li>
					<li><strong>cat file | awk &#123;print $1&#125; | uniq -c</strong> : Hitung frekuensi</li>
				</ul>
			</div>
		</aside>
	</div>
</div>

<style>
	.terminal-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 1.5rem 1rem 4rem;
		font-family: 'Inter', system-ui, sans-serif;
	}

	.top-nav {
		display: flex;
		align-items: center;
		justify-content: space-between;
		margin-bottom: 1.25rem;
		padding-bottom: 0.75rem;
		border-bottom: 1px solid #ded8cc;
	}

	.nav-left {
		display: flex;
		align-items: center;
		gap: 0.75rem;
	}

	.btn-back {
		font-size: 0.82rem;
		font-weight: 600;
		color: #1e3a5f;
		text-decoration: none;
	}

	.tool-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
		color: #1e3a5f;
	}

	.nav-title {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 1.1rem;
		color: #1e3a5f;
	}

	.host-pill {
		font-size: 0.72rem;
		background: #e2e8f0;
		color: #334155;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #cbd5e1;
	}

	.workspace-grid {
		display: grid;
		grid-template-columns: 1fr 420px;
		gap: 1.25rem;
	}

	/* Terminal Window (Academic Flat Dark Canvas) */
	.terminal-card {
		background: #0d1117;
		border: 1px solid #30363d;
		border-radius: 8px;
		display: flex;
		flex-direction: column;
		height: 680px;
		overflow: hidden;
	}

	.terminal-bar {
		background: #161b22;
		border-bottom: 1px solid #30363d;
		padding: 0.5rem 1rem;
		display: flex;
		align-items: center;
		justify-content: space-between;
	}

	.term-dots {
		display: flex;
		gap: 0.4rem;
	}

	.dot {
		width: 10px;
		height: 10px;
		border-radius: 50%;
	}
	.dot.red { background: #ff5f56; }
	.dot.yellow { background: #ffbd2e; }
	.dot.green { background: #27c93f; }

	.term-title {
		font-size: 0.78rem;
		color: #8b949e;
	}

	.btn-term-clear {
		background: none;
		border: 1px solid #30363d;
		color: #8b949e;
		font-size: 0.68rem;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
		cursor: pointer;
	}
	.btn-term-clear:hover {
		color: #c9d1d9;
		border-color: #8b949e;
	}

	.terminal-screen {
		flex: 1;
		padding: 1rem;
		overflow-y: auto;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		cursor: text;
	}

	.term-line {
		font-size: 0.85rem;
		line-height: 1.45;
		margin: 0;
	}

	.term-input {
		color: #58a6ff;
		font-weight: 700;
	}

	.term-system {
		color: #8b949e;
	}

	.term-output {
		color: #c9d1d9;
		white-space: pre-wrap;
		font-family: inherit;
	}

	.term-error {
		color: #f85149;
	}

	.prompt-input-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		margin-top: 0.25rem;
	}

	.prompt-prefix {
		color: #3fb950;
		font-weight: 700;
		font-size: 0.85rem;
		white-space: nowrap;
	}

	.term-input-field {
		flex: 1;
		background: transparent;
		border: none;
		outline: none;
		color: #f0f6fc;
		font-size: 0.85rem;
		caret-color: #58a6ff;
	}

	.quick-commands {
		background: #161b22;
		border-top: 1px solid #30363d;
		padding: 0.6rem 1rem;
		display: flex;
		align-items: center;
		gap: 0.5rem;
		overflow-x: auto;
	}

	.quick-label {
		font-size: 0.68rem;
		color: #8b949e;
		font-weight: 800;
	}

	.quick-pill {
		background: #21262d;
		border: 1px solid #30363d;
		color: #c9d1d9;
		font-size: 0.72rem;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		cursor: pointer;
		white-space: nowrap;
	}
	.quick-pill:hover {
		background: #30363d;
		color: #fff;
	}

	/* Sidebar Layout */
	.sidebar-card {
		background: #fff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
		height: 680px;
		overflow-y: auto;
	}

	.side-title {
		font-size: 1rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.25rem 0;
	}

	.side-subtitle {
		font-size: 0.8rem;
		color: #64748b;
		margin: 0;
		line-height: 1.4;
	}

	.challenges-list {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.challenge-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.challenge-item.is-done {
		border-color: #2d7a4f;
		background: #f0fdf4;
	}

	.ch-top {
		display: flex;
		align-items: center;
		gap: 0.5rem;
	}

	.sev-tag {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
	}
	.sev-p0 { background: #fee2e2; color: #991b1b; }

	.ch-title {
		font-size: 0.82rem;
		color: #1e3a5f;
		flex: 1;
	}

	.badge-done {
		font-size: 0.65rem;
		font-weight: 800;
		color: #2d7a4f;
	}

	.ch-goal {
		font-size: 0.78rem;
		color: #334155;
		margin: 0;
		line-height: 1.4;
	}

	.ch-hint-box {
		font-size: 0.72rem;
		background: #fff;
		border: 1px solid #ded8cc;
		padding: 0.35rem 0.5rem;
		border-radius: 4px;
		color: #475569;
	}

	.hint-lbl {
		font-weight: 800;
		color: #1e3a5f;
	}

	.reference-box {
		margin-top: auto;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
	}

	.ref-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 0.5rem 0;
	}

	.ref-list {
		list-style: none;
		padding: 0;
		margin: 0;
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
		font-size: 0.72rem;
		color: #334155;
	}

	.mono { font-family: 'Fira Code', monospace; }

	@media (max-width: 900px) {
		.workspace-grid {
			grid-template-columns: 1fr;
		}
		.terminal-card, .sidebar-card {
			height: auto;
			min-height: 480px;
		}
	}
</style>
