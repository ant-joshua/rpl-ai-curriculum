<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface SubnetCalculation {
		cidr: string;
		ip: string;
		prefix: number;
		netmask: string;
		wildcardMask: string;
		networkIp: string;
		broadcastIp: string;
		firstUsableIp: string;
		lastUsableIp: string;
		totalIps: number;
		usableHosts: number;
		awsUsableHosts: number;
		isPrivate: boolean;
		ipClass: string;
	}

	interface TierSubnet {
		name: string;
		tier: 'public' | 'app' | 'data';
		az: string;
		cidr: string;
		usableHosts: number;
	}

	let cidrInput = $state('10.0.0.0/16');
	let errorMsg = $state('');
	let calc = $state<SubnetCalculation | null>(null);
	let vpcSubnets = $state<TierSubnet[]>([]);

	// Regex ReDoS checker state
	let regexPattern = $state('^([a-zA-Z0-9]+)+$');
	let regexAnalysis = $state<{ isVulnerable: boolean; reason: string } | null>(null);

	function ipToInt(ip: string): number {
		return (
			ip
				.split('.')
				.reduce((acc, octet) => ((acc << 8) + parseInt(octet, 10)) >>> 0, 0) >>> 0
		);
	}

	function intToIp(int: number): string {
		return [
			(int >>> 24) & 255,
			(int >>> 16) & 255,
			(int >>> 8) & 255,
			int & 255,
		].join('.');
	}

	function computeSubnet(input: string) {
		errorMsg = '';
		const parts = input.trim().split('/');
		if (parts.length !== 2) {
			errorMsg = 'Format CIDR tidak valid. Gunakan format e.g. 10.0.0.0/16';
			calc = null;
			return;
		}

		const ipStr = parts[0].trim();
		const prefix = parseInt(parts[1].trim(), 10);

		if (isNaN(prefix) || prefix < 0 || prefix > 32) {
			errorMsg = 'Prefix mask harus berupa angka antara 0 dan 32.';
			calc = null;
			return;
		}

		const octets = ipStr.split('.');
		if (octets.length !== 4 || octets.some((o) => isNaN(parseInt(o, 10)) || parseInt(o, 10) < 0 || parseInt(o, 10) > 255)) {
			errorMsg = 'Format IPv4 tidak valid.';
			calc = null;
			return;
		}

		const ipInt = ipToInt(ipStr);
		const maskInt = prefix === 0 ? 0 : (~0 << (32 - prefix)) >>> 0;
		const wildcardInt = ~maskInt >>> 0;
		const networkInt = (ipInt & maskInt) >>> 0;
		const broadcastInt = (networkInt | wildcardInt) >>> 0;

		const totalIps = Math.pow(2, 32 - prefix);
		const usableHosts = prefix >= 31 ? (prefix === 31 ? 2 : 1) : Math.max(0, totalIps - 2);
		const awsUsableHosts = prefix >= 28 ? Math.max(0, totalIps - 5) : 0; // AWS reserves 5 IPs per subnet

		const firstUsableInt = prefix >= 31 ? networkInt : networkInt + 1;
		const lastUsableInt = prefix >= 31 ? broadcastInt : broadcastInt - 1;

		// Check RFC1918 Private ranges
		const firstOctet = parseInt(octets[0], 10);
		const secondOctet = parseInt(octets[1], 10);
		const isPrivate =
			firstOctet === 10 ||
			(firstOctet === 172 && secondOctet >= 16 && secondOctet <= 31) ||
			(firstOctet === 192 && secondOctet === 168);

		let ipClass = 'A';
		if (firstOctet >= 128 && firstOctet <= 191) ipClass = 'B';
		else if (firstOctet >= 192 && firstOctet <= 223) ipClass = 'C';
		else if (firstOctet >= 224 && firstOctet <= 239) ipClass = 'D (Multicast)';
		else if (firstOctet >= 240) ipClass = 'E (Experimental)';

		calc = {
			cidr: `${intToIp(networkInt)}/${prefix}`,
			ip: ipStr,
			prefix,
			netmask: intToIp(maskInt),
			wildcardMask: intToIp(wildcardInt),
			networkIp: intToIp(networkInt),
			broadcastIp: intToIp(broadcastInt),
			firstUsableIp: intToIp(firstUsableInt),
			lastUsableIp: intToIp(lastUsableInt),
			totalIps,
			usableHosts,
			awsUsableHosts,
			isPrivate,
			ipClass,
		};

		// Auto generate multi-tier subnets
		generateVpcTiers(networkInt, prefix);
	}

	function generateVpcTiers(baseNetworkInt: number, basePrefix: number) {
		if (basePrefix > 20) {
			vpcSubnets = [];
			return;
		}

		// Partition into /24 subnets
		const subnets: TierSubnet[] = [];
		const azList = ['ap-southeast-1a', 'ap-southeast-1b', 'ap-southeast-1c'];

		let currentNetInt = baseNetworkInt;
		// 3 Public subnets
		for (let i = 0; i < 3; i++) {
			subnets.push({
				name: `public-subnet-${azList[i].slice(-2)}`,
				tier: 'public',
				az: azList[i],
				cidr: `${intToIp(currentNetInt)}/24`,
				usableHosts: 251, // 256 - 5 AWS reserved
			});
			currentNetInt += 256;
		}

		// 3 Private App subnets
		for (let i = 0; i < 3; i++) {
			subnets.push({
				name: `private-app-subnet-${azList[i].slice(-2)}`,
				tier: 'app',
				az: azList[i],
				cidr: `${intToIp(currentNetInt)}/24`,
				usableHosts: 251,
			});
			currentNetInt += 256;
		}

		// 3 Private Data subnets
		for (let i = 0; i < 3; i++) {
			subnets.push({
				name: `private-data-subnet-${azList[i].slice(-2)}`,
				tier: 'data',
				az: azList[i],
				cidr: `${intToIp(currentNetInt)}/24`,
				usableHosts: 251,
			});
			currentNetInt += 256;
		}

		vpcSubnets = subnets;
	}

	let terraformSnippet = $derived.by(() => {
		if (!calc) return '';
		return `resource "aws_vpc" "main" {
  cidr_block           = "${calc.cidr}"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "production-vpc"
    Environment = "production"
  }
}

${vpcSubnets
	.map(
		(s) => `resource "aws_subnet" "${s.name.replace(/-/g, '_')}" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "${s.cidr}"
  availability_zone = "${s.az}"
  map_public_ip_on_launch = ${s.tier === 'public'}

  tags = {
    Name = "${s.name}"
    Tier = "${s.tier}"
  }
}`
	)
	.join('\n\n')}`;
	});

	function analyzeReDoS() {
		const pat = regexPattern.trim();
		if (!pat) {
			regexAnalysis = null;
			return;
		}

		// Heuristic checks for nested quantifiers e.g. (a+)+ or (.*)+
		const nestedQuantifierRegex = /(\([^\)]*[\+\*][^\)]*\)[\+\*])|([\+\*]\s*[\+\*])/;
		const overlappingAlternationRegex = /\(([^|)]+)\|(\1)\)/;

		if (nestedQuantifierRegex.test(pat)) {
			regexAnalysis = {
				isVulnerable: true,
				reason: 'CRITICAL: Terdeteksi nested quantifier seperti (x+)+ atau (.*)+ yang memicu Catastrophic Backtracking O(2^N) saat input tidak cocok.',
			};
		} else if (overlappingAlternationRegex.test(pat)) {
			regexAnalysis = {
				isVulnerable: true,
				reason: 'WARNING: Terdeteksi cabang alternatif yang tumpang tindih (a|a)+ yang menyebabkan percabangan NFA eksponensial.',
			};
		} else {
			regexAnalysis = {
				isVulnerable: false,
				reason: 'SECURE: Tidak terdeteksi pola Catastrophic Backtracking berbahaya.',
			};
		}
	}

	function copyText(text: string, label: string) {
		navigator.clipboard.writeText(text);
		addToast(`${label} disalin ke clipboard!`, 'success');
	}

	$effect(() => {
		computeSubnet(cidrInput);
	});
</script>

<svelte:head>
	<title>Cloud Subnet & VPC Network Planner | NextWork Tools</title>
</svelte:head>

<div class="network-page">
	<div class="nav-bar">
		<a href="/tools/security-auditor" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🌐 CLOUD NETWORKING & VPC PLANNER</div>
	</div>

	<header class="header">
		<div class="header-pre">INFRASTRUCTURE ARCHITECTURE TOOLKIT</div>
		<h1 class="page-title">VPC Subnet & Network Planner</h1>
		<p class="page-subtitle">
			Kalkulator CIDR IPv4, partisi otomatis subnet VPC 3-tier (Public, Private App, Database) multi-AZ, export Terraform HCL, dan ReDoS vulnerability scanner.
		</p>
	</header>

	<!-- Input Card -->
	<section class="calc-card">
		<div class="input-row">
			<div class="input-field">
				<label for="cidr-in" class="field-label">IPv4 Network CIDR:</label>
				<div class="input-action-wrap">
					<input
						id="cidr-in"
						type="text"
						bind:value={cidrInput}
						class="cidr-input"
						placeholder="10.0.0.0/16"
					/>
					<button type="button" class="btn-quick" onclick={() => (cidrInput = '10.0.0.0/16')}>10.0.0.0/16</button>
					<button type="button" class="btn-quick" onclick={() => (cidrInput = '172.16.0.0/16')}>172.16.0.0/16</button>
					<button type="button" class="btn-quick" onclick={() => (cidrInput = '192.168.0.0/24')}>192.168.0.0/24</button>
				</div>
			</div>
		</div>

		{#if errorMsg}
			<div class="error-banner">{errorMsg}</div>
		{/if}
	</section>

	<!-- Calculation Results Grid -->
	{#if calc}
		<section class="results-grid">
			<div class="res-card">
				<div class="res-title">Network Address</div>
				<div class="res-val mono">{calc.networkIp}</div>
				<div class="res-sub">Base Network ID</div>
			</div>

			<div class="res-card">
				<div class="res-title">Subnet Netmask</div>
				<div class="res-val mono">{calc.netmask}</div>
				<div class="res-sub">Prefix /{calc.prefix}</div>
			</div>

			<div class="res-card">
				<div class="res-title">Usable Hosts Range</div>
				<div class="res-val-small mono">{calc.firstUsableIp} – {calc.lastUsableIp}</div>
				<div class="res-sub">Broadcast: {calc.broadcastIp}</div>
			</div>

			<div class="res-card highlight">
				<div class="res-title">Total Usable Capacity</div>
				<div class="res-val">{calc.usableHosts.toLocaleString()} <span class="res-unit">IP</span></div>
				<div class="res-sub">AWS Reserved: {calc.awsUsableHosts.toLocaleString()} usable</div>
			</div>
		</section>

		<!-- Subnet Breakdown Table -->
		<section class="vpc-section">
			<div class="sec-top">
				<div>
					<h2 class="sec-title">🏢 Rekomendasi Partisi 3-Tier Multi-AZ VPC</h2>
					<p class="sec-sub">Pemisahan subnet Public (NAT/ALB), Private App, dan Private Database pada 3 Availability Zone (Singapore ap-southeast-1).</p>
				</div>
				<button
					type="button"
					class="btn-copy-tf"
					onclick={() => copyText(terraformSnippet, 'Terraform HCL')}
				>
					📋 Salin Terraform HCL
				</button>
			</div>

			<div class="table-wrap">
				<table class="subnets-table">
					<thead>
						<tr>
							<th>Subnet Tier</th>
							<th>Nama Resource</th>
							<th>Availability Zone</th>
							<th>CIDR Block</th>
							<th>Kapasitas Usable (AWS)</th>
						</tr>
					</thead>
					<tbody>
						{#each vpcSubnets as s}
							<tr class="tier-row-{s.tier}">
								<td>
									<span class="badge-tier tier-{s.tier}">{s.tier.toUpperCase()}</span>
								</td>
								<td class="mono bold">{s.name}</td>
								<td>{s.az}</td>
								<td class="mono">{s.cidr}</td>
								<td class="bold">{s.usableHosts} IP</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</section>
	{/if}

	<!-- ReDoS Regex Scanner Card -->
	<section class="redos-section">
		<div class="sec-top">
			<div>
				<h2 class="sec-title">🛡️ Bonus: ReDoS Regex Backtracking Scanner</h2>
				<p class="sec-sub">Uji ekspresi regex API Anda untuk memastikan bebas dari kerentanan catastrophic backtracking yang dapat melumpuhkan CPU cluster.</p>
			</div>
		</div>

		<div class="redos-input-row">
			<input
				type="text"
				bind:value={regexPattern}
				class="cidr-input mono"
				placeholder="^([a-zA-Z0-9]+)+$"
			/>
			<button type="button" class="btn-scan" onclick={analyzeReDoS}>
				🔍 Scan ReDoS
			</button>
		</div>

		{#if regexAnalysis}
			<div class="redos-result" class:vuln={regexAnalysis.isVulnerable} class:safe={!regexAnalysis.isVulnerable}>
				<div class="redos-status">
					{regexAnalysis.isVulnerable ? '🚨 VULNERABILITY DETECTED' : '✅ SECURE REGEX'}
				</div>
				<p class="redos-desc">{regexAnalysis.reason}</p>
			</div>
		{/if}
	</section>
</div>

<style>
	.network-page {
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

	/* Calc Card */
	.calc-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.5rem;
		margin-bottom: 1.75rem;
	}

	.input-field {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.field-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	.input-action-wrap {
		display: flex;
		gap: 0.5rem;
		align-items: center;
		flex-wrap: wrap;
	}

	.cidr-input {
		flex: 1;
		min-width: 240px;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 0.85rem;
		font-size: 1rem;
		font-weight: 700;
		color: #1e3a5f;
		font-family: 'Fira Code', monospace;
	}

	.btn-quick {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.5rem 0.75rem;
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
		cursor: pointer;
	}

	.error-banner {
		margin-top: 0.75rem;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.6rem 0.85rem;
		border-radius: 4px;
		font-size: 0.82rem;
		font-weight: 600;
	}

	/* Results Grid */
	.results-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
		gap: 1rem;
		margin-bottom: 2rem;
	}

	.res-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		text-align: center;
	}

	.res-card.highlight {
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.res-title {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
		margin-bottom: 0.35rem;
	}

	.res-val {
		font-size: 1.5rem;
		font-weight: 800;
		color: #1e3a5f;
		line-height: 1.1;
		margin-bottom: 0.25rem;
	}

	.res-val-small {
		font-size: 0.92rem;
		font-weight: 700;
		color: #1e3a5f;
		margin-bottom: 0.25rem;
		word-break: break-all;
	}

	.res-unit {
		font-size: 0.85rem;
		color: #718096;
		font-weight: 600;
	}

	.res-sub {
		font-size: 0.72rem;
		color: #718096;
	}

	.mono {
		font-family: 'Fira Code', monospace;
	}

	.bold {
		font-weight: 700;
	}

	/* VPC Section */
	.vpc-section {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
		margin-bottom: 2rem;
	}

	.sec-top {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1.25rem;
		gap: 1rem;
		flex-wrap: wrap;
	}

	.sec-title {
		font-size: 1.15rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.3rem;
	}

	.sec-sub {
		font-size: 0.85rem;
		color: #4a5568;
		margin: 0;
	}

	.btn-copy-tf {
		background: #1e3a5f;
		color: #ffffff;
		border: 1px solid #142841;
		border-radius: 4px;
		padding: 0.5rem 1rem;
		font-size: 0.82rem;
		font-weight: 700;
		cursor: pointer;
	}

	.table-wrap {
		overflow-x: auto;
	}

	.subnets-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.85rem;
	}

	.subnets-table th {
		text-align: left;
		padding: 0.75rem 1rem;
		background: #faf9f6;
		border-bottom: 2px solid #ded8cc;
		color: #718096;
		font-weight: 700;
		font-size: 0.75rem;
		text-transform: uppercase;
	}

	.subnets-table td {
		padding: 0.75rem 1rem;
		border-bottom: 1px solid #f1eee7;
		color: #2d3748;
	}

	.badge-tier {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.45rem;
		border-radius: 3px;
	}

	.tier-public { background: #dbeafe; color: #1e40af; }
	.tier-app { background: #dcfce7; color: #166534; }
	.tier-data { background: #fef3c7; color: #92400e; }

	/* ReDoS Section */
	.redos-section {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.75rem;
	}

	.redos-input-row {
		display: flex;
		gap: 0.75rem;
		margin-bottom: 1rem;
	}

	.btn-scan {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.65rem 1.25rem;
		font-size: 0.85rem;
		font-weight: 700;
		cursor: pointer;
		white-space: nowrap;
	}

	.redos-result {
		border-radius: 6px;
		padding: 1rem 1.25rem;
	}

	.redos-result.vuln {
		background: #fff5f5;
		border: 1px solid #fecaca;
		border-left: 4px solid #a63d40;
	}

	.redos-result.safe {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		border-left: 4px solid #2d7a4f;
	}

	.redos-status {
		font-size: 0.78rem;
		font-weight: 800;
		margin-bottom: 0.35rem;
	}

	.redos-result.vuln .redos-status { color: #991b1b; }
	.redos-result.safe .redos-status { color: #166534; }

	.redos-desc {
		font-size: 0.85rem;
		margin: 0;
		color: #2d3748;
		line-height: 1.45;
	}
</style>
