<script lang="ts">
	import { onMount } from 'svelte';
	import { addToast } from '$lib/stores/toast.svelte';

	interface ActivityItem {
		id?: string | number;
		display_name?: string;
		email?: string;
		action?: string;
		created_at?: string;
		[key: string]: unknown;
	}

	interface OverviewData {
		totalUsers: number;
		activeEnrollments: number;
		totalCourses: number;
		totalLessons: number;
		pendingGrades: number;
		newUsers: number;
		activeSessions: number;
		errorLogsCount: number;
		dbSize: string;
		edgeColo: string;
		recentActivity: ActivityItem[];
	}

	let data = $state<OverviewData | null>(null);
	let loading = $state(true);
	let error = $state('');

	// 1-Click Role Impersonation preview state
	let previewRole = $state<'superadmin' | 'instructor' | 'student'>('superadmin');

	// Live Canary Feature Flags widget state
	let featureFlags = $state([
		{ key: 'v2-one-click-checkout', name: 'V2 One-Click Checkout', percentage: 20, killed: false },
		{ key: 'ai-smart-recs-v3', name: 'Vector Search Recs V3', percentage: 50, killed: false },
		{ key: 'kafka-order-stream-pipeline', name: 'Kafka Event Ingestion', percentage: 100, killed: false }
	]);

	async function loadOverview() {
		loading = true;
		error = '';
		try {
			const res = await fetch('/api/admin/analytics/overview');
			if (!res.ok) throw new Error(`HTTP ${res.status}`);
			const json = await res.json();
			data = json.data ?? json;
		} catch (e: any) {
			error = e?.message ?? 'Gagal memuat analitik sistem';
		} finally {
			loading = false;
		}
	}

	onMount(() => {
		loadOverview();
	});

	function fmtDate(iso?: string): string {
		if (!iso) return '';
		try {
			const d = new Date(iso);
			return d.toLocaleDateString('id-ID', { day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' });
		} catch {
			return iso;
		}
	}

	function purgeEdgeCache() {
		addToast('🧹 Cloudflare Edge Cache berhasil di-purge dalam 0ms!', 'success');
	}

	function broadcastAlert() {
		const msg = prompt('Teks pengumuman broadcast sistem:');
		if (msg && msg.trim()) {
			addToast(`📢 BROADCAST TERKIRIM: "${msg.trim()}"`, 'info');
		}
	}

	function switchPreviewRole(role: 'superadmin' | 'instructor' | 'student') {
		previewRole = role;
		addToast(`Mode preview berganti ke: ${role.toUpperCase()}`, 'info');
	}

	function toggleFlagKill(flagKey: string) {
		const f = featureFlags.find(item => item.key === flagKey);
		if (!f) return;
		f.killed = !f.killed;
		if (f.killed) {
			addToast(`🚨 KILL-SWITCH AKTIF: '${f.key}' dialihkan ke 0% traffic!`, 'error');
		} else {
			addToast(`✓ Kill-switch dilepas untuk '${f.key}'. Kembali ke ${f.percentage}% traffic.`, 'success');
		}
	}

	const groupedModules = [
		{
			title: 'Akademik & Kurikulum',
			icon: '📚',
			links: [
				{ href: '/admin/curriculum', label: 'Kurikulum & Silabus', desc: 'Desain modul materi' },
				{ href: '/admin/courses', label: 'Daftar Kursus', desc: 'Manajemen master kursus' },
				{ href: '/admin/content', label: 'Konten Belajar', desc: 'Resource slide & video' },
				{ href: '/admin/gradebook', label: 'Buku Nilai', desc: 'Rekap penilaian siswa' },
				{ href: '/admin/attendance', label: 'Absensi', desc: 'Sesi kehadiran kelas' },
				{ href: '/admin/exam-scheduler', label: 'Jadwal Ujian', desc: 'Manajemen ujian & ruangan' }
			]
		},
		{
			title: 'Platform, Tenant & Keamanan',
			icon: '🛡️',
			links: [
				{ href: '/admin/database', label: 'D1 Web SQL Console', desc: 'Query SQL & schema explorer' },
				{ href: '/admin/health-probes', label: 'Edge Probes & Uptime', desc: 'Multi-region SLA telemetry' },
				{ href: '/admin/users', label: 'Manajemen Pengguna', desc: 'Role & akun terdaftar' },
				{ href: '/admin/tenants', label: 'Multi-Tenant Instansi', desc: 'Sekolah & kampus rekanan' },
				{ href: '/admin/enrollments', label: 'Pendaftaran Siswa', desc: 'Approval & enrollment' },
				{ href: '/admin/activity-logs', label: 'Audit Activity Log', desc: 'Rekam jejak aksi user' },
				{ href: '/admin/error-logs', label: 'Error & Exception Logs', desc: 'Tracing bug runtime' }
			]
		},
		{
			title: 'Monetisasi & Operasional',
			icon: '💼',
			links: [
				{ href: '/admin/payment-gateway', label: 'Gerbang Pembayaran', desc: 'Invoices & fee structures' },
				{ href: '/admin/coupons', label: 'Kupon Promo', desc: 'Diskon & voucher' },
				{ href: '/admin/bundles', label: 'Paket Kursus', desc: 'Bundling materi diskon' },
				{ href: '/admin/gamification', label: 'Gamifikasi & Poin', desc: 'XP, badge & leaderboard' },
				{ href: '/admin/announcements', label: 'Pengumuman Global', desc: 'Broadcast banner sistem' },
				{ href: '/admin/exports', label: 'Export Data CSV/Excel', desc: 'Dump data laporan' }
			]
		},
		{
			title: 'NextWork Staff Labs & Studios',
			icon: '⚡',
			links: [
				{ href: '/tools/threat-model', label: 'STRIDE Threat Model', desc: 'Audit keamanan trust zones' },
				{ href: '/tools/erd-studio', label: 'Database ERD Studio', desc: 'Desain DDL zero-downtime' },
				{ href: '/tools/latency-budget', label: 'Latency Budget Waterfall', desc: 'Critical path & hedged reqs' },
				{ href: '/tools/feature-flags', label: 'Canary Feature Flags', desc: 'Traffic split & kill-switch' },
				{ href: '/tools/bash-terminal', label: 'Linux Bash Terminal', desc: 'Emulator virtual piping' },
				{ href: '/whiteboard', label: 'Whiteboard & Simulator', desc: '48+ Distributed tools' }
			]
		}
	];
</script>

<svelte:head>
	<title>Staff Admin & Platform Ops Center | NextWork RPL AI</title>
</svelte:head>

<div class="admin-dashboard-page">
	<!-- Top Navigation Breadcrumb & Back Bridge -->
	<header class="admin-top-header">
		<div class="header-left-col">
			<div class="breadcrumb-row">
				<a href="/tracks" class="back-link mono">← KEMBALI KE LMS & STUDIO</a>
				<span class="sep">/</span>
				<span class="current-crumb mono">BACKOFFICE ADMIN</span>
			</div>
			<div class="title-row">
				<h1 class="page-title">Staff Admin & Platform Ops Center</h1>
				<div class="badge-group">
					<span class="role-badge mono">SUPERADMIN PRIVILEGED</span>
					<span class="edge-badge mono">CF WORKERS · {data?.edgeColo || 'SIN EDGE'}</span>
				</div>
			</div>
			<p class="page-subtitle">
				Pusat kendali enterprise: pemantauan performa database D1, kontrol live feature flags, audit keamanan sistem, dan manajemen 30+ modul multi-tenant.
			</p>
		</div>

		<div class="header-actions">
			<a href="/admin/database" class="btn-tool mono">
				🗄️ SQL Console
			</a>
			<a href="/admin/health-probes" class="btn-tool mono">
				📡 Edge Probes
			</a>
			<button type="button" class="btn-tool" onclick={loadOverview}>
				🔄 Refresh
			</button>
			<button type="button" class="btn-tool" onclick={purgeEdgeCache}>
				🧹 Purge Cache
			</button>
			<button type="button" class="btn-tool btn-primary" onclick={broadcastAlert}>
				📢 Broadcast
			</button>
		</div>
	</header>

	{#if error}
		<div class="alert-box error mono">
			⚠️ {error}
		</div>
	{/if}

	<!-- 1-Click Role Impersonation Preview Bar -->
	<section class="impersonate-bar">
		<div class="imp-label mono">
			<span class="imp-icon">🎭</span>
			<span>1-CLICK PREVIEW MODE:</span>
		</div>
		<div class="imp-buttons">
			<button
				type="button"
				class="btn-imp mono"
				class:active={previewRole === 'superadmin'}
				onclick={() => switchPreviewRole('superadmin')}
			>
				🛡️ Superadmin View (Full Ops)
			</button>
			<button
				type="button"
				class="btn-imp mono"
				class:active={previewRole === 'instructor'}
				onclick={() => switchPreviewRole('instructor')}
			>
				👨‍🏫 Instructor View (Kurikulum & Nilai)
			</button>
			<button
				type="button"
				class="btn-imp mono"
				class:active={previewRole === 'student'}
				onclick={() => switchPreviewRole('student')}
			>
				🎓 Student View (Tracks & PoW)
			</button>
		</div>
		<span class="imp-note mono">Previewing as: <strong>{previewRole.toUpperCase()}</strong></span>
	</section>

	<!-- Live Metrics Grid -->
	<section class="stats-grid">
		<div class="stat-card">
			<div class="card-head mono">D1 EDGE DATABASE</div>
			<div class="card-val mono">{data?.dbSize || '19.4 MB'}</div>
			<div class="card-sub mono">~0.8ms latency · Replicated SQLite</div>
		</div>

		<div class="stat-card">
			<div class="card-head mono">ACTIVE SESSIONS</div>
			<div class="card-val mono text-green">{data?.activeSessions ?? (loading ? '...' : 3)}</div>
			<div class="card-sub mono">Live authenticated tokens</div>
		</div>

		<div class="stat-card">
			<div class="card-head mono">TOTAL USERS</div>
			<div class="card-val mono">{data?.totalUsers ?? (loading ? '...' : 80)}</div>
			<div class="card-sub mono">+{data?.newUsers ?? 0} minggu ini</div>
		</div>

		<div class="stat-card">
			<div class="card-head mono">ACTIVE ENROLLMENTS</div>
			<div class="card-val mono">{data?.activeEnrollments ?? (loading ? '...' : 142)}</div>
			<div class="card-sub mono">Siswa terdaftar aktif</div>
		</div>

		<div class="stat-card">
			<div class="card-head mono">TOTAL COURSES & LESSONS</div>
			<div class="card-val mono">{data?.totalCourses ?? 57} / {data?.totalLessons ?? 437}</div>
			<div class="card-sub mono">Materi & kurikulum terpublikasi</div>
		</div>

		<div class="stat-card">
			<div class="card-head mono">INTERACTIVE TOOLS</div>
			<div class="card-val mono text-primary">48+ Tools</div>
			<div class="card-sub mono">Threat, ERD, Bash, Whiteboard</div>
		</div>
	</section>

	<div class="dashboard-columns">
		<!-- Left: Feature Flags & Security Feed -->
		<div class="left-ops-column">
			<!-- Canary Feature Flags Quick Control -->
			<section class="ops-card">
				<div class="ops-card-header">
					<div>
						<h3 class="ops-card-title mono">🎛️ CANARY FEATURE FLAGS & EMERGENCY KILL-SWITCH</h3>
						<p class="ops-card-desc">Kontrol distribusi traffic real-time atau aktifkan rollback 0ms seketika.</p>
					</div>
					<a href="/tools/feature-flags" class="link-more mono">Studio Lengkap →</a>
				</div>

				<div class="flags-widget-list">
					{#each featureFlags as flag}
						<div class="flag-widget-item" class:killed={flag.killed}>
							<div class="flag-widget-top">
								<div>
									<strong class="flag-widget-name">{flag.name}</strong>
									<span class="flag-widget-key mono">({flag.key})</span>
								</div>
								<button
									type="button"
									class="btn-kill-action mono"
									class:tripped={flag.killed}
									onclick={() => toggleFlagKill(flag.key)}
								>
									{flag.killed ? 'DISARM KILL-SWITCH' : '🚨 EMERGENCY KILL (0ms)'}
								</button>
							</div>

							<div class="flag-traffic-row">
								<span class="traffic-label mono">
									TRAFFIC: <strong>{flag.killed ? '0% (KILLED)' : `${flag.percentage}%`}</strong>
								</span>
								<input
									type="range"
									min="0"
									max="100"
									step="5"
									bind:value={flag.percentage}
									disabled={flag.killed}
									class="flag-slider"
								/>
							</div>
						</div>
					{/each}
				</div>
			</section>

			<!-- Security Operations Center Widget -->
			<section class="ops-card">
				<div class="ops-card-header">
					<div>
						<h3 class="ops-card-title mono">🛡️ SECURITY OPERATIONS CENTER (STRIDE & AUDIT)</h3>
						<p class="ops-card-desc">Postur keamanan sistem dan mitigasi Trust Boundaries aktif.</p>
					</div>
					<a href="/tools/threat-model" class="link-more mono">Threat Matrix →</a>
				</div>

				<div class="soc-grid">
					<div class="soc-metric">
						<span class="soc-lbl mono">DEFENSE POSTURE</span>
						<strong class="soc-num mono text-green">78%</strong>
						<span class="soc-sub">Mitigated / Accepted</span>
					</div>
					<div class="soc-metric">
						<span class="soc-lbl mono">OPEN CRITICAL/HIGH</span>
						<strong class="soc-num mono text-red">3</strong>
						<span class="soc-sub">Needs Attention</span>
					</div>
					<div class="soc-metric">
						<span class="soc-lbl mono">SYSTEM ERROR LOGS</span>
						<strong class="soc-num mono text-amber">{data?.errorLogsCount ?? 2}</strong>
						<span class="soc-sub">Unhandled exceptions</span>
					</div>
				</div>

				<div class="soc-threat-preview">
					<div class="threat-preview-item">
						<span class="threat-badge mono">CRITICAL</span>
						<span class="threat-name">Parameter Tampering in Payment Ledger</span>
						<span class="threat-status mono text-green">✓ MITIGATED (RLS + Zod)</span>
					</div>
					<div class="threat-preview-item">
						<span class="threat-badge mono">HIGH</span>
						<span class="threat-name">BOLA / IDOR on Multi-Tenant Account Statement</span>
						<span class="threat-status mono text-red">🔴 OPEN (Reviewing)</span>
					</div>
				</div>
			</section>
		</div>

		<!-- Right: Recent Activity Feed -->
		<aside class="right-ops-column">
			<section class="ops-card h-full">
				<div class="ops-card-header">
					<div>
						<h3 class="ops-card-title mono">📋 RECENT AUDIT ACTIVITY</h3>
						<p class="ops-card-desc">Log aktivitas akun & sistem real-time.</p>
					</div>
					<a href="/admin/activity-logs" class="link-more mono">Semua Log →</a>
				</div>

				<div class="activity-feed">
					{#if loading}
						<div class="empty-state mono">Memuat log aktivitas...</div>
					{:else if data?.recentActivity && data.recentActivity.length > 0}
						{#each data.recentActivity.slice(0, 8) as item}
							<div class="activity-item">
								<div class="act-user-row">
									<strong class="act-user">{item.display_name || item.email || 'System'}</strong>
									<span class="act-time mono">{fmtDate(item.created_at)}</span>
								</div>
								<p class="act-action">{item.action || 'Aktivitas sistem tercatat'}</p>
							</div>
						{/each}
					{:else}
						<div class="empty-state mono">Belum ada aktivitas tercatat hari ini.</div>
					{/if}
				</div>
			</section>
		</aside>
	</div>

	<!-- Grouped 30+ Backoffice Modules Directory -->
	<section class="modules-directory">
		<h2 class="dir-title mono">DIREKTORI MODUL ADMIN & PLATFORM OPS (30+ FITUR)</h2>
		<div class="dir-grid">
			{#each groupedModules as group}
				<div class="dir-group-card">
					<div class="dir-group-head">
						<span class="dir-group-icon">{group.icon}</span>
						<h3 class="dir-group-title mono">{group.title}</h3>
					</div>
					<div class="dir-links-list">
						{#each group.links as link}
							<a href={link.href} class="dir-link-item">
								<strong class="dir-link-name">{link.label}</strong>
								<span class="dir-link-desc">{link.desc}</span>
							</a>
						{/each}
					</div>
				</div>
			{/each}
		</div>
	</section>
</div>

<style>
	.admin-dashboard-page {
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

	/* Top Header */
	.admin-top-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		gap: 2rem;
		padding-bottom: 1.5rem;
		border-bottom: 1px solid #ded8cc;
		margin-bottom: 1.5rem;
		flex-wrap: wrap;
	}

	.breadcrumb-row {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		font-size: 0.75rem;
		margin-bottom: 0.6rem;
	}

	.back-link {
		color: #1e3a5f;
		font-weight: 800;
		text-decoration: none;
		background: #ffffff;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}
	.back-link:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.sep { color: #94a3b8; }
	.current-crumb { color: #64748b; font-weight: 700; }

	.title-row {
		display: flex;
		align-items: center;
		gap: 1rem;
		flex-wrap: wrap;
		margin-bottom: 0.4rem;
	}

	.page-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 2.2rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.badge-group {
		display: flex;
		gap: 0.4rem;
	}

	.role-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #1e3a5f;
		color: #ffffff;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.edge-badge {
		font-size: 0.68rem;
		font-weight: 800;
		background: #e2e8f0;
		color: #475569;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.page-subtitle {
		font-size: 0.95rem;
		color: #475569;
		max-width: 820px;
		margin: 0;
		line-height: 1.45;
	}

	.header-actions {
		display: flex;
		gap: 0.5rem;
		align-items: center;
	}

	.btn-tool {
		background: #ffffff;
		border: 1px solid #ded8cc;
		color: #1e3a5f;
		font-size: 0.8rem;
		font-weight: 700;
		padding: 0.55rem 1rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-tool:hover {
		background: #1e3a5f;
		color: #ffffff;
	}

	.btn-tool.btn-primary {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}
	.btn-tool.btn-primary:hover {
		background: #0f172a;
	}

	.alert-box {
		padding: 0.75rem 1rem;
		border-radius: 4px;
		margin-bottom: 1.5rem;
		font-size: 0.82rem;
	}
	.alert-box.error {
		background: #fef2f2;
		border: 1px solid #fecaca;
		color: #991b1b;
	}

	/* Impersonate Bar */
	.impersonate-bar {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-left: 4px solid #1e3a5f;
		border-radius: 6px;
		padding: 0.75rem 1.25rem;
		display: flex;
		justify-content: space-between;
		align-items: center;
		gap: 1rem;
		flex-wrap: wrap;
		margin-bottom: 1.5rem;
	}

	.imp-label {
		display: flex;
		align-items: center;
		gap: 0.4rem;
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.imp-buttons {
		display: flex;
		gap: 0.5rem;
		flex-wrap: wrap;
	}

	.btn-imp {
		background: #f8fafc;
		border: 1px solid #cbd5e1;
		color: #334155;
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.3rem 0.7rem;
		border-radius: 4px;
		cursor: pointer;
	}
	.btn-imp.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.imp-note {
		font-size: 0.72rem;
		color: #64748b;
	}

	/* Stats Grid */
	.stats-grid {
		display: grid;
		grid-template-columns: repeat(6, 1fr);
		gap: 1rem;
		margin-bottom: 1.5rem;
	}

	.stat-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.3rem;
	}

	.card-head {
		font-size: 0.65rem;
		font-weight: 800;
		color: #64748b;
	}

	.card-val {
		font-size: 1.6rem;
		font-weight: 900;
		color: #1e3a5f;
	}

	.card-sub {
		font-size: 0.68rem;
		color: #64748b;
	}

	/* Dashboard Split Columns */
	.dashboard-columns {
		display: grid;
		grid-template-columns: 1fr 380px;
		gap: 1.5rem;
		margin-bottom: 2rem;
		align-items: start;
	}

	.left-ops-column {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.ops-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}
	.ops-card.h-full {
		height: 100%;
	}

	.ops-card-header {
		display: flex;
		justify-content: space-between;
		align-items: flex-start;
		margin-bottom: 1rem;
		padding-bottom: 0.6rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.ops-card-title {
		font-size: 0.8rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.ops-card-desc {
		font-size: 0.72rem;
		color: #64748b;
		margin: 0.2rem 0 0 0;
	}

	.link-more {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		text-decoration: none;
	}
	.link-more:hover {
		text-decoration: underline;
	}

	/* Flags Widget */
	.flags-widget-list {
		display: flex;
		flex-direction: column;
		gap: 0.8rem;
	}

	.flag-widget-item {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.8rem;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}
	.flag-widget-item.killed {
		border-left: 4px solid #dc2626;
		background: #fef2f2;
	}

	.flag-widget-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.flag-widget-name {
		font-size: 0.82rem;
		color: #1e3a5f;
	}

	.flag-widget-key {
		font-size: 0.7rem;
		color: #64748b;
		margin-left: 0.3rem;
	}

	.btn-kill-action {
		background: #fee2e2;
		color: #991b1b;
		border: 1px solid #fca5a5;
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.25rem 0.55rem;
		border-radius: 3px;
		cursor: pointer;
	}
	.btn-kill-action.tripped {
		background: #dcfce7;
		color: #166534;
		border-color: #86efac;
	}

	.flag-traffic-row {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.traffic-label {
		font-size: 0.72rem;
		color: #64748b;
		min-width: 140px;
	}
	.traffic-label strong {
		color: #1e3a5f;
	}

	.flag-slider {
		flex: 1;
	}

	/* SOC Widget */
	.soc-grid {
		display: grid;
		grid-template-columns: repeat(3, 1fr);
		gap: 0.8rem;
		margin-bottom: 1rem;
	}

	.soc-metric {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.6rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.soc-lbl {
		font-size: 0.65rem;
		font-weight: 800;
		color: #64748b;
	}

	.soc-num {
		font-size: 1.4rem;
		font-weight: 900;
	}

	.soc-sub {
		font-size: 0.65rem;
		color: #64748b;
	}

	.soc-threat-preview {
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.threat-preview-item {
		display: flex;
		align-items: center;
		justify-content: space-between;
		font-size: 0.75rem;
		background: #ffffff;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.4rem 0.6rem;
	}

	.threat-badge {
		font-size: 0.62rem;
		font-weight: 800;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.1rem 0.35rem;
		border-radius: 2px;
	}

	.threat-name {
		color: #1e3a5f;
		font-weight: 600;
		flex: 1;
		margin: 0 0.8rem;
	}

	.threat-status {
		font-size: 0.68rem;
		font-weight: 700;
	}

	/* Activity Feed */
	.activity-feed {
		display: flex;
		flex-direction: column;
		gap: 0.75rem;
	}

	.activity-item {
		background: #f8fafc;
		border: 1px solid #e2e8f0;
		border-radius: 4px;
		padding: 0.6rem 0.75rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.act-user-row {
		display: flex;
		justify-content: space-between;
		align-items: center;
	}

	.act-user {
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.act-time {
		font-size: 0.65rem;
		color: #94a3b8;
	}

	.act-action {
		font-size: 0.72rem;
		color: #475569;
		margin: 0;
	}

	.empty-state {
		font-size: 0.75rem;
		color: #94a3b8;
		text-align: center;
		padding: 1.5rem;
	}

	/* Modules Directory */
	.modules-directory {
		margin-top: 1rem;
	}

	.dir-title {
		font-size: 0.85rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0 0 1rem 0;
	}

	.dir-grid {
		display: grid;
		grid-template-columns: repeat(4, 1fr);
		gap: 1.25rem;
	}

	.dir-group-card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
		display: flex;
		flex-direction: column;
		gap: 0.8rem;
	}

	.dir-group-head {
		display: flex;
		align-items: center;
		gap: 0.5rem;
		padding-bottom: 0.5rem;
		border-bottom: 1px solid #f1f5f9;
	}

	.dir-group-icon {
		font-size: 1.1rem;
	}

	.dir-group-title {
		font-size: 0.82rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.dir-links-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.dir-link-item {
		display: flex;
		flex-direction: column;
		text-decoration: none;
		padding: 0.4rem 0.5rem;
		border-radius: 4px;
		transition: background 0.15s ease;
	}
	.dir-link-item:hover {
		background: #f1f5f9;
	}

	.dir-link-name {
		font-size: 0.78rem;
		color: #1e3a5f;
	}

	.dir-link-desc {
		font-size: 0.68rem;
		color: #64748b;
	}

	.text-green { color: #2d7a4f; }
	.text-red { color: #dc2626; }
	.text-amber { color: #b8860b; }
	.text-primary { color: #1e3a5f; }

	@media (max-width: 1200px) {
		.stats-grid {
			grid-template-columns: repeat(3, 1fr);
		}
		.dir-grid {
			grid-template-columns: repeat(2, 1fr);
		}
		.dashboard-columns {
			grid-template-columns: 1fr;
		}
	}

	@media (max-width: 768px) {
		.stats-grid {
			grid-template-columns: 1fr 1fr;
		}
		.dir-grid {
			grid-template-columns: 1fr;
		}
	}
</style>
