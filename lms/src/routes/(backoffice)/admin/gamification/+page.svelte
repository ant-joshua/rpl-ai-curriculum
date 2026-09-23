<script lang="ts">
	import { browser } from '$app/environment';
	import { onMount } from 'svelte';
	import { Card, CardContent, Alert, Badge, Spinner, Button, Input, Select, Modal, EmptyState, Table, TableHeader, TableHead, TableBody, TableRow, TableCell, Tabs, ConfirmDialog, toast } from '$lib/components/ui';
import { DataTable } from '$lib/components/ui';
import type { ColumnDef } from '@tanstack/svelte-table';

	// Auth
	const token = $derived(browser ? localStorage.getItem('token') || '' : '');
	function authHeaders() {
		return { 'Authorization': `Bearer ${token}`, 'Content-Type': 'application/json' };
	}

	// State
	let loading = $state(true);
	let error = $state('');

	// Tab
	type AdminTab = 'leaderboard' | 'badges' | 'xp-rules' | 'levels' | 'settings' | 'quests' | 'boosts';
	let activeTab = $state<AdminTab>('badges');
	const adminTabs = [
		{ id: 'badges', label: 'Badge', icon: '🎖️' },
		{ id: 'xp-rules', label: 'Aturan XP', icon: '⚡' },
		{ id: 'levels', label: 'Level', icon: '📊' },
		{ id: 'leaderboard', label: 'Papan Skor', icon: '🏆' },
		{ id: 'settings', label: 'Pengaturan', icon: '⚙️' },
		{ id: 'quests', label: 'Quest Harian', icon: '📜' },
		{ id: 'boosts', label: 'XP Boost', icon: '🚀' },
	];

	// Badges
	let badges: any[] = $state([]);
	let badgeEditModal = $state<any>(null); // null = closed, object = open

	// XP Rules
	let xpRules: any[] = $state([]);
	let xpRuleEditModal = $state<any>(null);

	// Level settings
	let levelSettings = $state({ xpPerLevel: 100, maxLevel: 100 });

	// Leaderboard settings
	let lbSettings = $state({ topCount: 20, periodFilter: 'all', showGlobal: true });

	// Global leaderboard (existing)
	let globalLeaderboard: any[] = $state([]);

	// Quests admin
	let questStats = $state<any>(null);
	let questDetail = $state<any[]>([]);
	let questDate = $state(new Date().toISOString().slice(0, 10));
	let questConfigs = $state<any[]>([]);
	let savingQuestKey = $state('');

	// Boost events
	let boosts = $state<any[]>([]);
	let boostsLoading = $state(true);
	let boostModal = $state<any>(null);
	let savingBoost = $state(false);
	let questSaved = $state('');

	const QUEST_META: Record<string, { label: string; icon: string }> = {
		complete_lessons: { label: 'Selesaikan Pelajaran', icon: '🎯' },
		earn_xp: { label: 'Kumpulkan XP', icon: '⚡' },
		practice: { label: 'Latihan Soal', icon: '📝' },
		streak: { label: 'Pertahankan Streak', icon: '🔥' },
	};

	async function loadQuestConfigs() {
		try {
			const res = await fetch('/api/admin/gamification/quest-config', { headers: authHeaders() });
			if (res.ok) {
				const json = await res.json();
				if (json.success && Array.isArray(json.data)) questConfigs = json.data;
			}
		} catch { /* ignore */ }
	}

	async function saveQuestConfig(q: any) {
		savingQuestKey = q.quest_key;
		questSaved = '';
		try {
			const res = await fetch('/api/admin/gamification/quest-config', {
				method: 'PUT',
				headers: { ...authHeaders(), 'Content-Type': 'application/json' },
				body: JSON.stringify({
					questKey: q.quest_key,
					target: Number(q.target),
					xpReward: Number(q.xp_reward),
					enabled: !!q.enabled,
				}),
			});
			if (res.ok) {
				questSaved = `${q.quest_key} tersimpan ✓`;
				setTimeout(() => (questSaved = ''), 3000);
			}
		} catch { /* ignore */ } finally {
			savingQuestKey = null;
		}
	}

	// ============= BOOST EVENTS =============
	async function loadBoosts() {
		boostsLoading = true;
		try {
			const res = await fetch('/api/admin/gamification/boosts', { headers: authHeaders() });
			if (res.ok) {
				const json = await res.json();
				if (json.success && Array.isArray(json.data)) boosts = json.data;
			}
		} catch { /* ignore */ } finally {
			boostsLoading = false;
		}
	}

	async function saveBoost() {
		if (!boostModal?.title || !boostModal?.multiplier || !boostModal?.start_at || !boostModal?.end_at) return;
		savingBoost = true;
		try {
			const payload = {
				title: boostModal.title,
				multiplier: Number(boostModal.multiplier),
				reason_filter: boostModal.reason_filter || 'all',
				tenant_id: boostModal.tenant_id || null,
				start_at: boostModal.start_at,
				end_at: boostModal.end_at,
				enabled: 1,
			};
			const res = await fetch('/api/admin/gamification/boosts', {
				method: 'POST',
				headers: { ...authHeaders(), 'Content-Type': 'application/json' },
				body: JSON.stringify(payload),
			});
			if (res.ok) {
				boostModal = null;
				loadBoosts();
			} else {
				const j = await res.json().catch(() => null);
				toast.error(j?.error || 'Gagal simpan event');
			}
		} catch { /* ignore */ } finally {
			savingBoost = false;
		}
	}

	async function toggleBoost(b: any) {
		try {
			await fetch(`/api/admin/gamification/boosts/${b.id}`, {
				method: 'PATCH',
				headers: { ...authHeaders(), 'Content-Type': 'application/json' },
				body: JSON.stringify({ enabled: b.enabled == 1 ? 0 : 1 }),
			});
			loadBoosts();
		} catch { /* ignore */ }
	}

	let confirmModal = $state<{
		open: boolean;
		title: string;
		message: string;
		confirmText: string;
		action: () => Promise<void>;
	}>({
		open: false,
		title: '',
		message: '',
		confirmText: '',
		action: async () => {}
	});

	async function deleteBoost(b: any) {
		confirmModal = {
			open: true,
			title: 'Hapus Event Boost?',
			message: `Hapus event boost "${b.title}"? Tindakan ini tidak dapat dibatalkan.`,
			confirmText: '🗑️ Hapus Boost',
			action: async () => {
				try {
					const res = await fetch(`/api/admin/gamification/boosts/${b.id}`, { method: 'DELETE', headers: authHeaders() });
					if (res.ok) {
						toast.success('Event boost berhasil dihapus');
						loadBoosts();
					} else {
						toast.error('Gagal menghapus event boost');
					}
				} catch {
					toast.error('Gagal terhubung ke server');
				}
			}
		};
	}

	onMount(() => {
		if (!browser) return;
		loadBadges();
		loadXpRules();
		loadSettings();
		loadGlobalLeaderboard();
		loadQuestStats();
		loadQuestConfigs();
		loadBoosts();
	});

	// ============= BADGES =============
	async function loadBadges() {
		try {
			const res = await fetch('/api/admin/badges', { headers: authHeaders() });
			const json = await res.json();
			if (json.success) badges = json.data || [];
		} catch { error = 'Gagal memuat badge'; }
	}

	function openNewBadge() {
		badgeEditModal = { id: '', name: '', description: '', icon: '🏆', criteria_type: 'lessons_completed', criteria_value: 1, xp_reward: 0 };
	}
	function openEditBadge(b: any) {
		badgeEditModal = { ...b };
	}
	async function saveBadge() {
		if (!badgeEditModal) return;
		const b = badgeEditModal;
		const isNew = !b.id || !badges.find((x: any) => x.id === b.id);
		try {
			if (isNew) {
				b.id = b.name.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '') + '-' + Date.now();
				await fetch('/api/admin/badges', {
					method: 'POST',
					headers: authHeaders(),
					body: JSON.stringify(b),
				});
			} else {
				await fetch(`/api/admin/badges/${b.id}`, {
					method: 'PUT',
					headers: authHeaders(),
					body: JSON.stringify(b),
				});
			}
			badgeEditModal = null;
			await loadBadges();
		} catch (e) { error = 'Gagal menyimpan badge'; }
	}
	async function deleteBadge(id: string) {
		const targetBadge = badges.find(b => b.id === id);
		confirmModal = {
			open: true,
			title: 'Hapus Badge?',
			message: `Hapus badge "${targetBadge?.name || id}"? Tindakan ini tidak dapat dibatalkan.`,
			confirmText: '🗑️ Hapus Badge',
			action: async () => {
				try {
					const res = await fetch(`/api/admin/badges/${id}`, { method: 'DELETE', headers: authHeaders() });
					if (res.ok) {
						toast.success('Badge berhasil dihapus');
						await loadBadges();
					} else {
						toast.error('Gagal menghapus badge');
					}
				} catch {
					toast.error('Gagal terhubung ke server');
				}
			}
		};
	}

	// ============= XP RULES =============
	async function loadXpRules() {
		try {
			const res = await fetch('/api/admin/gamification/xp-rules', { headers: authHeaders() });
			const json = await res.json();
			if (json.success) xpRules = json.data || [];
		} catch {}
	}

	function openNewXpRule() {
		xpRuleEditModal = { action_type: 'custom', xp_amount: 10, description: '', is_active: true };
	}
	function openEditXpRule(r: any) {
		xpRuleEditModal = { ...r, is_active: r.is_active === 1 || r.is_active === true };
	}
	async function saveXpRule() {
		if (!xpRuleEditModal) return;
		const r = xpRuleEditModal;
		const isNew = !r.id || !xpRules.find((x: any) => x.id === r.id);
		try {
			if (isNew) {
				await fetch('/api/admin/gamification/xp-rules', {
					method: 'POST',
					headers: authHeaders(),
					body: JSON.stringify(r),
				});
			} else {
				await fetch(`/api/admin/gamification/xp-rules/${r.id}`, {
					method: 'PUT',
					headers: authHeaders(),
					body: JSON.stringify(r),
				});
			}
			xpRuleEditModal = null;
			toast.success('Aturan XP berhasil disimpan');
			await loadXpRules();
		} catch (e) {
			error = 'Gagal menyimpan aturan XP';
			toast.error('Gagal menyimpan aturan XP');
		}
	}
	async function deleteXpRule(id: string) {
		const targetRule = xpRules.find(r => r.id === id);
		confirmModal = {
			open: true,
			title: 'Hapus Aturan XP?',
			message: `Hapus aturan XP "${targetRule?.action_type || targetRule?.description || id}"? Tindakan ini tidak dapat dibatalkan.`,
			confirmText: '🗑️ Hapus Aturan',
			action: async () => {
				try {
					const res = await fetch(`/api/admin/gamification/xp-rules/${id}`, { method: 'DELETE', headers: authHeaders() });
					if (res.ok) {
						toast.success('Aturan XP berhasil dihapus');
						await loadXpRules();
					} else {
						toast.error('Gagal menghapus aturan XP');
					}
				} catch {
					toast.error('Gagal terhubung ke server');
				}
			}
		};
	}

	// ============= SETTINGS =============
	async function loadSettings() {
		try {
			const res = await fetch('/api/admin/gamification/settings?key=level_thresholds', { headers: authHeaders() });
			const json = await res.json();
			if (json.success && json.data) {
				const val = typeof json.data.value === 'string' ? JSON.parse(json.data.value) : json.data.value;
				levelSettings = { ...levelSettings, ...val };
			}
		} catch {}

		try {
			const res2 = await fetch('/api/admin/gamification/settings?key=leaderboard', { headers: authHeaders() });
			const json2 = await res2.json();
			if (json2.success && json2.data) {
				const val = typeof json2.data.value === 'string' ? JSON.parse(json2.data.value) : json2.data.value;
				lbSettings = { ...lbSettings, ...val };
			}
		} catch {}
	}

	async function saveLevelSettings() {
		try {
			await fetch('/api/admin/gamification/settings?key=level_thresholds', {
				method: 'PUT',
				headers: authHeaders(),
				body: JSON.stringify({ value: levelSettings }),
			});
		} catch { error = 'Gagal menyimpan pengaturan level'; }
	}

	async function saveLbSettings() {
		try {
			await fetch('/api/admin/gamification/settings?key=leaderboard', {
				method: 'PUT',
				headers: authHeaders(),
				body: JSON.stringify({ value: lbSettings }),
			});
		} catch { error = 'Gagal menyimpan pengaturan leaderboard'; }
	}

	// ============= QUESTS ADMIN =============
	async function loadQuestStats() {
		try {
			const res = await fetch(`/api/admin/quests/stats?date=${questDate}`, { headers: authHeaders() });
			const json = await res.json();
			if (json.success) {
				questStats = json.data;
				if (questStats?.detail?.length > 0) questDetail = questStats.detail;
			}
		} catch { error = 'Gagal memuat statistik quest'; }
	}

	function questIcon(key: string) {
		const icons: Record<string, string> = {
			complete_lessons: '🎯',
			earn_xp: '⚡',
			practice: '📝',
			streak: '🔥',
		};
		return icons[key] || '❓';
	}

	function onQuestDateChange(e: Event) {
		questDate = (e.target as HTMLInputElement).value;
		loadQuestStats();
	}

	// ============= LEADERBOARD =============
	async function loadGlobalLeaderboard() {
		loading = true;
		try {
			const res = await fetch('/api/gamification/leaderboard/global', {
				headers: { 'Authorization': `Bearer ${token}` }
			});
			const json = await res.json();
			if (json.success) globalLeaderboard = json.data.leaderboard || [];
		} catch {}
		finally { loading = false; }
	}

	function rankBadge(rank: number) {
		if (rank === 1) return '🥇';
		if (rank === 2) return '🥈';
		if (rank === 3) return '🥉';
		return `#${rank}`;
	}

	function getLevelIcon(level: number) {
		if (level >= 20) return '💎';
		if (level >= 10) return '🏅';
		if (level >= 5) return '⭐';
		return '📌';
	}

	const XP_TYPE_LABELS: Record<string, string> = {
		lesson_complete: 'Menyelesaikan Pelajaran',
		daily_login: 'Login Harian',
		assignment_graded: 'Tugas Dinilai',
		assessment_completed: 'Assessment',
		discussion_post: 'Posting Diskusi',
		streak_milestone: 'Bonus Streak',
		freeze_purchase: 'Beli Streak Freeze',
		custom: 'Kustom',
	};

	const CRITERIA_LABELS: Record<string, string> = {
		lessons_completed: 'Pelajaran Selesai',
		assessments_passed: 'Assessment Lulus',
		streak_days: 'Hari Streak',
		courses_completed: 'Kursus Selesai',
		discussion_posts: 'Posting Diskusi',
		custom: 'Kustom (XP)',
	};

	// Expose handlers for DataTable inline HTML buttons
	$effect(() => {
		(window as any).__editXpRule = (id: string) => {
			const r = xpRules.find((x: any) => x.id === id);
			if (r) openEditXpRule(r);
		};
		(window as any).__deleteXpRule = deleteXpRule;
		return () => {
			delete (window as any).__editXpRule;
			delete (window as any).__deleteXpRule;
		};
	});

	const xpRuleColumns: ColumnDef<any, any>[] = [
		{
			header: 'Aksi',
			accessorKey: 'action_type',
			cell: ({ getValue }) => {
				const t = getValue() as string;
				return `<span style="display:inline-block;padding:3px 10px;border-radius:6px;font-size:12px;font-weight:500;background:rgba(113,112,255,0.12);color:var(--accent)">${XP_TYPE_LABELS[t] || t}</span>`;
			}
		},
		{
			header: 'XP',
			accessorKey: 'xp_amount',
			cell: ({ getValue }) => `<span style="font-weight:700;color:var(--accent)">+${getValue()} XP</span>`
		},
		{
			header: 'Deskripsi',
			accessorKey: 'description',
			cell: ({ getValue }) => `<span style="color:var(--text-secondary);font-size:13px">${getValue()}</span>`
		},
		{
			header: 'Status',
			accessorKey: 'is_active',
			cell: ({ getValue }) => {
				const active = getValue() === 1 || getValue() === true;
				const bg = active ? 'rgba(34,197,94,0.12)' : 'rgba(239,68,68,0.12)';
				const color = active ? 'var(--success)' : 'var(--danger)';
				const label = active ? 'Aktif' : 'Nonaktif';
				return `<span style="display:inline-block;padding:3px 10px;border-radius:6px;font-size:11px;font-weight:600;background:${bg};color:${color}">${label}</span>`;
			}
		},
		{
			header: 'Aksi',
			accessorKey: 'id',
			enableSorting: false,
			cell: ({ getValue }) => `<button onclick="window.__editXpRule('${getValue()}')" style="background:none;border:none;cursor:pointer;font-size:16px;padding:4px 6px;opacity:0.6" title=$'+t('common.edit')+'>✏️</button><button onclick="window.__deleteXpRule('${getValue()}')" style="background:none;border:none;cursor:pointer;font-size:16px;padding:4px 6px;opacity:0.6" title="Hapus">🗑️</button>`
		}
	];

	const leaderboardColumns: ColumnDef<any, any>[] = [
		{
			header: 'Peringkat',
			accessorKey: 'rank',
			cell: ({ getValue, row }) => {
				const rank = getValue() as number;
				const i = row.index;
				let display = `#${rank}`;
				if (rank === 1) display = '🥇';
				else if (rank === 2) display = '🥈';
				else if (rank === 3) display = '🥉';
				const size = i < 3 ? 'font-size:20px' : 'font-size:16px;font-weight:700;color:var(--text-secondary)';
				return `<span style="${size}">${display}</span>`;
			}
		},
		{
			header: 'Pengguna',
			accessorKey: 'displayName',
			cell: ({ row }) => {
				const e = row.original;
				let html = '<div style="display:flex;align-items:center;gap:10px">';
				if (e.avatarUrl) {
					html += `<img src="${e.avatarUrl}" alt="" style="width:32px;height:32px;border-radius:50%;object-fit:cover">`;
				} else {
					const initial = (e.displayName || '?').charAt(0).toUpperCase();
					html += `<div style="width:32px;height:32px;border-radius:50%;background:var(--accent-dim);color:var(--accent);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px">${initial}</div>`;
				}
				html += `<span style="font-weight:600;color:var(--text)">${e.displayName || e.userId?.slice(0, 12)}</span>`;
				if (e.isCurrentUser) {
					html += `<span style="display:inline-block;padding:2px 8px;border-radius:6px;font-size:10px;font-weight:600;background:rgba(113,112,255,0.12);color:var(--accent)">Anda</span>`;
				}
				html += '</div>';
				return html;
			}
		},
		{
			header: 'Total XP',
			accessorKey: 'totalXp',
			cell: ({ getValue }) => `<span style="font-weight:700;font-size:15px;color:var(--text)">${(getValue() as number).toLocaleString()}</span> <span style="font-size:11px;color:var(--text-secondary)">XP</span>`
		},
		{
			header: 'Level',
			accessorKey: 'level',
			cell: ({ getValue }) => {
				const lvl = getValue() as number;
				let icon = '📌';
				if (lvl >= 20) icon = '💎';
				else if (lvl >= 10) icon = '🏅';
				else if (lvl >= 5) icon = '⭐';
				return `<span style="font-size:13px;font-weight:600;color:var(--accent)">${icon} Lv.${lvl}</span>`;
			}
		},
		{
			header: 'Streak',
			accessorKey: 'currentStreak',
			cell: ({ getValue }) => {
				const s = getValue() as number;
				return s > 0 ? `🔥 ${s} hari` : '—';
			}
		}
	];
  import { t } from '$lib/stores/i18n';
</script>

<svelte:head>
	<title>{t('admin.title')}</title>
</svelte:head>

<div class="gamification-page">
	<div class="header-row">
		<h1>🏆 Gamification</h1>
		<Tabs items={adminTabs} bind:value={activeTab} />
	</div>

	{#if error}
		<Alert variant="danger">{error}</Alert>
	{/if}

	<!-- ========== BADGES TAB ========== -->
	{#if activeTab === 'badges'}
		<div class="section-header">
			<h2>🎖️ Daftar Badge</h2>
			<Button variant="primary" onclick={openNewBadge}>{t('admin.badge_baru')}</Button>
		</div>

		{#if badges.length === 0}
			<EmptyState title={t('admin.belum_ada_badge')} description="Buat badge pertama untuk memotivasi siswa" />
		{:else}
			<div class="badge-grid">
				{#each badges as b}
					<Card>
						<CardContent>
							<div class="badge-card" onclick={() => openEditBadge(b)}>
								<div class="badge-icon-large">{b.icon}</div>
								<div class="badge-info">
									<div class="badge-name">{b.name}</div>
									<div class="badge-desc">{b.description}</div>
									<div class="badge-meta">
										<Badge variant="accent">{CRITERIA_LABELS[b.criteria_type] || b.criteria_type}</Badge>
										<span class="badge-criteria-val">≥ {b.criteria_value}</span>
										{#if b.xp_reward > 0}
											<Badge variant="success">+{b.xp_reward} XP</Badge>
										{/if}
									</div>
								</div>
								<Button class="delete-btn" onclick={(e) => { e.stopPropagation(); deleteBadge(b.id); }} title={t('common.delete')}>🗑️</Button>
							</div>
						</CardContent>
					</Card>
				{/each}
			</div>
		{/if}

		<!-- Badge Edit Modal -->
		{#if badgeEditModal}
			<div class="modal-overlay" onclick={() => badgeEditModal = null} role="button" tabindex="-1">
				<div class="modal-content" onclick={(e) => e.stopPropagation()} role="dialog">
					<h3>{badgeEditModal.id && badges.find((x: any) => x.id === badgeEditModal.id) ? 'Edit Badge' : 'Badge Baru'}</h3>
					<div class="form-group">
						<label>{t('common.name')}</label>
						<Input bind:value={badgeEditModal.name} placeholder="Nama badge" />
					</div>
					<div class="form-group">
						<label>{t('common.description')}</label>
						<Input bind:value={badgeEditModal.description} placeholder="Deskripsi badge" />
					</div>
					<div class="form-group">
						<label>{t('admin.icon_emoji')}</label>
						<Input bind:value={badgeEditModal.icon} placeholder="🏆" />
					</div>
					<div class="form-row">
						<div class="form-group">
							<label>{t('admin.kriteria')}</label>
<Select bind:value={badgeEditModal.criteria_type} />
						</div>
						<div class="form-group">
							<label>{t('admin.nilai_minimal')}</label>
							<Input type="number" value={String(badgeEditModal.criteria_value)} oninput={(e) => badgeEditModal.criteria_value = parseInt((e.target as HTMLInputElement).value) || 1} min="1" />
						</div>
					</div>
					<div class="form-group">
						<label>{t('admin.xp_reward')}</label>
						<Input type="number" value={String(badgeEditModal.xp_reward)} oninput={(e) => badgeEditModal.xp_reward = parseInt((e.target as HTMLInputElement).value) || 0} min="0" />
					</div>
					<div class="modal-actions">
						<Button variant="ghost" onclick={() => badgeEditModal = null}>{t('common.cancel')}</Button>
						<Button variant="primary" onclick={saveBadge}>{t('common.save')}</Button>
					</div>
				</div>
			</div>
		{/if}

	{:else if activeTab === 'xp-rules'}
		<!-- ========== XP RULES TAB ========== -->
		<div class="section-header">
			<h2>⚡ Aturan XP</h2>
			<Button variant="primary" onclick={openNewXpRule}>{t('admin.aturan_baru')}</Button>
		</div>

		{#if xpRules.length === 0}
			<EmptyState title={t('admin.belum_ada_aturan_xp')} description="Aturan default akan digunakan jika tidak dikonfigurasi" />
		{:else}
			<Card>
				<CardContent>
					<DataTable columns={xpRuleColumns} data={xpRules} pageSize={100} showSearch={false} showPagination={false} />
				</CardContent>
			</Card>
		{/if}

		<!-- XP Rule Edit Modal -->
		{#if xpRuleEditModal}
			<div class="modal-overlay" onclick={() => xpRuleEditModal = null} role="button" tabindex="-1">
				<div class="modal-content" onclick={(e) => e.stopPropagation()} role="dialog">
					<h3>{xpRuleEditModal.id && xpRules.find((x: any) => x.id === xpRuleEditModal.id) ? 'Edit Aturan XP' : 'Aturan XP Baru'}</h3>
					<div class="form-group">
						<label>{t('admin.tipe_aksi')}</label>
<Select bind:value={xpRuleEditModal.action_type} />
					</div>
					<div class="form-group">
						<label>{t('admin.jumlah_xp')}</label>
						<Input type="number" value={String(xpRuleEditModal.xp_amount)} oninput={(e) => xpRuleEditModal.xp_amount = parseInt((e.target as HTMLInputElement).value) || 1} min="1" />
					</div>
					<div class="form-group">
						<label>{t('common.description')}</label>
						<Input bind:value={xpRuleEditModal.description} placeholder={t('common.description')} />
					</div>
					<div class="form-group checkbox-group">
						<label>
							<input type="checkbox" bind:checked={xpRuleEditModal.is_active} />
							Aktif
						</label>
					</div>
					<div class="modal-actions">
						<Button variant="ghost" onclick={() => xpRuleEditModal = null}>{t('common.cancel')}</Button>
						<Button variant="primary" onclick={saveXpRule}>{t('common.save')}</Button>
					</div>
				</div>
			</div>
		{/if}

	{:else if activeTab === 'levels'}
		<!-- ========== LEVELS TAB ========== -->
		<div class="section-header">
			<h2>📊 Pengaturan Level</h2>
		</div>
		<Card>
			<CardContent>
				<div class="settings-form">
					<div class="form-group">
						<label>{t('admin.xp_per_level')}</label>
						<p class="form-hint">Jumlah XP yang dibutuhkan untuk naik satu level</p>
						<Input type="number" value={String(levelSettings.xpPerLevel)} oninput={(e) => levelSettings = { ...levelSettings, xpPerLevel: parseInt((e.target as HTMLInputElement).value) || 100 }} min="10" max="10000" />
					</div>
					<div class="form-group">
						<label>{t('admin.level_maksimal')}</label>
						<p class="form-hint">Level tertinggi yang dapat dicapai</p>
						<Input type="number" value={String(levelSettings.maxLevel)} oninput={(e) => levelSettings = { ...levelSettings, maxLevel: parseInt((e.target as HTMLInputElement).value) || 100 }} min="1" max="999" />
					</div>
					<Button variant="primary" onclick={saveLevelSettings}>{t('admin.simpan_pengaturan')}</Button>
				</div>
			</CardContent>
		</Card>

		<!-- Level Preview -->
		<div class="level-preview">
			<h3>{t('admin.pratinjau_level')}</h3>
			<div class="level-list">
				{#each Array(Math.min(15, levelSettings.maxLevel || 100)) as _, i}
					{@const lvl = i + 1}
					{@const xpNeeded = lvl * (levelSettings.xpPerLevel || 100)}
					<div class="level-row">
						<span class="level-num">{getLevelIcon(lvl)} Level {lvl}</span>
						<div class="level-bar-track">
							<div class="level-bar-fill" style="width: {Math.min(100, (lvl / (levelSettings.maxLevel || 100)) * 100)}%"></div>
						</div>
						<span class="level-xp">{xpNeeded.toLocaleString()} XP</span>
					</div>
				{/each}
			</div>
		</div>

	{:else if activeTab === 'leaderboard'}
		<!-- ========== GLOBAL LEADERBOARD TAB ========== -->
		<div class="section-header">
			<h2>🏆 Papan Skor Global</h2>
		</div>

		{#if loading}
			<div class="loading"><Spinner /> Memuat leaderboard...</div>
		{:else if globalLeaderboard.length === 0}
			<EmptyState title={t('common.no_data')} description="Ajak siswa untuk mulai belajar dan dapatkan XP!" />
		{:else}
			<Card>
				<CardContent>
					<DataTable columns={leaderboardColumns} data={globalLeaderboard} pageSize={100} showSearch={false} showPagination={false} />
				</CardContent>
			</Card>
		{/if}

	{:else if activeTab === 'settings'}
		<!-- ========== SETTINGS TAB ========== -->
		<div class="section-header">
			<h2>⚙️ Pengaturan Leaderboard</h2>
		</div>
		<Card>
			<CardContent>
				<div class="settings-form">
					<div class="form-group">
						<label>Jumlah Peserta di Papan Skor</label>
						<p class="form-hint">Berapa banyak siswa yang ditampilkan di leaderboard</p>
						<Input type="number" value={String(lbSettings.topCount)} oninput={(e) => lbSettings = { ...lbSettings, topCount: parseInt((e.target as HTMLInputElement).value) || 20 }} min="5" max="100" />
					</div>
					<div class="form-group">
						<label>Filter Periode Default</label>
<Select bind:value={lbSettings.periodFilter} options={[{ value: "all", label: "Semua Waktu" }, { value: "daily", label: "Harian" }, { value: "weekly", label: "Mingguan" }]} />
					</div>
					<div class="form-group checkbox-group">
						<label>
							<input type="checkbox" bind:checked={lbSettings.showGlobal} />
							Tampilkan Leaderboard Global
						</label>
					</div>
					<Button variant="primary" onclick={saveLbSettings}>Simpan Pengaturan</Button>
				</div>
			</CardContent>
		</Card>

	{:else if activeTab === 'quests'}
		<!-- ========== QUESTS TAB ========== -->
		<div class="section-header">
			<h2>📜 Statistik Quest Harian</h2>
			<div class="quest-date-picker">
				<label for="quest-date">Tanggal:</label>
				<input type="date" id="quest-date" value={questDate} onchange={onQuestDateChange} />
			</div>
		</div>

		{#if questStats?.totals}
			<div class="quest-totals">
				<div class="quest-stat-card">
					<div class="quest-stat-value">{questStats.totals.active_users ?? 0}</div>
					<div class="quest-stat-label">Siswa Aktif</div>
				</div>
				<div class="quest-stat-card">
					<div class="quest-stat-value">{questStats.totals.xp_awarded_today ?? 0}</div>
					<div class="quest-stat-label">XP Diklaim</div>
				</div>
				<div class="quest-stat-card">
					<div class="quest-stat-value">{questStats.totals.unclaimed_completed ?? 0}</div>
					<div class="quest-stat-label">Quest Selesai Belum Diklaim</div>
				</div>
			</div>
		{/if}

		{#if questStats?.summary?.length > 0}
			<Card>
				<CardContent>
					<div class="quest-summary-grid">
						{#each questStats.summary as q (q.quest_key)}
							<div class="quest-summary-card">
								<div class="quest-summary-icon">{questIcon(q.quest_key)}</div>
								<div class="quest-summary-name">{q.quest_key}</div>
								<div class="quest-summary-bar">
									<div class="quest-summary-fill" style="width: {(q.completed / Math.max(q.total_users, 1)) * 100}%"></div>
								</div>
								<div class="quest-summary-meta">
									<span>{q.completed}/{q.total_users} selesai</span>
									<span>{q.claimed} diklaim</span>
								</div>
							</div>
						{/each}
					</div>
				</CardContent>
			</Card>

			<div class="section-header" style="margin-top: 24px;">
				<h3>Detail Per User</h3>
			</div>
			<Card>
				<CardContent>
					{#if questDetail.length > 0}
						<div class="quest-table-wrap">
							<Table class="quest-table">
								<TableHeader>
									<TableRow>
										<TableHead>User</TableHead>
										<TableHead>Quest</TableHead>
										<TableHead>Progress</TableHead>
										<TableHead>XP</TableHead>
										<TableHead>Status</TableHead>
									</TableRow>
								</TableHeader>
								<TableBody>
									{#each questDetail as row (row.user_id + row.quest_key)}
										<TableRow>
											<TableCell>
												<div class="quest-user">{row.display_name || '—'}</div>
												<div class="quest-user-email">{row.email || ''}</div>
											</TableCell>
											<TableCell>{questIcon(row.quest_key)} {row.title}</TableCell>
											<TableCell>{row.progress}/{row.target}</TableCell>
											<TableCell>+{row.xp_reward}</TableCell>
											<TableCell>
												{#if row.claimed}
													<span class="quest-status claimed">✓ Diklaim</span>
												{:else if row.progress >= row.target}
													<span class="quest-status ready">Siap Diklaim</span>
												{:else}
													<span class="quest-status pending">Dalam Proses</span>
												{/if}
											</TableCell>
										</TableRow>
									{/each}
								</TableBody>
							</Table>
						</div>
					{:else}
						<p class="quest-empty">Belum ada data quest untuk tanggal ini.</p>
					{/if}
				</CardContent>
			</Card>
		{:else}
			<Card>
				<CardContent>
					<p class="quest-empty">Belum ada data quest untuk tanggal ini.</p>
				</CardContent>
			</Card>
		{/if}

		<!-- ===== QUEST CONFIG ===== -->
		<div class="section-header" style="margin-top: 24px;">
			<h2>⚙️ Konfigurasi Quest</h2>
			{#if questSaved}<span class="quest-saved">{questSaved}</span>{/if}
		</div>
		<Card>
			<CardContent>
				<p class="quest-config-hint">Atur target & XP reward tiap quest. Perubahan berlaku mulai hari ini (quest yang belum dibuat). Quest yang di-disable gak muncul untuk user.</p>
				{#if questConfigs.length === 0}
					<p class="quest-empty">Memuat konfigurasi...</p>
				{:else}
					<div class="quest-table-wrap">
						<Table class="quest-table">
							<TableHeader>
								<TableRow>
									<TableHead>Quest</TableHead>
									<TableHead>Target</TableHead>
									<TableHead>XP Reward</TableHead>
									<TableHead>Aktif</TableHead>
									<TableHead></TableHead>
								</TableRow>
							</TableHeader>
							<TableBody>
								{#each questConfigs as q (q.quest_key)}
									<TableRow>
										<TableCell>
											<div class="quest-user">
												{QUEST_META[q.quest_key]?.icon ?? '⭐'} {QUEST_META[q.quest_key]?.label ?? q.quest_key}
											</div>
											<div class="quest-user-email">{q.quest_key}</div>
										</TableCell>
										<TableCell>
											<input type="number" min="1" max="100" class="quest-config-input" bind:value={q.target} />
										</TableCell>
										<TableCell>
											<input type="number" min="0" max="500" class="quest-config-input" bind:value={q.xp_reward} />
										</TableCell>
										<TableCell>
											<input type="checkbox" bind:checked={q.enabled} class="quest-config-check" />
										</TableCell>
										<TableCell>
											<Button variant="secondary" size="sm" onclick={() => saveQuestConfig(q)} disabled={savingQuestKey === q.quest_key}>
												{savingQuestKey === q.quest_key ? 'Menyimpan...' : 'Simpan'}
											</Button>
										</TableCell>
									</TableRow>
								{/each}
							</TableBody>
						</Table>
					</div>
									{/if}
									</CardContent>
									</Card>

									{:else if activeTab === 'boosts'}
									<!-- Tab: XP Boost Events -->
									<div class="boosts-section">
									<div class="boost-header">
				<h2>🚀 XP Boost</h2>
				<Button size="sm" onclick={() => boostModal = {}}>+ Buat Event</Button>
			</div>
			<p class="boost-hint">Multiplier XP selama periode tertentu — misal 2x weekend. Berlaku untuk semua tenant kecuali di-set spesifik.</p>

			{#if boostModal}
				<Modal onclose={() => boostModal = null}>
					<div class="boost-form">
						<h3>{boostModal?.id ? 'Edit Event' : 'Buat Event Baru'}</h3>
						<label>Judul</label>
						<Input bind:value={boostModal.title} placeholder="2x XP Weekend" />
						<label>Multiplier</label>
						<Input type="number" step="0.5" min="1.5" bind:value={boostModal.multiplier} placeholder="2" />
						<label>Filter Reason (all = semua)</label>
						<Select bind:value={boostModal.reason_filter}>
							<option value="all">Semua aktivitas</option>
							<option value="lesson_complete">Lesson selesai</option>
							<option value="assignment_graded">Tugas dinilai</option>
							<option value="assessment_completed">Assessment</option>
							<option value="discussion_post">Diskusi</option>
						</Select>
						<label>Mulai (YYYY-MM-DD HH:MM)</label>
						<Input bind:value={boostModal.start_at} placeholder="2026-08-02 00:00" />
						<label>Selesai (YYYY-MM-DD HH:MM)</label>
						<Input bind:value={boostModal.end_at} placeholder="2026-08-03 23:59" />
						<label>Tenant (kosong = semua)</label>
						<Input bind:value={boostModal.tenant_id} placeholder="tenant id atau kosongkan" />
						<div class="boost-actions">
							<Button onclick={saveBoost} disabled={savingBoost}>Simpan</Button>
							<Button variant="ghost" onclick={() => boostModal = null}>Batal</Button>
						</div>
					</div>
				</Modal>
			{/if}

			{#if boostsLoading}
				<div class="loading"><Spinner /> Memuat...</div>
			{:else if boosts.length === 0}
				<EmptyState title="Belum ada event" description="Buat XP boost event pertama" />
			{:else}
				<Card>
					<CardContent>
						<Table class="boost-table">
							<TableHeader>
								<TableRow>
									<TableHead>Judul</TableHead>
									<TableHead>Multiplier</TableHead>
									<TableHead>Periode</TableHead>
									<TableHead>Status</TableHead>
									<TableHead>Aksi</TableHead>
								</TableRow>
							</TableHeader>
							<TableBody>
								{#each boosts as b}
									<TableRow>
										<TableCell><strong>{b.title}</strong></TableCell>
										<TableCell><span class="boost-mult">{b.multiplier}×</span></TableCell>
										<TableCell class="boost-period">{b.start_at} → {b.end_at}</TableCell>
										<TableCell>
											<span class:boost-active={b.enabled == 1} class:boost-inactive={b.enabled == 0}>
												{b.enabled == 1 ? 'Aktif' : 'Nonaktif'}
											</span>
										</TableCell>
										<TableCell>
											<Button variant="secondary" size="sm" onclick={() => toggleBoost(b)}>{b.enabled == 1 ? 'Nonaktifkan' : 'Aktifkan'}</Button>
											<Button variant="danger" size="sm" onclick={() => deleteBoost(b)}>Hapus</Button>
										</TableCell>
									</TableRow>
								{/each}
							</TableBody>
						</Table>
					</CardContent>
				</Card>
			{/if}
			</div>
			{/if}
		</div>

<ConfirmDialog
	open={confirmModal.open}
	title={confirmModal.title}
	message={confirmModal.message}
	confirmText={confirmModal.confirmText}
	onconfirm={confirmModal.action}
	oncancel={() => confirmModal.open = false}
/>

<style>
			/* Quests admin */
	.quest-date-picker { display: flex; align-items: center; gap: 8px; font-size: 14px; color: var(--text-secondary); }
	.quest-config-hint { font-size: 13px; color: var(--text-secondary); margin-bottom: 16px; }
	.quest-saved { color: var(--success); font-size: 13px; font-weight: 600; }
	.quest-config-input {
		width: 80px; padding: 6px 8px; border: 1px solid var(--border);
		border-radius: 8px; background: var(--surface); font-size: 14px;
	}
	.quest-config-check { width: 18px; height: 18px; accent-color: var(--accent); }
	/* Boost events */
	.boosts-section { margin-top: 20px; }
	.boost-header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 8px; }
	.boost-header h2 { margin: 0; }
	.boost-hint { font-size: 13px; color: var(--text-secondary); margin: 0 0 16px; }
	.boost-table { width: 100%; border-collapse: collapse; }
	.boost-table th, .boost-table td { text-align: left; padding: 10px 12px; border-bottom: 1px solid var(--border); font-size: 13px; }
	.boost-mult { font-weight: 700; color: var(--warning); }
	.boost-period { font-size: 12px; color: var(--text-secondary); }
	.boost-active { color: var(--success); font-weight: 600; }
	.boost-inactive { color: var(--danger); font-weight: 600; }
	.boost-form { display: flex; flex-direction: column; gap: 8px; padding: 8px 4px; }
	.boost-form label { font-size: 13px; font-weight: 600; color: var(--text); margin-top: 6px; }
	.boost-actions { display: flex; gap: 8px; margin-top: 16px; }
	.quest-date-picker input[type="date"] {
		padding: 6px 10px; border: 1px solid var(--border); border-radius: 8px;
		background: var(--surface); font-size: 14px;
	}
	.quest-totals { display: flex; gap: 16px; flex-wrap: wrap; margin-bottom: 20px; }
	.quest-stat-card {
		flex: 1; min-width: 160px; padding: 20px; background: var(--surface);
		border: 1px solid var(--border); border-radius: 12px; text-align: center;
	}
	.quest-stat-value { font-size: 28px; font-weight: 700; color: var(--accent); }
	.quest-stat-label { font-size: 13px; color: var(--text-secondary); margin-top: 4px; }
	.quest-summary-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 16px; }
	.quest-summary-card { padding: 16px; border: 1px solid var(--border); border-radius: 12px; background: var(--surface); }
	.quest-summary-icon { font-size: 24px; }
	.quest-summary-name { font-size: 14px; font-weight: 600; color: var(--text); margin: 6px 0 10px; text-transform: capitalize; }
	.quest-summary-bar { height: 8px; background: rgba(0,0,0,0.06); border-radius: 4px; overflow: hidden; }
	.quest-summary-fill { height: 100%; background: var(--success); border-radius: 4px; transition: width 0.4s; }
	.quest-summary-meta { display: flex; justify-content: space-between; font-size: 12px; color: var(--text-secondary); margin-top: 8px; }
	.quest-table-wrap { overflow-x: auto; }
	.quest-table { width: 100%; border-collapse: collapse; font-size: 14px; }
	.quest-table th { text-align: left; padding: 10px 12px; color: var(--text-secondary); font-weight: 600; font-size: 12px; text-transform: uppercase; letter-spacing: 0.05em; border-bottom: 1px solid var(--border); }
	.quest-table td { padding: 10px 12px; border-bottom: 1px solid var(--border); }
	.quest-user { font-weight: 600; color: var(--text); }
	.quest-user-email { font-size: 12px; color: var(--text-secondary); }
	.quest-status { padding: 3px 10px; border-radius: 999px; font-size: 12px; font-weight: 600; }
	.quest-status.claimed { background: rgba(34,197,94,0.12); color: var(--success); }
	.quest-status.ready { background: rgba(79,70,229,0.12); color: var(--accent); }
	.quest-status.pending { background: rgba(100,116,139,0.12); color: var(--text-secondary); }
	.quest-empty { text-align: center; color: var(--text-secondary); padding: 32px; }

	.gamification-page { max-width: 1100px; }
	h1 { font-size: 26px; font-weight: 700; margin-bottom: 0; }
	.header-row { display: flex; flex-direction: column; gap: 16px; margin-bottom: 20px; }
	.loading { text-align: center; padding: 60px; color: var(--text-secondary); display: flex; align-items: center; justify-content: center; gap: 8px; }

	.section-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 16px;
	}
	.section-header h2 { font-size: 18px; font-weight: 600; margin: 0; }

	/* Badge Grid */
	.badge-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
		gap: 12px;
	}
	.badge-card {
		display: flex;
		align-items: flex-start;
		gap: 14px;
		cursor: pointer;
		position: relative;
	}
	.badge-icon-large { font-size: 36px; line-height: 1; flex-shrink: 0; }
	.badge-info { flex: 1; min-width: 0; }
	.badge-name { font-weight: 600; font-size: 15px; color: var(--text); margin-bottom: 2px; }
	.badge-desc { font-size: 12px; color: var(--text-secondary); margin-bottom: 6px; }
	.badge-meta { display: flex; gap: 6px; align-items: center; flex-wrap: wrap; }
	.badge-criteria-val { font-size: 11px; color: var(--text-secondary); }
	.delete-btn {
		position: absolute;
		top: 0;
		right: 0;
		background: none;
		border: none;
		cursor: pointer;
		font-size: 16px;
		opacity: 0.5;
		padding: 4px;
	}
	.delete-btn:hover { opacity: 1; }

	/* XP Rules Table */
	.rules-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 14px;
	}
	.rules-table th {
		text-align: left;
		padding: 10px 12px;
		color: var(--text-secondary);
		font-weight: 600;
		font-size: 12px;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		border-bottom: 1px solid var(--border);
	}
	.rules-table td {
		padding: 10px 12px;
		border-bottom: 1px solid var(--border);
	}
	.xp-amount { font-weight: 700; color: var(--accent); }
	.desc-cell { color: var(--text-secondary); font-size: 13px; }
	.action-cell { white-space: nowrap; }
	.icon-btn {
		background: none;
		border: none;
		cursor: pointer;
		font-size: 16px;
		padding: 4px 6px;
		opacity: 0.6;
	}
	.icon-btn:hover { opacity: 1; }

	/* Settings Form */
	.settings-form {
		max-width: 480px;
		display: flex;
		flex-direction: column;
		gap: 16px;
	}
	.form-group { display: flex; flex-direction: column; gap: 4px; }
	.form-group label { font-weight: 600; font-size: 13px; color: var(--text); }
	.form-hint { font-size: 11px; color: var(--text-secondary); margin: 0; }
	.checkbox-group label {
		display: flex;
		align-items: center;
		gap: 8px;
		cursor: pointer;
	}
	.form-row { display: flex; gap: 12px; }
	.form-row .form-group { flex: 1; }
	.input {
		padding: 8px 12px;
		border: 1px solid var(--border);
		border-radius: 6px;
		background: var(--surface);
		color: var(--text);
		font-size: 14px;
	}
	input[type="checkbox"] { width: 16px; height: 16px; }

	/* Modal */
	.modal-overlay {
		position: fixed;
		inset: 0;
		background: rgba(0,0,0,0.6);
		display: flex;
		align-items: center;
		justify-content: center;
		z-index: 1000;
	}
	.modal-content {
		background: var(--surface);
		border: 1px solid var(--border);
		border-radius: 12px;
		padding: 24px;
		max-width: 480px;
		width: 90%;
		display: flex;
		flex-direction: column;
		gap: 14px;
	}
	.modal-content h3 { margin: 0; font-size: 18px; }
	.modal-actions { display: flex; justify-content: flex-end; gap: 8px; margin-top: 8px; }

	/* Level Preview */
	.level-preview { margin-top: 24px; }
	.level-preview h3 { font-size: 16px; font-weight: 600; margin-bottom: 12px; }
	.level-list { display: flex; flex-direction: column; gap: 6px; }
	.level-row {
		display: flex;
		align-items: center;
		gap: 10px;
		font-size: 13px;
	}
	.level-num { width: 110px; flex-shrink: 0; }
	.level-bar-track {
		flex: 1;
		height: 6px;
		background: var(--bg-secondary);
		border-radius: 3px;
		overflow: hidden;
	}
	.level-bar-fill {
		height: 100%;
		background: var(--accent);
		border-radius: 3px;
		transition: width 0.3s;
	}
	.level-xp { width: 80px; text-align: right; color: var(--text-secondary); font-size: 12px; }

	/* Leaderboard Table */
	.leaderboard-table {
		width: 100%;
		border-collapse: collapse;
		font-size: 14px;
	}
	.leaderboard-table th {
		text-align: left;
		padding: 10px 12px;
		color: var(--text-secondary);
		font-weight: 600;
		font-size: 12px;
		text-transform: uppercase;
		letter-spacing: 0.05em;
		border-bottom: 1px solid var(--border);
	}
	.leaderboard-table td {
		padding: 10px 12px;
		border-bottom: 1px solid var(--border);
	}
	.leaderboard-row:hover { background: var(--hover); }
	.leaderboard-row.highlight {
		background: var(--accent-dim);
		position: relative;
	}
	.col-rank { width: 60px; }
	.rank-badge { font-size: 16px; font-weight: 700; color: var(--text-secondary); }
	.rank-badge.top3 { font-size: 20px; }
	.col-user { min-width: 180px; }
	.user-info { display: flex; align-items: center; gap: 10px; }
	.avatar { width: 32px; height: 32px; border-radius: 50%; object-fit: cover; }
	.avatar-placeholder {
		width: 32px; height: 32px; border-radius: 50%;
		background: var(--accent-dim); color: var(--accent);
		display: flex; align-items: center; justify-content: center;
		font-weight: 700; font-size: 14px;
	}
	.display-name { font-weight: 600; color: var(--text); }
	.col-xp { min-width: 100px; }
	.xp-value { font-weight: 700; font-size: 15px; color: var(--text); }
	.xp-label { font-size: 11px; color: var(--text-secondary); margin-left: 2px; }
	.col-level { width: 100px; }
	.level-badge { font-size: 13px; font-weight: 600; color: var(--accent); }
	.col-streak { width: 120px; }
	.streak-value { font-size: 13px; font-weight: 500; }
	.streak-value.dim { color: var(--text-secondary); }

	@media (max-width: 768px) {
		.col-level, .col-streak { display: none; }
		.col-user { min-width: 120px; }
	}
</style>
