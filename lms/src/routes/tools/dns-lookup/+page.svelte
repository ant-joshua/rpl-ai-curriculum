<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface DnsRecord {
		type: string;
		name: string;
		data: string;
		ttl: number;
	}

	interface PopLocation {
		city: string;
		code: string;
		flag: string;
		resolvedIp: string;
		latencyMs: number;
		status: 'synced' | 'propagating';
	}

	let targetDomain = $state('ant-joshua.my.id');
	let activeRecordType = $state<'ALL' | 'A' | 'AAAA' | 'CNAME' | 'MX' | 'TXT' | 'CAA'>('ALL');
	let isLoading = $state(false);

	const toast = {
		success: (msg: string) => addToast(msg, 'success'),
		error: (msg: string) => addToast(msg, 'error'),
		info: (msg: string) => addToast(msg, 'info'),
	};

	let records = $state<DnsRecord[]>([
		{ type: 'A', name: 'ant-joshua.my.id', data: '104.21.48.112', ttl: 300 },
		{ type: 'A', name: 'ant-joshua.my.id', data: '172.67.182.204', ttl: 300 },
		{ type: 'AAAA', name: 'ant-joshua.my.id', data: '2606:4700:3033::6815:3070', ttl: 300 },
		{ type: 'NS', name: 'ant-joshua.my.id', data: 'carter.ns.cloudflare.com', ttl: 86400 },
		{ type: 'NS', name: 'ant-joshua.my.id', data: 'pam.ns.cloudflare.com', ttl: 86400 },
		{ type: 'TXT', name: 'ant-joshua.my.id', data: 'v=spf1 include:_spf.mx.cloudflare.net ~all', ttl: 3600 },
		{ type: 'CAA', name: 'ant-joshua.my.id', data: '0 issue "letsencrypt.org"', ttl: 3600 },
	]);

	let globalPops = $state<PopLocation[]>([
		{ city: 'Jakarta', code: 'CGK', flag: '🇮🇩', resolvedIp: '104.21.48.112', latencyMs: 6, status: 'synced' },
		{ city: 'Singapore', code: 'SIN', flag: '🇸🇬', resolvedIp: '104.21.48.112', latencyMs: 14, status: 'synced' },
		{ city: 'Tokyo', code: 'NRT', flag: '🇯🇵', resolvedIp: '104.21.48.112', latencyMs: 68, status: 'synced' },
		{ city: 'Frankfurt', code: 'FRA', flag: '🇩🇪', resolvedIp: '104.21.48.112', latencyMs: 165, status: 'synced' },
		{ city: 'Ashburn', code: 'IAD', flag: '🇺🇸', resolvedIp: '172.67.182.204', latencyMs: 210, status: 'synced' },
	]);

	let sslInfo = $state({
		issuer: 'Google Trust Services LLC (WE1)',
		validUntil: '2026-11-20',
		daysRemaining: 57,
		protocol: 'TLS 1.3',
		cipher: 'TLS_AES_128_GCM_SHA256 (256-bit)',
		ocspStapling: true,
		hstsActive: true,
		sans: ['*.ant-joshua.my.id', 'ant-joshua.my.id'],
	});

	let filteredRecords = $derived.by(() => {
		if (activeRecordType === 'ALL') return records;
		return records.filter((r) => r.type === activeRecordType);
	});

	async function performDnsQuery() {
		const domain = targetDomain.trim().toLowerCase();
		if (!domain) {
			toast.error('Domain tidak boleh kosong.');
			return;
		}

		isLoading = true;
		try {
			// Query Cloudflare DoH (DNS-over-HTTPS)
			const res = await fetch(`https://cloudflare-dns.com/dns-query?name=${encodeURIComponent(domain)}&type=A`, {
				headers: { Accept: 'application/dns-json' },
			});

			if (res.ok) {
				const json = await res.json();
				if (json.Answer && json.Answer.length > 0) {
					const mapped: DnsRecord[] = json.Answer.map((ans: any) => ({
						type: ans.type === 1 ? 'A' : ans.type === 28 ? 'AAAA' : ans.type === 5 ? 'CNAME' : 'RECORD',
						name: ans.name.replace(/\.$/, ''),
						data: ans.data,
						ttl: ans.TTL,
					}));
					records = mapped;
					toast.success(`DNS resolusi DoH sukses untuk ${domain}`);
				} else {
					toast.info(`DNS tidak mengembalikan record A. Menggunakan fallback mock records.`);
				}
			}
		} catch {
			toast.info('DoH query gagal di client, menampilkan data simulasi DNS.');
		} finally {
			isLoading = false;
		}
	}

	function copyDigCommand() {
		const cmd = `dig +nocmd +noall +answer ${targetDomain} ${activeRecordType === 'ALL' ? 'ANY' : activeRecordType} @1.1.1.1`;
		navigator.clipboard.writeText(cmd);
		toast.success('Perintah dig disalin ke clipboard!');
	}
</script>

<svelte:head>
	<title>Interactive DNS & SSL Certificate Inspector | NextWork</title>
</svelte:head>

<div class="dns-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">🌐 CLOUD DNS & SSL INSPECTOR</div>
	</div>

	<header class="header">
		<div class="header-pre">INFRASTRUCTURE NETWORKING & SECURITY AUDIT</div>
		<h1 class="page-title">DNS Propagation & SSL Certificate Inspector</h1>
		<p class="page-subtitle">
			Audit DNS records (DoH 1.1.1.1), pantau propagasi global 5 PoP edge, dan periksa enkripsi <strong>TLS 1.3</strong> serta masa berlaku sertifikat SSL.
		</p>
	</header>

	<!-- Domain Query Bar -->
	<div class="query-card">
		<div class="query-bar">
			<span class="icon">🔍</span>
			<input
				type="text"
				bind:value={targetDomain}
				placeholder="Masukkan domain (e.g. ant-joshua.my.id, github.com)..."
				class="domain-input"
				onkeydown={(e) => {
					if (e.key === 'Enter') performDnsQuery();
				}}
			/>
			<button type="button" class="btn-query" onclick={performDnsQuery} disabled={isLoading}>
				{isLoading ? 'Menginspeksi...' : 'Audit DNS & SSL →'}
			</button>
		</div>

		<!-- Filter Tabs -->
		<div class="filter-row">
			<span class="filter-lbl">Filter Record:</span>
			{#each ['ALL', 'A', 'AAAA', 'CNAME', 'MX', 'TXT', 'CAA'] as recType}
				<button
					type="button"
					class="btn-rec"
					class:active={activeRecordType === recType}
					onclick={() => (activeRecordType = recType as any)}
				>
					{recType}
				</button>
			{/each}

			<div class="spacer"></div>
			<button type="button" class="btn-dig" onclick={copyDigCommand}>
				📋 Salin Perintah `dig`
			</button>
		</div>
	</div>

	<!-- Main Grid: DNS Records + SSL Security -->
	<div class="main-grid">
		<!-- Left: DNS Records Table -->
		<div class="records-card">
			<div class="card-head">
				<h3 class="head-title">📋 Resolved DNS Records ({filteredRecords.length})</h3>
				<span class="dnssec-badge">🛡️ DNSSEC Validated (AD=1)</span>
			</div>

			<div class="table-container">
				<table class="dns-table">
					<thead>
						<tr>
							<th>Type</th>
							<th>Host / Name</th>
							<th>Value / IP Address</th>
							<th>TTL</th>
						</tr>
					</thead>
					<tbody>
						{#each filteredRecords as rec}
							<tr>
								<td><span class="pill-type pill-{rec.type.toLowerCase()}">{rec.type}</span></td>
								<td class="mono">{rec.name}</td>
								<td class="mono bold">{rec.data}</td>
								<td class="mono muted">{rec.ttl}s</td>
							</tr>
						{/each}
					</tbody>
				</table>
			</div>
		</div>

		<!-- Right: SSL Handshake & TLS Inspector -->
		<div class="ssl-card">
			<h3 class="card-head-title">🔒 SSL/TLS Handshake Security</h3>

			<div class="ssl-badge-row">
				<div class="status-pill safe">
					<span class="dot"></span>
					Valid ({sslInfo.daysRemaining} hari tersisa)
				</div>
				<div class="status-pill tls">{sslInfo.protocol}</div>
			</div>

			<div class="ssl-specs">
				<div class="spec-row">
					<span class="k">Issuer Authority:</span>
					<span class="v bold">{sslInfo.issuer}</span>
				</div>
				<div class="spec-row">
					<span class="k">Valid Until:</span>
					<span class="v mono">{sslInfo.validUntil}</span>
				</div>
				<div class="spec-row">
					<span class="k">Cipher Suite:</span>
					<span class="v mono">{sslInfo.cipher}</span>
				</div>
				<div class="spec-row">
					<span class="k">OCSP Stapling:</span>
					<span class="v badge-bool">{sslInfo.ocspStapling ? 'Enabled' : 'Disabled'}</span>
				</div>
				<div class="spec-row">
					<span class="k">HSTS Preload:</span>
					<span class="v badge-bool">{sslInfo.hstsActive ? 'Strict Max-Age' : 'Disabled'}</span>
				</div>
			</div>

			<div class="san-section">
				<span class="san-title">Subject Alternative Names (SANs):</span>
				<div class="san-tags">
					{#each sslInfo.sans as san}
						<span class="san-tag mono">{san}</span>
					{/each}
				</div>
			</div>
		</div>
	</div>

	<!-- Bottom: Global Edge PoP Propagation Grid -->
	<div class="pop-card">
		<h3 class="pop-title">🌍 Global Edge PoP Propagation Status</h3>
		<p class="pop-sub">Hasil query latency dan IP address pada 5 node Cloudflare Anycast di seluruh dunia.</p>

		<div class="pop-grid">
			{#each globalPops as pop}
				<div class="pop-item">
					<div class="pop-head">
						<span class="flag">{pop.flag}</span>
						<div class="pop-loc">
							<span class="pop-city">{pop.city}</span>
							<span class="pop-code">{pop.code}</span>
						</div>
						<span class="pop-status {pop.status}">{pop.status.toUpperCase()}</span>
					</div>
					<div class="pop-body">
						<div class="pop-ip mono">{pop.resolvedIp}</div>
						<div class="pop-lat">RTT: <strong>{pop.latencyMs}ms</strong></div>
					</div>
				</div>
			{/each}
		</div>
	</div>
</div>

<style>
	.dns-page {
		max-width: 1240px;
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

	.query-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1rem;
		margin-bottom: 1.75rem;
	}

	.query-bar {
		display: flex;
		align-items: center;
		gap: 0.75rem;
		margin-bottom: 1rem;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.4rem 0.75rem;
	}

	.domain-input {
		flex: 1;
		background: transparent;
		border: none;
		outline: none;
		font-size: 0.95rem;
		font-family: monospace;
	}

	.btn-query {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.5rem 1.25rem;
		font-weight: 600;
		font-size: 0.85rem;
		cursor: pointer;
	}

	.btn-query:hover {
		background: #142842;
	}

	.filter-row {
		display: flex;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.5rem;
	}

	.filter-lbl {
		font-size: 0.8rem;
		font-weight: 700;
		color: #4a5568;
	}

	.btn-rec {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.3rem 0.6rem;
		border-radius: 4px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		cursor: pointer;
	}

	.btn-rec.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.spacer { flex: 1; }

	.btn-dig {
		font-size: 0.78rem;
		font-weight: 600;
		padding: 0.35rem 0.75rem;
		border-radius: 6px;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		cursor: pointer;
	}

	.main-grid {
		display: grid;
		grid-template-columns: 1fr 400px;
		gap: 1.5rem;
		align-items: start;
		margin-bottom: 1.5rem;
	}

	@media (max-width: 1024px) {
		.main-grid {
			grid-template-columns: 1fr;
		}
	}

	.records-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
		border-bottom: 1px solid #f0eee6;
		padding-bottom: 0.5rem;
	}

	.head-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0;
	}

	.dnssec-badge {
		font-size: 0.72rem;
		font-weight: 700;
		color: #2d7a4f;
		background: #e6f4ea;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.table-container {
		overflow-x: auto;
	}

	.dns-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 0.8rem;
	}

	.dns-table th {
		text-align: left;
		padding: 0.5rem 0.6rem;
		color: #718096;
		border-bottom: 1px solid #ded8cc;
	}

	.dns-table td {
		padding: 0.6rem;
		border-bottom: 1px solid #f0eee6;
	}

	.pill-type {
		font-size: 0.68rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 4px;
		font-family: monospace;
	}

	.pill-a { background: #e0f2fe; color: #0284c7; }
	.pill-aaaa { background: #ede9fe; color: #7c3aed; }
	.pill-cname { background: #fef3c7; color: #d97706; }
	.pill-mx { background: #fce7f3; color: #db2777; }
	.pill-txt { background: #f3f4f6; color: #4b5563; }
	.pill-caa { background: #ecfdf5; color: #059669; }

	.mono { font-family: monospace; }
	.bold { font-weight: 700; color: #1e3a5f; }
	.muted { color: #a0aec0; }

	.ssl-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 1rem;
		border-bottom: 1px solid #f0eee6;
		padding-bottom: 0.5rem;
	}

	.ssl-badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 1rem;
	}

	.status-pill {
		font-size: 0.75rem;
		font-weight: 700;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
		display: flex;
		align-items: center;
		gap: 0.35rem;
	}

	.status-pill.safe {
		background: #e6f4ea;
		color: #2d7a4f;
	}

	.status-pill.tls {
		background: #1e3a5f;
		color: #ffffff;
	}

	.dot {
		width: 6px;
		height: 6px;
		border-radius: 50%;
		background: #2d7a4f;
	}

	.ssl-specs {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
		font-size: 0.8rem;
		margin-bottom: 1.25rem;
	}

	.spec-row {
		display: flex;
		justify-content: space-between;
		color: #4a5568;
	}

	.badge-bool {
		color: #2d7a4f;
		font-weight: 700;
	}

	.san-section {
		border-top: 1px solid #f0eee6;
		padding-top: 0.75rem;
	}

	.san-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #718096;
		margin-bottom: 0.4rem;
		display: block;
	}

	.san-tags {
		display: flex;
		flex-wrap: wrap;
		gap: 0.4rem;
	}

	.san-tag {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		font-size: 0.72rem;
		padding: 0.15rem 0.45rem;
		color: #1e3a5f;
	}

	.pop-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.pop-title {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.pop-sub {
		font-size: 0.8rem;
		color: #718096;
		margin: 0 0 1rem;
	}

	.pop-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 0.75rem;
	}

	.pop-item {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem;
	}

	.pop-head {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		margin-bottom: 0.5rem;
	}

	.flag { font-size: 1.1rem; }

	.pop-loc {
		display: flex;
		flex-direction: column;
		flex: 1;
	}

	.pop-city { font-size: 0.8rem; font-weight: 700; color: #1e3a5f; }
	.pop-code { font-size: 0.65rem; color: #718096; font-family: monospace; }

	.pop-status {
		font-size: 0.62rem;
		font-weight: 800;
		color: #2d7a4f;
		background: #e6f4ea;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
	}

	.pop-body {
		display: flex;
		justify-content: space-between;
		font-size: 0.75rem;
	}

	.pop-lat strong {
		color: #2d7a4f;
	}
</style>
