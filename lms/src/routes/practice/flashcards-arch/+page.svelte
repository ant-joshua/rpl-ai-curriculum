<script lang="ts">
	import { addToast } from '$lib/stores/toast.svelte';

	interface ArchCard {
		id: string;
		topic: string;
		title: string;
		frontSummary: string;
		backConcept: string;
		keyTradeoffs: string[];
		asciiDiagram?: string;
	}

	const DECK: ArchCard[] = [
		{
			id: 'consistent-hashing',
			topic: 'DISTRIBUTED CACHING & STORAGE',
			title: 'Consistent Hashing & Virtual Nodes',
			frontSummary: 'Bagaimana cara mendistribusikan data ke N node cluster tanpa me-rehash seluruh dataset ketika 1 node bertambah atau tumbang?',
			backConcept: 'Memetakan node dan kunci objek ke dalam sebuah lingkaran hash (ring 0 s/d 2^32 - 1). Kunci disimpan di node pertama yang posisinya searah jarum jam.\n\nVirtual Nodes (vnodes) menempatkan setiap server fisik ke puluhan titik acak di ring untuk mencegah skenario hotspot / ketimpangan beban penyimpanan.',
			keyTradeoffs: [
				'Hanya K/N kunci yang perlu dipindahkan saat penambahan/penghapusan node.',
				'Virtual nodes menambah memori metadata routing table di client/proxy.',
			],
			asciiDiagram: `     [Node A_v1] ---- (Key 1)
        /                    \\
   [Node C_v2]              [Node B_v1]
        \\                    /
     (Key 2) ----- [Node A_v2]`,
		},
		{
			id: 'cap-pacelc',
			topic: 'DISTRIBUTED SYSTEMS THEORY',
			title: 'CAP Theorem & Teorema PACELC',
			frontSummary: 'Mengapa CAP theorem saja belum cukup untuk menjelaskan kompromi latensi sistem database saat TIDAK terjadi network partition?',
			backConcept: 'Teorema PACELC melengkapi CAP: If there is a Partition (P), how does system trade Consistency (C) vs Availability (A)? Else (E), how does system trade Latency (L) vs Consistency (C)?\n\nContoh: MongoDB adalah PC/EC (memilih consistency di kedua kondisi). DynamoDB / Cassandra umumnya PA/EL (memilih availability saat partisi, dan low latency saat normal).',
			keyTradeoffs: [
				'Sistem CP/EL: Latensi read/write lebih tinggi saat normal demi strict consistency.',
				'Sistem AP/EL: Latensi cepat dan toleran partisi, tapi berisiko membaca data usang (stale read).',
			],
		},
		{
			id: 'saga-pattern',
			topic: 'DISTRIBUTED TRANSACTIONS',
			title: 'Saga Pattern: Choreography vs Orchestration',
			frontSummary: 'Bagaimana menjaga konsistensi data lintas microservice tanpa mengunci database menggunakan Two-Phase Commit (2PC)?',
			backConcept: 'Saga memecah transaksi global menjadi serangkaian transaksi lokal di setiap service. Jika salah satu step gagal, transaksi kompensasi (compensating transactions) dieksekusi secara mundur untuk membatalkan perubahan sebelumnya.\n\nChoreography mengandalkan event pub/sub tanpa koordinator sentral. Orchestration menggunakan orchestrator terpusat (e.g. Temporal / AWS Step Functions) yang mengatur urutan alur.',
			keyTradeoffs: [
				'Choreography: Cocok untuk alur sederhana (2-3 service), risiko cyclic dependency.',
				'Orchestration: Alur terpusat mudah di-audit & monitoring, tetapi orchestrator menjadi SPOF jika tidak redundan.',
			],
			asciiDiagram: `[Order Svc] -> (OrderCreated) -> [Payment Svc]
                                       | (PaymentFailed)
[Order Svc] <- (CancelOrder) <---------+`,
		},
		{
			id: 'raft-consensus',
			topic: 'CONSENSUS & REPLICATION',
			title: 'Raft Consensus: Leader Election & Log Replication',
			frontSummary: 'Bagaimana Raft mencegah Split-Brain dan memastikan seluruh replika memiliki catatan log yang 100% identik?',
			backConcept: 'Raft membagi waktu menjadi Term. Setiap node berada pada salah satu state: Follower, Candidate, atau Leader. Pemilihan leader memerlukan kuorum mayoritas (N/2 + 1) vote.\n\nLeader bertanggung jawab menerima semua write request, menulis ke write-ahead log miliknya, mereplikasi entri ke followers, dan baru meng-commit saat mayoritas followers membalas ACK.',
			keyTradeoffs: [
				'Membutuhkan jumlah node ganjil (minimal 3 atau 5) untuk toleransi kegagalan kuorum.',
				'Write throughput dibatasi oleh RTT roundtrip latensi node replika paling lambat dalam kuorum mayoritas.',
			],
		},
		{
			id: 'cqrs-event-sourcing',
			topic: 'ARCHITECTURE PATTERNS',
			title: 'CQRS & Event Sourcing',
			frontSummary: 'Kapan sebaiknya memisahkan model database penulisan (Command) dan pembacaan (Query)?',
			backConcept: 'CQRS memisahkan write model (Command) yang dioptimasi untuk validasi domain bisnis dan integritas data, dari read model (Query) yang di-denormalisasi dalam database terpisah (e.g. Elasticsearch atau Redis) untuk query super cepat.\n\nEvent Sourcing menyimpan setiap perubahan status bukan sebagai update in-place, melainkan rentetan event log immutable yang dapat di-replay kapan saja.',
			keyTradeoffs: [
				'Read performance sangat cepat dengan read projection yang siap saji.',
				'Eventual consistency antara write side dan read side memerlukan penanganan UI optimistik.',
			],
		},
		{
			id: 'bloom-filters',
			topic: 'HIGH-THROUGHPUT CACHING',
			title: 'Bloom Filters & Cuckoo Filters',
			frontSummary: 'Bagaimana cara mencegah Cache Penetration (jutaan query mencari ID yang sebenarnya tidak pernah ada di database)?',
			backConcept: 'Bloom filter adalah struktur data probabilistik berbasis bit array dan multiple hash functions. Menguji keberadaan elemen dalam $O(K)$ waktu dengan konsumsi memori sangat kecil.\n\nKarakteristik penting: TIDAK PERNAH menghasilkan False Negative (jika filter bilang TIDAK ADA, pasti 100% tidak ada di database). Namun bisa menghasilkan False Positive (bisa dicek ke DB).',
			keyTradeoffs: [
				'Menghemat 99% database query sia-sia untuk data nonexistent.',
				'Standar Bloom Filter tidak mendukung operasi DELETE (gunakan Counting Bloom Filter atau Cuckoo Filter jika butuh delete).',
			],
			asciiDiagram: `[Query: ID 999] -> [Bloom Filter] --(False)--> Reject Langsung (0ms)
                         |
                      (True)
                         v
                  [Query Redis/DB]`,
		},
		{
			id: 'rate-limiting',
			topic: 'API SECURITY & TRAFFIC CONTROL',
			title: 'Rate Limiting: Token Bucket vs Sliding Window',
			frontSummary: 'Mengapa algoritma Fixed Window Counter rentan terhadap traffic burst di batas pergantian menit?',
			backConcept: 'Fixed Window rentan burst 2x lipat: 100 request di detik 59 dan 100 request di detik 00 menit berikutnya.\n\nToken Bucket mengizinkan traffic burst sesaat selama kapasitas bucket masih ada token, lalu meregenerasi token pada laju konstan. Sliding Window Log/Counter mencatat timestamp tepat untuk menghitung laju sliding secara mulus.',
			keyTradeoffs: [
				'Token Bucket: Efisien memori di Redis (cukup simpan last_timestamp dan tokens_count).',
				'Sliding Window Counter: Lebih akurat mencegah boundary burst dengan overhead komputasi minimal.',
			],
		},
		{
			id: 'idempotency-keys',
			topic: 'DISTRIBUTED PAYMENTS',
			title: 'Idempotency Keys & Deduplication Lock',
			frontSummary: 'Bagaimana API pembayaran (e.g. Stripe/Midtrans) memastikan double-click pengguna tidak memotong saldo dua kali?',
			backConcept: 'Client menyertakan header unik `Idempotency-Key: uuid-v4` pada setiap request mutasi. Server menggunakan atomic distributed lock (e.g. `SET key status NX EX 120` di Redis):\n\n1. Jika kunci belum ada: simpan status `IN_PROGRESS` dan jalankan transaksi.\n2. Setelah selesai: simpan status `COMPLETED` beserta response payload.\n3. Jika request dengan kunci sama datang lagi: langsung kembalikan cached response tanpa mengeksekusi ulang potongan saldo.',
			keyTradeoffs: [
				'Menjamin safety mutasi uang dan pemesanan tiket.',
				'Perlu mekanisme TTL expire dan cleanup berkala di storage idempotency.',
			],
		},
	];

	let currentIndex = $state(0);
	let isFlipped = $state(false);
	let reviewedCount = $state(0);
	let currentCard = $derived(DECK[currentIndex]);

	function flipCard() {
		isFlipped = !isFlipped;
	}

	function answerCard(rating: 'again' | 'hard' | 'good' | 'easy') {
		reviewedCount++;
		isFlipped = false;

		if (currentIndex < DECK.length - 1) {
			currentIndex++;
		} else {
			addToast('🎉 Selamat! Anda telah meninjau seluruh dek arsitektur (+150 XP)!', 'success');
			currentIndex = 0;
		}
	}

	function resetDeck() {
		currentIndex = 0;
		isFlipped = false;
		reviewedCount = 0;
	}
</script>

<svelte:head>
	<title>System Design Flashcards | NextWork Practice</title>
</svelte:head>

<div class="cards-page">
	<div class="nav-bar">
		<a href="/practice" class="btn-back">← Kembali ke Practice</a>
		<div class="brand-tag">🧠 PRINCIPAL ARCHITECTURE FLASHCARDS</div>
	</div>

	<header class="header">
		<div class="header-pre">SPACED REPETITION ENGINE</div>
		<h1 class="page-title">System Design Flashcards</h1>
		<p class="page-subtitle">
			Kuasai konsep arsitektur sistem terdistribusi skala besar (Consistent Hashing, CAP/PACELC, Saga, Raft, Bloom Filters) dengan metode active recall.
		</p>
	</header>

	<!-- Progress & Stats Header -->
	<div class="deck-stats">
		<div class="stats-left">
			<span class="card-counter">Kartu <strong>{currentIndex + 1}</strong> dari {DECK.length}</span>
			<span class="streak-badge">🔥 {reviewedCount} Ditinjau</span>
		</div>
		<button type="button" class="btn-reset" onclick={resetDeck}>🔄 Mulai Ulang Dek</button>
	</div>

	<!-- Interactive Flashcard -->
	<div class="card-stage">
		<div
			class="flashcard"
			class:flipped={isFlipped}
			onclick={flipCard}
			role="button"
			tabindex="0"
			onkeydown={(e) => e.key === ' ' && flipCard()}
		>
			<!-- Card Front -->
			<div class="card-face card-front">
				<div class="face-top">
					<span class="topic-tag">{currentCard.topic}</span>
					<span class="flip-hint">Klik kartu atau tekan [Spasi] untuk melihat jawaban ↻</span>
				</div>

				<div class="face-body">
					<h2 class="card-concept-title">{currentCard.title}</h2>
					<p class="card-question">{currentCard.frontSummary}</p>
				</div>

				<div class="face-bottom">
					<span class="btn-flip-cta">Lihat Penjelasan Arsitektur →</span>
				</div>
			</div>

			<!-- Card Back -->
			<div class="card-face card-back">
				<div class="face-top">
					<span class="topic-tag back-tag">SOLUSI & TEARDOWN TEKNIS</span>
					<span class="flip-hint">Klik untuk membalik kartu kembali ↺</span>
				</div>

				<div class="face-body back-body">
					<h3 class="back-title">{currentCard.title}</h3>
					<div class="concept-explanation">{currentCard.backConcept}</div>

					{#if currentCard.asciiDiagram}
						<div class="ascii-box">
							<pre class="ascii-pre"><code>{currentCard.asciiDiagram}</code></pre>
						</div>
					{/if}

					<div class="tradeoffs-block">
						<span class="tradeoffs-title">⚖️ Analisis Kompromi (Trade-offs):</span>
						<ul class="tradeoffs-list">
							{#each currentCard.keyTradeoffs as t}
								<li>{t}</li>
							{/each}
						</ul>
					</div>
				</div>
			</div>
		</div>
	</div>

	<!-- SM-2 Rating Controls -->
	<div class="rating-controls">
		<span class="rating-label">Seberapa paham Anda dengan konsep ini?</span>
		<div class="rating-buttons">
			<button type="button" class="btn-rate rate-again" onclick={() => answerCard('again')}>
				🔴 Lagi Segera
			</button>
			<button type="button" class="btn-rate rate-hard" onclick={() => answerCard('hard')}>
				🟠 Agak Sulit
			</button>
			<button type="button" class="btn-rate rate-good" onclick={() => answerCard('good')}>
				🟢 Paham Bagus
			</button>
			<button type="button" class="btn-rate rate-easy" onclick={() => answerCard('easy')}>
				🔵 Sangat Mudah
			</button>
		</div>
	</div>
</div>

<style>
	.cards-page {
		max-width: 900px;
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

	/* Stats */
	.deck-stats {
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.75rem 1.25rem;
		margin-bottom: 1.75rem;
	}

	.stats-left {
		display: flex;
		align-items: center;
		gap: 1rem;
	}

	.card-counter {
		font-size: 0.88rem;
		color: #1e3a5f;
	}

	.streak-badge {
		font-size: 0.75rem;
		font-weight: 800;
		color: #b8860b;
		background: #fffdf5;
		border: 1px solid #fef3c7;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.btn-reset {
		background: none;
		border: 1px solid #ded8cc;
		border-radius: 4px;
		padding: 0.35rem 0.75rem;
		font-size: 0.75rem;
		font-weight: 600;
		color: #718096;
		cursor: pointer;
	}

	/* Flashcard Stage */
	.card-stage {
		perspective: 1200px;
		margin-bottom: 1.75rem;
		min-height: 380px;
	}

	.flashcard {
		position: relative;
		width: 100%;
		min-height: 380px;
		cursor: pointer;
		transform-style: preserve-3d;
		transition: transform 0.4s ease;
		border-radius: 10px;
	}

	.flashcard.flipped {
		transform: rotateY(180deg);
	}

	.card-face {
		position: absolute;
		inset: 0;
		backface-visibility: hidden;
		border-radius: 10px;
		border: 1px solid #ded8cc;
		padding: 2rem;
		display: flex;
		flex-direction: column;
		justify-content: space-between;
		box-sizing: border-box;
	}

	.card-front {
		background: #ffffff;
		border-top: 5px solid #1e3a5f;
	}

	.card-back {
		background: #fdfcf9;
		border-top: 5px solid #2d7a4f;
		transform: rotateY(180deg);
		overflow-y: auto;
	}

	.face-top {
		display: flex;
		justify-content: space-between;
		align-items: center;
		margin-bottom: 1rem;
	}

	.topic-tag {
		font-size: 0.72rem;
		font-weight: 800;
		color: #1e3a5f;
		background: #f8f6f1;
		border: 1px solid #ded8cc;
		padding: 0.2rem 0.6rem;
		border-radius: 4px;
	}

	.back-tag {
		color: #2d7a4f;
		background: #f0fdf4;
		border-color: #bbf7d0;
	}

	.flip-hint {
		font-size: 0.75rem;
		color: #a0aec0;
	}

	.face-body {
		flex: 1;
		display: flex;
		flex-direction: column;
		justify-content: center;
	}

	.card-concept-title {
		font-family: 'Source Serif 4', Georgia, serif;
		font-size: 1.85rem;
		color: #1e3a5f;
		margin: 0 0 1rem;
		font-weight: 700;
		line-height: 1.25;
	}

	.card-question {
		font-size: 1.1rem;
		color: #2d3748;
		line-height: 1.6;
		margin: 0;
	}

	.face-bottom {
		margin-top: 1.5rem;
		display: flex;
		justify-content: flex-end;
	}

	.btn-flip-cta {
		font-size: 0.88rem;
		font-weight: 700;
		color: #1e3a5f;
	}

	/* Back Face Details */
	.back-body {
		justify-content: flex-start;
	}

	.back-title {
		font-size: 1.35rem;
		font-weight: 700;
		color: #1e3a5f;
		margin: 0 0 0.85rem;
	}

	.concept-explanation {
		font-size: 0.92rem;
		color: #2d3748;
		line-height: 1.6;
		white-space: pre-wrap;
		margin-bottom: 1rem;
	}

	.ascii-box {
		background: #0f172a;
		border-radius: 6px;
		padding: 0.85rem 1rem;
		margin-bottom: 1rem;
		overflow-x: auto;
	}

	.ascii-pre {
		margin: 0;
		font-family: 'Fira Code', monospace;
		font-size: 0.82rem;
		color: #38bdf8;
		line-height: 1.4;
	}

	.tradeoffs-block {
		background: #faf9f6;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.85rem 1rem;
	}

	.tradeoffs-title {
		font-size: 0.82rem;
		font-weight: 700;
		color: #1e3a5f;
		display: block;
		margin-bottom: 0.4rem;
	}

	.tradeoffs-list {
		margin: 0;
		padding-left: 1.25rem;
		font-size: 0.82rem;
		color: #4a5568;
		line-height: 1.45;
	}

	/* Rating Controls */
	.rating-controls {
		display: flex;
		flex-direction: column;
		align-items: center;
		gap: 0.85rem;
	}

	.rating-label {
		font-size: 0.82rem;
		font-weight: 700;
		color: #718096;
	}

	.rating-buttons {
		display: flex;
		gap: 0.75rem;
		flex-wrap: wrap;
		justify-content: center;
	}

	.btn-rate {
		background: #ffffff;
		border: 1px solid #ded8cc;
		border-radius: 6px;
		padding: 0.65rem 1.15rem;
		font-size: 0.85rem;
		font-weight: 700;
		cursor: pointer;
		transition: all 0.15s ease;
	}

	.rate-again:hover { background: #fee2e2; border-color: #fca5a5; color: #991b1b; }
	.rate-hard:hover { background: #fef3c7; border-color: #fde68a; color: #92400e; }
	.rate-good:hover { background: #dcfce7; border-color: #86efac; color: #166534; }
	.rate-easy:hover { background: #dbeafe; border-color: #93c5fd; color: #1e40af; }
</style>
