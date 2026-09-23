<script lang="ts">
	import { onMount } from 'svelte';
	import { browser } from '$app/environment';
	import { page } from '$app/stores';
	import { PageHeader, Card, CardContent, Button, Spinner, Alert, Select, Textarea, toast } from '$lib/components/ui';
	import { parseMarkdown } from '$lib/utils/markdown';

	let { data }: { data: import('./$types').PageData } = $props();

	let docType = $derived(String(($page.params as Record<string, string>).type || ''));
	let generating = $state(false);
	let output = $state('');
	let error = $state('');

	// Form
	let subject = $state('');
	let grade = $state('X');
	let topic = $state('');
	let curriculumId = $state('');
	let curricula = $state<any[]>([]);

	onMount(() => {
		if (!browser) return;
		fetch('/api/curricula')
			.then((r) => r.json())
			.then((j) => {
				if (j.success) curricula = j.data || [];
			})
			.catch(() => {});
		// Prefill subject from ?subject= query (Generate Ulang from bank)
		const qs = new URLSearchParams(window.location.search);
		if (qs.get('subject')) subject = qs.get('subject') || '';
	});

	const grades = ['Kelas 1', 'Kelas 2', 'Kelas 3', 'Kelas 4', 'Kelas 5', 'Kelas 6', 'Kelas 7', 'Kelas 8', 'Kelas 9', 'Kelas 10', 'Kelas 11', 'Kelas 12'];

	const TITLES: Record<string, string> = {
		atp: 'Generate ATP',
		modul_ajar: 'Generate Modul Ajar',
		lkpd: 'Generate LKPD',
		soal: 'Generate Soal',
		rubrik: 'Generate Rubrik',
		ppt: 'Generate PPT',
	};

	async function generate() {
		if (!subject.trim() || !topic.trim()) {
			error = 'Isi mapel dan materi dulu';
			return;
		}
		generating = true;
		error = '';
		output = '';
		try {
			const res = await fetch('/api/aiedu/generate', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ doc_type: docType, subject: subject.trim(), grade, topic: topic.trim(), curriculum_id: curriculumId || undefined }),
			});
			const json = await res.json();
			if (json.success) {
				output = json.data.output;
				lastGenId = json.data.id || '';
			} else {
				error = json.error || 'Gagal generate';
			}
		} catch {
			error = 'Gagal menghubungi AI';
		} finally {
			generating = false;
		}
	}

	function downloadMd() {
		if (!output) return;
		const blob = new Blob([output], { type: 'text/markdown' });
		const url = URL.createObjectURL(blob);
		const a = document.createElement('a');
		a.href = url;
		a.download = `${docType}-${subject.toLowerCase().replace(/\s+/g, '-')}.md`;
		a.click();
		URL.revokeObjectURL(url);
	}

	function copyOutput() {
		if (!output) return;
		navigator.clipboard.writeText(output);
		toast.success('Tersalin ke clipboard');
	}

	// Import generated soal to question bank
	let importing = $state(false);

	async function importToQBank() {
		if (!lastGenId) { toast.error('Generate dulu sebelum import'); return; }
		// Ensure saved to bank first
		if (!output) return;
		importing = true;
		try {
			// 1. Save to bank to get document_id
			const saveRes = await fetch(`/api/aiedu/generations/${lastGenId}/save-to-bank`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ subject: subject.trim(), curriculum_id: curriculumId || undefined }),
			});
			const saveJson = await saveRes.json();
			if (!saveJson.success) { toast.error(saveJson.error || 'Gagal simpan ke bank'); return; }
			const docId = saveJson.data.id;
			// 2. Import into question bank
			const res = await fetch('/api/aiedu/soal/import', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ document_id: docId }),
			});
			const json = await res.json();
			if (json.success) toast.success(`${json.data.count} soal di-import ke Question Bank ✅`);
			else toast.error(json.error || 'Gagal import');
		} catch { toast.error('Gagal import'); } finally { importing = false; }
	}

	// Track last generation id for save-to-bank
	let lastGenId = $state('');
	let savingBank = $state(false);

	// Generate soal langsung dari materi yang di-paste
	let material = $state('');
	let questionCount = $state(10);
	let generatingFromMaterial = $state(false);

	async function generateFromMaterial() {
		if (!material.trim() || material.trim().length < 50) {
			error = 'Paste materi dulu (minimal 50 karakter)';
			return;
		}
		generatingFromMaterial = true;
		error = '';
		try {
			const res = await fetch('/api/aiedu/soal/generate', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					material: material.trim(),
					subject: subject.trim(),
					grade,
					topic: topic.trim(),
					count: questionCount,
					course_offering_id: curriculumId || undefined,
				}),
			});
			const json = await res.json();
			if (json.success) {
				toast.success(`✅ ${json.data.count} soal berhasil dibuat dari materi dan masuk Question Bank!`);
				material = '';
			} else {
				error = json.error || 'Gagal generate';
			}
		} catch {
			error = 'Gagal menghubungi AI';
		} finally {
			generatingFromMaterial = false;
		}
	}

	async function saveToBank() {
		if (!lastGenId) return;
		savingBank = true;
		try {
			const res = await fetch(`/api/aiedu/generations/${lastGenId}/save-to-bank`, {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({
					subject: subject.trim(),
					curriculum_id: curriculumId || undefined,
				}),
			});
			const json = await res.json();
			if (json.success) toast.success('Disimpan ke Bank Materi');
			else toast.error(json.error || 'Gagal simpan');
		} catch { toast.error('Gagal simpan ke bank'); } finally { savingBank = false; }
	}
</script>

<PageHeader title={TITLES[docType] || 'Generator'} subtitle="Isi form, AI menyusun dokumen perangkat ajar" />

<div class="gen-layout">
	<div class="gen-form">
		<Card>
			<CardContent>
				<label class="field">
					<span>Mata Pelajaran *</span>
					<input type="text" bind:value={subject} placeholder="Contoh: Informatika, Matematika, IPA..." />
				</label>
				<label class="field">
					<span>Kurikulum</span>
					<Select bind:value={curriculumId}>
						<option value="">Default (Kurikulum Merdeka)</option>
						{#each curricula as c}
							<option value={c.id}>{c.name}{c.is_default ? ' (default)' : ''}</option>
						{/each}
					</Select>
				</label>
				<label class="field">
					<span>Kelas / Fase</span>
					<Select bind:value={grade}>
						{#each grades as g}<option value={g}>{g}</option>{/each}
					</Select>
				</label>
				<label class="field">
					<span>Materi / Topik *</span>
					<Textarea bind:value={topic} rows={4} placeholder="Contoh: Perulangan dalam Python, Persamaan Kuadrat, Sistem Pencernaan..." />
				</label>
				<Button variant="primary" fullWidth onclick={generate} loading={generating}>
					✨ Generate
				</Button>
				{#if error}
					<Alert variant="danger" class="gen-error">{error}</Alert>
				{/if}
				{#if docType === 'soal'}
					<div class="material-gen">
						<div class="material-gen-title">🧠 Generate Soal dari Materi</div>
						<p class="material-gen-hint">Paste/upload materi belajar — AI langsung buat soal + kunci ke Question Bank, tanpa review.</p>
						<Textarea
							bind:value={material}
							rows={6}
							placeholder="Tempel isi materi di sini (teks pelajaran, ringkasan, catatan)..."
							class="material-input"
						/>
						<label class="material-count">
							<span>Jumlah soal:</span>
							<input type="number" min="3" max="20" bind:value={questionCount} class="count-input" />
						</label>
						<Button variant="primary" fullWidth onclick={generateFromMaterial} loading={generatingFromMaterial}>
							⚡ Generate + Simpan ke QBank
						</Button>
					</div>
				{/if}
			</CardContent>
		</Card>
	</div>

	<div class="gen-result">
		{#if generating}
			<div class="center"><Spinner /> <span class="gen-loading">AI sedang menyusun dokumen...</span></div>
		{:else if output}
			<div class="result-toolbar">
				<Button size="sm" variant="primary" onclick={downloadMd}>⬇️ Download .md</Button>
				<Button size="sm" variant="secondary" onclick={copyOutput}>📋 Salin</Button>
				<Button size="sm" variant="secondary" onclick={saveToBank} loading={savingBank}>📚 Simpan ke Bank</Button>
				{#if docType === 'soal'}
					<Button size="sm" variant="outline" onclick={importToQBank} loading={importing}>🧩 Import ke QBank</Button>
				{/if}
			</div>
			<Card>
				<CardContent>
					<div class="md-preview">{@html parseMarkdown(output)}</div>
				</CardContent>
			</Card>
		{:else}
			<Card>
				<CardContent>
					<p class="placeholder">Hasil generate akan muncul di sini.<br />Isi form di kiri lalu klik Generate.</p>
				</CardContent>
			</Card>
		{/if}
	</div>
</div>

<style>
	.gen-layout { display: grid; grid-template-columns: 340px 1fr; gap: 18px; align-items: start; }
	.field { display: flex; flex-direction: column; gap: 4px; font-size: 13px; margin-bottom: 14px; }
	.field input, .field select, .field textarea {
		padding: 9px 11px; border: 1px solid var(--border); border-radius: 8px;
		font-size: 14px; font-family: inherit; width: 100%; box-sizing: border-box;
	}
	.gen-error { margin-top: 10px; }
	.material-gen { margin-top: 18px; padding-top: 16px; border-top: 1px dashed var(--border); }
	.material-gen-title { font-size: 13px; font-weight: 700; margin-bottom: 4px; }
	.material-gen-hint { font-size: 12px; color: var(--text-muted); margin: 0 0 10px; line-height: 1.5; }
	.material-input { width: 100%; padding: 9px 11px; border: 1px solid var(--border); border-radius: 8px; font-size: 13px; font-family: inherit; box-sizing: border-box; resize: vertical; }
	.material-count { display: flex; align-items: center; gap: 8px; font-size: 12px; margin: 10px 0; }
	.count-input { width: 70px; padding: 6px 8px; border: 1px solid var(--border); border-radius: 6px; font-size: 13px; font-family: inherit; }
	.center { display: flex; flex-direction: column; align-items: center; gap: 12px; padding: 60px 0; }
	.gen-loading { font-size: 13px; color: var(--text-muted); }
	.result-toolbar { display: flex; gap: 8px; margin-bottom: 12px; }
	.md-preview { font-size: 14px; line-height: 1.7; overflow-x: auto; }
	.md-preview :global(h1) { font-size: 22px; }
	.md-preview :global(h2) { font-size: 18px; margin-top: 20px; }
	.md-preview :global(h3) { font-size: 15px; }
	.md-preview :global(table) { border-collapse: collapse; width: 100%; margin: 12px 0; }
	.md-preview :global(th), .md-preview :global(td) { border: 1px solid var(--border); padding: 8px 10px; font-size: 13px; }
	.md-preview :global(th) { background: var(--surface); }
	.md-preview :global(pre) { background: var(--text); color: var(--border); padding: 14px; border-radius: 8px; overflow-x: auto; }
	.md-preview :global(code) { font-family: monospace; font-size: 13px; }
	.placeholder { text-align: center; color: var(--text-muted); font-size: 14px; padding: 50px 20px; line-height: 1.8; }

	@media (max-width: 768px) {
		.gen-layout { grid-template-columns: 1fr; }
	}
</style>
