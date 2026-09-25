<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	type ActiveTab = 'money' | 'localization' | 'temporal';
	let activeTab = $state<ActiveTab>('money');

	// --- Tab 1: Floating Point & Precision ---
	let floatA = $state(0.1);
	let floatB = $state(0.2);
	let rawFloatSum = $derived(floatA + floatB);
	let hasFloatError = $derived(rawFloatSum !== 0.3 && (floatA === 0.1 && floatB === 0.2));

	// Minor units (Cents / Integer)
	let minorA = $derived(Math.round(floatA * 100));
	let minorB = $derived(Math.round(floatB * 100));
	let minorSum = $derived(minorA + minorB);
	let safeFloatResult = $derived((minorSum / 100).toFixed(2));

	// Banker's Rounding vs Half-Up Simulation
	const testSet = [0.5, 1.5, 2.5, 3.5, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5];
	const trueTheoreticalSum = testSet.reduce((a, b) => a + b, 0); // 50.0

	function standardRound(num: number): number {
		return Math.round(num); // Half-up (bias upwards)
	}

	function bankersRound(num: number): number {
		const floor = Math.floor(num);
		const diff = num - floor;
		if (Math.abs(diff - 0.5) < 0.0000001) {
			return floor % 2 === 0 ? floor : floor + 1;
		}
		return Math.round(num);
	}

	let standardRoundedSum = $derived(testSet.map(standardRound).reduce((a, b) => a + b, 0));
	let bankersRoundedSum = $derived(testSet.map(bankersRound).reduce((a, b) => a + b, 0));
	let standardBias = $derived(standardRoundedSum - trueTheoreticalSum);
	let bankersBias = $derived(bankersRoundedSum - trueTheoreticalSum);

	// --- Tab 2: Localization & Currency ---
	interface LocalePreset {
		id: string;
		name: string;
		locale: string;
		currency: string;
		zeroDecimal: boolean;
	}

	const LOCALES: LocalePreset[] = [
		{ id: 'id-ID', name: 'Indonesia (IDR)', locale: 'id-ID', currency: 'IDR', zeroDecimal: true },
		{ id: 'en-US', name: 'United States (USD)', locale: 'en-US', currency: 'USD', zeroDecimal: false },
		{ id: 'de-DE', name: 'Germany / Eurozone (EUR)', locale: 'de-DE', currency: 'EUR', zeroDecimal: false },
		{ id: 'ja-JP', name: 'Japan (JPY)', locale: 'ja-JP', currency: 'JPY', zeroDecimal: true },
		{ id: 'en-GB', name: 'United Kingdom (GBP)', locale: 'en-GB', currency: 'GBP', zeroDecimal: false },
		{ id: 'ar-SA', name: 'Saudi Arabia (SAR)', locale: 'ar-SA', currency: 'SAR', zeroDecimal: false },
	];

	let selectedLocaleId = $state('id-ID');
	let currencyAmount = $state(1500750.5);

	let currentLocale = $derived(LOCALES.find((l) => l.id === selectedLocaleId) || LOCALES[0]);

	let formattedCurrency = $derived.by(() => {
		try {
			return new Intl.NumberFormat(currentLocale.locale, {
				style: 'currency',
				currency: currentLocale.currency,
				minimumFractionDigits: currentLocale.zeroDecimal ? 0 : 2,
				maximumFractionDigits: currentLocale.zeroDecimal ? 0 : 2,
			}).format(currencyAmount);
		} catch (err) {
			return 'Format Error';
		}
	});

	let formattedParts = $derived.by(() => {
		try {
			const parts = new Intl.NumberFormat(currentLocale.locale, {
				style: 'currency',
				currency: currentLocale.currency,
			}).formatToParts(currencyAmount);
			return parts;
		} catch {
			return [];
		}
	});

	let groupSeparator = $derived(
		formattedParts.find((p) => p.type === 'group')?.value || '(none)'
	);
	let decimalSeparator = $derived(
		formattedParts.find((p) => p.type === 'decimal')?.value || '(none)'
	);

	// --- Tab 3: Temporal Lab (TIMESTAMPTZ vs Epoch ms) ---
	let selectedDate = $state(new Date().toISOString());
	let parsedDate = $derived(new Date(selectedDate));
	let currentEpochMs = $derived(parsedDate.getTime());
	let currentEpochSec = $derived(Math.floor(currentEpochMs / 1000));
	let currentIsoUtc = $derived(parsedDate.toISOString());

	let benchmarkRunning = $state(false);
	let epochMathDurationMs = $state<number | null>(null);
	let dateParseDurationMs = $state<number | null>(null);

	function runTemporalBenchmark() {
		benchmarkRunning = true;
		const iterations = 50000;
		const testEpoch = Date.now();
		const testIso = new Date().toISOString();

		setTimeout(() => {
			// Benchmark 1: Epoch integer arithmetic
			const startEpoch = performance.now();
			let dummy1 = 0;
			for (let i = 0; i < iterations; i++) {
				if (testEpoch - 100000 > 0) dummy1++;
			}
			const endEpoch = performance.now();
			epochMathDurationMs = Math.round((endEpoch - startEpoch) * 100) / 100;

			// Benchmark 2: Date parsing & construction
			const startDate = performance.now();
			let dummy2 = 0;
			for (let i = 0; i < iterations; i++) {
				const d = new Date(testIso).getTime();
				if (d - 100000 > 0) dummy2++;
			}
			const endDate = performance.now();
			dateParseDurationMs = Math.round((endDate - startDate) * 100) / 100;

			benchmarkRunning = false;
			addToast(`Benchmark 50,000 iterasi selesai! Epoch math ${Math.round((dateParseDurationMs / (epochMathDurationMs || 0.1)))}x lebih cepat.`, 'success');
		}, 50);
	}

	// Decision Matrix Helper
	type UseCaseCategory = 'audit' | 'ratelimit' | 'calendar' | 'api' | 'protobuf';
	let selectedUseCase = $state<UseCaseCategory>('audit');

	const USE_CASES: Record<UseCaseCategory, { title: string; rec: string; why: string; ddl: string }> = {
		audit: {
			title: 'Audit Logs & DB Timestamps (created_at, updated_at)',
			rec: 'TIMESTAMPTZ (ISO 8601 dengan Timezone)',
			why: 'PostgreSQL TIMESTAMPTZ menyimpan titik absolut UTC sambil memvalidasi format tanggal secara presisi. Sangat mudah diinspeksi oleh DBA & auditor compliance tanpa kalkulator epoch.',
			ddl: 'CREATE TABLE orders (\n  id UUID PRIMARY KEY,\n  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),\n  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()\n);',
		},
		ratelimit: {
			title: 'High-Throughput Rate Limiting & Redis Sliding Window',
			rec: 'Timestamp in ms (Epoch BIGINT / Number)',
			why: 'Redis ZREMRANGEBYSCORE dan window check `now - 60000` mengeksekusi komparasi integer 64-bit murni. Zero CPU parsing overhead di high concurrency (100k+ rps).',
			ddl: '-- Redis CLI\nZADD ratelimit:user_44 1758792600000 "req_uuid_1"\nZREMRANGEBYSCORE ratelimit:user_44 -inf (1758792600000 - 60000)',
		},
		calendar: {
			title: 'Jadwal Masa Depan Terikat Waktu Lokal (Flight / Meeting)',
			rec: 'Wall-Clock Local Time + IANA Timezone ID',
			why: 'Jangan gunakan UTC atau Epoch untuk jadwal masa depan 6 bulan ke depan! Aturan Daylight Saving Time (DST) atau perubahan zona waktu pemerintah akan menggeser jam meeting lokal jika disimpan dalam UTC murni.',
			ddl: 'CREATE TABLE recurring_meetings (\n  id SERIAL PRIMARY KEY,\n  scheduled_time TIME NOT NULL,           -- e.g. "09:00:00"\n  timezone TEXT NOT NULL                  -- e.g. "America/New_York"\n);',
		},
		api: {
			title: 'Public REST & GraphQL APIs (External Consumers)',
			rec: 'ISO 8601 / RFC 3339 String (e.g. 2026-09-25T09:30:00Z)',
			why: 'Standar de-facto industri (OpenAPI, JSON Schema, Stripe, AWS). Human-readable, menghindari kebingungan apakah integer berupa detik atau milidetik.',
			ddl: '{\n  "id": "ord_9182",\n  "amount_cents": 150000,\n  "currency": "IDR",\n  "created_at": "2026-09-25T09:30:00.000Z"\n}',
		},
		protobuf: {
			title: 'Protobuf / gRPC / IoT Low-Bandwidth Streaming',
			rec: 'int64 Epoch Milliseconds / Microseconds',
			why: 'Ukuran payload wire hanya 8 bytes fixed/varint dibandingkan 24–30 bytes string ISO 8601. Menghemat bandwidth hingga 70% pada high-frequency telemetry.',
			ddl: 'syntax = "proto3";\nmessage SensorReading {\n  string sensor_id = 1;\n  int64 timestamp_ms = 2;\n  double value = 3;\n}',
		},
	};
</script>

<svelte:head>
	<title>Money, Precision & Temporal Inspector | NextWork</title>
</svelte:head>

<div class="lab-page">
	<div class="top-nav">
		<a href="/tools" class="btn-back">← Kembali ke Tools</a>
		<div class="brand-tag">📐 DATA INTEGRITY & FINANCIAL SYSTEMS</div>
	</div>

	<header class="header">
		<div class="header-pre">IEEE 754 · INTL LOCALIZATION · RFC 3339 TEMPORAL PATTERNS</div>
		<h1 class="page-title">Money, Precision & Temporal Inspector</h1>
		<p class="page-subtitle">
			Panduan arsitektural dan simulator interaktif untuk menangani <strong>IEEE 754 Floating-Point bug</strong>, kalkulasi keuangan berbasis <strong>Minor Units & Banker's Rounding</strong>, formatting <strong>Multicurrency Localization</strong>, serta keputusan penggunaan <strong>TIMESTAMPTZ vs Epoch Milliseconds</strong>.
		</p>
	</header>

	<!-- Nav Tabs -->
	<div class="tabs-nav">
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'money'}
			onclick={() => activeTab = 'money'}
		>
			💰 1. Floating Point vs Financial Precision
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'localization'}
			onclick={() => activeTab = 'localization'}
		>
			🌍 2. Global Currency & Localization
		</button>
		<button
			type="button"
			class="tab-btn"
			class:active={activeTab === 'temporal'}
			onclick={() => activeTab = 'temporal'}
		>
			⏱️ 3. TIMESTAMPTZ vs Epoch in ms
		</button>
	</div>

	<!-- TAB 1: MONEY PRECISION -->
	{#if activeTab === 'money'}
		<div class="tab-content">
			<!-- Float Exploit Box -->
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🚨 Bahaya Binary Floating Point (IEEE 754) pada Uang</h3>
					<span class="badge-danger">CRITICAL ANTI-PATTERN</span>
				</div>
				<p class="card-desc">
					Komputer tidak dapat merepresentasikan pecahan desimal seperti <code>0.1</code> atau <code>0.2</code> secara eksak dalam basis biner (berujung pada pecahan biner berulang tak hingga). Akumulasi selisih 1 sen pada jutaan transaksi akan merusak pembukuan general ledger!
				</p>

				<div class="calc-row">
					<div class="input-wrap">
						<label class="lbl">Nilai A (Float):</label>
						<input type="number" step="0.05" class="num-input mono" bind:value={floatA} />
					</div>
					<div class="math-op">+</div>
					<div class="input-wrap">
						<label class="lbl">Nilai B (Float):</label>
						<input type="number" step="0.05" class="num-input mono" bind:value={floatB} />
					</div>
				</div>

				<div class="comparison-grid">
					<div class="res-box res-bad">
						<div class="res-label">❌ Native JavaScript Float Math (Dilarang):</div>
						<div class="res-code mono">{floatA} + {floatB} = {rawFloatSum}</div>
						{#if hasFloatError}
							<div class="alert-exploit">
								⚠️ Terdeteksi Floating Point Artifact (<code>0.30000000000000004</code>)! Jika dibandingkan dengan <code>=== 0.3</code> hasilnya adalah <strong>FALSE</strong>.
							</div>
						{/if}
					</div>

					<div class="res-box res-good">
						<div class="res-label">✅ Minor Units / Cents Integer Math (Wajib):</div>
						<div class="res-code mono">
							{minorA} cents + {minorB} cents = {minorSum} cents (${safeFloatResult})
						</div>
						<div class="alert-safe">
							🛡️ Menggunakan integer integer terkecil (Minor Unit/Sen/Satoshi) menghilangkan potensi kesalahan presisi floating point secara total.
						</div>
					</div>
				</div>
			</div>

			<!-- Banker's Rounding vs Half-Up -->
			<div class="card">
				<h3 class="card-title">⚖️ Banker's Rounding (Half to Even) vs Standard Rounding</h3>
				<p class="card-desc">
					Fungsi pembulatan biasa (<code>Math.round</code>) selalu membulatkan angka <code>.5</code> ke atas. Pada 1.000.000 transaksi komisi perbankan, pembulatan selalu ke atas menciptakan <strong>bias inflasi statistik</strong> yang merugikan salah satu pihak. Standard <strong>IEEE 754 & GAAP</strong> mewajibkan <em>Half to Even</em>.
				</p>

				<div class="round-demo-grid">
					<div class="round-col">
						<h4 class="col-head">Contoh Sampel Angka:</h4>
						<div class="test-set mono">[{testSet.join(', ')}]</div>
						<div class="sum-box">
							<span>Jumlah Eksak Sebenarnya:</span>
							<strong class="mono">{trueTheoreticalSum.toFixed(1)}</strong>
						</div>
					</div>

					<div class="round-col col-bad">
						<h4 class="col-head bad">Standard Rounding (Math.round)</h4>
						<p class="col-desc">Semua <code>.5</code> dibulatkan ke atas (0.5→1, 1.5→2, 2.5→3).</p>
						<div class="sum-box">
							<span>Hasil Penjumlahan:</span>
							<strong class="mono bad">{standardRoundedSum}</strong>
						</div>
						<div class="bias-indicator bad">
							Statistik Bias Akumulasi: +{standardBias} (+{((standardBias / trueTheoreticalSum) * 100).toFixed(0)}% Error!)
						</div>
					</div>

					<div class="round-col col-good">
						<h4 class="col-head good">Banker's Rounding (Half to Even)</h4>
						<p class="col-desc">Jika tepat <code>.5</code>, bulatkan ke angka genap terdekat (0.5→0, 1.5→2, 2.5→2, 3.5→4).</p>
						<div class="sum-box">
							<span>Hasil Penjumlahan:</span>
							<strong class="mono good">{bankersRoundedSum}</strong>
						</div>
						<div class="bias-indicator good">
							Statistik Bias Akumulasi: {bankersBias} (Zero Bias / Konsisten Buku Besar)
						</div>
					</div>
				</div>
			</div>
		</div>
	{/if}

	<!-- TAB 2: LOCALIZATION & CURRENCY -->
	{#if activeTab === 'localization'}
		<div class="tab-content">
			<div class="card">
				<h3 class="card-title">🌐 Native ECMAScript Intl.NumberFormat Engine</h3>
				<p class="card-desc">
					Jangan pernah membuat formatter currency sendiri dengan Regex string replace! Gunakan API bawaan JavaScript <code>Intl.NumberFormat</code> untuk menjamin kepatuhan lokalisasi ISO 4217 & CLDR.
				</p>

				<div class="locale-bar">
					<div class="input-wrap">
						<label class="lbl">Pilih Target Locale & Mata Uang:</label>
						<select class="sel-locale" bind:value={selectedLocaleId}>
							{#each LOCALES as loc}
								<option value={loc.id}>{loc.name}</option>
							{/each}
						</select>
					</div>

					<div class="input-wrap">
						<label class="lbl">Masukkan Nominal Angka:</label>
						<input type="number" class="num-input mono" bind:value={currencyAmount} />
					</div>
				</div>

				<div class="preview-hero">
					<div class="hero-lbl">Hasil Output Format Lokalisasi Resmi:</div>
					<div class="hero-val mono">{formattedCurrency}</div>
				</div>

				<!-- Structural Breakdown -->
				<div class="breakdown-grid">
					<div class="b-box">
						<span class="b-lbl">Thousand Group Separator</span>
						<span class="b-val mono">"{groupSeparator}"</span>
						<span class="b-sub">Pemisah ribuan</span>
					</div>
					<div class="b-box">
						<span class="b-lbl">Decimal Separator</span>
						<span class="b-val mono">"{decimalSeparator}"</span>
						<span class="b-sub">Pemisah pecahan</span>
					</div>
					<div class="b-box">
						<span class="b-lbl">Zero-Decimal Currency?</span>
						<span class="b-val mono">{currentLocale.zeroDecimal ? 'YES' : 'NO'}</span>
						<span class="b-sub">{currentLocale.zeroDecimal ? 'Tidak punya sub-unit desimal' : 'Standar 2 digit desimal'}</span>
					</div>
					<div class="b-box">
						<span class="b-lbl">ISO 4217 Currency Code</span>
						<span class="b-val mono">{currentLocale.currency}</span>
						<span class="b-sub">Kode standar wire transfer</span>
					</div>
				</div>
			</div>

			<!-- Safe Parsing Guide -->
			<div class="card">
				<h3 class="card-title">🔍 Reverse Parsing: String Lokal → Numeric Minor Units</h3>
				<p class="card-desc">
					User sering mengetik input nominal seperti <code>Rp 1.500.000</code> atau <code>1,500.00</code>. Fungsi <code>parseFloat()</code> akan rusak jika membaca format ribuan titik! Berikut pola parsing sanitasi yang aman:
				</p>
				<pre class="code-block mono"><code>// Safe currency string parser
function parseLocaleCurrencyToCents(inputStr: string, locale: string, currency: string): number &#123;
  // 1. Dapatkan karakter pemisah desimal resmi untuk locale tersebut
  const parts = new Intl.NumberFormat(locale, &#123; style: 'currency', currency &#125;).formatToParts(1.1);
  const decimalSep = parts.find((p) => p.type === 'decimal')?.value || '.';

  // 2. Buang semua karakter kecuali angka, minus, dan pemisah desimal
  const cleaned = inputStr
    .replace(new RegExp(`[^0-9\\${'{'}decimalSep{'}'}-]`, 'g'), '')
    .replace(decimalSep, '.');

  const floatVal = parseFloat(cleaned) || 0;

  // 3. Konversi ke Integer Minor Units (Cents)
  const isZeroDecimal = ['IDR', 'JPY', 'KRW', 'VND'].includes(currency);
  return isZeroDecimal ? Math.round(floatVal) : Math.round(floatVal * 100);
&#125;</code></pre>
			</div>
		</div>
	{/if}

	<!-- TAB 3: TEMPORAL INSPECTOR -->
	{#if activeTab === 'temporal'}
		<div class="tab-content">
			<!-- Date Inspector -->
			<div class="card">
				<div class="card-head">
					<h3 class="card-title">🕒 Dual Format Inspector: ISO 8601 vs Unix Epoch</h3>
					<button
						type="button"
						class="btn-now"
						onclick={() => selectedDate = new Date().toISOString()}
					>
						⚡ Set ke Waktu Sekarang
					</button>
				</div>

				<div class="time-grid">
					<div class="time-box">
						<span class="t-lbl">ISO 8601 / RFC 3339 (Human Readable String)</span>
						<div class="t-val mono">{currentIsoUtc}</div>
						<p class="t-sub">
							Standar emas REST API & audit log. Membawa informasi timezone offset eksplisit.
						</p>
					</div>

					<div class="time-box">
						<span class="t-lbl">Timestamp in Milliseconds (Epoch Int64)</span>
						<div class="t-val mono">{currentEpochMs} ms</div>
						<p class="t-sub">
							Milidetik sejak 1 Januari 1970 UTC. Ideal untuk sliding window, TTL cache & metrics.
						</p>
					</div>
				</div>
			</div>

			<!-- Speed Benchmark -->
			<div class="card">
				<div class="card-head">
					<div>
						<h3 class="card-title">⚡ Throughput Benchmark: Integer Arithmetic vs Date Parsing</h3>
						<span class="card-sub">Uji coba eksekusi 50.000 iterasi secara real-time di browser</span>
					</div>
					<button
						type="button"
						class="btn-bench"
						disabled={benchmarkRunning}
						onclick={runTemporalBenchmark}
					>
						{benchmarkRunning ? '⏳ Menjalankan...' : '🚀 Jalankan Benchmark 50K Ops'}
					</button>
				</div>

				<div class="bench-res-grid">
					<div class="b-res">
						<span class="b-title">Epoch ms Integer Math (`now - past > window`)</span>
						<span class="b-metric mono">{epochMathDurationMs !== null ? `${epochMathDurationMs} ms` : '-'}</span>
						<span class="b-tag tag-fast">BLAZING FAST</span>
					</div>
					<div class="b-res">
						<span class="b-title">String ISO 8601 Parse (`new Date(isoStr)`)</span>
						<span class="b-metric mono">{dateParseDurationMs !== null ? `${dateParseDurationMs} ms` : '-'}</span>
						<span class="b-tag tag-slow">HIGH CPU OVERHEAD</span>
					</div>
				</div>
			</div>

			<!-- Decision Matrix & DDL Generator -->
			<div class="card">
				<h3 class="card-title">🗺️ Architectural Decision Matrix: Kapan Pakai Apa?</h3>
				<div class="usecase-buttons">
					<button
						type="button"
						class="btn-uc"
						class:active-uc={selectedUseCase === 'audit'}
						onclick={() => selectedUseCase = 'audit'}
					>
						📑 DB Audit Logs
					</button>
					<button
						type="button"
						class="btn-uc"
						class:active-uc={selectedUseCase === 'ratelimit'}
						onclick={() => selectedUseCase = 'ratelimit'}
					>
						🚀 Rate Limiting / Redis
					</button>
					<button
						type="button"
						class="btn-uc"
						class:active-uc={selectedUseCase === 'calendar'}
						onclick={() => selectedUseCase = 'calendar'}
					>
						📅 Future Calendar Meeting
					</button>
					<button
						type="button"
						class="btn-uc"
						class:active-uc={selectedUseCase === 'api'}
						onclick={() => selectedUseCase = 'api'}
					>
						🌐 Public REST API
					</button>
					<button
						type="button"
						class="btn-uc"
						class:active-uc={selectedUseCase === 'protobuf'}
						onclick={() => selectedUseCase = 'protobuf'}
					>
						📦 Protobuf / IoT Binary
					</button>
				</div>

				<div class="uc-detail-box">
					<div class="uc-header">
						<h4 class="uc-title">{USE_CASES[selectedUseCase].title}</h4>
						<span class="badge-rec">REKOMENDASI: {USE_CASES[selectedUseCase].rec}</span>
					</div>
					<p class="uc-why">{USE_CASES[selectedUseCase].why}</p>

					<div class="ddl-section">
						<span class="ddl-lbl">Contoh Implementasi / Schema DDL:</span>
						<pre class="code-block mono"><code>{USE_CASES[selectedUseCase].ddl}</code></pre>
					</div>
				</div>
			</div>
		</div>
	{/if}
</div>

<style>
	.lab-page {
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

	.tabs-nav {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.5rem;
	}

	.tab-btn {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.55rem 1rem;
		font-size: 0.85rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
		transition: all 0.15s;
	}

	.tab-btn.active {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.tab-content {
		display: flex;
		flex-direction: column;
		gap: 1.5rem;
	}

	.card {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 8px;
		padding: 1.25rem;
	}

	.card-head {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.5rem;
	}

	.card-title {
		font-size: 1.05rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.25rem;
	}

	.card-desc {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1rem;
	}

	.badge-danger {
		font-size: 0.65rem;
		font-weight: 800;
		background: #fee2e2;
		color: #991b1b;
		padding: 0.2rem 0.5rem;
		border-radius: 4px;
	}

	.calc-row {
		display: flex;
		align-items: center;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.input-wrap {
		display: flex;
		flex-direction: column;
		gap: 0.35rem;
	}

	.lbl {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
	}

	.num-input, .sel-locale {
		padding: 0.5rem 0.75rem;
		font-size: 0.85rem;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		background: #f8f6f1;
		color: #1e3a5f;
	}

	.math-op {
		font-size: 1.5rem;
		font-weight: 800;
		color: #718096;
		margin-top: 1rem;
	}

	.comparison-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
	}

	.res-box {
		padding: 1rem;
		border-radius: 6px;
		border: 1px solid;
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}

	.res-bad {
		background: #fff5f5;
		border-color: #fca5a5;
	}

	.res-good {
		background: #f0fff4;
		border-color: #86efac;
	}

	.res-label {
		font-size: 0.78rem;
		font-weight: 800;
	}

	.res-bad .res-label { color: #991b1b; }
	.res-good .res-label { color: #166534; }

	.res-code {
		font-size: 0.95rem;
		font-weight: 700;
		color: #1e3a5f;
		background: #ffffff;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #e2e8f0;
	}

	.alert-exploit {
		font-size: 0.72rem;
		color: #991b1b;
		line-height: 1.4;
	}

	.alert-safe {
		font-size: 0.72rem;
		color: #166534;
		line-height: 1.4;
	}

	.round-demo-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1rem;
		margin-top: 1rem;
	}

	.round-col {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.6rem;
	}

	.col-head {
		font-size: 0.85rem;
		font-weight: 800;
		margin: 0;
	}

	.col-head.bad { color: #a63d40; }
	.col-head.good { color: #2d7a4f; }

	.col-desc {
		font-size: 0.72rem;
		color: #718096;
		margin: 0;
		line-height: 1.4;
	}

	.test-set {
		font-size: 0.75rem;
		background: #ffffff;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #ded8cc;
	}

	.sum-box {
		display: flex;
		justify-content: space-between;
		align-items: center;
		font-size: 0.78rem;
		border-top: 1px solid #e2e8f0;
		padding-top: 0.5rem;
	}

	.bias-indicator {
		font-size: 0.72rem;
		font-weight: 700;
		padding: 0.4rem 0.6rem;
		border-radius: 4px;
	}

	.bias-indicator.bad {
		background: #fee2e2;
		color: #991b1b;
	}

	.bias-indicator.good {
		background: #dcfce7;
		color: #166534;
	}

	.locale-bar {
		display: flex;
		flex-wrap: wrap;
		gap: 1rem;
		margin-bottom: 1.25rem;
	}

	.preview-hero {
		background: #1e3a5f;
		color: #ffffff;
		border-radius: 8px;
		padding: 1.5rem;
		text-align: center;
		margin-bottom: 1.25rem;
	}

	.hero-lbl {
		font-size: 0.75rem;
		font-weight: 700;
		color: #94a3b8;
		text-transform: uppercase;
		letter-spacing: 0.5px;
		margin-bottom: 0.35rem;
	}

	.hero-val {
		font-size: 2.2rem;
		font-weight: 800;
		color: #ffffff;
	}

	.breakdown-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
		gap: 0.85rem;
	}

	.b-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem;
		display: flex;
		flex-direction: column;
		gap: 0.2rem;
	}

	.b-lbl {
		font-size: 0.68rem;
		font-weight: 700;
		color: #718096;
		text-transform: uppercase;
	}

	.b-val {
		font-size: 1.1rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.b-sub {
		font-size: 0.7rem;
		color: #a0aec0;
	}

	.code-block {
		background: #1e293b;
		color: #f1f5f9;
		padding: 0.85rem;
		border-radius: 6px;
		font-size: 0.75rem;
		line-height: 1.45;
		overflow-x: auto;
		margin: 0;
	}

	.time-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
		gap: 1rem;
	}

	.time-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.t-lbl {
		font-size: 0.7rem;
		font-weight: 800;
		color: #718096;
		text-transform: uppercase;
	}

	.t-val {
		font-size: 1.1rem;
		font-weight: 800;
		color: #1e3a5f;
		background: #ffffff;
		padding: 0.45rem 0.6rem;
		border-radius: 4px;
		border: 1px solid #cbd5e0;
	}

	.t-sub {
		font-size: 0.72rem;
		color: #718096;
		margin: 0;
		line-height: 1.4;
	}

	.btn-now, .btn-bench {
		background: #1e3a5f;
		color: #ffffff;
		border: none;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		cursor: pointer;
	}

	.btn-bench:disabled {
		opacity: 0.5;
		cursor: not-allowed;
	}

	.bench-res-grid {
		display: grid;
		grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
		gap: 1rem;
		margin-top: 1rem;
	}

	.b-res {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1rem;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.b-title {
		font-size: 0.75rem;
		font-weight: 700;
		color: #4a5568;
	}

	.b-metric {
		font-size: 1.5rem;
		font-weight: 800;
		color: #1e3a5f;
	}

	.b-tag {
		font-size: 0.65rem;
		font-weight: 800;
		padding: 0.15rem 0.4rem;
		border-radius: 3px;
		align-self: flex-start;
	}

	.tag-fast { background: #dcfce7; color: #166534; }
	.tag-slow { background: #fee2e2; color: #991b1b; }

	.usecase-buttons {
		display: flex;
		flex-wrap: wrap;
		gap: 0.5rem;
		margin-bottom: 1.25rem;
	}

	.btn-uc {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.45rem 0.85rem;
		font-size: 0.78rem;
		font-weight: 700;
		color: #4a5568;
		cursor: pointer;
	}

	.btn-uc.active-uc {
		background: #1e3a5f;
		color: #ffffff;
		border-color: #1e3a5f;
	}

	.uc-detail-box {
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 1.25rem;
	}

	.uc-header {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 0.6rem;
	}

	.uc-title {
		font-size: 0.95rem;
		font-weight: 800;
		color: #1e3a5f;
		margin: 0;
	}

	.badge-rec {
		font-size: 0.7rem;
		font-weight: 800;
		background: #dcfce7;
		color: #166534;
		padding: 0.25rem 0.6rem;
		border-radius: 4px;
	}

	.uc-why {
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.5;
		margin: 0 0 1rem;
	}

	.ddl-lbl {
		font-size: 0.72rem;
		font-weight: 700;
		color: #718096;
		display: block;
		margin-bottom: 0.35rem;
	}

	.mono { font-family: monospace; }
</style>
