<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ArchitectureNode {
		id: string;
		name: string;
		zone: 'internet' | 'dmz' | 'vpc' | 'enclave';
		type: 'client' | 'gateway' | 'service' | 'database' | 'external';
		description: string;
	}

	interface ThreatItem {
		id: string;
		category: 'S' | 'T' | 'R' | 'I' | 'D' | 'E';
		nodeId: string;
		title: string;
		description: string;
		owasp: string;
		cvss: number;
		severity: 'CRITICAL' | 'HIGH' | 'MEDIUM' | 'LOW';
		mitigation: string;
		status: 'OPEN' | 'MITIGATED' | 'ACCEPTED';
	}

	const STRIDE_NAMES: Record<string, { label: string; desc: string; color: string }> = {
		S: { label: 'Spoofing', desc: 'Impersonating an identity or credential', color: '#dc2626' },
		T: { label: 'Tampering', desc: 'Modifying data in transit or at rest', color: '#ea580c' },
		R: { label: 'Repudiation', desc: 'Denying having performed an action', color: '#d97706' },
		I: { label: 'Information Disclosure', desc: 'Exposing confidential data to unauthorized parties', color: '#2563eb' },
		D: { label: 'Denial of Service', desc: 'Exhausting resources or disrupting availability', color: '#7c3aed' },
		E: { label: 'Elevation of Privilege', desc: 'Gaining capabilities without proper authorization', color: '#be123c' }
	};

	const PRESETS = [
		{
			id: 'fintech-pci',
			title: 'Fintech Payment Gateway & Token Vault (PCI-DSS Enclave)',
			nodes: [
				{ id: 'n1', name: 'Mobile App / Browser', zone: 'internet', type: 'client', description: 'End-user client untrusted network' },
				{ id: 'n2', name: 'Cloudflare WAF / API Ingress', zone: 'dmz', type: 'gateway', description: 'TLS termination, rate limiting, DDoS filter' },
				{ id: 'n3', name: 'Payment Orchestrator Service', zone: 'vpc', type: 'service', description: 'Business logic, idempotent state machine' },
				{ id: 'n4', name: 'Card Tokenizer Enclave', zone: 'enclave', type: 'service', description: 'Isolated HSM/KMS token vault' },
				{ id: 'n5', name: 'Postgres Ledger (D1/RDS)', zone: 'vpc', type: 'database', description: 'ACID double-entry ledger database' },
				{ id: 'n6', name: 'External Visa/Mastercard Switch', zone: 'internet', type: 'external', description: 'Third-party banking API endpoint' }
			] as ArchitectureNode[],
			threats: [
				{
					id: 't1',
					category: 'S',
					nodeId: 'n2',
					title: 'JWT Token Forgery via Algorithm Switching (alg: "none")',
					description: 'Attacker strips JWT signature or switches header to HMAC with public key',
					owasp: 'A02:2021-Cryptographic Failures',
					cvss: 8.8,
					severity: 'HIGH',
					mitigation: 'Enforce strict whitelist of asymmetric signing algorithms (Ed25519/RS256) at WAF/Gateway layer.',
					status: 'OPEN'
				},
				{
					id: 't2',
					category: 'T',
					nodeId: 'n3',
					title: 'Negative Amount Parameter Tampering in Payment Payload',
					description: 'Malicious client passes negative transaction amount or decimal precision overflow to credit wallet',
					owasp: 'A04:2021-Insecure Design',
					cvss: 9.1,
					severity: 'CRITICAL',
					mitigation: 'Strict Zod integer-in-cents validation, server-side price recalculation, DB CHECK (amount > 0).',
					status: 'MITIGATED'
				},
				{
					id: 't3',
					category: 'R',
					nodeId: 'n5',
					title: 'Unsigned Audit Logs in Disputed Transactions',
					description: 'Admin or attacker tampers with ledger entries without cryptographic chain proof',
					owasp: 'A09:2021-Security Logging and Monitoring Failures',
					cvss: 6.5,
					severity: 'MEDIUM',
					mitigation: 'Append-only ledger with SHA-256 hash chaining (Merkle Tree / Cloudflare Keyless audit).',
					status: 'OPEN'
				},
				{
					id: 't4',
					category: 'I',
					nodeId: 'n4',
					title: 'PAN / CVV Data Leak via Debug Error Stack Traces',
					description: 'Unhanlded exception logs raw cardholder data to centralized log sink (Datadog/Sentry)',
					owasp: 'A01:2021-Broken Access Control',
					cvss: 7.5,
					severity: 'HIGH',
					mitigation: 'Zero-logging policy for raw card payloads; regex redactor middleware before logging.',
					status: 'MITIGATED'
				},
				{
					id: 't5',
					category: 'D',
					nodeId: 'n3',
					title: 'ReDoS via Unbounded Regex in Webhook Signature Header',
					description: 'Catastrophic backtracking freezes Node.js event loop causing 100% CPU lock',
					owasp: 'A05:2021-Security Misconfiguration',
					cvss: 7.5,
					severity: 'HIGH',
					mitigation: 'Use non-backtracking regex engines (RE2) and strict character limit on input strings.',
					status: 'OPEN'
				},
				{
					id: 't6',
					category: 'E',
					nodeId: 'n3',
					title: 'BOLA / IDOR on Account Statement Endpoint',
					description: 'Authenticated user swaps user_id param to view other merchants financial statements',
					owasp: 'A01:2021-Broken Access Control',
					cvss: 8.6,
					severity: 'HIGH',
					mitigation: 'Row-Level Security (RLS) and deriving tenant/user ID strictly from verified session claims.',
					status: 'OPEN'
				}
			] as ThreatItem[]
		},
		{
			id: 'saas-multi-tenant',
			title: 'Multi-Tenant SaaS with S3 Direct Upload & Webhooks',
			nodes: [
				{ id: 'm1', name: 'Browser Frontend', zone: 'internet', type: 'client', description: 'React/Svelte web client' },
				{ id: 'm2', name: 'API Gateway (Kong/Envoy)', zone: 'dmz', type: 'gateway', description: 'Rate limit, Auth validation' },
				{ id: 'm3', name: 'Core SaaS API', zone: 'vpc', type: 'service', description: 'Tenant-isolated multi-tenant core' },
				{ id: 'm4', name: 'Worker Queue (Kafka/Redis)', zone: 'vpc', type: 'service', description: 'Async background processing' },
				{ id: 'm5', name: 'Document Store (S3/R2)', zone: 'dmz', type: 'external', description: 'Pre-signed URL direct upload' },
				{ id: 'm6', name: 'Database Cluster (Postgres)', zone: 'enclave', type: 'database', description: 'Tenant partitioned relational data' }
			] as ArchitectureNode[],
			threats: [
				{
					id: 'tm1',
					category: 'T',
					nodeId: 'm5',
					title: 'Pre-Signed URL S3 Bucket Key Traversal',
					description: 'User generates pre-signed PUT with ../../tenant-b/private.pdf to overwrite other tenant files',
					owasp: 'A01:2021-Broken Access Control',
					cvss: 8.5,
					severity: 'HIGH',
					mitigation: 'Server enforces strict UUID-only file keys: tenant_{tenant_id}/{random_uuid}.ext.',
					status: 'MITIGATED'
				},
				{
					id: 'tm2',
					category: 'E',
					nodeId: 'm3',
					title: 'Cross-Tenant Data Exposure via Missing WHERE tenant_id',
					description: 'Developer forgets tenant filter in raw SQL query, returning all tenants data',
					owasp: 'A01:2021-Broken Access Control',
					cvss: 9.3,
					severity: 'CRITICAL',
					mitigation: 'PostgreSQL Row Level Security (RLS) with SET LOCAL app.current_tenant = user.tenant_id.',
					status: 'OPEN'
				},
				{
					id: 'tm3',
					category: 'D',
					nodeId: 'm4',
					title: 'Server-Side Request Forgery (SSRF) in Outgoing Webhook Engine',
					description: 'User sets webhook URL to http://169.254.169.254/latest/meta-data to steal cloud credentials',
					owasp: 'A10:2021-Server-Side Request Forgery',
					cvss: 9.1,
					severity: 'CRITICAL',
					mitigation: 'Private IP filter (block RFC 1918 / link-local metadata), DNS rebinding protection.',
					status: 'OPEN'
				}
			] as ThreatItem[]
		}
	];

	let activePresetIndex = $state(0);
	let activePreset = $derived(PRESETS[activePresetIndex]);

	let nodes = $state<ArchitectureNode[]>(JSON.parse(JSON.stringify(PRESETS[0].nodes)));
	let threats = $state<ThreatItem[]>(JSON.parse(JSON.stringify(PRESETS[0].threats)));

	let filterCategory = $state<string>('ALL');
	let filterZone = $state<string>('ALL');

	function loadPreset(idx: number) {
		activePresetIndex = idx;
		nodes = JSON.parse(JSON.stringify(PRESETS[idx].nodes));
		threats = JSON.parse(JSON.stringify(PRESETS[idx].threats));
		addToast(`Loaded threat model preset: ${PRESETS[idx].title}`, 'info');
	}

	function toggleStatus(threatId: string) {
		const t = threats.find(item => item.id === threatId);
		if (!t) return;
		if (t.status === 'OPEN') t.status = 'MITIGATED';
		else if (t.status === 'MITIGATED') t.status = 'ACCEPTED';
		else t.status = 'OPEN';
		addToast(`Status updated: ${t.status}`, 'info');
	}

	let filteredThreats = $derived.by(() => {
		return threats.filter(t => {
			if (filterCategory !== 'ALL' && t.category !== filterCategory) return false;
			if (filterZone !== 'ALL') {
				const n = nodes.find(item => item.id === t.nodeId);
				if (!n || n.zone !== filterZone) return false;
			}
			return true;
		});
	});

	let stats = $derived.by(() => {
		const total = threats.length;
		const open = threats.filter(t => t.status === 'OPEN').length;
		const mitigated = threats.filter(t => t.status === 'MITIGATED').length;
		const accepted = threats.filter(t => t.status === 'ACCEPTED').length;
		const critical = threats.filter(t => t.severity === 'CRITICAL' && t.status === 'OPEN').length;
		const high = threats.filter(t => t.severity === 'HIGH' && t.status === 'OPEN').length;
		const avgCvss = total > 0 ? (threats.reduce((acc, t) => acc + t.cvss, 0) / total).toFixed(1) : '0';
		const securityPostureScore = total > 0 ? Math.round(((mitigated + accepted * 0.5) / total) * 100) : 100;
		return { total, open, mitigated, accepted, critical, high, avgCvss, securityPostureScore };
	});

	function exportMarkdown() {
		const md = `# Security Architecture Review (SAR) — STRIDE Threat Model
**System**: ${activePreset.title}
**Date**: ${new Date().toISOString().split('T')[0]}
**Security Posture Score**: ${stats.securityPostureScore}%
**Total Threats**: ${stats.total} (${stats.mitigated} Mitigated, ${stats.open} Open, ${stats.accepted} Accepted)

---

## Architecture Components by Trust Boundary
${['internet', 'dmz', 'vpc', 'enclave'].map(z => `### Trust Zone: ${z.toUpperCase()}\n` + nodes.filter(n => n.zone === z).map(n => `- **${n.name}** (${n.type}): ${n.description}`).join('\n')).join('\n\n')}

---

## STRIDE Threat Matrix & Mitigations
| STRIDE | Component | Threat Title | Severity (CVSS) | OWASP | Status | Action / Mitigation |
|---|---|---|---|---|---|---|
${threats.map(t => {
	const n = nodes.find(item => item.id === t.nodeId)?.name || 'Unknown';
	return `| **${STRIDE_NAMES[t.category]?.label || t.category}** | ${n} | ${t.title} | ${t.severity} (${t.cvss}) | ${t.owasp} | **${t.status}** | ${t.mitigation} |`;
}).join('\n')}

---
*Generated by NextWork Security Architecture Studio*
`;
		navigator.clipboard.writeText(md);
		addToast('Laporan SAR Markdown berhasil disalin!', 'success');
	}
</script>

<svelte:head>
	<title>STRIDE Threat Modeling Studio | NextWork Engineering</title>
</svelte:head>

<div class="tool-page">
	<header class="tool-header">
		<div class="header-breadcrumb">
			<a href="/tracks" class="crumb-link">Career Tracks</a>
			<span class="crumb-sep">/</span>
			<a href="/tracks" class="crumb-link">Security & SRE</a>
			<span class="crumb-sep">/</span>
			<span class="crumb-current">STRIDE Threat Modeling Studio</span>
		</div>
		<div class="header-main">
			<div>
				<div class="badge-row">
					<span class="staff-badge mono">STAFF SECURITY ARCHITECT</span>
					<span class="version-tag mono">OWASP TOP 10 / STRIDE</span>
				</div>
				<h1 class="tool-title">STRIDE Threat Modeling & Risk Matrix</h1>
				<p class="tool-subtitle">
					Identifikasi ancaman arsitektural lintas Trust Boundaries, hitung kalkulasi risiko CVSS, dan susun mitigasi defensif sebelum code mendarat di production.
				</p>
			</div>
			<div class="header-actions">
				<button class="btn-action btn-export" onclick={exportMarkdown}>
					📋 Salin Laporan SAR (Markdown)
				</button>
			</div>
		</div>
	</header>

	<!-- Posture Summary Bar -->
	<section class="posture-bar">
		<div class="posture-card">
			<span class="card-lbl mono">SECURITY POSTURE SCORE</span>
			<div class="score-row">
				<strong class="score-num mono" class:text-green={stats.securityPostureScore >= 70} class:text-red={stats.securityPostureScore < 70}>
					{stats.securityPostureScore}%
				</strong>
				<span class="score-sub mono">
					{stats.securityPostureScore >= 70 ? 'STRONG DEFENSE' : 'ELEVATED RISK'}
				</span>
			</div>
		</div>

		<div class="posture-card">
			<span class="card-lbl mono">OPEN VULNERABILITIES</span>
			<div class="stat-counts">
				<span class="crit-pill mono">🔴 {stats.critical} Critical</span>
				<span class="high-pill mono">🟠 {stats.high} High</span>
				<span class="open-pill mono">Total: {stats.open} Open</span>
			</div>
		</div>

		<div class="posture-card">
			<span class="card-lbl mono">MITIGATED THREATS</span>
			<div class="stat-counts">
				<span class="mitigated-pill mono">✓ {stats.mitigated} Mitigated</span>
				<span class="accepted-pill mono">⚠️ {stats.accepted} Accepted Risk</span>
			</div>
		</div>

		<div class="posture-card">
			<span class="card-lbl mono">AVG CVSS v3.1</span>
			<div class="score-row">
				<strong class="score-num mono">{stats.avgCvss}</strong>
				<span class="score-sub mono">/ 10.0 BASE SCORE</span>
			</div>
		</div>
	</section>

	<!-- Scenario Preset Row -->
	<section class="preset-section">
		<span class="preset-label mono">PILIH ARSITEKTUR SISTEM:</span>
		{#each PRESETS as p, idx}
			<button
				type="button"
				class="btn-preset-chip mono"
				class:active={activePresetIndex === idx}
				onclick={() => loadPreset(idx)}
			>
				{p.title}
			</button>
		{/each}
	</section>

	<div class="main-layout">
		<!-- Left: Trust Boundaries & Components -->
		<aside class="sidebar-zones">
			<div class="zone-header">
				<h3 class="zone-title mono">TRUST BOUNDARIES ({nodes.length} COMPONENTS)</h3>
				<span class="zone-desc">Komponen dikelompokkan berdasarkan zona isolasi jaringan.</span>
			</div>

			<div class="zone-list">
				{#each ['internet', 'dmz', 'vpc', 'enclave'] as zoneKey}
					{@const zoneNodes = nodes.filter(n => n.zone === zoneKey)}
					<div class="zone-group zone-{zoneKey}">
						<div class="zone-pill-head mono">
							<span class="zone-dot"></span>
							{zoneKey.toUpperCase()} ZONE ({zoneNodes.length})
						</div>
						<div class="nodes-container">
							{#each zoneNodes as node}
								<div class="node-box">
									<div class="node-top">
										<strong class="node-name">{node.name}</strong>
										<span class="node-type mono">{node.type}</span>
									</div>
									<p class="node-desc">{node.description}</p>
									<div class="node-threat-count mono">
										{threats.filter(t => t.nodeId === node.id).length} Threats Mapped
									</div>
								</div>
							{/each}
						</div>
					</div>
				{/each}
			</div>
		</aside>

		<!-- Right: STRIDE Threat Matrix -->
		<main class="threats-matrix">
			<div class="matrix-filter-bar">
				<div class="filter-group">
					<span class="filter-label mono">STRIDE:</span>
					<button class="btn-filter-pill mono" class:active={filterCategory === 'ALL'} onclick={() => (filterCategory = 'ALL')}>SEMUA</button>
					{#each Object.entries(STRIDE_NAMES) as [catKey, catInfo]}
						<button class="btn-filter-pill mono" class:active={filterCategory === catKey} onclick={() => (filterCategory = catKey)}>
							{catKey} - {catInfo.label}
						</button>
					{/each}
				</div>

				<div class="filter-group">
					<span class="filter-label mono">ZONA:</span>
					<button class="btn-filter-pill mono" class:active={filterZone === 'ALL'} onclick={() => (filterZone = 'ALL')}>SEMUA</button>
					{#each ['internet', 'dmz', 'vpc', 'enclave'] as z}
						<button class="btn-filter-pill mono" class:active={filterZone === z} onclick={() => (filterZone = z)}>
							{z.toUpperCase()}
						</button>
					{/each}
				</div>
			</div>

			<div class="threats-list">
				{#each filteredThreats as threat (threat.id)}
					{@const node = nodes.find(n => n.id === threat.nodeId)}
					<article class="threat-card threat-{threat.status.toLowerCase()}">
						<div class="threat-top">
							<div class="cat-badge-col">
								<span class="stride-badge mono" style="background: {STRIDE_NAMES[threat.category]?.color || '#1e3a5f'}">
									{threat.category} · {STRIDE_NAMES[threat.category]?.label}
								</span>
								<span class="severity-badge mono sev-{threat.severity.toLowerCase()}">
									{threat.severity} (CVSS {threat.cvss})
								</span>
							</div>

							<div class="threat-meta-right">
								<span class="component-ref mono">📍 {node?.name} [{node?.zone.toUpperCase()}]</span>
								<button
									type="button"
									class="status-toggle-btn mono status-{threat.status.toLowerCase()}"
									onclick={() => toggleStatus(threat.id)}
								>
									{threat.status === 'MITIGATED' ? '✓ MITIGATED' : threat.status === 'ACCEPTED' ? '⚠️ RISK ACCEPTED' : '🔴 OPEN (KLIK UNTUK RESOLVE)'}
								</button>
							</div>
						</div>

						<h3 class="threat-title">{threat.title}</h3>
						<p class="threat-desc">{threat.description}</p>

						<div class="threat-owasp-box">
							<span class="owasp-tag mono">OWASP TOP 10 REF:</span>
							<span class="owasp-val">{threat.owasp}</span>
						</div>

						<div class="mitigation-box">
							<div class="mitigation-label mono">DEFENSIVE MITIGATION PATTERN:</div>
							<p class="mitigation-text">{threat.mitigation}</p>
						</div>
					</article>
				{/each}
			</div>
		</main>
	</div>
</div>

<style>
	.tool-page {
		max-width: 1400px;
		margin: 0 auto;
		padding: 2rem 1.5rem 4rem;
		background: #f8f6f1;
		min-height: 100vh;
		font-family: 'Inter', -apple-system, sans-serif;
		color: #1e3a5f;
	}

	.mono {
		font-family: 'SF Mono', Monaco, Consolas, monospace;
	}

	.tool-header {
		margin-bottom: 2rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
	}

	.header-breadcrumb {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.8rem;
		margin-bottom: 1rem;
		color: #64748b;
	}

	.crumb-link {
		color: #64748b;
		text-decoration: none;
	}
	.crumb-link:hover {
		color: #1e3a5f;
		text-decoration: underline;
	}
	.crumb-sep {
		color: #94a3b8;
	}
	.crumb-current {
		font-weight: 600;
		color: #1e3a5f;
	}

	.header-main {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		flex-wrap: wrap;
	}

	.badge-row {
		display: flex;
		gap: 0.5rem;
		margin-bottom: 0.5rem;
	}

	.staff-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
		letter-spacing: 0.05em;
	}

	.version-tag {
		font-size: 0.68rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.tool-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0.2rem 0 0.5rem 0;
	}

	.tool-subtitle {
		font-size: 0.95rem;
		color: #475569;
		max-width: 820px;
		line-height: 1.5;
		margin: 0;
	}

	.btn-action {
		font-size: 0.82rem;
		font-weight: 700;
		padding: 0.6rem 1.2rem;
		border-radius: 4px;
		cursor: pointer;
		display: inline-flex;
		align-items: center;
		gap: 0.5rem;
	}

	.btn-export {
		background: #ffffff;
		color: #1e3a5f;
		border: 1px solid #1e3a5f;
	}
	.btn-export:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	/* Posture Summary Bar */
	.posture-bar {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.posture-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem 1.2rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.card-lbl {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
		letter-spacing: 0.04em;
	}

	.score-row {
		display: flex;
		align-items: baseline;
		gap: 0.6rem;
	}

	.score-num {
		font-size: 1.8rem;
		font-weight: 900;
	}

	.score-sub {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.text-green { color: #2d7a4f; }
	.text-red { color: #dc2626; }

	.stat-counts {
		display: flex;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.crit-pill {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #991b1b;
		font-size: 0.72rem;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		font-weight: 700;
	}

	.high-pill {
		background: #fff7ed;
		border: 1px solid #fed7aa;
		color: #c2410c;
		font-size: 0.72rem;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		font-weight: 700;
	}

	.open-pill {
		background: #f1f5f9;
		border: 1px solid #cbd5e1;
		color: #334155;
		font-size: 0.72rem;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		font-weight: 700;
	}

	.mitigated-pill {
		background: #f0fdf4;
		border: 1px solid #bbf7d0;
		color: #166534;
		font-size: 0.72rem;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		font-weight: 700;
	}

	.accepted-pill {
		background: #fefce8;
		border: 1px solid #fef08a;
		color: #854d0e;
		font-size: 0.72rem;
		padding: 0.2rem 0.45rem;
		border-radius: 3px;
		font-weight: 700;
	}

	/* Preset Selector */
	.preset-section {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.preset-label {
		font-size: 0.72rem;
		font-weight: 800;
		color: #64748b;
	}

	.btn-preset-chip {
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.75rem;
		padding: 0.35rem 0.8rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-preset-chip.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	/* Main Split Layout */
	.main-layout {
		display: grid;
		grid-template-columns: 340px 1fr;
		gap: 1.5rem;
		align-items: start;
	}

	/* Left Sidebar: Trust Boundaries */
	.sidebar-zones {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.zone-header {
		margin-bottom: 1rem;
		padding-bottom: 0.8rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.zone-title {
		font-size: 0.78rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.zone-desc {
		font-size: 0.72rem;
		color: #64748b;
	}

	.zone-list {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.zone-group {
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.8rem;
	}

	.zone-internet { border-left: 4px solid #ef4444; }
	.zone-dmz { border-left: 4px solid #f59e0b; }
	.zone-vpc { border-left: 4px solid #3b82f6; }
	.zone-enclave { border-left: 4px solid #10b981; }

	.zone-pill-head {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.6rem;
		display: flex;
		align-items: center;
		gap: 0.4rem;
	}

	.zone-dot {
		width: 8px;
		height: 8px;
		border-radius: 50%;
		background: #1e3a5f;
	}

	.nodes-container {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.node-box {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.5rem 0.6rem;
	}

	.node-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 0.4rem;
	}

	.node-name {
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.node-type {
		font-size: 0.65rem;
		background: #e2e8f0;
		padding: 0.1rem 0.35rem;
		border-radius: 3px;
		color: #475569;
	}

	.node-desc {
		font-size: 0.7rem;
		color: #64748b;
		margin: 0.2rem 0;
	}

	.node-threat-count {
		font-size: 0.68rem;
		font-weight: 700;
		color: #dc2626;
	}

	/* Right: Matrix */
	.threats-matrix {
		display: flex;
		flex-direction: column;
		gap: 1.25rem;
	}

	.matrix-filter-bar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.filter-group {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		flex-wrap: wrap;
	}

	.filter-label {
		font-size: 0.7rem;
		font-weight: 800;
		color: #64748b;
		min-width: 60px;
	}

	.btn-filter-pill {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		color: #334155;
		font-size: 0.72rem;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
		cursor: pointer;
	}
	.btn-filter-pill.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
		font-weight: 700;
	}

	.threats-list {
		display: flex;
		flex-direction: column;
		gap: 1rem;
	}

	.threat-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.threat-card.threat-mitigated {
		border-left: 4px solid #2d7a4f;
		opacity: 0.85;
	}
	.threat-card.threat-open {
		border-left: 4px solid #dc2626;
	}
	.threat-card.threat-accepted {
		border-left: 4px solid #d97706;
	}

	.threat-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		flex-wrap: wrap;
		gap: 0.8rem;
	}

	.cat-badge-col {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.stride-badge {
		color: #ffffff;
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.25rem 0.55rem;
		border-radius: 3px;
		letter-spacing: 0.03em;
	}

	.severity-badge {
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
	}

	.sev-critical { background: #fef2f2; color: #991b1b; border: 1px solid #fecaca; }
	.sev-high { background: #fff7ed; color: #c2410c; border: 1px solid #fed7aa; }
	.sev-medium { background: #fefce8; color: #854d0e; border: 1px solid #fef08a; }
	.sev-low { background: #f0fdf4; color: #166534; border: 1px solid #bbf7d0; }

	.threat-meta-right {
		display: flex;
		align-items: center;
		gap: 0.6rem;
		flex-wrap: wrap;
	}

	.component-ref {
		font-size: 0.72rem;
		color: #64748b;
		background: #f1f5f9;
		padding: 0.2rem 0.5rem;
		border-radius: 3px;
	}

	.status-toggle-btn {
		font-size: 0.72rem;
		font-weight: 800;
		padding: 0.3rem 0.65rem;
		border-radius: 3px;
		cursor: pointer;
		border: 1px solid transparent;
	}

	.status-open {
		background: #fee2e2;
		color: #991b1b;
		border-color: #fca5a5;
	}
	.status-mitigated {
		background: #dcfce7;
		color: #166534;
		border-color: #86efac;
	}
	.status-accepted {
		background: #fef9c3;
		color: #854d0e;
		border-color: #fde047;
	}

	.threat-title {
		font-size: 1.05rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.threat-desc {
		font-size: 0.85rem;
		color: #475569;
		line-height: 1.45;
		margin: 0;
	}

	.threat-owasp-box {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.4rem 0.6rem;
	}

	.owasp-tag {
		font-size: 0.68rem;
		font-weight: 800;
		color: #64748b;
	}

	.owasp-val {
		font-size: 0.78rem;
		font-weight: 600;
		color: #1e3a5f;
	}

	.mitigation-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-left: 3px solid #1e3a5f;
		border-radius: 4px;
		padding: 0.6rem 0.8rem;
	}

	.mitigation-label {
		font-size: 0.68rem;
		font-weight: 800;
		color: #1e3a5f;
		margin-bottom: 0.2rem;
	}

	.mitigation-text {
		font-size: 0.82rem;
		color: #1e3a5f;
		margin: 0;
		line-height: 1.4;
	}

	@media (max-width: 1024px) {
		.main-layout {
			grid-template-columns: 1fr;
		}
		.posture-bar {
			grid-template-columns: 1fr 1fr;
		}
	}

	@media (max-width: 640px) {
		.posture-bar {
			grid-template-columns: 1fr;
		}
	}
</style>
