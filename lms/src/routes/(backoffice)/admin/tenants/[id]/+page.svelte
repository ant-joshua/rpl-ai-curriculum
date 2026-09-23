<script lang="ts">
	import { onMount } from 'svelte';
	import { page } from '$app/stores';
	import { goto } from '$app/navigation';
	import { Badge, Button, Card, Textarea, ConfirmDialog, toast } from '$lib/components/ui';
	import { useConfirmDialog } from '$lib/composables';

	let tenant: any = null;
	let loading = true;
	let error = '';
	let config = '';
	let saved = false;
	let features = $state<Record<string, boolean>>({});

	const FEATURE_META: { key: string; label: string; icon: string; desc: string }[] = [
		{ key: 'gamification', label: 'Gamification', icon: '🎮', desc: 'XP, level, badge, streak (master switch)' },
		{ key: 'daily_quests', label: 'Quest Harian', icon: '📜', desc: 'Panel quest harian + claim XP' },
		{ key: 'leaderboard', label: 'Leaderboard', icon: '🏆', desc: 'Papan skor global + per-path' },
		{ key: 'practice_mode', label: 'Practice Mode', icon: '📝', desc: 'Latihan ulang soal salah' },
		{ key: 'certificates', label: 'Sertifikat', icon: '📜', desc: 'Generate sertifikat kelulusan' },
		{ key: 'discussions', label: 'Diskusi', icon: '💬', desc: 'Thread diskusi per pelajaran' },
	];

	let tenantId = $derived($page.params.id);

	onMount(() => loadTenant());

	async function loadTenant() {
		loading = true;
		try {
			const res = await fetch(`/api/admin/tenants/${tenantId}`);
			if (!res.ok) {
				error = 'Tenant tidak ditemukan';
				loading = false;
				return;
			}
			tenant = await res.json();
			config = JSON.stringify(JSON.parse(tenant.config || '{}'), null, 2);
			const parsedFeatures = JSON.parse(tenant.features || '{}');
			features = { gamification: true, daily_quests: true, leaderboard: true, practice_mode: true, certificates: true, discussions: true, ...parsedFeatures };
			loading = false;
		} catch {
			error = 'Gagal memuat data';
			loading = false;
		}
	}

	async function saveFeatures() {
		saved = false;
		const res = await fetch(`/api/admin/tenants/${tenantId}`, {
			method: 'PUT',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ features: JSON.stringify(features) }),
		});
		if (res.ok) {
			saved = true;
			error = '';
			setTimeout(() => saved = false, 3000);
		} else {
			const data = await res.json();
			error = data.error || 'Gagal menyimpan';
		}
	}

	async function saveConfig() {
		saved = false;
		try {
			JSON.parse(config);
		} catch {
			error = 'Format JSON tidak valid';
			return;
		}
		const res = await fetch(`/api/admin/tenants/${tenantId}`, {
			method: 'PUT',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ config }),
		});
		if (res.ok) {
			saved = true;
			error = '';
			setTimeout(() => saved = false, 3000);
		} else {
			const data = await res.json();
			error = data.error || 'Gagal menyimpan';
		}
	}

	async function toggleActive() {
		const action = tenant.is_active ? 'deactivate' : 'activate';
		const res = await fetch(`/api/admin/tenants/${tenantId}/${action}`, { method: 'POST' });
		if (res.ok) {
			tenant.is_active = !tenant.is_active;
		}
	}

	const deleteTenantConfirm = useConfirmDialog({
		title: 'Hapus Tenant?',
		message: 'Yakin hapus tenant ini? Data terkait akan ikut terhapus.',
		confirmText: '🗑️ Hapus Tenant',
		variant: 'danger',
		onConfirm: async () => {
			const res = await fetch(`/api/admin/tenants/${tenantId}`, { method: 'DELETE' });
			if (res.ok) {
				toast.success('Tenant berhasil dihapus');
				goto('/admin/tenants');
			} else {
				throw new Error('Gagal menghapus tenant');
			}
		}
	});
  import { t } from '$lib/stores/i18n';
</script>

<div class="page">
	{#if loading}
		<Card><div class="skeleton"></div></Card>
	{:else if error}
		<Card><div class="error">{error}</div></Card>
	{:else if tenant}
		<div class="header">
			<div>
				<h1>{tenant.name}</h1>
				<div class="meta">
					<code>/t/{tenant.slug}/</code>
					<Badge variant={tenant.type === 'lms' ? 'primary' : 'success'}>{tenant.type}</Badge>
					<span class="status" class:active={tenant.is_active}>{tenant.is_active ? 'Aktif' : 'Nonaktif'}</span>
				</div>
			</div>
			<div class="header-actions">
				<Button class="btn-small" onclick={toggleActive}>
					{tenant.is_active ? 'Nonaktifkan' : 'Aktifkan'}
				</Button>
				<Button variant="danger" class="btn-small" onclick={() => deleteTenantConfirm.ask(tenantId)}>{t('common.delete')}</Button>
			</div>
		</div>

		<Card>
			<h2>Konfigurasi Grade</h2>
			<div class="config-grid">
				<div class="config-item">
					<label>Bobot PH</label>
					<input type="number" bind:value={gradeWeights.ph} min="0" max="100" />
				</div>
			</div>
		</Card>

		<Card>
			<h2>Fitur Tenant</h2>
			<p class="feature-hint">Aktifkan/nonaktifkan modul untuk tenant ini. Sekolah yang gak mau gamification bisa matiin di sini.</p>
			<div class="feature-grid">
				{#each FEATURE_META as f (f.key)}
					<label class="feature-toggle">
						<input type="checkbox" bind:checked={features[f.key]} />
						<div class="feature-info">
							<span class="feature-icon">{f.icon}</span>
							<div>
								<div class="feature-label">{f.label}</div>
								<div class="feature-desc">{f.desc}</div>
							</div>
						</div>
					</label>
				{/each}
			</div>
			<div class="actions">
				<Button variant="primary" onclick={saveFeatures}>Simpan Fitur</Button>
				{#if saved}<span class="saved">✓ Tersimpan</span>{/if}
			</div>
		</Card>

		<Card>
			<h2>Raw Config (JSON)</h2>
<Textarea bind:value={config} rows={12} class="config-json" />
			<div class="actions">
				<Button variant="primary" onclick={saveConfig}>Simpan Config</Button>
				{#if saved}<span class="saved">✓ Tersimpan</span>{/if}
			</div>
		</Card>

		<Card>
			<h2>Preview Tenant</h2>
			<p>Kunjungi <a href="/t/{tenant.slug}/dashboard" target="_blank">/t/{tenant.slug}/dashboard</a> untuk melihat halaman tenant.</p>
		</Card>
	{/if}
</div>

<ConfirmDialog {...deleteTenantConfirm.dialogProps} />

<script context="module" lang="ts">
	let gradeWeights = $state({ ph: 60, pts: 20, pas: 20 });
</script>

<style>
	.page { padding: 2rem; max-width: 800px; margin: 0 auto; }
	.header { display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 1.5rem; }
	h1 { margin: 0; font-size: 1.5rem; color: var(--text-primary); }
	.meta { display: flex; align-items: center; gap: 0.75rem; margin-top: 0.5rem; font-size: 0.85rem; color: var(--text-secondary); }
	code { background: var(--bg-code); padding: 0.2rem 0.5rem; border-radius: 4px; }
	.status { display: inline-flex; align-items: center; gap: 0.35rem; }
	.status::before { content: ''; width: 8px; height: 8px; border-radius: 50%; background: var(--danger); }
	.status.active::before { background: var(--success); }
	.card { background: var(--bg-card); border: 1px solid var(--border); border-radius: 12px; padding: 1.5rem; margin-bottom: 1rem; }
	.card h2 { margin: 0 0 1rem; font-size: 1rem; color: var(--text-primary); }
	.config-json { width: 100%; background: var(--bg-code); border: 1px solid var(--border); border-radius: 8px; padding: 0.8rem; font-family: monospace; font-size: 0.85rem; color: var(--text-primary); resize: vertical; }
	.actions { display: flex; align-items: center; gap: 0.75rem; margin-top: 1rem; }
	.btn-primary { padding: 0.5rem 1rem; background: var(--accent); color: white; border: none; border-radius: 8px; cursor: pointer; }
	.btn-small { padding: 0.4rem 0.8rem; background: var(--bg-code); color: var(--text-primary); border: 1px solid var(--border); border-radius: 6px; cursor: pointer; font-size: 0.85rem; }
	.btn-danger { color: var(--danger); border-color: var(--danger); }
	.saved { color: var(--success); font-size: 0.85rem; }
	.error { color: var(--danger); }
	.header-actions { display: flex; gap: 0.5rem; }
	.feature-hint { font-size: 0.85rem; color: var(--text-secondary); margin: -0.5rem 0 1rem; }
	.feature-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(240px, 1fr)); gap: 0.75rem; }
	.feature-toggle {
		display: flex; align-items: flex-start; gap: 0.75rem; padding: 0.75rem;
		border: 1px solid var(--border); border-radius: 10px; cursor: pointer;
		background: var(--bg-card);
		transition: border-color 0.2s, background 0.2s;
	}
	.feature-toggle:hover { border-color: var(--accent); }
	.feature-toggle input[type="checkbox"] { margin-top: 4px; accent-color: var(--accent); width: 18px; height: 18px; }
	.feature-info { display: flex; gap: 0.5rem; }
	.feature-icon { font-size: 1.2rem; }
	.feature-label { font-weight: 600; font-size: 0.9rem; color: var(--text-primary); }
	.feature-desc { font-size: 0.75rem; color: var(--text-secondary); margin-top: 2px; }
</style>
