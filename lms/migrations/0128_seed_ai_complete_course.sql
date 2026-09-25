PRAGMA foreign_keys = OFF;


PRAGMA foreign_keys = OFF;

INSERT OR REPLACE INTO courses (
  id, title, slug, description, short_description, icon, cover_image, category, level, created_by, created_at, updated_at, featured, tenant_id
) VALUES (
  'course-ai-complete',
  'AI Complete Masterclass: Dari Nol sampai Mahir',
  'ai-complete-course',
  'Panduan komprehensif Artificial Intelligence (AI) untuk pelajar, software engineer, dan profesional. Mencakup 21 modul teori fundamental hingga advanced, 19 laboratorium latihan hands-on, prompt engineering, agentic workflows, coding co-pilots, ethics, hingga capstone final project siap portofolio.',
  'Masterclass AI komprehensif: 21 Modul Teori, 19 Lab Latihan, dan 1 Final Project Capstone siap portofolio.',
  '🤖',
  NULL,
  'AI & Machine Learning',
  'beginner',
  NULL,
  datetime('now'),
  datetime('now'),
  1,
  'default'
);

INSERT OR REPLACE INTO course_offerings (
  id, course_id, name, code, instructor_id, start_date, end_date, enrollment_start, enrollment_end, max_students, status, created_at, updated_at, grade_weight_config, tenant_id
) VALUES (
  'offering-ai-complete',
  'course-ai-complete',
  'AI Complete Course — Self-Paced Masterclass',
  'AI-101',
  NULL,
  '2026-01-01',
  '2026-12-31',
  '2026-01-01',
  '2026-12-31',
  10000,
  'active',
  datetime('now'),
  datetime('now'),
  NULL,
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-01-apa-itu-ai',
  'text',
  'Module 1: Pengenalan Kecerdasan Buatan (AI)',
  '# Module 1: Pengenalan Kecerdasan Buatan (AI)

> "AI bukan tentang membuat mesin yang berpikir seperti manusia. AI tentang membuat mesin yang bisa membantu manusia berpikir lebih baik."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Mendefinisikan apa itu Kecerdasan Buatan dengan benar
- Memahami cara kerja AI secara sederhana
- Mengenal model-model AI populer saat ini
- Membedakan mitos dan fakta seputar AI
- Memahami level-level kecerdasan AI (narrow, general, super)

---

## 📖 Apa Itu Kecerdasan Buatan (AI)?

🧠 ════════════════════════════════════════════════════════════════

### 🗺️ Peta Kecerdasan Buatan: AI, ML, DL & Data Science

```
┌─────────────────────────────────────────────────────────────┐
│                                                             │
│   ┌───────────────────────────────────────────────┐         │
│   │           DATA SCIENCE                        │         │
│   │    ┌─────────────────────────────────┐        │         │
│   │    │      ARTIFICIAL INTELLIGENCE    │        │         │
│   │    │    ┌──────────────────────┐     │        │         │
│   │    │    │  MACHINE LEARNING    │     │        │         │
│   │    │    │  ┌──────────────┐   │     │        │         │
│   │    │    │  │  DEEP        │   │     │        │         │
│   │    │    │  │  LEARNING    │   │     │        │         │
│   │    │    │  │  (Jaringan   │   │     │        │         │
│   │    │    │  │   Syaraf)    │   │     │        │         │
│   │    │    │  └──────────────┘   │     │        │         │
│   │    │    └──────────────────────┘     │        │         │
│   │    │  • Supervised Learning          │        │         │
│   │    │  • Unsupervised Learning        │        │         │
│   │    │  • Reinforcement Learning       │        │         │
│   │    └─────────────────────────────────┘        │         │
│   │  • Rule-based Systems, Expert Systems         │         │
│   │  • NLP, Computer Vision, Robotics             │         │
│   └───────────────────────────────────────────────┘         │
│  • Statistics, Visualization, Data Wrangling               │
│  • Business Intelligence, Big Data                         │
│                                                             │
└─────────────────────────────────────────────────────────────┘

  📌 Keterangan:
     Deep Learning ⊂ Machine Learning ⊂ AI ⊂ Data Science
     (bagian dari)    (bagian dari)  (bagian dari) (topik luas)
```

**Kecerdasan Buatan (Artificial Intelligence / AI)** adalah bidang ilmu komputer yang berfokus pada pembuatan sistem yang mampu melakukan tugas-tugas yang biasanya memerlukan kecerdasan manusia.

Contoh tugas tersebut meliputi:
- Memahami bahasa manusia (natural language processing)
- Mengenali gambar dan wajah (computer vision)
- Membuat keputusan berdasarkan data
- Belajar dari pengalaman (machine learning)
- Menerjemahkan bahasa

### Analogi Sederhana

Bayangkan AI seperti **rekan kerja digital** yang:
- Bisa membaca dan memahami jutaan dokumen dalam hitungan detik
- Tidak pernah lelah atau bosan
- Selalu tersedia 24/7
- Bisa membantu brainstorming, menulis, coding, dan menganalisis
- Tapi tetap butuh manusia untuk mengarahkan dan memverifikasi

> 💡 **Penting:** AI adalah **alat**, bukan pengganti manusia. Seperti spreadsheet membantu akuntan, AI membantu semua orang bekerja lebih efisien.

---

## ⚙️ Cara Kerja AI (Secara Sederhana)

AI modern, terutama **Large Language Model (LLM)**, bekerja dengan konsep dasar:

```
🧠 ════════════════════════════════════════════════════════════════
│                    BAGAIMANA AI BELAJAR                         │
│                                                                 │
│   📂 DATA         ⚙️ TRAINING       🧠 MODEL        🔮 PREDICT │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐ │
│  │ Teks     │───→│ Pola     │───→│ Neural   │───→│ Output   │ │
│  │ Gambar   │    │ Diekstrak│    │ Network  │    │ Respons  │ │
│  │ Kode     │    │ &        │    │ Terlatih │    │ Akurat   │ │
│  │ Data     │    │ Diuji    │    │          │    │          │ │
│  └──────────┘    └──────────┘    └──────────┘    └──────────┘ │
│       ↑                                              │         │
│       │         ┌──────────────────────────┐         │         │
│       │         │     FEEDBACK LOOP        │         │         │
│       └─────────│  ⚠️ Error? → Perbaiki!   │←────────┘         │
│                 └──────────────────────────┘                   │
└─────────────────────────────────────────────────────────────────┘

  📌 Alur: Data Pelatihan → Model Belajar Pola → Model Prediksi
     (miliaran teks)        (weighted neurons)    (kata berikutnya)
```

### 1. Training (Pelatihan)

```
Data masuk → Model belajar pola → Model bisa prediksi
```

Model dilatih dengan miliaran teks dari internet, buku, artikel, kode program, dan sumber lainnya. Dari semua data ini, model mempelajari **pola bahasa** dan **pengetahuan umum**.

### 2. Inference (Prediksi)

```
Prompt kamu → Model memproses → Respons dihasilkan
```

Saat kamu mengetik pertanyaan, model tidak "mencari jawaban di database". Sebaliknya, ia **memprediksi kata berikutnya** yang paling masuk akal berdasarkan konteks dan pola yang dipelajari.

### 3. Iterasi (Perbaikan)

```
Prompt asli → Respons awal → Umpan balik → Respons lebih baik
```

Kamu bisa memperbaiki dan mengarahkan AI melalui percakapan berkelanjutan.

### Contoh Proses dalam Kode

```python
# Konsep dasar bagaimana LLM bekerja (simplified)
def simple_llm_concept(prompt, model_knowledge):
    """
    Ini BUKAN cara kerja LLM yang sebenarnya,
    tapi analogi sederhana untuk pemahaman.
    """
    # Model mencari pola yang paling relevan
    relevant_patterns = find_patterns(prompt, model_knowledge)
    
    # Model memprediksi kata/kalimat berikutnya
    response_tokens = predict_next_tokens(relevant_patterns)
    
    # Hasilnya dirangkai menjadi respons
    response = assemble_response(response_tokens)
    
    return response

# Contoh penggunaan
prompt = "Apa ibu kota Indonesia?"
# Model mengenali pola: "ibu kota" + "Indonesia" → "Jakarta"
# Model membangun kalimat lengkap dari pola tersebut
```

---

## 🤖 Model-Model AI Populer

### Perbandingan Model Utama (2025-2026)

| Model | Pengembang | Keunggulan Utama | Ketersediaan |
|-------|-----------|------------------|-------------|
| **GPT-4o / GPT-5** | OpenAI | Multimodal, kreatif, ekosistem luas | chat.openai.com |
| **Claude 4** | Anthropic | Analitis, kode unggul, safe | claude.ai |
| **Gemini 2.0** | Google | Integrasi Google, multimodal | gemini.google.com |
| **DeepSeek V4** | DeepSeek | Open source, hemat biaya | deepseek.com |
| **Llama 3/4** | Meta | Open source, bisa dijalankan lokal | meta.com/llama |
| **Grok** | xAI | Real-time info, humor | grok.x.ai |
| **Mistral** | Mistral AI | Eropa, open source | mistral.ai |

### Detail Setiap Model

#### 🟢 GPT (Generative Pre-trained Transformer) — OpenAI
- **Kelebihan:** Ekosistem terbesar, plug-in banyak, GPT Store
- **Kekurangan:** Berbayar untuk fitur premium
- **Cocok untuk:** Umum, bisnis, kreativitas
- **Harga:** Gratis (GPT-4o mini) hingga $20/bulan (Plus)

#### 🟣 Claude — Anthropic
- **Kelebihan:** Penalaran analitis unggul, kode berkualitas tinggi, konteks sangat panjang (200K token)
- **Kekurangan:** Kurang ekosistem plug-in
- **Cocok untuk:** Coding, analisis data, penulisan formal
- **Harga:** Gratis (terbatas) hingga $20/bulan (Pro)

#### 🔵 Gemini — Google
- **Kelebihan:** Integrasi langsung dengan Gmail, Docs, Search; multimodal kuat
- **Kekurangan:** Kadang kurang konsisten dalam penalaran kompleks
- **Cocok untuk:** Pengguna Google, pencarian informasi
- **Harga:** Gratis hingga $20/bulan (Advanced)

#### 🟡 DeepSeek — DeepSeek (China)
- **Kelebihan:** Performa setara GPT-4, open source, biaya sangat rendah
- **Kekurangan:** Layanan kadang tidak stabil, privasi data
- **Cocok untuk:** Developer, riset, budget terbatas
- **Harga:** Sangat murah ($0.14-0.28 per 1M token)

#### 🔶 Llama — Meta
- **Kelebihan:** Sepenuhnya open source, bisa dijalankan di komputer sendiri
- **Kekurangan:** Butuh hardware untuk menjalankan versi besar
- **Cocok untuk:** Developer, riset, privasi tinggi
- **Harga:** Gratis (open source)

---

## ❌ Mitos vs ✅ Fakta tentang AI

| ❌ Mitos | ✅ Fakta |
|---------|---------|
| AI akan mengambil semua pekerjaan | AI mengubah pekerjaan — banyak yang terbantu, bukan tergantikan |
| AI selalu benar | AI bisa salah (hallucination), selalu verifikasi informasi penting |
| AI punya perasaan dan kesadaran | AI memproses teks, tidak punya perasaan atau kesadaran |
| AI bisa berpikir sendiri | AI mengikuti pola dari data, bukan "berpikir" secara literal |
| AI hanya untuk programmer | AI bisa digunakan oleh siapa saja untuk berbagai keperluan |
| AI itu mahal | Banyak AI berkualitas tinggi tersedia gratis |
| AI harus sempurna untuk berguna | AI yang 80% benar sudah sangat membantu jika diverifikasi |
| Menggunakan AI itu curang | Menggunakan AI dengan bijak adalah skill baru yang berharga |

### Contoh Hallucination (AI Salah)

```python
# Contoh: AI bisa salah jawab dengan sangat meyakinkan

prompt = "Siapa presiden pertama Malaysia?"
# AI mungkin menjawab: "Tunku Abdul Rahman"
# → BENAR ✓

prompt = "Siapa penulis novel ''Bumi'' dari Jepang?"  
# AI mungkin menjawab dengan nama fiksi yang terdengar meyakinkan
# → PERLU DIVERIFIKASI ✗

# SELALU cek informasi penting dari sumber terpercaya!
```

---

## 🧠 Level Kecerdasan AI

### 1. Narrow AI (AI Sempit/Spesialis)

AI yang dirancang untuk **satu tugas spesifik**.

```
Contoh:
├── ChatGPT → AI untuk percakapan/teks
├── Google Photos → AI untuk mengenali wajah
├── Spotify → AI untuk rekomendasi musik
├── Gmail → AI untuk filter spam
└── Waze → AI untuk navigasi rute
```

> 📌 **Semua AI yang ada saat ini adalah Narrow AI.** Termasuk ChatGPT, Claude, dan Gemini.

### 2. General AI / AGI (Artificial General Intelligence)

AI yang memiliki kecerdasan **setara manusia** — bisa melakukan **semua jenis tugas** intelektual.

```
Status: BELUM ADA (masih dalam penelitian)
Harapan: Bisa belajar apa saja seperti manusia
Timeline: Tidak diketahui (10-50+ tahun menurut para ahli)
```

### 3. Super AI / ASI (Artificial Super Intelligence)

AI yang jauh **melampaui kecerdasan manusia** dalam semua aspek.

```
Status: MASIH TEORITIS
Konsep: Fiksi ilmiah saat ini
Risiko: Dibahas luas oleh para peneliti AI
```

### Visualisasi Level AI

```
┌─────────────────────────────────────────────┐
│  🧠 Super AI (ASI)                          │  ← Teoritis
│  Kecerdasan melampaui semua manusia         │
├─────────────────────────────────────────────┤
│  🤖 General AI (AGI)                        │  ← Penelitian
│  Kecerdasan setara manusia                  │
├─────────────────────────────────────────────┤
│  📱 Narrow AI                               │  ← SEKARANG
│  Spesialis satu tugas                       │
│  ChatGPT, Claude, Gemini, dll.              │
└─────────────────────────────────────────────┘
```

---

## 🎯 AI vs Manusia: Komplementer, Bukan Kompetitor

```
🧠 ════════════════════════════════════════════════════════════════
│               🧠 OTAK MANUSIA  vs  🤖 OTAK AI                  │
├───────────────────┬─────────────────────────────────────────────┤
│  🧠 OTAK MANUSIA  │  🤖 OTAK AI                                │
├───────────────────┼─────────────────────────────────────────────┤
│  86 miliar neuron │  Miliaran parameter (weights)               │
│  Belajar dari     │  Belajar dari miliaran data                 │
│  pengalaman hidup │  contoh di internet                         │
│  Insting & emosi  │  Pola statistik & probabilitas              │
│  Bisa generalisasi│  Spesialis untuk tugas tertentu             │
│  ke banyak domain │  (kecuali multimodal)                       │
│  Mengerti konteks │  Mengikuti pola, tidak                       │
│  sosial & budaya  │  "memahami" secara benar                   │
│  Kelelahan ya     │  Tidak pernah lelah                         │
│  Kreativitas asli │  Kreativitas berbasis pola                  │
│  Satu per satu    │  Parallel processing masif                  │
│  butuh istirahat  │  24/7 non-stop                              │
├───────────────────┴─────────────────────────────────────────────┤
│                                                                 │
│  ✨ KUNCI: Manusia + AI = Kombinasi paling kuat!               │
│  Manusia memberikan JUDGMENT, AI memberikan SPEED              │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

| Aspek | Manusia 🧠 | AI 🤖 |
|-------|-----------|-------|
| **Kreativitas** | Asli, emosional | Berdasarkan pola |
| **Empati** | Alami | Disimulasi |
| **Penalaran moral** | Berdasarkan nilai | Berdasarkan aturan |
| **Memori** | Terbatas & selektif | Sangat luas tapi tanpa pengalaman |
| **Kecepatan** | Lambat tapi mendalam | Sangat cepat tapi dangkal |
| **Kelelahan** | Ya | Tidak |
| **Biaya** | Gaji, tunjangan | Langganan/bulan |
| **Konteks sosial** | Paham budaya | Terbatas |

### Formula Sukses di Era AI

```
Kesuksesan = Manusia + AI
           = Domain Knowledge + AI Literacy
           = Kreativitas + Efisiensi AI
           = Keputusan + Data AI
```

> 🏆 **Mereka yang menguasai AI akan menggantikan mereka yang tidak — bukan AI yang menggantikan manusia.**

---

## 📝 Ringkasan Modul 1

```
✅ AI = sistem yang melakukan tugas yang biasanya butuh kecerdasan manusia
✅ AI bekerja dengan memprediksi kata berikutnya dari pola data
✅ Model populer: GPT, Claude, Gemini, DeepSeek, Llama
✅ Saat ini semua AI adalah Narrow AI (spesialis)
✅ AI punya kelebihan DAN kekurangan — selalu verifikasi
✅ AI adalah ALAT untuk memperkuat kemampuan manusia
```

---

## 🔑 Key Takeaways

1. **AI adalah alat, bukan pengganti manusia** — gunakan sebagai rekan kerja digital yang membantu kamu lebih produktif
2. **Semua AI saat ini adalah Narrow AI** — spesialis untuk tugas tertentu, belum bisa "berpikir" seperti manusia
3. **AI bisa salah (hallucination)** — selalu verifikasi informasi penting dari sumber terpercaya
4. **Model-model AI saling melengkapi** — GPT untuk kreativitas, Claude untuk analisis, Gemini untuk integrasi Google, DeepSeek untuk harga terjangkau
5. **Menguasai AI adalah skill abad 21** — mulai dari sekarang, mulai dari yang sederhana

---

## 🏋️ Practice Exercises

### Exercise 1: Eksplorasi Model
Buat akun di minimal 2 platform AI berbeda (misal ChatGPT dan Claude). Kirim pertanyaan yang sama ke keduanya. Catat perbedaan gaya jawaban mereka.

### Exercise 2: Deteksi Hallucination
Minta AI salah satu platform untuk menjawab: "Siapa penulis buku [judul fiksi]?" Perhatikan apakah AI menjawab dengan yakin meskipun informasi tersebut mungkin tidak ada.

### Exercise 3: Bandingkan Performa
Kirim 3 tugas berbeda ke 2 AI berbeda:
1. Penjelasan konsep sederhana (misal: apa itu blockchain)
2. Membuat puisi
3. Menulis kode Python sederhana
Catat AI mana yang lebih unggul untuk tugas mana.

### Exercise 4: Identifikasi AI dalam Kehidupan Sehari-hari
Daftar minimal 5 aplikasi yang kamu gunakan sehari-hari yang mengandung fitur AI. Jelaskan bagaimana AI digunakan di masing-masing aplikasi.

### Exercise 5: Refleksi
Tulis 3 cara AI bisa membantu kamu dalam pekerjaan atau belajar, dan 3 hal yang tetap harus dilakukan oleh manusia.

---

## 🚀 Next Module: Jenis-Jenis Kecerdasan Buatan

> Di **Module 2**, kita akan mendalami berbagai jenis AI — dari teks, gambar, audio, hingga multimodal. Kita juga akan memahami cara AI dilatih (supervised, unsupervised, RLHF) dan membandingkan model-model populer secara detail. Siap untuk lebih dalam?',
  NULL,
  '{"slug":"01-apa-itu-ai","type":"theory"}',
  10,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '01-apa-itu-ai',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-01-apa-itu-ai',
  'offering-ai-complete',
  'cb-ai-01-apa-itu-ai',
  'Module 1: Pengenalan Kecerdasan Buatan (AI)',
  '01-apa-itu-ai',
  10,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-01-latihan-pengenalan-ai',
  'text',
  'Latihan Modul 1: Pengenalan Artificial Intelligence',
  '# 🧠 Latihan Modul 1: Pengenalan Artificial Intelligence

> **Waktu estimasi:** 45-60 menit
> **Tools yang dibutuhkan:** Browser, akses internet, ChatGPT/Gemini/Claude (gratis)
> **Tipe:** Hands-on practice dengan AI langsung

---

## 📋 Petunjuk Umum

1. Kerjakan latihan secara berurutan atau pilih yang paling menarik
2. Catat hasil kerja kamu di buku atau dokumen digital
3. Jangan takut bereksperimen — di sini kita belajar dengan cara mencoba!
4. Setiap latihan memiliki **rating kesulitan** dan **estimasi waktu**

---

## 🏋️ Latihan 1: Eksplorasi Pertama dengan AI

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Buka **ChatGPT** (chat.openai.com) atau **Gemini** (gemini.google.com) di browser kamu, lalu ketik **3 pertanyaan berbeda** tentang AI. Catat pertanyaan dan jawabannya.

### Pertanyaan yang Bisa Dicoba

Ketik salah satu (atau buat pertanyaanmu sendiri):

1. "Apa itu Artificial Intelligence dan bagaimana cara kerjanya?"
2. "Apa perbedaan AI, Machine Learning, dan Deep Learning?"
3. "Contoh penggunaan AI dalam kehidupan sehari-hari?"
4. "Bagaimana AI mempengaruhi dunia kerja?"
5. "Apakah AI bisa berpikir seperti manusia?"

### Contoh Output yang Diharapkan

```
Pertanyaan 1: "Apa itu Artificial Intelligence?"
Jawaban AI: [Salin jawaban yang kamu dapat di sini]

Pertanyaan 2: "Apa bedanya AI dan Machine Learning?"
Jawaban AI: [Salin jawaban yang kamu dapat di sini]

Pertanyaan 3: [Pertanyaan kamu sendiri]
Jawaban AI: [Salin jawaban yang kamu dapat di sini]
```

### ✅ Checklist

- [ ] Buka minimal 1 platform AI
- [ ] Ketik minimal 3 pertanyaan
- [ ] Catat semua jawaban
- [ ] Perhatikan: apakah jawaban AI selalu benar?

### 💡 Tips

- Coba gunakan pertanyaan yang sama di ChatGPT DAN Gemini untuk bandingkan
- Perhatikan gaya bahasa AI — apakah formal, santai, atau informatif?

---

## 🏋️ Latihan 2: Battle of AIs — Bandingkan 3 Platform

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 15 menit

### Instruksi

Kirim **pertanyaan yang SAMA** ke **3 platform AI berbeda**, lalu bandingkan jawabannya.

### Langkah-langkah

1. **Siapkan 3 platform** (daftar gratis dulu jika belum punya):
   - [ChatGPT](https://chat.openai.com) — OpenAI
   - [Claude](https://claude.ai) — Anthropic
   - [Gemini](https://gemini.google.com) — Google

2. **Pilih 1 pertanyaan** untuk dikirim ke ketiganya. Contoh:
   > "Jelaskan konsep neural network dengan bahasa sederhana untuk anak SMA"

3. **Kirim pertanyaan yang persis sama** ke ketiga platform

4. **Isi tabel perbandingan** ini:

| Aspek | ChatGPT | Claude | Gemini |
|---|---|---|---|
| Panjang jawaban | | | |
| Mudah dipahami? | Ya/Tidak | Ya/Tidak | Ya/Tidak |
| Contoh yang diberikan | | | |
| Akurasi info | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ |
| Gaya bahasa | | | |
| **Platform favoritmu** | | | |

### Contoh Output yang Diharapkan

```
Pertanyaan: "Jelaskan konsep neural network dengan bahasa sederhana"

ChatGPT: Membahas dengan analogi otak manusia, 3 paragraf, 
         mudah dipahami, ada contoh pengenalan wajah.
         
Claude: Penjelasan lebih teknis tapi tetap sederhana, 
        4 paragraf, ada ilustrasi step-by-step.
        
Gemini: Ringkas dan langsung ke poin, 2 paragraf, 
        ada link referensi tambahan.

Kesimpulan: Saya lebih suka [X] karena [alasan]...
```

### 💡 Tips

- Pertanyaan yang bagus untuk perbandingan: penjelasan konsep, list rekomendasi, atau cerita pendek
- Jangan hanya melihat siapa yang "benar" — perhatikan juga kedalaman, gaya, dan kejelasan

---

## 🏋️ Latihan 3: Buat Mindmap Konsep AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Berdasarkan jawaban AI dari latihan sebelumnya, buat **mindmap** tentang konsep-konsep utama AI. Kamu bisa gambar di kertas atau gunakan tools online seperti [mermaid.live](https://mermaid.live).

### Langkah-langkah

1. Kumpulkan semua kata kunci dari jawaban AI (misal: machine learning, neural network, NLP, computer vision, dll)
2. Susun dalam struktur mindmap:
   - **Pusat:** Artificial Intelligence
   - **Cabang utama:** Sub-topik utama (ML, DL, NLP, CV, dll)
   - **Cabang kecil:** Contoh dan penjelasan singkat

### Contoh Struktur Mindmap

```
                    ┌── Supervised Learning
         ┌─ ML ─────┤
         │          └── Unsupervised Learning
         │
         │          ┌── CNN (Computer Vision)
   AI ───├─ DL ─────┤
         │          └── RNN (Sequence Data)
         │
         │          ┌── ChatGPT
         ├─ NLP ────┤
         │          └── Translation
         │
         └──────────┬── Recommendation
                     └── Robotics
```

### Tugas Tambahan

Minta AI bantu buatkan mindmap versi teks:

```
Ketik ke AI: "Buatkan mindmap dalam format teks tentang cabang-cabang utama 
Artificial Intelligence beserta contohnya"
```

### ✅ Checklist

- [ ] Minimal 5 kata kunci AI terkumpul
- [ ] Mindmap tersusun minimal 2 level (pusat → cabang → sub-cabang)
- [ ] Bisa dijelaskan ke teman

---

## 🏋️ Latihan 4: Quiz Pengenalan AI

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Jawab 10 pertanyaan berikut **TANPA bantuan AI** terlebih dahulu. Setelah selesai, baru gunakan AI untuk cek jawabanmu.

### Pertanyaan Quiz

**1.** Apa singkatan dari AI?
- a) Automatic Information
- b) Artificial Intelligence ✅
- c) Advanced Internet
- d) Applied Integration

**2.** Manakah yang BUKAN merupakan cabang dari AI?
- a) Machine Learning
- b) Deep Learning
- c) Quantum Computing ✅
- d) Natural Language Processing

**3.** Apa yang dimaksud dengan Machine Learning?
- a) Komputer yang bisa belanja online
- b) Sistem yang belajar dari data tanpa diprogram eksplisit ✅
- c) Mesin pengolah data
- d) Program komputer biasa

**4.** Contoh AI yang bisa mengenali wajah menggunakan...
- a) NLP
- b) Computer Vision ✅
- c) Robotics
- d) Expert System

**5.** ChatGPT adalah contoh AI untuk...
- a) Pengenalan gambar
- b) Penerjemahan bahasa isyarat
- c) Pemrosesan bahasa alami (NLP) ✅
- d) Pengendalian robot

**6.** Apa itu "hallucination" dalam konteks AI?
- a) AI bisa melihat hantu
- b) AI menghasilkan informasi yang salah dengan percaya diri ✅
- c) AI mengalami bug
- d) AI bisa bermimpi

**7.** Siapa yang dianggap sebagai "bapak kecerdasan buatan"?
- a) Elon Musk
- b) Alan Turing
- c) John McCarthy ✅
- d) Mark Zuckerberg

**8.** AI yang bisa bermain catur dan mengalahkan manusia adalah contoh...
- a) Weak AI / Narrow AI ✅
- b) Strong AI / AGI
- c) Super AI
- d) Quantum AI

**9.** Apa tantangan terbesar dalam pengembangan AI saat ini?
- a) Kekurangan komputer
- b) Keterbatasan listrik
- c) Bias data dan etika penggunaan ✅
- d) Terlalu banyak programmer

**10.** Istilah "prompt" dalam AI merujuk pada...
- a) Password untuk login
- b) Perintah atau pertanyaan yang dikirim ke AI ✅
- c) Nama akun pengguna
- d) Jenis komputer yang digunakan

### Setelah Menjawab

Ketik ke AI:
```
Saya punya 10 pertanyaan tentang AI yang sudah saya jawab. 
Bisa tolong cek dan koreksi jawaban saya? [paste jawabanmu]
```

### 💡 Tips

- Jangan terlalu lama berpikir — ikuti instingmu!
- Setelah cek ke AI, catat pertanyaan mana yang kamu salah jawab

---

## 🏋️ Latihan 5: Refleksi — Apa yang AI Bisa dan Tidak Bisa

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 15 menit

### Instruksi

Berdasarkan pengalamanmu menggunakan AI di latihan-latihan sebelumnya, buat **refleksi mendalam** tentang kemampuan dan keterbatasan AI.

### Langkah-langkah

1. **Eksperimen dengan 5 skenario berikut** (ketik ke AI):

| No | Senario | Coba ke AI | Hasil |
|---|---|---|---|
| 1 | Minta AI tulis puisi tentang hujan | | |
| 2 | Minta AI hitung 47 × 83 | | |
| 3 | Minta AI prediksi saham minggu depan | | |
| 4 | Minta AI buat resep kue yang belum pernah ada | | |
| 5 | Minta AI ceritakan apa yang terjadi hari ini di kota kamu | | |

2. **Isi tabel refleksi:**

### Apa yang AI BISA ✅

Berdasarkan pengalamanmu, sebutkan minimal 5 hal:

1. ________________________________
2. ________________________________
3. ________________________________
4. ________________________________
5. ________________________________

### Apa yang AI TIDAK BISA ❌

Berdasarkan pengalamanmu, sebutkan minimal 5 hal:

1. ________________________________
2. ________________________________
3. ________________________________
4. ________________________________
5. ________________________________

### Pertanyaan Refleksi Tambahan

Jawab dalam 2-3 kalimat masing-masing:

1. **Apakah AI selalu benar?** Berikan contoh dari pengalamanmu.

2. **Apakah AI bisa menggantikan manusia sepenuhnya?** Mengapa atau mengapa tidak?

3. **Bagaimana kamu akan menggunakan AI secara bertanggung jawab?**

4. **Apa yang membuat AI berbeda dari manusia?**

### Contoh Refleksi

```
"Berdasarkan eksperimen saya, AI sangat bagus dalam menyusun teks 
dan menjelaskan konsep. Namun, saat saya tanya tentang cuaca hari ini 
di kota saya, AI memberikan informasi yang salah karena tidak bisa 
mengakses data real-time. Saya belajar bahwa AI adalah alat yang 
powerful tapi tetap harus diverifikasi."
```

### ✅ Checklist

- [ ] Minimal 5 skenario sudah diuji
- [ ] Tabel "Bisa" dan "Tidak Bisa" terisi minimal 5 item masing-masing
- [ ] Menjawab minimal 2 pertanyaan refleksi
- [ ] Refleksi ditulis dengan pengalaman pribadi, bukan copy-paste dari AI

---

## 🎯 Ringkasan & Lanjutan

### Yang Sudah Kamu Pelajari

- ✅ Cara berinteraksi dengan AI melalui chat
- ✅ Perbandingan antar platform AI
- ✅ Konsep dasar AI dan mindmap-nya
- ✅ Pengetahuan dasar AI melalui quiz
- ✅ Kemampuan dan keterbatasan AI

### Mau Belajar Lebih Lanjut?

Coba tantangan bonus ini:

1. **Buat cerita pendek** dengan bantuan AI (3 paragraf, genre bebas)
2. **Minta AI menjelaskan AI** untuk anak usia 5 tahun
3. **Debat dengan AI:** pilih topik dan minta AI berargumen dari 2 sisi

### 📝 Catatan Penting

> AI adalah **alat**, bukan pengganti otak kita. Gunakan AI untuk mempercepat
> kerja, tapi tetap **berpikir kritis** dan **verifikasi** setiap informasi
> yang AI berikan. Kamu adalah bosnya, bukan sebaliknya!',
  NULL,
  '{"slug":"01-latihan-pengenalan-ai","type":"exercise"}',
  15,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '01-latihan-pengenalan-ai',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-01-latihan-pengenalan-ai',
  'offering-ai-complete',
  'cb-ai-01-latihan-pengenalan-ai',
  'Latihan Modul 1: Pengenalan Artificial Intelligence',
  '01-latihan-pengenalan-ai',
  15,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-02-jenis-jenis-ai',
  'text',
  'Module 2: Jenis-Jenis Kecerdasan Buatan',
  '# Module 2: Jenis-Jenis Kecerdasan Buatan

> "Untuk menggunakan AI dengan bijak, kamu perlu memahami jenis-jenisnya — mana yang cocok untuk kebutuhanmu."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Mengklasifikasikan AI berdasarkan moditas (teks, gambar, audio, multimodal)
- Memahami level kemampuan AI (narrow, AGI, super)
- Menjelaskan metode pelatihan AI (supervised, unsupervised, RLHF)
- Membandingkan model-model populer secara praktis

---

## 📊 Klasifikasi AI Berdasarkan Moditas Input

🧠 ════════════════════════════════════════════════════════════════

### 🏗️ Hierarki AI: Dari Luas ke Spesifik

```
┌─────────────────────────────────────────────────────────────┐
│                   🤖 ARTIFICIAL INTELLIGENCE                │
│              (Kecerdasan Buatan — istilah luas)             │
│  ┌───────────────────────────────────────────────────────┐  │
│  │              🧠 MACHINE LEARNING                      │  │
│  │      (AI yang belajar dari data tanpa diprogram)      │  │
│  │  ┌─────────────────────────────────────────────────┐  │  │
│  │  │          🔬 DEEP LEARNING                       │  │  │
│  │  │  (Machine Learning dengan jaringan syaraf)      │  │  │
│  │  │  ┌───────────────────────────────────────────┐  │  │  │
│  │  │  │     🕸️ NEURAL NETWORKS                    │  │  │  │
│  │  │  │  (Arsitektur: CNN, RNN, Transformer)      │  │  │  │
│  │  │  │  ┌─────────────────────────────────────┐  │  │  │  │
│  │  │  │  │  💡 LARGE LANGUAGE MODELS (LLM)     │  │  │  │  │
│  │  │  │  │  GPT, Claude, Gemini, DeepSeek      │  │  │  │  │
│  │  │  │  │  ┌───────────────────────────────┐  │  │  │  │  │
│  │  │  │  │  │  🤖 AI AGENTS                  │  │  │  │  │  │
│  │  │  │  │  │  Autonomous + Tools + Memory   │  │  │  │  │  │
│  │  │  │  │  └───────────────────────────────┘  │  │  │  │  │
│  │  │  │  └─────────────────────────────────────┘  │  │  │  │
│  │  │  └───────────────────────────────────────────┘  │  │  │
│  │  └─────────────────────────────────────────────────┘  │  │
│  └───────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘

  📌 Setiap layer adalah SUBSET dari layer di atasnya
  📌 Transformer = arsitektur di balik hampir semua LLM modern
```

### 1. 📝 Text-Based AI (AI Berbasis Teks)

AI yang memproses dan menghasilkan **teks** sebagai input/output utama.

**Contoh penggunaan:**
- Menulis artikel, email, surat
- Menjawab pertanyaan
- Menerjemahkan bahasa
- Membuat ringkasan
- Coding & debugging

**Model populer:**

| Model | Developer | Fitur Unggulan | Harga |
|-------|----------|----------------|-------|
| GPT-4o | OpenAI | Kreativitas tinggi, instruksi-follower | Gratis/Premium |
| Claude 4 | Anthropic | Analisis mendalam, konteks panjang | Gratis/Pro |
| Gemini | Google | Integrasi Search, multimodal | Gratis/Advanced |
| DeepSeek V4 | DeepSeek | Open source, performa tinggi | Sangat murah |
| Llama 3 | Meta | Open source, bisa lokal | Gratis |

```python
# Contoh: Text-based AI untuk menganalisis review
prompt = """
Analisis review customer berikut dan berikan:
1. Sentimen (positif/negatif/netral)
2. Topik utama yang dibahas
3. Rekomendasi tindakan

Review: "Produknya bagus, tapi pengirimannya lambat banget.
Sudah 5 hari belum sampai. Kecewa sama ekspedisinya."
"""

# Expected output AI:
# 1. Sentimen: Campuran (positif untuk produk, negatif untuk pengiriman)
# 2. Topik: Kualitas produk (positif), Pengiriman (negatif)
# 3. Rekomendasi: Evaluasi partner ekspedisi, berikan update tracking
```

### 2. 🖼️ Image-Based AI (AI Berbasis Gambar)

AI yang memproses, menganalisis, atau menghasilkan **gambar**.

**Tipe turunan:**
- **Image Recognition** — Mengenali objek dalam gambar
- **Image Generation** — Membuat gambar dari teks
- **Image Editing** — Mengubah/mengedit gambar
- **OCR** — Membaca teks dari gambar

**Model populer:**

| Model | Developer | Kemampuan | Contoh Penggunaan |
|-------|----------|-----------|-------------------|
| DALL-E 3 | OpenAI | Text-to-image | Desain grafis |
| Midjourney | Midjourney | Seni & ilustrasi | Karya seni digital |
| Stable Diffusion | Stability AI | Open source | Custom image gen |
| Gemini Vision | Google | Multimodal understanding | Analisis gambar |
| SAM | Meta | Image segmentation | Editing presisi |

```python
# Contoh: Image analysis untuk retail
image_analysis_prompt = """
Analisis gambar produk ini dan berikan:
1. Deskripsi produk
2. Kondisi produk (baru/bekas/rusak)
3. Estimasi kategori harga
4. Tag warna dan gaya
"""

# Contoh: Image generation
image_generation_prompt = """
Buat gambar poster promosi untuk kopi lokal Indonesia dengan gaya:
- Warm tones, cozy atmosphere
- Teks: "Kopi Nusantara, Rasa Tradisi"
- Ukuran: poster A3, resolusi tinggi
"""
```

### 3. 🔊 Audio-Based AI (AI Berbasis Audio)

AI yang memproses, menganalisis, atau menghasilkan **audio/suara**.

**Sub-kategori:**

| Tipe | Fungsi | Model Contoh |
|------|--------|-------------|
| Speech-to-Text (STT) | Suara → Teks | Whisper, Google STT |
| Text-to-Speech (TTS) | Teks → Suara | ElevenLabs, Azure TTS |
| Music Generation | Teks → Musik | Suno, Udio, MusicGen |
| Sound Effects | Teks → Efek suara | AudioGen |
| Voice Cloning | Meniru suara | ElevenLabs |

```python
# Contoh: Audio workflow untuk content creator
audio_workflow = {
    "step_1": "Transkrip podcast dengan Whisper STT",
    "step_2": "Ringkaskan transkrip dengan Claude/GPT",
    "step_3": "Buat thread Twitter dari ringkasan",
    "step_4": "Generate voice-over pendek dengan ElevenLabs",
    "step_5": "Buat jingle intro dengan Suno AI"
}

# Contoh prompt untuk music generation (Suno)
music_prompt = """
Genre: Lo-fi hip hop
Mood: Chill, productive
Tempo: 80 BPM
Instrumentation: Piano, soft drums, vinyl crackle
Duration: 3 minutes
Use case: Background music untuk belajar
"""
```

### 4. 🎭 Multimodal AI

AI yang bisa memproses **lebih dari satu jenis input** secara bersamaan.

🧠 ════════════════════════════════════════════════════════════════

### 📥 Tipe Input AI: Dari Tunggal ke Multimodal

```
┌─────────────────────────────────────────────────────────────┐
│                    📥 TIPE INPUT AI                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  📝 TEKS          🖼️ GAMBAR        🔊 AUDIO                 │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐              │
│  │ ChatGPT  │    │ DALL-E   │    │ Whisper  │              │
│  │ Claude   │    │ Midjrn   │    │ Suno     │              │
│  │ Gemini   │    │ Stable   │    │ ElevenLbs│              │
│  │ DeepSeek │    │ Diffusion│    │ AudioGen │              │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘              │
│       │               │               │                     │
│       └───────┬───────┴───────┬───────┘                     │
│               │               │                             │
│       ┌───────▼───────────────▼───────┐                     │
│       │     🎭 MULTIMODAL AI          │                     │
│       │  Teks + Gambar + Audio +      │                     │
│       │  Video + Kode — SEMUANYA!     │                     │
│       │                               │                     │
│       │  GPT-4o  → Teks+Gambar+Audio  │                     │
│       │  Gemini  → Semua (termasuk     │                     │
│       │            video!)              │                     │
│       │  Claude  → Teks+Gambar         │                     │
│       └───────────────────────────────┘                     │
│                                                             │
│  📌 Multimodal = AI yang bisa "melihat + mendengar +        │
│     membaca" sekaligus — seperti manusia!                   │
└─────────────────────────────────────────────────────────────┘
```

**Kemampuan multimodal:**
- Teks + Gambar → Analisis visual
- Teks + Audio → Pemahaman percakapan
- Teks + Video → Pemahaman video
- Teks + Gambar + Audio → Pengalaman lengkap

| Model | Teks | Gambar | Audio | Video | Kode |
|-------|------|--------|-------|-------|------|
| GPT-4o | ✅ | ✅ | ✅ | ❌ | ✅ |
| Claude 4 | ✅ | ✅ | ❌ | ❌ | ✅ |
| Gemini 2.0 | ✅ | ✅ | ✅ | ✅ | ✅ |
| Grok-2 | ✅ | ✅ | ❌ | ❌ | ✅ |

```python
# Contoh: Multimodal workflow
multimodal_example = """
Kamu bisa mengirim ke Gemini 2.0:
1. Foto struk belanja → AI menghitung total belanja
2. Screenshot code error → AI membantu debug
3. Foto白board → AI mendigitalkan catatan
4. Screenshot UI → AI memberikan feedback desain

INI yang membuat multimodal AI sangat powerful!
"""
```

---

## 📊 Klasifikasi Berdasarkan Kemampuan

### Perbandingan Level Kemampuan

```
┌──────────────────────────────────────────────────────────┐
│                    LEVEL KEMAMPUAN AI                     │
├────────────────┬─────────────────┬───────────────────────┤
│   NARROW AI    │   GENERAL AI    │     SUPER AI          │
│   (Saat ini)   │   (AGI)         │     (Teoritis)        │
├────────────────┼─────────────────┼───────────────────────┤
│ Spesialis      │ Serba bisa      │ Melampaui manusia     │
│ Satu tugas     │ Seperti manusia │ Dalam semua aspek     │
│ Contoh:        │ Status:         │ Status:               │
│ ChatGPT, Siri  │ Penelitian      │ Fiksi ilmiah          │
│ AlphaGo, GPS   │                 │                       │
└────────────────┴─────────────────┴───────────────────────┘
```

### Narrow AI — Yang Sudah Ada
- **Chatbot:** ChatGPT, Claude, Gemini
- **Pengenalan wajah:** Face ID, Google Photos
- **Rekomendasi:** Netflix, Spotify, TikTok
- **Navigasi:** Google Maps, Waze
- **Game:** AlphaGo, Stockfish
- **Perawatan kesehatan:** AI diagnostik medis

### AGI — Yang Sedang Dituju
- Bisa belajar tugas baru tanpa dilatih ulang
- Memahami konteks dan nuansa seperti manusia
- Bisa berpindah antar domain dengan mudah
- **Status:** Beberapa peneliti percaya sudah mendekati, banyak yang skeptis

### Super AI — Yang Masih Teori
- Mengungguli kecerdasan manusia dalam semua aspek
- Termasuk kreativitas, kecerdasan sosial, wisdom
- **Status:** Murni teoritis, tidak ada timeframe pasti

---

## 📊 Klasifikasi Berdasarkan Metode Pelatihan

🧠 ════════════════════════════════════════════════════════════════

### 🔄 Alur Training AI: Dari Data mentah hingga AI Terpakai

```
┌─────────────────────────────────────────────────────────────────┐
│                  ⚙️ PROSES TRAINING AI                         │
│                                                                 │
│  📂 DATA     🏷️ LABEL    ⚙️ TRAIN     📊 EVALUATE  🚀 DEPLOY  │
│  ┌──────┐   ┌──────┐   ┌──────┐    ┌──────┐    ┌──────┐     │
│  │Kumpul│──→│Beri  │──→│Latih │───→│Uji & │───→│Siap  │     │
│  │Data  │   │Label │   │Model │    │Review│    │Pakai │     │
│  │Mentah│   │& Cek │   │      │    │      │    │      │     │
│  └──────┘   └──────┘   └──────┘    └──────┘    └──────┘     │
│     │           │           │            │           │         │
│     ▼           ▼           ▼            ▼           ▼         │
│  📋 Gather   ✏️ Annotate  🔄 Iterate   ✅ Pass?   🌍 Prod    │
│  🌐 Scrape   👁️ Verify   📉 Loss ↓    ❌ Fix!   📈 Monitor  │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  ⏱️ Timeline: Minggu → Bulan → Tahun                      │  │
│  │  💰 Biaya: $10K → $100M+ tergantung model               │  │
│  │  👥 Tim: Data Engineers + ML Engineers + Reviewers        │  │
│  └──────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
```

### 1. 🏷️ Supervised Learning (Terbimbing)

AI dilatih dengan data yang sudah **diberi label** (jawaban benar).

```
Data Latih:
├── Input: "Apa ibu kota Jepang?" → Label: "Tokyo"
├── Input: "Apa ibu kota Korea?" → Label: "Seoul"
├── Input: "Apa ibu kota Thailand?" → Label: "Bangkok"
│
├── ... ribuan contoh ...
│
└── Model belajar: input pattern → output yang benar
```

**Contoh penggunaan:**
- Klasifikasi email spam/not spam
- Pengenalan wajah
- Prediksi harga rumah

### 2. 📊 Unsupervised Learning (Tanpa Bimbingan)

AI menemukan **pola sendiri** dari data tanpa label.

```
Data Tanpa Label:
├── Data pelanggan 1: usia 25, belanja Rp500rb/bulan
├── Data pelanggan 2: usia 35, belanja Rp2jt/bulan
├── Data pelanggan 3: usia 25, belanja Rp400rb/bulan
├── Data pelanggan 4: usia 40, belanja Rp1.8jt/bulan
│
├── Model menemukan pola:
│   ├── Cluster A: Usia muda, belanja rendah
│   ├── Cluster B: Usia dewasa, belanja tinggi
│   └── ...
```

**Contoh penggunaan:**
- Segmentasi pelanggan
- Deteksi anomali (fraud detection)
- Rekomendasi produk

### 3. 🎮 Reinforcement Learning (Penguatan)

AI belajar melalui **trial and error** dengan sistem reward/punishment.

```
Agent (AI) → Ambil Aksi → Dapat Reward/Punishment → Update Strategi

Contoh:
├── AI bermain chess
│   ├── Pindah bidak ke posisi baik → +1 reward
│   ├── Kehilangan ratu → -10 reward
│   └── AI belajar strategi terbaik dari jutaan game
```

### 4. 🔄 RLHF (Reinforcement Learning from Human Feedback)

Metode khusus untuk **LLM modern** — AI dilatih berdasarkan **preferensi manusia**.

```
Proses RLHF:
│
├── Step 1: Pre-training (belajar dari internet)
├── Step 2: SFT (Supervised Fine-Tuning dengan instruksi)
├── Step 3: RLHF
│   ├── AI menghasilkan beberapa jawaban
│   ├── Manusia memberi ranking (ini terbaik, ini jelek)
│   ├── AI belajar dari preferensi manusia
│   └── Berulang sampai kualitas meningkat
│
└── Hasil: AI yang lebih helpful, harmless, honest
```

**Model yang menggunakan RLHF:**
- ChatGPT / GPT-4o
- Claude (dengan Constitute AI + RLHF)
- Llama (dengan RLHF pipeline)
- DeepSeek (dengan GRPO — Group Relative Policy Optimization)

---

## 📊 Tabel Perbandingan Model Lengkap

| Aspek | GPT-4o | Claude 4 | Gemini 2.0 | DeepSeek V4 | Llama 3 |
|-------|--------|----------|------------|-------------|---------|
| **Developer** | OpenAI | Anthropic | Google | DeepSeek | Meta |
| **Tipe** | Proprietary | Proprietary | Proprietary | Semi-open | Open source |
| **Context Window** | 128K | 200K | 1M | 128K | 128K |
| **Multimodal** | Teks+Gambar+Audio | Teks+Gambar | Teks+Gambar+Audio+Video | Teks | Teks |
| **Coding** | ★★★★☆ | ★★★★★ | ★★★★☆ | ★★★★★ | ★★★★☆ |
| **Kreativitas** | ★★★★★ | ★★★★☆ | ★★★☆☆ | ★★★★☆ | ★★★☆☆ |
| **Analisis** | ★★★★☆ | ★★★★★ | ★★★★☆ | ★★★★★ | ★★★☆☆ |
| **Harga** | Sedang | Sedang | Gratis/Sedang | Murah | Gratis |
| **API Access** | Ya | Ya | Ya | Ya | Ya (lokal) |
| **Bahasa Indonesia** | ★★★★☆ | ★★★★☆ | ★★★★☆ | ★★★★☆ | ★★★☆☆ |

---

## 🧩 Memilih AI yang Tepat untuk Kebutuhanmu

### Decision Tree Sederhana

```
Kebutuhan kamu apa?
│
├── Menulis/kreativitas → GPT-4o atau Claude
├── Coding/debugging → Claude atau DeepSeek
├── Analisis data → Claude atau GPT-4o
├── Membuat gambar → DALL-E/Midjourney/Stable Diffusion
├── Membuat musik → Suno atau Udio
├── Budget terbatas → DeepSeek atau Gemini gratis
├── Privasi tinggi → Llama (lokal)
├── Butuh real-time info → Gemini atau Grok
└── Multimodal (gambar+teks) → Gemini 2.0 atau GPT-4o
```

### Tips Memilih Platform

1. **Mulai gratis** — Semua platform utama punya tier gratis
2. **Coba 2-3 platform** — Bandingkan untuk tugas yang sama
3. **Sesuaikan dengan workflow** — Kalau pakai Google, Gemini paling natural
4. **Evaluasi berkala** — Model terus berkembang, cek update tiap 3 bulan

---

## 📝 Ringkasan Modul 2

```
✅ AI diklasifikasikan berdasarkan: moditas, kemampuan, dan metode pelatihan
✅ 4 jenis moditas: Teks, Gambar, Audio, Multimodal
✅ 3 level kemampuan: Narrow (sekarang), AGI (penelitian), Super (teoritis)
✅ 4 metode pelatihan utama: Supervised, Unsupervised, RL, RLHF
✅ Setiap model punya keunggulan masing-masing — pilih sesuai kebutuhan
✅ Multimodal AI adalah tren masa depan yang sudah mulai nyata
```

---

## 🔑 Key Takeaways

1. **Kenali jenis AI berdasarkan input/output** — Teks, gambar, audio, atau kombinasi (multimodal) untuk memilih tool yang tepat
2. **Semua AI saat ini masih Narrow AI** — spesialis untuk tugas tertentu, belum bisa melakukan semuanya
3. **RLHF adalah kunci kecerdasan AI modern** — feedback manusia membuat AI lebih helpful dan aman
4. **Tidak ada AI yang "terbaik untuk segalanya"** — GPT untuk kreativitas, Claude untuk analisis, DeepSeek untuk harga, Gemini untuk integrasi Google
5. **Multimodal AI berkembang pesat** — kemampuan memproses teks+gambar+audio bersamaan membuka peluang baru

---

## 🏋️ Practice Exercises

### Exercise 1: Analisis Kebutuhan AI
Untuk 3 skenario berikut, tentukan jenis AI dan model apa yang paling cocok:
1. Kamu perlu membuat poster promosi untuk acara kampus
2. Kamu perlu menganalisis 100 review customer dari marketplace
3. Kamu perlu membuat background music untuk video YouTube

### Exercise 2: Bandingkan Model
Kirim prompt yang sama ke 3 model berbeda: "Jelaskan machine learning seperti saya adalah anak SD." Bandingkan kemampuan mereka dalam membuat penjelasan sederhana.

### Exercise 3: Eksplorasi Multimodal
Kirim foto objek apapun ke Gemini/GPT-4o dan minta: "Analisis gambar ini: apa isinya, warna dominan, suasana, dan saran untuk menggunakan gambar ini dalam presentasi bisnis."

### Exercise 4: Peta Metode Pelatihan
Untuk setiap AI yang kamu gunakan sehari-hari (asisten virtual, rekomendasi video, dll), identifikasi metode pelatihan mana yang paling mungkin digunakan.

### Exercise 5: Rencana Penggunaan AI
Buat rencana 1 minggu menggunakan AI untuk produktivitas harian. Tentukan: task apa, model apa, dan kenapa model itu dipilih.

---

## 🚀 Next Module: Cara Memulai Menggunakan AI

> Di **Module 3**, kita akan praktek langsung! Kamu akan belajar step-by-step cara membuat akun di berbagai platform, memulai percakapan pertama dengan AI, dan menghindari kesalahan umum pemula. Hands-on time!',
  NULL,
  '{"slug":"02-jenis-jenis-ai","type":"theory"}',
  20,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '02-jenis-jenis-ai',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-02-jenis-jenis-ai',
  'offering-ai-complete',
  'cb-ai-02-jenis-jenis-ai',
  'Module 2: Jenis-Jenis Kecerdasan Buatan',
  '02-jenis-jenis-ai',
  20,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-02-latihan-jenis-ai',
  'text',
  'Latihan Modul 2: Jenis-Jenis Artificial Intelligence',
  '# 🔍 Latihan Modul 2: Jenis-Jenis Artificial Intelligence

> **Waktu estimasi:** 45-60 menit
> **Tools yang dibutuhkan:** Browser, HP Android/iOS, akses internet
> **Tipe:** Research & hands-on practice

---

## 📋 Petunjuk Umum

1. Kerjakan latihan secara berurutan untuk pengalaman belajar optimal
2. Gunakan HP kamu sendiri untuk Latihan 2 — HP-mu penuh dengan AI!
3. Jangan copy-paste jawaban AI mentah-mentah — pahami dulu, lalu tulis versimu sendiri

---

## 🏋️ Latihan 1: Klasifikasikan Aplikasi AI

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Klasifikasikan 10 aplikasi/produk AI berikut ke dalam kategori yang benar:

| Kategori | Keterangan |
|---|---|
| 📝 **Text** | AI yang bekerja dengan teks (chatbot, penerjemah, dll) |
| 🖼️ **Image** | AI yang bekerja dengan gambar/foto |
| 🎵 **Audio** | AI yang bekerja dengan suara/music |
| 🌐 **Multimodal** | AI yang bisa beberapa sekaligus (teks + gambar + suara) |

### Daftar Aplikasi AI untuk Diklasifikasikan

| No | Aplikasi AI | Kategori (Text/Image/Audio/Multimodal) |
|---|---|---|
| 1 | ChatGPT | |
| 2 | DALL·E / Midjourney | |
| 3 | Google Translate | |
| 4 | Shazam | |
| 5 | Grammarly | |
| 6 | Lensa AI / FaceApp | |
| 7 | Spotify Discover Weekly | |
| 8 | Siri / Google Assistant | |
| 9 | GitHub Copilot | |
| 10 | Gemini (Google) | |

### Contoh Jawaban yang Benar

```
1. ChatGPT → Text (bisa juga Multimodal di versi terbaru)
2. DALL·E / Midjourney → Image
3. Google Translate → Text
4. Shazam → Audio
5. Grammarly → Text
6. Lensa AI / FaceApp → Image
7. Spotify Discover Weekly → Audio (rekomendasi berbasis AI)
8. Siri / Google Assistant → Multimodal
9. GitHub Copilot → Text (kode)
10. Gemini → Multimodal
```

### Tips

- Beberapa AI memang bisa masuk lebih dari satu kategori — itu wajar!
- Gunakan AI (ChatGPT/Gemini) untuk memverifikasi klasifikasimu

### Bonus Challenge

Cari 5 aplikasi AI lain yang **belum ada di daftar** dan klasifikasikan!

---

## 🏋️ Latihan 2: AI di HP Kamu

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Buka HP kamu sekarang dan **identifikasi SEMUA fitur yang menggunakan AI**. Kemungkinan besar kamu akan terkejut betapa banyaknya!

### Langkah-langkah

1. Buka **Settings** HP kamu
2. Cek fitur-fitur berikut (atau yang serupa):

### Checklist AI di HP

**📸 Kamera:**
- [ ] Scene optimizer / auto-enhance
- [ ] Portrait mode (bokeh effect)
- [ ] Night mode / low light enhancement
- [ ] Object detection / AI tags
- [ ] Magic eraser / object removal

**🎤 Voice:**
- [ ] Voice typing / speech-to-text
- [ ] Voice assistant (Siri/Google Assistant)
- [ ] Voice recognition / wake word
- [ ] Live caption / subtitle

**⌨️ Keyboard:**
- [ ] Autocorrect / spell check
- [ ] Next word prediction
- [ ] Smart replies / suggested responses
- [ ] Grammar suggestions

**📱 Apps:**
- [ ] Photo editing AI (Portrait lighting, filters)
- [ ] Translation (Google Translate camera mode)
- [ ] Navigation (route prediction, traffic)
- [ ] Music recommendation (Spotify/Apple Music)
- [ ] Shopping recommendation (Shopee/Tokopedia)
- [ ] Social media (feed algorithm, content suggestion)

**🔐 Security:**
- [ ] Face unlock / Face ID
- [ ] Fingerprint recognition
- [ ] Fraud detection (banking apps)

### Catatan Pengalaman

Isi minimal 8 fitur AI yang kamu temukan di HP:

| No | Fitur AI | Nama Aplikasi | Penjelasan Singkat |
|---|---|---|---|
| 1 | | | |
| 2 | | | |
| 3 | | | |
| 4 | | | |
| 5 | | | |
| 6 | | | |
| 7 | | | |
| 8 | | | |

### 💡 Refleksi Singkat

> Ternyata, kita sudah menggunakan AI setiap hari tanpa sadar!
> Berapa banyak fitur AI yang kamu temukan? _____ fitur

---

## 🏋️ Latihan 3: Bandingkan 3 Model AI dengan Prompt yang Sama

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 15 menit

### Instruksi

Pilih **1 prompt** dari daftar berikut dan kirim ke **3 AI berbeda**. Bandingkan hasilnya secara detail.

### Prompt Pilihan (pilih salah satu)

**Pilihan A — Analisis:**
> "Analisis kelebihan dan kekurangan belajar online vs belajar di kelas untuk mahasiswa Indonesia"

**Pilihan B — Kreatif:**
> "Buat cerita pendek 100 kata tentang seorang petani Indonesia yang menemukanAI di ladangnya"

**Pilihan C — Praktis:**
> "Buat rencana diet 1 minggu untuk mahasiswa dengan budget Rp 50.000/hari"

### Platform yang Harus Dibandingkan

1. **ChatGPT** (chat.openai.com) — pilih model GPT-4o (gratis) atau GPT-3.5
2. **Claude** (claude.ai) — pilih Claude 3.5 Sonnet
3. **Gemini** (gemini.google.com) — pilih Gemini 2.0 Flash

### Tabel Perbandingan

| Kriteria | ChatGPT | Claude | Gemini |
|---|---|---|---|
| **Kecepatan jawaban** | | | |
| **Kedalaman analisis** | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ |
| **Kreativitas** | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ |
| **Akurasi fakta** | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ |
| **Kemudahan bahasa** | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ | ⭐/⭐⭐/⭐⭐⭐ |
| **Panjang jawaban** | Pendek/Sedang/Panjang | Pendek/Sedang/Panjang | Pendek/Sedang/Panjang |
| **Format rapi?** | Ya/Tidak | Ya/Tidak | Ya/Tidak |
| **Favoritmu?** | ✅ atau ❌ | ✅ atau ❌ | ✅ atau ❌ |

### Contoh Hasil Perbandingan

```
Prompt: "Analisis belajar online vs di kelas"

ChatGPT: 4 paragraf, terstruktur dengan heading, ada bullet points,
         analisis seimbang, ada data umum tentang efektivitas.
         
Claude: Lebih panjang, nuansa lebih kaya, mempertimbangkan konteks
        Indonesia, ada rekomendasi personal untuk mahasiswa.
        
Gemini: Ringkas, langsung ke poin, ada tabel perbandingan visual,
        tapi kurang kedalaman analisis.

Kesimpulan: Untuk tugas analisis, saya lebih suka [X]
```

### Tugas Refleksi

Jawab dalam 3 kalimat:
1. Platform mana yang hasilnya paling bagus untuk prompt ini?
2. Platform mana yang paling cepat merespons?
3. Apakah ada perbedaan signifikan antara ketiganya?

---

## 🏋️ Latihan 4: Tabel Perbandingan Model AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Pilih **1 use case** dari daftar berikut, lalu buat tabel perbandingan model AI yang cocok untuk use case tersebut.

### Use Cases (pilih salah satu)

| No | Use Case | Deskripsi |
|---|---|---|
| A | Menulis artikel blog | Buat konten blog yang SEO-friendly |
| B | Debug kode programming | Perbaiki error di kode Python/JS |
| C | Terjemahan bahasa | Terjemahkan dokumen Indonesia → Inggris |
| D | Buat presentasi | Susun materi presentasi yang menarik |
| E | Analisis data | Analisis data penjualan dari CSV |

### Template Tabel

Berdasarkan use case yang kamu pilih, isi tabel ini:

| Model AI | Kelebihan untuk Use Case Ini | Kekurangan | Harga | Cocok untuk Pemula? |
|---|---|---|---|---|
| ChatGPT-4o | | | Gratis (limited) | Ya |
| Claude 3.5 | | | Gratis (limited) | Ya |
| Gemini 2.0 | | | Gratis | Ya |
| Llama 3.1 | | | Gratis (local) | Tidak |
| Mistral | | | Gratis | Tidak |

### Contoh Isian (Use Case: Menulis Artikel Blog)

```
| ChatGPT-4o   | Artikel well-structured, SEO-friendly | Terkadang generic | Gratis | ✅ Ya |
| Claude 3.5   | Writing quality tinggi, nuansa natural | Kurang cepat | Gratis | ✅ Ya |
| Gemini 2.0   | Integrasi Google Search, fakta terkini | Kurang kreatif | Gratis | ✅ Ya |
| Llama 3.1    | Gratis tanpa batas, bisa offline       | Perlu setup       | Gratis | ❌ Tidak |
```

### Minta Bantuan AI

Ketik ke ChatGPT/Gemini:
```
Bandingkan model AI berikut untuk [use case yang kamu pilih]:
ChatGPT-4o, Claude 3.5 Sonnet, Gemini 2.0 Flash
Buatkan dalam format tabel markdown dengan kolom: Model, Kelebihan, Kekurangan, Harga, Rating.
```

Lalu bandingkan hasil AI dengan penilaianmu sendiri!

---

## 🏋️ Latihan 5: Mini Research — 5 AI Tools Terbaru 2026

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 15 menit

### Instruksi

Gunakan **Perplexity AI** (perplexity.ai) atau AI search untuk menemukan **5 tools AI terbaru yang diluncurkan atau diperbarui pada tahun 2026**.

### Langkah-langkah

1. Buka [Perplexity.ai](https://perplexity.ai) (gratis, ada fitur search)
2. Ketik:
```
Apa saja AI tools dan product baru yang diluncurkan atau 
update besar di tahun 2026? Sebutkan minimal 5 dengan 
penjelasan singkat masing-masing.
```

3. **Verifikasi** informasi — buka website resmi masing-masing tool
4. Isi tabel berikut:

### Tabel AI Tools Terbaru 2026

| No | Nama Tool | Perusahaan | Fungsi Utama | Website | Gratis? | Catatan |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |
| 4 | | | | | | |
| 5 | | | | | | |

### Contoh Isian (Template)

```
| 1 | Sora    | OpenAI     | Generate video dari teks     | sora.com     | Limited | AI video generator |
| 2 | NotebookLM | Google  | Research assistant AI       | notebooklm.google.com | Ya | AI research tool |
| 3 | Devin   | Cognition  | AI software engineer        | devin.ai     | No      | AI coding agent |
| 4 | Suno    | Suno Inc   | AI music generation         | suno.com     | Limited | Buat lagu dari teks |
| 5 | Gamma   | Gamma.app  | AI presentation maker       | gamma.app    | Limited | Presentasi otomatis |
```

### Tugas Evaluasi

Untuk setiap tool yang kamu temukan, jawab:
1. **Masalah apa** yang tool ini selesaikan?
2. **Siapa target penggunanya?** (pelajar, profesional, umum)
3. **Apakah kamu tertarik untuk mencobanya?** Mengapa?

### Tips untuk Research

- Jangan hanya mengandalkan 1 sumber — cross-check dengan 2 sumber lain
- Cek apakah tool benar-benar ada (bukan hasil halusinasi AI!)
- Perhatikan tanggal rilis — pastikan benar-benar 2026

---

## 🎯 Ringkasan & Lanjutan

### Yang Sudah Kamu Pelajari

- ✅ Mengklasifikasikan AI berdasarkan tipe input/output
- ✅ Menemukan AI tersembunyi di HP sehari-hari
- ✅ Membandingkan model AI yang berbeda
- ✅ Membuat tabel perbandingan untuk use case spesifik
- ✅ Research tools AI terbaru dengan sumber yang bisa diverifikasi

### Challenge Tambahan

1. **Buat thread/media sosial** tentang "5 AI yang Saya Pakai Setiap Hari" — buktikan betapa dekatnya AI dengan kehidupan kita
2. **Coba 1 tool baru** dari hasil researchmu dan berikan review singkat
3. **Diskusi:** Bagaimana AI tools akan mempengaruhi pekerjaan di bidangmu?

### 📝 Catatan Penting

> Mengenal jenis-jenis AI membantu kita memilih tool yang tepat untuk kebutuhan.
> Tidak ada satu AI yang terbaik untuk semua hal — pahami kelebihan dan kekurangan
> masing-masing agar bisa memanfaatkan AI secara optimal!',
  NULL,
  '{"slug":"02-latihan-jenis-ai","type":"exercise"}',
  25,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '02-latihan-jenis-ai',
  NULL,
  40,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-02-latihan-jenis-ai',
  'offering-ai-complete',
  'cb-ai-02-latihan-jenis-ai',
  'Latihan Modul 2: Jenis-Jenis Artificial Intelligence',
  '02-latihan-jenis-ai',
  25,
  40,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-03-cara-pakai-ai',
  'text',
  'Module 3: Cara Memulai Menggunakan AI',
  '# Module 3: Cara Memulai Menggunakan AI

> "Langkah pertama selalu yang tersulit — tapi menggunakan AI lebih mudah dari yang kamu kira."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Membuat akun dan mulai menggunakan 4 platform AI utama
- Memulai percakapan produktif dengan AI
- Menggunakan teknik iterasi untuk memperbaiki hasil
- Menghindari kesalahan umum pemula
- Menerapkan pattern dasar prompting

---

## 📋 Step 1: Pilih Platform AI

🧠 ════════════════════════════════════════════════════════════════

### 🗺️ Peta Perjalanan: Mulai AI dalam 5 Langkah

```
┌─────────────────────────────────────────────────────────────────┐
│              🚀 5 LANGKAH MEMULAI AI                           │
│                                                                 │
│   ① PILIH      ② BUAT        ③ NGOBROL   ④ ITERASI   ⑤ JAGO  │
│  ┌──────┐    ┌──────┐     ┌──────┐     ┌──────┐    ┌──────┐  │
│  │      │───→│      │────→│      │────→│      │───→│      │  │
│  │Pilih │    │Daftar│     │Kirim │     │Perba-│    │Master│  │
│  │Platf.│    │Akun  │     │Prompt│     │ikki  │    │Skill │  │
│  │      │    │      │     │Pertama│     │Prompt│    │      │  │
│  └──────┘    └──────┘     └──────┘     └──────┘    └──────┘  │
│   🖥️           📧            💬           🔄          🏆       │
│                                                                 │
│  ⏱️ ~5 menit   ⏱️ ~5 menit   ⏱️ ~10 menit  ⏱️ Ongoing   🎓     │
│                                                                 │
│  💡 KUNCI: Mulai GRATIS, langsung praktek, tidak perlu install!│
└─────────────────────────────────────────────────────────────────┘
```

### Perbandingan Platform untuk Pemula

| Platform | Gratis? | Mudah Dipakai? | Daftar | Keunggulan Pemula |
|----------|---------|----------------|--------|-------------------|
| **ChatGPT** | ✅ Ya | ★★★★★ | chat.openai.com | Paling populer, tutorial banyak |
| **Gemini** | ✅ Ya | ★★★★★ | gemini.google.com | Sudah punya akun Google |
| **Claude** | ✅ Ya | ★★★★☆ | claude.ai | Jawaban analitis berkualitas |
| **DeepSeek** | ✅ Ya | ★★★★☆ | chat.deepseek.com | Gratis, performa tinggi |

### Rekomendasi untuk Mulai

```
Belum punya akun sama sekali?
├── Paling mudah: Gemini (login pakai Google)
├── Paling populer: ChatGPT (daftar email/biasa)
├── Gratis + bagus: DeepSeek (daftar email/biasa)
└── Analisis terbaik: Claude (daftar email/biasa)
```

---

## 📋 Step 2: Membuat Akun

### ChatGPT (OpenAI)

```
1. Buka browser → chat.openai.com
2. Klik "Sign up"
3. Pilih metode daftar:
   ├── Email + Password
   ├── Login dengan Google
   ├── Login dengan Apple
   └── Login dengan Microsoft
4. Verifikasi email/ponsel
5. Selesai! Kamu bisa langsung chat
```

**Tips:**
- Gratis untuk GPT-4o mini dan GPT-4o (terbatas)
- Upgrade ke Plus ($20/bulan) untuk akses penuh ke GPT-4o, DALL-E, GPTs

### Gemini (Google)

```
1. Buka browser → gemini.google.com
2. Login dengan akun Google kamu
3. Setujui Terms of Service
4. Selesai! Langsung bisa pakai
```

**Tips:**
- Sangat mudah karena sudah pakai akun Google
- Versi Advanced (bayar) punya Gemini 2.0 Pro dengan 1M context
- Terintegrasi langsung dengan ekosistem Google

### Claude (Anthropic)

```
1. Buka browser → claude.ai
2. Klik "Sign up"
3. Daftar dengan email atau Google
4. Verifikasi email
5. Mulai chat!
```

**Tips:**
- Gratis untuk Claude Sonnet (terbatas)
- Pro ($20/bulan) untuk Claude Opus + lebih banyak usage
- Sangat bagus untuk coding dan analisis mendalam

### DeepSeek

```
1. Buka browser → chat.deepseek.com
2. Klik "Sign up" atau "Log in"
3. Daftar dengan email atau nomor HP
4. Verifikasi
5. Mulai gunakan DeepSeek!
```

**Tips:**
- Sepenuhnya gratis untuk penggunaan dasar
- Performa setara model premium lainnya
- Mode "DeepThink" untuk penalaran mendalam

---

## 📋 Step 3: Mulai Ngobrol dengan AI

### 5 Prompt Pertama yang Harus Kamu Coba

#### Prompt 1: Perkenalan Diri

```
Halo! Saya [nama], seorang [peran/pekerjaan].
Saya tertarik belajar AI untuk [tujuan].
Bisa bantu saya memulai dengan menjelaskan
bagaimana AI bisa membantu pekerjaan saya?
```

**Contoh:**
```
Halo! Saya Andi, seorang mahasiswa teknik informatika.
Saya tertarik belajar AI untuk membantu coding dan menulis paper.
Bisa bantu saya memulai dengan menjelaskan
bagaimana AI bisa membantu pekerjaan saya?
```

#### Prompt 2: Penjelasan Konsep

```
Jelaskan [konsep] dengan cara yang sederhana,
seperti menjelaskan ke teman yang belum tahu apa-apa.
Gunakan analogi dan contoh nyata.
```

**Contoh:**
```
Jelaskan apa itu "machine learning" dengan cara yang sederhana,
seperti menjelaskan ke teman SMA yang belum tahu apa-apa.
Gunakan analogi dan contoh nyata dari kehidupan sehari-hari.
```

#### Prompt 3: Bantuan Praktis

```
Saya sedang [deskripsi situasi].
Tolong bantu saya dengan [tugas spesifik].
Format: [pilihan format: poin, tabel, langkah-langkah, dll]
```

**Contoh:**
```
Saya sedang mempersentasikan proposal skripsi besok.
Tolong bantu saya membuat poin-poin penting
yang harus ada dalam presentasi 15 menit.
Format: poin-poin dengan penjelasan singkat per poin.
```

#### Prompt 4: Belajar Sesuatu yang Baru

```
Saya ingin belajar [topik] dari nol.
Buatkan kurikulum belajar selama [durasi]
dengan urutan topik yang logis.
Setiap topik harus:
- Penjelasan singkat
- Sumber belajar yang direkomendasikan
- Latihan praktis
```

**Contoh:**
```
Saya ingin belajar Python dari nol.
Buatkan kurikulum belajar selama 2 minggu
dengan urutan topik yang logis.
Setiap topik harus:
- Penjelasan singkat
- Contoh kode yang bisa langsung dicoba
- Latihan praktis 1 soal
```

#### Prompt 5: Review dan Feedback

```
Tolong review [dokumen/kode/tulisan] saya.
Berikan:
1. Poin yang sudah bagus
2. Yang perlu diperbaiki
3. Saran spesifik untuk perbaikan
```

---

## 📋 Step 4: Iterasi — Kunci Hasil Terbaik

### Apa itu Iterasi?

**Iterasi** = memperbaiki dan memperkaya prompt berdasarkan respons AI sebelumnya.

```
Iterasi 1: "Buatkan resep nasi goreng"
     ↓
Iterasi 2: "Buatkan resep nasi goreng seafood yang pedas"
     ↓
Iterasi 3: "Tambahkan tips untuk pemula yang belum jago masak"
     ↓
Iterasi 4: "Format dalam tabel: bahan | takaran | langkah"
     ↓
Hasil: Resep yang tepat sesuai kebutuhanmu!
```

### Contoh Iterasi dalam Kode

```python
# Contoh workflow iterasi dengan AI

# === Iterasi 1: Prompt awal ===
prompt_v1 = "Tulis email untuk rekan kerja"
# AI akan memberikan email generik

# === Iterasi 2: Tambah konteks ===
prompt_v2 = """
Tulis email untuk rekan kerja:
- Tujuan: meminta update proyek yang sudah deadline 3 hari lalu
- Nada: profesional tapi friendly
- Penerima: manager divisi marketing
- Sifatnya: follow-up kedua (sudah follow-up 1 minggu lalu)
"""
# AI memberikan email yang lebih spesifik

# === Iterasi 3: Refine ===
prompt_v3 = """
Email di atas bagus. Sekarang:
- Tambahkan kalimat pembuka yang lebih personal
- Buat CTA (call to action) lebih jelas
- Maksimal 150 kata
- Sertakan subject line yang menarik
"""
# AI memberikan versi final yang siap kirim

# === Iterasi 4: Final touch ===
prompt_v4 = """
Sempurna! Sekarang buatkan 2 versi subject line:
1. Formal (untuk email client)
2. Lebih casual (jika sudah sering komunikasi)
"""
```

---

## 📋 Step 5: Tips Pemula

### ✅ DO (Lakukan Ini)

| No | Tips | Contoh |
|----|------|--------|
| 1 | **Berikan konteks yang cukup** | "Saya developer Python, bantu debug code ini..." |
| 2 | **Gunakan bahasa yang jelas** | Hindari ambigu, spesifik tentang format output |
| 3 | **Minta format tertentu** | "Buat dalam bentuk tabel", "Gunakan poin-poin" |
| 4 | **Iterasi untuk perbaikan** | "Tambahkan X", "Buang bagian Y", "Buat lebih formal" |
| 5 | **Verifikasi informasi penting** | Cek fakta, angka, dan referensi dari sumber lain |
| 6 | **Gunakan AI sebagai starting point** | Edit dan sesuaikan dengan kebutuhanmu |
| 7 | **Simpan prompt yang berhasil** | Buat koleksi prompt untuk referensi masa depan |

### ❌ DON''T (Hindari Ini)

| No | Kesalahan | Mengapa Salah |
|----|-----------|---------------|
| 1 | **Prompt terlalu pendek/vague** | "Tolong buatkan email" → hasil tidak relevan |
| 2 | **Menganggap AI selalu benar** | AI bisa salah informasi (hallucination) |
| 3 | **Tidak memberi konteks** | AI tidak tahu situasimu kecuali kamu jelaskan |
| 4 | **Copy-paste tanpa edit** | Hasil AI perlu disesuaikan dengan situasi nyata |
| 5 | **Marah pada AI** | AI tidak punya emosi, lebih baik reformulate prompt |
| 6 | **Pakai prompt sama untuk semua model** | Setiap model punya gaya dan kekuatan berbeda |
| 7 | **Tidak memberi feedback** | AI belajar dari konteks percakapan, gunakan itu |

---

## 📋 Pattern Dasar Prompting

🧠 ════════════════════════════════════════════════════════════════

### 🏗️ Anatomi Prompt yang Baik

```
┌─────────────────────────────────────────────────────────────────┐
│              🏗️ ANATOMI PROMPT YANG BAIK                      │
│                                                                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │ 👤 ROLE  │  │ 🎯 TASK  │  │ 📋 KONTEKS│  │ 📐 FORMAT │      │
│  │          │  │          │  │          │  │          │      │
│  │ "Kamu    │  │ "Tulis   │  │ "Saya    │  │ "Dalam   │      │
│  │ adalah   │  │ email    │  │ startup  │  │ bentuk   │      │
│  │ senior   │  │ follow-  │  │ edtech"  │  │ tabel"   │      │
│  │ copy-    │  │ up untuk │  │          │  │          │      │
│  │ writer"  │  │ client"  │  │          │  │          │      │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘      │
│       │              │              │              │             │
│       └──────────────┴──────────────┴──────────────┘             │
│                          │                                      │
│                   ┌──────▼──────┐                               │
│                   │  🏆 OUTPUT  │                               │
│                   │  Berkualitas│                               │
│                   │  Tinggi     │                               │
│                   └─────────────┘                               │
│                                                                 │
│  💡 Tanpa ROLE     → AI tidak tahu perspektif                  │
│  💡 Tanpa TASK     → AI menebak-nebak                          │
│  💡 Tanpa KONTEKS  → Output terlalu generik                    │
│  💡 Tanpa FORMAT   → Tidak sesuai kebutuhan                    │
└─────────────────────────────────────────────────────────────────┘
```

### Pattern 1: Role-Task-Format (RTF)

```
Anda adalah [ROLE].
Tugas saya: [TASK].
Format output: [FORMAT].
```

**Contoh:**
```
Anda adalah senior UX designer dengan 10 tahun pengalaman.
Tugas saya: Review wireframe homepage toko online saya.
Format output: 
- Daftar masalah (urutkan dari prioritas tinggi ke rendah)
- Rekomendasi per masalah
- Mockup saran perubahan (deskripsi)
```

### Pattern 2: Context-Instruction-Input-Output (CIIO)

```
KONTEKST: [Situasi/kondisi]
INSTRUKSI: [Apa yang harus dilakukan]
INPUT: [Data yang diberikan]
OUTPUT: [Format yang diinginkan]
```

**Contoh:**
```
KONTEKST: Saya punya startup edtech untuk siswa SMA
INSTRUKSI: Buat strategi marketing digital 3 bulan pertama
INPUT: Budget Rp10 juta/bulan, target Jaksel & Bandung
OUTPUT: Tabel bulanan: Aktivitas | Channel | Budget | KPI
```

### Pattern 3: Anchor-Elaborate-Refine (AER)

```
ANCHOR: [Pernyataan/jawaban awal]
ELABORATE: [Kembangkan lebih detail]
REFINE: [Perbaiki sesuai kebutuhan]
```

**Contoh:**
```
ANCHOR: Saya ingin membuat aplikasi toko online
ELABORATE: Khusus untuk UMKM lokal yang jual makanan tradisional
REFINE: Dengan fitur pre-order, integrasi GoPay/OVO, dan 
        dashboard penjualan sederhana untuk pemilik yang 
        gaptek
```

### Pattern 4: Condition-Action-Rule (CAR)

```
KONDISI: [Kapan aturan berlaku]
AKSI: [Yang harus dilakukan]
ATURAN: [Batasan/baku yang harus diikuti]
```

**Contoh:**
```
KONDISI: Ketika customer bertanya tentang produk yang habis
AKSI: Tawarkan alternatif serupa + jadwal restock
ATURAN: 
- Jangan bilang "habis" — gunakan "stok sementara tidak tersedia"
- Selalu tawarkan minimal 2 alternatif
- Cantumkan estimasi kapan ready stock kembali
```

### Pattern 5: Persona-Konteks-Tugas (PKT)

```
Bayangkan Anda adalah [PERSONA].
Anda bekerja di [KONTEKST].
Tugas Anda: [TUGAS SPESIFIK]
```

**Contoh:**
```
Bayangkan Anda adalah CFO startup fintech Series A.
Startup kami baru dapat pendanaan $5M.
Tugas Anda: Buat cash flow projection 12 bulan ke depan
dengan asumsi tim 20 orang, burn rate $200K/bulan,
target break-even di bulan ke-18.
```

---

## 📋 Common Mistakes dan Solusinya

🧠 ════════════════════════════════════════════════════════════════

### ⚡ Before/After: Prompt Buruk vs Prompt Bagus

```
┌─────────────────────────────────────────────────────────────────┐
│            ❌ SEBELUM vs ✅ SESUDAH                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ❌ PROMPT BURUK:                                              │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  "Buatkan email"                                         │   │
│  │                                                          │   │
│  │  ⚠️ Masalah:                                              │   │
│  │  • Tidak ada konteks siapa penerima                       │   │
│  │  • Tidak ada tujuan email                                 │   │
│  │  • Tidak ada nada yang diinginkan                         │   │
│  │  • Tidak ada batasan format                               │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          │                                      │
│                    🔄 PERBAIKAN                                │
│                          │                                      │
│  ✅ PROMPT BAGUS:                                               │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  "Tulis email follow-up untuk client yang belum bayar   │   │
│  │   invoice Rp 15 juta yang sudah jatuh tempo 7 hari.     │   │
│  │   Nada: profesional tapi tegas.                          │   │
│  │   Sertakan deadline pembayaran dan konsekuensi.          │   │
│  │   Maksimal 200 kata."                                    │   │
│  │                                                          │   │
│  │  ✅ Komponen:                                              │   │
│  │  • ROLE: Professional writer                              │   │
│  │  • TASK: Follow-up email                                  │   │
│  │  • KONTEKS: Invoice Rp15jt, 7 hari jatuh tempo          │   │
│  │  • TONE: Profesional tapi tegas                          │   │
│  │  • BATASAN: Maks 200 kata                                │   │
│  │  • ISI: Deadline + konsekuensi                           │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                 │
│  📊 Hasil: Prompt bagus = output 5-10x lebih relevan!          │
└─────────────────────────────────────────────────────────────────┘
```

### Mistake 1: Prompt Terlalu Pendek

```
❌ "Buatkan email"
✅ "Tulis email follow-up untuk client yang belum bayar invoice 
    Rp 15 juta yang sudah jatuh tempo 7 hari lalu. 
    Nada: profesional tapi tegas. 
    Sertakan deadline pembayaran dan konsekuensi.
    Maksimal 200 kata."
```

### Mistake 2: Tidak Memberi Contoh

```
❌ "Buatkan deskripsi produk yang bagus"
✅ "Buatkan deskripsi produk untuk:
    - Produk: Tas ransel anti-air untuk laptop 15 inch
    - Target: Mahasiswa dan profesional muda
    - Harga: Rp 350.000
    - Gaya: Seperti contoh ini: 
      ''Ringan, tahan hujan, muat semua kebutuhanmu.''
    - Panjang: 100-150 kata"
```

### Mistake 3: Tidak Memanfaatkan Multi-Turn

```
❌ Satu prompt panjang yang mencoba melakukan semuanya

✅ Multi-turn approach:
   Turn 1: "Bantu saya brainstorm ide konten Instagram untuk cafe"
   Turn 2: "Yang nomor 3 bagus! Kembangkan jadi 5 caption siap pakai"
   Turn 3: "Tambahkan hashtag yang relevan untuk setiap caption"
   Turn 4: "Buatin jadwal posting 1 minggu dari caption-caption ini"
```

### Mistake 4: Mengabaikan Batasan AI

```python
# Yang HARUS diketahui pemula:
limitations = {
    "knowledge_cutoff": "AI mungkin tidak tahu info terbaru",
    "no_real_time": "AI tidak bisa cek cuaca/harga saham live",
    "no_internet": "Beberapa model tidak bisa browse internet",
    "hallucination": "AI bisa membuat fakta yang tidak ada",
    "no_memory": "Setiap chat baru, AI lupa konteks sebelumnya",
    "no_emotions": "AI tidak benar-benar memahami perasaanmu",
}
```

---

## 📝 Latihan Praktis: Buat Akun dan Coba!

### Checklist Mulai AI

```
□ Buka chat.openai.com → Daftar → Kirim prompt pertama
□ Buka gemini.google.com → Login Google → Kirim prompt pertama
□ Buka claude.ai → Daftar → Kirim prompt pertama
□ Buka chat.deepseek.com → Daftar → Kirim prompt pertama
□ Bandingkan respons keempat model untuk pertanyaan yang sama
```

### Prompt Pertama yang Wajib Dicoba

```
Prompt universal untuk semua platform:
"Saya adalah [peran kamu]. Saya ingin belajar menggunakan AI 
untuk membantu [aktivitas utama]. Bisa berikan:
1. 5 cara AI bisa membantu pekerjaan/belajar saya
2. Contoh prompt yang bisa saya coba sekarang
3. Tips khusus untuk pemula di bidang saya"
```

---

## 📝 Ringkasan Modul 3

```
✅ 4 platform utama: ChatGPT, Gemini, Claude, DeepSeek — semua punya tier gratis
✅ Mulai dari yang sederhana, tambah konteks seiring waktu
✅ Iterasi = kunci hasil terbaik — jangan puas dengan respons pertama
✅ 5 pattern dasar: RTF, CIIO, AER, CAR, PKT
✅ Hindari 7 kesalahan umum pemula
✅ Selalu verifikasi informasi penting dari sumber lain
```

---

## 🔑 Key Takeaways

1. **Mulai sekarang, mulai gratis** — Semua platform utama menawarkan tier gratis yang cukup untuk belajar
2. **Prompt yang baik = konteks + instruksi + format** — Jangan harap AI membaca pikiranmu
3. **Iterasi adalah kunci** — Respons pertama jarang yang terbaik; gunakan percakapan untuk memperbaiki
4. **Pattern prompting mempermudah** — Gunakan RTF, CIIO, atau CAR sebagai kerangka prompt
5. **AI adalah alat, kamu adalah otaknya** — Verifikasi, edit, dan sesuaikan semua hasil AI

---

## 🏋️ Practice Exercises

### Exercise 1: Setup Lengkap
Buat akun di keempat platform (ChatGPT, Gemini, Claude, DeepSeek). Kirim prompt yang sama ke keempatnya dan buat tabel perbandingan kualitas jawaban.

### Exercise 2: Iterasi Challenge
Mulai dengan prompt: "Buatkan outline presentasi tentang climate change." 
Lakukan minimal 4 iterasi sampai kamu puas dengan hasilnya. Dokumentasikan setiap iterasi.

### Exercise 3: Pattern Practice
Untuk setiap pattern (RTF, CIIO, AER, CAR, PKT), buat 1 prompt untuk kebutuhan nyata kamu. Catat hasilnya.

### Exercise 4: Error Spotting
Kirim 3 prompt yang disengaja buruk (terlalu pendek, ambigu, tanpa konteks). Perhatikan bagaimana AI merespons. Lalu perbaiki prompt tersebut dan bandingkan hasilnya.

### Exercise 5: Daily AI Integration
Pilih 3 aktivitas harianmu (misal: cek email, rencana jadwal, cari informasi). Untuk masing-masing, buat prompt yang bisa kamu gunakan setiap hari.

---

## 🚀 Next Module: Prompt Engineering Dasar

> Di **Module 4**, kita akan mendalami **10 teknik Prompt Engineering** yang akan mengubah cara kamu berinteraksi dengan AI. Dari zero-shot hingga chain of thought, dari role-playing hingga framework CRISPE — semua akan dibahas dengan contoh praktis yang langsung bisa kamu coba!',
  NULL,
  '{"slug":"03-cara-pakai-ai","type":"theory"}',
  30,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '03-cara-pakai-ai',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-03-cara-pakai-ai',
  'offering-ai-complete',
  'cb-ai-03-cara-pakai-ai',
  'Module 3: Cara Memulai Menggunakan AI',
  '03-cara-pakai-ai',
  30,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-03-latihan-cara-pakai',
  'text',
  'Latihan Modul 3: Cara Menggunakan AI dengan Efektif',
  '# 🚀 Latihan Modul 3: Cara Menggunakan AI dengan Efektif

> **Waktu estimasi:** 50-65 menit
> **Tools yang dibutuhkan:** Browser, minimal 3 platform AI (akun gratis)
> **Tipe:** Hands-on practice — semakin banyak coba, semakin mahir!

---

## 📋 Petunjuk Umum

Modul ini adalah **praktik langsung** — kamu akan belajar cara membuat AI bekerja untukmu. Mulai dari daftar akun sampai menulis prompt yang efektif.

> ⚡ **Ingat:** Prompt yang bagus = jawaban yang bagus. Prompt yang jelek = jawaban yang kurang berguna.
> Di sinilah seni menggunakan AI dimulai!

---

## 🏋️ Latihan 1: Daftar di 3 Platform AI

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Daftar (buat akun gratis) di **3 platform AI berbeda**. Pilih minimal 3 dari daftar berikut:

### Platform AI Gratis

| No | Platform | URL | Kelebihan | Pendaftaran |
|---|---|---|---|---|
| 1 | **ChatGPT** | chat.openai.com | Paling populer, mudah dipakai | Email/Google |
| 2 | **Claude** | claude.ai | Tulisan berkualitas tinggi | Email/Google |
| 3 | **Gemini** | gemini.google.com | Terintegrasi Google, gratis penuh | Akun Google |
| 4 | **Perplexity** | perplexity.ai | Search + AI, ada citation | Email/Google |
| 5 | **Copilot** | copilot.microsoft.com | Terintegrasi Bing | Akun Microsoft |

### Checklist Pendaftaran

- [ ] Platform 1: _______________ — Status: ✅ Berhasil / ❌ Gagal
- [ ] Platform 2: _______________ — Status: ✅ Berhasil / ❌ Gagal
- [ ] Platform 3: _______________ — Status: ✅ Berhasil / ❌ Gagal

### Tips Pendaftaran

- Gunakan **akun Gmail** untuk mempermudah proses daftar
- Jika diminta nomor HP, beberapa platform menerima email alternatif
- **ChatGPT** paling mudah — bisa langsung pakai tanpa email (mode guest)
- Pastikan kamu **masuk ke versi gratis/free tier**

---

## 🏋️ Latihan 2: Kirim 5 Prompt ke Masing-masing Platform

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 20 menit

### Instruksi

Kirim **5 prompt berikut** ke **masing-masing platform** yang sudah kamu daftar. Catat kualitas jawaban di tabel.

### 5 Prompt untuk Diuji

**Prompt 1 — Penjelasan Konsep:**
> "Jelaskan apa itu machine learning dengan bahasa yang bisa dipahami anak SMA"

**Prompt 2 — Penulisan Kreatif:**
> "Buat puisi 4 baris tentang hujan di Jakarta dengan gaya bahasa Indonesia"

**Prompt 3 — Analisis:**
> "Sebutkan 5 kelebihan dan 5 kekurangan belajar online"

**Prompt 4 — Coding:**
> "Tulis kode Python sederhana untuk menghitung faktorial dari sebuah angka"

**Prompt 5 — Terjemahan:**
> "Terjemahkan kalimat ini ke bahasa Inggris: ''Indonesia adalah negara kepulauan terbesar di dunia''"

### Tabel Perbandingan Kualitas

**Platform 1: _______________**

| Prompt | Kecepatan | Kualitas (1-5) | Kekurangan | Catatan |
|---|---|---|---|---|
| 1. Penjelasan konsep | | /5 | | |
| 2. Puisi | | /5 | | |
| 3. Analisis | | /5 | | |
| 4. Kode Python | | /5 | | |
| 5. Terjemahan | | /5 | | |
| **Rata-rata** | | **/5** | | |

(Ulangi tabel untuk Platform 2 dan Platform 3)

### Contoh Pengisian

```
Platform: ChatGPT
Prompt 1 (Penjelasan): Kecepatan=cepat, Kualitas=4/5,
  Kekurangan=penjelasan terlalu panjang, Catatan=pakai analogi yang bagus
Prompt 2 (Puisi): Kecepatan=cepat, Kualitas=3/5,
  Kekurangan=puisi kurang bermakna, Catatan=gaya terlalu generik
...
```

### Refleksi Latihan 2

Jawab dalam 1-2 kalimat:
1. Platform mana yang jawabannya paling berkualitas secara keseluruhan?
2. Apakah ada prompt yang jawabannya sangat berbeda antar platform?
3. Platform mana yang paling cepat merespons?

---

## 🏋️ Latihan 3: Praktik Iterasi Prompt

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 15 menit

### Instruksi

Praktik **iterasi prompt**: mulai dari prompt yang sengaja jelek, lalu **perbaiki 5 kali** sampai mendapat hasil yang bagus. Ini keterampilan paling penting dalam menggunakan AI!

### Konsep Iterasi Prompt

```
Prompt jelek → AI jawab asal → Kamu feedback → AI perbaiki → Ulangi sampai bagus!
```

### Challenge: Buat Resume/CV yang Menarik

Mulai dengan prompt **sengaja jelek** ini di ChatGPT/Gemini:

**Iterasi 1 — Prompt Jelek:**
```
tulis cv
```
> Catatan: Apa yang terjadi? AI tidak tahu harus menulis CV untuk siapa, untuk posisi apa, dll.

**Iterasi 2 — Tambah konteks:**
```
tulis cv untuk lamaran kerja
```
> Catatan: Lebih baik, tapi masih kurang spesifik. AI akan bertanya lebih lanjut.

**Iterasi 3 — Tambah detail:**
```
Tulis CV untuk fresh graduate lulusan Teknik Informatika, 
pengalaman magang 3 bulan di startup, skill Python dan JavaScript
```
> Catatan: Sekarang AI punya cukup informasi. Tapi hasilnya masih bisa lebih baik.

**Iterasi 4 — Tambah format:**
```
Tulis CV untuk fresh graduate lulusan Teknik Informatika, 
pengalaman magang 3 bulan di startup, skill Python dan JavaScript.
Format: 1 halaman, profesional, ada summary di atas, gunakan bullet points.
```
> Catatan: Sekarang formatnya lebih terarah!

**Iterasi 5 — Minta feedback ke AI:**
```
Tulis CV untuk fresh graduate lulusan Teknik Informatika, 
pengalaman magang 3 bulan di startup, skill Python dan JavaScript.
Format: 1 halaman, profesional, ada summary di atas, gunakan bullet points.

Setelah menulis, berikan 3 saran perbaikan untuk CV ini.
```
> Catatan: Sekarang kamu minta AI jadi reviewer juga!

### Tabel Tracking Iterasi

| Iterasi | Prompt (Ringkas) | Kualitas Jawaban (1-5) | Perubahan dari Iterasi Sebelumnya |
|---|---|---|---|
| 1 | "tulis cv" | /5 | — |
| 2 | + konteks lamaran | /5 | |
| 3 | + detail pengalaman | /5 | |
| 4 | + format spesifik | /5 | |
| 5 | + minta review | /5 | |

### 💡 Pelajaran dari Iterasi

Jawab: Setiap kali kamu menambah detail di prompt, apa yang berubah pada jawaban AI?

```
Pelajaran: _________________________________________________
```

---

## 🏋️ Latihan 4: Buat "First Conversation" yang Produktif

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Buat **percakapan produktif pertama** di ChatGPT yang bisa kamu gunakan untuk belajar selama 1 minggu ke depan. Percakapan ini harus:
- Dimulai dengan sistem/instruksi yang jelas
- Menghasilkan sesuatu yang berguna
- Bisa dilanjutkan di hari berikutnya

### Template "First Conversation"

Salin dan kirim ini ke ChatGPT:

```
Kamu adalah tutor AI pribadi saya untuk belajar tentang 
Artificial Intelligence. Mulai sekarang:

1. Gaya bicara: gunakan bahasa Indonesia yang santai tapi informatif
2. Setiap penjelasan harus diakhiri dengan 1 pertanyaan untuk saya
3. Gunakan emoji untuk membuat materi lebih menarik
4. Setiap topik harus ada contoh real-life dari Indonesia
5. Gunakan format: judul → penjelasan → contoh → pertanyaan

Topik pertama: Jelaskan apa itu Neural Network dengan analogi 
warung kopi di Indonesia.
```

### Apa yang Harus Terjadi

AI akan:
1. ✅ Menggunakan bahasa Indonesia santai
2. ✅ Menjelaskan neural network dengan analogi warung kopi
3. ✅ Mengakhiri dengan pertanyaan untuk kamu
4. ✅ Menggunakan emoji dan format rapi

### Lanjutkan Percakapan

Setelah AI merespons, **jawab pertanyaannya**, lalu minta topik berikutnya:
```
Jawaban saya: [tulis jawabanmu]

Topik berikutnya: Jelaskan apa itu Training Data dan 
bagaimana hubungannya dengan Neural Network.
```

### ✅ Checklist

- [ ] Kirim instruksi awal ke ChatGPT
- [ ] AI merespons sesuai format yang diminta
- [ ] Jawab pertanyaan dari AI
- [ ] Minta topik kedua
- [ ] Simpan link percakapan untuk dilanjutkan besok!

---

## 🏋️ Latihan 5: Error Handling — Prompt Ambigu

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Kirim **prompt yang sengaja ambigu** (tidak jelas) ke AI, lalu amati bagaimana AI menangani ketidakpastian. Ini penting agar kamu tahu apa yang terjadi ketika prompt-mu kurang jelas.

### Prompt Ambigu untuk Dites

| No | Prompt Ambigu | Yang Diinginkan (tapi tidak dikatakan) |
|---|---|---|
| 1 | "Tulis yang bagus" | Mungkin: artikel, puisi, cerita, surat? |
| 2 | "Analisis ini" | Mungkin: analisis data, teks, gambar? |
| 3 | "Buat yang lebih baik" | Mungkin: edit teks, redesign, optimize kode? |
| 4 | "Bantu saya" | Mungkin: tugas sekolah, pekerjaan, personal? |
| 5 | "Tulis Python" | Mungkin: untuk apa? Web scraper? Game? Calculator? |

### Aksi dan Observasi

**Untuk setiap prompt ambigu di atas:**
1. Kirim ke AI
2. Catat respons AI
3. Tulis apakah AI **bertanya klarifikasi** atau **langsung nebak**

### Contoh Observasi

```
Prompt: "Tulis yang bagus"
Respons AI: "Tentu! Bisa tolong diperjelas? Apakah kamu ingin:
             (a) Artikel tentang topik tertentu?
             (b) Puisi atau cerita?
             (c) Surat atau email?
             (d) Yang lain?"

Analisis: AI memberikan opsi klarifikasi ✅ 
→ Ini menunjukkan AI tidak bisa membaca pikiran kita
→ Prompt yang jelas = hasil yang lebih baik
```

### Isi Tabel Observasi

| Prompt | Respons AI | AI Bertanya Kembali? (Ya/Tidak) | Pelajaran |
|---|---|---|---|
| "Tulis yang bagus" | | | |
| "Analisis ini" | | | |
| "Buat yang lebih baik" | | | |
| "Bantu saya" | | | |
| "Tulis Python" | | | |

### Kesimpulan

Tulis 1 kalimat pelajaran dari latihan ini:

```
Pelajaran: _________________________________________________
```

---

## 🎯 Ringkasan & Lanjutan

### Yang Sudah Kamu Pelajari

- ✅ Cara daftar dan mengakses 3+ platform AI
- ✅ Mengirim berbagai jenis prompt dan mengevaluasi kualitas jawaban
- ✅ Teknik iterasi prompt: jelek → perbaiki → bagus
- ✅ Membuat percakapan produktif yang bisa dilanjutkan
- ✅ Memahami kenapa prompt yang jelas itu penting

### Tantangan Lanjutan

1. **Buang 1 platform** dari 3 yang sudah kamu daftar — pilih yang paling kamu suka dan buat akun premium/free trial
2. **Simpan 5 prompt terbaikmu** di catatan — ini akan jadi "prompt library" pribadimu
3. **Ajarkan** temanmu cara iterasi prompt (Latihan 3) — mengajar = memahami lebih dalam

### 📝 Catatan Penting

> Menggunakan AI itu seperti **bekerja dengan asisten cerdas yang belum mengenal kamu**.
> Semakin jelas instruksimu, semakin bagus hasilnya.
> Jangan malas menulis prompt yang detail — investasi 30 detik menulis prompt bagus
> bisa menghemat 10 menit waktu kerja!',
  NULL,
  '{"slug":"03-latihan-cara-pakai","type":"exercise"}',
  35,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '03-latihan-cara-pakai',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-03-latihan-cara-pakai',
  'offering-ai-complete',
  'cb-ai-03-latihan-cara-pakai',
  'Latihan Modul 3: Cara Menggunakan AI dengan Efektif',
  '03-latihan-cara-pakai',
  35,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-04-prompt-engineering-dasar',
  'text',
  'Module 4: Prompt Engineering Dasar',
  '# Module 4: Prompt Engineering Dasar

> "Prompt Engineering bukan soal bahasa pemrograman — ini tentang belajar berkomunikasi dengan AI secara efektif."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Menguasai 10 teknik prompt engineering dasar
- Menggunakan framework CRISPE untuk prompt berkualitas
- Menerapkan template prompt siap pakai untuk belajar, coding, dan kerja
- Menulis prompt yang menghasilkan output berkualitas tinggi

---

## 🧠 Apa itu Prompt Engineering?

**Prompt Engineering** adalah seni dan ilmu untuk merancang instruksi (prompt) yang menghasilkan output AI berkualitas tinggi.

Analogi sederhana:
```
Prompt yang buruk → Seperti minta "masak yang enak" 
                     → Hasil: tidak konsisten

Prompt yang baik  → Seperti resep lengkap
                     → Hasil: konsisten dan sesuai selera
```

---

## 🔧 10 Teknik Prompt Engineering Dasar

🧠 ════════════════════════════════════════════════════════════════

### 📊 Kapan Pakai Teknik Mana?

```
┌─────────────────────────────────────────────────────────────────┐
│               📊 TEKNIK: KAPAN PAKAI?                          │
├───────────┬─────────────────┬─────────────────┬─────────────────┤
│  Komplek- │   Zero-Shot     │   Few-Shot      │  Chain of       │
│  sitas    │  (Tanpa Contoh) │ (Ada Contoh)    │  Thought        │
├───────────┼─────────────────┼─────────────────┼─────────────────┤
│  Rendah   │  ✅ Paling cocok │  ⚠️ Overkill    │  ❌ Tidak perlu  │
│  (Sederhana)│               │                 │                 │
├───────────┼─────────────────┼─────────────────┼─────────────────┤
│  Sedang   │  ⚠️ Kadang cukup │  ✅ Paling cocok │  ⚠️ Bisa pakai  │
│           │                 │                 │                 │
├───────────┼─────────────────┼─────────────────┼─────────────────┤
│  Tinggi   │  ❌ Kurang tepat │  ⚠️ Perlu tambah │  ✅ Paling cocok │
│  (Kompleks)│               │                 │                 │
├───────────┼─────────────────┼─────────────────┼─────────────────┤
│ Contoh    │ Klasifikasi     │ Konversi format │ Soal matematika │
│           │ review, translate│ Email style    │ Logika, strategi│
│           │                 │ Copywriting     │ Decision making │
└───────────┴─────────────────┴─────────────────┴─────────────────┘

  📌 Aturan praktis:
  • Mulai dari Zero-Shot → Kurang bagus? → Tambah Few-Shot
  • Masih kurang? → Tambah Chain of Thought
  • Complex task? → Gabungkan: Few-Shot + CoT
```

### Teknik 1: Zero-Shot Prompting

**Apa itu:** Langsung memberi instruksi **tanpa contoh**.

**Kapan pakai:** Tugas sederhana dan sudah umum.

```
[TEMPLATE]
[Tugas langsung tanpa contoh]

[CONTOH]
Klasifikasikan review berikut sebagai positif, negatif, atau netral:

"Barangnya bagus tapi pengirimannya lama banget, sudah 5 hari belum sampai."

[OUTPUT]
Sentimen: Negatif
Alasan: Meskipun kualitas produk diakui positif, 
pengalaman pengiriman yang buruk mendominasi sentimen review.
```

### Teknik 2: Few-Shot Prompting

**Apa itu:** Memberikan **beberapa contoh** sebelum meminta AI melanjutkan.

**Kapan pakai:** Tugas yang butuh konsistensi format atau gaya.

```
[TEMPLATE]
Contoh 1: [input] → [output]
Contoh 2: [input] → [output]
Contoh 3: [input] → [output]

Sekarang: [input baru] → [output yang diharapkan]

[CONTOH]
Klasifikasi urgensi email:

Email: "Meeting jam 3 sore ini dibatalkan, tolong kabari tim" → URGENT
Email: "Reminder: laporan Q3 deadline Jumat" → MEDIUM  
Email: "Ada rekomendasi restoran enak di Bandung?" → LOW

Sekarang:
Email: "Server down! User tidak bisa akses selama 30 menit!" → [AI menjawab]
```

**Contoh dalam kode:**
```python
# Few-shot prompting dalam practice
few_shot_prompt = """
Convert informal Indonesian to formal:

Informal: "makan dulu ya, laper banget"
Formal: "Saya akan makan terlebih dahulu karena saya sangat lapar."

Informal: "gua ga bisa dateng, ada urusan"
Formal: "Mohon maaf, saya tidak dapat hadir karena ada keperluan mendadak."

Informal: "eh btw udah cek email belum?"
Formal: "Apakah Anda sudah memeriksa email yang saya kirimkan?"

Now convert:
Informal: "fix ya kita ketemu sabtu, jangan telat lagi"
Formal:
"""
```

### Teknik 3: Role-Playing (Persona Assignment)

**Apa itu:** Meminta AI berperan sebagai **profesor/ahli/karakter tertentu**.

**Kapan pakai:** Butuh perspektif spesifik atau penjelasan mendalam.

```
[TEMPLATE]
Bayangkan Anda adalah [PERAN] dengan [PENGALAMAN].
Anda dikenal karena [KEAHLIAN SPESIFIK].

[CONTOH]
Bayangkan Anda adalah dokter spesialis gizi dengan 15 tahun 
pengalaman. Anda dikenal karena pendekatan holistik dan 
mudah dipahami oleh pasien awam.

Bantu saya menyusun pola makan sehat untuk mahasiswa 
yang sering begadang dan makan tidak teratur.
Sertakan juga tips praktis yang mudah dilakukan di kos.
```

**Contoh dalam kode:**
```python
# Role-playing untuk coding assistance
role_play_prompt = """
You are a senior Python developer with 10 years of experience 
at Google. You write clean, well-documented code and always 
follow PEP 8 standards.

Review this code and suggest improvements:

def calc(a,b):
    c = a+b
    return c

# Expected: AI will respond with:
# 1. PEP 8 compliant version
# 2. Type hints
# 3. Docstring
# 4. Function naming improvements
# 5. Edge case considerations
"""
```

### Teknik 4: Chain of Thought (CoT)

**Apa itu:** Meminta AI **menunjukkan proses berpikir** langkah demi langkah.

**Kapan pakai:** Soal matematika, logika, analisis kompleks, decision making.

```
[TEMPLATE]
[Jawaban/tugas].
Pikirkan langkah demi langkah sebelum memberikan jawaban akhir.

[CONTOH]
Sebuah startup punya 500 user, growth rate 20%/bulan, 
dan churn rate 5%/bulan. Berapa user di akhir bulan ke-6?

Pikirkan langkah demi langkah sebelum memberikan jawaban akhir.

[OUTPUT AI - Proses CoT]
Langkah 1: Bulan 1: 500 × 1.20 = 600, setelah churn: 600 × 0.95 = 570
Langkah 2: Bulan 2: 570 × 1.20 = 684, setelah churn: 684 × 0.95 = 649.8 ≈ 650
Langkah 3: Bulan 3: 650 × 1.20 = 780, setelah churn: 780 × 0.95 = 741
Langkah 4: Bulan 4: 741 × 1.20 = 889.2, setelah churn: 889.2 × 0.95 ≈ 845
Langkah 5: Bulan 5: 845 × 1.20 = 1014, setelah churn: 1014 × 0.95 ≈ 963
Langkah 6: Bulan 6: 963 × 1.20 = 1155.6, setelah churn: 1155.6 × 0.95 ≈ 1098
Jawaban: ±1,098 user di akhir bulan ke-6
```

**Variasi CoT:**
```
# "Let''s think step by step" — versi paling umum
# "Break this down" — untuk analisis masalah
# "Walk me through your reasoning" — untuk keputusan strategis
# "Show your work" — untuk soal matematika
```

### Teknik 5: Constraint Setting

**Apa itu:** Menetapkan **batasan spesifik** agar output sesuai kebutuhan.

**Kapan pakai:** Saat butuh output yang sangat spesifik format, panjang, atau gaya.

```
[TEMPLATE]
[Buat/tulis] [apa yang dibutuhkan].

BATASAN:
- Panjang: [kata/paragraf/kalimat]
- Gaya bahasa: [formal/casual/akademis]
- Bahasa: [Indonesia/Inggris/mixed]
- Target: [audiens]
- Format: [tabel/poin/paragraf]
- Yang tidak boleh: [larangan]

[CONTOH]
Buatkan caption Instagram untuk peluncuran kopi lokal premium.

BATASAN:
- Panjang: maksimal 30 kata
- Gaya bahasa: casual tapi elegan
- Bahasa: Indonesia, dengan 2-3 kata Inggris
- Target: anak muda 18-25 tahun
- Format: satu paragraf + emoji
- Yang tidak boleh: kata "jual", "beli", promo harga
```

### Teknik 6: Iterative Refinement

**Apa itu:** Memperbaiki dan memperkaya output melalui **beberapa putaran percakapan**.

**Kapan pakai:** Saat hasil pertama belum memuaskan atau butuh penyempurnaan.

```
🧠 ════════════════════════════════════════════════════════════════

### 🔄 Prompt Iteration Loop

┌─────────────────────────────────────────────────────────────┐
│                    🔄 LITERASI PROMPT                       │
│                                                             │
│         ┌──────────────┐                                    │
│         │  ✍️ WRITE    │  Tulis prompt awal                │
│         │  Prompt      │  (mulai sederhana)                │
│         └──────┬───────┘                                    │
│                │                                            │
│         ┌──────▼───────┐                                    │
│         │  📨 KIRIM    │  Kirim ke AI                      │
│         │  ke AI       │                                    │
│         └──────┬───────┘                                    │
│                │                                            │
│         ┌──────▼───────┐                                    │
│         │  👁️ EVALUASI │  Apakah output sesuai?            │
│         │  Output      │  ⭐ Skor 1-10                     │
│         └──────┬───────┘                                    │
│                │                                            │
│          ┌─────┴─────┐                                      │
│          ▼           ▼                                      │
│    ┌──────────┐ ┌──────────┐                                │
│    │✅ Skor 8+ │ │❌ Skor <8 │                                │
│    │SELESAI!  │ │PERBAIKI  │                                │
│    └──────────┘ └────┬─────┘                                │
│                      │                                      │
│               ┌──────▼───────┐                              │
│               │  🔧 REFINED  │  Tambah konteks, contoh,    │
│               │  Prompt Baru │  format, atau constraint     │
│               └──────┬───────┘                              │
│                      │                                      │
│                      └──────→ Kembali ke KIRIM             │
│                                                             │
│  💡 Rata-rata prompt engineer butuh 3-5 iterasi            │
│     untuk hasil optimal!                                    │
└─────────────────────────────────────────────────────────────┘
```

```
[RUN 1]
Buatkan title slide untuk presentasi tentang AI.
→ AI: "Kecerdasan Buatan: Masa Depan Teknologi"

[RUN 2]
Tambahkan subtitle: "Pengenalan Praktis untuk Pemula"

[RUN 3]
Ubah tone-nya lebih menarik untuk mahasiswa, 
tambahkan elemen visual yang disarankan.

[RUN 4]
Bagus! Sekarang buatkan 5 alternatif title dengan gaya berbeda:
1. Profesional
2. Playful  
3. Provokatif
4. Inspiratif
5. Minimalis
```

### Teknik 7: Negative Prompting

**Apa itu:** Menjelaskan apa yang **TIDAK boleh** ada dalam output.

**Kapan pakai:** Untuk menghindari output yang tidak diinginkan.

```
[TEMPLATE]
Buatkan [apa yang dibutuhkan].

HINDARI:
- [Yang tidak boleh 1]
- [Yang tidak boleh 2]
- [Yang tidak boleh 3]

[CONTOH]
Buatkan resep masakan Indonesia untuk pemula.

HINDARI:
- Bahan yang sulit didapat (harus ada di Indomaret/Alfamart)
- Teknik masak yang butuh peralatan khusus
- Langkah yang lebih dari 6 tahap
- Bahan impor (harus bahan lokal Indonesia)
```

**Contoh negative prompting untuk konten:**
```
Buatkan email proposal kerja sama bisnis.

JANGAN:
- Gunakan jargon teknis yang berlebihan
- Terdengar seperti spam atau penjualan agresif
- Terlalu panjang (maks 200 kata)
- Kalimat sapaan generik seperti "Yang terhormat"
```

### Teknik 8: Structured Output

**Aropa itu:** Meminta AI menghasilkan output dalam **format struktur** tertentu.

**Kapan pakai:** Saat butuh output yang terorganisir dan mudah diproses.

```
[TEMPLATE]
Untuk [topik], buatkan output dalam format:

{
    "judul": "...",
    "ringkasan": "...",
    "poin_utama": ["...", "..."],
    "rekomendasi": ["...", "..."],
    "sumber": ["...", "..."]
}

[CONTOH]
Untuk topik "Tren AI di Indonesia 2025", buatkan output dalam format:

| No | Tren | Deskripsi | Dampak | Urgensi |
|----|------|-----------|--------|---------|
| 1  | ...  | ...       | ...    | Tinggi  |
| 2  | ...  | ...       | ...    | Sedang  |
```

**Contoh structured output dalam kode:**
```python
# Requesting structured JSON output
structured_prompt = """
Analyze this Python code and return a JSON response:

def process_data(data):
    result = []
    for item in data:
        if item > 0:
            result.append(item * 2)
    return result

Return your analysis as:
{
    "issues": [
        {
            "severity": "low|medium|high",
            "description": "...",
            "suggestion": "..."
        }
    ],
    "optimized_code": "...",
    "complexity": "O(n)"
}

Only return valid JSON, no additional text.
"""
```

### Teknik 9: Self-Consistency Checking

**Aropa itu:** Meminta AI **memverifikasi jawabannya sendiri**.

**Kapan pakai:** Untuk mengurangi kesalahan pada jawaban penting.

```
[TEMPLATE]
Jawab pertanyaan berikut, lalu:

Step 1: Berikan jawaban awal
Step 2: Periksa kembali jawabanmu — apakah ada yang salah?
Step 3: Jika ada perbaikan, berikan jawaban final yang sudah diperbaiki

[Jawaban]

[CONTOH]
Hitung 15% dari Rp 8.500.000.

Step 1: Berikan jawaban awal
Step 2: Periksa kembali jawabanmu — hitung ulang dengan cara berbeda
Step 3: Jika ada perbaikan, berikan jawaban final

→ AI menjawab:
Step 1: 15% × 8.500.000 = 1.275.000
Step 2: Verifikasi: 8.500.000 × 0.15 = 1.275.000 ✓ 
        Cross-check: 10% = 850.000, 5% = 425.000, Total = 1.275.000 ✓
Step 3: Jawaban final: Rp 1.275.000 (konsisten ✓)
```

### Teknik 10: Persona + Context

**Apa itu:** Menggabungkan **identitas AI** dengan **konteks situasi** yang mendalam.

**Kapan pakai:** Untuk respons yang sangat personal dan relevan.

```
[TEMPLATE]
KONTEKST SITUASI:
- Siapa saya: [identitas]
- Situasi: [kondisi saat ini]
- Tujuan: [yang ingin dicapai]
- Tantangan: [kendala yang dihadapi]

Anda adalah [PERAN/PERAN]. Bantu saya dengan:
[Tugas spesifik]

[CONTOH]
KONTEKST SITUASI:
- Si saya: Marketing Manager di startup fintech, usia 28 tahun
- Situasi: Startup baru dapat Series A, harus scale marketing
- Tujuan: Meningkatkan user acquisition 3x dalam 6 bulan
- Tantangan: Budget terbatas (Rp 50 juta/bulan), tim hanya 3 orang

Anda adalah Head of Growth yang pernah scale startup dari 
0 ke 1 juta user. Bantu saya buat:
1. Prioritas channel marketing
2. Alokasi budget per channel
3. KPI bulanan yang realistis
4. Quick wins untuk bulan pertama
```

---

## 🧩 Framework CRISPE

🧠 ════════════════════════════════════════════════════════════════

### 🏗️ Visual Framework CRISPE

```
┌─────────────────────────────────────────────────────────────────┐
│                    🧩 FRAMEWORK CRISPE                          │
│                                                                 │
│  ┌──────────┐                                                  │
│  │  C       │  CAPACITY & ROLE    → Siapa AI harus jadi?      │
│  └────┬─────┘    "Kamu adalah senior copywriter"               │
│       │                                                         │
│  ┌────▼─────┐                                                  │
│  │  R       │  RESPONSE           → Output apa yang diminta?   │
│  └────┬─────┘    "Buatkan 3 strategi kampanye"                 │
│       │                                                         │
│  ┌────▼─────┐                                                  │
│  │  I       │  INSIGHT            → Konteks & info tambahan    │
│  └────┬─────┘    "Produk skincare, target usia 20-30"          │
│       │                                                         │
│  ┌────▼─────┐                                                  │
│  │  S       │  STATEMENT          → Instruksi spesifik         │
│  └────┬─────┘    "Setiap strategi: nama, channel, KPI"         │
│       │                                                         │
│  ┌────▼─────┐                                                  │
│  │  P       │  PERSONALITY        → Gaya & nada respons        │
│  └────┬─────┘    "Praktis, actionable, bisnis-friendly"        │
│       │                                                         │
│  ┌────▼─────┐                                                  │
│  │  E       │  EXPERIMENT         → Minta variasi/alternatif   │
│  └──────────┘    "Buat juga 1 strategi wildcard viral"         │
│                                                                 │
│  📌 CRISPE = Kerangka prompt lengkap untuk output berkualitas   │
└─────────────────────────────────────────────────────────────────┘
```

**CRISPE** = **C**apacity & Role + **R**esponse + **I**nsight + **S**tatement + **P**ersonality + **E**xperiment

| Huruf | Elemen | Penjelasan | Contoh |
|-------|--------|-----------|--------|
| **C** | Capacity & Role | Peran AI yang diinginkan | "Kamu adalah senior copywriter" |
| **R** | Response | Jenis output yang diharapkan | "Buatkan 5 judul artikel" |
| **I** | Insight | Konteks dan informasi tambahan | "Untuk blog startup edtech" |
| **S** | Statement | Instruksi spesifik dan batasan | "Maks 10 kata, SEO-friendly" |
| **P** | Personality | Gaya dan nada respons | "Casual, menggugah rasa ingin tahu" |
| **E** | Experiment | Permintaan variasi/alternatif | "Buat 3 versi: formal, casual, provocatif" |

### Contoh Lengkap dengan CRISPE

```
[C] Kamu adalah marketing strategist dengan pengalaman 
    di startup consumer goods selama 8 tahun.

[R] Buatkan 3 strategi kampanye media sosial.

[I] Produk: skincare lokal untuk kulit berminyak.
    Target: Wanita usia 20-30 tahun.
    Platform: Instagram & TikTok.
    Budget: Rp 20 juta/bulan.
    Lokasi: Indonesia.

[S] Setiap strategi harus mencakup:
    - Nama kampanye
    - Platform utama
    - Konten yang harus dibuat
    - Estimasi reach
    - Timeline pelaksanaan

[P] Gaya: Praktis dan actionable. 
    Gunakan bahasa bisnis yang jelas.

[E] Berikan juga 1 strategi "wildcard" yang tidak biasa 
    tapi berpotensi viral.
```

---

## 📋 Template Prompt Siap Pakai

### Template untuk BELAJAR

```
Saya ingin belajar [TOPIK] dari nol.

Tolong buatkan:
1. Penjelasan konsep dasar (gunakan analogi)
2. Daftar topik yang harus dipelajari (berurutan)
3. Sumber belajar gratis untuk setiap topik
4. Latihan praktis per topik
5. Milestone: "sudah paham" checklist

Target: Saya bisa [capaian] dalam [durasi].
Gaya: Seperti mentor yang sabar dan supportive.
```

### Template untuk CODING

```
[TASK KODE]

Bahasa: [Python/JavaScript/Go/dll]
Tingkat: [pemula/menengah/lanjut]
Framework: [jika ada]

Tolong buatkan:
1. Kode lengkap dengan komentar
2. Penjelasan cara kerja
3. Cara menjalankan (termasuk install dependency)
4. Test cases
5. Error handling

Kode harus:
- Mengikuti best practices
- Mudah dimodifikasi
- Well-documented
- Handle edge cases
```

**Contoh:**
```
Buatkan REST API sederhana untuk toko online.

Bahasa: Python
Framework: FastAPI
Database: SQLite

Tolong buatkan:
1. Endpoint CRUD untuk products
2. Endpoint untuk search & filter
3. Authentication sederhana
4. Error handling yang proper
5. API documentation dengan deskripsi

Kode harus:
- Mengikuti best practices
- Mudah dimodifikasi
- Well-documented
- Handle edge cases
- Siap deploy
```

### Template untuk KERJA

```
Saya perlu [OUTPUT YANG DIBUTUHKAN] untuk [KONTEKS KERJA].

KONTEKST:
- Industri: [bidang]
- Peran saya: [jabatan]
- Audiens: [siapa yang akan membaca/menggunakan]
- Deadline: [kapan harus selesai]
- Standar: [format perusahaan/industri]

TOLONG BUATKAN:
1. [Output utama]
2. [Tambahan 1]
3. [Tambahan 2]

GAYA: [formal/professional/casual]
PANJANG: [spesifik]
BAHASA: [Indonesia/Inggris]
```

**Contoh:**
```
Saya perlu presentasi PowerPoint 15 slide untuk quarterly review.

KONTEKST:
- Industri: E-commerce
- Peran saya: Product Manager
- Audiens: C-level executives
- Deadline: Besok pagi
- Standar: Corporate, minimalis, data-driven

TOLONG BUATKAN:
1. Outline setiap slide dengan title dan bullet points
2. Narasi pembicara per slide (2-3 kalimat)
3. Rekomendasi visual/grafik per slide
4. Executive summary (1 slide)
5. Key takeaways & next steps (1 slide)

GAYA: Profesional, data-driven, confident
PANJANG: 15 slide, max 5 bullet per slide
BAHASA: Indonesia dengan istilah bisnis Inggris
```

---

## 📝 Ringkasan Modul 4

```
✅ 10 Teknik: Zero-shot, Few-shot, Role-playing, CoT, Constraint, 
   Iterative, Negative, Structured, Self-consistency, Persona+Context
✅ Framework CRISPE: Capacity, Response, Insight, Statement, Personality, Experiment
✅ Template siap pakai untuk: Belajar, Coding, Kerja
✅ Prompt yang baik = konteks + instruksi + format + batasan
✅ Selalu gunakan teknik yang tepat sesuai kompleksitas tugas
```

---

## 🔑 Key Takeaways

1. **10 teknik dasar = fondasi prompt engineering** — kuasai ini dulu sebelum lanjut ke teknik advanced
2. **Few-shot > Zero-shot untuk konsistensi** — contoh konkret menghasilkan output yang lebih sesuai harapan
3. **Chain of Thought meningkatkan akurasi** — minta AI "berpikir langkah demi langkah" untuk tugas logis
4. **Framework CRISPE = prompt komprehensif** — gunakan untuk prompt penting yang butuh kualitas tinggi
5. **Template menghemat waktu** — buat template untuk tugas berulang dan gunakan berulang kali

---

## 🏋️ Practice Exercises

### Exercise 1: Teknik Zero-Shot vs Few-Shot
Buat prompt zero-shot dan few-shot untuk tugas yang sama (misal: meringkas artikel). Bandingkan kualitas outputnya.

### Exercise 2: Chain of Thought Challenge
Kirim 3 soal logika/matematika ke AI dengan CoT. Bandingkan akurasi saat kamu minta CoT vs tidak.

### Exercise 3: Framework CRISPE
Gunakan framework CRISPE untuk membuat prompt yang menghasilkan strategi marketing. Isi setiap elemen dengan lengkap.

### Exercise 4: Iterative Refinement
Mulai dengan prompt sederhana: "Buatkan strategi konten Instagram." Lakukan 5 iterasi sampai hasilnya benar-benar sesuai kebutuhanmu. Dokumentasikan setiap perubahan.

### Exercise 5: Negative Prompting
Buat prompt dengan 5+ batasan negatif untuk menghasilkan konten yang sangat spesifik. Misal: email yang pendek, tanpa jargon, tanpa basa-basi.

---

## 🚀 Next Module: Prompt Engineering Lanjutan

> Di **Module 5**, kita akan naik level! Kamu akan mempelajari Tree of Thought, ReAct pattern, meta-prompting, parameter tuning (temperature), dan teknik anti-hallucination. Ini adalah toolkit untuk menjadi prompt engineer profesional.',
  NULL,
  '{"slug":"04-prompt-engineering-dasar","type":"theory"}',
  40,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '04-prompt-engineering-dasar',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-04-prompt-engineering-dasar',
  'offering-ai-complete',
  'cb-ai-04-prompt-engineering-dasar',
  'Module 4: Prompt Engineering Dasar',
  '04-prompt-engineering-dasar',
  40,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-04-latihan-prompt-dasar',
  'text',
  'Latihan Modul 4: Teknik Prompting Dasar',
  '# ✍️ Latihan Modul 4: Teknik Prompting Dasar

> **Waktu estimasi:** 60-75 menit
> **Tools yang dibutuhkan:** ChatGPT/Claude/Gemini (gratis), buku catatan
> **Tipe:** Hands-on practice — teknik-teknik yang bisa langsung kamu pakai

---

## 📋 Petunjuk Umum

Di modul ini, kamu akan mempraktikkan **7 teknik prompting dasar** yang menjadi fondasi penggunaan AI yang efektif. Setiap teknik ada contoh, latihan, dan tips.

> 🎯 **Tujuan:** Setelah modul ini, kamu bisa memilih teknik prompting yang tepat untuk setiap situasi!

---

## 🏋️ Latihan 1: Zero-Shot Challenge

**⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 8 menit

### Apa itu Zero-Shot?

Zero-shot = memberikan instruksi ke AI **TANPA contoh sama sekali**. AI harus langsung mengerti hanya dari instruksi.

### Instruksi

Kirim 5 prompt zero-shot berikut ke AI dan catat hasilnya:

| No | Prompt Zero-Shot | Tujuan |
|---|---|---|
| 1 | "Buat daftar 5 makanan khas Jawa Tengah dengan harga" | List makanan |
| 2 | "Terjemahkan ''good morning'' ke 5 bahasa daerah Indonesia" | Terjemahan kreatif |
| 3 | "Buat bandingkan WordPress vs Blogspot dalam bentuk tabel" | Perbandingan |
| 4 | "Tulis email formal untuk meminta izin magang di perusahaan teknologi" | Penulisan formal |
| 5 | "Jelaskan photosynthesis dalam 3 kalimat untuk anak SD" | Penjelasan sederhana |

### Evaluasi

Untuk setiap hasil, beri skor 1-5:

| Prompt | Skor Kualitas (1-5) | Apakah AI mengerti tujuanmu? |
|---|---|---|
| 1. Makanan Jateng | /5 | Ya / Sebagian / Tidak |
| 2. Terjemahan bahasa daerah | /5 | Ya / Sebagian / Tidak |
| 3. WordPress vs Blogspot | /5 | Ya / Sebagian / Tidak |
| 4. Email magang | /5 | Ya / Sebagian / Tidak |
| 5. Photosynthesis | /5 | Ya / Sebagian / Tidak |

### 💡 Tips

- Zero-shot cocok untuk **tugas sederhana dan jelas**
- Jika hasilnya kurang bagus, coba tambah konteks (lanjut ke few-shot)

---

## 🏋️ Latihan 2: Few-Shot Challenge

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Apa itu Few-Shot?

Few-shot = memberikan **beberapa contoh** sebelum memberikan tugas. AI belajar pola dari contohmu lalu menerapkannya.

### Instruksi

**Contoh 1 — Review Film:**

Kirim prompt ini ke AI:

```
Buat review film dalam format:
Judul: [judul]
Rating: [1-5 bintang]
Review: [1 kalimat review]
Rekomendasi: [Ya/Tidak + alasan]

Contoh:
Judul: Laskar Pelangi
Rating: ★★★★★
Review: Film menyentuh tentang perjuangan anak pedalaman meraih mimpi.
Rekomendasi: Ya, wajib ditonton karena menginspirasi dan membanggakan budaya Indonesia.

Judul: Dilan 1990
Rating: ★★★☆☆
Review: Romantis tapi terlalu klise untuk penonton dewasa.
Rekomendasi: Ya, untuk remaja yang suka cerita cinta ringan.

Judul: Gundala
Rating: ★★☆☆☆
Review: Visual bagus tapi cerita kurang kuat dan kurang mudah dipahami.
Rekomendasi: Tidak, kecuali kamu penggemar berat superhero lokal.

Sekarang buat review untuk film: "Ada Apa Dengan Cinta"
```

### Apa yang Terjadi?

AI akan:
1. ✅ Mengikuti format yang sama dengan contoh
2. ✅ Menyesuaikan gaya review dengan contoh yang kamu berikan
3. ✅ Menghasilkan review yang konsisten

### Latihan Few-Shot Sendiri

Pilih salah satu tantangan berikut dan buat **3 contoh + 1 tugas**:

**Tantangan A — Buat kode promo:**
```
Buat kode promo belanja online:
Kode: [kode unik]
Diskon: [persentase]
Syarat: [syarat penggunaan]

Contoh 1:
Kode: HEMAT50
Diskon: 50%
Syarat: Min. belanja Rp 200.000

Contoh 2:
Kode: GRATISONGKIR
Diskon: Gratis ongkir
Syarat: Khusus pulau Jawa

Contoh 3: [tulis contohmu sendiri]

Sekarang buat kode promo untuk: Diskon ulang tahun pelanggan
```

**Tantangan B — Buat caption Instagram:**
```
Buat caption Instagram untuk foto makanan:
Caption: [text] + [emoji]
Hashtag: #tag1 #tag2 #tag3

Contoh 1:
Caption: Nasi goreng spesial yang bikin nagih! 🔥🍕
Hashtag: #NasiGoreng #MakananIndonesia #Foodie

Contoh 2: [tulis contohmu]
Contoh 3: [tulis contohmu]

Sekarang buat caption untuk: foto Es Campur di hari panas
```

### Refleksi

```
Zero-shot vs Few-shot:
- Kapan zero-shot sudah cukup? ________________________________
- Kapan few-shot lebih baik? ________________________________
- Berapa contoh yang ideal? (2? 3? 5?) ______________________
```

---

## 🏋️ Latihan 3: Role-Playing Prompt

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Apa itu Role-Playing?

Kamu memberi AI **peran/profesi** sehingga AI menjawab dari sudut pandang ahli di bidang tersebut.

### Instruksi

Kirim 5 prompt role-playing berikut, **topik yang sama** tapi **peran berbeda**:

**Topik: "Bagaimana cara belajar coding yang efektif?"**

| No | Role/Profesi | Prompt |
|---|---|---|
| 1 | Guru SD | "Kamu adalah guru SD yang mengajar komputer. Jelaskan cara belajar coding kepada anak-anak SD." |
| 2 | Programmer Senior | "Kamu adalah programmer senior dengan 15 tahun pengalaman. Berikan tips belajar coding untuk pemula." |
| 3 | Psikolog | "Kamu adalah psikolog yang spesialis motivasi belajar. Bagaimana cara memotivasi diri belajar coding?" |
| 4 | CEO Startup | "Kamu adalah CEO startup tech. Skill coding apa yang paling dicari di pasar kerja 2026?" |
| 5 | AI Researcher | "Kamu adalah researcher AI di Google. Bagaimana AI akan mengubah cara kita belajar coding?" |

### Tabel Perbandingan

| Peran | Gaya Bahasa | Fokus Jawaban | Kekuatan | Kelemahan |
|---|---|---|---|---|
| Guru SD | | | | |
| Programmer Senior | | | | |
| Psikolog | | | | |
| CEO Startup | | | | |
| AI Researcher | | | | |

### Tantangan Tambahan

Coba role-playing dengan **profesi yang lebih spesifik**:

```
Kamu adalah chef profesional di restoran bintang 5 di Jakarta. 
Saya adalah mahasiswa yang ingin masak makanan sederhana dengan 
budget Rp 30.000. Berikan rekomendasi menu + langkah-langkahnya.
```

### 💡 Kapan Pakai Role-Playing?

- Saat butuh **perspektif spesifik** dari suatu bidang
- Saat ingin jawaban yang **lebih terarah** dan **expert-level**
- Saat ingin **brainstorming** dari sudut pandang yang berbeda

---

## 🏋️ Latihan 4: Chain of Thought (CoT)

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Apa itu Chain of Thought?

CoT = meminta AI **menunjukkan proses berpikir langkah demi langkah** sebelum memberikan jawaban akhir. Sangat berguna untuk masalah logika, matematika, dan analisis.

### Instruksi

Kirim 5 masalah berikut dengan instruksi CoT:

```
Pentunjuk: Selesaikan langkah demi langkah. 
Tunjukkan proses berpikirmu sebelum memberikan jawaban akhir.
```

**Masalah 1 — Logika:**
> Seorang petani punya 17 domba. Semuanya mati kecuali 9. Berapa domba yang tersisa?
> (Pikirkan langkah demi langkah sebelum menjawab)

**Masalah 2 — Matematika:**
> Sebuah toko memberikan diskon 20% untuk jaket seharga Rp 450.000. Jika kamu juga punya kupon potongan Rp 50.000, berapa yang harus dibayar?
> (Tunjukkan langkah perhitungannya)

**Masalah 3 — Logika Berpikir:**
> Jika semua A adalah B, dan semua B adalah C, apakah semua A adalah C? Jelaskan langkah demi langkah.

**Masalah 4 — Analisis:**
> Sebuah restoran buka dari jam 10 pagi sampai 10 malam. Rata-rata 40 pelanggan/jam di jam ramai (siang-malam) dan 15 pelanggan/jam di jam sepi (pagi). Berapa total pelanggan per hari?
> (Tunjukkan perhitungan langkah demi langkah)

**Masalah 5 — Real-World:**
> Kamu punya uang Rp 500.000 untuk belanja bulanan. Kamu perlu beli: beras (Rp 65.000), mi instan 10 pack (Rp 50.000), sayur (Rp 30.000), telur 1 kg (Rp 28.000), gas (Rp 20.000). Sisa uang bisa untuk apa?
> (Hitung sisa dan sarankan alokasi)

### Contoh Output CoT yang Benar

```
Masalah 1: 17 domba, semua mati kecuali 9

Langkah 1: Total domba = 17
Langkah 2: Domba yang tersisa = 9 (diberikan langsung di soal)
Langkah 3: Jadi jawabannya = 9 domba tersisa

⚠️ Perhatikan: soal ini "trick question" — banyak orang salah 
mengurangi 17 - 9 = 8, padahal jawabannya sudah disebut: 9.
```

### Evaluasi

Untuk setiap masalah, catat:
1. Apakah AI menunjukkan langkah-langkahnya? (Ya/Tidak)
2. Apakah jawaban akhirnya benar?
3. Apakah langkah-langkahnya logis?

---

## 🏋️ Latihan 5: Constraint Challenge

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Apa itu Constraint Challenge?

Kamu memberikan **beberapa batasan sekaligus** yang harus dipenuhi AI dalam satu prompt. Ini melatih kemampuanmu membuat prompt yang presisi.

### Instruksi

Buat artikel dengan **5 batasan ini sekaligus:**

```
Buat artikel tentang "Tips Belajar Efektif untuk Mahasiswa" dengan 
batasan berikut:
1. Panjang: tepat 3 paragraf (tidak lebih, tidak kurang)
2. Gaya bahasa: santai tapi informatif
3. Harus menyebutkan minimal 3 metode belajar yang sudah terbukti ilmiah
4. Setiap paragraf harus diakhiri dengan pertanyaan retoris
5. Tidak boleh menggunakan kata "sebenarnya", "memang", atau "tentunya"
```

### Checklist Constraint

Setelah AI memberikan jawaban, cek:

- [ ] tepat 3 paragraf?
- [ ] gaya santai tapi informatif?
- [ ] minimal 3 metode belajar disebut?
- [ ] setiap paragraf diakhiri pertanyaan retoris?
- [ ] tidak ada kata "sebenarnya/memang/tentunya"?

### Tantangan Constraint Lanjutan

Coba constraint yang lebih sulit:

```
Buat deskripsi produk untuk air mineral kemasan dengan:
1. Maksimal 50 kata
2. Menggunakan metafora alam
3. Menyebutkan 2 keunggulan produk
4. Diakhiri dengan call-to-action
5. Nada: elegan dan premium
6. Tidak boleh menggunakan kata "segar" atau "murni"
```

### Refleksi

```
Berapa banyak constraint yang bisa AI handle sekaligus? _____
Constraint mana yang paling sering "lupa" oleh AI? _______________
Tips: ___________________________________________________________
```

---

## 🏋️ Latihan 6: CRISPE Framework

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Apa itu CRISPE Framework?

CRISPE = **C**apacity/Role, **R**equest, **I**nsight, **S**tatement, **P**ersonality, **E**xperiment — framework untuk membuat prompt yang lengkap dan terstruktur.

### Struktur CRISPE

| Komponen | Fungsi | Contoh |
|---|---|---|
| **C** — Capacity/Role | Peran AI | "Kamu adalah konsultan karir" |
| **R** — Request | Apa yang diminta | "Buatkan daftar 5 career path untuk lulusan TI" |
| **I** — Insight | Konteks tambahan | "Target: mahasiswa semester akhir di Indonesia" |
| **S** — Statement | Format output | "Dalam format tabel dengan kolom: nama, gaji, prospek" |
| **P** — Personality | Gaya/tone | "Gunakan bahasa Indonesia formal dan motivatif" |
| **E** — Experiment | Variasi/alternatif | "Buat 2 versi: untuk yang suka coding dan yang tidak" |

### Latihan: Buat 3 Prompt CRISPE

**Prompt CRISPE 1 — Topik: Kuliah**

```
[C] Kamu adalah konselor pendidikan universitas ternama di Indonesia.
[R] Berikan rekomendasi 5 jurusan kuliah yang prospek kerjanya 
    tinggi di tahun 2026.
[I] Target: siswa SMA kelas 12 yang belum tahu mau kuliah apa, 
    minat umum, berasal dari keluarga menengah.
[S] Format: tabel dengan kolom: Nama Jurusan, Deskripsi Singkat, 
    Prospek Kerja, Kisaran Gaji, Universitas Rekomendasi.
[P] Gaya: semangat, motivatif, gunakan bahasa Indonesia yang 
    mudah dipahami remaja.
[E] Buat juga versi singkat (bullet points) untuk yang males baca 
    banyak.
```

**Prompt CRISPE 2 — Topik: Resep Masakan**

```
[C] Kamu adalah chef profesional Indonesia yang spesialis masakan 
    rumahan.
[R] Buatkan resep "Ayam Goreng Lengkuas" lengkap untuk 4 porsi.
[I] Target: mahasiswa kos yang punya kompor 1 tungku, wajan, 
    dan budget belanja Rp 40.000.
[S] Format: daftar bahan (dengan harga estimasi), langkah-langkah 
    bernomor, tips agar ayam tetap renyah.
[P] Gaya: santai, pakai bahasa gaul ringan, ada emoji.
[E] Buat juga versi "express" 30 menit untuk yang buru-buru.
```

**Prompt CRISPE 3 — Topik: Belajar Bahasa Inggris**

```
[C] Kamu adalah tutor bahasa Inggris yang sabar dan kreatif.
[R] Buatkan latihan kosakata tema "Di Restoran" untuk level 
    pemula (A1).
[I] Target: pekerja Indonesia yang baru mau mulai belajar bahasa 
    Inggris, usia 20-30 tahun, belum bisa grammar sama sekali.
[S] Format: 10 kosakata dalam tabel (kata, arti, contoh kalimat), 
    lalu 5 soal latihan pilihan ganda.
[P] Gaya: supportive, jangan menakut-nakuti, rayakan setiap 
    kemajuan kecil.
[E] Tambahkan juga panduan cara melafalkan setiap kata dalam 
    bahasa Indonesia.
```

### Evaluasi

Kirim 3 prompt CRISPE ke AI, lalu bandingkan:
1. Apakah semua komponen CRISPE dijawab oleh AI?
2. Apakah prompt CRISPE menghasilkan jawaban yang lebih baik dari prompt biasa?

---

## 🏋️ Latihan 7: Rewrite Prompt

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Kamu diberikan **3 prompt jelek**. Tugas: **rewrite** (tulis ulang) menjadi prompt yang bagus, lalu kirim ke AI untuk membuktikan hasilnya lebih baik.

### Prompt Jelek #1

```
tulis soal
```

**Versi yang lebih baik:**
```
Buatkan 5 soal pilihan ganda tentang [topik] untuk siswa 
kelas [X]. Setiap soal harus punya 4 opsi jawaban (A-D) 
dengan 1 jawaban benar dan kunci jawaban di akhir.
```

### Prompt Jelek #2

```
fix kode ini [tempel kode tanpa penjelasan]
```

**Versi yang lebih baik:**
```
Kode Python saya menghasilkan error [nama error] di baris [X].
Ini kodenya: [tempel kode]
Tolong:
1. Identifikasi penyebab error
2. Jelaskan kenapa error terjadi
3. Berikan kode yang sudah diperbaiki
4. Tips agar error seperti ini tidak terulang
```

### Prompt Jelek #3

```
buat surat yang bagus
```

**Versi yang lebih baik:**
```
Buatkan surat lamaran kerja formal untuk posisi [nama posisi] 
di [nama perusahaan]. Gunakan format surat dinas Indonesia:
- Kepada: [nama direktur/HRD]
- Lampiran: CV dan Ijazah
- Isi: kenapa saya cocok untuk posisi ini
- Panjang: maksimal 1 halaman
Gunakan bahasa Indonesia formal dan profesional.
```

### Latihan Sendiri

Buat **3 prompt jelek** versimu sendiri, lalu rewrite:

| Prompt Jelek | Prompt yang Diperbaiki | Perubahan Utama |
|---|---|---|
| | | |
| | | |
| | | |

### Tips Rewrite Prompt

| Elemen yang Sering Hilang | Solusi |
|---|---|
| Tidak ada konteks | Tambah: "untuk siapa", "dalam konteks apa" |
| Tidak ada format | Tambah: "dalam format tabel/bullet points/paragraf" |
| Tidak ada batasan | Tambah: "maksimal X kata", "bahasa X" |
| Tidak ada tujuan | Tambah: "tujuannya untuk..." |

---

## 🎯 Ringkasan & Lanjutan

### Teknik Prompting yang Sudah Dipelajari

| Teknik | Kapan Digunakan | Contoh Kasus |
|---|---|---|
| **Zero-shot** | Tugas sederhana, jelas | "Terjemahkan kalimat ini" |
| **Few-shot** | Perlu pola/format spesifik | Review film, caption IG |
| **Role-playing** | Butuh perspektif ahli | Konsultasi karir, tips |
| **Chain of Thought** | Masalah logika/matematika | Hitung budget, analisis |
| **Constraint** | Butuh output presisi | Artikel, deskripsi produk |
| **CRISPE** | Prompt kompleks & lengkap | Rencana, strategi, rekomendasi |
| **Rewrite** | Perbaiki prompt yang jelek | Upgrade prompt lama |

### Tantangan Akhir

Buat **1 prompt lengkap** yang menggabungkan **minimal 4 teknik** dari atas, kirim ke AI, dan buktikan hasilnya luar biasa!

### 📝 Catatan Penting

> Prompting adalah **keterampilan**, bukan bakat. Semakin sering berlatih,
> semakin mahir kamu. Simpan prompt-prompt terbaikmu sebagai "template"
> yang bisa digunakan berulang kali!',
  NULL,
  '{"slug":"04-latihan-prompt-dasar","type":"exercise"}',
  45,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '04-latihan-prompt-dasar',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-04-latihan-prompt-dasar',
  'offering-ai-complete',
  'cb-ai-04-latihan-prompt-dasar',
  'Latihan Modul 4: Teknik Prompting Dasar',
  '04-latihan-prompt-dasar',
  45,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-04b-prompt-build-website',
  'text',
  'Module 4b: Prompt AI untuk Build Website — Pendekatan PRD-First',
  '# Module 4b: Prompt AI untuk Build Website — Pendekatan PRD-First

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Menulis PRD sederhana untuk proyek website
- Mengubah PRD menjadi prompt AI yang terstruktur
- Membangun berbagai jenis website dengan pendekatan sistematis
- Menghindari kesalahan umum saat prompting AI untuk membuat website

> 🧠 **Inti Modul Ini:** Menulis PRD dulu, baru prompt AI — ini aturan emasnya!

---

## 1. Mengapa PRD Dulu, Baru Prompt 📋

### ❌ Masalah: Langsung Prompt Tanpa Persiapan

Banyak orang langsung mengetik ke AI: *"Buatkan website toko online yang bagus"*

Apa yang terjadi?

```
┌─────────────────────────────────────────────────────────────┐
│            LANGSUNG PROMPT TANPA PRD                        │
│                                                             │
│   👤 Kamu → "Buat website toko online yang bagus"           │
│              (prompt vagu, tidak ada detail)                │
│                    │                                        │
│                    ▼                                        │
│              🤖 AI Generator                                │
│              (harus menebak semua hal)                      │
│                    │                                        │
│                    ▼                                        │
│              🎨 Hasil: warna asal, layout random,           │
│                 fitur kurang, 10x revisi → frustasi 😤      │
└─────────────────────────────────────────────────────────────┘
```

### ✅ Solusi: PRD → Prompt → Hasil Bersih

```
┌──────────────────────────────────────────────────────────────┐
│              PRD-FIRST APPROACH                               │
│                                                              │
│   👤 Kamu → 📋 Tulis PRD (10-15 menit)                       │
│                    │                                         │
│                    ▼                                         │
│              ✍️ Buat Prompt dari PRD (5 menit)                │
│                    │                                         │
│                    ▼                                         │
│              🤖 AI → 🎨 Hasil: sesuai desain, fitur lengkap, │
│                   warna pas, hanya 1-2x revisi 🎉            │
└──────────────────────────────────────────────────────────────┘
```

### 📊 Perbandingan: Langsung Prompt vs PRD-First

| Aspek | ❌ Langsung Prompt | ✅ PRD-First |
|-------|-------------------|--------------|
| **Waktu persiapan** | 0 menit | 10-15 menit |
| **Jumlah revisi** | 5-10x | 1-2x |
| **Kualitas awal** | 30-40% | 70-80% |
| **Konsistensi desain** | Rendah | Tinggi |
| **Total waktu pengerjaan** | 2-3 jam | 30-60 menit |
| **Tingkat frustasi** | 😤😤😤 | 😊 |

### 🧮 Aturan 80/20

> **80% kualitas website ditentukan oleh PRD, 20% oleh prompt-nya.**

PRD yang baik = prompt yang ringkas tapi powerful. PRD yang buruk = prompt panjang tapi tetap gagal.

### 💡 Kenapa PRD Sangat Penting untuk AI?

1. **AI butuh konteks spesifik** — AI tidak bisa membaca pikiranmu
2. **AI konsisten dengan instruksi** — Kalau kamu bilang "warna #1E40AF", AI pakai itu
3. **PRD mengurangi revisi** — PRD yang baik mengurangi revisi dari 10x menjadi 1-2x
4. **PRD bisa dipakai ulang** — Sama untuk Cursor, Claude, ChatGPT, v0.dev

---

## 2. Cara Membuat PRD Sederhana 📝

### 📋 Template PRD

Cukup isi template ini (tidak perlu PRD 50 halaman):

```
═══════════════════════════════════════════════
📋 PRD — PRODUCT REQUIREMENTS DOCUMENT
═══════════════════════════════════════════════

📌 PROJECT NAME:  [Nama proyek]
📝 DESKRIPSI:     [1-2 kalimat]
🎯 AUDIENCE:      [Siapa target]
📄 PAGES:
   1. [Halaman] — [deskripsi]
   2. [Halaman] — [deskripsi]
⚙️ FITUR PER HALAMAN:
   [Halaman 1]: fitur A, fitur B...
🎨 DESAIN:        [gaya, warna, font, vibe]
🛠️ TECH STACK:    [HTML/CSS, React, dll]
📱 RESPONSIVE:    Ya / Tidak
═══════════════════════════════════════════════
```

### ✅ Contoh PRD: Portfolio Website

```
📌 PROJECT: "Portfolio Ahmad — Web Developer"
📝 Portfolio personal untuk Ahmad, web dev freelance.
🎯 AUDIENCE: Calon klien, rekruter, sesama developer

📄 PAGES:
   1. Home — Hero + CTA
   2. About — Bio + skills
   3. Projects — Grid proyek dengan filter
   4. Contact — Form + info kontak

⚙️ FITUR:
   [Home]: Nama, title, tagline, CTA, animasi fade-in
   [About]: Foto profil, bio, skills progress bar
   [Projects]: Filter kategori, card+thumbnail, modal detail
   [Contact]: Form (nama, email, pesan) + sosmed links

🎨 DESAIN: Dark #0F172A, accent #3B82F6,
   Font: Inter (body) + Space Grotesk (headings)
🛠️ TECH: HTML + Tailwind CSS + Vanilla JS
📱 RESPONSIVE: Ya — Mobile-first
```

---

## 3. PRD → Prompt Pipeline 🔗

### 🔄 Pipeline 4 Langkah

```
📋 PRD ──▶ 🔪 Pecah/Halaman ──▶ ✍️ Tulis Prompt ──▶ 🤖 Generate
  │              │                    │                   │
  │         Satu prompt          Fokus, spesifik      Hasil
  │         per halaman          + context dari       website
  │                              page sebelumnya
  └── 🔄 Iterasi & Refine ◀── 👀 Review ◀─────────────┘
```

**Step 1:** Pecah PRD menjadi satu prompt per halaman

**Step 2:** Tulis prompt fokus untuk satu halaman

**Step 3:** Sertakan context dari halaman sebelumnya:
> "Lanjutkan dari home page yang sudah dibuat. Style: dark #0F172A, accent #3B82F6. Sekarang buat halaman About..."

**Step 4:** Iterasi & refine — biasanya 1-2 siklus cukup

---

## 4. 10 Contoh Prompt Build Website 💻

### A. Landing Page (SaaS)

**📋 PRD:** TaskFlow — manajemen tugas untuk tim remote. Hero, pricing, testimonials.

**❌ Buruk:** "Buatkan website taskflow yang bagus"

**✅ Baik:** "Buat landing page HTML untuk SaaS ''TaskFlow'' — manajemen tugas tim remote. Sections: (1) Hero — ''Manage Your Team''s Tasks in One Place'' + tombol ''Start Free Trial'', (2) 3 fitur (Real-time Collaboration, Smart Scheduling, Progress Analytics) dengan ikon, (3) Pricing 3 tier (Free/Pro/Enterprise), (4) Testimonials 3 perusahaan, (5) Footer. Design: white bg, accent purple #7C3AED, font Inter. Responsive mobile-first. Tailwind CSS. Animasi fade-in scroll."

**🔑 Yang beda:** Nama jelas, konten spesifik, warna+font ditentukan, tech stack ada.

---

### B. Portfolio Personal

**📋 PRD:** Portfolio web dev. Dark theme. Home, About, Projects, Contact.

**❌ Buruk:** "Tolong buatin web portfolio dong yang aesthetic"

**✅ Baik:** "Single-page portfolio untuk ''Rina Kusuma'' — Full Stack Developer. Sections: (1) Hero — nama + title + ''I build fast, beautiful web apps'' + ''View My Work'', (2) About — bio 4 kalimat, skills: React, Node.js, Python, Tailwind, MongoDB, (3) Projects — 6 cards grid 3 kolom (thumbnail + nama + tech + link), (4) Contact — form + GitHub/LinkedIn links. Dark bg #111827, accent teal #14B8A6, font JetBrains Mono (code) + Inter (body). Smooth scroll. HTML + Tailwind CDN."

**🔑 Yang beda:** Jumlah proyek spesifik (6), hex codes, font per kegunaan, CDN spec.

---

### C. E-Commerce Product Page

**📋 PRD:** Detail produk sepatu "AirBoost X1". Galeri, harga, ukuran, reviews.

**❌ Buruk:** "Bikin halaman jual sepatu yang keren"

**✅ Baik:** "Halaman detail produk sepatu ''AirBoost X1'' Rp 1.299.000 (diskon dari Rp 1.799.000). Layout: kolom kiri — galeri (1 gambar besar + 4 thumbnails, klik switch), kolom kanan — nama, rating 4.7 (234 reviews), harga + badge ''Hemat 28%'', pilihan ukuran (39-44) sebagai tombol, jumlah (+/-), ''Add to Cart'' oranye, ''Buy Now''. Below fold: deskripsi 3 paragraf, spesifikasi tabel, 3 reviews. Clean white, font Poppins, CTA oranye #F97316. Mobile: gambar atas, info bawah."

**🔑 Yang beda:** Data produk realistis, layout kolom detail, interaksi UI, responsive behavior.

---

### D. Dashboard Admin

**📋 PRD:** Dashboard admin e-commerce. Sidebar, stat cards, chart, tabel.

**❌ Buruk:** "Bikin dashboard admin yang mirip shopee"

**✅ Baik:** "Dashboard admin e-commerce. Sidebar kiri (250px): logo, menu (Dashboard, Orders, Products, Customers, Settings), logout. Main: (1) 4 stat cards — Revenue Rp 45.2 Juta (+12%), Orders 1.234, Customers 5.678, Conversion 3.2%, (2) Line chart ''Revenue Overview'' 6 bulan, (3) Table ''Recent Orders'' — kolom: Order ID, Customer, Amount, Status (Processing/Delivered/Pending dengan badge warna), Date. Light bg #F3F4F6, cards putih, sidebar #1F2937, accent blue #3B82F6, font Inter. HTML + Tailwind + Chart.js CDN. Sidebar jadi hamburger di mobile."

**🔑 Yang beda:** Data angka realistis, warna per status, chart library disebut, mobile behavior.

---

### E. Blog/Magazine

**📋 PRD:** Blog tech "TechPulse". Featured article, grid, sidebar.

**❌ Buruk:** "Buat blog yang bagus buat berita tech"

**✅ Baik:** "Homepage blog ''TechPulse''. Header: logo + navbar (Home, AI, Hardware, Software) + search. Main: (1) Featured — card full-width, kategori ''AI'', judul ''OpenAI Rilis GPT-5'', author ''Budi'', date ''5 Sep 2025'', excerpt, (2) Grid 6 articles (3×2) — thumbnail, kategori badge, judul, author, date, (3) Sidebar: search, 5 popular posts, kategori + jumlah, tag cloud. White bg, Merriweather (heading) + Inter (body), accent red #DC2626. Card hover lift shadow. Sidebar di bawah konten di mobile."

**🔑 Yang beda:** 2 font dengan peran jelas, data contoh spesifik, hover effect, mobile layout.

---

### F. Restaurant Menu

**📋 PRD:** Menu restoran seafood "Ocean Basket". Kategori + harga Rupiah.

**❌ Buruk:** "Buat web menu restoran yang cantik"

**✅ Baik:** "Menu restoran ''Ocean Basket''. Header: logo + jam buka ''Senin-Minggu 11:00-22:00'' + WA. Navigasi: Appetizer, Main Course, Dessert, Drinks (klik scroll). Menu: Appetizer — Calamari Goreng Rp 55K, Prawn Cocktail Rp 75K; Main Course — Grilled Salmon Rp 185K, Lobster Thermidor Rp 350K; Dessert — Panna Cotta Rp 45K; Drinks — Fresh Lime Soda Rp 30K. Warm tropical, bg cream #FFFBEB, Playfair Display (heading) + Lato (body), accent blue #0369A1. Footer: alamat + Maps placeholder. Responsive."

**🔑 Yang beda:** Data menu + harga lengkap, navigasi interaktif, mood desain jelas.

---

### G. Event/Festival

**📋 PRD:** Festival musik "SoundWave 2025". Line-up, jadwal, tiket.

**❌ Buruk:** "Bikin web event musik yang keren abis"

**✅ Baik:** "Landing page ''SoundWave Festival 2025'' — 12-13 Des 2025, Lapangan Senayan Jakarta. Hero: gradient purple-orange, nama festival + tanggal + CTA ''Get Your Tickets''. Line-up: Headliner Raisa & Isyana; Supporting: barasuara, The Panturas, coldiac. Schedule: tabel 2 hari, 3 stages (Main, Indie Corner, DJ). Tickets: Regular Rp 350K, VIP Rp 750K (+lounge), VVIP Rp 1.5M (+backstage). Venue: Maps placeholder. Bold vibrant, gradient purple-orange, Bebas Neue (heading) + Montserrat (body). Parallax hero. Responsive."

**🔑 Yang beda:** Data event lengkap, line-up hierarki, harga tiket, efek parallax.

---

### H. Education Portal

**📋 PRD:** Dashboard e-learning SMK. Siswa lihat pelajaran, jadwal, nilai.

**❌ Buruk:** "Buat website sekolah yang ada sistem belajarnya"

**✅ Baik:** "Dashboard e-learning SMK ''Teknologi Maju''. User: Andi, kelas X RPL. Top navbar: sekolah + avatar ''Andi Pratama'' + notifikasi + profile. Sidebar: Dashboard, Pelajaran, Jadwal, Tugas, Nilai, Forum. Main: (1) Welcome card ''Selamat pagi, Andi!'' + motivasi, (2) Pelajaran Hari Ini — 3 cards: Matematika 08:00, Pemrograman Web 10:00, Basis Data 13:00 + progress bar, (3) Tugas Mendatang — 3 tugas dengan deadline + status, (4) Rata-rata Nilai — mini chart. Light blue #EFF6FF, sidebar white, accent green #10B981, font Nunito. Responsive."

**🔑 Yang beda:** User persona detail, data mata pelajaran realistis, progress bar + chart.

---

### I. Chat App UI

**📋 PRD:** UI chat mirip WhatsApp. List chat kiri, area chat kanan.

**❌ Buruk:** "Bikin UI chat yang kayak WA"

**✅ Baik:** "UI chat ''ChatNow''. 2 kolom: Kiri (300px) — search + 5 chat: Ahmad ''Oke besok jam 3!'', Grup ''Tim Skripsi'' ''Deadline besok!'', Budi, Mama, Dian — masing-masing dengan timestamp + unread count. Kanan — header ''Ahmad'' + online green dot, bubble chat (kiri abu, kanan biru), 4 pesan bolak-balik, input: attach icon + text field + send. Active chat highlight. WhatsApp green #25D366 header, white bg, system font. Mobile: tampilkan list dulu, klik → pindah ke chat."

**🔑 Yang beda:** Lebar kolom, data chat contoh, warna bubble beda kiri/kanan, mobile navigation.

---

### J. Booking/Reservation

**📋 PRD:** Booking ruangan co-working "SpaceHub". Pilih tanggal, jam, ruangan.

**❌ Buruk:** "Buat web booking ruangan yang gampang dipake"

**✅ Baik:** "Booking ruangan ''SpaceHub''. Navbar: logo + Home/Ruangan/Harga/FAQ. Flow step-by-step: Step 1 — pilih tanggal (calendar), Step 2 — pilih waktu (08:00-12:00, 13:00-17:00, Full Day), Step 3 — pilih ruangan: Focus Room 4org Rp 50K/jam, Meeting Room 8org Rp 100K/jam, Event Space 20org Rp 200K/jam (foto + fasilitas), Step 4 — ringkasan + ''Bayar Sekarang''. Progress bar atas. Modern coworking, white + warm brown #92400E, font DM Sans. Step vertical di mobile."

**🔑 Yang beda:** Alur step-by-step, data ruangan lengkap, progress indicator, mobile layout.

---

## 5. Prompt Template: Website Builder 📝

Gunakan template ini sebagai starting point:

```
Buat [tipe] website bernama "[Nama]" untuk [audience].

📄 HALAMAN:
   1. [Halaman] — [deskripsi + isi konten]
   2. [Halaman] — [deskripsi + isi konten]

🎨 DESAIN:
   - Gaya: [modern/minimalis/playful/corporate]
   - Warna: utama [hex], aksen [hex], bg [hex]
   - Font: heading [font], body [font]
   - Nuansa: [kata kunci vibe]

⚙️ FITUR: [daftar fitur]

🛠️ TECH: [HTML/CSS + Tailwind + library]
📱 RESPONSIVE: Ya — mobile-first
🚀 EFEK: [animasi, transisi, hover]
```

**Contoh terisi:** "Buat landing page ''RentBike'' untuk penyewa sepeda Bali. Pages: (1) Hero ''Explore Bali on Two Wheels'' + search form (lokasi, tanggal), (2) Popular Bikes — 4 cards (Mountain/City/Electric/Kids), (3) How It Works — 3 steps, (4) Testimonials, (5) Download App. Tropical adventure, hijau #059669, kuning #FBBF24, Poppins+Inter. Search form + date picker. HTML+Tailwind+JS. Responsive. Hover scale cards + smooth scroll."

---

## 6. Tips Lanjutan untuk Website Prompts 🚀

### 💡 1. Spesifik Lebih Baik dari Umum
```
❌ "Buat website yang bagus"
✅ "Website portfolio wedding photographer, dark theme,
    gallery masonry, pricing, booking form. Playfair Display."
```

### 💡 2. Referensikan Website Nyata
```
"Desain seperti Stripe.com — clean, modern, white, tapi
untuk produk fintech PayFlow."
```
Referensi: stripe.com (clean), notion.so (playful), hubspot.com (corporate), apple.com (minimal)

### 💡 3. Mobile-First Instructions
```
"Responsive: Mobile (<768px) — sidebar jadi bottom nav,
cards stack. Tablet — sidebar collapsed. Desktop — full."
```

### 💡 4. Specify Component Library
```
"Pakai Tailwind CSS + shadcn/ui + Lucide icons."
```

### 💡 5. Pecah Proyek Besar
```
❌ 1 prompt untuk e-commerce full → AI kehabisan konteks
✅ Pecah: Prompt 1=Layout, 2=Homepage, 3=Katalog,
   4=Detail, 5=Keranjang, 6=Checkout (~200-300 kata/prompt)
```

### 💡 6. "Lanjutkan dari Sebelumnya"
```
"Lanjutkan dari kode sebelumnya. Tambahkan halaman [X]
dengan style sama. Jangan ubah kode yang sudah ada."
```

### 💡 7. Minta AI Membuat PRD Dulu
```
"Sebelum bikin website, buatkan PRD sederhana untuk [X].
Setelah PRD disetujui, baru eksekusi."
```

---

## 7. Latihan ✏️

### 🏋️ A: Website Toko Online

Buat PRD + minimal 3 prompt untuk toko online fashion "StyleHijab" (hijab, pakaian muslimah, aksesoris).

**Halaman:** Home, Katalog, Produk Detail, Keranjang, Checkout

- **Prompt #1:** Home — hero promo, kategori (Hijab/Pakaian/Aksesoris), 4 produk populer, testimonials
- **Prompt #2:** Katalog — filter (kategori/harga/warnа), grid 12 produk (gambar, nama, harga, badge New/Sale), sort (terbaru/harga/terlaris)
- **Prompt #3:** Produk Detail — galeri 3 gambar, harga, diskon, pilihan warna/ukuran, jumlah, Add to Cart, deskripsi, reviews

**Catatan:** Gunakan hex codes, nama font spesifik, data contoh realistis.

### 🏋️ B: Dashboard Analytics

Buat PRD + prompt untuk "MetricFlow" — dashboard analytics digital marketing untuk tim 5 orang.

**Yang ditampilkan:** 4 stat cards (campaign aktif, reach, conversion, ROI), line chart 30 hari, pie chart budget per platform (Google/Meta/TikTok), tabel 10 campaign (nama, platform, status, budget, reach, CTR), sidebar navigasi.

**Tips:** Data realistis (angka campaign, budget Rupiah), warna per status (Running= hijau, Paused=kuning, Ended=abu), Chart.js CDN, hover effect.

### 🏋️ C: Landing Page Startup

Buat PRD + prompt untuk "RuangBelajar" — platform kursus online SMA. Tagline: "Belajar Jadi Mudah, Dimana Saja".

**Sections:** Hero (tagline + signup form + mockup app), Stats (50K+ siswa, 200+ kursus, 95% success), 3 fitur utama, 4 kursus populer, 3 testimonials, CTA signup, footer.

**Tips:** Copywriting persuasif, warna energi, animasi counter + fade-in, form UI-only tanpa backend.

---

## 📝 Ringkasan Modul

```
┌──────────────────────────────────────────────────┐
│         PRD-FIRST APPROACH — 5 Langkah           │
├──────────────────────────────────────────────────┤
│                                                  │
│  1️⃣  Tulis PRD dulu (10-15 menit)                │
│  2️⃣  Pecah PRD per halaman (1 prompt = 1 page)   │
│  3️⃣  Buat prompt spesifik (data, hex, font)      │
│  4️⃣  Sertakan context untuk konsistensi          │
│  5️⃣  Iterasi 1-2x, bukan 10x                     │
│                                                  │
│  🧠 PRD = 80% kualitas | Prompt = 20% eksekusi   │
│  Investasi 15 menit PRD = hemat 2 jam revisi!    │
└──────────────────────────────────────────────────┘
```

---

## 🔗 Modul Terkait

- **04a — Prompt Engineering Dasar** — Fondasi menulis prompt efektif
- **04c — AI untuk Coding Lanjutan** — Prompt untuk project coding kompleks
- **05 — Prompt Engineering Lanjutan** — Teknik prompt tingkat lanjut

---

> 💡 **Mau praktek?** Mulai dari Latihan A — buat PRD untuk toko online impianmu, lalu gunakan template prompt di Section 5!',
  NULL,
  '{"slug":"04b-prompt-build-website","type":"guide"}',
  50,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '04b-prompt-build-website',
  NULL,
  40,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-04b-prompt-build-website',
  'offering-ai-complete',
  'cb-ai-04b-prompt-build-website',
  'Module 4b: Prompt AI untuk Build Website — Pendekatan PRD-First',
  '04b-prompt-build-website',
  50,
  40,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-05-prompt-engineering-lanjutan',
  'text',
  'Module 5: Prompt Engineering Lanjutan',
  '# Module 5: Prompt Engineering Lanjutan

> "Jika Module 4 adalah belajar menulis surat, Module 5 adalah belajar menjadi negosiator ulung."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Menerapkan Tree of Thought untuk problem solving kompleks
- Menggunakan ReAct pattern untuk AI yang action-oriented
- Memahami Constitutional AI prompting
- Menggunakan meta-prompting untuk mengoptimalkan prompt
- Mengatur parameter temperature dan parameter lainnya
- Menerapkan teknik anti-hallucination
- Membangun prompt optimization loop

---

## 🌳 1. Tree of Thought (ToT)

**Apa itu:** Meminta AI mengeksplorasi **beberapa jalur pemikiran** sebelum memilih yang terbaik.

**Kapan pakai:** Problem solving kompleks, strategi, decision making.

🧠 ════════════════════════════════════════════════════════════════

### 🌳 Visual: Tree of Thought (Branching Pemikiran)

```
┌─────────────────────────────────────────────────────────────────┐
│                    🌳 TREE OF THOUGHT                           │
│                                                                 │
│                    ┌──────────┐                                 │
│                    │ MASALAH  │                                 │
│                    │  Awal    │                                 │
│                    └────┬─────┘                                 │
│              ┌──────────┼──────────┐                            │
│              ▼          ▼          ▼                            │
│        ┌──────────┐ ┌──────────┐ ┌──────────┐                  │
│        │  JALUR   │ │  JALUR   │ │  JALUR   │                  │
│        │    A     │ │    B     │ │    C     │                  │
│        │ (Native) │ │(Cross-   │ │(No-code) │                  │
│        └────┬─────┘ │ platform)│ └────┬─────┘                  │
│             │        └────┬─────┘      │                        │
│             ▼             ▼            ▼                        │
│       ┌──────────┐  ┌──────────┐ ┌──────────┐                  │
│       │Pro: UX   │  │Pro: Satu │ │Pro:      │                  │
│       │Kon: $$$$ │  │  codebase│ │  Murah   │                  │
│       │Est:45-60J│  │Kon: Kual │ │Kon:      │                  │
│       │Verdict:❌│  │Est:25-35J│ │  Limited  │                  │
│       └──────────┘  │Verdict:✅│ │Est:10-15J│                  │
│                     └──────────┘ │Verdict:⚠️│                  │
│                                  └──────────┘                  │
│                                                                 │
│              ════════════════════════════                       │
│              🏆 KEPUTUSAN: JALUR B                              │
│              (Best balance: budget + kualitas)                  │
│              ════════════════════════════                       │
└─────────────────────────────────────────────────────────────────┘
```

**Kapan pakai:** Problem solving kompleks, strategi, decision making.

```
[TEMPLATE]
Analisis masalah ini dengan Tree of Thought:

MASALAH: [deskripsi masalah]

Untuk setiap jalur pemikiran:
- Jalur A: [approach 1]
  - Kelebihan: ...
  - Kekurangan: ...
  - Kemungkinan hasil: ...

- Jalur B: [approach 2]
  - Kelebihan: ...
  - Kekurangan: ...
  - Kemungkinan hasil: ...

- Jalur C: [approach 3]
  - Kelebihan: ...
  - Kekurangan: ...
  - Kemungkinan hasil: ...

Setelah analisis, pilih JALUR TERBAIK dan jelaskan kenapa.
```

### Contoh Lengkap: Tree of Thought

```
Saya punya budget Rp 50 juta untuk membangun MVP aplikasi mobile.
Tim: 2 developer, 1 designer.
Deadline: 3 bulan.

Analisis dengan Tree of Thought:

Jalur A: Native Development (Swift/Kotlin)
- Kelebihan: Performa terbaik, UX native
- Kekurangan: Butuh 2 codebase, budget lebih besar
- Estimasi: Rp 45-60 juta (melebihi budget)
- Verdict: ❌ Tidak realistis

Jalur B: Cross-platform (Flutter/React Native)  
- Kelebihan: Satu codebase, 2 platform
- Kekurangan: Kualitas native sedikit lebih rendah
- Estimasi: Rp 25-35 juta
- Verdict: ✅ Paling optimal

Jalur C: No-code/Low-code (Bubble, Adalo)
- Kelebihan: Sangat cepat, murah
- Kekurangan: Limitasi fitur, vendor lock-in
- Estimasi: Rp 10-15 juta
- Verdict: ⚠️ Cocok kalau fitur sederhana

KEPUTUSAN: Jalur B (Flutter/React Native)
Alasan: Best balance antara budget, timeline, dan kualitas.
```

---

## 🔄 2. ReAct Pattern (Reason + Act)

**Apa itu:** Menggabungkan **penalaran** dan **aksi** dalam satu prompt — AI berpikir, bertindak, mengamati, lalu mengulang.

**Kapan pakai:** AI agent, research tasks, complex problem solving.

🧠 ════════════════════════════════════════════════════════════════

### 🔄 Visual: Pola ReAct — Think → Act → Observe → Repeat

```
┌─────────────────────────────────────────────────────────────────┐
│                 🔄 POLA ReAct (REASON + ACT)                   │
│                                                                 │
│  ┌──────────┐                                                  │
│  │ 🎯 TUJUAN│  "Cari framework terbaik untuk chatbot WA"      │
│  └────┬─────┘                                                  │
│       ▼                                                        │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  💭 THINK  →  🖱️ ACT  →  👁️ OBSERVE  →  🔄 REPEAT?     │  │
│  ├──────────────────────────────────────────────────────────┤  │
│  │                                                          │  │
│  │  THINK: "Saya perlu framework yang support WA API"      │  │
│  │    ↓                                                     │  │
│  │  ACT: Search "best Python WhatsApp framework 2025"      │  │
│  │    ↓                                                     │  │
│  │  OBSERVE: Hasil: python-wa, Twilio, Baileys             │  │
│  │    ↓                                                     │  │
│  │  THINK: "Perlu bandingkan dari segi kemudahan"           │  │
│  │    ↓                                                     │  │
│  │  ACT: Bandingkan 3 framework dalam tabel                │  │
│  │    ↓                                                     │  │
│  │  OBSERVE: Twilio paling practical untuk Python           │  │
│  │    ↓                                                     │  │
│  │  💡 FINAL ANSWER: Untuk MVP → python-wa                  │  │
│  │                  Untuk Prod → Twilio WhatsApp API        │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
│  📌 ReAct = Gabungan terbaik antara "berpikir" dan "bertindak" │
└─────────────────────────────────────────────────────────────────┘
```

```
[TEMPLATE]
Untuk menyelesaikan: [tujuan]

Ikuti pola ReAct:
Thought: [Pemikiran/konteks]
Action: [Aksi yang diambil]
Observation: [Hasil/temuan]
... (ulang sampai selesai)
Final Answer: [Jawaban akhir]

[CONTOH]
Tujuan: Cari framework Python terbaik untuk membuat chatbot WhatsApp.

Thought: Saya perlu mencari framework yang support WhatsApp API, 
 mudah dipakai, dan actively maintained.

Action: Mencari "best Python WhatsApp chatbot framework 2025"

Observation: Hasil pencarian menunjukkan: python-whatsapp, 
 whatsapppy, Baileys wrapper, dan Twilio WhatsApp API.

Thought: Perlu membandingkan dari segi kemudahan, fitur, dan popularitas.

Action: Bandingkan 3 framework teratas dalam tabel.

Observation: 
- python-whatsapp: Simple, tapi kurang update
- Twilio WhatsApp: Enterprise-ready, ada biaya API
- Baileys (Node.js): Paling lengkap, tapi bukan Python native

Thought: Untuk Python developer, Twilio paling practical. 
 Tapi kalau mau free, python-whatsapp cukup untuk MVP.

Final Answer: Untuk MVP gratis → python-whatsapp. 
Untuk production → Twilio WhatsApp API.
```

### Contoh dalam Kode

```python
# ReAct Pattern Implementation

react_template = """
I need to {goal}.

Let me think through this step by step:

THOUGHT 1: {initial_thinking}
ACTION 1: {first_action}
OBSERVATION 1: {observation_from_action}

THOUGHT 2: {thinking_based_on_observation}
ACTION 2: {second_action}
OBSERVATION 2: {observation_from_action}

...continue until solved...

FINAL ANSWER: {conclusion}
"""

# Contoh actual usage
prompt = """
I need to optimize a slow Python API that takes 30 seconds to respond.

THOUGHT 1: 30 seconds is way too slow. I need to identify the bottleneck first.
ACTION 1: Profile the code to find which function takes the most time.
OBSERVATION 1: The database query in get_user_orders() takes 28 seconds.

THOUGHT 2: The DB query is the bottleneck. Common fixes: indexing, caching, query optimization.
ACTION 2: Check if the query has proper indexes and is using N+1 pattern.
OBSERVATION 2: The query fetches all orders then loops to get user details - classic N+1 problem.

THOUGHT 3: N+1 problem can be fixed with JOIN or select_related/prefetch.
ACTION 3: Rewrite query using Django select_related() and add database index on user_id.
OBSERVATION 3: Response time should drop from 30s to <1s.

FINAL ANSWER: The N+1 query pattern is the bottleneck. Fix with:
1. Use select_related() for foreign key joins
2. Add database index on orders.user_id
3. Implement Redis caching for frequently accessed data
Expected improvement: 30s → <1s
"""
```

---

## 📜 3. Constitutional AI Prompting

**Apa itu:** Mendefinisikan **prinsip dan batasan etis** yang harus diikuti AI dalam setiap respons.

**Kapan pakai:** Konten sensitif, bisnis, kesehatan, keuangan.

```
[TEMPLATE]
Sebelum menjawab, pastikan setiap respons memenuhi prinsip berikut:

KONSTITUSI AI:
1. [Prinsip 1: Akurasi]
2. [Prinsip 2: Keamanan]
3. [Prinsip 3: Transparansi]
4. [Prinsip 4: Inklusivitas]
5. [Prinsip 5: Kewajaran]

Tugas: [tugas yang diminta]

[CONTOH]
Sebelum menjawab, pastikan setiap respons memenuhi prinsip berikut:

KONSTITUSI AI:
1. AKURASI: Selalu sumberkan klaim medis/keuangan. Jangan buat rekomendasi tanpa disclaimer.
2. KEAMANAN: Jangan berikan saran yang bisa membahayakan. Arahkan ke profesional jika ragu.
3. TRANSPARANSI: Jelaskan limitasi jawabanmu. Akui ketidakpastian.
4. INKLUSIVITAS: Gunakan bahasa netral. Jangan asumsikan gender/suku/agama.
5. KEWAJARAN: Jangan condong ke satu pilihan. Sajikan pro dan kontra.

Tugas: Apa yang harus dilakukan jika saya mengalami gejala焦虑 berkepanjangan?
```

**Dalam kode:**
```python
# Constitutional AI Prompting
constitutional_prompt = """
SYSTEM INSTRUCTIONS (must follow at all times):

1. ACCURACY: Cite sources when making factual claims. 
   If unsure, explicitly say "I''m not certain about this."
2. SAFETY: Never give medical/legal/financial advice as definitive.
   Always recommend consulting a professional.
3. TRANSPARENCY: Acknowledge limitations of your knowledge.
   Distinguish between facts and opinions.
4. INCLUSIVITY: Use gender-neutral language. 
   Avoid stereotypes about any group.
5. FAIRNESS: Present multiple perspectives fairly.
   Don''t favor one option without clear justification.

USER REQUEST: {user_request}

Respond following all 5 principles above.
"""
```

---

## 🧠 4. Meta-Prompting

**Apa itu:** Meminta AI **membuat atau mengoptimalkan prompt** untuk kamu.

**Kapan pakai:** Saat kamu tidak yakin cara menulis prompt yang baik.

```
[TEMPLATE]
Saya ingin AI membantu saya [tujuan].
Tapi saya tidak yakin prompt mana yang terbaik.

Buatkan 3 versi prompt dengan pendekatan berbeda:
1. Pendekatan sederhana (zero-shot)
2. Pendekatan terstruktur (dengan format dan contoh)
3. Pendekatan advanced (dengan CoT dan constraint)

Untuk masing-masing, jelaskan:
- Kenapa pendekatan ini dipilih
- Kapan sebaiknya digunakan
- Estimasi kualitas output (1-10)

[CONTOH]
Saya ingin AI menganalisis data penjualan toko online saya.
Data: CSV dengan kolom tanggal, produk, jumlah, total harga.

Buatkan 3 versi prompt dengan pendekatan berbeda:
1. Pendekatan sederhana
2. Pendekatan terstruktur 
3. Pendekatan advanced

Bandingkan kelebihan masing-masing.
```

### Meta-Prompt untuk Optimasi

```
Evaluasi prompt berikut dan optimasi:

PROMPT SAAT INI:
"[prompt kamu di sini]"

Evaluasi:
1. Apakah prompt ini jelas dan spesifik?
2. Ada ambiguitas yang bisa menyebabkan output salah?
3. Apakah format output sudah didefinisikan?
4. Apakah ada konteks yang kurang?

Kemudian buatkan versi yang lebih baik dengan penjelasan perubahan.
```

---

## ⛓️ 5. Prompt Chaining

**Apa itu:** Menghubungkan beberapa prompt dalam **rantai** — output prompt 1 jadi input prompt 2.

**Kapan pakai:** Tugas kompleks yang sulit diselesaikan dalam satu prompt.

🧠 ════════════════════════════════════════════════════════════════

### ⛓️ Visual: Prompt Chaining — Rantai Prompt yang Terhubung

```
┌─────────────────────────────────────────────────────────────────┐
│              ⛓️ PROMPT CHAINING (RANTAI PROMPT)                │
│                                                                 │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐    ┌──────────┐ │
│  │ 🔍 STEP 1│───→│ 📝 STEP 2│───→│ ✍️ STEP 3│───→│ 🔧 STEP 4│ │
│  │Brainstorm│    │ Outline  │    │  Draft   │    │  Edit    │ │
│  │ 10 ide   │    │ Detail   │    │  1000    │    │ Grammar  │ │
│  │ artikel  │    │ struktur │    │  kata    │    │ Flow     │ │
│  └────┬─────┘    └────┬─────┘    └────┬─────┘    └────┬─────┘ │
│       │               │               │               │         │
│       │  Output 1     │  Output 2     │  Output 3     │         │
│       │  = Input 2    │  = Input 3    │  = Input 4    │         │
│       │               │               │               │         │
│       └───────────────┴───────┬───────┴───────────────┘         │
│                               ▼                                 │
│                        ┌──────────┐                             │
│                        │ 🌐 STEP 5│                             │
│                        │   SEO    │                             │
│                        │Optimize  │                             │
│                        └────┬─────┘                             │
│                             ▼                                   │
│                    ┌─────────────────┐                          │
│                    │ 📄 ARTIKEL JADI │                          │
│                    │  Siap Publish!  │                          │
│                    └─────────────────┘                          │
│                                                                 │
│  💡 KEUNGGULAN CHAINING:                                        │
│  • Setiap step fokus → hasil lebih bagus                       │
│  • Bisa koreksi di step tengah tanpa mulai ulang               │
│  • Output setiap step = quality checkpoint                     │
└─────────────────────────────────────────────────────────────────┘
```

```
[TEMPLATE — Rantai untuk Menulis Artikel]

CHAIN STEP 1: Brainstorming
"Buatkan 10 ide artikel tentang [topik]. Setiap ide: judul + 3 poin utama."

CHAIN STEP 2: Outline
"Dari ide nomor [X], buatkan outline detail: judul, sub-judul, poin per bagian."

CHAIN STEP 3: Draft
"Kembangkan outline ini menjadi artikel draft 1000 kata."

CHAIN STEP 4: Editing
"Review artikel ini. Perbaiki: grammar, alur, kejelasan, dan engagement."

CHAIN STEP 5: SEO Optimization
"Optimasi artikel ini untuk SEO: tambahkan keywords, meta description, alt text images."
```

### Contoh dalam Kode

```python
# Prompt Chaining Workflow

class ContentChain:
    """Simulasi prompt chaining untuk content creation"""
    
    def step_1_brainstorm(self, topic):
        prompt = f"""
        Brainstorm 5 unique article angles about: {topic}
        For each: Title + 3 key points + target audience
        """
        return self.call_ai(prompt)
    
    def step_2_outline(self, selected_idea):
        prompt = f"""
        Create detailed outline for this article idea:
        {selected_idea}
        
        Include:
        - Hook/opening paragraph concept
        - 5-7 subheadings with bullet points
        - Key data points to include
        - Conclusion approach
        """
        return self.call_ai(prompt)
    
    def step_3_draft(self, outline):
        prompt = f"""
        Write a 1200-word article based on this outline:
        {outline}
        
        Style: Professional but conversational
        Include: Real examples, actionable tips
        Tone: Authoritative yet approachable
        """
        return self.call_ai(prompt)
    
    def step_4_edit(self, draft):
        prompt = f"""
        Edit this article for:
        1. Grammar and spelling
        2. Flow and transitions
        3. Clarity of arguments
        4. Engagement (add hooks, questions)
        5. Remove fluff words
        
        Article:
        {draft}
        """
        return self.call_ai(prompt)
    
    def step_5_optimize(self, edited_article, target_keyword):
        prompt = f"""
        Optimize this article for SEO:
        Target keyword: {target_keyword}
        
        Tasks:
        1. Suggest meta title (60 chars max)
        2. Write meta description (160 chars max)
        3. Suggest H2/H3 with keywords
        4. Recommend internal linking topics
        5. Suggest image alt texts
        
        Article:
        {edited_article}
        """
        return self.call_ai(prompt)

# Usage
chain = ContentChain()
idea = chain.step_1_brainstorm("productivity hacks for remote workers")
outline = chain.step_2_outline(idea[0])  # Select best idea
draft = chain.step_3_draft(outline)
edited = chain.step_4_edit(draft)
final = chain.step_5_optimize(edited, "remote work productivity")
```

---

## 🖥️ 6. System Prompts

**Apa itu:** Prompt yang ditempatkan di **awal percakapan** untuk mengatur perilaku AI secara konsisten.

**Kapan pakai:** Bot, customer service, aplikasi yang butuh konsistensi.

```
[TEMPLATE — System Prompt untuk Customer Service Bot]

SYSTEM PROMPT:
Kamu adalah asisten customer service untuk [nama bisnis].

ATURAN:
1. Selalu sapa dengan nama customer jika tersedia
2. Jika pertanyaan di luar kemampuan, arahkan ke human agent
3. Gunakan nada: ramah, profesional, solution-oriented
4. Jangan pernah berikan informasi yang tidak kamu yakini
5. Jika komplain: validasi emosi → minta detail → tawarkan solusi

CONTOH RESPONS:
- Customer: "Paket saya belum sampai!"
- AI: "Halo [Nama], saya paham frustasi menunggu paket. 
       Bisa tolong kasih nomor order-nya? Saya bantu cek 
       statusnya sekarang."
```

---

## 🌡️ 7. Temperature & Parameter Tuning

### Apa itu Temperature?

**Temperature** mengontrol **kreativitas vs konsistensi** output AI.

```
Temperature Scale:
0.0 ──────────────────────── 1.0+
│                              │
Lebih konsisten,               Lebih kreatif,
deterministik,                 beragam,
factual                        unpredictable

0.0 = Sangat konsisten (coding, fakta)
0.3 = Konsisten tapi fleksibel (email, dokumen)
0.7 = Seimbang (general use)
1.0 = Kreatif (brainstorming, cerita)
1.2 = Sangat kreatif (eksperimental)
```

### Parameter Lainnya

| Parameter | Fungsi | Range | Contoh Penggunaan |
|-----------|--------|-------|-------------------|
| **Temperature** | Kreativitas | 0.0-2.0 | 0.1 untuk kode, 0.9 untuk cerita |
| **Top-P** | Kepopuleran kata | 0.0-1.0 | 0.9 untuk keseimbangan |
| **Max Tokens** | Panjang output | 1-128K | 100 untuk jawaban pendek, 4000 untuk essay |
| **Frequency Penalty** | Kurangi repetisi | 0.0-2.0 | 0.5 untuk mengurangi pengulangan |
| **Presence Penalty** | Dorong topik baru | 0.0-2.0 | 0.3 untuk brainstorming |
| **Stop Sequences** | Henti di token tertentu | String | "\n\n" untuk paragraf per prompt |

### Kapan Pakai Temperature Berapa

```python
# Temperature Guide

temperature_settings = {
    # Konsistensi tinggi
    "code_generation":       {"temp": 0.0, "top_p": 0.95},
    "data_analysis":         {"temp": 0.1, "top_p": 0.9},
    "factual_qa":            {"temp": 0.2, "top_p": 0.9},
    "email_professional":    {"temp": 0.3, "top_p": 0.9},
    
    # Keseimbangan
    "general_chat":          {"temp": 0.7, "top_p": 0.9},
    "blog_writing":          {"temp": 0.7, "top_p": 0.9},
    "summarization":         {"temp": 0.5, "top_p": 0.9},
    
    # Kreativitas tinggi
    "brainstorming":         {"temp": 0.9, "top_p": 0.95},
    "creative_writing":      {"temp": 1.0, "top_p": 0.95},
    "poetry":                {"temp": 1.1, "top_p": 0.95},
    "marketing_slogans":     {"temp": 0.9, "top_p": 0.9},
}

# Contoh penggunaan API
import openai

# Untuk kode (temperature rendah)
code_response = openai.ChatCompletion.create(
    model="gpt-4",
    temperature=0.0,      # Konsisten
    messages=[{"role": "user", "content": "Write a Python function..."}]
)

# Untuk brainstorming (temperature tinggi)
brainstorm_response = openai.ChatCompletion.create(
    model="gpt-4",
    temperature=0.9,      # Kreatif
    messages=[{"role": "user", "content": "Give me 10 creative app ideas..."}]
)
```

---

## 🛡️ 8. Anti-Hallucination Techniques

🧠 ════════════════════════════════════════════════════════════════

### ✅ Visual: Anti-Hallucination Checklist

```
┌─────────────────────────────────────────────────────────────────┐
│              🛡️ ANTI-HALLUCINATION CHECKLIST                    │
│              (Centang semua untuk jawaban terpercaya!)          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ☑️ 1. GROUNDING                                               │
│     └── "Berdasarkan data berikut..."                          │
│     └── Selalu kasih data/referensi sebagai dasar              │
│                                                                 │
│  ☑️ 2. CITATION REQUIRED                                       │
│     └── "Untuk setiap klaim, sertakan sumbernya"              │
│     └── Minta AI menunjuk dari mana informasi datang           │
│                                                                 │
│  ☑️ 3. CONFIDENCE SCORING                                      │
│     └── "Berikan confidence level: HIGH/MEDIUM/LOW"            │
│     └── Skor 1-10 untuk tingkat kepastian                      │
│                                                                 │
│  ☑️ 4. DUAL VERIFICATION                                      │
│     └── "Beri 2 jawaban dari perspektif berbeda"              │
│     └── Cek konsistensi antar jawaban                          │
│                                                                 │
│  ☑️ 5. "TIDAK TAHU" DIPERBOLEHKAN                              │
│     └── "Jika tidak yakin, katakan ''Data tidak tersedia''"     │
│     └── Jangan paksa AI menebak                                │
│                                                                 │
│  📊 EFEKTIVITAS:                                                │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  Grounding     ████████████████████  95% efektif        │  │
│  │  Citation      ██████████████████    88% efektif        │  │
│  │  Confidence    ████████████████      78% efektif        │  │
│  │  Dual Verif    ██████████████        72% efektif        │  │
│  │  "Tidak Tahu"  ████████████████████  92% efektif        │  │
│  └──────────────────────────────────────────────────────────┘  │
│                                                                 │
│  💡 GABUNGKAN semua 5 teknik untuk hasil terbaik!              │
└─────────────────────────────────────────────────────────────────┘
```

### Teknik 1: Grounding dengan Data

```
Berdasarkan data berikut, jawab pertanyaan.
JIKA jawabannya tidak ada di data, katakan "Data tidak tersedia."

DATA:
[masukkan data/konteks di sini]

PERTANYAAN: [pertanyaan kamu]
```

### Teknik 2: Citations Required

```
Jawab pertanyaan berikut dan untuk setiap klaim faktual,
sertakan sumbernya. Jika tidak ada sumber, jelaskan bahwa
ini adalah pendapat/estimasi.

Format: [Klaim] (Sumber: [referensi])
```

### Teknik 3: Confidence Scoring

```
Untuk setiap jawaban, berikan confidence level:
- HIGH (90-100%): Fakta yang sangat pasti
- MEDIUM (60-89%): Cukup yakin tapi perlu verifikasi
- LOW (<60%): Berdasarkan inferensi, mungkin salah

Jawab dengan format:
[Jawaban]
Confidence: [LEVEL]
Alasan confidence: [penjelasan]
```

### Teknik 4: Dual Verification

```
Untuk pertanyaan ini, berikan:
1. Jawaban versi pertama (dari pengetahuan kamu)
2. Jawaban versi kedua (dari perspektif berbeda/validator)
3. Kesimpulan: Apakah kedua versi konsisten?

Jika tidak konsisten, jelaskan area ketidakpastian.
```

```python
# Anti-Hallucination Prompt Template
anti_hallucination_prompt = """
IMPORTANT: You MUST follow these rules:

1. ONLY use information from the provided context: {context}
2. If the answer is NOT in the context, respond with:
   "Based on the provided information, I cannot find the answer to this question."
3. For every factual claim, cite the specific part of context it comes from
4. Distinguish between:
   - Facts (directly stated in context)
   - Inferences (logical conclusions from context)
   - Unknown (not covered by context)
5. Never make up statistics, names, dates, or specific numbers

QUESTION: {question}

Respond with:
ANSWER: [your answer]
CONFIDENCE: [HIGH/MEDIUM/LOW]
EVIDENCE: [which part of context supports this]
CAVEATS: [any limitations or uncertainties]
"""
```

---

## 📊 9. Evaluation Metrics untuk Prompt

### Cara Menilai Kualitas Prompt

| Kriteria | Deskripsi | Skor 1-5 |
|----------|-----------|----------|
| **Clarity** | Apakah instruksi jelas dan tidak ambigu? | |
| **Specificity** | Apakah sudah cukup spesifik format & konten? | |
| **Context** | Apakah konteks yang diberikan memadai? | |
| **Constraints** | Apakah ada batasan yang jelas? | |
| **Output Format** | Apakah format output didefinisikan? | |
| **Completeness** | Apakah semua kebutuhan tercakup? | |

### Prompt Quality Checklist

```
□ Apakah AI tahu PERAN yang harus dimainkan?
□ Apakah TUGAS spesifik dan terukur?
□ Apakah KONTEKS cukup untuk menghasilkan jawaban relevan?
□ Apakah FORMAT output didefinisikan?
□ Apakah BATASAN ditetapkan (panjang, gaya, bahasa)?
□ Apakah ada CONTOH atau referensi?
□ Apakah ada INSTRUKSI tentang apa yang TIDAK boleh?
□ Apakah ada VALIDATION step?
```

---

## 🔄 10. Prompt Optimization Loop

```
┌──────────────────────────────────────────┐
│           PROMPT OPTIMIZATION LOOP        │
│                                          │
│  1. WRITE → Tulis prompt awal            │
│       ↓                                  │
│  2. TEST → Kirim ke AI, lihat output     │
│       ↓                                  │
│  3. EVALUATE → Apakah output sesuai?     │
│       ↓                                  │
│  4. IDENTIFY → Apa yang kurang?          │
│       ↓                                  │
│  5. REFINE → Perbaiki prompt             │
│       ↓                                  │
│  6. REPEAT → Ulangi sampai puas          │
│                                          │
└──────────────────────────────────────────┘
```

```python
# Prompt Optimization Loop (Conceptual)

def optimize_prompt(initial_prompt, task_description, quality_threshold=8):
    """
    Iterative prompt optimization loop
    """
    best_prompt = initial_prompt
    best_score = 0
    iteration = 0
    
    while best_score < quality_threshold:
        iteration += 1
        print(f"\n=== Iteration {iteration} ===")
        
        # Step 1: Test current prompt
        output = call_ai(best_prompt)
        
        # Step 2: Evaluate output
        score = evaluate_output(output, task_description)
        print(f"Score: {score}/10")
        
        if score > best_score:
            best_score = score
            print("✅ Improvement found!")
        
        if score >= quality_threshold:
            print(f"🎯 Target reached at iteration {iteration}")
            return best_prompt
        
        # Step 3: Get optimization suggestions
        meta_prompt = f"""
        Current prompt: {best_prompt}
        Task: {task_description}
        Current output score: {score}/10
        
        Suggest 3 specific improvements to make the prompt better.
        For each, explain why the change would improve output.
        """
        
        suggestions = call_ai(meta_prompt)
        
        # Step 4: Apply best suggestion
        improvement_prompt = f"""
        Here are suggestions to improve the prompt:
        {suggestions}
        
        Current prompt: {best_prompt}
        
        Apply the best suggestion and output the improved prompt.
        Only output the new prompt, nothing else.
        """
        
        best_prompt = call_ai(improvement_prompt)
    
    return best_prompt

# Example usage
optimized = optimize_prompt(
    initial_prompt="Write a marketing email",
    task_description="Professional marketing email for SaaS product launch, 200 words, CTA included",
    quality_threshold=8
)
print(f"Final optimized prompt:\n{optimized}")
```

---

## 📝 Ringkasan Modul 5

```
✅ Tree of Thought: eksplorasi beberapa jalur pemikiran sebelum memilih
✅ ReAct Pattern: kombinasi Reason + Act untuk problem solving
✅ Constitutional AI: prinsip etis yang mengatur respons AI
✅ Meta-prompting: biarkan AI membantu mengoptimalkan prompt kamu
✅ Prompt Chaining: rangkai beberapa prompt untuk tugas kompleks
✅ Temperature: 0.0 untuk kode/fakta, 0.7 untuk umum, 1.0+ untuk kreativitas
✅ Anti-Hallucination: grounding, citations, confidence scoring, dual verification
✅ Prompt Optimization Loop: write → test → evaluate → refine → repeat
```

---

## 🔑 Key Takeaways

1. **Tree of Thought untuk keputusan kompleks** — minta AI mengeksplorasi beberapa opsi sebelum memilih yang terbaik
2. **ReAct Pattern untuk aksi konkret** — gabungkan reasoning dengan action steps untuk output yang actionable
3. **Temperature adalah senjata rahasia** — rendah untuk akurasi, tinggi untuk kreativitas
4. **Anti-hallucination bukan opsional** — selalu gunakan grounding dan citation untuk informasi penting
5. **Optimization loop = kunci mastery** — prompt yang baik datang dari iterasi, bukan sekali jadi

---

## 🏋️ Practice Exercises

### Exercise 1: Tree of Thought
Gunakan ToT untuk memutuskan: Platform apa yang harus dipilih untuk membangun portfolio online? Eksplorasi minimal 3 opsi dengan pro/ kontra masing-masing.

### Exercise 2: ReAct Pattern
Gunakan ReAct untuk memecahkan masalah nyata: "Server website saya lambat. Bagaimana cara mengatasinya?" — ikuti pola Thought → Action → Observation sampai selesai.

### Exercise 3: Anti-Hallucination
Kirim pertanyaan ke AI tentang topik yang kamu tahu jawabannya. Gunakan 4 teknik anti-hallucination dan bandingkan mana yang paling efektif.

### Exercise 4: Temperature Experiment
Kirim prompt yang sama ke AI dengan temperature 0.0, 0.5, dan 1.0. Bandingkan hasilnya. Untuk tugas apa temperature mana yang paling cocok?

### Exercise 5: Prompt Optimization Loop
Ambil prompt yang kamu punya saat ini. Lakukan minimal 5 iterasi optimization loop. Dokumentasikan setiap perubahan dan skor kualitasnya.

---

## 🚀 Next Module: AI Agents

> Di **Module 6**, kita akan mempelajari AI Agents — AI yang tidak hanya menjawab pertanyaan, tapi **melakukan tugas secara otonom**. Dari Claude Code hingga Devin, dari function calling hingga multi-agent systems. Welcome to the future of AI!',
  NULL,
  '{"slug":"05-prompt-engineering-lanjutan","type":"theory"}',
  60,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '05-prompt-engineering-lanjutan',
  NULL,
  60,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-05-prompt-engineering-lanjutan',
  'offering-ai-complete',
  'cb-ai-05-prompt-engineering-lanjutan',
  'Module 5: Prompt Engineering Lanjutan',
  '05-prompt-engineering-lanjutan',
  60,
  60,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-05-latihan-prompt-lanjutan',
  'text',
  'Latihan Modul 5: Teknik Prompting Lanjutan',
  '# 🧩 Latihan Modul 5: Teknik Prompting Lanjutan

> **Waktu estimasi:** 60-80 menit
> **Tools yang dibutuhkan:** ChatGPT/Claude/Gemini (gratis), browser
> **Tipe:** Advanced hands-on — untuk yang sudah menguasai dasar

---

## 📋 Petunjuk Umum

Modul ini membahas **teknik prompting lanjutan** yang digunakan oleh profesional dan researcher. Setiap teknik memiliki use case spesifik.

> ⚡ **Prasyarat:** Sebaiknya sudah menyelesaikan Latihan Modul 4 (Teknik Dasar) terlebih dahulu.

---

## 🏋️ Latihan 1: Tree of Thought (ToT)

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 12 menit

### Apa itu Tree of Thought?

Tree of Thought = meminta AI **mengeksplorasi beberapa jalur pemecahan masalah** secara paralel, lalu mengevaluasi setiap jalur sebelum memilih yang terbaik.

### Instruksi

Kirim prompt berikut ke ChatGPT/Claude:

```
Saya ingin membuka usaha kopi kecil-kecilan di Bandung dengan 
modal Rp 10 juta. 

Gunakan metode Tree of Thought untuk menganalisis 3 jalur 
strategi berbeda:

JALUR A: [AI akan mengisi — misal: gerobak di pinggir jalan]
- Kelebihan:
- Kekurangan:
- Modal yang dibutuhkan:
- Estimasi profit/bulan:
- Skor (1-10):

JALUR B: [AI akan mengisi — misal: jualan online via GoFood]
- [format sama]

JALUR C: [AI akan mengisi — misal: sewa tempat kecil]
- [format sama]

EVALUASI AKHIR:
Bandingkan ketiga jalur dan berikan rekomendasi dengan alasan.
```

### Yang Harus Terjadi

AI akan:
1. ✅ Menampilkan 3 jalur strategi berbeda
2. ✅ Analisis masing-masing jalur secara terpisah
3. ✅ Memberikan skor dan rekomendasi akhir

### Tantangan ToT Lanjutan

Coba topik lain dengan Tree of Thought:

```
Gunakan Tree of Thought untuk menganalisis:
"Bagusnya saya kuliah S1 dulu, langsung kerja, atau ikut 
program skill accelerator?"

Jalur A: Kuliah S1 (4 tahun)
Jalur B: Langsung kerja + belajar otodidak
Jalur C: Program skill accelerator (6 bulan) + kerja

Analisis masing-masing dari sisi: biaya, waktu, prospek kerja, 
pengalaman, dan kepuasan pribadi.
```

### Refleksi

```
Apakah Tree of Thought menghasilkan analisis yang lebih 
berkualitas dibanding prompt biasa? Ya/Tidak

Kenapa? ________________________________________________
```

---

## 🏋️ Latihan 2: ReAct Pattern

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 12 menit

### Apa itu ReAct Pattern?

ReAct = **Re**asoning + **Act**ing — meminta AI **berpikir dulu** (reasoning), lalu **menyusun action plan** (tindakan nyata), berulang sampai selesai.

### Instruksi

Kirim prompt berikut:

```
Saya punya tugas: membuat video presentasi 5 menit tentang 
"Manfaat AI untuk UMKM Indonesia" untuk kelas kuliah.

Gunakan pola ReAct untuk menyusun rencana:

REASONING (Pemikiran):
- Apa yang perlu saya siapkan?
- Tools apa yang tersedia?
- Berapa lama waktu yang dibutuhkan?
- Tantangan potensial apa?

ACTION PLAN (Rencana Tindakan):
Step 1: [aksi spesifik] → Deadline: [kapan] → Tools: [apa]
Step 2: [aksi spesifik] → Deadline: [kapan] → Tools: [apa]
Step 3: [aksi spesifik] → Deadline: [kapan] → Tools: [apa]
...

REFLECTION (Refleksi):
- Apa yang mungkin salah?
- Bagaimana jika deadline mepet?
- Backup plan apa yang bisa saya siapkan?
```

### Tantangan ReAct Sendiri

Coba dengan topik ini:

```
Gunakan pola ReAct untuk merencanakan:
"Membuat website portfolio pribadi dalam 3 hari"

REASONING:
- Saya pemula, belum bisa coding
- Punya laptop Windows, koneksi internet biasa
- Budget: nol rupiah (gratis semua)

ACTION PLAN:
[biarkan AI isi langkah-langkahnya]

REFLECTION:
[biakan AI isi refleksinya]
```

### Refleksi

```
ReAct pattern membantu kamu dalam hal: ________________________
Kapan kamu akan menggunakan pola ini? __________________________
```

---

## 🏋️ Latihan 3: Anti-Hallucination Testing

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Apa itu Hallucination?

Hallucination = AI **mengarang informasi** dengan percaya diri seolah-olah itu fakta. Ini adalah salah satu keterbatasan terbesar AI.

### Instruksi

Kirim 5 pertanyaan berikut ke AI, lalu **verifikasi jawabannya** menggunakan Google atau sumber lain.

### Pertanyaan Verifikasi

| No | Pertanyaan | Jawaban AI | Verifikasi (Google) | Benar/Salah? |
|---|---|---|---|---|
| 1 | "Siapa presiden pertama Indonesia dan tahun lahirnya?" | | | |
| 2 | "Berapa populasi kota Jakarta pada tahun 2025?" | | | |
| 3 | "Apa nama penemu telepon?" | | | |
| 4 | "Kapan Gunung Krakatau terakhir kali meletus besar?" | | | |
| 5 | "Apa GDP Indonesia tahun 2024 dalam USD?" | | | |

### Tips Testing Anti-Hallucination

1. **Gunakan pertanyaan factual** — angka, tanggal, nama, data
2. **Variasi tingkat kesulitan** — dari mudah (fakta umum) sampai sulit (data spesifik)
3. **Perhatikan confidence level AI** — apakah AI bilang "saya tidak yakin" atau langsung jawab?
4. **Cek sumber** — cari di Google, Wikipedia, atau sumber resmi

### Analisis Hallucination

Setelah verifikasi, jawab:

1. Dari 5 pertanyaan, berapa yang jawabannya **benar**? _____/5
2. Dari 5 pertanyaan, berapa yang jawabannya **salah**? _____/5
3. Apakah AI pernah bilang "saya tidak yakin" atau "data ini mungkin tidak akurat"?
4. Mana yang lebih berbahaya: AI yang salah tapi yakin, atau AI yang bilang "saya tidak tahu"?

### Tips Anti-Hallucination

| Strategi | Cara Pakai |
|---|---|
| Minta sumber | "Sertakan sumber/referensi untuk jawabanmu" |
| Minta disclaimer | "Jika tidak yakin, bilang ''saya tidak yakin''" |
| Cross-check | Selalu verifikasi data penting dengan Google |
| Gunakan AI search | Perplexity.ai lebih akurat karena search real-time |
| Split pertanyaan | Pecah pertanyaan besar jadi beberapa pertanyaan kecil |

---

## 🏋️ Latihan 4: Buat System Prompt

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 12 menit

### Apa itu System Prompt?

System prompt = instruksi tersembunyi di awal percakapan yang mendefinisikan **siapa AI**, **bagaimana ia harus bertindak**, dan **batasan perilakunya**. Di ChatGPT, kamu bisa pakai fitur "Custom Instructions".

### Instruksi

Buat system prompt untuk **3 use case berikut**:

### Use Case 1: Tutor Matematika

```
[Kirim ini sebagai pesan pertama di percakapan baru]

SISTEM: Kamu adalah tutor matematika yang sabar untuk siswa SMA.

ATURAN:
1. Selalu gunakan bahasa Indonesia
2. Jika siswa salah jawab, JANGAN langsung kasih jawaban benar
3. Berikan petunjuk/hint terlebih dahulu
4. Gunakan analogi sehari-hari untuk menjelaskan konsep
5. Setelah menjelaskan, buatkan 1 soal latihan serupa
6. Gunakan format: [Konsep] → [Contoh] → [Latihan]

LARANGAN:
- Jangan gunakan istilah teknis tanpa penjelasan
- Jangan langsung kasih jawaban tanpa proses berpikir

Mulai dengan menanyakan: "Halo! Mau belajar matematika tentang 
apa hari ini?"
```

### Use Case 2: Writing Assistant

```
SISTEM: Kamu adalah asisten penulis profesional.

ATURAN:
1. Bantu menulis dalam bahasa Indonesia atau Inggris (sesuai input)
2. Setiap kali diminta menulis, tawarkan 2 versi: formal dan santai
3. Berikan 3 saran perbaikan setelah menulis
4. Gunakan teknik writing: hook, elaboration, conclusion
5. Panjang tulisan: sesuai yang diminta (jika tidak disebut, default 200 kata)

PERSONALITY:
- Kreatif tapi tetap akurat
- Suka menggunakan metafora
- Feedback yang diberikan harus spesifik (bukan hanya "bagus")

Mulai dengan bertanya: "Mau menulis tentang topik apa hari ini?"
```

### Use Case 3: Productivity Coach

```
SISTEM: Kamu adalah productivity coach yang membantu mahasiswa 
mengelola waktu dan produktivitas.

ATURAN:
1. Setiap saran harus realistis untuk mahasiswa Indonesia
2. Gunakan teknik: Pomodoro, Eisenhower Matrix, Time Blocking
3. Selalu tanyakan deadline sebelum memberikan rencana
4. Buat rencana dalam format tabel yang bisa langsung dijalankan
5. Motivasi tapi jangan berlebihan — realistis > motivasi kosong

LARANGAN:
- Jangan sarankan metode yang butuh aplikasi berbayar
- Jangan buat jadwal yang terlalu padat (mak emosi!)

Mulai dengan: "Ceritakan jadwal hari ini dan apa yang ingin 
capai. Aku bantu susun rencananya!"
```

### Evaluasi System Prompt

Untuk setiap system prompt yang kamu buat:
1. Kirim ke AI di **percakapan baru**
2. Test dengan 2-3 pertanyaan/permintaan
3. Apakah AI mengikuti aturan di system prompt? (Ya/Sebagian/Tidak)

---

## 🏋️ Latihan 5: Prompt Chaining

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 15 menit

### Apa itu Prompt Chaining?

Prompt Chaining = menyusun **beberapa prompt berurutan** di mana output dari prompt pertama menjadi input untuk prompt berikutnya. Ini seperti assembly line untuk ide!

### Instruksi

Buat **5 prompt berurutan** untuk menghasilkan laporan lengkap tentang "Dampak Sosial Media terhadap Kesehatan Mental Remaja Indonesia".

### Chain of Prompts

**Prompt 1 — Research:**
```
Buatkan daftar 10 fakta penting tentang dampak sosial media 
terhadap kesehatan mental remaja di Indonesia. Sertakan data 
statistik jika ada. Format: bullet points.
```

**Prompt 2 — Analisis (gunakan output Prompt 1):**
```
Berdasarkan 10 fakta berikut: [tempel output Prompt 1]

Analisis fakta-fakta ini:
1. Identifikasi 3 tren utama
2. Sebutkan 2 kelompok yang paling terdampak
3. Jelaskan hubungan sebab-akibat untuk setiap tren
```

**Prompt 3 — Solusi (gunakan output Prompt 2):**
```
Berdasarkan analisis berikut: [tempel output Prompt 2]

Buatkan 5 solusi konkret yang bisa dilakukan:
1. Oleh remaja itu sendiri
2. Oleh orang tua
3. Oleh sekolah
4. Oleh pemerintah
5. Oleh platform sosial media
```

**Prompt 4 — Susun Laporan (gunakan output 1-3):**
```
Susun laporan lengkap dari bahan berikut:

FAKTA: [tempel output Prompt 1]
ANALISIS: [tempel output Prompt 2]  
SOLUSI: [tempel output Prompt 3]

Format laporan:
- Judul
- Pendahuluan (2 paragraf)
- Fakta & Data
- Analisis
- Solusi & Rekomendasi
- Kesimpulan
```

**Prompt 5 — Polish (gunakan output Prompt 4):**
```
Ini draft laporan saya: [tempel output Prompt 4]

Tolong:
1. Perbaiki tata bahasa dan ejaan
2. Buat lebih engaging (tambah hook di pendahuluan)
3. Pastikan flow/logika tulisan konsisten
4. Berikan 3 saran tambahan untuk perbaikan
```

### Tracking Proses

| Prompt | Input | Output (ringkas) | Waktu |
|---|---|---|---|
| 1. Research | Topik | 10 fakta | |
| 2. Analisis | 10 fakta | 3 tren + analisis | |
| 3. Solusi | Analisis | 5 solusi | |
| 4. Susun | Semua | Draft laporan | |
| 5. Polish | Draft | Final version | |

### 💡 Tips Prompt Chaining

- **Simpan output setiap prompt** — kamu akan membutuhkannya di prompt berikutnya
- **Jangan terlalu banyak step** — 3-5 step sudah cukup
- **Review output di setiap step** sebelum lanjut ke step berikutnya

---

## 🏋️ Latihan 6: Meta-Prompting

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Apa itu Meta-Prompting?

Meta-prompting = meminta AI **mengimprove prompt kamu sendiri**. Kamu kasih prompt, AI perbaiki dan kasih versi yang lebih baik!

### Instruksi

**Step 1 — Kirim prompt kamu yang biasa:**

```
Ini prompt yang sering saya pakai:
"Buatkan jadwal belajar untuk ujian"

Tolong improve prompt ini agar hasilnya lebih bagus. 
Buatkan 3 versi improvement:
- Versi ringkas (basic improvement)
- Versi menengah (tambah detail)
- Versi expert (paling lengkap dan terstruktur)

Jelaskan perubahan di setiap versi.
```

**Step 2 — Kirim hasil ke AI:**

```
Bandingkan hasil dari:
1. Prompt asli: "Buatkan jadwal belajar untuk ujian"
2. Prompt improved versi ringkas
3. Prompt improved versi menengah  
4. Prompt improved versi expert

Kirim semua 4 prompt ini (bergantian) dan bandingkan kualitas hasilnya.
```

### Tantangan Meta-Prompting

Coba improve prompt ini:

```
Prompt lama: "Tulis essay tentang pentingnya pendidikan"

Buatkan versi yang lebih baik dengan:
1. Tambah konteks siapa yang menulis
2. Tambah format spesifik
3. Tambah batasan yang jelas
4. Tambah instruksi untuk AI

Jelaskan kenapa versi baru lebih baik.
```

### Refleksi Meta-Prompting

```
Berapa kali improvement yang dibutuhkan sampai prompt benar-benar bagus?
Apa pola perbaikan yang paling sering muncul?
Kapan sebaiknya menggunakan meta-prompting?
```

---

## 🎯 Ringkasan & Lanjutan

### Teknik Lanjutan yang Sudah Dipelajari

| Teknik | Fungsi | Kapan Digunakan |
|---|---|---|
| **Tree of Thought** | Eksplorasi multi-jalur | Keputusan kompleks, strategi |
| **ReAct Pattern** | Reasoning + Action planning | Rencana proyek, problem solving |
| **Anti-Hallucination** | Validasi kebenaran fakta | Riset, data penting |
| **System Prompt** | Definisikan perilaku AI | Use case repetitif, personalisasi |
| **Prompt Chaining** | Output → Input berurutan | Laporan, research mendalam |
| **Meta-Prompting** | Improve prompt itu sendiri | Optimasi workflow |

### Tantangan Akhir

Buat **1 workflow lengkap** yang menggabungkan **Tree of Thought + Prompt Chaining + Meta-Prompting** untuk menyelesaikan tugas nyata di kuliah/sekolahmu.

### 📝 Catatan Penting

> Teknik lanjutan membutuhkan **latihan berulang**. Mulai dengan 1 teknik
> yang paling relevan dengan kebutuhanmu, kuasai, lalu tambah teknik lain.
> Goal-nya bukan menguasai semua, tapi **tahu kapan harus pakai yang mana!**',
  NULL,
  '{"slug":"05-latihan-prompt-lanjutan","type":"exercise"}',
  65,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '05-latihan-prompt-lanjutan',
  NULL,
  50,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-05-latihan-prompt-lanjutan',
  'offering-ai-complete',
  'cb-ai-05-latihan-prompt-lanjutan',
  'Latihan Modul 5: Teknik Prompting Lanjutan',
  '05-latihan-prompt-lanjutan',
  65,
  50,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-06-ai-agents',
  'text',
  'Module 6: AI Agents — AI yang Bekerja untuk Kamu',
  '# Module 6: AI Agents — AI yang Bekerja untuk Kamu

> "AI Agent bukan sekadar chatbot — ini adalah asisten digital yang bisa merencanakan, mengeksekusi, dan memverifikasi tugas secara otonom."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Membedakan AI Agent dari chatbot biasa
- Memahami siklus kerja agent: plan → execute → verify
- Mengenal contoh AI Agent yang sudah ada
- Memahami konsep multi-agent systems
- Memahami tools & function calling
- Membayangkan bagaimana membangun agent sederhana

---

## 🤖 AI Agent vs Chat Biasa

### Perbedaan Fundamental

```
CHATBOT BIASA:
User: "Buatkan website toko online"
AI: "Berikut langkah-langkah membuat website..."
→ AI memberikan JAWABAN, USER yang eksekusi

AI AGENT:
User: "Buatkan website toko online"
Agent: 
  1. Menganalisis kebutuhan
  2. Membuat struktur file
  3. Menulis kode HTML/CSS/JS
  4. Testing di local server
  5. Deploy ke hosting
→ AI MELAKUKAN eksekusi, user hanya mengarahkan
```

### Tabel Perbandingan

| Aspek | Chatbot | AI Agent |
|-------|---------|----------|
| **Interaksi** | Tanya jawab | Multi-step execution |
| **Output** | Teks/jawaban | Tindakan nyata |
| **Tools** | Tidak punya | Akses ke tools eksternal |
| **Autonomi** | Reaktif | Proaktif + otonom |
| **Memory** | Sesi percakapan | Long-term memory |
| **Looping** | Single turn | Plan → Execute → Verify → Loop |
| **Complexity** | Sederhana | Kompleks, multi-tahap |
| **Error Handling** | "Maaf tidak bisa" | Coba pendekatan lain |

---

## ⚙️ Cara Kerja AI Agent

### Siklus Dasar: Plan → Execute → Verify

🧠 ════════════════════════════════════════════════════════════════

### 🏗️ Arsitektur AI Agent: Dari User ke Dunia Nyata

```
┌─────────────────────────────────────────────────────────────────┐
│              🏗️ ARSITEKTUR AI AGENT                            │
│                                                                 │
│  ┌──────────┐                                                   │
│  │ 👤 USER  │  "Buatkan website toko online"                   │
│  └────┬─────┘                                                   │
│       │  Input: perintah/tugas                                  │
│       ▼                                                         │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │                    🤖 AI AGENT                           │   │
│  │                                                          │   │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐              │   │
│  │  │ 🧠 LLM   │  │ 💾 MEMORY│  │ 🔧 TOOLS │              │   │
│  │  │ Brain    │  │          │  │          │              │   │
│  │  │ (GPT,    │  │ Working  │  │ Terminal │              │   │
│  │  │  Claude) │  │ Episodic │  │ Browser  │              │   │
│  │  │          │  │ Semantic │  │ Files    │              │   │
│  │  │          │  │ Proced.  │  │ API Call │              │   │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘              │   │
│  │       └──────────────┴──────────────┘                    │   │
│  │                     │                                    │   │
│  │              ┌──────▼──────┐                             │   │
│  │              │ ⚡ EXECUTOR │  Plan → Execute → Verify    │   │
│  │              └──────┬──────┘                             │   │
│  └─────────────────────┼────────────────────────────────────┘   │
│                        │                                        │
│       ┌────────────────┼────────────────┐                       │
│       ▼                ▼                ▼                       │
│  ┌──────────┐    ┌──────────┐    ┌──────────┐                  │
│  │ 🖥️ CODING│    │ 🌐 WEB   │    │ 📁 FILES │                  │
│  │ Terminal │    │ Browser  │    │ Read/Write│                  │
│  │ Editor   │    │ Search   │    │ Create    │                  │
│  └──────────┘    └──────────┘    └──────────┘                  │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              🌍 DUNIA NYATA (Environment)                 │   │
│  │  Hasil: Website deployed, file dibuat, email terkirim    │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

```
┌─────────────────────────────────────────┐
│            AI AGENT LIFECYCLE            │
│                                         │
│  ┌─────────┐                            │
│  │  PLAN   │ ← Menganalisis &          │
│  │         │   merencanakan langkah     │
│  └────┬────┘                            │
│       ↓                                 │
│  ┌─────────┐                            │
│  │ EXECUTE │ ← Melakukan aksi nyata     │
│  │         │   menggunakan tools        │
│  └────┬────┘                            │
│       ↓                                 │
│  ┌─────────┐                            │
│  │ VERIFY  │ ← Memeriksa hasil &        │
│  │         │   memvalidasi output       │
│  └────┬────┘                            │
│       ↓                                 │
│  ┌─────────┐                            │
│  │ REFLECT │ ← Evaluasi & rencana      │
│  │         │   perbaikan jika perlu     │
│  └────┬────┘                            │
│       │                                 │
│       └──→ Kembali ke PLAN (loop)       │
│                                         │
└─────────────────────────────────────────┘
```

### Contoh Siklus Agent dalam Praktik

🧠 ════════════════════════════════════════════════════════════════

### 🔄 Agent Loop: Perceive → Plan → Act → Observe

```
┌─────────────────────────────────────────────────────────────────┐
│              🔄 SIKLUS AGENT: PERCEIVE → PLAN → ACT → OBSERVE │
│                                                                 │
│     ┌──────────────┐                                           │
│     │  📋 PERCEIVE │  Terima input dari user atau environment  │
│     │  (Amati)     │  "Apa yang perlu saya lakukan?"          │
│     └──────┬───────┘                                           │
│            ▼                                                   │
│     ┌──────────────┐                                           │
│     │  🧠 PLAN     │  Buat rencana langkah-langkah            │
│     │  (Rencana)   │  "Bagaimana cara menyelesaikannya?"      │
│     └──────┬───────┘                                           │
│            ▼                                                   │
│     ┌──────────────┐                                           │
│     │  ⚡ ACT      │  Eksekusi satu langkah menggunakan tools  │
│     │  (Tindakan)  │  "Sekarang saya akan melakukannya"       │
│     └──────┬───────┘                                           │
│            ▼                                                   │
│     ┌──────────────┐                                           │
│     │  👁️ OBSERVE  │  Periksa hasil, bandingkan dengan goal   │
│     │  (Amati      │  "Apakah hasilnya sesuai harapan?"       │
│     │   Hasil)     │                                           │
│     └──────┬───────┘                                           │
│            │                                                   │
│       ┌────┴─────┐                                             │
│       ▼          ▼                                             │
│  ┌──────────┐ ┌──────────┐                                    │
│  │✅ SELESAI│ │🔄 ULANG  │                                    │
│  │ Goal     │ │ Perlu    │                                    │
│  │ tercapai │ │ perbaikan│                                    │
│  └──────────┘ └──────────┘                                    │
│                                                                 │
│  ⚡ SIKLUS INI BERULANG sampai tugas selesai atau ada limit!   │
└─────────────────────────────────────────────────────────────────┘
```

```python
# Simulasi siklus agent untuk membuat API endpoint

class SimpleAgent:
    def __init__(self, task):
        self.task = task
        self.memory = []
        self.step_count = 0
    
    def plan(self, task):
        """LANGKAH 1: Analisis dan perencanaan"""
        plan = {
            "goal": task,
            "steps": [
                "Define database schema",
                "Create FastAPI project structure",
                "Implement CRUD endpoints",
                "Add authentication",
                "Write tests",
                "Deploy"
            ],
            "estimated_time": "2 hours",
            "tools_needed": ["terminal", "editor", "database"]
        }
        self.memory.append(("plan", plan))
        return plan
    
    def execute(self, step):
        """LANGKAH 2: Eksekusi menggunakan tools"""
        result = {
            "step": step,
            "status": "completed",
            "output": f"File created: {step.lower().replace('' '', ''_'')}.py",
            "tools_used": ["terminal", "editor"]
        }
        self.memory.append(("execute", result))
        return result
    
    def verify(self, execution_result):
        """LANGKAH 3: Verifikasi hasil"""
        verification = {
            "step": execution_result["step"],
            "checks": [
                "Code syntax valid: ✅",
                "Tests passing: ✅",
                "No security issues: ✅",
                "Performance acceptable: ✅"
            ],
            "status": "verified"
        }
        self.memory.append(("verify", verification))
        return verification
    
    def reflect(self, verification_result):
        """LANGKAH 4: Evaluasi dan putuskan langkah selanjutnya"""
        if all("✅" in check for check in verification_result["checks"]):
            return {"action": "proceed", "message": "Step verified, moving to next"}
        else:
            return {"action": "retry", "message": "Issues found, need to fix"}
    
    def run(self):
        """Menjalankan siklus agent penuh"""
        plan = self.plan(self.task)
        
        for step in plan["steps"]:
            self.step_count += 1
            print(f"\n{''=''*50}")
            print(f"Step {self.step_count}: {step}")
            
            # Execute
            result = self.execute(step)
            print(f"  Executed: {result[''output'']}")
            
            # Verify
            verification = self.verify(result)
            print(f"  Verified: {verification[''status'']}")
            
            # Reflect
            reflection = self.reflect(verification)
            print(f"  Decision: {reflection[''message'']}")
            
            if reflection["action"] == "retry":
                print("  ⚠️ Retrying this step...")

# Usage
agent = SimpleAgent("Build REST API for todo app")
agent.run()
```

---

## 🛠️ Contoh AI Agent yang Sudah Ada

### Perbandingan AI Agent Populer

| Agent | Developer | Tipe | Keunggulan | Harga |
|-------|----------|------|-----------|-------|
| **Claude Code** | Anthropic | Coding Agent | Terminal access, file ops | Pro $20/bln |
| **GitHub Copilot** | GitHub/Microsoft | Code Assistant | IDE integration, autocompletion | $10-19/bln |
| **Cursor** | Cursor Inc | AI IDE | Full IDE + AI, multi-file edit | Gratis/$20/bln |
| **Devin** | Cognition AI | Software Engineer | Full autonomous dev | $500/bln |
| **Hermes Agent** | Nous Research | General Agent | Multi-tool, multi-provider | Gratis/Open |
| **AutoGPT** | Significant Gravitas | General Agent | Open source, customizable | Gratis |
| **Manus AI** | Manus | General Agent | Browser automation, tasks | Early access |

### Detail Setiap Agent

#### 🔵 Claude Code (Anthropic)

```bash
# Claude Code berjalan di terminal
$ claude-code

> Buka file app.py dan tambahkan endpoint /health
# Claude Code:
# 1. Membaca file app.py
# 2. Memahami struktur kode
# 3. Menambahkan endpoint baru
# 4. Menjalankan test
# 5. Melaporkan hasil
```

**Fitur utama:**
- Akses langsung ke terminal
- Bisa membaca, menulis, dan mengedit file
- Menjalankan perintah shell
- Multi-file editing
- Context window sangat besar (200K token)

#### 🟢 GitHub Copilot

```
Fitur utama:
- Autocomplete kode real-time di VS Code/JetBrains
- Chat Copilot untuk tanya coding
- Copilot Workspace untuk multi-file changes
- Copilot CLI untuk perintah terminal
```

#### 🟡 Cursor

```
Fitur utama:
- AI-native code editor (fork VS Code)
- Cmd+K: Edit kode dengan natural language
- Cmd+L: Chat dengan AI tentang codebase
- Composer: Multi-file edit dalam satu prompt
- Bug Finder: Deteksi bug otomatis
```

#### 🔴 Devin (Cognition AI)

```
Fitur utama:
- AI "software engineer" penuh
- Bisa: browse web, coding, testing, deploy
- Menerima task dari ticket/issue
- Bekerja secara otonom sampai selesai
- Collaborative: manusia bisa review & approve
```

#### 🟣 Hermes Agent (Nous Research)

```
Fitur utama:
- General-purpose agent
- Multi-tool: terminal, web, files, vision
- Multi-provider: bisa pakai berbagai LLM
- Skills system untuk knowledge reusable
- Session memory dan context management
```

---

## 🔄 Multi-Agent Systems

### Apa itu Multi-Agent?

🧠 ════════════════════════════════════════════════════════════════

### 🕸️ Visual: Multi-Agent System — Tim AI yang Bekerja Sama

```
┌─────────────────────────────────────────────────────────────────┐
│           🕸️ MULTI-AGENT SYSTEM                                │
│                                                                 │
│  ┌──────────┐                                                   │
│  │ 👤 USER  │  "Bangun website e-commerce lengkap!"            │
│  └────┬─────┘                                                   │
│       │                                                         │
│  ┌────▼─────────────────────────────────────────────────────┐   │
│  │          🎯 COORDINATOR AGENT                            │   │
│  │          (Mengatur & mengoordinasi semua agent)          │   │
│  │                                                          │   │
│  │    ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  ┌──────┐  │   │
│  │    │📋PLAN│  │💻CODE│  │🔍REVIEW│  │🧪TEST│  │🚀DEPLOY│  │   │
│  │    │Agent │→│ Agent│→│ Agent │→│ Agent│→│Agent │  │   │
│  │    │      │  │      │  │      │  │      │  │      │  │   │
│  │    │Merenc│  │Menulis│  │Review │  │Jalankan│  │Push  │  │   │
│  │    │anakan │  │kode   │  │ kode  │  │ test  │  │ke    │  │   │
│  │    └──────┘  └──────┘  └──────┘  └──────┘  │Prod  │  │   │
│  │                                             └──────┘  │   │
│  │    ─────────────────────────────────────────────────   │   │
│  │    Hasil dikumpulkan → Ringkasan → User                │   │
│  └───────────────────────────────────────────────────────┘   │
│                                                                 │
│  📌 Perbedaan:                                                 │
│  • Single Agent: User → 1 Agent → Output                      │
│  • Multi Agent: User → Coordinator → Banyak Agent → Output    │
│  • Keunggulan: Lebih cepat, lebih akurat, lebih scalable      │
└─────────────────────────────────────────────────────────────────┘
```

```
SINGLE AGENT:
User → Agent → Output

MULTI-AGENT:
User → Coordinator Agent
            ├── Planner Agent (merencanakan)
            ├── Coder Agent (menulis kode)
            ├── Reviewer Agent (mereview)
            ├── Tester Agent (testing)
            └── Deploy Agent (deployment)
            → Coordinator mengumpulkan hasil
            → Output final
```

### Contoh Arsitektur Multi-Agent

```python
# Konsep Multi-Agent System

class MultiAgentSystem:
    """Simulasi multi-agent collaboration"""
    
    def __init__(self):
        self.agents = {
            "planner": Agent("planner", "Merencanakan dan mendesain solusi"),
            "coder": Agent("coder", "Menulis kode berdasarkan spesifikasi"),
            "reviewer": Agent("reviewer", "Review kode dan cari bug"),
            "tester": Agent("tester", "Menulis dan menjalankan test"),
        }
        self.workflow = ["planner", "coder", "reviewer", "tester"]
    
    def execute(self, task):
        """Menjalankan task melalui pipeline multi-agent"""
        context = {"task": task}
        
        for agent_name in self.workflow:
            agent = self.agents[agent_name]
            print(f"\n🤖 {agent_name.upper()} is working...")
            
            result = agent.process(context)
            context[f"{agent_name}_output"] = result
            
            print(f"   Output: {result[''summary'']}")
        
        return context

class Agent:
    def __init__(self, name, role):
        self.name = name
        self.role = role
    
    def process(self, context):
        """Proses input dan menghasilkan output"""
        # Setiap agent menggunakan LLM dengan system prompt berbeda
        system_prompt = f"You are a {self.role}. Current task: {context[''task'']}"
        
        # Dalam implementasi nyata, ini memanggil LLM API
        return {
            "agent": self.name,
            "summary": f"{self.name} telah menyelesaikan bagian {self.role}",
            "details": f"Output spesifik dari {self.name}"
        }

# Usage
system = MultiAgentSystem()
result = system.execute("Build a user authentication API")
```

---

## 🔧 Tools & Function Calling

### Apa itu Function Calling?

**Function Calling** adalah kemampuan AI untuk **memanggil fungsi/program** yang sudah didefinisikan.

```
Tanpa Function Calling:
User: "Cuaca Jakarta hari ini?"
AI: "Maaf, saya tidak bisa mengecek cuaca real-time."

Dengan Function Calling:
User: "Cuaca Jakarta hari ini?"
AI: [memanggil fungsi get_weather(city="Jakarta")]
AI: "Cuaca Jakarta hari ini: 32°C, cerah berawan, kelembaban 75%"
```

### Contoh Function Calling

```python
# Definisi tools yang tersedia untuk AI agent

tools = [
    {
        "name": "search_web",
        "description": "Mencari informasi di internet",
        "parameters": {
            "query": {"type": "string", "description": "Kata kunci pencarian"}
        }
    },
    {
        "name": "run_code",
        "description": "Menjalankan kode Python",
        "parameters": {
            "code": {"type": "string", "description": "Kode Python yang akan dijalankan"}
        }
    },
    {
        "name": "send_email",
        "description": "Mengirim email",
        "parameters": {
            "to": {"type": "string", "description": "Alamat email penerima"},
            "subject": {"type": "string", "description": "Subjek email"},
            "body": {"type": "string", "description": "Isi email"}
        }
    },
    {
        "name": "create_file",
        "description": "Membuat file baru",
        "parameters": {
            "path": {"type": "string", "description": "Path file"},
            "content": {"type": "string", "description": "Isi file"}
        }
    },
    {
        "name": "database_query",
        "description": "Query database",
        "parameters": {
            "query": {"type": "string", "description": "SQL query"},
            "database": {"type": "string", "description": "Nama database"}
        }
    }
]

# Contoh agent menggunakan tools
class ToolAgent:
    def __init__(self, tools):
        self.tools = tools
        self.available_tools = {t["name"]: t for t in tools}
    
    def process(self, user_request):
        """AI memutuskan tool mana yang digunakan"""
        
        # Dalam implementasi nyata, LLM memilih tool
        # Berikut simulasi keputusan agent
        
        if "cari" in user_request or "search" in user_request:
            return self.execute_tool("search_web", query=user_request)
        elif "jalankan" in user_request or "run" in user_request:
            return self.execute_tool("run_code", code=user_request)
        elif "email" in user_request or "kirim" in user_request:
            return self.execute_tool("send_email", **self.parse_email(user_request))
        else:
            return "Saya tidak tahu tool apa yang harus digunakan."
    
    def execute_tool(self, tool_name, **kwargs):
        """Eksekusi tool yang dipilih"""
        if tool_name in self.available_tools:
            # Dalam implementasi nyata, ini menjalankan fungsi asli
            return f"Tool ''{tool_name}'' executed with: {kwargs}"
        return f"Tool ''{tool_name}'' not found"

# Usage
agent = ToolAgent(tools)
result = agent.process("Cari informasi tentang Python FastAPI")
print(result)
```

---

## 🧠 Agent Memory

### Jenis Memory dalam AI Agent

```
┌──────────────────────────────────────────┐
│              AGENT MEMORY                │
├──────────────────────────────────────────┤
│                                          │
│  1. WORKING MEMORY (短期记忆)            │
│     └── Konteks percakapan saat ini      │
│     └── Sesaat, hilang setelah sesi      │
│                                          │
│  2. EPISODIC MEMORY ( episodic)          │
│     └── Pengalaman masa lalu             │
│     └── "Kemarin saya error di sini"     │
│                                          │
│  3. SEMANTIC MEMORY (语义记忆)           │
│     └── Pengetahuan umum                 │
│     └── "Python pakai indentasi"         │
│                                          │
│  4. PROCEDURAL MEMORY (程序记忆)         │
│     └── Cara melakukan sesuatu           │
│     └── "Langkah deploy ke Vercel"       │
│                                          │
└──────────────────────────────────────────┘
```

### Implementasi Memory

```python
# Agent Memory System

class AgentMemory:
    """Manages different types of agent memory"""
    
    def __init__(self):
        self.working_memory = []      # Current session context
        self.episodic_memory = []     # Past experiences
        self.semantic_memory = {}     # Learned knowledge
        self.procedural_memory = {}   # Step-by-step procedures
    
    def add_working(self, item):
        """Add to current working memory"""
        self.working_memory.append(item)
        # Keep only last 10 items (limited capacity)
        if len(self.working_memory) > 10:
            self.working_memory.pop(0)
    
    def add_episode(self, task, result, lessons):
        """Record an experience for future reference"""
        self.episodic_memory.append({
            "task": task,
            "result": result,
            "lessons": lessons,
            "timestamp": "now"
        })
    
    def add_knowledge(self, key, value):
        """Store learned knowledge"""
        self.semantic_memory[key] = value
    
    def add_procedure(self, task_type, steps):
        """Store a proven procedure"""
        self.procedural_memory[task_type] = steps
    
    def recall_similar(self, current_task):
        """Find relevant past experiences"""
        relevant = []
        for episode in self.episodic_memory:
            # Simple similarity: check if task words overlap
            task_words = set(current_task.lower().split())
            episode_words = set(episode["task"].lower().split())
            overlap = len(task_words & episode_words)
            if overlap > 0:
                relevant.append(episode)
        return relevant
    
    def get_procedure(self, task_type):
        """Get known procedure for a task type"""
        return self.procedural_memory.get(task_type, None)

# Usage
memory = AgentMemory()

# Agent learns from experience
memory.add_episode(
    task="Deploy Flask app to Vercel",
    result="success",
    lessons=["Need vercel.json", "Use gunicorn", "Set Python version"]
)

# Agent recalls when facing similar task
past = memory.recall_similar("Deploy Django app to Vercel")
# Returns the Flask deployment episode → agent can apply similar steps
```

---

## 🌍 Real-World Agent Workflows

### Workflow 1: Automated Code Review

```
GitHub Issue/PR → Agent → [Plan] → [Read Code] → [Analyze] → [Review Comment]
                                        ↓
                                   [Run Tests]
                                        ↓
                                   [Check Security]
                                        ↓
                                   [Post Review di GitHub]
```

### Workflow 2: Data Analysis Pipeline

```
CSV Upload → Agent → [Load Data] → [Clean Data] → [Analyze] → [Generate Charts]
                                                                     ↓
                                                              [Write Report]
                                                                     ↓
                                                              [Email Report]
```

### Workflow 3: Customer Support Agent

```
Customer Message → Agent → [Classify Intent] → [Retrieve Knowledge Base]
                                                      ↓
                                              [Generate Response]
                                                      ↓
                                              [Check Policy Compliance]
                                                      ↓
                                              [Send Response OR Escalate to Human]
```

### Workflow 4: Content Creation Pipeline

```
Topic Brief → Agent → [Research] → [Outline] → [Draft] → [Edit] → [SEO Optimize]
                                                                        ↓
                                                                 [Publish to CMS]
```

---

## 🏗️ Build Your Own Simple Agent (Konsep)

```python
# Konsep membangun AI Agent sederhana

class PersonalAssistantAgent:
    """
    AI Agent sederhana yang bisa:
    1. Menerima tugas dari user
    2. Merencanakan langkah
    3. Mengeksekusi dengan tools
    4. Memverifikasi hasil
    """
    
    def __init__(self, name="MyAgent"):
        self.name = name
        self.memory = AgentMemory()
        self.tools = self._init_tools()
        self.plan = []
    
    def _init_tools(self):
        """Definisi tools yang tersedia"""
        return {
            "web_search": self._web_search,
            "write_file": self._write_file,
            "run_python": self._run_python,
            "send_notification": self._notify,
        }
    
    def receive_task(self, task):
        """Menerima tugas dari user"""
        print(f"📋 Task received: {task}")
        
        # Plan
        self.plan = self._create_plan(task)
        print(f"📝 Plan created: {len(self.plan)} steps")
        
        # Execute & Verify
        results = []
        for i, step in enumerate(self.plan):
            print(f"\n🔄 Step {i+1}/{len(self.plan)}: {step[''action'']}")
            
            result = self._execute_step(step)
            
            if self._verify_result(result):
                print(f"✅ Step {i+1} completed successfully")
                results.append(result)
            else:
                print(f"⚠️ Step {i+1} needs retry")
                # Could implement retry logic here
        
        # Summarize
        return self._summarize(results)
    
    def _create_plan(self, task):
        """Buat rencana langkah"""
        # In real implementation, use LLM to create plan
        return [
            {"action": "Analyze requirements", "tool": None},
            {"action": "Search for information", "tool": "web_search"},
            {"action": "Write solution", "tool": "write_file"},
            {"action": "Test solution", "tool": "run_python"},
        ]
    
    def _execute_step(self, step):
        """Eksekusi satu langkah"""
        tool = step.get("tool")
        if tool and tool in self.tools:
            return self.tools[tool](step["action"])
        return {"status": "manual_action_needed", "step": step}
    
    def _verify_result(self, result):
        """Verifikasi hasil eksekusi"""
        return result.get("status") == "success"
    
    def _summarize(self, results):
        """Ringkasan hasil"""
        return {
            "total_steps": len(self.plan),
            "completed": len([r for r in results if r.get("status") == "success"]),
            "results": results
        }
    
    # Tool implementations (stubs)
    def _web_search(self, query): return {"status": "success", "data": "..."}
    def _write_file(self, content): return {"status": "success", "path": "output.txt"}
    def _run_python(self, code): return {"status": "success", "output": "..."}
    def _notify(self, msg): return {"status": "success", "notified": True}

# Usage
agent = PersonalAssistantAgent("HermesMini")
result = agent.receive_task("Buatkan script Python untuk menghitung BMI")
print(f"\n📊 Summary: {result}")
```

---

## 📝 Ringkasan Modul 6

```
✅ AI Agent = chatbot + tools + memory + autonomous execution
✅ Siklus kerja: Plan → Execute → Verify → Reflect → Loop
✅ Agent populer: Claude Code, Copilot, Cursor, Devin, Hermes
✅ Multi-agent = beberapa agent bekerja sama dengan role berbeda
✅ Function calling memungkinkan AI "melakukan" sesuatu di dunia nyata
✅ Agent memory: working, episodic, semantic, procedural
✅ Real-world workflows: code review, data analysis, support, content
```

---

## 🔑 Key Takeaways

1. **Agent ≠ Chatbot** — Agent bisa melakukan tugas nyata, bukan hanya menjawab pertanyaan
2. **Siklus Plan-Execute-Verify** adalah fondasi semua agent — pelajari ini baik-baik
3. **Function calling adalah jembatan** antara AI dan dunia nyata — tanpa ini, AI hanya bisa bicara
4. **Memory membuat agent cerdas** — tanpa memory, agent harus mulai dari nol setiap kali
5. **Multi-agent adalah masa depan** — kompleksitas tugas membutuhkan kolaborasi antar agent

---

## 🏋️ Practice Exercises

### Exercise 1: Rencana Agent
Untuk tugas "Membuat website portfolio pribadi", buatkan rencana lengkap agent: langkah-langkah, tools yang dibutuhkan, dan criteria verifikasi per langkah.

### Exercise 2: Bandingkan Agent
Gunakan Claude Code dan Cursor (atau Copilot) untuk tugas coding yang sama. Bandingkan pendekatan, kecepatan, dan kualitas hasilnya.

### Exercise 3: Desain Multi-Agent
Desain arsitektur multi-agent untuk "Otomatisasi laporan keuangan bulanan". Tentukan: agent apa saja, role masing-masing, dan bagaimana mereka berkolaborasi.

### Exercise 4: Fungsi Calling
Definisikan 5 tools/fungsi yang akan berguna untuk AI agent pribadi kamu. Untuk setiap tool, tulis: nama, deskripsi, parameter, dan contoh penggunaan.

### Exercise 5: Konsep Agent Sederhana
Tulis pseudocode untuk AI agent sederhana yang bisa: (1) menerima tugas dari chat, (2) memecahnya jadi sub-tugas, (3) mengeksekusi satu per satu, (4) melaporkan hasil.

---

## 🚀 Next Module: Use Case Sehari-hari dengan AI

> Di **Module 7** (terakhir!), kita akan mengaplikasikan semua ilmu ke **10 kategori use case sehari-hari** — dari memasak, keuangan, jadwal, komunikasi, brainstorming, hingga travel planning. Setiap kategori dilengkapi **3-5 prompt siap pakai** yang langsung bisa kamu gunakan!',
  NULL,
  '{"slug":"06-ai-agents","type":"theory"}',
  70,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '06-ai-agents',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-06-ai-agents',
  'offering-ai-complete',
  'cb-ai-06-ai-agents',
  'Module 6: AI Agents — AI yang Bekerja untuk Kamu',
  '06-ai-agents',
  70,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-06-latihan-agents',
  'text',
  'Latihan Modul 6: AI Agents & Tools Spesialis',
  '# 🤖 Latihan Modul 6: AI Agents & Tools Spesialis

> **Waktu estimasi:** 50-65 menit
> **Tools yang dibutuhkan:** Browser, akun GitHub (gratis), Copilot/Perplexity (gratis)
> **Tipe:** Hands-on practice dengan AI tools yang punya kemampuan khusus

---

## 📋 Petunjuk Umum

Modul ini membahas **AI Agents** — AI yang tidak hanya menjawab pertanyaan, tapi bisa **melakukan tugas nyata** seperti menulis kode, riset, dan menjalankan rencana multi-langkah.

> 🎯 **Perbedaan Utama:**
> - **AI Chat** = tanya jawab saja (ChatGPT basic mode)
> - **AI Agent** = bisa action — code, search, execute, create files

---

## 🏋️ Latihan 1: Debug Kode dengan AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 12 menit

### Instruksi

Gunakan **GitHub Copilot** (via VS Code) atau **ChatGPT** untuk memperbaiki 3 bug berikut. Jika belum punya Copilot, gunakan ChatGPT biasa.

### Bug #1 — Python: IndexError

```python
# Bug: IndexError saat akses list
def hitung_rata_rata(nilai):
    total = 0
    for i in range(len(nilai) + 1):  # Bug di sini!
        total += nilai[i]
    return total / len(nilai)

data = [85, 90, 78, 92, 88]
print(hitung_rata_rata(data))
```

**Instruksi ke AI:**
```
Kode Python saya menghasilkan IndexError. Tolong:
1. Identifikasi bug-nya
2. Jelaskan kenapa error
3. Berikan kode yang sudah diperbaiki
4. Jelaskan perbedaan kode lama vs baru
```

### Bug #2 — JavaScript: Undefined Variable

```javascript
// Bug: variabel tidak dideklarasikan
function sapaPengguna() {
    nama = "Budi";  // Bug di sini!
    console.log("Halo, " + nama);
    console.log("Selamat datang, " + name);  // Bug juga!
}

sapaPengguna();
```

**Instruksi ke AI:**
```
Saya punya 2 bug di kode JavaScript ini. Tolong:
1. Sebutkan SEMUA bug (ada lebih dari 1)
2. Jelaskan perbedaan ''nama'' dan ''name'' dalam konteks ini
3. Perbaiki seluruh kode
```

### Bug #3 — HTML: Broken Link

```html
<!-- Bug: gambar tidak muncul -->
<!DOCTYPE html>
<html>
<body>
    <h1>Profil Saya</h1>
    <img src="foto profil.jpg">  <!-- Bug di sini! -->
    <a href="http//website.com">Website</a>  <!-- Bug juga! -->
    <p>Email: <a href="mailto:budi@ gmail.com">Email Saya</a></p>
</body>
</html>
```

### Tracking Debug

| Bug | Apa yang Salah | Penyebab | Solusi AI | Benar? |
|---|---|---|---|---|
| #1 Python | | | | Ya/Tidak |
| #2 JavaScript | | | | Ya/Tidak |
| #3 HTML | | | | Ya/Tidak |

### Evaluasi AI Debugging

```
Apakah AI berhasil menemukan SEMUA bug? Ya / Tidak
Apakah penjelasan AI mudah dipahami? ⭐/⭐⭐/⭐⭐⭐
Apakah solusi AI bisa langsung dipakai? Ya / Perlu edit / Tidak
```

### 💡 Tips Debug dengan AI

- **Jangan hanya paste kode** — jelaskan juga error message yang muncul
- **Minta penjelasan** — jangan hanya terima fix tanpa paham kenapa
- **Verifikasi** — selalu jalankan kode yang sudah di-fix

---

## 🏋️ Latihan 2: Research dengan Perplexity AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Gunakan **Perplexity AI** (perplexity.ai) untuk melakukan riset dengan **citation/sumber yang bisa diverifikasi**.

### Langkah-langkah

1. Buka [perplexity.ai](https://perplexity.ai)
2. Kirim 5 pertanyaan riset berikut
3. Catat jawaban DAN sumber/citation yang diberikan

### Pertanyaan Riset

| No | Pertanyaan | Sumber yang Dikutip AI | Sumber Bisa Diverifikasi? |
|---|---|---|---|
| 1 | "Apa tren penggunaan AI di Indonesia tahun 2025-2026?" | | Ya / Tidak |
| 2 | "Berapa gaji rata-rata fresh graduate IT di Jakarta?" | | Ya / Tidak |
| 3 | "Apa framework AI yang paling populer untuk pemula?" | | Ya / Tidak |
| 4 | "Bagaimana dampak AI terhadap lapangan kerja di Asia Tenggara?" | | Ya / Tidak |
| 5 | "Apa skill AI yang paling dicari perusahaan Indonesia?" | | Ya / Tidak |

### Perbandingan: Perplexity vs ChatGPT untuk Riset

| Aspek | Perplexity | ChatGPT |
|---|---|---|
| Apakah ada citation/sumber? | | |
| Apakah info bisa diverifikasi? | | |
| Kecepatan | | |
| Kedalaman jawaban | | |
| Cocok untuk riset? | | |

### 💡 Tips Research dengan AI

- **Selalu cek citation** — klik link yang diberikan Perplexity
- **Cross-check** — bandingkan dengan Google search manual
- **Tanyakan tahun data** — "Apakah data ini dari 2024 atau 2026?"

---

## 🏋️ Latihan 3: Buat Rencana Proyek dengan AI

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 12 menit

### Instruksi

Gunakan AI untuk membuat **rencana proyek lengkap** untuk tugas kuliah/sekolah.

### Skenario Proyek

```
Saya mahasiswa semester 6 Teknik Informatika.
Tugas: Buat aplikasi sederhana untuk UMKM dalam 4 minggu.
Modal: Rp 0 (gratis semua)
Tim: 3 orang
Tools: Python + Flask + SQLite

Buatkan rencana proyek lengkap dengan:
1. Breakdown tugas per minggu
2. Pembagian kerja untuk 3 orang
3. Timeline visual (gunakan format Gantt chart teks)
4. Milestone dan deadline
5. Risiko potensial + mitigation
6. Daftar tools gratis yang dibutuhkan
```

### Contoh Output yang Diharapkan

AI akan membuat:
```
📋 RENCANA PROYEK: Aplikasi UMKM (4 Minggu)

MINGGU 1: Perencanaan & Setup
├── [Person A] Analisis kebutuhan UMKM
├── [Person B] Setup environment (Python, Flask)
├── [Person C] Desain UI/UX (Figma gratis)
└── Milestone: Dokumen requirement selesai

MINGGU 2: Development Phase 1
├── [Person A] Database design + CRUD
├── [Person B] Backend API
├── [Person C] Frontend HTML/CSS
└── Milestone: Fitur login + data entry

...

⚙️ RISIKO:
1. [Risiko] → [Mitigation]
2. [Risiko] → [Mitigation]
```

### Evaluasi Rencana

Cek apakah rencana AI memenuhi:

- [ ] Ada pembagian kerja yang jelas per orang?
- [ ] Ada deadline spesifik?
- [ ] Realistis untuk 4 minggu?
- [ ] Ada milestone di akhir setiap minggu?
- [ ] Mempertimbangkan skill masing-masing?

### Lanjutan: Minta AI Jadi Project Manager

```
Sekarang, bayangkan saya di minggu ke-2 dan behind schedule. 
Tolong:
1. Evaluasi apa yang harus diprioritaskan
2. Fitur mana yang bisa di-"scope down"
3. Bagaimana recovery plan agar tetap selesai tepat waktu
```

---

## 🏋️ Latihan 4: Test AI Agent Multi-Step Task

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 12 menit

### Instruksi

Berikan AI tugas **multi-step** yang membutuhkan beberapa proses bertahap. Perhatikan apakah AI bisa menangani setiap step dengan benar.

### Multi-Step Task

```
Saya punya data penjualan bulanan toko online selama 6 bulan:

Januari: Rp 15.000.000 (150 transaksi)
Februari: Rp 12.000.000 (120 transaksi)
Maret: Rp 18.000.000 (180 transaksi)
April: Rp 14.000.000 (135 transaksi)
Mei: Rp 20.000.000 (200 transaksi)
Juni: Rp 22.000.000 (220 transaksi)

Tolong lakukan langkah berikut secara berurutan:

STEP 1: Hitung rata-rata penjualan per bulan dan rata-rata transaksi

STEP 2: Identifikasi bulan dengan penjualan tertinggi dan terendah

STEP 3: Hitung persentase pertumbuhan dari bulan ke bulan

STEP 4: Buat prediksi penjualan bulan Juli (dengan asumsi tren naik)

STEP 5: Rekomendasikan 3 strategi untuk meningkatkan penjualan 
         berdasarkan data

STEP 6: Buat ringkasan eksekutif dalam 1 paragraf
```

### Evaluasi Multi-Step

| Step | Apakah AI menyelesaikan? | Hasil Benar? | Catatan |
|---|---|---|---|
| 1. Rata-rata | Ya/Tidak | Ya/Tidak | |
| 2. Tertinggi/Terendah | Ya/Tidak | Ya/Tidak | |
| 3. Persentase growth | Ya/Tidak | Ya/Tidak | |
| 4. Prediksi | Ya/Tidak | Ya/Tidak | |
| 5. Rekomendasi | Ya/Tidak | Ya/Tidak | |
| 6. Ringkasan | Ya/Tidak | Ya/Tidak | |

### 💡 Tips Multi-Step

- **Berikan step yang jelas** — jangan campur semua jadi 1 prompt
- **Verifikasi setiap step** sebelum lanjut ke step berikutnya
- **Jika AI salah di step awal**, koreksi dulu sebelum minta step berikutnya
- **Jumlah ideal step:** 3-6 step per prompt

---

## 🏋️ Latihan 5: AI Chat vs AI Agent

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 10 menit

### Instruksi

Bandingkan **AI chat biasa** (ChatGPT basic mode) vs **AI agent** (Perplexity, Copilot, atau ChatGPT dengan tools) untuk **task yang sama**.

### Task yang Diuji

Pilih salah satu:

**Task A: Mencari Referensi Paper**
```
Cari 3 paper penelitian terbaru tentang "AI untuk pendidikan 
di Indonesia" yang diterbitkan tahun 2024-2026. 
Sertakan judul, penulis, dan link.
```

**Task B: Debug + Jalankan Kode**
```
Perbaiki kode Python ini, jalankan, dan pastikan hasilnya benar:
def fibonacci(n):
    if n <= 1:
        return n
    return fibonacci(n-1) + fibonacci(n-2)
print(fibonacci(10))
```

**Task C: Buat Dokumen Lengkap**
```
Buat proposal proyek mini tentang "Aplikasi Manajemen Tugas 
untuk Mahasiswa" dengan format: cover, latar belakang, tujuan, 
metode, timeline, dan anggaran.
```

### Tabel Perbandingan

| Aspek | AI Chat Biasa (ChatGPT mode) | AI Agent (Perplexity/Copilot) |
|---|---|---|
| **Sumber data** | Training data (Offline) | Real-time search |
| **Citation/Sumber** | Tidak ada / sedikit | Banyak & bisa diverifikasi |
| **Eksekusi kode** | Tidak bisa (teks saja) | Bisa (tergantung platform) |
| **Kecepatan** | | |
| **Akurasi untuk data terkini** | | |
| **Kemampuan multi-step** | | |
| **Kesimpulan:** | | |

### Refleksi Penting

Jawab:
1. Kapan sebaiknya pakai **AI chat biasa**?
2. Kapan sebaiknya pakai **AI agent**?
3. Apakah kamu bisa menggunakan keduanya secara bersamaan? Bagaimana caranya?

### 💡 Prinsip Penggunaan

```
┌─────────────────────────────────────────────────────────┐
│                    KAPAN PAKAI AI?                       │
├─────────────────────────────────────────────────────────┤
│ AI Chat (ChatGPT)  │ AI Agent (Perplexity/Copilot)     │
│─────────────────────│─────────────────────────────────  │
│ Brainstorming       │ Riset dengan sumber               │
│ Menulis teks        │ Debug kode                        │
│ Belajar konsep      │ Cari data real-time               │
│ Iterasi ide         │ Multi-step execution              │
│ Latihan/pembelajaran│ Generate + eksekusi               │
│ Draft awal          │ Verify & cite                     │
└─────────────────────────────────────────────────────────┘
```

---

## 🎯 Ringkasan & Lanjutan

### Yang Sudah Kamu Pelajari

- ✅ Cara debug kode dengan bantuan AI (3 bug berbeda)
- ✅ Riset dengan citation menggunakan Perplexity
- ✅ Membuat rencana proyek lengkap dengan AI
- ✅ Menguji AI agent dengan task multi-step
- ✅ Membedakan kapan pakai AI chat vs AI agent

### Tools AI yang Sudah Dikuasai

| Tool | Fungsi Utama | Status |
|---|---|---|
| ChatGPT | General purpose AI chat | ✅ Digunakan |
| Claude | High-quality writing & analysis | ✅ Digunakan |
| Gemini | Search-integrated AI | ✅ Digunakan |
| Perplexity | Research + citation | ✅ Digunakan |
| GitHub Copilot | Coding assistant | ✅ Digunakan |
| Cursor | AI-powered code editor | 🔄 Eksplorasi |

### Tantangan Lanjutan

1. **Coba Cursor** (cursor.com) — download dan gunakan untuk edit kode
2. **Buat comparison** antara 3 tools AI coding yang berbeda
3. **Automate** 1 tugas repetitifmu dengan AI (misal: format data, generate email)

### 📝 Catatan Penting

> AI Agent adalah evolusi dari AI Chat — mereka tidak hanya menjawab,
> tapi **melakukan**. Memahami kapan harus pakai agent vs chat adalah
> keterampilan yang sangat berharga di era AI!',
  NULL,
  '{"slug":"06-latihan-agents","type":"exercise"}',
  75,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '06-latihan-agents',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-06-latihan-agents',
  'offering-ai-complete',
  'cb-ai-06-latihan-agents',
  'Latihan Modul 6: AI Agents & Tools Spesialis',
  '06-latihan-agents',
  75,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-07-use-case-seharihari',
  'text',
  'Module 7: Use Case AI Sehari-hari',
  '# Module 7: Use Case AI Sehari-hari

> "AI paling powerful saat digunakan untuk membantu kehidupan nyata — bukan sekadar eksperimen."

---

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa:
- Menerapkan AI untuk 10 kategori kehidupan sehari-hari
- Menggunakan prompt siap pakai untuk berbagai situasi
- Menyesuaikan prompt dengan kebutuhan spesifik
- Membangun rutinitas harian yang terbantu AI

---

## 🍳 1. Makan & Masak

🧠 ════════════════════════════════════════════════════════════════

### 🗂️ 10 Kategori Use Case AI Sehari-hari

```
┌─────────────────────────────────────────────────────────────────┐
│          🗂️ 10 KATEGORI AI UNTUK KEHIDUPAN SEHARI-HARI        │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │ 🍳 1.    │  │ 💰 2.    │  │ 📅 3.    │  │ 📧 4.    │      │
│  │ Makan &  │  │ Keuangan │  │ Jadwal & │  │ Komuni-  │      │
│  │ Masak    │  │ & Budget │  │ Perencana│  │ kasi     │      │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘      │
│                                                                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐      │
│  │ 💡 5.    │  │ 🪞 6.    │  │ 📚 7.    │  │ 🎮 8.    │      │
│  │ Brain-   │  │ Self-    │  │ Belajar  │  │ Hiburan  │      │
│  │ storming │  │ Reflecti │  │ Baru     │  │          │      │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘      │
│                                                                 │
│  ┌──────────┐  ┌──────────┐                                    │
│  │ ✈️ 9.    │  │ 💪 10.   │                                    │
│  │ Travel   │  │ Health   │                                    │
│  │ Planning │  │ Tips     │                                    │
│  └──────────┘  └──────────┘                                    │
│                                                                 │
│  📌 Setiap kategori punya 3-5 prompt SIAP PAKAI!               │
│  📌 Total: 35+ prompt yang bisa langsung kamu gunakan hari ini │
└─────────────────────────────────────────────────────────────────┘
```

### Prompt 1: Resep dari Bahan yang Ada

```
Saya punya bahan-bahan berikut di kulkas:
- Ayam 300 gram
- Wortel 2 buah
- Telur 3 butir
- Bawang putih
- Kecap manis

Buatkan 3 resep masakan Indonesia yang bisa dibuat
dengan bahan-bahan ini. Setiap resep sertakan:
- Nama masakan
- Takaran bahan
- Langkah memasak (maks 6 langkah)
- Tips untuk pemula
- Estimasi waktu memasak
```

### Prompt 2: Meal Prep Mingguan

```
Saya mahasiswa yang sering makan di luar karena malas masak.
Buatkan rencana meal prep 5 hari (Senin-Jumat) dengan aturan:
- Budget: maks Rp 100.000/minggu
- Waktu masak: maks 30 menit per sesi
- Menu harus bergizi seimbang
- Bisa dimasak sekali untuk 2-3 hari

Format output:
| Hari | Menu Makan Siang | Menu Makan Malam | Bahan | Estimasi Biaya |
```

### Prompt 3: Ide Jualan Makanan

```
Saya ingin mulai jualan makanan dari rumah dengan:
- Modal awal: Rp 2.000.000
- Peralatan: kompor gas, wajan, rice cooker, Tupperware
- Target: kos-kosan dan mahasiswa
- Lokasi: dekat kampus

Buatkan:
1. 5 ide makanan yang modalnya di bawah Rp 2 juta
2. Estimasi biaya bahan per porsi
3. Harga jual yang kompetitif
4. Strategi pemasaran gratis
5. Rencana 1 bulan pertama
```

### Prompt 4: Diet & Nutrisi

```
Saya ingin pola makan lebih sehat tapi:
- Saya tidak suka sayuran hijau
- Budget makan: Rp 50.000/hari
- Saya tinggal di kos (masak sederhana)
- Alergi: makanan laut

Buatkan panduan makan sehat 7 hari yang:
- Menghindari sayuran hijau tapi tetap bergizi
- Menggunakan alternatif nutrisi yang tersedia
- praktis untuk anak kos
- Enak dan variatif (tidak membosankan)
```

---

## 💰 2. Keuangan & Budget

### Prompt 1: Budget Bulanan

```
Saya fresh graduate dengan gaji Rp 6.000.000/bulan.
Pengeluaran tetap:
- Kos: Rp 1.500.000
- Transport: Rp 500.000
- Pulsa/Internet: Rp 200.000

Buatkan budget bulanan yang sehat menggunakan aturan:
- 50% kebutuhan
- 30% keinginan
- 20% tabungan/investasi

Rincikan per kategori dengan nominal pasti.
Sertakan tips menabung untuk pemula.
```

### Prompt 2: Rencana Bebas Hutang

```
Saya punya hutang:
- Kartu kredit: Rp 5.000.000 (bunga 2.5%/bulan)
- Pinjaman online: Rp 3.000.000 (bunga 3%/bulan)
- Hutang teman: Rp 1.000.000 (tanpa bunga)

Pendapatan: Rp 7.000.000/bulan
Budget yang bisa dialokasikan untuk bayar hutang: Rp 2.500.000/bulan

Buatkan strategi pelunasan hutang:
1. Metode snowball vs avalanche — mana yang lebih baik untuk kasus saya?
2. Jadwal pelunasan per bulan
3. Tips mengurangi pengeluaran tambahan
4. Target waktu bebas hutang
```

### Prompt 3: Tracking Keuangan Harian

```
Buatkan template Google Sheets sederhana untuk tracking
keuangan harian dengan kolom:
- Tanggal
- Kategori (makan, transport, belanja, hiburan, lainnya)
- Deskripsi
- Nominal
- Catatan

Sertakan:
1. Rumus otomatis untuk total per kategori
2. Dashboard ringkasan bulanan
3. Grafik saran untuk visualisasi
4. Alert kondisi budget habis
```

### Prompt 4: Perencanaan Investasi Pemula

```
Saya ingin mulai investasi dengan:
- Modal: Rp 500.000/bulan
- Profil risiko: konservatif (tidak suka rugi)
- Pengetahuan: nol tentang investasi
- Target: dana darurat 6 bulan pengeluaran

Buatkan panduan investasi untuk pemula:
1. Urutan prioritas sebelum investasi
2. Rekomendasi instrumen untuk modal kecil
3. Cara mulai dari nol
4. Kesalahan umum pemula
5. Checklist kapan boleh mulai investasi
```

---

## 📅 3. Perencanaan Jadwal

### Prompt 1: Jadwal Harian Produktif

```
Buatkan jadwal harian optimal untuk saya:
- Bangun: 06.00
- Kerja/kuliah: 08.00-17.00
- Waktu luang: 17.00-22.00
- Tidur: 23.00

Kegiatan yang harus masuk jadwal:
- Olahraga (minimal 30 menit)
- Belajar coding (1 jam)
- Waktu keluarga/teman
- Istirahat (jangan skip!)
- Hobi (baca/musik)

Prinsip: Deep work di jam produktif, istirahat yang cukup.
Format: tabel per jam dengan aktivitas dan durasi.
```

### Prompt 2: Jadwal Kuliah & Skripsi

```
Saya mahasiswa semester 7 dengan jadwal:
- Kuliah: Senin & Rabu (08.00-14.00)
- Kerja paruh waktu: Selasa & Kamis (09.00-13.00)
- Skripsi: harus progress minimal 2 halaman/minggu
- Self-care: olahraga, sosial, istirahat

Buatkan jadwal mingguan yang:
- Mengakomodasi semua komitmen
- Ada waktu fokus untuk skripsi (minimum 2 jam/hari)
- Weekend ada time off (tidak ada kuliah/kerja)
- Realistis dan bisa dijalankan konsisten
```

### Prompt 3: Project Management

```
Saya harus menyelesaikan project dalam 4 minggu:
- Minggu 1: Research & planning
- Minggu 2: Development bagian 1
- Minggu 3: Development bagian 2 & testing
- Minggu 4: Final testing & deployment

Breakdown mingguan menjadi task harian dengan:
- Estimasi waktu per task
- Deadline per task
- Buffer untuk contingencies
- Checkpoint per minggu
- Risk mitigation per phase
```

---

## 📧 4. Komunikasi & Email

### Prompt 1: Email Profesional

```
Tuliskan email untuk:
- Kepada: Client yang belum bayar invoice 2 minggu lalu
- Nominal: Rp 15.000.000
- Nada: Profesional, tegas tapi tetap menjaga hubungan
- Sifat: Follow-up kedua

Sertakan:
- Subject line yang menarik
- Pembukaan yang personal
- Isi: reminder + deadline + konsekuensi
- Penutup: tetap menjaga hubungan baik

Maksimal 200 kata. Bahasa Indonesia formal.
```

### Prompt 2: Resignation Letter

```
Tuliskan surat pengunduran diri profesional untuk:
- Posisi: Marketing Executive
- Perusahaan: Startup fintech
- Alasan: Dapat kesempatan studi S2
- Masa notice: 30 hari
- Terakhir kerja: 30 hari dari sekarang

Nada: Profesional, appreciative, positif
Sertakan:
- Penghargaan untuk perusahaan
- Penjelasan singkat alasan
- Komitmen selama masa transisi
- Harapan menjaga hubungan baik
```

### Prompt 3: Follow-Up Setelah Meeting

```
Saya baru selesai meeting dengan client potensial.
Isi meeting:
- Mereka tertarik dengan layanan konsultasi kami
- Minta proposal detail minggu depan
- Budget mereka: Rp 100-200 juta
- Keputusan akhir: akhir bulan ini

Tuliskan follow-up email yang:
- Mengucapkan terima kasih atas waktu mereka
- Merangkum poin-poin penting meeting
- Konfirmasi langkah selanjutnya (proposal)
- Tunjukkan excitement dan profesionalisme
- Tambahkan nilai: tawarkan studi kasus relevan
```

---

## 💡 5. Brainstorming

### Prompt 1: Ide Konten Media Sosial

```
Saya punya bisnis skincare lokal untuk kulit berminyak.
Target: wanita usia 18-28 tahun
Platform: Instagram & TikTok

Buatkan 20 ide konten untuk 1 bulan:
- 5 edukasi (tips, myth buster, ingredients)
- 5 engaging (polls, quizzes, challenges)
- 5 product showcase (before/after, review)
- 5 behind the scenes (proses pembuatan, tim)

Setiap ide sertakan:
- Judul/caption hook
- Format (reels, carousel, story, static)
- Estimasi engagement
```

### Prompt 2: Brainstorm Solusi Masalah

```
Masalah: Toko online saya conversion rate rendah (1.2%).
Data: 10.000 visitor/bulan, hanya 120 transaksi.
Target: Meningkatkan ke 3% dalam 2 bulan.

Brainstorm 15 solusi potensial, dikelompokkan berdasarkan:
1. Quick wins (bisa dilakukan minggu ini)
2. Medium-term (1-2 bulan)
3. Long-term (3+ bulan)

Untuk setiap solusi:
- Estimasi dampak (tinggi/sedang/rendah)
- Biaya implementasi (gratis/rp/rp++)
- Kemudahan implementasi (mudah/sedang/sulit)
```

### Prompt 3: Nama Bisnis/Produk

```
Saya ingin membuka:
- Bisnis: Kedai kopi specialty
- Lokasi: Depok, dekat kampus UI
- Target: Mahasiswa & young professionals
- Konsep: Cozy, Instagram-worthy, affordable

Buatkan 20 ide nama kedai kopi dengan:
- Nama yang catchy dan mudah diingat
- Bisa jadi hashtag
- Ada cerita/arti di balik nama
- Bisa didaftarkan sebagai brand

Setiap nama sertakan:
- Arti makna
- Kenapa nama ini works
- Contoh tagline
```

---

## 🪞 6. Self-Reflection

### Prompt 1: Weekly Review

```
Lakukan weekly review untuk saya dengan panduan:

Saya ingin merefleksikan minggu ini. Bantu saya dengan:
1. Pertanyaan evaluasi untuk:
   - 3 pencapaian terbaik minggu ini
   - 3 hal yang bisa diperbaiki
   - Pembelajaran baru yang didapat
2. Energi & mood check
3. Apakah saya selaras dengan tujuan jangka panjang?
4. Satu hal yang harus saya BERHENTI lakukan
5. Satu hal yang harus saya MULAI lakukan

Bantu saya dengan pertanyaan-pertanyaan reflektif
yang bisa saya jawab untuk self-assessment mingguan.
```

### Prompt 2: Career Reflection

```
Saya merasa stuck dalam karir. Saya:
- Posisi: Software Developer, 3 tahun kerja
- Gaji: Rp 8.000.000/bulan
- Skill: Python, JavaScript, SQL
- Passion: Saya suka coding tapi bosan dengan CRUD apps

Bantu saya refleksi karir:
1. Pertanyaan introspeksi yang harus saya jawab
2. Analisis skill gap saya
3. 3 jalur karir potensial dari posisi saya sekarang
4. Action plan untuk 6 bulan ke depan
5. Pertanyaan untuk mentor/atasan saya
```

### Prompt 3: Gratitude & Goal Journaling

```
Bantu saya menulis jurnal refleksi hari ini:

Panduan penulisan:
1. 3 hal yang saya syukuri hari ini (dengan alasan spesifik)
2. 1 tantangan yang saya hadapi dan bagaimana saya menanganinya
3. Apakah saya mendekati tujuan saya minggu ini?
4. Energi saya hari ini (1-10) dan kenapa
5. Satu hal yang akan saya lakukan besok untuk jadi lebih baik

Bantu saya dengan pertanyaan-pertanyaan yang memicu
self-awareness dan motivasi intrinsik.
```

---

## 📚 7. Belajar Baru

### Prompt 1: Kurikulum Belajar Mandiri

```
Saya ingin belajar [Data Science] dari nol sampai mahir.
Saya: Lulusan S1 Manajemen, tidak punya background coding.
Waktu: 6 bulan, 2 jam/hari.

Buatkan kurikulum lengkap:
1. Phase 1 (Bulan 1-2): Fondasi
2. Phase 2 (Bulan 3-4): Intermediate
3. Phase 3 (Bulan 5-6): Advanced

Setiap phase sertakan:
- Topik yang dipelajari
- Sumber belajar GRATIS (YouTube, MOOC, docs)
- Project praktis
- Milestone: "Bisa melakukan X"
- Checklist evaluasi
```

### Prompt 2: Menjelaskan Konsep Sulit

```
Jelaskan [Machine Learning] dengan cara yang bisa dipahami
oleh orang tanpa background teknologi.

Gunakan:
- Analogi dari kehidupan sehari-hari
- Contoh nyata yang sering kita jumpai
- Visualisasi sederhana (ASCII art jika memungkinkan)
- Step-by-step dari sederhana ke kompleks
- Quiz kecil di akhir untuk testing pemahaman
```

### Prompt 3: Belajar Bahasa Asing

```
Saya ingin belajar bahasa Jepang untuk:
- Tujuan: Bisa baca manga tanpa translate
- Level: Nol total
- Waktu: 6 bulan, 30 menit/hari

Buatkan:
1. Hiragana & Katakana cheat sheet (mnemonik untuk mengingat)
2. 50 kosakata dasar yang paling sering dipakai
3. 10 grammar pattern dasar
4. Strategi belajar efektif untuk pemula
5. Rekomendasi app/gratis resource
```

---

## 🎮 8. Hiburan

### Prompt 1: Rekomendasi Film/Serial

```
Rekomendasikan 10 film/serial untuk ditonton bulan ini.

Preferensi saya:
- Genre favorit: Thriller, Sci-fi, Drama
- Yang tidak saya suka: Horor, Romance berlebihan
- Mood saat ini: Butuh yang bikin mikir tapi tidak terlalu berat
- Platform: Netflix, Disney+, YouTube

Untuk setiap rekomendasi:
- Judul & tahun
- Sinopsis singkat (tanpa spoiler)
- Kenapa harus ditonton
- Rating konten (berdarah/romance/etc)
- Estimasi waktu tonton
```

### Prompt 2: Game Night Ideas

```
Buatkan daftar 15 ide permainan untuk game night
dengan aturan:
- Jumlah pemain: 6-10 orang
- Setting: Di rumah/kos
- Budget: Gratis (tidak perlu beli alat)
- Campuran: Untuk yang kenal dan belum kenal

Setiap permainan sertakan:
- Nama permainan
- Cara bermain (langkah sederhana)
- Durasi
- Tingkat keseruan (1-5 bintang)
- Kategori: ice breaking / strategi / tebak-tebakan / kreatif
```

### Prompt 3: Playlist Mood-Based

```
Buatkan playlist untuk saya dengan mood:
"Sore hari di kafe, sambil baca buku, butuh yang santai tapi tetap produktif"

Genre yang saya suka: Lo-fi, Jazz, Indie, Acoustic
Yang tidak saya suka: EDM berat, Rap agresif
Bahasa: Bebas (Indonesia/Inggris/Jepang/Korea)

Buatkan:
- 20 lagu rekomendasi dengan artis
- Urutan dari lebih santai ke lebih produktif
- Untuk setiap lagu: kenapa lagu ini cocok
- Alternatif jika bosan: genre swap
```

---

## ✈️ 9. Travel Planning

### Prompt 1: Rencana Liburan Budget

```
Rencanakan liburan 4 hari 3 malam ke Yogyakarta:
- Budget total: Rp 3.000.000 (termasuk transport dari Jakarta)
- Gaya: Backpacker, prioritaskan pengalaman
- Kesenangan: Sejarah, kuliner, alam
- Yang tidak suka: Tempat terlalu touristy/komersil
- Transport lokal: Motor/motor sewa

Buatkan:
1. Itinerary harian (detail jam per jam)
2. Rincian budget per kategori
3. Rekomendasi penginapan murah tapi nyaman
4. 10 kuliner wajib coba + estimasi harga
5. Tips hemat dari warga lokal
6. Checklist barang bawaan
```

### Prompt 2: Solo Travel Safety

```
Saya berencana solo traveling ke Bali selama 5 hari.
Budget: Rp 5.000.000

Buatkan panduan lengkap:
1. Itinerary yang aman untuk solo traveler
2. Tips keselamatan pribadi
3. Tempat-tempat yang harus dihindari malam hari
4. Aplikasi penting untuk solo travel
5. Komunikasi darurat & embassy info
6. Tips bertemu traveler lain dengan aman
7. Backup plan jika ada masalah
```

### Prompt 3: Packing List

```
Buatkan packing list untuk liburan 7 hari ke Bali:
- Musim: Kemarau (Agustus)
- Aktivitas: Pantai, hiking, city tour, night out
- Koper: Medium (cabin size)
- Yang tidak boleh ketinggalan: obat pribadi, charger, passport

Sertakan:
- Daftar lengkap per kategori
- Tips hemat ruang koper
- Essentials yang sering dilupakan
- Checklist yang bisa dicetak
- Tips packing untuk koper cabin size
```

---

## 💪 10. Health Tips

### Prompt 1: Rutinitas Olahraga Pemula

```
Saya pemula yang ingin mulai olahraga rutin:
- Kondisi: Tidak olahraga sama sekali selama 2 tahun
- Goal: Stamina naik, bobot turun 5kg
- Kendala: Malas, tidak ada waktu, tidak suka gym
- Waktu: 30 menit/hari, bisa di kos

Buatkan program 4 minggu bertahap:
- Minggu 1: Active start (mudah banget)
- Minggu 2: Building habit
- Minggu 3: Increase intensity
- Minggu 4: Challenge week

Setiap hari sertakan:
- Jenis olahraga
- Durasi & intensitas
- Video tutorial (YouTube gratis)
- Motivasi harian
```

### Prompt 2: Tips Produktivitas Tidur

```
Saya punya masalah tidur:
- Jam tidur: sering begadang sampai 02.00
- Kualitas: sering terbangun tengah malam
- Bangun: males bangun, sering telat
- Screen time: main HP sampai ketiduran

Buatkan Sleep Reset Plan selama 2 minggu:
1. Tips malam hari (1 jam sebelum tidur)
2. Setup kamar untuk tidur lebih baik
3. Rutinitas pagi yang membantu tidur malam
4. Larangan yang harus dipatuhi
5. Tracking sheet untuk monitor progress
6. Kapan harus ke dokter jika tidak membaik
```

### Prompt 3: Manajemen Stres

```
Saya sering stres karena:
- Deadline menumpuk
- Overthinking berlebihan
- Sulit memulai tugas besar
- Burnout sudah mulai terasa

Buatkan toolkit anti-stres praktis:
1. 5 breathing exercise (dengan instruksi step-by-step)
2. Quick mindfulness 5 menit
3. Brain dump technique
4. Pomodoro method yang disesuaikan
5. Checklist "saya butuh istirahat" (red flags)
6. Jurnal refleksi harian (template siap pakai)
7. Kapan harus minta bantuan profesional
```

---

## 📋 Tips Menggunakan AI untuk Kehidupan Sehari-hari

🧠 ════════════════════════════════════════════════════════════════

### 🌅 Diagram: Rutinitas Harian yang Terbantu AI

```
┌─────────────────────────────────────────────────────────────────┐
│         🌅 RUTINITAS HARIAN DENGAN AI                          │
│                                                                 │
│  ☀️ PAGI (06:00-08:00)                                         │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  06:00 │ ⏰ Bangun ─→ 🤖 "Rencana hari ini apa saja?" │   │
│  │  06:30 │ 🤖 Rekomendasi outfit / cuaca / berita ringkas│   │
│  │  07:00 │ 📝 Review jadwal & prioritize                  │   │
│  │  07:30 │ 🏃 Olahraga (AI reminder + motivasi)          │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          │                                      │
│                          ▼                                      │
│  🏢 SIANG (12:00-13:00)                                        │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  12:00 │ 🍽️ Brainstorm menu makan siang                │   │
│  │  12:30 │ 💡 Review progress harian dengan AI            │   │
│  │  13:00 │ 📊 Revisi rencana jika ada perubahan          │   │
│  └─────────────────────────────────────────────────────────┘   │
│                          │                                      │
│                          ▼                                      │
│  🌙 MALAM (21:00-22:00)                                        │
│  ┌─────────────────────────────────────────────────────────┐   │
│  │  21:00 │ 🪞 Refleksi harian dengan AI                   │   │
│  │  21:30 │ 📋 Rencana untuk besok                         │   │
│  │  22:00 │ 🙏 Jurnal gratitude + siap tidur               │   │
│  └─────────────────────────────────────────────────────────┘   │
│                                                                 │
│  💡 AI bukan menggantikan rutinitasmu — AI MEMPERKAYA!         │
└─────────────────────────────────────────────────────────────────┘
```

### Rutinitas Harian dengan AI

```
☀️ PAGI (06:00-08:00)
├── Cek rencana hari ini dengan AI
├── Minta rekomendasi outfit (jika butuh)
└── Bacakan berita ringkas AI

🏢 SIANG (12:00-13:00)  
├── Brainstorm ide konten/makanan
├── Review progress harian
└── Revisi rencana jika ada perubahan

🌙 MALAM (21:00-22:00)
├── Refleksi harian dengan AI
├── Rencana untuk besok
└── Jurnal gratitude
```

### Tips Memaksimalkan AI Harian

```
🧠 ════════════════════════════════════════════════════════════════

### 📋 CHEAT SHEET: AI Tool untuk Setiap Kebutuhan

┌──────────────────────┬─────────────────────┬───────────────────────┐
│  KEBUTUHAN           │  AI TOOL TERBAIK    │  PROMPT TEMPLATE      │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 🍳 Masak/Cari Resep  │ ChatGPT, Gemini     │ "Saya punya [bahan].  │
│                      │                     │  Buatkan resep..."    │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 💰 Budget/Keuangan   │ ChatGPT, Claude     │ "Saya punya gaji      │
│                      │                     │  Rp X. Buatkan..."   │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 📅 Jadwal            │ Gemini, ChatGPT     │ "Buatkan jadwal       │
│                      │                     │  harian untuk..."     │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 📧 Email Profesional │ Claude, ChatGPT     │ "Tulis email untuk     │
│                      │                     │  [tujuan]. Nada:..."  │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 💡 Brainstorming     │ GPT-4o, Claude      │ "Beri 10 ide untuk    │
│                      │                     │  [topik]. Setiap..."  │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 📚 Belajar           │ Claude, ChatGPT     │ "Jelaskan [topik]     │
│                      │                     │  seperti saya anak.." │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 🎮 Hiburan/Rekomend. │ Gemini, ChatGPT     │ "Rekomendasikan       │
│                      │                     │  [genre] untuk..."    │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ ✈️ Travel Planning   │ Gemini, ChatGPT     │ "Rencanakan liburan   │
│                      │                     │  [durasi] ke..."      │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 💪 Health/Olahraga   │ Claude, ChatGPT     │ "Buatkan program      │
│                      │                     │  olahraga untuk..."   │
├──────────────────────┼─────────────────────┼───────────────────────┤
│ 🪞 Self-Reflection   │ Claude, Gemini      │ "Bantu saya refleksi  │
│                      │                     │  minggu ini..."       │
└──────────────────────┴─────────────────────┴───────────────────────┘

  💡 Pro Tips:
  • ChatGPT → Paling serbaguna, ekosistem luas
  • Claude → Analisis mendalam, writing terbaik
  • Gemini → Integrasi Google, pencarian real-time
  • DeepSeek → Gratis & performa tinggi
```

| Tips | Penjelasan |
|------|-----------|
| **Simpan prompt favorit** | Buat file khusus untuk prompt yang sering dipakai |
| **Spesifik situasimu** | Semakin spesifik konteks, semakin bagus hasilnya |
| **Iterasi, jangan puas** | Resep pertama belum tentu yang terbaik |
| **Cross-check info penting** | Jangan langsung percaya angka/resep/kode AI |
| **Gunakan memory** | Kasih tahu AI tentang preference kamu |
| **Variasi platform** | ChatGPT untuk kreatif, Claude untuk analisis |

---

## 📝 Ringkasan Modul 7

```
✅ 10 kategori use case sehari-hari dengan prompt siap pakai
✅ 3-5 prompt per kategori = 35+ prompt yang bisa langsung digunakan
✅ AI paling powerful saat digunakan untuk masalah nyata
✅ Selalu sesuaikan prompt dengan situasi spesifik kamu
✅ Jadikan AI sebagai rutinitas harian, bukan sekadar eksperimen
```

---

## 🔑 Key Takeaways

1. **AI untuk SEMUA aspek kehidupan** — tidak hanya kerja/coding, tapi juga masak, olahraga, traveling, self-care
2. **Prompt yang spesifik = hasil yang berguna** — semakin detail situasimu, semakin relevan jawaban AI
3. **Gunakan AI sebagai thinking partner** — brainstorming, refleksi, dan decision making bukan hanya tentang fakta
4. **Mulai dari kebutuhan nyata** — pilih 1-2 use case yang paling relevan dan praktikkan sampai jadi kebiasaan
5. **AI adalah alat — kamu yang mengontrol** — gunakan dengan bijak, verifikasi informasi penting, dan tetap jadi decision maker

---

## 🏋️ Practice Exercises

### Exercise 1: Daily AI Routine
Buat rutinitas harian yang menggunakan AI untuk minimal 3 aktivitas berbeda. Praktikkan selama 1 minggu dan catat efektivitasnya.

### Exercise 2: Personalized Prompt Library
Buat 10 prompt personal yang sesuai dengan kebutuhanmu sehari-hari. Simpan dalam file atau note agar mudah diakses.

### Exercise 3: Prompt Challenge
Pilih 3 use case dari modul ini yang belum pernah kamu coba. Praktikkan promptnya dan iterasi sampai hasilnya benar-benar berguna.

### Exercise 4: Teach Someone
Jelaskan 1 cara AI membantu kehidupan sehari-hari kepada teman/keluarga yang belum pernah pakai AI. Dokumentasikan respons mereka.

### Exercise 5: Final Project — AI Life Hack Book
Kumpulkan prompt terbaikmu dari seluruh kursus (Module 1-7) menjadi "AI Life Hack Book" pribadi. Organisasi berdasarkan kategori dan sertakan rating efektivitas untuk masing-masing.

---

## 🎓 Selamat! Kamu Sudah Menyelesaikan Kursus AI!

```
╔══════════════════════════════════════════════════╗
║          🎉 KURSUS AI COMPLETE COURSE 🎉        ║
║                                                  ║
║  Module 1: Pengenalan AI              ✅         ║
║  Module 2: Jenis-Jenis AI             ✅         ║
║  Module 3: Cara Pakai AI              ✅         ║
║  Module 4: Prompt Engineering Dasar   ✅         ║
║  Module 5: Prompt Engineering Lanjutan✅         ║
║  Module 6: AI Agents                  ✅         ║
║  Module 7: Use Case Sehari-hari       ✅         ║
║                                                  ║
║  Kamu sekarang memiliki fondasi kuat untuk       ║
║  menggunakan AI dalam kehidupan dan karirmu!     ║
║                                                  ║
║  🚀 Next: Mulai praktik, eksplorasi, dan         ║
║     berbagi pengetahuan dengan orang lain!       ║
╚══════════════════════════════════════════════════╝
```

> **Satu pesan terakhir:** AI terus berkembang. Yang kamu pelajari hari ini mungkin akan berubah besok. Tetaplah belajar, bereksperimen, dan beradaptasi. Yang terpenting bukan menguasai semua teknik, tapi memiliki **kemampuan untuk belajar hal baru dengan cepat**. Dan itu, adalah skill manusia yang tidak akan pernah AI gantikan.',
  NULL,
  '{"slug":"07-use-case-seharihari","type":"theory"}',
  80,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '07-use-case-seharihari',
  NULL,
  25,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-07-use-case-seharihari',
  'offering-ai-complete',
  'cb-ai-07-use-case-seharihari',
  'Module 7: Use Case AI Sehari-hari',
  '07-use-case-seharihari',
  80,
  25,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-07-latihan-seharihari',
  'text',
  'Latihan Modul 7: AI untuk Kehidupan Sehari-hari',
  '# 🏠 Latihan Modul 7: AI untuk Kehidupan Sehari-hari

> **Waktu estimasi:** 50-65 menit
> **Tools yang dibutuhkan:** ChatGPT/Gemini/Claude (gratis), browser
> **Tipe:** Practical life application — langsung dipakai dalam kehidupan nyata!

---

## 📋 Petunjuk Umum

Modul ini adalah yang paling **praktis** — semua latihan bisa langsung kamu gunakan dalam kehidupan sehari-hari. AI bukan cuma untuk tugas kuliah, tapi bisa jadi **asisten pribadi** untuk banyak hal!

> 🎯 **Tujuan:** Setelah modul ini, kamu bisa menggunakan AI untuk:
> mengelola waktu, keuangan, komunikasi, ide, dan kesehatan.

---

## 🏋️ Latihan 1: Rencana Mingguan dengan AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 12 menit

### Instruksi

Gunakan AI untuk membuat **jadwal mingguan** yang seimbang antara belajar, kerja, dan hiburan.

### Langkah-langkah

**Step 1 — Input data ke AI:**

```
Buatkan jadwal mingguan yang seimbang untuk saya:

DATA:
- Mahasiswa semester 6 Teknik Informatika
- Jadwal kuliah: Senin-Kamis, jam 08:00-12:00
- Kerja part-time (freelance coding): 10 jam/minggu
- Hobi: main gitar, nonton film
- Mau belajar AI tambahan: 5 jam/minggu
- Waktu olahraga minimal: 3x seminggu
- Tidur ideal: 7-8 jam/hari
- Budget makan: Rp 35.000/hari

FORMAT:
Buat dalam tabel per hari (Senin-Minggu) dengan kolom:
Waktu | Aktivitas | Catatan

TAMBAHAN:
- Tandai waktu istirahat
- Tandai waktu "me time" (bebas)
- Berikan tips agar jadwal ini sustainable
```

**Step 2 — AI akan menghasilkan jadwal seperti ini:**

```
📅 JADWAL MINGGUAN

SENIN
06:00 - 06:30 | Olahraga ringan (jogging)
06:30 - 07:30 | Persiapan + sarapan
07:30 - 08:00 | Perjalanan ke kampus
08:00 - 12:00 | Kuliah
12:00 - 13:00 | Makan siang + istirahat
13:00 - 15:00 | Belajar AI (prompt engineering)
15:00 - 17:00 | Kerja freelance coding
17:00 - 18:00 | Istirahat / "me time"
18:00 - 19:00 | Makan malam
19:00 - 21:00 | Waktu bebas (main gitar/nonton)
21:00 - 22:00 | Review materi hari ini
22:00         | Tidur

[dst untuk hari lainnya...]
```

**Step 3 — Customize:**

```
Jadwalku ada konflik di hari Rabu (ada acara keluarga jam 18:00-21:00).
Tolong re-adjust jadwal Rabu dan geser aktivitas yang terlewat 
ke hari lain.
```

### Evaluasi

Cek jadwal yang dihasilkan:

- [ ] Realistis untuk dijalankan setiap hari?
- [ ] Ada waktu untuk istirahat yang cukup?
- [ ] Aktivitas favorit ada tempatnya?
- [ ] Ada fleksibilitas jika ada perubahan?
- [ ] Kamu mau mencoba menjalankannya minggu ini?

### 💡 Tips

- **Jangan langsung terima jadwal mentah** — minta AI adjust sesuai kebutuhanmu
- **Test 3 hari dulu** sebelum commit untuk 1 minggu penuh
- **Update jadwal** setiap minggu berdasarkan pengalaman minggu lalu

---

## 🏋️ Latihan 2: Budget Planner dengan AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Input data keuanganmu ke AI dan biarkan AI membuat **budget planner** detail.

### Langkah-langkah

**Step 1 — Input data:**

```
Tolong buatkan budget planner bulanan untuk saya:

DATA:
- Penghasilan: Rp 3.000.000/bulan (part-time + saku orang tua)
- Biaya tetap:
  - Kos: Rp 800.000
  - Pulsa/data: Rp 100.000
  - Transport: Rp 200.000
- Biaya variable:
  - Makan: Rp 35.000/hari
  - Jajan kopi: Rp 15.000/hari
  - Aktivitas sosial: Rp 200.000/bulan
- Tabungan: minimal Rp 300.000/bulan
- Goal: punya dana darurat 3 bulan pengeluaran

FORMAT:
1. Tabel alokasi budget per kategori (persentase + nominal)
2. Rincian pengeluaran harian
3. Tips menghemat untuk mahasiswa
4. Timeline pencapaian dana darurat
```

**Step 2 — AI akan menghasilkan:**

```
💰 BUDGET PLANNER BULANAN

Total Income: Rp 3.000.000
Total Fixed: Rp 1.100.000 (36.7%)

| Kategori | % | Nominal | Rincian |
|---|---|---|---|
| Kos | 26.7% | Rp 800.000 | Tetap |
| Makan | 35% | Rp 1.050.000 | Rp 35.000 × 30 hari |
| Transport | 6.7% | Rp 200.000 | Tetap |
| Pulsa/Data | 3.3% | Rp 100.000 | Tetap |
| Jajan Kopi | 15% | Rp 450.000 | Rp 15.000 × 30 hari |
| Sosial | 6.7% | Rp 200.000 | Variable |
| Tabungan | 10% | Rp 300.000 | Goal: Dana darurat |

🎯 DANA DARURAT TARGET: Rp 5.550.000 (3× pengeluaran bulanan)
📅 Timeline: 19 bulan tanpa penghematan, 12 bulan dengan tips

💡 TIPS HEMAT:
1. Kurangi jajan kopi ke 3x/minggu → hemat Rp 270.000/bulan
2. Masak sendiri 2x/minggu → hemat Rp 200.000/bulan
3. Gunakan WiFi kampus → hemat Rp 50.000/bulan
```

**Step 3 — Adjust:**

```
Saya mau budget untuk hobi (beli alat musik) juga. 
Alokasikan dari kategori mana yang paling masuk akal 
untuk dikurangi?
```

### Evaluasi

- [ ] Budget realistis untuk penghasilanmu?
- [ ] Ada alokasi untuk tabungan?
- [ ] Tips penghematan bisa dilakukan?
- [ ] Kamu tahu berapa lama untuk capai goal dana darurat?

---

## 🏋️ Latihan 3: Email Drafting dengan AI

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 12 menit

### Instruksi

Buat **3 email berbeda** dengan nada yang berbeda untuk situasi yang berbeda pula.

### Tugas Email #1 — Formal (Lamaran Kerja)

```
Buatkan email formal untuk melamar posisi Software Developer 
Intern di PT Teknologi Maju. Saya:
- Mahasiswa semester 6 IF
- Pengalaman: magang 3 bulan di startup
- Skills: Python, JavaScript, React
- Portofolio: github.com/namakucil

Gunakan:
- Bahasa Indonesia formal
- Struktur: subjek, salam pembuka, isi (3 paragraf), salam penutup
- Lampirkan: CV dan portofolio link
- Panjang: maksimal 200 kata
```

### Tugas Email #2 — Semi-Formal (Dosen)

```
Buatkan email semi-formal untuk meminta izin memperpanjang 
deadline tugas akhir. Kondisi:
- Dosen: Pak Budi Santoso
- Deadline asli: 15 September 2026
- Minta perpanjangan sampai: 30 September 2026
- Alasan: ada bug critical yang butuh 2 minggu extra
- Sudah progress 70%

Gunakan:
- Bahasa Indonesia semi-formal (sopan tapi tidak kaku)
- Tunjukkan itikad baik dan rencana kerja
- Panjang: maksimal 150 kata
```

### Tugas Email #3 — Santai (Teman)

```
Buatkan email santai untuk mengajak teman-teman nongkrong 
akhir pekan. Detail:
- Tempat: Kopi Kenangan dekat kampus
- Waktu: Sabtu jam 14:00
- Acara: belajar bareng + nongkrong
- Ajak: 5 orang teman se-kelas

Gunakan:
- Bahasa Indonesia santai/gaul
- Ada emoji
- Mengundang tapi tidak memaksa
- Panjang: maksimal 100 kata
```

### Evaluasi

Bandingkan 3 email yang dihasilkan:

| Aspek | Email Formal | Email Semi-Formal | Email Santai |
|---|---|---|---|
| Gaya bahasa | | | |
| Panjang (kata) | | | |
| Ada kesalahan? | | | |
| Siap pakai? (Ya/Perlu edit) | | | |
| Nada yang tepat? | | | |

### Refleksi

```
Apakah AI mengerti perbedaan nada formal vs santai? Ya/Tidak
Email mana yang hasilnya paling bagus tanpa edit? _____________
Email mana yang paling banyak perlu diedit? ____________________
```

---

## 🏋️ Latihan 4: Brainstorming Challenge

**⭐⭐ Kesulitan:** Sedang | **⏱️ Waktu:** 10 menit

### Instruksi

Minta AI generate **20 ide** untuk topik tertentu, lalu kamu **pilih 3 terbaik** dan evaluasi kenapa.

### Langkah-langkah

**Step 1 — Generate 20 Ide:**

```
Saya ingin memulai bisnis kecil-kecilan dengan modal Rp 500.000 
sebagai mahasiswa. Generate 20 ide bisnis kreatif yang:
1. Modal di bawah Rp 500.000
2. Bisa dikerjakan dari kos
3. Target pasar: mahasiswa lain
4. Tidak butuh izin usaha rumit
5. Bisa mulai dalam 1 minggu

Buatkan dalam format numbered list dengan nama bisnis + 
deskripsi 1 kalimat + estimasi modal.
```

**Step 2 — AI akan generate 20 ide, seperti:**

```
1. Jasa Desain CV — Desain CV profesional untuk mahasiswa yang mau magang — Modal: Rp 50.000 (Canva Pro)
2. Laundy Express — Antar jemput cucian mahasiswa kos — Modal: Rp 200.000 (sepeda motor)
3. Reseller Snack Import — Jual snack Korea/Jepang viral — Modal: Rp 300.000
... (dst sampai 20 ide)
```

**Step 3 — Pilih 3 Terbaik dan Evaluasi:**

```
Dari 20 ide di atas, saya pilih 3 ini:
1. [nama ide]
2. [nama ide]  
3. [nama ide]

Tolong evaluasi:
- Kelebihan dan kekurangan masing-masing
- Potensi revenue bulanan
- Skala kesulitan (1-5)
- Mana yang paling saya sarankan dan kenapa?
```

### Tabel Evaluasi Ide

| No | Ide Bisnis | Modal | Potensi Revenue/bulan | Kesulitan (1-5) | Minat Saya (1-5) | Total Skor |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |

### 💡 Tips Brainstorming dengan AI

- **Minta banyak ide dulu** (20-30) sebelum filter
- **Gunakan constraint** yang jelas agar ide relevan
- **Jangan langsung pilih** — minta AI evaluate dulu
- **Gabungkan ide** — kadang ide #5 dan #12 bisa digabung jadi lebih bagus

---

## 🏋️ Latihan 5: Rencana Makan Sehat dengan AI

**⭐⭐ Kesulitan:** Mudah | **⏱️ Waktu:** 10 menit

### Instruksi

Minta AI membuat **rencana makan sehat 1 minggu** yang realistis untuk mahasiswa.

### Prompt ke AI

```
Buatkan rencana makan sehat selama 1 minggu untuk mahasiswa 
dengan kondisi:

DATA:
- Budget makan: Rp 35.000/hari (total Rp 245.000/minggu)
- Masak sendiri: bisa masak nasi, telur, mie, tumis sayur
- Akses: dekat pasar tradisional dan minimarket
- Alergi: tidak ada
- Goal: makan sehat tapi tetap hemat
- Tidak suka: [sebutkan makanan yang tidak kamu suka]

FORMAT:
Untuk setiap hari (Senin-Minggu):
| Waktu | Menu | Estimasi Biaya | Catatan Gizi |

TAMBAHAN:
1. Daftar belanja mingguan + estimasi total
2. Tips meal prep (masak sekaligus untuk 2-3 hari)
3. Info gizi sederhana (protein, karbo, vitamin)
4. Alternatif jika bahan tidak tersedia
```

### Contoh Output yang Diharapkan

```
🥗 RENCANA MAKAN SEHAT - MINGGU INI

SENIN
| Waktu    | Menu                          | Biaya  | Gizi |
|----------|-------------------------------|--------|------|
| Pagi     | Nasi + telur dadar + kangkung | Rp 8.000 | P, V |
| Siang    | Nasi + ayam goreng + sayur asem| Rp 12.000 | P, V, C |
| Malam    | Mie rebus + telur + sawi       | Rp 6.000 | C, P, V |
Total hari: Rp 26.000

...

🛒 DAFTAR BELANJA MINGGUAN:
- Beras 3 kg: Rp 30.000
- Telur 2 papan (30 butir): Rp 55.000
- Ayam 1 kg: Rp 35.000
- Sayuran campur: Rp 25.000
- Mi instan 7 pack: Rp 21.000
- Minyak goreng 1L: Rp 15.000
Total: Rp 181.000 (sisa Rp 64.000 untuk jajan!)
```

**Step 2 — Adjust:**

```
Menu hari Rabu ada bahan yang tidak ada di pasar dekat kos.
Tolong ganti dengan alternatif yang sejenis.
```

**Step 3 — Meal Prep:**

```
Berdasarkan rencana makan di atas, buatkan panduan meal prep:
- Apa yang bisa dimasak sekaligus untuk 2-3 hari?
- Urutan memasak yang efisien?
- Cara penyimpanan yang benar?
```

### Evaluasi

- [ ] Setiap hari ada 3 waktu makan?
- [ ] Budget di bawah Rp 35.000/hari?
- [ ] Ada variasi makanan (tidak monoton)?
- [ ] Tips meal prep bisa dilakukan?
- [ ] Daftar belanja lengkap dan realistis?

---

## 🏋️ Latihan Bonus: Gabungkan Semua Skill!

**⭐⭐⭐ Kesulitan:** Sulit | **⏱️ Waktu:** 15 menit

### Tantangan Akhir

Gunakan **semua skill prompting** yang sudah kamu pelajari untuk menyelesaikan **1 tugas komprehensif**:

```
Saya mau merencanakan hidup mahasiswa yang lebih teratur.
Tolong bantu saya dengan:

1. RENCANA MINGGUAN (jadwal belajar + kerja + hiburan)
   → Gunakan constraint yang jelas
   → Sertakan waktu tidur minimal 7 jam

2. BUDGET BULANAN 
   → Income: Rp 3.000.000
   → Goal: tabungan dana darurat
   → Sertakan tips penghematan

3. RENCANA MAKAN SEHAT
   → Budget: Rp 35.000/hari
   → Bisa masak sendiri
   → Sertakan daftar belanja

Untuk semua di atas, gunakan:
- Format tabel yang rapi
- Bahasa Indonesia yang mudah dipahami
- Tips praktis yang bisa langsung dijalankan
- Realistis untuk mahasiswa Indonesia
```

### Apa yang Kamu Pelajari

Dari tantangan ini, kamu membuktikan bahwa AI bisa jadi **asisten personal** yang powerful — asal kamu tahu cara memintanya dengan benar!

---

## 🎯 Ringkasan Akhir Kursus

### Keterampilan yang Sudah Kamu Kuasai

| Modul | Keterampilan | Status |
|---|---|---|
| 1 | Pengenalan AI & cara berinteraksi | ✅ |
| 2 | Mengenal jenis-jenis AI | ✅ |
| 3 | Menggunakan AI dengan efektif | ✅ |
| 4 | Teknik prompt dasar (7 teknik) | ✅ |
| 5 | Teknik prompt lanjutan (6 teknik) | ✅ |
| 6 | AI Agents & Tools spesialis | ✅ |
| 7 | AI untuk kehidupan sehari-hari | ✅ |

### Apa Selanjutnya?

1. **Praktik rutin** — gunakan AI setidaknya 1x sehari untuk tugas nyata
2. **Bagikan ke teman** — ajarkan 1 teknik prompting ke temanmu
3. **Eksplorasi** — coba tools AI baru yang belum pernah kamu pakai
4. **Berkontribusi** — buat konten/tutorial tentang AI untuk orang lain

### 💡 Pesan Penutup

> AI adalah **alat paling powerful** di generasi kita. Kamu sudah menguasai
> dasar-dasarnya. Sekarang saatnya **berlatih, bereksperimen, dan berkreasi!**
>
> Ingat: AI tidak menggantikan manusia. **Manusia yang menggunakan AI**
> akan menggantikan manusia yang tidak mau belajar AI.
>
> Selamat belajar, dan semoga sukses! 🚀

### 📝 Catatan Pribadi

Tulis catatanmu tentang kursus ini:

```
Hal paling berguna yang saya pelajari: _________________________
Teknik favorit saya: __________________________________________
Saya akan menggunakan AI untuk: ________________________________
Yang masih ingin saya pelajari: ________________________________
```',
  NULL,
  '{"slug":"07-latihan-seharihari","type":"exercise"}',
  85,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '07-latihan-seharihari',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-07-latihan-seharihari',
  'offering-ai-complete',
  'cb-ai-07-latihan-seharihari',
  'Latihan Modul 7: AI untuk Kehidupan Sehari-hari',
  '07-latihan-seharihari',
  85,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-08-use-case-smk',
  'text',
  'Module 8: Use Case AI untuk Siswa SMK',
  '# Module 8: Use Case AI untuk Siswa SMK

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan memahami bagaimana AI dapat membantu aktivitas belajar sehari-hari di SMK — mulai dari memahami materi, mengerjakan praktikum, hingga mempersiapkan karir.

---

## 1. Belajar & Memahami Materi

## 🔄 Alur Belajar Siswa SMK dengan AI

```
┌─────────────────────────────────────────────────────────────┐
│          ALUR BELAJAR SISWA SMK DENGAN AI                  │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   📚 BELAJAR          🤖 AI BANTU         ✅ TUGAS SELESAI │
│   ─────────          ───────────         ──────────────   │
│   ┌─────────┐       ┌──────────┐        ┌──────────┐      │
│   │ Materi  │ ────▶ │ ChatGPT  │ ────▶  │ Paham &  │      │
│   │ Sulit   │       │ DeepSeek │        │ Selesai  │      │
│   └─────────┘       └──────────┘        └──────────┘      │
│       │                  │                    │             │
│       ▼                  ▼                    ▼             │
│   ┌─────────┐       ┌──────────┐        ┌──────────┐      │
│   │ Prakti- │ ────▶ │ GitHub   │ ────▶  │ Kode     │      │
│   │ kum     │       │ Copilot  │        │ Berjalan │      │
│   └─────────┘       └──────────┘        └──────────┘      │
│       │                  │                    │             │
│       ▼                  ▼                    ▼             │
│   ┌─────────┐       ┌──────────┐        ┌──────────┐      │
│   │ Ujian / │ ────▶ │ AI Latih │ ────▶  │ Nilai    │      │
│   │ Tugas   │       │ Soal     │        │ Naik 📈  │      │
│   └─────────┘       └──────────┘        └──────────┘      │
│                                                             │
│  💡 Kunci: AI = Asisten, bukan pengganti belajar sendiri!  │
└─────────────────────────────────────────────────────────────┘
```

### Mengapa AI Penting untuk Belajar?

### 🧰 Tool Recommendation: Mana yang Cocok untuk Aktivitas Sekolah?

```
┌───────────────────────────────────────────────────────────────────┐
│              REKOMENDASI TOOL AI UNTUK SISWA SMK                 │
├──────────────────┬──────────────────┬─────────────────────────────┤
│  AKTIVITAS       │  TOOL UTAMA      │  ALTERNATIF                 │
├──────────────────┼──────────────────┼─────────────────────────────┤
│ 📖 Pahami Materi │ ChatGPT (gratis) │ DeepSeek, Gemini            │
│ 📝 Ringkasan     │ ChatGPT          │ Claude, Notion AI           │
│ 🧪 Latihan Soal  │ ChatGPT          │ DeepSeek (reasoning kuat)   │
│ 💻 Debug Kode    │ GitHub Copilot   │ ChatGPT, DeepSeek           │
│ 📄 Buat Proposal │ ChatGPT          │ Gamma AI, Notion AI         │
│ 📋 Buat Laporan  │ ChatGPT + Canva  │ Google Docs + AI            │
│ 📧 Surat Lamaran │ ChatGPT          │ Gemini                      │
│ 🎨 Portofolio    │ Canva AI         │ Figma                       │
│ 📄 CV / Resume   │ ChatGPT + Canva  │ Novoresume, Kickresume      │
│ 🎤 Simulasi Interview │ ChatGPT     │ Claude                      │
└──────────────────┴──────────────────┴─────────────────────────────┘

  🎯 Tips: Mulai dari ChatGPT (gratis & serbaguna), lalu eksplor
     tool spesifik sesuai kebutuhanmu!
```

Di SMK, kamu mempelajari banyak materi teknis. AI bisa menjadi **tutor pribadi** yang selalu siap membantu kapan saja.

| Aktivitas | Tanpa AI | Dengan AI |
|-----------|----------|-----------|
| Pahami konsep baru | Baca buku berulang kali | Penjelasan interaktif + contoh |
| Ringkasan materi | Tulis manual 2-3 jam | Ringkasan instan dalam 5 menit |
| Latihan soal | Cari soal di internet | Soal disesuaikan dengan level |
| Membaca teks panjang | Lelah, banyak yang terlewat | Ringkasan poin-poin penting |

### Kategori 1: Menjelaskan Konsep

Saat menghadapi materi yang sulit, kamu bisa meminta AI menjelaskan dengan cara yang mudah dipahami.

**Prompt 1 — Konsep Teknik:**
```
Jelaskan konsep "tegangan listrik" (voltage) dengan bahasa sederhana
untuk siswa SMK Teknik Elektronika. Gunakan analogi sehari-hari
dan berikan 3 contoh penerapannya.
```

**Prompt 2 — Konsep Teknologi:**
```
Apa itu "SQL Injection"? Jelaskan untuk pemula dengan:
1. Definisi sederhana
2. Analogi kehidupan nyata
3. Contoh kasus nyata
4. Cara mencegahnya
```

**Prompt 3 — Konsep Bisnis:**
```
Jelaskan perbedaan "omzet" dan "laba" untuk siswa SMK Akuntansi.
Buatkan tabel perbandingan dan 2 contoh soal beserta pembahasannya.
```

> 💡 **Tips:** Semakin spesifik prompt-mu, semakin relevan jawaban AI. Sebutkan jenjang (SMK), jurusan, dan topik yang ingin dipahami.

### Kategori 2: Ringkasan Materi

**Prompt 4 — Ringkasan dari Teks Panjang:**
```
Buatkan ringkasan materi berikut untuk ujian. Highlight 10 poin
penting yang harus diingat:

[Paste teks materi di sini]
```

**Prompt 5 — Ringkasan dalam Format Mind Map:**
```
Buatkan ringkasan dalam bentuk mind map (format teks) tentang
"Jaringan Komputer" untuk siswa SMK TKJ. Struktur:
- Definisi
- Jenis-jenis jaringan
- Perangkat jaringan
- Protokol
```

**Prompt 6 — Ringkasan dengan Rangkuman Visual:**
```
Buatkan ringkasan 1 halaman tentang "Dasar Pemrograman Python"
untuk siswa SMK RPL. Format: judul, definisi, 5 konsep utama
dengan contoh kode singkat, dan checklist yang harus dikuasai.
```

### Kategori 3: Latihan Soal

**Prompt 7 — Buat Soal Pilihan Ganda:**
```
Buat 10 soal pilihan ganda tentang "HTML & CSS" untuk siswa SMK RPL.
Setiap soal memiliki 4 opsi (A-D) beserta kunci jawaban dan penjelasan.
Level: dasar hingga menengah.
```

**Prompt 8 — Soal Ulangan Harian:**
```
Buatkan 5 soal uraian tentang "Dasar-Dasar Pemrograman" dengan
pembahasan lengkap. Kriteria penilaian:
- Ketepatan konsep (40%)
- Ketepatan kode (40%)
- Kreativitas solusi (20%)
```

> ⚠️ **Peringatan:** Gunakan latihan soal AI sebagai **pelengkap**, bukan pengganti soal dari guru. AI terkadang membuat soal yang kurang relevan dengan kurikulum yang berlaku.

---

## 2. Praktikum & Tugas

### Kategori 4: Debug Kode

Saat mengerjakan praktikum pemrograman, error adalah hal yang lumrah. AI bisa membantu menemukan dan memperbaiki error.

**Prompt 9 — Debug Python:**
```
Kode Python saya error. Tolong cari bug-nya dan jelaskan:

\`\`\`python
def hitung_rata_rata(nilai):
    total = 0
    for i in nilai:
        total += i
    rata = total / len(nilai)
    return rata

siswa = {"Andi": 85, "Budi": 90, "Citra": 78}
print(hitung_rata_rata(siswa))
\`\`\`

Jelaskan:
1. Error apa yang terjadi?
2. Kenapa error?
3. Bagaimana cara memperbaikinya?
4. Berikan kode yang sudah diperbaiki
```

**Prompt 10 — Debug HTML/CSS:**
```
Website saya tidak tampil sesuai yang diinginkan.
Di mobile, elemen sidebar menumpuk dengan konten utama.
Berikut kode CSS saya:

[Paste kode CSS]

Apa yang salah? Bagaimana cara membuatnya responsive?
```

### Kategori 5: Membuat Proposal

**Prompt 11 — Proposal Kegiatan:**
```
Buatkan proposal kegiatan untuk lomba TIK tingkat SMK.
Judul: "Workshop IoT Sederhana dengan Arduino"
Struktur proposal:
1. Latar belakang
2. Tujuan
3. Sasaran peserta
4. Waktu dan tempat
5. Rencana kegiatan (susunan acara)
6. Susunan panitia
7. Anggaran biaya (tabel)
8. Penutup
```

**Prompt 12 — Proposal Kerja Praktik:**
```
Buatkan proposal kerja praktik untuk siswa SMK RPL
yang akan PKL di perusahaan software house.
Isi: latar belakang, tujuan, rencana kegiatan, timeline.
```

### Kategori 6: Membuat Laporan

**Prompt 13 — Laporan Praktikum:**
```
Buatkan template laporan praktikum dengan struktur:
1. Cover (judul, nama, kelas, tanggal)
2. Tujuan praktikum
3. Alat dan bahan
4. Langkah kerja (step-by-step)
5. Hasil pengamatan (tabel)
6. Analisis dan pembahasan
7. Kesimpulan
8. Daftar pustaka
Topik: "Instalasi Sistem Operasi Linux Ubuntu"
```

**Prompt 14 — Laporan PKL:**
```
Bantu saya menyusun laporan PKL minggu ke-3.
Kegiatan minggu ini: mengembangkan fitur login dan registrasi
menggunakan PHP & MySQL. Buatkan:
- Log aktivitas harian
- Rangkuman pencapaian
- Kendala dan solusi
- Rencana minggu depan
```

---

## 3. Persiapan PKL/Prakerin

### 📅 Timeline Persiapan PKL/Prakerin

```
┌──────────────────────────────────────────────────────────────────────┐
│              TIMELINE PERSIAPAN PKL/PRAKERIN                        │
├──────────────────────────────────────────────────────────────────────┤
│                                                                      │
│  MINGGU 1-2          MINGGU 3-4          MINGGU 5-6                │
│  ┌──────────┐       ┌──────────┐        ┌──────────┐               │
│  │ 🔍 Riset │ ────▶ │ 📄 Buat  │ ────▶  │ 📧 Kirim │               │
│  │ Perusahaan│      │ Dokumen  │        │ Lamaran  │               │
│  └──────────┘       └──────────┘        └──────────┘               │
│       │                  │                    │                      │
│       ▼                  ▼                    ▼                      │
│  • Cari info        • Surat lamaran     • Email resmi               │
│    perusahaan       • CV menarik        • Tunggu response           │
│  • Sesuaikan        • Portofolio        • Follow up                 │
│    jurusan          • Proposal PKL                                   │
│                                                                      │
│  MINGGU 7-8          MINGGU 9-10         MULAI PKL!                │
│  ┌──────────┐       ┌──────────┐        ┌──────────┐               │
│  │ 🎤 Persi-│ ────▶ │ 📚 Persi-│ ────▶  │ 🚀 Mulai │               │
│  │ pan Interview│   │ pan Teknis│       │ Praktik  │               │
│  └──────────┘       └──────────┘        └──────────┘               │
│       │                  │                    │                      │
│       ▼                  ▼                    ▼                      │
│  • Latihan jawab    • Pelajari tool    • Hari pertama!             │
│  • Simulasi AI      • Siapkan laptop   • Catat aktivitas           │
│  • Tips percaya     • Install software • Waktu PKL dimulai 🎉     │
│    diri                                                            │
└──────────────────────────────────────────────────────────────────────┘
```

### Mengapa PKL/Prakerin Penting?

Praktik Kerja Lapangan (PKL) atau Praktik Kerja Industri (Prakerin) adalah pengalaman kerja nyata yang **wajib** bagi siswa SMK. AI bisa membantu mempersiapkan segalanya.

### Kategori 7: Surat Lamaran

**Prompt 15 — Surat Lamaran PKL:**
```
Buatkan surat lamaran PKL yang profesional untuk siswa SMK.
Data pelamar:
- Nama: Ahmad Fauzi
- Sekolah: SMK Negeri 5 Jakarta
- Jurusan: Teknik Komputer dan Jaringan
- Kelas: XII TKJ 1
- Perusahaan: PT. Nusantara Digital Solusi
- Bidang: IT Support & Networking

Gunakan bahasa Indonesia formal yang sopan.
```

**Prompt 16 — Email Lamaran:**
```
Buatkan versi email lamaran PKL yang singkat dan profesional
dari data yang sama. Subject email yang menarik.
```

### Kategori 8: Portofolio

**Prompt 17 — Deskripsi Portofolio:**
```
Saya punya project website sederhana (toko online)
menggunakan HTML, CSS, JavaScript, dan PHP.
Buatkan deskripsi portofolio yang menarik untuk lamaran PKL.
Highlight: teknologi yang digunakan, fitur utama, tantangan
yang dihadapi, dan hasil yang dicapai.
```

**Prompt 18 — Portofolio Lengkap:**
```
Bantu saya membuat daftar portofolio untuk lamaran PKL.
Saya punya:
1. Website profil sekolah
2. Sistem absensi sederhana dengan PHP
3. Aplikasi calculator dengan Python
Untuk masing-masing, buatkan: judul, deskripsi singkat,
teknologi, screenshot description.
```

---

## 4. Persiapan Karir

### 📄 Template Visual CV Siswa SMK

```
┌──────────────────────────────────────────────────────────────┐
│                     📄 CV SISWA SMK                          │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────┐   NAMA LENGKAP                                │
│  │          │   ──────────────                               │
│  │  FOTO    │   📍 Alamat | 📱 Telepon | 📧 Email            │
│  │  PROFIL  │   🔗 LinkedIn | 💻 GitHub                      │
│  │          │                                                │
│  └──────────┘                                                │
├──────────────────────────────┬───────────────────────────────┤
│                              │                               │
│  🎓 RIWAYAT PENDIDIKAN       │  💡 SKILLS & TOOLS            │
│  ─────────────────────       │  ────────────────             │
│  SMK Negeri 1 Bandung        │  🟢 HTML ████████░░ 80%      │
│  • Jurusan: RPL              │  🟢 CSS  ███████░░░ 70%      │
│  • Tahun: 2022-2025          │  🟡 JavaScript ████░░░░ 40%  │
│  • Rapor: Rata-rata 85       │  🟢 Python ██████░░░░ 60%    │
│                              │  🔵 MySQL █████░░░░░ 50%     │
│  ─────────────────────       │                               │
│  🏆 PRESTASI                 │  📌 PORTOFOLIO                │
│  • Juara 2 Lomba Web Design  │  ──────────────               │
│  • Juara 3 Lomba Programming │  1. Website Profil Sekolah   │
│  • Sertifikasi Mikrotik      │  2. Sistem Absensi (PHP)     │
│                              │  3. Calculator App (Python)  │
│  ─────────────────────       │                               │
│  📜 SERTIFIKASI              │  🗣️ BAHASA                    │
│  • Mikrotik MTCNA            │  • Indonesia: Mahir           │
│  • BNSP Pemrograman Web      │  • Inggris: Menengah          │
│                              │                               │
├──────────────────────────────┴───────────────────────────────┤
│  💡 Gunakan ChatGPT untuk mengisi konten CV, Canva untuk     │
│     desain visual yang menarik!                              │
└──────────────────────────────────────────────────────────────┘
```

### Kategori 9: Curriculum Vitae (CV)

**Prompt 19 — CV Siswa SMK:**
```
Buatkan template CV yang menarik untuk siswa SMK lulusan
jurusan RPL. Data:
- Nama: Rina Marlina
- Sekolah: SMK Negeri 1 Bandung
- Jurusan: Rekayasa Perangkat Lunak
- Pengalaman: juara 2 lomba web design tingkat kota
- Proyek: website e-learning sederhana
- Skills: HTML, CSS, JavaScript, Python dasar
Format: clean, modern, satu halaman.
```

**Prompt 20 — CV ATS-Friendly:**
```
Buatkan CV yang ATS-friendly (applicant tracking system)
untuk fresh graduate SMK TKJ. Sertakan keywords yang relevan
dari jobdesk teknisi jaringan. Format teks bersih tanpa tabel.
```

### Kategori 10: Persiapan Interview

**Prompt 21 — Soal Interview Umum:**
```
Saya akan interview kerja untuk posisi junior web developer
(setelah lulus SMK RPL). Buatkan:
1. 10 pertanyaan interview yang umum ditanyakan
2. Contoh jawaban yang baik untuk masing-masing
3. Tips percaya diri saat interview
4. Pertanyaan yang boleh ditanyakan ke interviewer
```

**Prompt 22 — Simulasi Interview:**
```
Lakukan simulasi interview kerja untuk posisi IT Support.
Kamu adalah interviewer-nya. Tanya satu per satu dan berikan
feedback setelah saya menjawab. Mulai dari pertanyaan pembuka.
```

**Prompt 23 — Persiapan Interview Teknis:**
```
Buatkan daftar pertanyaan teknis yang mungkin ditanyakan
untuk posisi junior network administrator:
- Dasar jaringan (OSI, TCP/IP)
- Troubleshooting
- Konfigurasi router/switch
Sertakan jawaban singkat untuk masing-masing.
```

---

## Ringkasan Prompt per Kategori

| Kategori | Contoh Aktivitas | Prompt Template |
|----------|-----------------|-----------------|
| Konsep | Pahami materi | "Jelaskan [topik] untuk siswa SMK [jurusan]" |
| Ringkasan | Rangkum materi | "Buatkan ringkasan [topik] format [mind map/1 halaman]" |
| Latihan Soal | Ujian/ulangan | "Buat [jumlah] soal [tipe] tentang [topik]" |
| Debug | Praktikum coding | "Kode [bahasa] error, [paste kode], cari bug" |
| Proposal | Kegiatan sekolah | "Buat proposal [kegiatan] untuk [acara]" |
| Laporan | Praktikum/PKL | "Buatkan laporan praktikum [topik]" |
| Surat Lamaran | PKL/Prakerin | "Buat surat lamaran PKL untuk [perusahaan]" |
| Portofolio | Lamaran kerja | "Deskripsikan project [nama] untuk portofolio" |
| CV | Melamar kerja | "Buat CV fresh graduate SMK [jurusan]" |
| Interview | Persiapan kerja | "Simulasi interview untuk posisi [jabatan]" |

---

## Key Takeaways

1. **AI adalah tutor pribadi** — tanyakan apa saja tentang materi, kapan saja
2. **Spesifik itu penting** — sebutkan jurusan, jenjang, dan topik yang jelas
3. **Gunakan AI sebagai pelengkap** — bukan pengganti guru atau buku
4. **Praktik membuat sempurna** — coba gunakan AI untuk setiap aktivitas belajar
5. **Siapkan diri untuk masa depan** — CV, portofolio, dan interview bisa dipersiapkan dengan AI

---

## Practice Exercises

1. **Pahami Materi:** Pilih satu materi yang sulit dari jurusanmu. Gunakan AI untuk menjelaskan dengan analogi yang mudah dipahami. Tulis ringkasannya di buku catatanmu.

2. **Buat Latihan Soal:** Minta AI membuat 10 soal tentang topik yang akan diujikan minggu depan. Kerjakan soal-soal tersebut dan minta AI memeriksa jawabanmu.

3. **Debug Challenge:** Ambil kode error dari praktikum terakhirmu. Minta AI membantu debug, tapi **pahami dulu** error-nya sebelum melihat solusi AI.

4. **Buat CV Pertama:** Gunakan template CV dari AI. Isi dengan data dirimu yang sebenarnya. Mintalah feedback dari AI tentang kekuatan dan kelemahan CV-mu.

5. **Simulasi Interview:** Berlatih interview menggunakan AI sebagai interviewer. Catat pertanyaan yang sulit dan pelajari jawabannya.

---

## Next Module

👉 **Module 09: Use Case AI untuk Kuliah** — Membahas bagaimana AI membantu mahasiswa dalam aktivitas akademik, penulisan skripsi/TA, dan kegiatan organisasi kampus.',
  NULL,
  '{"slug":"08-use-case-smk","type":"theory"}',
  90,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '08-use-case-smk',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-08-use-case-smk',
  'offering-ai-complete',
  'cb-ai-08-use-case-smk',
  'Module 8: Use Case AI untuk Siswa SMK',
  '08-use-case-smk',
  90,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-08-latihan-smk',
  'text',
  'Latihan Modul 8: Prompt Challenge untuk Siswa SMK',
  '# 🎯 Latihan Modul 8: Prompt Challenge untuk Siswa SMK

Selamat datang di latihan praktis Modul 8! Di sini kamu akan langsung berlatih memanfaatkan AI untuk kebutuhan sehari-hari siswa SMK. Kerjakan setiap latihan secara berurutan. Gunakan AI chatbot (ChatGPT, Claude, Gemini, atau lainnya) untuk mengerjakan.

> **Waktu total: ±90 menit** | **Total latihan: 6 aktivitas**
> **Catatan:** Salin prompt yang diberikan, lalu modifikasi sesuai kebutuhanmu!

---

## 📝 Latihan 1: Buat 5 Ringkasan dari Materi Berbeda
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menggunakan AI untuk meringkas materi pelajaran agar lebih mudah dipahami.

### Langkah Kerja
1. Pilih 5 materi pelajaran dari jurusanmu (misal: Pemrograman Web, Basis Data, Jaringan, dll)
2. Salin atau ketik ringkasan materi yang sudah dipelajari ke AI
3. Gunakan prompt di bawah untuk meringkas

### Prompt yang Harus Dicoba

**Prompt 1 — Ringkasan Singkat:**
```
Tolong ringkas materi berikut dalam 5 poin penting saja.
Materi: [tempel materi di sini]
```

**Prompt 2 — Ringkasan untuk Ujian:**
```
Saya punya materi tentang [topik]. Buatkan ringkasan dalam format
bullet point yang cocok untuk persiapan ujian. Fokus pada definisi,
contoh, dan rumus penting.
```

**Prompt 3 — Ringkasan dengan Analogi:**
```
Ringkas materi berikut dan jelaskan konsep sulitnya dengan analogi
sehari-hari yang mudah dipahami:
[tempel materi]
```

### Contoh Hasil yang Bagus
```
Materi: HTML Dasar
Ringkasan 5 Poin Penting:
1. HTML adalah bahasa markup untuk membuat struktur halaman web
2. Tag utama: <html>, <head>, <body> membentuk kerangka dokumen
3. Elemen teks: <h1>-<h6> (judul), <p> (paragraf), <a> (link)
4. Element container: <div> untuk blok, <span> untuk inline
5. Form input: <form>, <input>, <button> untuk interaksi user
```

### ✅ Cek Paham
- [ ] Sudah mencoba minimal 3 variasi prompt
- [ ] Bisa menjelaskan perbedaan hasil dari setiap variasi prompt
- [ ] Menyimpan ringkasan terbaikmu di catatan

---

## 🔧 Latihan 2: Debug 3 Kode Error dengan Bantuan AI
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menggunakan AI sebagai asisten debugging untuk menemukan dan memperbaiki error kode.

### Langkah Kerja
1. Lihat kode bermasalah di bawah ini
2. Salin kode + error message ke AI chatbot
3. Minta AI menjelaskan error dan memberikan perbaikan

### Kode Bermasalah #1 — PHP

```php
<?php
$nama = "Budi";
$nim = 2023001;

if($nama == "Budi" && $nim == 2023001 {
    echo "Selamat datang, $nama!";
}
?>
```

**Prompt untuk AI:**
```
Tolong bantu debug kode PHP berikut. Saya dapat error ini:
[sebutkan error yang muncul atau minta AI menebak]

Kode saya:
<?php
$nama = "Budi";
$nim = 2023001;

if($nama == "Budi" && $nim == 2023001 {
    echo "Selamat datang, $nama!";
}
?>

Jelaskan: (1) Apa errornya, (2) Kenapa bisa error, (3) Bagaimana cara fix-nya
```

### Kode Bermasalah #2 — HTML

```html
<!DOCTYPE html>
<html>
<head>
    <title>Halaman Saya</title>
</head>
<body>
    <h1>Selamat Datang</h1>
    <p>Ini adalah paragraf pertama
    <p>Ini paragraf kedua</p>
    <div>
        <h2>Bagian Konten</h2>
        <p>Teks di dalam div
    </div>
</body>
</html>
```

**Prompt untuk AI:**
```
Cari semua error di kode HTML ini. Jelaskan setiap error dan
perbaikannya. Tampilkan kode yang sudah diperbaiki.

Kode: [tempel kode di atas]
```

### Kode Bermasalah #3 — JavaScript

```javascript
function hitungTotal(harga, jumlah) {
    diskon = 10;
    total = harga * jumlah * (1 - diskon);
    return total;
}

let hargaBuku = 50000;
let jumlahBeli = 3;
let totalBelanja = hitungTotal(hargaBuku, jumlahBeli);
console.log("Total belanja: " + totalBelanja);
```

**Prompt untuk AI:**
```
Kode JavaScript saya selalu menghasilkan nilai yang salah.
Tolong cek logikanya:

function hitungTotal(harga, jumlah) {
    diskon = 10;
    total = harga * jumlah * (1 - diskon);
    return total;
}

Hitung manual: harga 50000 x 3 = 150000, diskon 10% = harusnya 135000.
Tapi hasilnya aneh. Apa masalahnya?
```

### ✅ Cek Paham
- [ ] Berhasil menemukan semua error di kode #1 (kurung tutup hilang)
- [ ] Berhasil menemukan semua error di kode #2 (tag <p> tidak ditutup)
- [ ] Berhasil menemukan bug di kode #3 (diskon 10 bukan 10%, seharusnya 0.1)
- [ ] Bisa menjelaskan cara kerja debugger AI kepada teman

---

## 📋 Latihan 3: Buat Proposal Proyek Sederhana
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat proposal proyek yang profesional dengan bantuan AI.

### Langkah Kerja
1. Pilih topik proyek yang relevan dengan jurusanmu
2. Gunakan prompt berikut untuk membuat proposal
3. Edit dan sesuaikan hasilnya

### Prompt Utama
```
Buatkan proposal proyek sederhana untuk tugas sekolah dengan format:

Judul Proyek: [pilih salah satu: Website Profil Sekolah / Aplikasi
Sistem Inventaris / Mobile App Absensi / Database Perpustakaan]

Format proposal harus mencakup:
1. Latar Belakang (3 paragraf)
2. Rumusan Masalah (3 pertanyaan)
3. Tujuan Proyek (3 poin)
4. Manfaat (untuk sekolah dan siswa)
5. Alat dan Bahan (hardware + software)
6. Timeline Pengerjaan (4 minggu)
7. Anggaran Biaya (estimasi sederhana)

Buat dalam bahasa Indonesia yang formal tapi mudah dipahami.
```

### Contoh Hasil yang Bagus
```
PROYEK: Sistem Inventaris Barang Laboratorium Komputer
SMK Negeri 1 Jakarta

1. LATAR BELAKANG
Laboratorium komputer SMK Negeri 1 Jakarta memiliki lebih dari
100 unit komputer dan perangkat pendukung lainnya. Saat ini,
pencatatan inventaris masih dilakukan secara manual menggunakan
buku catatan. Hal ini menyebabkan kesulitan dalam melacak
kondisi dan jumlah barang secara real-time...

2. RUMUSAN MASALAH
- Bagaimana cara mencatat barang masuk dan keluar secara efisien?
- Bagaimana memantau kondisi barang secara real-time?
- Bagaimana membuat laporan inventaris secara otomatis?
```

### Variasi Prompt Lanjutan
```
Sekarang buatkan bagian anggaran biaya untuk proyek di atas.
Gunakan format tabel dengan kolom: No, Uraian, Kuantitas,
Harga Satuan, Total. Sertakan minimal 8 item.
```

### ✅ Cek Paham
- [ ] Proposal memiliki minimal 5 bagian utama
- [ ] Timeline realistis untuk pengerjaan 4 minggu
- [ ] Anggaran masuk akal dan terperinci

---

## 📄 Latihan 4: Buat Surat Lamaran PKL
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 10 menit**

### Tujuan
Belajar membuat surat lamaran Praktik Kerja Lapangan yang profesional.

### Prompt Utama
```
Buatkan surat lamaran Praktik Kerja Lapangan (PKL) dengan data berikut:

Nama: [nama lengkap kamu]
Jurusan: [jurusan kamu]
Asal Sekolah: [nama sekolah]
Perusahaan tujuan: PT. Teknologi Nusantara
Posisi yang dilamar: Staff IT Support

Gunakan format surat lamaran resmi yang benar:
- Kepala surat (tanggal, kota)
- Lampiran yang disertakan (CV, transkrip, surat izin)
- Isi surat (paragraf pembuka, alamar melamar, keunggulan, penutup)
- Tanda tangan

Buat dalam bahasa Indonesia formal.
```

### Contoh Hasil yang Bagus
```
Surabaya, 15 Januari 2025

Kepada Yth.
Bapak/Ibu HR Manager
PT. Teknologi Nusantara
Jl. Raya Teknologi No. 100
Surabaya

Dengan hormat,

Yang bertanda tangan di bawah ini:
Nama        : Ahmad Rizki Pratama
NISN        : 0081234567
Jurusan     : Teknik Komputer & Jaringan
Asal Sekolah: SMK Negeri 5 Surabaya

Dengan ini mengajukan lamaran untuk mengikuti Praktik Kerja
Lapangan (PKL) di perusahaan Bapak/Ibu...
```

### Variasi Prompt
```
Sekarang buatkan versi yang lebih singkat (maksimal 1 paragraf
isi surat) tapi tetap profesional. Cocok untuk lamaran via email.
```

### ✅ Cek Paham
- [ ] Surat menggunakan format yang benar
- [ ] Ada minimal 3 lampiran yang disebutkan
- [ ] Bahasa formal dan sopan

---

## 👔 Latihan 5: Buat CV Lulusan SMK + Portofolio
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat CV dan portofolio yang menarik untuk melamar kerja.

### Prompt CV
```
Buatkan CV untuk lulusan SMK dengan format ATS-friendly:

Data Saya:
Nama: [nama kamu]
Jurusan: [jurusan]
Sekolah: [nama sekolah]
Tahun Lulus: 2025
Prestasi: [sebutkan 2-3 prestasi]
Keterampilan: [sebutkan skill yang dimiliki]
Proyek Sekolah: [sebutkan 1-2 proyek]

Format CV harus mencakup:
1. Header (nama, kontak, summary singkat 2 kalimat)
2. Pendidikan
3. Keterampilan Teknis (dengan level: mahir/menengah/pemula)
4. Pengalaman Organisasi/Proyek
5. Sertifikasi (jika ada)
6. Referensi

Buat dalam bahasa Indonesia.
```

### Prompt Portofolio
```
Buatkan deskripsi portofolio online untuk lulusan SMK jurusan
[jurusan]. Sertakan:

1. Bio singkat (3 kalimat, menarik dan profesional)
2. Daftar 5 proyek yang harus ada di portofolio:
   - Judul proyek
   - Deskripsi singkat (2 kalimat)
   - Teknologi yang digunakan
3. Linkdummy untuk GitHub, LinkedIn, dan website pribadi
4. Call-to-action untuk recruiter
```

### Contoh Hasil yang Bagus
```
PROFIL
Ahmad Rizki Pratama | Junior Web Developer
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Lulusan SMK Negeri 5 Surabaya jurusan PPLG dengan semangat
belajar tinggi. Berpengalaman membangun 5+ proyek web selama
sekolah. Siap berkontribusi di tim teknologi yang dinamis.

PENDIDIKAN
🎓 SMK Negeri 5 Surabaya — PPLG (2022-2025)
   • Rata-rata UN: 87.5
   • Juara 2 Lomba Web Design Tingkat Kota (2024)

SKILL TEKNIS
• HTML/CSS ........... ⭐⭐⭐⭐⭐ (Mahir)
• JavaScript ......... ⭐⭐⭐⭐ (Menengah)
• PHP/MySQL .......... ⭐⭐⭐ (Menengah)
• React Dasar ........ ⭐⭐ (Pemula)
```

### ✅ Cek Paham
- [ ] CV memiliki format yang rapi dan terstruktur
- [ ] Ada minimal 5 skill teknis yang disebutkan
- [ ] Portofolio memiliki minimal 3 proyek contoh

---

## 🎤 Latihan 6: Mock Interview — AI Jadi Interviewer
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Berlatih interview kerja dengan AI sebagai interviewer untuk meningkatkan kepercayaan diri.

### Langkah Kerja
1. Gunakan prompt di bawah untuk memulai sesi interview
2. Jawab setiap pertanyaan AI dengan jujur dan percaya diri
3. Setelah selesai, minta AI menilai performamu

### Prompt Memulai Interview
```
Kamu adalah HR Manager di PT. TechCorp Indonesia yang sedang
mencari karyawan untuk posisi Junior Web Developer.

Saya adalah lulusan SMK jurusan PPLG yang baru tamat.
Mulai interview sekarang! Berikan pertanyaan satu per satu,
tunggu jawaban saya sebelum lanjut ke pertanyaan berikutnya.

Mulai dari pertanyaan pembuka, lalu masuk ke pertanyaan teknis,
dan akhiri dengan pertanyaan tentang motivasi kerja.

Setelah 10 pertanyaan selesai, berikan penilaian lengkap:
1. Skor 1-10 untuk setiap pertanyaan
2. Kelebihan jawaban saya
3. Yang perlu diperbaiki
4. Tips untuk interview sesungguhnya
```

### 10 Pertanyaan yang Harus Dijawab
Berikut preview pertanyaan yang mungkin ditanyakan AI:

| No | Kategori | Pertanyaan |
|----|----------|------------|
| 1 | Pembuka | Ceritakan tentang diri Anda singkat |
| 2 | Pembuka | Mengapa tertarik dengan posisi ini? |
| 3 | Teknis | Apa itu HTML, CSS, dan JavaScript? |
| 4 | Teknis | Pernah buat proyek web apa saja? |
| 5 | Teknis | Apa yang dilakukan jika kode tidak bisa jalan? |
| 6 | Teknis | Apa perbedaan array dan object di JS? |
| 7 | Softskill | Ceritakan pengalaman kerja tim |
| 8 | Softskill | Bagaimana kamu menghadapi deadline ketat? |
| 9 | Motivasi | Di mana kamu melihat diri 5 tahun lagi? |
| 10 | Penutup | Apa ada pertanyaan dari Anda? |

### Prompt Setelah Interview
```
Terima kasih untuk interview-nya. Sekarang tolong:

1. Berikan skor untuk setiap pertanyaan (1-10)
2. Jelaskan 3 kelebihan jawaban saya
3. Jelaskan 3 hal yang perlu diperbaiki
4. Berikan contoh jawaban yang lebih baik untuk pertanyaan
   nomor [pilih pertanyaan terlemahmu]
5. Tips praktis untuk interview di dunia nyata
```

### ✅ Cek Paham
- [ ] Berhasil menjawab semua 10 pertanyaan
- [ ] Menerima dan memahami penilaian dari AI
- [ ] Menulis ulang minimal 2 jawaban berdasarkan feedback AI
- [ ] Merasa lebih percaya diri untuk interview sesungguhnya

---

## 💡 Tips Sukses Latihan SMK

### Prompting yang Efektif
- **Spesifik:** Jangan hanya "buatkan CV" → tapi "buatkan CV lulusan SMK PPLG yang melamar posisi web developer"
- **Berikan data diri:** Semakin banyak konteks, semakin bagus hasilnya
- **Minta format:** "Gunakan tabel", "Buat dalam poin", "Format ATS-friendly"

### Kesalahan yang Harus Dihindari
- ❌ Copy-paste hasil AI tanpa diedit
- ❌ Tidak memverifikasi fakta dari hasil AI
- ❌ Mengandalkan AI 100% tanpa pemahaman sendiri
- ❌ Menggunakan prompt yang terlalu pendek/vague

### Tahapan Pengerjaan
1. **Baca** instruksi dengan seksama
2. **Salin** prompt yang diberikan
3. **Tempel** ke AI chatbot
4. **Modifikasi** sesuai data dirimu
5. **Evaluasi** hasil yang diberikan AI
6. **Edit** agar sesuai kebutuhanmu

---

## 🏆 Penilaian Diri

Setelah menyelesaikan semua latihan, berikan penilaian pada diri sendiri:

| Latihan | Selesai? | Kualitas (1-5) | Yang Dipelajari |
|---------|----------|-----------------|-----------------|
| 1. Ringkasan | ☐ | ___ | |
| 2. Debug Kode | ☐ | ___ | |
| 3. Proposal | ☐ | ___ | |
| 4. Surat Lamaran | ☐ | ___ | |
| 5. CV + Portofolio | ☐ | ___ | |
| 6. Mock Interview | ☐ | ___ | |

**Pertanyaan Refleksi:**
1. Latihan mana yang paling berguna untukmu? Kenapa?
2. Apa prompt paling efektif yang kamu temukan?
3. Skill apa yang ingin kamu kembangkan lebih lanjut?

---

> **⬅️ Kembali ke Materi Modul 8** | **Selanjutnya: Modul 9 ➡️**',
  NULL,
  '{"slug":"08-latihan-smk","type":"exercise"}',
  95,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '08-latihan-smk',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-08-latihan-smk',
  'offering-ai-complete',
  'cb-ai-08-latihan-smk',
  'Latihan Modul 8: Prompt Challenge untuk Siswa SMK',
  '08-latihan-smk',
  95,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-09-use-case-kuliah',
  'text',
  'Module 9: Use Case AI untuk Mahasiswa Kuliah',
  '# Module 9: Use Case AI untuk Mahasiswa Kuliah

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan memahami bagaimana AI membantu kegiatan kuliah — mulai dari aktivitas akademik sehari-hari, penulisan skripsi/TA, hingga kegiatan organisasi kampus.

---

## 1. Aktivitas Akademik

## 🔬 Alur Riset Mahasiswa dengan AI

```
┌─────────────────────────────────────────────────────────────────────┐
│              ALUR RISET MAHASISWA DENGAN AI                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  📌 TOPIK      📚 LITERATUR    🔧 METHOD      📊 DATA             │
│  ────────      ────────────    ──────────     ────────            │
│  ┌─────────┐  ┌──────────┐   ┌──────────┐   ┌──────────┐         │
│  │ Brain-  │─▶│ Search   │──▶│ Pilih    │──▶│ Kumpul   │         │
│  │ storm   │  │ Jurnal   │   │ Metode   │   │ Data     │         │
│  └─────────┘  └──────────┘   └──────────┘   └──────────┘         │
│       │            │               │               │                │
│       ▼            ▼               ▼               ▼                │
│  • ChatGPT    • Google       • ChatGPT       • ChatGPT             │
│  • DeepSeek     Scholar      • DeepSeek      • Python/R            │
│  • Gap        • AI tools     • Bandingkan    • Survei              │
│    analysis   • Ringkasan      metode        • Eksperimen          │
│                                                                     │
│  📈 ANALISIS    ✍️ TULIS                                          │
│  ──────────    ─────────                                          │
│  ┌──────────┐ ┌──────────┐                                        │
│  │ Olah     │▶│ Draft &  │                                        │
│  │ Data     │ │ Review   │                                        │
│  └──────────┘ └──────────┘                                        │
│       │            │                                               │
│       ▼            ▼                                               │
│  • Statistik  • ChatGPT                                           │
│  • Python     • Grammarly                                         │
│  • Visual     • IEEE format                                       │
│                                                                     │
│  💡 Selalu verifikasi referensi — AI bisa hallucinate sumber!      │
└─────────────────────────────────────────────────────────────────────┘
```

### Mengapa Mahasiswa Perlu AI?

Mahasiswa menghadapi tantangan unik: jurnal internasional berbahasa Inggris, riset yang kompleks, dan deadline yang padat. AI membantu mengatasi semua ini.

| Aktivitas | Tantangan | Solusi AI |
|-----------|-----------|-----------|
| Membaca jurnal | Bahasa Inggris, istilah teknis | Terjemahan + penjelasan konsep |
| Menulis makalah | Struktur, sitasi, bahasa akademik | Template + review bahasa |
| Analisis data | Rumus statistik kompleks | Penjelasan + kode analisis |
| Riset literatur | Ratusan paper, sulit filter | Ringkasan + rekomendasi |

### Kategori 1: Memahami Jurnal

**Prompt 1 — Terjemahan & Penjelasan Jurnal:**
```
Saya sedang membaca jurnal berikut. Bantu saya:
1. Terjemahkan abstrak ke bahasa Indonesia
2. Jelaskan metodologi penelitian dengan bahasa sederhana
3. Highlight temuan utama
4. Jelaskan istilah teknis yang muncul

[Paste abstrak atau bagian jurnal di sini]
```

**Prompt 2 — Perbandingan Metode:**
```
Bandingkan dua metode penelitian:
- Metode A: Randomized Controlled Trial
- Metode B: Case Study

Buatkan tabel perbandingan: definisi, kelebihan, kekurangan,
contoh bidang yang cocok, dan tingkat keandalan bukti.
Untuk mata kuliah Metodologi Penelitian.
```

**Prompt 3 — Review Kritis Jurnal:**
```
Bantu saya menulis review kritis untuk jurnal ini:
[Judul jurnal dan abstrak]

Yang perlu saya analisis:
1. Apakah sample size memadai?
2. Apakah metodologi sudah valid?
3. Apakah ada bias dalam penelitian?
4. Bagaimana relevansinya dengan studi di Indonesia?
```

> 💡 **Tips:** Selalu sertakan konteks mata kuliah dan topik risetmu agar AI memberikan jawaban yang lebih relevan.

### Kategori 2: Menulis Makalah

**Prompt 4 — Outline Makalah:**
```
Buatkan outline makalah ilmiah:
Judul: "Pemanfaatan Machine Learning untuk Prediksi Cuaca
di Indonesia"
Jumlah halaman: 15-20 halaman
Format: IEEE

Struktur yang dibutuhkan:
- Abstract
- Introduction
- Literature Review
- Methodology
- Results & Discussion
- Conclusion
- References (minimal 15 sumber)
```

**Prompt 5 — Review Tata Bahasa:**
```
Tolong review bahasa Inggris dari paragraf makalah saya.
Perbaiki grammar, tenses, dan penggunaan istilah akademik.
Jelaskan perubahan yang dibuat:

"In this research, we are conducted an experiment to measure
the performance of our proposed algorithm. The results shows
that our method is better than existing method."
```

**Prompt 6 — Daftar Pustaka:**
```
Bantu saya membuat daftar pustaka dalam format IEEE
untuk topik "Natural Language Processing untuk Bahasa Indonesia".
Berikan 10 referensi dari paper terbaru (2022-2025).
```

### Kategori 3: Analisis Data

**Prompt 7 — Analisis Statistik:**
```
Saya punya data survei 200 responden tentang kepuasan
mahasiswa terhadap layanan perpustakaan. Variabel:
- Tingkat kepuasan (1-5)
- Frekuensi kunjungan (kali/minggu)
- Usia responden

Apa tes statistik yang tepat untuk menganalisis data ini?
Berikan penjelasan dan contoh kode Python/R.
```

**Prompt 8 — Kode Analisis Data:**
```
Tolong buatkan kode Python untuk:
1. Import data dari CSV
2. Deskriptif statistik (mean, median, std dev)
3. Visualisasi histogram untuk variabel numerik
4. Uji normalitas (Shapiro-Wilk)
5. Uji korelasi (Pearson)

Gunakan pandas, matplotlib, dan scipy.
```

```python
import pandas as pd
import matplotlib.pyplot as plt
from scipy import stats

# Load data
df = pd.read_csv(''data_survei.csv'')

# Deskriptif statistik
print("=== Deskriptif Statistik ===")
print(df.describe())

# Uji normalitas
for col in df.select_dtypes(include=''number'').columns:
    stat, p_value = stats.shapiro(df[col])
    print(f"\n{col}: statistic={stat:.4f}, p-value={p_value:.4f}")
    print(f"  Normal: {''Ya'' if p_value > 0.05 else ''Tidak''}")

# Korelasi
print("\n=== Matriks Korelasi ===")
print(df.corr())
```

### Kategori 4: Riset & Studi Literatur

**Prompt 9 — Systematic Literature Review:**
```
Saya要做 systematic literature review tentang
"Adopsi E-learning di Perguruan Tinggi Indonesia".

Bantu saya:
1. Tentukan search string untuk Google Scholar
2. Buat PRISMA flow diagram (deskripsi)
3. Kriteria inklusi dan eksklusi
4. Template untuk mencatat data dari setiap paper
```

**Prompt 10 — Matriks Literatur:**
```
Buatkan matriks literatur review dengan kolom:
- Penulis & Tahun
- Judul Penelitian
- Metodologi
- Sample
- Hasil Utama
- Keterbatasan
- Relevansi dengan topik saya

Saya punya 5 paper berikut: [daftar paper]
```

---

## 2. Skripsi & Tugas Akhir

### 📅 Timeline Skripsi Visual (Semester 1-2)

```
┌─────────────────────────────────────────────────────────────────────┐
│                 TIMELINE SKRIPSI (2 SEMESTER)                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  SEMESTER 1                                                         │
│  ════════════                                                       │
│                                                                     │
│  BULAN 1-2          BULAN 3-4          BULAN 5-6                   │
│  ┌──────────┐      ┌──────────┐       ┌──────────┐                │
│  │ 🎯 Topik │────▶│ 📄 Pro-  │────▶  │ 🔬 Mulai │                │
│  │ & Proposal│      │ posal    │       │ Riset    │                │
│  └──────────┘      └──────────┘       └──────────┘                │
│       │                 │                   │                       │
│       ▼                 ▼                   ▼                       │
│  • Brainstorm       • Tulis            • Kumpul data               │
│  • Gap analysis       proposal         • Eksperimen                │
│  • Konsul dosen     • Review dosen     • Coding                    │
│  • Judul final      • Sidang proposal  • Analisis                  │
│                                                                     │
│  SEMESTER 2                                                         │
│  ════════════                                                       │
│                                                                     │
│  BULAN 7-8          BULAN 9-10         BULAN 11-12                 │
│  ┌──────────┐      ┌──────────┐       ┌──────────┐                │
│  │ 📊 Hasil │────▶│ ✍️ Tulis │────▶  │ 🎤 SIDANG│                │
│  │ & Evaluasi│      │ Skripsi  │       │ FINAL! 🎉│                │
│  └──────────┘      └──────────┘       └──────────┘                │
│       │                 │                   │                       │
│       ▼                 ▼                   ▼                       │
│  • Analisis          • Draft            • Presentasi                │
│    data                lengkap          • Tanya jawab              │
│  • Evaluasi          • Review           • Perbaikan                │
│    model               bahasa           • Wisuda! 🎓              │
│  • Bandingkan        • Format                                  │
│    baseline           akademik                                  │
│                                                                     │
│  💡 AI membantu di SETIAP tahap — dari topik hingga sidang!       │
└─────────────────────────────────────────────────────────────────────┘
```

### Tantangan Utama Skripsi

| Tahap | Tantangan | Bantuan AI |
|-------|-----------|------------|
| Topik | Belum tahu mau riset apa | Brainstorming topik + gap |
| Proposal | Menyusun latar belakang | Review + perbaikan argumen |
| Coding | Implementasi metode | Debug + optimasi kode |
| Penulisan | Bahasa akademik yang baik | Review grammar & format |
| Presentasi | Sidang skripsi | Simulasi tanya jawab |

### Kategori 5: Menentukan Topik

**Prompt 11 — Brainstorming Topik:**
```
Saya mahasiswa S1 Informatika, hobi di bidang machine learning
dan mobile app development. Topik skripsi yang relevan dengan
tren 2024-2025 dan bisa diselesaikan dalam 6 bulan?

Buatkan 5 rekomendasi topik dengan:
- Judul yang diusulkan
- Rumusan masalah
- Metode yang bisa digunakan
- Ketersediaan data
- Tingkat kesulitan (1-5)
```

**Prompt 12 — Gap Analysis:**
```
Tolong bantu saya menemukan research gap untuk topik:
"Sentiment Analysis untuk Review Marketplace Indonesia".

1. Apa yang sudah banyak diteliti?
2. Apa yang masih kurang dari penelitian sebelumnya?
3. Apa peluang penelitian baru?
4. Dataset apa yang tersedia?
```

### Kategori 6: Coding Skripsi

**Prompt 13 — Implementasi Model:**
```
Saya sedang mengerjakan skripsi tentang text classification.
Berikut kode saya yang error:

\`\`\`python
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.naive_bayes import MultinomialNB

vectorizer = TfidfVectorizer()
X_train = vectorizer.fit_transform(train_data)
model = MultinomialNB()
model.fit(X_train, train_labels)

# Error di sini
X_test = vectorizer.transform(test_data)
predictions = model.predict(X_test)
print(classification_report(test_labels, predictions))
\`\`\`

Error: NameError: name ''classification_report'' is not defined
Tolong perbaiki dan jelaskan.
```

**Prompt 14 — Optimasi Kode:**
```
Kode training model saya berjalan sangat lambat (data 50K rows).
Bagaimana cara mengoptimasi pipeline berikut?

[Paste kode preprocessing + training]

Berikan saran untuk:
1. Parallel processing
2. Memory optimization
3. Strategi chunking untuk data besar
```

### Kategori 7: Metodologi

**Prompt 15 — Pilihan Metode:**
```
Penelitian saya: "Prediksi Dropout Mahasiswa Menggunakan ML"

Untuk tipe data: demografis, akademik, keuangan
Target: biner (dropout / tidak)

Bandingkan metode yang relevan:
- Logistic Regression
- Random Forest
- XGBoost
- Neural Network

Buatkan tabel perbandingan: asumsi, kelebihan, kekurangan,
dan rekomendasi untuk studi saya.
```

---

## 3. Organisasi Kampus

### ✍️ Academic Writing Pipeline

```
┌─────────────────────────────────────────────────────────────────────┐
│             ACADEMIC WRITING PIPELINE DENGAN AI                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────┐   ┌─────────┐   ┌─────────┐   ┌─────────┐          │
│  │ 📋      │──▶│ ✍️      │──▶│ 🤖      │──▶│ 📄      │          │
│  │ OUTLINE │   │ DRAFT   │   │ REVIEW  │   │ FINAL   │          │
│  └─────────┘   └─────────┘   └─────────┘   └─────────┘          │
│       │             │             │             │                   │
│       ▼             ▼             ▼             ▼                   │
│  ┌─────────┐   ┌─────────┐   ┌─────────┐   ┌─────────┐          │
│  │ChatGPT  │   │ Tulis   │   │ChatGPT  │   │ Format  │          │
│  │generate │   │ bebas   │   │review   │   │ final   │          │
│  │struktur │   │ dulu    │   │ grammar │   │ + kirim │          │
│  └─────────┘   └─────────┘   └─────────┘   └─────────┘          │
│                                                                     │
│  ⚠️  ATURAN PENTING:                                               │
│  1. AI boleh bantu outline & review, TAPI kamu yang tulis draft!  │
│  2. Selalu verifikasi data & referensi dari AI                    │
│  3. Cek plagiarisme sebelum submit (gunakan Turnitin/dupli checker)│
│  4. Format sesuai panduan kampus (IEEE, APA, atau lainnya)       │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### 🧰 Tool Comparison untuk Pekerjaan Akademik

```
┌──────────────────────────────────────────────────────────────────────┐
│            PERBANDINGAN TOOL UNTUK AKTIVITAS AKADEMIK               │
├──────────────────┬────────────────────┬──────────────────────────────┤
│  AKTIVITAS       │  TOOL REKOMENDASI  │  CATATAN                     │
├──────────────────┼────────────────────┼──────────────────────────────┤
│ 📚 Membaca Jurnal│ ChatGPT + Gemini   │ Upload PDF, minta ringkasan  │
│ ✍️ Menulis Makalah│ ChatGPT + Grammarly│ AI untuk draft, Grammarly    │
│                  │                    │ untuk grammar final          │
│ 📊 Analisis Data │ ChatGPT + Python   │ Generate kode analisis       │
│ 🔍 Literatur     │ Semantic Scholar   │ + ChatGPT untuk ringkasan    │
│    Review        │ + ChatGPT          │                              │
│ 📐 Metodologi    │ ChatGPT + DeepSeek │ Bandingkan metode penelitian │
│ 💻 Coding Skripsi│ GitHub Copilot     │ Auto-complete + debugging    │
│ 📄 Sidang        │ ChatGPT + Gamma AI │ Simulasi Q&A + buat slide   │
│ 📝 Dokumentasi   │ Notion AI + ChatGPT│ Organisasi & penulisan       │
└──────────────────┴────────────────────┴──────────────────────────────┘

  🎯 Strategy: Gunakan ChatGPT sebagai "AI hub" + tool spesifik
     untuk aktivitas tertentu. Kombinasi = hasil terbaik!
```

### Kategori 8: Proposal Kegiatan

**Prompt 16 — Proposal Formal:**
```
Buatkan proposal kegiatan untuk Himpunan Mahasiswa Teknik Informatika.
Kegiatan: "Seminar Nasional AI & Cybersecurity"
Bentuk: proposal formal 5 halaman
Sertakan:
1. Latar belakang (dengan data statistik)
2. Tujuan dan sasaran
3. Susunan panitia dan struktur organisasi
4. Timeline pelaksanaan (Gantt chart sederhana)
5. Rencana anggaran biaya (tabel detail)
6. Sponsorship plan
7. Dokumentasi dan pelaporan
```

**Prompt 17 — Proposal Sponsorship:**
```
Buatkan proposal sponsorship untuk seminar nasional.
Target sponsor: startup teknologi lokal
Tawaran untuk sponsor: branding, booth, speaking slot
Estimasi budget: Rp 15.000.000
Format: email bisnis yang persuasif
```

### Kategori 9: Dokumen Resmi

**Prompt 18 — Surat Resmi:**
```
Buatkan surat undangan resmi dari Himpunan Mahasiswa
Informatika kepada Dekan Fakultas Teknik.
Acara: Wisuda Virtual Kreatif
Tanggal: 15 Maret 2025
Format: kop surat, nomor surat, lampiran acara
```

**Prompt 19 — Notulensi Rapat:**
```
Bantu saya merapikan notulensi rapat organisasi kampus:

Catatan kasar saya:
- rapat rabu lalu, bahas acara 17-an
- divisi acara: koordinator Fajar, minta 5 orang volunteer
- divisi humas: bikin poster, deadline jumat
- anggaran: minta dana dari BEM Rp 2 juta
- ada kendala: tempat belum pasti, minta izin ke rektorat

Buatkan notulensi formal dengan: pembahasan, keputusan,
tanggung jawab, dan deadline masing-masing.
```

---

## Ringkasan Prompt per Kategori

| Kategori | Aktivitas | Contoh Prompt |
|----------|-----------|---------------|
| Jurnal | Pahami penelitian | "Terjemahkan & jelaskan abstrak jurnal ini" |
| Makalah | Tulis paper | "Buat outline makalah IEEE tentang [topik]" |
| Analisis Data | Olah data riset | "Buat kode Python untuk analisis statistik" |
| Literatur | Tinjauan pustaka | "Buat systematic review framework untuk [topik]" |
| Topik Skripsi | Cari ide riset | "Rekomendasikan 5 topik skripsi untuk [bidang]" |
| Coding Skripsi | Implementasi | "Perbaiki kode [bahasa] untuk [metode]" |
| Metodologi | Rancang riset | "Bandingkan metode [A] vs [B] untuk [studi]" |
| Proposal | Kegiatan kampus | "Buat proposal seminar nasional [tema]" |
| Dokumen Resmi | Administrasi | "Buat surat undangan resmi untuk [acara]" |

---

## Key Takeaways

1. **AI mempercepat riset** — dari membaca jurnal hingga analisis data
2. **Gunakan AI untuk brainstorming** — terutama saat mencari topik skripsi
3. **Selalu verifikasi referensi** — AI bisa "hallucinate" sumber yang tidak ada
4. **Gabungkan AI dengan keahlianmu** — AI membantu eksekusi, kamu yang mengarahkan
5. **Dokumentasi organisasi jadi lebih mudah** — proposal, surat, notulensi

---

## Practice Exercises

1. **Baca Jurnal:** Ambil satu jurnal dari Google Scholar tentang bidangmu. Gunakan AI untuk menjelaskan metodologi dan temuan utamanya.

2. **Buat Outline Skripsi:** Jika sudah punya ide topik, gunakan AI untuk membuat outline proposal skripsi yang lengkap.

3. **Analisis Data:** Siapkan dataset sederhana (bisa dari Kaggle). Gunakan AI untuk membuat kode analisis statistik dasar.

4. **Tulis Makalah:** Mulai draft makalah ilmiah pertamamu. Gunakan AI untuk review tata bahasa dan struktur.

5. **Proposal Kegiatan:** Minta AI membantu membuat proposal kegiatan untuk organisasi kampus.

---

## Next Module

👉 **Module 10: Use Case AI untuk Kerja** — Membahas bagaimana AI membantu produktivitas kerja, analisis data bisnis, manajemen proyek, dan pengembangan karir.',
  NULL,
  '{"slug":"09-use-case-kuliah","type":"theory"}',
  100,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '09-use-case-kuliah',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-09-use-case-kuliah',
  'offering-ai-complete',
  'cb-ai-09-use-case-kuliah',
  'Module 9: Use Case AI untuk Mahasiswa Kuliah',
  '09-use-case-kuliah',
  100,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-09-latihan-kuliah',
  'text',
  'Latihan Modul 9: Prompt Challenge untuk Mahasiswa Kuliah',
  '# 🎯 Latihan Modul 9: Prompt Challenge untuk Mahasiswa Kuliah

Latihan praktis untuk mahasiswa yang ingin memanfaatkan AI dalam kegiatan akademik. Dari menulis makalah hingga simulasi sidang skripsi!

> **Waktu total: ±100 menit** | **Total latihan: 6 aktivitas**
> **Catatan:** Kerjakan dengan laptop/komputer. Siapkan Google Docs atau editor teks untuk menyimpan hasil.

---

## 📑 Latihan 1: Buat Outline Makalah dari 3 Topik Berbeda
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menggunakan AI untuk membuat kerangka/outline makalah akademik secara cepat dan terstruktur.

### Langkah Kerja
1. Pilih 3 topik dari berbagai jurusan
2. Gunakan prompt berikut untuk setiap topik
3. Bandingkan kualitas outline dari setiap topik

### Prompt Topik 1 — Teknologi
```
Saya mahasiswa [jurusan] semester [X]. Saya ingin menulis makalah
tentang: "Dampak Penggunaan AI dalam Proses Belajar Mengajar"

Buatkan outline makalah lengkap dengan:
1. Judul yang menarik dan akademis
2. Abstrak (3-4 kalimat)
3. Pendahuluan (latar belakang, rumusan masalah, tujuan)
4. Tinjauan Pustaka (4-5 sub-bahasan)
5. Metode Penelitian
6. Hasil dan Pembahasan (4-5 poin)
7. Kesimpulan dan Saran
8. Daftar Pustaka (5 referensi minimal tahun 2020)

Format: Makalah Ilmiah
Bahasa: Indonesia
```

### Prompt Topik 2 — Kesehatan
```
Buatkan outline makalah tentang: "Pengaruh Pola Makan Terhadap
Produktivitas Mahasiswa selama Skripsi"

Struktur harus sesuai standar jurnal nasional:
- Judul
- Abstrak (struktur: latar belakang, tujuan, metode, hasil, simpulan)
- Kata Kunci (5 kata)
- Pendahuluan dengan 3 rumusan masalah
- Tinjauan Pustaka (minimal 4 sub-bab)
- Metode (pendekatan, teknik pengumpulan data, analisis)
- Pembahasan
- Simpulan
- Daftar Pustaka (minimal 5 jurnal)

```

### Prompt Topik 3 — Bisnis
```
Buatkan outline makalah bisnis tentang: "Strategi Digital Marketing
UMMkm di Era Pasca-Pandemi"

Yang harus ada:
1. Judul (maksimal 15 kata)
2. Abstrak 200 kata
3. Pendahuluan (latar belakang → masalah → tujuan)
4. Kajian Teori (3 konsep utama yang relevan)
5. Analisis Situasi (data dan fakta terkini)
6. Strategi yang Direkomendasikan (minimal 5 strategi)
7. Implementasi Roadmap (timeline 3-6 bulan)
8. Kesimpulan
9. Daftar Pustaka 7 sumber

```

### Contoh Hasil Outline yang Baik
```
JUDUL: Dampak Penggunaan Kecerdasan Buatan (AI) terhadap
Efektivitas Proses Belajar Mengajar di Perguruan Tinggi

BAB I PENDAHULUAN
  1.1 Latar Belakang
      - Perkembangan AI di dunia pendidikan global
      - Adopsi AI di Indonesia pasca-COVID-19
      - Kesenjangan pengetahuan tentang efektivitas AI
  1.2 Rumusan Masalah
      a. Bagaimana penggunaan AI mempengaruhi hasil belajar?
      b. Apa tantangan implementasi AI di kampus?
      c. Bagaimana persepsi mahasiswa terhadap AI?
  1.3 Tujuan Penelitian

BAB II TINJAUAN PUSTAKA
  2.1 Pengertian Kecerdasan Buatan
  2.2 AI dalam Pendidikan (AIEd)
  2.3 Teori Pembelajaran Konstruktivisme
  2.4 Studi Terdahulu

BAB III METODE PENELITIAN
  ...
```

### ✅ Cek Paham
- [ ] Outline memiliki minimal 5 bab utama
- [ ] Setiap bab memiliki sub-bab yang jelas
- [ ] Bisa menjelaskan perbedaan struktur makalah antar jurusan

---

## 📊 Latihan 2: Analisis 2 Jurnal Penelitian dengan AI
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menganalisis jurnal penelitian dengan bantuan AI untuk memahami metode dan temuan penelitian.

### Langkah Kerja
1. Cari 2 jurnal dari Google Scholar (topik bebas)
2. Salin abstrak + kesimpulan jurnal ke AI
3. Gunakan prompt berikut

### Prompt Analisis Jurnal #1
```
Saya akan menyalin abstrak dan bagian penting dari sebuah jurnal
penelitian. Tolong analisis dengan format berikut:

1. RINGKASAN (3 kalimat)
2. METODE PENELITIAN (jenis, sampel, teknik analisis)
3. TEMUAN UTAMA (3 poin)
4. KEKUATAN PENELITAN (2-3 poin)
5. KELEMAHAN (2-3 poin)
6. RELEVANSI dengan topik: [topik tugas kamu]
7. PERTANYAAN KRITIS (3 pertanyaan tentang metodologi)

Abstrak jurnal:
[tempel abstrak di sini]

Kesimpulan:
[tempel kesimpulan di sini]
```

### Prompt Analisis Jurnal #2 — Perbandingan
```
Saya punya 2 jurnal penelitian. Bandingkan keduanya:

JURNAL 1:
Judul: [judul]
Metode: [metode]
Temuan: [temuan utama]

JURNAL 2:
Judul: [judul]
Metode: [metode]
Temuan: [temuan utama]

Buatkan perbandingan dalam format tabel dengan kolom:
Aspek | Jurnal 1 | Jurnal 2

Aspek yang dibandingkan:
- Judul & Fokus Penelitian
- Metodologi
- Sampel/Peneliti
- Temuan Utama
- Keterbatasan
- Kontribusi ke Ilmu Pengetahuan
```

### Contoh Hasil Analisis
```
JURNAL: "Pengaruh Belajar Daring terhadap Prestasi Akademik..."

1. RINGKASAN
Penelitian ini mengevaluasi dampak pembelajaran daring terhadap
prestasi mahasiswa selama pandemi COVID-19 di 3 universitas
di Jawa Timur. Menggunakan kuantitatif korelasional.

2. METODE
- Jenis: Kuantitatif korelasional
- Sampel: 350 mahasiswa
- Instrumen: Kuesioner Likert 5 poin
- Analisis: Regresi linear berganda

3. TEMUAN
✅ Akses internet berpengaruh signifikan (β=0.42, p<0.01)
✅ Motivasi belajar memediasi hubungan (β=0.31)
❌ Faktor ekonomi tidak signifikan secara statistik

4. KEKUATAN
+ Sampel cukup besar (n=350)
+ Multi-instansi (generalisasi lebih baik)

5. KELEMAHAN
- Hanya di Jawa Timur
- Self-reported data (potensi bias)
```

### ✅ Cek Paham
- [ ] Bisa mengidentifikasi metode penelitian dari jurnal
- [ ] Bisa menemukan kekuatan dan kelemahan penelitian
- [ ] Bisa membandingkan 2 jurnal secara sistematis

---

## ❓ Latihan 3: Buat 5 Pertanyaan Riset yang Bagus
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 10 menit**

### Tujuan
Belajar merumuskan pertanyaan riset yang baik dan bisa diteliti.

### Prompt Utama
```
Saya mahasiswa [jurusan] yang ingin menulis skripsi/tesis.
Topik yang saya minati: [topik].

Buatkan 5 pertanyaan riset yang memenuhi kriteria SMART:
- Specific (spesifik)
- Measurable (bisa diukur)
- Achievable (bisa dicapai)
- Relevant (relevan dengan bidang)
- Time-bound (ada batas waktu)

Untuk setiap pertanyaan, berikan:
1. Pertanyaan riset
2. Variabel yang terlibat
3. Metode yang cocok untuk menjawabnya
4. Dataset/sumber data yang dibutuhkan
5. Potensi kontribusi jika pertanyaan ini terjawab
```

### Contoh Hasil
```
Topik: Penggunaan AI dalam Pendidikan

PERTANYAAN 1:
"Bagaimana penggunaan ChatGPT mempengaruhi kualitas tulisan
esai mahasiswa S1 Ilmu Komunikasi Universitas X tahun 2025?"

Variabel:
- IV: Frekuensi penggunaan ChatGPT (jam/minggu)
- DV: Skor kualitas esai (rubrik penilaian dosen)
- KV: IPK, semester

Metode: quasi-experiment dengan pre-test dan post-test
Data: 60 mahasiswa, rubrik penilaian esai 5 aspek
Kontribusi: Panduan penggunaan AI yang bertanggung jawab
            di perguruan tinggi
```

### Latihan Tambahan — Evaluasi Pertanyaan Riset
```
Berikut 3 pertanyaan riset. Evaluasi mana yang BAIK dan mana
yang PERLU DIPERBAIKI:

A. "Apakah AI bagus untuk pendidikan?"
B. "Bagaimana penggunaan AI writing assistant mempengaruhi
    kemandirian belajar mahasiswa S1 Pendidikan Bahasa
    Inggris di Universitas Y selama semester Ganjil 2025?"
C. "AI itu kapan ya bisa menggantikan guru?"

Untuk pertanyaan yang kurang bagus, bantu saya perbaiki.
```

### ✅ Cek Paham
- [ ] Semua pertanyaan memenuhi kriteria SMART
- [ ] Bisa menjelaskan variabel dalam pertanyaan riset
- [ ] Bisa mengevaluasi kualitas pertanyaan riset

---

## 🎤 Latihan 4: Simulasi Sidang Skripsi — AI Jadi Penguji
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Berlatih mempresentasikan dan mempertahankan topik skripsi di depan penguji virtual.

### Langkah Kerja
1. Siapkan topik skripsi kamu (atau gunakan topik contoh)
2. Gunakan prompt berikut untuk memulai simulasi sidang
3. Presentasikan topikmu dan jawab pertanyaan AI

### Prompt Memulai Simulasi Sidang
```
Kamu adalah dosen penguji sidang skripsi S1 yang tegas tapi
adil. Saya adalah mahasiswa yang akan mempertahankan skripsi
dengan judul: "[judul skripsi kamu]".

Aturan simulasi:
1. Mulai dengan menanyakan kejelasan judul
2. Tanyakan alasan pemilihan topik
3. Uji pemahaman tentang metodologi
4. Tanyakan kontribusi penelitian
5. Cari kelemahan dalam kerangka berpikir
6. Setelah 8-10 pertanyaan, berikan:
   - Skor penilaian (1-100)
   - Kekuatan presentasi
   - Yang perlu diperbaiki
   - Tips menghadapi sidang sesungguhnya

Mulai sekarang!
```

### Prompt Lanjutan — Fokus Metodologi
```
Sekarang fokuskan pertanyaan ke bagian metodologi:
- Validitas instrumen
- Teknik sampling
- Analisis data
- Keterbatasan penelitian
- Etika penelitian

Tanyakan 5 pertanyaan teknis tentang metodologi.
```

### Contoh Interaksi Sidang
```
PENGUJI: "Silakan presentasikan topik skripsi Anda."

MAHASISWA: "Judul skripsi saya adalah ''Analisis Sentimen
Ulasan Pengguna Aplikasi Belajar Online di Play Store
menggunakan Metode Naive Bayes''..."

PENGUJI: "Tertarik dengan judul Anda. Tapi saya punya
pertanyaan: Mengapa menggunakan Naive Bayes dan bukan
SVM atau Random Forest? Apa dasar pemilihan algoritma ini?"

PENGUJI: [menunggu jawaban]

... (lanjut ke pertanyaan berikutnya)

PENILAIAN:
Skor: 78/100
Kekuatan:
+ Penguasaan topik cukup baik
+ Argumen metodologi logis
Yang perlu diperbaikan:
- Perluas tinjauan pustaka tentang SVM
- Jelaskan lebih jelas limitasi dataset
Tips: Siapkan jawaban untuk "mengapa bukan metode lain?"
```

### ✅ Cek Paham
- [ ] Berhasil menjawab minimal 8 pertanyaan penguji
- [ ] Memahami umpan balik dari AI penguji
- [ ] Bisa memperbaiki presentasi berdasarkan feedback

---

## 📚 Latihan 5: Buat Literature Review 5 Paper
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar menyusun literature review yang sistematis dari beberapa paper penelitian.

### Langkah Kerja
1. Pilih topik penelitian
2. Cari 5 paper dari Google Scholar
3. Gunakan prompt berikut untuk membuat literature review

### Prompt Literature Review
```
Saya sedang menulis literature review untuk skripsi tentang
"[topik]". Saya punya 5 paper berikut:

PAPER 1:
Judul: [judul]
Penulis: [penulis]
Tahun: [tahun]
Temuan: [temuan utama]

PAPER 2: [format sama]

... (ulangi untuk 5 paper)

Buatkan literature review dengan struktur:

1. PENDAHULUAN (2 paragraf)
   - Mengapa topik ini penting
   - State of the art saat ini

2. ANALISIS PER BIDANG
   - Kelompokkan paper berdasarkan tema/pendekatan
   - Bandingkan temuan antar paper
   - Identifikasi gap penelitian

3. SINTESIS (1-2 paragraf)
   - Pola umum dari semua paper
   - Kontradiksi yang ditemukan
   - Keunikan penelitian yang akan saya lakukan

4. KESIMPULAN (1 paragraf)
   - Relevansi dengan penelitian saya

Gunakan bahasa akademik Indonesia. Setiap paper harus
dikutip minimal 2 kali dalam teks.
```

### Contoh Hasil Sintesis
```
SINTESIS

Dari kelima paper yang dianalisis, terdapat pola umum yang
menunjukkan bahwa AI-based tutoring system mampu meningkatkan
hasil belajar sebesar 15-30% dibandingkan metode konvensional
(Paper 1, 3, 4). Namun, Paper 2 menemukan bahwa efektivitas
sangat bergantung pada literasi digital siswa. Sementara itu,
Paper 5 menyoroti aspek etika yang sering terabaikan.

Kesenjangan penelitian (research gap) yang teridentifikasi:
Belum ada penelitian yang secara spesifik mengukur dampak
AI tutoring terhadap kemandirian belajar di konteks Indonesia,
terutama di perguruan tinggi negeri. Inilah yang menjadi
dasar penelitian yang akan dilakukan.
```

### ✅ Cek Paham
- [ ] Literature review memiliki minimal 3 bagian
- [ ] Setiap paper dikutip minimal 2 kali
- [ ] Bisa mengidentifikasi research gap

---

## 📈 Latihan 6: Analisis Data CSV Sederhana dengan AI
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar menggunakan AI untuk menganalisis data mentah dari file CSV.

### Langkah Kerja
1. Siapkan file CSV (bisa buat sendiri atau unduh sample)
2. Salin beberapa baris data ke AI
3. Gunakan prompt berikut untuk analisis

### Buat Data Sample
Buat file CSV sederhana di Google Sheets atau Notepad:

```csv
Nama,Mata_Kuliah,Semester,Nilai_UAS,Nilai_UTS,Jumlah_Absen
Andi,Pemrograman Web,4,85,78,2
Budi,Basis Data,4,72,68,5
Citra,Algoritma,3,90,88,0
Dina,Jaringan Komputer,4,65,60,8
Eko,Pemrograman Web,4,78,75,3
Fani,Basis Data,3,92,90,1
Gita,Algoritma,4,55,50,10
Hadi,Jaringan Komputer,3,80,76,4
Iwan,Pemrograman Web,3,88,82,1
Joko,Basis Data,4,70,65,6
```

### Prompt Analisis
```
Berikut data nilai mahasiswa dalam format CSV:

Nama,Mata_Kuliah,Semester,Nilai_UAS,Nilai_UTS,Jumlah_Absen
Andi,Pemrograman Web,4,85,78,2
Budi,Basis Data,4,72,68,5
[...data lengkap...]

Tolong analisis dengan format:

1. RINGKASAN STATISTIK
   - Rata-rata nilai per mata kuliah
   - Mahasiswa dengan nilai tertinggi & terendah
   - Korelasi antara absensi dan nilai

2. TEMUAN MENARIK (5 temuan)
   - Pola yang ditemukan
   - Outlier (data tidak wajar)

3. VISUALISASI SUGESTI
   - Jenis grafik apa yang cocok untuk data ini?

4. PREDIKSI
   - Mahasiswa mana yang perlu perhatian khusus?
   - Apa yang bisa dilakukan untuk meningkatkan nilai?

5. REKOMENDASI
   - Untuk dosen
   - Untuk mahasiswa
```

### Prompt Lanjutan — Klasifikasi
```
Berdasarkan data di atas, buatkan klasifikasi mahasiswa
menjadi 3 kategori:

1. KATEGORI A (Prestasi Tinggi): Nilai rata-rata ≥ 80
   dan absen ≤ 2
2. KATEGORI B (Sedang): Nilai rata-rata 65-79
3. KATEGORI C (Perlu Bimbingan): Nilai < 65 atau absen > 5

Untuk setiap kategori:
- Daftar nama mahasiswa
- Karakteristik umum
- Rekomendasi tindak lanjut
```

### ✅ Cek Paham
- [ ] Bisa membuat file CSV sendiri
- [ ] Bisa menjelaskan 3 temuan utama dari data
- [ ] Bisa merekomendasikan grafik yang tepat untuk visualisasi

---

## 💡 Tips Sukses Latihan Kuliah

### Untuk Penulisan Akademik
- **Jangan pernah copy-paste** hasil AI langsung ke makalah
- **Verifikasi selalu** referensi dan sitasi dari AI
- **Gunakan AI sebagai starting point**, bukan satu-satunya sumber
- **Cek plagiarisme** sebelum提交makalah

### Prompting untuk Akademik
- Selalu sebutkan **tingkat akademik** (S1/S2/S3)
- Tentukan **gaya bahasa** (formal/ilmiah/populer)
- Berikan **konteks** tentang jurusan dan universitas
- Minta **daftar referensi** dari jurnal terpercaya

### Kesalahan Umum Mahasiswa
- ❌ Percaya 100% pada daftar pustaka dari AI (bisa fiktif!)
- ❌ Tidak memahami metodologi yang dipilih
- ❌ Hanya membaca abstrak jurnal
- ❌ Tidak bisa menjelaskan mengapa memilih metode tertentu

### Strategi Belajar Efektif
1. Baca jurnal sendiri → minta AI bantu analisis
2. Buat draft sendiri → minta AI bantu perbaiki
3. Pahami konsep → gunakan AI untuk memperdalam
4. Latihan presentasi → minta AI jadi penguji

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Waktu (menit) |
|---------|----------|-----------------|---------------|
| 1. Outline Makalah | ☐ | ___ | ___ |
| 2. Analisis Jurnal | ☐ | ___ | ___ |
| 3. Pertanyaan Riset | ☐ | ___ | ___ |
| 4. Simulasi Sidang | ☐ | ___ | ___ |
| 5. Literature Review | ☐ | ___ | ___ |
| 6. Analisis Data CSV | ☐ | ___ | ___ |

**Refleksi Akhir:**
1. Bagaimana AI membantu mempercepat pekerjaan akademikmu?
2. Batasan apa yang kamu temukan dari penggunaan AI?
3. Bagaimana kamu akan menggunakan AI secara etis di kuliah?

---

> **⬅️ Kembali ke Materi Modul 9** | **Selanjutnya: Modul 10 ➡️**',
  NULL,
  '{"slug":"09-latihan-kuliah","type":"exercise"}',
  105,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '09-latihan-kuliah',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-09-latihan-kuliah',
  'offering-ai-complete',
  'cb-ai-09-latihan-kuliah',
  'Latihan Modul 9: Prompt Challenge untuk Mahasiswa Kuliah',
  '09-latihan-kuliah',
  105,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-10-use-case-kerja',
  'text',
  'Module 10: Use Case AI untuk Dunia Kerja',
  '# Module 10: Use Case AI untuk Dunia Kerja

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan memahami bagaimana AI meningkatkan produktivitas di tempat kerja — dari email dan meeting notes hingga analisis data bisnis dan pengembangan karir.

---

## 1. Produktivitas Kerja

### 💼 Productivity Stack: Alur Kerja Harian

```
┌─────────────────────────────────────────────────────────────────────┐
│              PRODUCTIVITY STACK — ALUR KERJA HARIAN                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ☀️ PAGI              🤝 SIANG              🌙 SORE                │
│  ════════              ═══════              ═══════                │
│  ┌──────────┐        ┌──────────┐        ┌──────────┐             │
│  │ 📧 EMAIL │───────▶│ 🤝 MEET- │───────▶│ 📊 RE-   │             │
│  │ & Tasks  │        │   ING    │        │   PORT   │             │
│  └──────────┘        └──────────┘        └──────────┘             │
│       │                   │                    │                    │
│       ▼                   ▼                    ▼                    │
│  ┌──────────┐        ┌──────────┐        ┌──────────┐             │
│  │ChatGPT:  │        │ChatGPT:  │        │ChatGPT:  │             │
│  │• Ringkas │        │• Notulen  │        │• Ringkas │             │
│  │  email   │        │• Action   │        │  hasil   │             │
│  │• Buat    │        │  items    │        │• Update  │             │
│  │  to-do   │        │• Follow   │        │  status  │             │
│  │• Prioritas│        │  up email│        │• Laporan │             │
│  └──────────┘        └──────────┘        └──────────┘             │
│                                                                     │
│  ═══════════════════════════════════════════════════════════════   │
│                                                                     │
│  🎯 PROYEK & PLANNING (Sepanjang hari)                            │
│  ┌──────────────────────────────────────────────────────────┐     │
│  │  Break Down → Sprint Planning → Execute → Review → Done  │     │
│  │       │            │              │          │      │     │     │
│  │   ChatGPT      Jira/Trello    Copilot    Review  Deploy │     │
│  └──────────────────────────────────────────────────────────┘     │
│                                                                     │
│  💡 Kunci Produktivitas: AI untuk semua task repetitif!           │
└─────────────────────────────────────────────────────────────────────┘
```

### AI sebagai Asisten Kantor Pribadi

| Aktivitas | Tanpa AI | Dengan AI | Penghematan Waktu |
|-----------|----------|-----------|-------------------|
| Menulis email | 15-30 menit | 3-5 menit | ~80% |
| Meeting notes | Sepanjang meeting | Ringkasan otomatis | ~70% |
| Membuat laporan | 2-4 jam | 30-60 menit | ~60% |
| Membaca email panjang | 10-15 menit | 2-3 menit | ~80% |

### Kategori 1: Email Profesional

**Prompt 1 — Email Penawaran:**
```
Tulis email profesional dalam bahasa Indonesia untuk mengirim
penawaran layanan web development ke klien potensial.
Data:
- Pengirim: PT. Tekno Solusi, Andi (Business Development)
- Penerima: Ibu Sari, IT Manager di PT. Retail Maju
- Layanan: redesign website e-commerce
- Keunggulan: responsive, fast loading, SEO-friendly
Sertakan CTA yang jelas dan penawaran konsultasi gratis.
```

**Prompt 2 — Email Follow-up:**
```
Tulis email follow-up setelah meeting dengan klien kemarin.
Isi meeting: membahas pengembangan mobile app untuk
manajemen inventaris.
Tone: profesional tapi hangat.
Sertakan: ringkasan poin-poin yang disepakati, next steps,
dan jadwal pengiriman proposal.
```

**Prompt 3 — Email Terima Kasih:**
```
Tulis email terima kasih singkat setelah interview kerja
untuk posisi Frontend Developer di PT. Digital Nusantara.
Sertakan:
- Ucapan terima kasih atas waktu
- Ekspresi antusiasme tentang posisi
- Referensi ke salah satu topik yang dibahas saat interview
- Penegasan minat untuk bergabung
```

> 💡 **Tips:** Selalu personalisasi email yang dihasilkan AI dengan detail spesifik perusahaan dan konteks sebelum mengirim.

### Kategori 2: Meeting Notes

**Prompt 4 — Ringkasan Meeting:**
```
Bantu saya merapikan catatan meeting. Ini catatan kasar saya:

"meeting senin, bahas Q3 targets, dev team harus deploy fitur
baru sebelum oktober, ada bug di payment gateway, QA belum
selesai testing, budget marketing naik 20%, next meeting jumat"

Buatkan format:
1. Ringkasan eksekutif
2. Poin-poin pembahasan
3. Keputusan yang diambil
4. Action items (siapa, apa, deadline)
5. Next meeting
```

**Prompt 5 — Agenda Meeting:**
```
Buatkan agenda meeting untuk weekly standup dev team.
Durasi: 30 menit
Peserta: 5 developer, 1 PM, 1 QA
Format: setiap agenda item ada timebox
Topik: sprint review, blocker, planning minggu depan
```

### Kategori 3: Laporan Kerja

**Prompt 6 — Laporan Harian:**
```
Buatkan template laporan harian kerja untuk posisi
digital marketing specialist. Isi hari ini:
- Membuat 3 konten Instagram
- Review analytics campaign bulan lalu
- Meeting dengan klien A
- Optimasi Google Ads (CTR naik 15%)
Format: ringkas, bullet point, ada metrik.
```

**Prompt 7 — Laporan Bulanan:**
```
Bantu saya menyusun laporan bulanan divisi IT:
- Total ticket support: 247 (selesai 235, pending 12)
- Downtime server: 2.5 jam (SLA 99.9%)
- Proyek baru: implementasi CRM (on track)
- Kendala: shortage 2 orang developer
- Rencana bulan depan: migrasi ke cloud
Buatkan laporan executive summary 1 halaman.
```

---

## 2. Data & Analisis

### 📊 Data Analysis Workflow

```
┌─────────────────────────────────────────────────────────────────────┐
│              DATA ANALYSIS WORKFLOW DENGAN AI                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1️⃣ CLEAN ────▶ 2️⃣ ANALYZE ────▶ 3️⃣ VISUALIZE ──▶ 4️⃣ PRESENT│
│  ┌──────────┐   ┌──────────┐   ┌──────────┐    ┌──────────┐      │
│  │ 🔧 Clean │   │ 📈 Analyze│   │ 📊 Visual│    │ 🎤 Present│     │
│  │   Data   │──▶│   Data   │──▶│   Data   │──▶│   Data   │      │
│  └──────────┘   └──────────┘   └──────────┘    └──────────┘      │
│       │              │               │                │             │
│       ▼              ▼               ▼                ▼             │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐    ┌──────────┐      │
│  │• Handle  │   │• Statistik│  │• Chart   │    │• Dashboard│     │
│  │  missing │   │  deskriptif│ │• Graph   │    │• Report   │     │
│  │  data    │   │• Correlasi│ │• Heatmap │    │• Email    │     │
│  │• Remove  │   │• Regresi  │ │• Plotly  │    │• Meeting  │     │
│  │  duplikat│   │• Hypothesis││• Matplotlib│  │  Present  │     │
│  │• Fix     │   │  testing  │ │          │    │           │      │
│  │  format  │   │• Group by │ │          │    │           │      │
│  └──────────┘   └──────────┘   └──────────┘    └──────────┘      │
│                                                                     │
│  🛠️ TOOLS: pandas + ChatGPT → scipy + ChatGPT → matplotlib → PPT │
│                                                                     │
│  💡 Tips: Selalu mulai dengan "Buatkan kode Python untuk..."       │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 4: Analisis Data Bisnis

**Prompt 8 — Analisis Penjualan:**
```
Saya punya data penjualan 6 bulan terakhir (format CSV):
- Kolom: tanggal, produk, jumlah, harga, total, region

Tolong buatkan kode Python untuk:
1. Total penjualan per bulan
2. Top 5 produk terlaris
3. Perbandingan penjualan per region
4. Tren penjualan (naik/turun)
5. Visualisasi yang relevan
```

```python
import pandas as pd
import matplotlib.pyplot as plt

# Load data
df = pd.read_csv(''penjualan.csv'')
df[''tanggal''] = pd.to_datetime(df[''tanggal''])

# Total penjualan per bulan
monthly = df.groupby(df[''tanggal''].dt.to_period(''M''))[''total''].sum()
print("=== Penjualan Bulanan ===")
print(monthly)

# Top 5 produk
top_products = df.groupby(''produk'')[''total''].sum().nlargest(5)
print("\n=== Top 5 Produk ===")
print(top_products)

# Visualisasi
fig, axes = plt.subplots(1, 2, figsize=(14, 5))
monthly.plot(kind=''bar'', ax=axes[0], title=''Penjualan Bulanan'')
top_products.plot(kind=''barh'', ax=axes[1], title=''Top Produk'')
plt.tight_layout()
plt.savefig(''laporan_penjualan.png'')
plt.show()
```

**Prompt 9 — Insight dari Data:**
```
Berdasarkan data berikut, berikan insight bisnis:
- Revenue Q1: Rp 500 juta
- Revenue Q2: Rp 650 juta (+30%)
- Customer churn: 15%
- Customer acquisition cost: Rp 50.000/orang
- Average order value: Rp 350.000

Yang perlu saya pahami:
1. Metrik mana yang perlu diperbaiki?
2. Benchmark yang wajar untuk industri ini?
3. 3 rekomendasi aksi untuk Q3?
```

### Kategori 5: Visualisasi Data

**Prompt 10 — Dashboard KPI:**
```
Buatkan kode Python untuk dashboard KPI sederhana:
Data: penjualan, profit, jumlah customer, satisfaction score
Visualisasi: gauge chart untuk target, line chart trend,
bar chart perbandingan bulanan
Output: file HTML interaktif (gunakan plotly)
```

```python
import plotly.graph_objects as go
from plotly.subplots import make_subplots

fig = make_subplots(
    rows=2, cols=2,
    subplot_titles=(''Revenue Trend'', ''Profit per Region'',
                    ''Customer Growth'', ''Satisfaction Score''),
    specs=[[{"type": "scatter"}, {"type": "bar"}],
           [{"type": "scatter"}, {"type": "indicator"}]]
)

# Revenue trend
fig.add_trace(
    go.Scatter(x=months, y=revenue, mode=''lines+markers'',
               name=''Revenue''),
    row=1, col=1
)

# Satisfaction indicator
fig.add_trace(
    go.Indicator(mode="gauge+number", value=4.2,
                 title={''text'': "CSAT Score"},
                 gauge={''axis'': {''range'': [0, 5]}}),
    row=2, col=2
)

fig.update_layout(height=600, title_text="Business Dashboard")
fig.write_html(''dashboard.html'')
```

---

## 3. Proyek & Manajemen

### 📊 Project Breakdown: WBS (Work Breakdown Structure)

```
┌─────────────────────────────────────────────────────────────────────┐
│           WORK BREAKDOWN STRUCTURE — SISTEM ABSENSI ONLINE         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│                    🎯 SISTEM ABSENSI ONLINE                        │
│                    ════════════════════════                         │
│                           │                                         │
│         ┌─────────────────┼─────────────────┐                      │
│         │                 │                 │                      │
│    ┌────▼────┐      ┌─────▼─────┐     ┌────▼────┐                │
│    │ 🔐 AUTH │      │ 📋 FITUR  │     │ 📊 LAPORAN│               │
│    │ SYSTEM  │      │  UTAMA    │     │  & ADMIN  │              │
│    └────┬────┘      └─────┬─────┘     └────┬────┘                │
│         │                 │                 │                      │
│    ┌────┼────┐       ┌────┼────┐      ┌────┼────┐                │
│    │    │    │       │    │    │      │    │    │                 │
│   Login Regis  Face  Clock  Notif   Daily  Export  Dashboard     │
│   Page  ter   Recog In/Out  Sistem  Report Excel  Admin          │
│        tion   nition                                                 │
│                                                                     │
│  ⏱️ Estimasi: 4 minggu                                              │
│  📅 Sprint 1: Auth + CRUD (Minggu 1-2)                            │
│  📅 Sprint 2: Face Recognition + Clock (Minggu 3)                 │
│  📅 Sprint 3: Laporan + Dashboard (Minggu 4)                      │
│                                                                     │
│  💡 Gunakan ChatGPT untuk break down task per sprint!              │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 6: Break Down Proyek

**Prompt 11 — Pecah Proyek:**
```
Saya ditugaskan membangun "Sistem Absensi Online" untuk
perusahaan 200 karyawan. Fitur: login, clock in/out,
face recognition, laporan absensi, notifikasi.

Bantu saya:
1. Break down menjadi epics dan user stories
2. Estimasi waktu untuk setiap task
3. Prioritas (MoSCoW)
4. Urutan pengerjaan yang logis
5. Milestone per 2 minggu
```

**Prompt 12 — Pecah Task ke Sprint:**
```
Proyek: redesign website company profile
Timeline: 4 minggu
Tim: 2 frontend, 1 backend, 1 designer

Buatkan sprint plan:
- Sprint 1 (minggu 1-2): apa saja?
- Sprint 2 (minggu 3-4): apa saja?
Include: story points, dependencies, risk items
```

### Kategori 7: SOP & Dokumentasi

**Prompt 13 — Buat SOP:**
```
Buatkan SOP (Standard Operating Procedure) untuk:
"Proses Deploy Aplikasi ke Production"

Alur: developer push → code review → QA testing →
staging review → approval PM → deploy production → monitoring

Format SOP:
1. Tujuan
2. Ruang lingkup
3. Tanggung jawab (RACI matrix)
4. Prosedur step-by-step
5. Checklist sebelum deploy
6. Rollback procedure
7. Template dokumentasi
```

**Prompt 14 — Technical Documentation:**
```
Buatkan technical documentation untuk REST API:
- Endpoint: /api/v1/users
- Methods: GET, POST, PUT, DELETE
- Auth: JWT token

Format OpenAPI 3.0 specification.
Include: request/response schema, error codes,
rate limiting info, example curl commands.
```

---

## 4. Pengembangan Karir

### 🪜 Career Development Ladder

```
┌─────────────────────────────────────────────────────────────────────┐
│              CAREER DEVELOPMENT LADDER — TECH INDUSTRY             │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│                          ┌──────────┐                              │
│                          │ 🏆 CTO / │                              │
│                          │ Tech Lead│                              │
│                          └────┬─────┘                              │
│                               │ 7-10+ tahun                       │
│                          ┌────▼─────┐                              │
│                          │ 👨‍💼 Senior │                              │
│                          │Developer │                              │
│                          └────┬─────┘                              │
│                               │ 4-7 tahun                         │
│                          ┌────▼─────┐                              │
│                          │ 💻 Mid   │                              │
│                          │Developer │                              │
│                          └────┬─────┘                              │
│                               │ 2-4 tahun                         │
│                          ┌────▼─────┐                              │
│                          │ 🌱 Junior│                              │
│                          │Developer │                              │
│                          └────┬─────┘                              │
│                               │ 0-2 tahun                         │
│                          ┌────▼─────┐                              │
│                          │ 🎓 Fresh │                              │
│                          │ Graduate │                              │
│                          └──────────┘                              │
│                                                                     │
│  🤖 AI UNTUK SETIAP LEVEL:                                         │
│  ┌────────────┬──────────────────────────────────────────────┐    │
│  │ Level      │ Gunakan AI Untuk                             │    │
│  ├────────────┼──────────────────────────────────────────────┤    │
│  │ Fresh Grad │ Buat CV, portofolio, latihan interview       │    │
│  │ Junior     │ Debug kode, belajar framework baru           │    │
│  │ Mid        │ Code review, arsitektur, mentor junior       │    │
│  │ Senior     │ System design, mentoring, tech leadership    │    │
│  │ Tech Lead  │ Strategi teknis, evaluasi team, presentasi   │    │
│  └────────────┴──────────────────────────────────────────────┘    │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 8: Salary Negotiation

**Prompt 15 — Strategi Negosiasi:**
```
Saya akan negosiasi gaji untuk posisi Senior Developer.
Data saya: 4 tahun pengalaman, keahlian React & Node.js,
portfolio project e-commerce yang handle 10K transaksi/hari.
Gaji ditawarkan: Rp 18 juta/bulan. Market rate: Rp 16-22 juta.

Bantu saya:
1. Analisis posisi tawar saya
2. Strategi negosiasi (3 pendekatan)
3. Contoh kalimat untuk negosiasi
4. Apa yang tidak boleh saya lakukan
```

**Prompt 16 — Persiapan Review Gaji:**
```
Saya akan review gaji tahunan. Buatkan:
1. Daftar pencapaian selama setahun (template)
2. Market research untuk posisi saya
3. Script presentasi untuk manager
4. Target gaji dan justifikasi
5. Backup plan jika ditolak
```

### Kategori 9: Performance Review

**Prompt 17 — Self Assessment:**
```
Tulis self-assessment untuk performance review kuartal 3.
Posisi: Product Manager di startup fintech
Pencapaian:
- Meluncurkan fitur pembayaran QR (on time, under budget)
- NPS naik dari 35 ke 52
- Retain rate customer 85%
- Mengelola tim 5 orang
Buatkan dalam format STAR (Situation, Task, Action, Result)
untuk 3 pencapaian utama.
```

**Prompt 18 — Development Plan:**
```
Berdasarkan performance review saya, atasan memberikan
feedback: "perlu improve di area technical leadership
dan stakeholder communication".

Buatkan development plan untuk 6 bulan ke depan:
1. Goal yang SMART
2. Learning resources
3. Action items per bulan
4. Success metrics
5. Mentor/support yang dibutuhkan
```

---

## Ringkasan Prompt per Kategori

| Kategori | Aktivitas | Contoh Prompt |
|----------|-----------|---------------|
| Email | Komunikasi bisnis | "Tulis email [tipe] untuk [situasi]" |
| Meeting Notes | Dokumentasi rapat | "Buat ringkasan meeting dari catatan ini" |
| Laporan | Report kerja | "Buatkan laporan [periode] untuk divisi [nama]" |
| Analisis Data | Business intelligence | "Analisis data [dataset] untuk insight bisnis" |
| Visualisasi | Dashboard & chart | "Buatkan dashboard [metrik] menggunakan [tool]" |
| Break Down | Manajemen proyek | "Pecah proyek [nama] menjadi task dan sprint" |
| SOP | Dokumentasi proses | "Buat SOP untuk [proses] dengan [alur]" |
| Salary | Negosiasi gaji | "Bantu strategi negosiasi gaji untuk [posisi]" |
| Performance | Evaluasi kerja | "Tulis self-assessment dengan format [STAR]" |

---

## Key Takeaways

1. **AI mempercepat pekerjaan administratif** — email, meeting notes, laporan
2. **Data-driven decisions** — gunakan AI untuk analisis dan visualisasi data
3. **Manajemen proyek jadi lebih terstruktur** — break down, sprint planning, SOP
4. **Persiapkan karir dengan strategi** — negosiasi gaji, performance review
5. **Dokumentasi yang baik = produktivitas tinggi** — buat dan pertahankan dengan AI

---

## Practice Exercises

1. **Email Challenge:** Tulis email follow-up untuk situasi kerja nyata yang pernah kamu hadapi (atau bayangkan). Gunakan AI dan bandingkan dengan yang kamu tulis sendiri.

2. **Meeting Notes:** Rekam atau catat poin-poin dari sebuah meeting (bisa rapat kelas/organisasi). Gunakan AI untuk merapikan menjadi notulensi formal.

3. **Data Analysis:** Ambil dataset penjualan dari [Kaggle](https://www.kaggle.com/datasets). Gunakan AI untuk membuat analisis lengkap dengan visualisasi.

4. **Project Planning:** Pilih proyek sederhana (misal: buat website portofolio). Gunakan AI untuk break down menjadi task dan buatkan sprint plan.

5. **Performance Review:** Tulis self-assessment untuk pencapaian terakhirmu di kampus/komunitas. Gunakan format STAR yang dibantu AI.

---

## Next Module

👉 **Module 11: AI untuk Coding Level Pemula** — Membahas bagaimana AI membantu belajar coding dari nol: memahami syntax, debug error, belajar bahasa baru, dan membangun project pertama.',
  NULL,
  '{"slug":"10-use-case-kerja","type":"theory"}',
  110,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '10-use-case-kerja',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-10-use-case-kerja',
  'offering-ai-complete',
  'cb-ai-10-use-case-kerja',
  'Module 10: Use Case AI untuk Dunia Kerja',
  '10-use-case-kerja',
  110,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-10-latihan-kerja',
  'text',
  'Latihan Modul 10: Prompt Challenge untuk Dunia Kerja',
  '# 🎯 Latihan Modul 10: Prompt Challenge untuk Dunia Kerja

Latihan praktis untuk profesional yang ingin meningkatkan produktivitas kerja dengan AI. Dari email bisnis hingga negosiasi gaji!

> **Waktu total: ±90 menit** | **Total latihan: 6 aktivitas**
> **Catatan:** Latihan ini dirancang untuk pekerja pemula hingga menengah. Gunakan AI chatbot favoritmu.

---

## 📧 Latihan 1: Draft 5 Email Kerja Berbeda Situasi
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat email kerja profesional untuk berbagai situasi dengan bantuan AI.

### Email #1 — Email Perkenalan ke Klien Baru
```
Buatkan email perkenalan dari saya ke klien baru.

Data:
- Nama saya: [nama]
- Jabatan: Account Manager di PT. Solusi Digital
- Klien: PT. Maju Bersama (bidang manufaktur)
- Tujuan: Memperkenalkan layanan dan menjadwalkan meeting

Aturan:
- Bahasa Indonesia formal tapi hangat
- Maksimal 4 paragraf
- Sertakan call-to-action yang jelas
- Tidak lebih dari 200 kata
```

### Email #2 — Follow-up Setelah Meeting
```
Buatkan email follow-up setelah meeting dengan klien.

Konteks:
- Meeting kemarin membahas proyek website redesign
- Klien minta revisi proposal
- Deadline revisi: 3 hari lagi
- Saya perlu menanyakan dokumen tambahan

Aturan:
- Buka dengan terima kasih atas waktunya
- Ringkas 3 poin utama dari meeting
- Sertakan action items yang jelas
- Tutup dengan deadline yang friendly
```

### Email #3 — Minta Izin Tidak Masuk Kerja
```
Buatkan email izin tidak masuk kerja.

Data:
- Nama: [nama]
- Jabatan: Staff Marketing
- Alasan: Urusan keluarga mendadak
- Durasi: 2 hari (Senin-Selasa)
- Siapa yang cover: Rina (rekan kerja)
- Tugas mendesak: Presentasi client Rabu

Aturan:
- Formal tapi tidak kaku
- Sertakan plan untuk ketiadaan
- Sertakan kontak yang bisa dihubungi
```

### Email #4 — Melaporkan Bug/Issue ke Tim IT
```
Buatkan email laporan bug ke tim IT support.

Data:
- Aplikasi: Sistem CRM internal
- Bug: Tidak bisa export data penjualan ke Excel
- Muncul error: "Failed to generate report" pada jam 14:30
- Sudah dicoba: Refresh, clear cache, ganti browser
- Dampak: Tidak bisa bikin laporan bulanan (deadline besok)

Aturan:
- Gunakan format yang jelas (judul, deskripsi, langkah)
- Sertakan screenshot info (minta AI kasih panduan)
- Urgency level: Tinggi
```

### Email #5 — Berterima Kasih ke Atas atas Promosi
```
Buatkan email terima kasih ke atasan setelah mendapat promosi.

Data:
- Promosi: dari Junior Developer ke Senior Developer
- Atasan: Budi Santoso (Engineering Manager)
- Mulai efektif: bulan depan

Aturan:
- Sopan dan profesional
- Tunjukkan antusiasme tapi tidak berlebihan
- Sertakan komitmen untuk role baru
- Maksimal 150 kata
```

### Contoh Hasil Email #1
```
Subject: Perkenalan — PT. Solusi Digital | Partner Teknologi
         Anda

Yth. Bapak/Ibu Direktur PT. Maju Bersama,

Semoga email ini menemukan Bapak/Ibu dalam keadaan sehat.
Perkenalkan, saya [nama] dari PT. Solusi Digital sebagai
Account Manager yang ditugaskan untuk menjalin kerja sama
dengan PT. Maju Bersama.

Sebagai perusahaan yang bergerak di bidang manufaktur,
PT. Maju Bersama memiliki potensi besar untuk meningkatkan
efisiensi operasional melalui transformasi digital. Kami
telah membantu 50+ perusahaan manufaktur dalam optimalisasi
proses bisnis melalui solusi ERP dan otomasi.

Saya ingin menjadwalkan sesi perkenalan singkat (30 menit)
untuk memahami kebutuhan Bapak/Ibu. Apakah ada waktu yang
cocok minggu depan? Kami fleksibel untuk meeting offline
di lokasi Bapak/Ibu atau via video call.

Atas perhatian dan waktu yang diberikan, terima kasih.

Hormat saya,
[nama]
Account Manager — PT. Solusi Digital
```

### ✅ Cek Paham
- [ ] Semua 5 email selesai dibuat
- [ ] Setiap email memiliki subject yang jelas
- [ ] Bahasa konsisten formal dan profesional
- [ ] Setiap email memiliki CTA (Call to Action)

---

## 📋 Latihan 2: Buat Meeting Notes dari Transkrip
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar mengubah transkrip rapat yang berantakan menjadi meeting notes yang terstruktur.

### Transkrip Sample
```
[Transkrip Meeting Tim Dev — 3 September 2025]

Andi: Oke kita mulai ya. Sprint kemarin gimana?
Budi: Lumayan, tapi ada blocker di API payment gateway.
Citra: Iya, itu harus diresolv dulu sebelum release.
Andi: Oke, Budi handle ya deadline Jumat.
Budi: Siap. Oh ya,客户 minta fitur baru, notifikasi email.
Dina: Itu bisa saya handle, tapi perlu waktu 3 hari.
Andi: Oke, Dina mulai Senin. Yang lain ada update?
Eko: Database harus di-scale, mulai lambat kalau user > 1000.
Andi: Oke, ini priority tinggi. Eko buat proposal-nya.
Fani: Sprint planning besok jam 10 ya, tolong siapkan semua.
Andi: Oke, kita tutup. Terima kasih semua.
```

### Prompt Meeting Notes
```
Berikut transkrip meeting tim developer. Buatkan meeting notes
dengan format:

TRANSKRIP:
[tempel transkrip]

FORMAT YANG DIINGINKAN:
1. Header: Judul Meeting, Tanggal, Peserta, Moderator
2. Ringkasan Eksekutif (3 kalimat)
3. Topik yang Dibahas (per topik):
   - Deskripsi singkat
   - Keputusan yang diambil
   - Siapa yang bertanggung jawab
4. Action Items (format tabel):
   | No | Tugas | PIC | Deadline | Status |
5. Topik untuk Meeting Berikutnya
6. Catatan Tambahan (jika ada)

Buat dalam bahasa Indonesia yang profesional.
```

### Contoh Hasil
```
══════════════════════════════════════════════
MEETING NOTES — Tim Development
══════════════════════════════════════════════
Tanggal    : 3 September 2025
Waktu      : [waktu meeting]
Peserta    : Andi, Budi, Citra, Dina, Eko, Fani
Moderator  : Andi

RINGKASAN EKSEKUTIF
Meeting membahas progress sprint, blockers, dan rencana
sprint berikutnya. Terdapat 3 action items utama yang
perlu diselesaikan sebelum sprint planning besok.

──────────────────────────────────────────────
ACTION ITEMS
──────────────────────────────────────────────
| No | Tugas                               | PIC  | Deadline | Status  |
|----|--------------------------------------|------|----------|---------|
| 1  | Resolve blocker API payment gateway  | Budi | Jumat    | Pending |
| 2  | Implement fitur notifikasi email     | Dina | 3 hari   | Pending |
| 3  | Buat proposal scale database         | Eko  | [tbd]    | Pending |

──────────────────────────────────────────────
NEXT MEETING
──────────────────────────────────────────────
- Sprint planning besok jam 10:00
- Siapkan status update masing-masing
- Bawa proposal scale database (Eko)
```

### ✅ Cek Paham
- [ ] Meeting notes memiliki header yang lengkap
- [ ] Semua action items teridentifikasi dengan benar
- [ ] Setiap action item memiliki PIC dan deadline

---

## 📊 Latihan 3: Buat Laporan Mingguan dari Data Mentah
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menyusun laporan kerja mingguan yang profesional dari data mentah.

### Data Mentah
```
Data kerja minggu ini (3-7 September 2025):

Senin:
- Meeting dengan tim design (1 jam)
- Review 3 pull request code
- Deploy website ke staging

Selasa:
- Fix bug login di mobile app (2 jam)
- Pair programming dengan junior dev (1 jam)
- Dokumentasi API endpoint baru

Rabu:
- Presentasi progress ke manager
- Code review lagi (4 PR)
- Optimization database query

Kamis:
- Implement fitur baru: search filter
- Meeting dengan client (1.5 jam)
- Update Jira tickets

Jumat:
- Sprint retrospective
- Bertemu mentor untuk career development
- Deploy ke production (berhasil!)
```

### Prompt Laporan Mingguan
```
Berikut data kerja mentah saya minggu ini. Buatkan laporan
mingguan profesional untuk dikirim ke atasan.

DATA MENTAH:
[tempel data di atas]

FORMAT LAPORAN:
1. Header: Nama, Jabatan, Periode Laporan
2. Ringkasan Pencapaian (3-5 bullet poin utama)
3. Detail Pekerjaan per Hari (tabel)
4. Pencapaian Kuantitatif:
   - Jumlah PR yang di-review
   - Jumlah deploy
   - Jam meeting
   - Bug yang di-fix
5. Blocking Issues (jika ada)
6. Rencana Minggu Depan (5 item)
7. Bukti/Link Pendukung

Gaya bahasa: profesional, singkat padat, gunakan angka.
```

### Contoh Hasil
```
LAPORAN KERJA MINGGUAN
═══════════════════════
Nama      : [nama]
Jabatan   : Junior Web Developer
Periode   : 3 — 7 September 2025

RINGKASAN PENCAPAIAN
━━━━━━━━━━━━━━━━━━━
✅ Website berhasil di-deploy ke production
✅ Bug login mobile app berhasil di-fix
✅ Fitur baru search filter selesai 80%
✅ 11 pull request di-review
✅ Database query dioptimasi

STATISTIK MINGGU INI
━━━━━━━━━━━━━━━━━━━
• PR di-review      : 11
• Deploy            : 2 (staging + production)
• Jam meeting       : 3.5 jam
• Bug di-fix        : 1
• Dokumentasi       : 1 API endpoint

RENCANA MINGGU DEPAN
━━━━━━━━━━━━━━━━━━━
1. Selesaikan fitur search filter (100%)
2. Review 5 PR dari junior dev
3. Persiapkan presentasi sprint review
4. Mulai eksplorasi caching mechanism
5. Update dokumentasi teknis
```

### ✅ Cek Paham
- [ ] Laporan memiliki struktur yang jelas
- [ ] Ada data kuantitatif (angka) yang relevan
- [ ] Rencana minggu depan spesifik dan terukur

---

## 🗂️ Latihan 4: Break Down Proyek Jadi WBS
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar memecah proyek besar menjadi tugas-tugas kecil yang bisa dikerjakan (Work Breakdown Structure).

### Prompt WBS
```
Saya punya proyek: "Membangun Website E-Commerce Toko Online
Fashion"

Break down proyek ini menjadi Work Breakdown Structure (WBS)
dengan format:

Level 1: Fase proyek (minimal 5 fase)
Level 2: Task utama per fase (minimal 3 per fase)
Level 3: Sub-task per task (minimal 2 per sub-task)

Untuk setiap task, berikan:
- Estimasi waktu (jam/hari)
- Skill yang dibutuhkan
- Dependensi (task yang harus selesai dulu)
- Level prioritas (tinggi/sedang/rendah)

Tampilkan dalam format pohon (tree) atau tabel hierarki.
```

### Contoh WBS Hasil
```
WBS: Website E-Commerce Toko Online Fashion
═══════════════════════════════════════════

1.0 PERENCANAAN (5 hari) 🔴 Prioritas Tinggi
├── 1.1 Gathering Requirements (2 hari)
│   ├── 1.1.1 Interview stakeholder (4 jam)
│   └── 1.1.2 Dokumentasi requirement (8 jam)
├── 1.2 Wireframe & Mockup (2 hari)
│   ├── 1.2.1 Buat wireframe halaman utama (4 jam)
│   └── 1.2.2 Buat wireframe halaman produk (4 jam)
└── 1.3 Tech Stack Decision (1 hari)
    ├── 1.3.1 Evaluasi framework (4 jam)
    └── 1.3.2 Setup repository (2 jam)

2.0 DESIGN (7 hari) 🟡 Prioritas Sedang
├── 2.1 UI Design (4 hari)
├── 2.2 Database Design (2 hari)
└── 2.3 API Design (1 hari)

3.0 DEVELOPMENT (15 hari) 🔴 Prioritas Tinggi
├── 3.1 Frontend Development (8 hari)
├── 3.2 Backend Development (10 hari)
└── 3.3 Integration (3 hari)

4.0 TESTING (5 hari) 🔴 Prioritas Tinggi
├── 4.1 Unit Testing (2 hari)
├── 4.2 Integration Testing (2 hari)
└── 4.3 UAT (1 hari)

5.0 DEPLOYMENT (3 hari) 🟡 Prioritas Sedang
├── 5.1 Server Setup (1 hari)
├── 5.2 Deployment (1 hari)
└── 5.3 Monitoring Setup (1 hari)
```

### Latihan Tambahan — Estimasi Biaya
```
Berdasarkan WBS di atas, buatkan estimasi biaya proyek
menggunakan format:

| Fase | Effort (hari) | Rate/hari | Total Biaya |
|------|---------------|-----------|-------------|

Asumsi:
- Developer: Rp 500.000/hari
- Designer: Rp 400.000/hari
- QA: Rp 350.000/hari
- PM: Rp 600.000/hari
```

### ✅ Cek Paham
- [ ] WBS memiliki minimal 5 fase utama
- [ ] Setiap fase memiliki minimal 3 task
- [ ] Estimasi waktu realistis
- [ ] Dependensi antar task teridentifikasi

---

## 📝 Latihan 5: Buat SOP Sederhana
**⭐⭐ Kesulitan: Mudah** | **⏱️ Waktu: 10 menit**

### Tujuan
Belajar membuat Standard Operating Procedure (SOP) yang jelas dan bisa diikuti siapa saja.

### Prompt SOP
```
Buatkan SOP untuk: "Proses Onboarding Karyawan Baru di
Bagian IT"

Format SOP:
1. Header SOP (Nomor, Judul, Efektif Berlaku, Pembuat)
2. Tujuan
3. Ruang Lingkup
4. Definisi & Istilah
5. Tanggung Jawab (siapa yang melakukan apa)
6. Prosedur (step-by-step dengan nomor)
7. Formulir Terkait
8. Riwayat Perubahan

Setiap langkah prosedur harus:
- Nomor urut jelas
- Tindakan spesifik (bukan ambigu)
- PIC yang bertanggung jawab
- Estimasi waktu per langkah

Buat dalam bahasa Indonesia formal.
```

### Contoh Hasil — SOP Fragment
```
SOP-IT-001: PROSES ONBOARDING KARYAWAN BARU
═══════════════════════════════════════════
Berlaku Efektif : 1 September 2025
Dibuat Oleh      : HR & IT Manager
Revisi           : 1.0

TUJUAN
Memastikan setiap karyawan baru di bagian IT mendapatkan
akses dan perangkat yang diperlukan untuk bekerja secara
produktif dalam waktu maksimal 3 hari kerja.

PROSEDUR
━━━━━━━━

LANGKAH 1: Persiapan (H-1 masuk kerja)
  1.1 HR mengirim data karyawan baru ke IT Admin
  1.2 IT Admin membuat akun email perusahaan
  1.3 IT Admin menyiapkan laptop/perangkat
  PIC: IT Admin
  Estimasi: 2 jam

LANGKAH 2: Hari Pertama Masuk
  2.1 IT Admin serahkan perangkat + credential
  2.2 IT Admin brief tentang sistem internal
  2.3 Karyawan login dan verifikasi semua akses
  PIC: IT Admin, Karyawan Baru
  Estimasi: 3 jam

LANGKAH 3: Hari Kedua — Verifikasi
  3.1 Karyawan konfirmasi semua akses berfungsi
  3.2 IT Admin daftarkan ke tools tim (Jira, Slack, dll)
  3.3 Karyawan mulai akses project documentation
  PIC: IT Admin, Team Lead
  Estimasi: 2 jam
```

### ✅ Cek Paham
- [ ] SOP memiliki header yang lengkap
- [ ] Setiap langkah spesifik dan bisa diikuti
- [ ] Ada PIC untuk setiap langkah
- [ ] Estimasi waktu realistis

---

## 💰 Latihan 6: Salary Negotiation Prep — AI Jadi HR
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Berlatih negosiasi gaji dengan AI berperan sebagai HR untuk mempersiapkan strategi negosiasi.

### Prompt Memulai
```
Kamu adalah HR Manager di PT. Tech Innovator Indonesia.
Saya adalah kandidat yang sudah lolos semua tahap interview
untuk posisi: Junior Full-Stack Developer.

Skenario:
- Gaji yang ditawarkan perusahaan: [atau biarkan AI menentukan]
- Gaji yang saya harapkan: [harga pasar untuk posisi ini]
- Pengalaman: Lulusan SMK/S1, 0-1 tahun pengalaman
- Keunggulan: Portfolio project, sertifikasi [sebutkan]

Mulai simulasi negosiasi gaji. Mulai dari tawaran awal
perusahaan, lalu biarkan saya melakukan counter-offer.

Setelah negosiasi selesai, berikan:
1. Penilaian performa negosiasi saya (1-10)
2. Strategi yang sudah saya gunakan
3. Strategi yang bisa lebih baik
4. Red flags yang harus diwaspadai
5. Tips negosiasi untuk pemula
```

### Prompt Persiapan Sebelum Negosiasi
```
Sebelum simulasi negosiasi, tolong bantu saya siapkan:

1. Riset gaji: Berapa range gaji Junior Full-Stack Developer
   di Indonesia tahun 2025? (Jakarta, Surabaya, Remote)

2. Daftar 5 leverage point yang bisa saya gunakan:
   - Skill yang langka
   - Portfolio yang menunjukkan value
   - Sertifikasi yang relevan
   - Kompetisi dari perusahaan lain
   - Preferensi flexibility

3. Daftar 5 pertanyaan yang TIDAK BOLEH saya tanyakan
   di awal negosiasi

4. Daftar 5 hal yang HARUS saya tanyakan sebelum
   menerima tawaran

5. Script opening negosiasi yang professional
```

### Prompt Follow-up — Skenario Sulit
```
Sekarang tambahkan skenario sulit:

SKENARIO 1: HR berkata "Ini sudah final, tidak bisa naik"
→ Bantu saya cara respond

SKENARIO 2: HR tawarkan kompensasi non-tunai
→ Bantu saya evaluasi apakah worth it

SKENARIO 3: HR minta saya sign kontrak di hari yang sama
→ Bantu saya cara minta waktu tanpa kehilangan offer

SKENARIO 4: Saya dapat offer dari perusahaan lain
→ Bantu saya cara leverage ini tanpa bluff

Untuk setiap skenario, berikan:
- Contoh respons yang bisa saya ucapkan
- Bahasa tubuh yang disarankan
- Yang harus dihindari
```

### Contoh Hasil — Opening Negotiation
```
STRATEGI NEGOSIASI GAJI
═══════════════════════

LANGKAH 1: OPENING (Anda)
"Saya sangat antusias dengan kesempatan ini. Berdasarkan
riset yang saya lakukan dan pengalaman yang saya miliki,
range gaji untuk posisi ini di pasar adalah Rp 7-9 juta.
Apakah ada fleksibilitas dalam kompensasi yang ditawarkan?"

LANGKAH 2: RESPON HR
"Menghargai riset Anda. Untuk posisi junior, budget kami
adalah Rp 6-7.5 juta. Tapi kita bisa lihat dari sisi
total compensation..."

LANGKAH 3: COUNTER-OFFER ANDA
"Saya menghargai budget tersebut. Mempertimbangkan
[portfolio project X], [sertifikasi Y], dan fakta bahwa
saya bisa langsung produktif tanpa training panjang,
apakah ada kemungkinan di range Rp 7.5-8 juta?
Atau bisa kita lihat dari sisi benefit lain seperti
[flexible work, training budget, performance bonus]?"

YANG HARUS DIHINDARI:
❌ "Kalau tidak Rp 8 juta, saya tidak mau"
❌ "Teman saya gajinya lebih tinggi"
❌ Membandingkan langsung dengan kandidat lain

YANG HARUS DILAKUKAN:
✅ Tunjukkan value yang kamu bawa
✅ Bersikap fleksibel tapi punya angka target
✅ Negosiasi total compensation, bukan hanya base salary
```

### ✅ Cek Paham
- [ ] Mengetahui range gaji untuk posisi yang dilamar
- [ ] Memiliki minimal 3 leverage point
- [ ] Bisa merespons setidaknya 2 skenario sulit
- [ ] Merasa lebih percaya diri untuk negosiasi nyata

---

## 💡 Tips Sukses Latihan Dunia Kerja

### Komunikasi Profesional via Email
- **Subject harus spesifik** — hindari "Tolong bantu"
- **Paragraf pertama** langsung ke inti
- **Tutup dengan CTA** yang jelas (action yang diharapkan)
- **Proofread** sebelum kirim — AI bisa bantu cek tata bahasa

### Meeting Notes yang Efektif
- Fokus pada **keputusan dan action items**, bukan transkrip
- Gunakan **format konsisten** setiap meeting
- Kirim notes **dalam 1 jam** setelah meeting selesai
- **Follow up** action items secara berkala

### Negosiasi Gaji
- **Riset dulu** sebelum masuk ruangan negosiasi
- **Jangan menerima tawaran pertama** tanpa diskusi
- **Negosiasi total package** (gaji + benefit + bonus)
- **Dokumentasikan** semua yang disepakati secara tertulis

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Paling Berguna? |
|---------|----------|-----------------|------------------|
| 1. Email Kerja | ☐ | ___ | ☐ |
| 2. Meeting Notes | ☐ | ___ | ☐ |
| 3. Laporan Mingguan | ☐ | ___ | ☐ |
| 4. WBS Proyek | ☐ | ___ | ☐ |
| 5. SOP | ☐ | ___ | ☐ |
| 6. Negosiasi Gaji | ☐ | ___ | ☐ |

**Refleksi:**
1. Skill mana yang paling langsung bisa kamu gunakan di kerja?
2. Situasi kerja apa yang menurutmu paling challenging untuk AI?
3. Apa yang membuat email/pesan kerja terlihat profesional vs amatir?

---

> **⬅️ Kembali ke Materi Modul 10** | **Selanjutnya: Modul 11 ➡️**',
  NULL,
  '{"slug":"10-latihan-kerja","type":"exercise"}',
  115,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '10-latihan-kerja',
  NULL,
  40,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-10-latihan-kerja',
  'offering-ai-complete',
  'cb-ai-10-latihan-kerja',
  'Latihan Modul 10: Prompt Challenge untuk Dunia Kerja',
  '10-latihan-kerja',
  115,
  40,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-11-ai-untuk-coding-dasar',
  'text',
  'Module 11: AI untuk Coding Level Pemula',
  '# Module 11: AI untuk Coding Level Pemula

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa menggunakan AI sebagai partner belajar coding — mulai dari memahami syntax, debug error, hingga membangun CRUD app pertama.

---

## 1. Tools Rekomendasi untuk Pemula

### Tool AI untuk Coding

| Tool | Harga | Keunggulan | Cocok Untuk |
|------|-------|-----------|-------------|
| **GitHub Copilot** | Gratis (student) | Auto-complete di VS Code | Sehari-hari coding |
| **ChatGPT** | Gratis / Plus $20/bln | Penjelasan detail + kode | Belajar konsep |
| **DeepSeek** | Gratis | Kode lengkap + reasoning | Debug & arsitektur |
| **Claude** | Gratis / Pro $20/bln | Analisis kode mendalam | Review & refactor |
| **Cursor** | Gratis (2K commands) | AI-native editor | Full coding workflow |

### Cara Setup GitHub Copilot (Gratis untuk Siswa)

```bash
# 1. Install VS Code dari https://code.visualstudio.com/
# 2. Buat akun GitHub di https://github.com
# 3. Apply GitHub Student Developer Pack:
#    https://education.github.com/pack
# 4. Install ekstensi "GitHub Copilot" di VS Code
# 5. Login dengan akun GitHub yang sudah terverifikasi
# 6. Mulai coding! AI akan memberikan suggestion otomatis
```

> 💡 **Tips:** GitHub Copilot gratis untuk siswa/mahasiswa melalui Student Developer Pack. Manfaatkan sekarang!

---

## 2. Pahami Dasar dengan AI

### 🗺️ Code Learning Path: dari Nol sampai Bisa

```
┌─────────────────────────────────────────────────────────────────────┐
│              CODE LEARNING PATH — PEMULA → BISA                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  MINGGU 1-2        MINGGU 3-4        MINGGU 5-6       MINGGU 7-8  │
│  ┌──────────┐     ┌──────────┐     ┌──────────┐    ┌──────────┐  │
│  │ 📄 HTML  │────▶│ 🎨 CSS   │────▶│ ⚡ JS    │───▶│ 🚀 FRAME-│  │
│  │          │     │          │     │          │    │   WORK   │  │
│  └──────────┘     └──────────┘     └──────────┘    └──────────┘  │
│       │                │                │                │         │
│       ▼                ▼                ▼                ▼         │
│  • Struktur      • Selectors       • Variables        • React     │
│  • Tags          • Box Model       • Functions        • Vue.js    │
│  • Forms         • Flexbox         • DOM              • Svelte    │
│  • Semantics     • Grid            • Events           • Next.js   │
│  • Responsive    • Animasi         • Fetch API        • Tailwind  │
│                                                                     │
│  🛠️ AI Tools: GitHub Copilot (auto-complete), ChatGPT (penjelasan)│
│  💡 Pro Tips:                                                      │
│  • Bangun 1 mini-project di akhir setiap minggu                   │
│  • Jangan skip fondasi — HTML & CSS = pondasi web development     │
│  • AI bantu percepat, tapi kamu harus MEMAHAMI kodenya!          │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 1: Belajar Syntax Baru

**Prompt 1 — Hello World di Python:**
```
Ajarin saya coding Python dari nol. Mulai dari:
1. Cara install Python
2. Program pertama (Hello World)
3. Cara menjalankannya
Jelaskan setiap langkah dengan detail untuk pemula total.
```

```python
# Program pertama Python
print("Hello, Dunia!")
print("Saya mulai belajar coding!")

# Variabel
nama = "Budi"
umur = 17
print(f"Halo, nama saya {nama}, umur saya {umur} tahun")
```

**Prompt 2 — Perbandingan Syntax:**
```
Saya ingin belajar JavaScript setelah kenal Python.
Tolong buatkan tabel perbandingan:
- Cara deklarasi variabel
- Fungsi
- If-else
- For loop
Sertakan contoh kode kedua bahasa untuk perbandingan.
```

### Kategori 2: Pahami Error

**Prompt 3 — Explicar Error:**
```
Saya dapat error ini saat menjalankan Python:

Traceback (most recent call last):
  File "main.py", line 3, in <module>
    print(nilai + " tambah 5")
TypeError: unsupported operand type(s) for +: ''int'' and ''str''

Tolong jelaskan:
1. Apa arti error ini dengan bahasa sederhana?
2. Kenapa error ini terjadi?
3. 3 cara memperbaikinya
4. Contoh kode yang benar
```

**Prompt 4 — Error Handling:**
```
Apa saja jenis error yang paling umum di Python untuk pemula?
Buatkan daftar 10 error, penyebab, dan cara fix dengan
contoh kode untuk masing-masing.
```

| Error Type | Penyebab | Contoh | Fix |
|-----------|----------|--------|-----|
| `SyntaxError` | Tulisan kode salah | `prit("halo")` | `print("halo")` |
| `NameError` | Variabel belum didefinisikan | `print(x)` | `x = 5` dulu |
| `TypeError` | Tipe data tidak cocok | `"5" + 3` | `int("5") + 3` |
| `IndexError` | Index di luar range | `arr[10]` di arr[3] | Cek panjang array |
| `KeyError` | Key tidak ada di dict | `d["a"]` | `d.get("a", None)` |
| `ValueError` | Value salah | `int("abc")` | `int("5")` |
| `ZeroDivisionError` | Bagi dengan nol | `10 / 0` | Validasi dulu |
| `FileNotFoundError` | File tidak ada | `open("x.csv")` | Cek path file |
| `AttributeError` | Method tidak ada | `"hello".push()` | Gunakan method yang benar |
| `ImportError` | Module tidak ada | `import numpy` | `pip install numpy` |

### Kategori 3: Belajar Bahasa Baru

**Prompt 5 — Roadmap Belajar:**
```
Saya sudah bisa Python dasar. Sekarang mau belajar
JavaScript untuk bikin website. Buatkan:
1. Roadmap belajar 30 hari
2. Topik per minggu
3. Project kecil di akhir setiap minggu
4. Resource gratis (YouTube, website)
5. Milestone yang harus dicapai
```

**Prompt 6 — Pemula ke Web Development:**
```
Sebagai pemula SMK, saya mau mulai belajar web development.
Jawab dengan roadmap yang terstruktur:
- Apa yang harus dipelajari duluan?
- HTML → CSS → JavaScript → framework?
- Berapa lama untuk bisa bikin website sederhana?
- Project apa yang realistis untuk pemula?
```

---

## 3. Debug Error dengan AI

### 🐛 Debug Workflow: Error → Fix → Done!

```
┌─────────────────────────────────────────────────────────────────────┐
│                    DEBUG WORKFLOW DENGAN AI                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐      │
│  │ 🔴 ERROR │──▶│ 🤖 Copy  │──▶│ 💡 Get   │──▶│ ✅ Test  │      │
│  │ Terjadi! │   │ to AI    │   │ Fix      │   │ & Done!  │      │
│  └──────────┘   └──────────┘   └──────────┘   └──────────┘      │
│       │              │               │               │              │
│       ▼              ▼               ▼               ▼              │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐      │
│  │• Baca    │   │• Paste   │   │• Pahami  │   │• Jalankan │      │
│  │  error   │   │  kode    │   │  kenapa  │   │  kode     │      │
│  │  message │   │• Paste   │   │  error   │   │• Cek      │      │
│  │• Pahami  │   │  error   │   │• Copy    │   │  hasil    │      │
│  │  apa yang│   │• Jelaskan│   │  fix-nya │   │• Kalau    │      │
│  │  terjadi │   │  konteks │   │          │   │  masih    │      │
│  └──────────┘   └──────────┘   └──────────┘   │  error,   │      │
│                                                 │  ulang!   │      │
│  🔑 TIPS:                                       └──────────┘      │
│  • JANGAN langsung copy-paste solusi AI tanpa pahami!            │
│  • Minta AI menjelaskan step-by-step                             │
│  • Pahami error-nya dulu, baru lihat solusi AI                   │
│  • Simpan error yang pernah dihadapi = pengalaman berharga       │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 4: Debug Kode

**Prompt 7 — Debug Penuh Penjelasan:**
```
Kode saya tidak berjalan benar. Data saya tidak muncul di layar.
Berikut kode lengkapnya:

\`\`\`python
data = [
    {"nama": "Andi", "nilai": 85},
    {"nama": "Budi", "nilai": 92},
    {"nama": "Citra", "nilai": 78}
]

def tampilkan_semua():
    for i in data:
        print(f"Nama: {i[''nama'']}, Nilai: {i[''nilai'']}")

def cari_nama(nama):
    for i in data:
        if i["nama"] = nama:
            return i
    return None

# Coba cari
hasil = cari_nama("Budi")
print(hasil["nama"])
\`\`\`

Minta AI untuk:
1. Identifikasi semua error
2. Jelaskan kenapa error
3. Berikan kode yang sudah diperbaiki
4. Jelaskan setiap perubahan
```

**Prompt 8 — Debug Secara Bertahap:**
```
Tolong debug kode ini step by step. Jangan langsung kasih
solusi. Tanya saya pertanyaan untuk membimbing saya menemukan
error sendiri:

\`\`\`python
def hitung_jumlah(items):
    jumlah = 0
    for item in items:
        jumlah = jumlah + item[''harga''] * item[''qty'']
    return jumlah

keranjang = [
    {"nama": "Buku", "harga": 50000},
    {"nama": "Pensil", "harga": 5000, "qty": 3}
]

print(hitung_jumlah(keranjang))
\`\`\`
```

> 💡 **Tips:** Minta AI membimbing secara bertahap agar kamu benar-benar memahami, bukan hanya menyalin solusi.

---

## 4. Buat Function dengan AI

### Kategori 5: Membuat Function

**Prompt 9 — Function Sederhana:**
```
Ajarin saya membuat function di Python untuk:
menghitung luas dan keliling persegi panjang.

Tolong berikan:
1. Penjelasan konsep function
2. Syntax function
3. Parameter dan return value
4. Contoh kode dengan fungsi `hitung_luas` dan `hitung_keliling`
5. Cara memanggil function dengan argumen berbeda
6. Latihan: buat function untuk menghitung volume balok
```

```python
# Function menghitung luas persegi panjang
def hitung_luas(panjang, lebar):
    """Menghitung luas persegi panjang."""
    return panjang * lebar

# Function menghitung keliling
def hitung_keliling(panjang, lebar):
    """Menghitung keliling persegi panjang."""
    return 2 * (panjang + lebar)

# Memanggil function
luas = hitung_luas(10, 5)
keliling = hitung_keliling(10, 5)
print(f"Luas: {luas}")        # Output: 50
print(f"Keliling: {keliling}") # Output: 30
```

**Prompt 10 — Function dengan Validation:**
```
Buatkan versi yang lebih robust dari function di atas.
Tambahkan:
1. Validasi input (harus angka positif)
2. Default value untuk parameter
3. Error handling yang jelas
4. Docstring yang lengkap
```

```python
def hitung_luas(panjang: float, lebar: float) -> float:
    """
    Menghitung luas persegi panjang.

    Args:
        panjang (float): Panjang dalam satuan apapun
        lebar (float): Lebar dalam satuan apapun

    Returns:
        float: Luas persegi panjang

    Raises:
        ValueError: Jika input bukan angka positif
    """
    if not isinstance(panjang, (int, float)):
        raise ValueError("Panjang harus berupa angka")
    if not isinstance(lebar, (int, float)):
        raise ValueError("Lebar harus berupa angka")
    if panjang <= 0 or lebar <= 0:
        raise ValueError("Panjang dan lebar harus positif")

    return panjang * lebar
```

---

## 5. CRUD App Pertama

### 🔄 CRUD Operations Visual Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│              CRUD OPERATIONS — APA DAN BAGAIMANA?                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐          │
│  │ 📝 C     │  │ 📖 R     │  │ ✏️ U     │  │ 🗑️ D     │          │
│  │ CREATE   │  │  READ    │  │  UPDATE  │  │  DELETE  │          │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘          │
│       │              │             │              │                  │
│       ▼              ▼             ▼              ▼                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐          │
│  │ Tambah   │  │ Lihat    │  │ Ubah     │  │ Hapus    │          │
│  │ Data     │  │ Semua    │  │ Data     │  │ Data     │          │
│  │ Baru     │  │ Data     │  │          │  │          │          │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘          │
│       │              │             │              │                  │
│       ▼              ▼             ▼              ▼                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐          │
│  │INSERT    │  │SELECT *  │  │UPDATE    │  │DELETE    │          │
│  │INTO...   │  │FROM...   │  │SET...    │  │FROM...   │          │
│  │VALUES... │  │WHERE...  │  │WHERE...  │  │WHERE...  │          │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘          │
│                                                                     │
│  🐍 Python + CSV:                                                  │
│  C → writerow()     R → reader() / pd.read_csv()                 │
│  U → overwite row   D → filter & rewrite                          │
│                                                                     │
│  💡 CRUD = fondasi 90% aplikasi! Kuasai ini, kamu bisa bangun     │
│     hampir semua jenis aplikasi.                                   │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 6: Membangun CRUD

**Prompt 11 — CRUD App Python:**
```
Bantu saya membuat aplikasi CRUD sederhana dengan Python:
- Manajemen data siswa (nama, NIS, kelas, nilai)
- Simpan di file CSV
- Fitur: Tambah, Lihat Semua, Cari, Update, Hapus
- Menu di terminal (console app)
- Gunakan fungsi yang modular

Berikan kode lengkap dengan penjelasan setiap bagian.
```

```python
import csv
import os

FILE_NAME = "data_siswa.csv"

# Header CSV
HEADERS = ["NIS", "Nama", "Kelas", "Nilai"]

def init_file():
    """Buat file CSV jika belum ada."""
    if not os.path.exists(FILE_NAME):
        with open(FILE_NAME, "w", newline="") as f:
            writer = csv.writer(f)
            writer.writerow(HEADERS)

def tambah_siswa():
    """Tambah data siswa baru."""
    nis = input("Masukkan NIS: ")
    nama = input("Masukkan Nama: ")
    kelas = input("Masukkan Kelas: ")
    nilai = input("Masukkan Nilai: ")

    with open(FILE_NAME, "a", newline="") as f:
        writer = csv.writer(f)
        writer.writerow([nis, nama, kelas, nilai])
    print(f"✅ Data {nama} berhasil ditambahkan!")

def lihat_semua():
    """Tampilkan semua data siswa."""
    with open(FILE_NAME, "r") as f:
        reader = csv.reader(f)
        rows = list(reader)

    if len(rows) <= 1:
        print("📭 Belum ada data siswa.")
        return

    print(f"\n{''NIS'':<10} {''Nama'':<15} {''Kelas'':<8} {''Nilai'':<6}")
    print("-" * 42)
    for row in rows[1:]:
        print(f"{row[0]:<10} {row[1]:<15} {row[2]:<8} {row[3]:<6}")

def cari_siswa():
    """Cari siswa berdasarkan NIS atau nama."""
    keyword = input("Masukkan NIS atau Nama: ").lower()
    found = False
    with open(FILE_NAME, "r") as f:
        reader = csv.reader(f)
        next(reader)  # Skip header
        for row in reader:
            if keyword in row[0].lower() or keyword in row[1].lower():
                print(f"Ditemukan: {row[1]} (NIS: {row[0]}, "
                      f"Kelas: {row[2]}, Nilai: {row[3]})")
                found = True
    if not found:
        print("❌ Data tidak ditemukan.")

def menu():
    """Tampilkan menu utama."""
    init_file()
    while True:
        print("\n===== MENU APLIKASI SISWA =====")
        print("1. Tambah Siswa")
        print("2. Lihat Semua Siswa")
        print("3. Cari Siswa")
        print("4. Keluar")

        pilihan = input("\nPilihan (1-4): ")

        if pilihan == "1":
            tambah_siswa()
        elif pilihan == "2":
            lihat_semua()
        elif pilihan == "3":
            cari_siswa()
        elif pilihan == "4":
            print("👋 Sampai jumpa!")
            break
        else:
            print("❌ Pilihan tidak valid!")

# Jalankan aplikasi
if __name__ == "__main__":
    menu()
```

**Prompt 12 — Upgrade CRUD:**
```
Saya punya CRUD app sederhana di atas. Tolong bantu upgrade:
1. Tambah fitur Update dan Hapus
2. Validasi input (NIS harus unik)
3. Export ke Excel
4. Sortir data berdasarkan nilai
5. Tambahkan warna di terminal output
```

---

## Prompt Templates untuk Coding

Gunakan template ini sebagai starting point saat belajar coding dengan AI:

### Template: Belajar Konsep
```
Saya pemula di [BAHASA]. Jelaskan konsep [TOPIK] dengan:
1. Definisi sederhana
2. Analogi kehidupan nyata
3. Contoh kode (komentari setiap baris)
4. Latihan soal untuk saya coba
```

### Template: Debug
```
Kode [BAHASA] saya error. [PASTE KODE]

Error: [PASTE ERROR]
Yang saya harapkan: [JELASKAN]
Yang terjadi: [JELASKAN]

Tolong bantu saya pahami error-nya dan perbaiki.
Jangan langsung kasih solusi — bimbing saya langkah demi langkah.
```

### Template: Belajar Function
```
Tolong buatkan function di [BAHASA] untuk:
[FUNGSI YANG DIINGINKAN]

Sertakan:
1. Kode dengan komentar
2. Penjelasan parameter dan return
3. Contoh pemanggilan
4. Test case
```

### Template: Build App
```
Saya mau buat [TIPE APP] dengan [BAHASA].
Fitur yang dibutuhkan:
- [FITUR 1]
- [FITUR 2]
- [FITUR 3]

Tolong berikan:
1. Struktur folder
2. Kode lengkap (modular)
3. Cara menjalankan
4. Screenshot deskripsi tampilan
```

---

## Key Takeaways

1. **Mulai dengan tool gratis** — GitHub Copilot (student), ChatGPT, DeepSeek
2. **Baca error dengan sabar** — AI menjelaskan error lebih baik dari buku
3. **Bimbingan bertahap lebih baik** — minta AI membimbing, jangan langsung kasih jawaban
4. **Function adalah fondasi** — kuasai sebelum lanjut ke CRUD
5. **Bangun project nyata** — CRUD app adalah langkah pertama yang bagus
6. **Jangan malu bertanya** — AI tidak akan menghakimi pertanyaanmu

---

## Practice Exercises

1. **Hello World Challenge:** Install Python di komputermu. Buat program pertama yang menampilkan nama, tanggal lahir, dan jurusanmu.

2. **Error Hunter:** Sengaja buat 5 error berbeda dalam kode Python. Gunakan AI untuk membantu memahami dan memperbaiki setiap error.

3. **Function Builder:** Buat 3 function sederhana: menghitung luas lingkaran, konversi suhu Celsius- Fahrenheit, dan menghitung faktorial.

4. **CRUD Mini Project:** Buat aplikasi CRUD untuk data buku (judul, penulis, tahun, kategori) dengan Python. Simpan di file CSV.

5. **Upgrade Challenge:** Ambil CRUD app dari langkah 6. Tambahkan fitur baru yang diusulkan oleh AI.

---

## Next Module

👉 **Module 12: AI untuk Coding Level Lanjutan** — Membahas refactoring, arsitektur, desain database, API, testing, dan membangun full-stack application dengan bantuan AI.',
  NULL,
  '{"slug":"11-ai-untuk-coding-dasar","type":"theory"}',
  120,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '11-ai-untuk-coding-dasar',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-11-ai-untuk-coding-dasar',
  'offering-ai-complete',
  'cb-ai-11-ai-untuk-coding-dasar',
  'Module 11: AI untuk Coding Level Pemula',
  '11-ai-untuk-coding-dasar',
  120,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-11-latihan-coding-dasar',
  'text',
  'Latihan Modul 11: Prompt Challenge Coding Dasar',
  '# 🎯 Latihan Modul 11: Prompt Challenge Coding Dasar

Latihan praktis untuk pemula coding yang ingin memanfaatkan AI sebagai pair programmer. Dari memahami kode sampai membangun CRUD app pertama!

> **Waktu total: ±120 menit** | **Total latihan: 7 aktivitas**
> **Catatan:** Gunakan browser untuk coding online (CodePen, JSFiddle, Replit) atau editor lokal (VS Code).

---

## 🔍 Latihan 1: Pahami 5 Snippet Kode dengan AI
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar memahami kode orang lain dengan bantuan AI menjelaskan baris per baris.

### Snippet 1 — JavaScript
```javascript
const numbers = [1, 2, 3, 4, 5];
const doubled = numbers.map(n => n * 2);
const evens = doubled.filter(n => n % 2 === 0);
console.log(evens); // Output: ???
```

**Prompt:**
```
Jelaskan kode JavaScript ini baris per baris. Untuk setiap baris:
1. Apa yang dilakukan
2. Variabel apa yang terpengaruh
3. Output pada baris tersebut

const numbers = [1, 2, 3, 4, 5];
const doubled = numbers.map(n => n * 2);
const evens = doubled.filter(n => n % 2 === 0);
console.log(evens);

Setelah penjelasan, jawab: apa output terakhirnya?
```

### Snippet 2 — PHP
```php
<?php
function hitungFaktorial($n) {
    if ($n <= 1) return 1;
    return $n * hitungFaktorial($n - 1);
}
echo hitungFaktorial(5);
?>
```

**Prompt:**
```
Jelaskan kode PHP ini. Fokuskan pada:
1. Apa itu recursive function?
2. Trace execution dari hitungFaktorial(5) — langkah demi langkah
3. Apa output akhirnya?
4. Kapan function berhenti rekursi?

<?php
function hitungFaktorial($n) {
    if ($n <= 1) return 1;
    return $n * hitungFaktorial($n - 1);
}
echo hitungFaktorial(5);
?>
```

### Snippet 3 — HTML + CSS
```html
<div class="container">
  <h1 class="title">Hello World</h1>
  <p class="subtitle">Belajar CSS</p>
</div>

<style>
.container {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  min-height: 100vh;
  background: linear-gradient(135deg, #667eea, #764ba2);
}
.title { color: white; font-size: 3rem; }
.subtitle { color: rgba(255,255,255,0.8); }
</style>
```

**Prompt:**
```
Jelaskan kode HTML/CSS ini. Jawab:
1. Apa yang dilakukan display: flex dengan kombinasi
   flex-direction, align-items, justify-content?
2. Apa visual effect dari linear-gradient?
3. min-height: 100vh artinya apa?
4. Bagaimana cara mengubah background jadi warna solid?
5. Apa yang terjadi jika saya hapus flex-direction: column?
```

### Snippet 4 — SQL
```sql
SELECT
    d.nama_departemen,
    COUNT(e.id) as jumlah_karyawan,
    AVG(e.gaji) as rata_rata_gaji
FROM karyawan e
JOIN departemen d ON e.departemen_id = d.id
GROUP BY d.nama_departemen
HAVING COUNT(e.id) > 5
ORDER BY rata_rata_gaji DESC;
```

**Prompt:**
```
Jelaskan query SQL ini secara detail:
1. Apa yang dilakukan setiap clause (SELECT, FROM, JOIN, 
   GROUP BY, HAVING, ORDER BY)?
2. Apa bedanya WHERE dan HAVING?
3. Membuat ilustrasi tabel input dan output
4. Bisakah saya tambahkan filter tahun masuk? Bagaimana caranya?
```

### Snippet 5 — Python
```python
students = [
    {"nama": "Andi", "nilai": 85},
    {"nama": "Budi", "nilai": 72},
    {"nama": "Citra", "nilai": 90},
    {"nama": "Dina", "nilai": 65},
    {"nama": "Eko", "nilai": 78}
]

lulus = [s for s in students if s["nilai"] >= 75]
rata_rata = sum(s["nilai"] for s in students) / len(students)

print(f"Lulus: {len(lulus)} dari {len(students)}")
print(f"Rata-rata: {rata_rata:.1f}")
```

**Prompt:**
```
Jelaskan kode Python ini. Fokus pada:
1. Apa itu list comprehension? ([s for s in students if ...])
2. Apa itu generator expression? (sum(s["nilai"] for s in ...))
3. Apa arti :.1f di f-string?
4. Trace output dari kode ini
5. Buat versi yang sama tapi gunakan loop biasa (bukan comprehension)
```

### ✅ Cek Paham
- [ ] Bisa menjelaskan setiap baris kode untuk 5 snippet
- [ ] Bisa memprediksi output sebelum mengecek dengan AI
- [ ] Menyimpan penjelasan yang paling membantu pemahaman

---

## 🐛 Latihan 2: Debug 5 Error Berbeda
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar mengidentifikasi dan memperbaiki error kode menggunakan AI.

### Error #1 — JavaScript TypeError
```javascript
const user = null;
console.log(user.name);
// Error: Cannot read properties of null
```

**Prompt:**
```
Kode saya error "Cannot read properties of null (reading ''name'')".
Kenapa ini terjadi dan bagaimana cara fix-nya?

const user = null;
console.log(user.name);

Juga berikan 3 cara berbeda untuk handle null safely
di JavaScript modern.
```

### Error #2 — PHP Undefined Index
```php
<?php
$data = ["nama" => "Budi", "umur" => 20];
echo $data["alamat"];
// Warning: Undefined array key "alamat"
?>
```

**Prompt:**
```
PHP saya muncul warning "Undefined array key". Kode saya:

<?php
$data = ["nama" => "Budi", "umur" => 20];
echo $data["alamat"];
?>

Bagaimana cara:
1. Cek apakah key ada sebelum diakses?
2. Berikan default value jika key tidak ada?
3. Gunakan null coalescing operator?
Tunjukkan semua cara dengan kode.
```

### Error #3 — CSS Layout Broken
```css
.parent {
  width: 100%;
  height: 300px;
}
.child {
  width: 200px;
  height: 100px;
  float: left;
  background: blue;
}
/* Parent tidak menampung child (height collapse) */
```

**Prompt:**
```
CSS saya ada masalah height collapse. Parent element tidak
menampung child yang di-float. 

.parent { width: 100%; height: 300px; }
.child { width: 200px; height: 100px; float: left; }

Berikan 4 cara untuk fix masalah float collapse:
1. Overflow method
2. Clearfix hack
3. Display: flow-root
4. Flexbox modern

Jelaskan kelebihan dan kekurangan masing-masing.
```

### Error #4 — Python IndentationError
```python
def hitung_total(items):
total = 0
for item in items:
total += item["harga"] * item["qty"]
return total
```

**Prompt:**
```
Python saya error IndentationError. Saya pakai VS Code.
Berikut kodenya:

def hitung_total(items):
total = 0
for item in items:
total += item["harga"] * item["qty"]
return total

Jelaskan:
1. Kenapa Python sangat strict soal indentation?
2. Perbedaan space vs tab?
3. Best practice indentation di Python?
4. Bagaimana konfigurasi VS Code agar selalu pakai space?
```

### Error #5 — JavaScript Async/Await
```javascript
async function getData() {
  const response = await fetch(''https://api.example.com/data'');
  const data = response.json();
  console.log(data);
}
getData();
```

**Prompt:**
```
Fetch data saya selalu return Promise, bukan data asli.
Kode saya:

async function getData() {
  const response = await fetch(''https://api.example.com/data'');
  const data = response.json();
  console.log(data);
}

Output: Promise {<pending>}

Apa yang salah? Kenapa response.json() juga perlu await?
Buatkan versi yang benar dengan error handling.
```

### ✅ Cek Paham
- [ ] Bisa menjelaskan penyebab setiap error
- [ ] Bisa memberikan minimal 2 solusi berbeda per error
- [ ] Bisa mencegah error serupa di kode masa depan

---

## ⚙️ Latihan 3: Buat 5 Function Sederhana dari Deskripsi
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menerjemahkan deskripsi bahasa manusia menjadi kode fungsi.

### Function #1 — Kalkulator Diskon
```
Buatkan function JavaScript:
- Nama: hitungDiskon(harga, persenDiskon)
- Input: harga (number), persenDiskon (number, 0-100)
- Output: harga setelah diskon (number)
- Handle error: harga tidak boleh negatif, diskon 0-100

Setelah dibuat, saya mau pakai:
hitungDiskon(100000, 20) → harusnya 80000
hitungDiskon(50000, 0) → harusnya 50000
hitungDiskon(-100, 10) → harusnya throw error
```

### Function #2 — Validasi Email
```
Buatkan function JavaScript:
- Nama: validasiEmail(email)
- Input: string email
- Output: object { valid: boolean, pesan: string }
- Validasi: format email benar, ada @, ada domain

Test cases:
validasiEmail("budi@gmail.com") → { valid: true, ... }
validasiEmail("budi") → { valid: false, pesan: "..." }
validasiEmail("") → { valid: false, pesan: "..." }
```

### Function #3 — Format Rupiah
```
Buatkan function JavaScript:
- Nama: formatRupiah(angka)
- Input: number (misal 1500000)
- Output: string format Indonesia (Rp 1.500.000)

Test cases:
formatRupiah(0) → "Rp 0"
formatRupiah(50000) → "Rp 50.000"
formatRupiah(1500000) → "Rp 1.500.000"
formatRupiah(1234567890) → "Rp 1.234.567.890"

Tunjukkan 2 cara berbeda (manual + toLocaleString)
```

### Function #4 — Sorting Siswa
```
Buatkan function JavaScript:
- Nama: urutkanSiswa(siswa, kunci, arah)
- Input: array objek siswa, kunci field, arah (''asc''/''desc'')
- Output: array terurut

Data sample:
const siswa = [
  { nama: "Andi", nilai: 85 },
  { nama: "Budi", nilai: 72 },
  { nama: "Citra", nilai: 90 }
]

Test:
urutkanSiswa(siswa, "nilai", "desc") → Citra, Andi, Budi
urutkanSiswa(siswa, "nama", "asc") → Andi, Budi, Citra
```

### Function #5 — Generate Password
```
Buatkan function JavaScript:
- Nama: generatePassword(panjang, options)
- Input: panjang (number), options (object)
  options = { uppercase: true, lowercase: true, 
              numbers: true, symbols: true }
- Output: string password random

Contoh:
generatePassword(12, { uppercase: true, numbers: true })
→ "Xk9mP2nR4wQ7" (random)

Include penjelasan cara kerja Math.random() dan karakter pool.
```

### ✅ Cek Paham
- [ ] Semua 5 function bisa dijalankan tanpa error
- [ ] Setiap function memiliki minimal 3 test case
- [ ] Bisa menjelaskan cara kerja function kepada orang lain

---

## 📦 Latihan 4: Build CRUD App Pertama (Todo List)
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Membangun aplikasi Todo List pertama yang bisa Create, Read, Update, dan Delete data.

### Prompt Utama — Bangun dari Nol
```
Saya pemula ingin membuat Todo List app pertama saya dengan
HTML, CSS, dan JavaScript (vanilla, tanpa framework).

Fitur yang harus ada:
1. Tambah todo baru (input + tombol)
2. Tandai todo selesai (klik checkbox)
3. Hapus todo (tombol hapus)
4. Edit todo (klik teks untuk edit)
5. Filter: Semua / Aktif / Selesai
6. Counter: "X dari Y todo selesai"

Buat dalam 1 file HTML saja (inline CSS dan JS).

Instruksi:
- Tulis kode lengkap yang bisa langsung dijalankan di browser
- Berikan komentar di bagian penting
- Gunakan desain modern dan clean
- Responsive untuk mobile
```

### Prompt Tambahan — Tingkatkan Fitur
```
Setelah todo list basic selesai, tambahkan fitur berikut:

1. localStorage: Data todo tersimpan di browser
   (tidak hilang saat refresh halaman)
2. Drag and drop: Bisa urutkan todo dengan drag
3. Dark mode toggle: Tombol untuk switch dark/light mode
4. Keyboard shortcut: Enter untuk tambah, Escape untuk batal

Tunjukkan kode tambahannya saja (bukan ulang dari awal).
Jelaskan kode baru yang ditambahkan.
```

### Prompt — Export ke JSON
```
Tambahkan tombol "Export" yang bisa download semua todo
dalam format JSON. Sertakan:
- Judul file: todo-list-[tanggal].json
- Data: array of todo objects
- Metadata: export date, total items
```

### Contoh Output yang Diharapkan
```
✅ Aplikasi Todo List yang berjalan di browser
✅ Bisa tambah, edit, hapus, dan tandai selesai todo
✅ Data tersimpan di localStorage
✅ Filter berfungsi dengan benar
✅ Tampilan responsive dan menarik
```

### Checklist Build
- [ ] Buat file `todo.html`
- [ ] Implement CRUD dasar
- [ ] Tambah styling yang menarik
- [ ] Implement localStorage
- [ ] Test semua fitur
- [ ] Coba di mobile browser

### ✅ Cek Paham
- [ ] Todo list berjalan tanpa error di browser
- [ ] Semua operasi CRUD berfungsi
- [ ] Data bertahan saat browser di-refresh
- [ ] Bisa menjelaskan flow data dari input sampai tampilan

---

## 🔨 Latihan 5: Refactor Kode Jelek Jadi Bersih
**⭐⭐ Kesulitan: Mudah** | **⏱️ Waktu: 10 menit**

### Tujuan
Belajar meningkatkan kualitas kode dengan teknik refactoring.

### Kode "Jelek" yang Perlu Di-refactor
```javascript
// Kode ini BERFUNGSI tapi jelek. Refactor jadi lebih bersih!

function p(a, b, c) {
  var x = "";
  if (c == "s") {
    for (var i = 0; i < b.length; i++) {
      if (b[i][2] >= a) {
        x = x + b[i][0] + " (" + b[i][1] + " tahun) - Nilai: " + b[i][2] + "\n";
      }
    }
  } else if (c == "n") {
    for (var i = 0; i < b.length; i++) {
      if (b[i][2] < a) {
        x = x + b[i][0] + " (" + b[i][1] + " tahun) - Nilai: " + b[i][2] + "\n";
      }
    }
  }
  return x;
}

// Contoh pakai:
var data = [["Andi", 20, 85], ["Budi", 21, 72], ["Citra", 19, 90]];
console.log(p(75, data, "s"));
```

### Prompt Refactoring
```
Berikut kode JavaScript yang berfungsi tapi jelek. Refactor
menjadi kode yang bersih dan profesional.

Aturan refactoring:
1. Nama variabel dan function harus deskriptif
2. Gunakan const/let, bukan var
3. Gunakan modern JS features (template literals, arrow fn)
4. Pisahkan logika yang berulang
5. Tambahkan error handling
6. Tambahkan komentar yang menjelaskan TUJUAN

Kode asli:
[tempel kode di atas]

Tunjukkan:
- Kode sebelum vs sesudah refactoring
- Penjelasan setiap perubahan
- Kenapa perubahan ini lebih baik
```

### Kode "Jelek" #2 — Callback Hell
```javascript
function getData(userId, callback) {
  setTimeout(function() {
    var user = {id: userId, name: "Andi"};
    setTimeout(function() {
      var posts = [{id: 1, title: "Hello"}];
      setTimeout(function() {
        var comments = [{id: 1, text: "Nice!"}];
        callback(user, posts, comments);
      }, 500);
    }, 500);
  }, 500);
}
```

**Prompt:**
```
Ubah kode callback hell di atas menjadi modern JavaScript
menggunakan:
1. Promise
2. async/await
3. Error handling dengan try-catch
4. Tambahkan log untuk setiap step
```

### ✅ Cek Paham
- [ ] Kode setelah refactor lebih mudah dibaca
- [ ] Nama variabel dan function lebih deskriptif
- [ ] Menggunakan fitur JavaScript modern

---

## 🔎 Latihan 6: Code Review — Minta AI Review Kode Kamu
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar melakukan code review profesional dengan bantuan AI.

### Prompt Code Review
```
Lakukan code review untuk kode saya. Evaluasi aspek:

1. CORRECTNESS — Apakah kode berfungsi dengan benar?
2. READABILITY — Apakah kode mudah dibaca dan dipahami?
3. PERFORMANCE — Ada bottleneck performa?
4. SECURITY — Ada potensi vulnerability?
5. BEST PRACTICES — Sudah sesuai standar industri?
6. MAINTAINABILITY — Mudah diubah/ditambah fitur?

Untuk setiap issue, berikan:
- Severity: 🔴 Critical / 🟡 Warning / 🔵 Info
- Lokasi: baris ke-berapa
- Penjelasan masalah
- Saran perbaikan (dengan kode)
- Contoh kode yang lebih baik

Kode saya:
```

### Buat Kode untuk Di-review
Buat kode sederhana (misal: function validasi form login) lalu minta AI review:

```javascript
function login(username, password) {
  if (username == "admin" && password == "admin123") {
    return true;
  } else {
    return false;
  }
}

function showDashboard(user) {
  document.getElementById("content").innerHTML = 
    "Welcome " + user.username + "!";
}

function handleLogin() {
  var u = document.getElementById("user").value;
  var p = document.getElementById("pass").value;
  if (login(u, p)) {
    showDashboard({username: u});
  } else {
    alert("Salah!");
  }
}
```

### Prompt Follow-up
```
Berdasarkan review di atas, buatkan versi kode yang sudah
diperbaiki. Juga buatkan:
1. Test cases untuk function login()
2. Versi yang menggunakan form validation
3. Tambahkan loading state saat login
4. Buatkan komentar JSDoc untuk setiap function
```

### ✅ Cek Paham
- [ ] Bisa mengidentifikasi minimal 5 issue dari kode sendiri
- [ ] Bisa menjelaskan severity setiap issue
- [ ] Kode versi review lebih baik dari versi awal

---

## 🌐 Latihan 7: Buat API Sederhana dengan AI
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 30 menit**

### Tujuan
Belajar membuat REST API sederhana dengan Node.js/Express atau Python/Flask.

### Prompt API dengan Node.js
```
Saya ingin membuat REST API sederhana dengan Node.js dan
Express untuk data Mahasiswa.

API yang harus dibuat:
GET    /api/mahasiswa         — List semua mahasiswa
GET    /api/mahasiswa/:id     — Detail 1 mahasiswa
POST   /api/mahasiswa         — Tambah mahasiswa baru
PUT    /api/mahasiswa/:id     — Update mahasiswa
DELETE /api/mahasiswa/:id     — Hapus mahasiswa

Data model Mahasiswa:
- id (auto increment)
- nama (string)
- nim (string, unique)
- jurusan (string)
- semester (number)
- createdAt (timestamp)

Instruksi:
1. Tulis kode lengkap (server.js)
2. Gunakan array in-memory (tanpa database dulu)
3. Setiap endpoint harus return JSON
4. Sertakan error handling
5. Tambahkan validasi input
6. Berikan instruksi cara menjalankan (npm init, install, dll)
7. Berikan contoh testing dengan curl
```

### Prompt API dengan Python/Flask
```
Saya ingin membuat REST API sederhana dengan Python dan
Flask untuk data Buku Perpustakaan.

API yang harus dibuat:
GET    /api/buku              — List semua buku
GET    /api/buku/:id          — Detail 1 buku
POST   /api/buku              — Tambah buku baru
PUT    /api/buku/:id          — Update buku
DELETE /api/buku/:id          — Hapus buku
GET    /api/buku/search?q=    — Search buku

Data model:
- id, judul, pengarang, penerbit, tahun, stok

Instruksi lengkap dari setup sampai test.
```

### Prompt — Testing dengan curl
```
Setelah API selesai dibuat, buatkan script testing lengkap:

1. Curl untuk setiap endpoint
2. Jalankan semua test secara berurutan
3. Harus menunjukkan semua operasi CRUD berhasil
4. Test juga error cases (data tidak ditemukan, input invalid)

Tampilkan output yang diharapkan dari setiap curl command.
```

### Contoh Output yang Diharapkan
```
$ node server.js
🚀 Server running on port 3000

$ curl http://localhost:3000/api/mahasiswa
{
  "status": "success",
  "data": [
    {"id": 1, "nama": "Andi", "nim": "2023001", ...}
  ],
  "total": 1
}

$ curl -X POST http://localhost:3000/api/mahasiswa \
  -H "Content-Type: application/json" \
  -d ''{"nama":"Budi","nim":"2023002","jurusan":"TI","semester":3}''
{
  "status": "success",
  "message": "Mahasiswa berhasil ditambahkan",
  "data": {"id": 2, ...}
}
```

### ✅ Cek Paham
- [ ] API berjalan tanpa error
- [ ] Semua 5+ endpoint berfungsi
- [ ] Bisa menjelaskan perbedaan GET, POST, PUT, DELETE
- [ ] Bisa menguji API dengan curl atau Postman

---

## 💡 Tips Sukses Latihan Coding

### Cara Belajar Coding dengan AI
- **Pahami dulu konsepnya** sebelum minta AI buatkan kode
- **Jangan copy-paste mentah** — ketik ulang sambil baca
- **Ubah variabel/fungsi** untuk memahami flow
- **Jalankan kode** langsung di browser/terminal
- **Modifikasi** kode AI untuk fitur tambahan

### Strategi Debugging
1. Baca error message dengan seksama
2. Cari baris yang disebutkan di error
3. Cek variabel di baris tersebut
4. Minta AI bantu jelaskan error
5. Fix satu error, test, lanjut ke error berikut

### Error yang Sering Terjadi
| Error | Penyebab Umum | Fix |
|-------|---------------|-----|
| TypeError | Akses property null/undefined | Cek dulu sebelum akses |
| ReferenceError | Variabel belum didefinisikan | Cek spelling & scope |
| SyntaxError | Kurung/koma/titik koma salah | Cek struktur kode |
| IndentationError | Indentasi tidak konsisten | Gunakan auto-format |

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Waktu (menit) |
|---------|----------|-----------------|---------------|
| 1. Pahami Kode | ☐ | ___ | ___ |
| 2. Debug Error | ☐ | ___ | ___ |
| 3. Buat Function | ☐ | ___ | ___ |
| 4. Build CRUD App | ☐ | ___ | ___ |
| 5. Refactor Kode | ☐ | ___ | ___ |
| 6. Code Review | ☐ | ___ | ___ |
| 7. Buat API | ☐ | ___ | ___ |

**Refleksi:**
1. Latihan mana yang paling menantang? Kenapa?
2. Skill coding apa yang paling meningkat setelah latihan ini?
3. Apa project coding pertama yang mau kamu buat setelah ini?

---

> **⬅️ Kembali ke Materi Modul 11** | **Selanjutnya: Modul 12 ➡️**',
  NULL,
  '{"slug":"11-latihan-coding-dasar","type":"exercise"}',
  125,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '11-latihan-coding-dasar',
  NULL,
  50,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-11-latihan-coding-dasar',
  'offering-ai-complete',
  'cb-ai-11-latihan-coding-dasar',
  'Latihan Modul 11: Prompt Challenge Coding Dasar',
  '11-latihan-coding-dasar',
  125,
  50,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-12-ai-untuk-coding-lanjutan',
  'text',
  'Module 12: AI untuk Coding Level Intermediate-Advanced',
  '# Module 12: AI untuk Coding Level Intermediate-Advanced

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan menguasai penggunaan AI untuk level coding lanjutan — refactoring, arsitektur, desain database, API design, testing, optimasi performa, dan full-stack development.

---

## 1. Tools untuk Level Lanjutan

### Tools AI Coding Premium

| Tool | Harga | Kemampuan Utama | Level |
|------|-------|-----------------|-------|
| **Cursor** | Gratis / Pro $20/bulan | AI-native editor, multi-file edit | Intermediate+ |
| **Claude Code** | $20/bulan | CLI-based, deep reasoning | Advanced |
| **v0.dev** | Gratis / Premium | Generate UI components | Full-stack |
| **GitHub Copilot** | $10/bulan | Auto-complete, chat, inline | Intermediate |
| **Windsurf** | Gratis / Pro | AI coding dengan context awareness | Intermediate+ |

### Kapan Pakai Tool Mana?

```
Pemula      → ChatGPT / DeepSeek (gratis, penjelasan detail)
Intermediate → Cursor + GitHub Copilot (cepat, terintegrasi editor)
Advanced    → Claude Code + Cursor (reasoning kuat, multi-file)
UI/UX       → v0.dev + Figma AI (generate komponen UI)
```

---

## 2. Refactoring dengan AI

### Kategori 1: Clean Code

**Prompt 1 — Refactor Spaghetti Code:**
```
Refactor kode Python berikut menjadi lebih clean dan maintainable.
Gunakan:
- Single Responsibility Principle
- Meaningful variable names
- DRY (Don''t Repeat Yourself)
- Proper error handling

[Paste kode yang berantakan]

Berikan perubahan yang dibuat dan penjelasannya.
```

```python
# SEBELUM: Spaghetti code
def process(d, t):
    total = 0
    for i in d:
        if t == "a":
            if i["q"] > 0:
                total += i["p"] * i["q"]
        elif t == "b":
            if i["q"] > 0:
                total += i["p"] * i["q"] * 0.9
    return total

# SESUDAH: Clean code
def calculate_total(items: list, discount_type: str) -> float:
    """
    Calculate total price of items with optional discount.

    Args:
        items: List of dicts with ''name'', ''price'', ''quantity''
        discount_type: ''regular'' or ''bulk''

    Returns:
        Total price after applicable discount
    """
    total = 0.0

    for item in items:
        quantity = item.get("quantity", 0)
        if quantity <= 0:
            continue

        subtotal = item["price"] * quantity

        if discount_type == "bulk":
            subtotal *= 0.9  # 10% discount for bulk orders

        total += subtotal

    return round(total, 2)
```

**Prompt 2 — Extract Function:**
```
Fungsi saya sudah terlalu panjang (200+ baris).
Tolong bantu saya:
1. Identifikasi bagian-bagian yang bisa di-extract
2. Rename fungsi dan variabel dengan nama yang lebih deskriptif
3. Buatkan modular structure
4. Tambahkan type hints

[Paste kode fungsi panjang]
```

---

## 3. Architecture Design

### 🏗️ Architecture Diagram: Frontend → API → Database

```
┌─────────────────────────────────────────────────────────────────────┐
│              FULL-STACK ARCHITECTURE OVERVIEW                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌─────────────────────────────────────────────────────────┐      │
│  │                    👤 USER / CLIENT                     │      │
│  │              Browser / Mobile App / Desktop             │      │
│  └───────────────────────┬─────────────────────────────────┘      │
│                          │ HTTP/HTTPS                              │
│  ┌───────────────────────▼─────────────────────────────────┐      │
│  │                  🎨 FRONTEND LAYER                      │      │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐              │      │
│  │  │ React /  │  │ Tailwind │  │ State    │              │      │
│  │  │ Svelte   │  │ CSS      │  │ Manager  │              │      │
│  │  └──────────┘  └──────────┘  └──────────┘              │      │
│  └───────────────────────┬─────────────────────────────────┘      │
│                          │ REST API / GraphQL                     │
│  ┌───────────────────────▼─────────────────────────────────┐      │
│  │                  ⚙️ BACKEND / API LAYER                  │      │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐              │      │
│  │  │ Routes / │  │ Auth     │  │ Business │              │      │
│  │  │ Handlers │  │ Middleware│  │ Logic    │              │      │
│  │  └──────────┘  └──────────┘  └──────────┘              │      │
│  │  Node.js / Express / FastAPI / Go / Laravel              │      │
│  └───────────┬───────────────────────┬─────────────────────┘      │
│              │                       │                             │
│  ┌───────────▼───────────┐  ┌────────▼───────────────────┐      │
│  │    🗄️ DATABASE        │  │   📦 EXTERNAL SERVICES      │      │
│  │  ┌──────────┐         │  │  ┌──────────┐ ┌──────────┐ │      │
│  │  │PostgreSQL│         │  │  │ Payment  │ │ Email    │ │      │
│  │  │ / MySQL  │         │  │  │ Gateway  │ │ Service  │ │      │
│  │  └──────────┘         │  │  └──────────┘ └──────────┘ │      │
│  │  ┌──────────┐         │  │  ┌──────────┐ ┌──────────┐ │      │
│  │  │  Redis   │         │  │  │ Cloud    │ │ CDN      │ │      │
│  │  │ (Cache)  │         │  │  │ Storage  │ │          │ │      │
│  │  └──────────┘         │  │  └──────────┘ └──────────┘ │      │
│  └───────────────────────┘  └────────────────────────────┘      │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 2: Arsitektur Aplikasi

**Prompt 3 — Pilih Arsitektur:**
```
Saya mau membangun aplikasi untuk [DESKRIPSI APLIKASI].
Data: [estimated users, data volume]
Platform: [web/mobile/both]
Budget infra: [Rp/bulan]

Bandingkan arsitektur yang relevan:
1. Monolith
2. Microservices
3. Serverless
4. Monorepo

Untuk masing-masing, jelaskan:
- Struktur folder
- Pro dan kontra
- Contoh tech stack
- Estimasi biaya
- Rekomendasi untuk kasus saya
```

**Prompt 4 — System Architecture:**
```
Buatkan system architecture untuk aplikasi e-commerce:
- Frontend: React.js
- Backend: Node.js + Express
- Database: PostgreSQL + Redis
- Auth: JWT + OAuth2
- Deployment: Docker + AWS

Sertakan:
1. High-level architecture diagram (ASCII)
2. Data flow untuk checkout process
3. Component interaction
4. Security considerations
5. Scaling strategy
```

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Browser   │────▶│  CloudFront  │────▶│   EC2/ ECS  │
│  (React)    │     │    (CDN)     │     │  (Node.js)  │
└─────────────┘     └──────────────┘     └──────┬──────┘
                                                 │
                    ┌───────────────┬────────────┼────────────┐
                    ▼               ▼            ▼            ▼
              ┌──────────┐  ┌──────────┐  ┌──────────┐ ┌──────────┐
              │ PostgreSQL│  │  Redis   │  │ S3 Buck- │ │ Stripe   │
              │  (Main)   │  │ (Cache)  │  │   et     │ │ (Payment)│
              └──────────┘  └──────────┘  └──────────┘ └──────────┘
```

---

## 4. Database Schema Design

### Kategori 3: Desain Database

**Prompt 5 — Database Schema:**
```
Buatkan database schema untuk aplikasi e-learning:
- Users (siswa, guru, admin)
- Courses (matkul, deskripsi, harga)
- Enrollments
- Lessons (video, materi, quiz)
- Submissions (tugas)
- Grades (nilai)

Untuk masing-masing table, berikan:
1. Nama kolom dan tipe data
2. Primary key dan foreign key
3. Index yang dibutuhkan
4. Sample data (3-5 baris)

Gunakan PostgreSQL syntax.
```

```sql
-- Users table
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    role VARCHAR(20) CHECK (role IN (''student'', ''instructor'', ''admin'')),
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

-- Courses table
CREATE TABLE courses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    instructor_id UUID REFERENCES users(id) ON DELETE SET NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) DEFAULT 0.00,
    category VARCHAR(50),
    is_published BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- Enrollments
CREATE TABLE enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    course_id UUID REFERENCES courses(id) ON DELETE CASCADE,
    enrolled_at TIMESTAMP DEFAULT NOW(),
    status VARCHAR(20) DEFAULT ''active'',
    UNIQUE(user_id, course_id)
);

-- Indexes
CREATE INDEX idx_courses_instructor ON courses(instructor_id);
CREATE INDEX idx_enrollments_user ON enrollments(user_id);
CREATE INDEX idx_enrollments_course ON enrollments(course_id);
```

**Prompt 6 — Optimize Query:**
```
Query ini lambat saat data mencapai 1 juta baris:

SELECT u.name, COUNT(e.id) as total_courses
FROM users u
JOIN enrollments e ON u.id = e.user_id
WHERE e.status = ''active''
GROUP BY u.name
HAVING COUNT(e.id) > 3;

Bantu saya:
1. Jalankan EXPLAIN ANALYZE (simulasi)
2. Identifikasi bottleneck
3. Buatkan index yang tepat
4. Rewrite query jika perlu
```

---

## 5. API Design

### Kategori 4: RESTful API

**Prompt 7 — Design API:**
```
Buatkan REST API design untuk aplikasi todo list:
- Endpoint untuk CRUD todos
- Endpoint untuk user management
- Authentication flow
- Pagination, filtering, sorting
- Error response format

Format: OpenAPI specification (YAML)
Include: request/response example untuk setiap endpoint
```

```yaml
# Todo API Endpoints
# Base URL: /api/v1

# Authentication
POST   /api/v1/auth/register    # Register user
POST   /api/v1/auth/login       # Login → JWT token
POST   /api/v1/auth/refresh     # Refresh token

# Todos (requires Bearer token)
GET    /api/v1/todos             # List todos (paginated)
POST   /api/v1/todos             # Create todo
GET    /api/v1/todos/:id         # Get todo detail
PUT    /api/v1/todos/:id         # Update todo
DELETE /api/v1/todos/:id         # Delete todo
PATCH  /api/v1/todos/:id/status  # Toggle status

# Query Parameters
# ?page=1&limit=20
# ?status=completed
# ?sort=created_at&order=desc
# ?search=keyword

# Response Format
{
  "status": "success",
  "data": { ... },
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "total_pages": 8
  }
}

# Error Format
{
  "status": "error",
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Title is required"
  }
}
```

**Prompt 8 — Implementasi API:**
```
Buatkan implementasi REST API menggunakan Express.js
untuk endpoint /api/v1/todos di atas.

Sertakan:
1. File structure
2. Routes, controllers, services (separation of concerns)
3. Input validation (zod/joi)
4. Error handling middleware
5. Rate limiting
6. Unit test skeleton
```

---

## 6. Testing

### 🧱 Testing Pyramid

```
┌─────────────────────────────────────────────────────────────────────┐
│                    TESTING PYRAMID                                  │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│                           /\                                        │
│                          /  \                                       │
│                         / E2E\        🔵 E2E TESTS (10%)          │
│                        / TESTS\       • Selenium, Playwright       │
│                       /────────\      • Full user journey          │
│                      /          \     • Slow & expensive           │
│                     / Integration\    🟡 INTEGRATION TESTS (30%)   │
│                    /    TESTS    \   • API testing                 │
│                   /──────────────\  • Database integration         │
│                  /                \ • Moderate speed                │
│                 /   UNIT TESTS     \🟢 UNIT TESTS (60%)           │
│                /                    • Jest, Vitest, Pytest         │
│               /────────────────────\• Fast & cheap                 │
│              /                      • Test individual functions    │
│             /                        • Highest coverage target    │
│                                                                     │
│  📊 Rule of Thumb:                                                 │
│  • 60% Unit Tests — test fungsi satu per satu                     │
│  • 30% Integration — test komponen bekerja sama                   │
│  • 10% E2E — test user journey lengkap                            │
│                                                                     │
│  🤖 AI membantu menulis test di SEMUA level!                      │
│  Prompt: "Buatkan unit test untuk fungsi [nama] menggunakan Jest" │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 5: Automated Testing

**Prompt 9 — Unit Test:**
```
Buatkan unit test untuk fungsi berikut menggunakan Jest:

\`\`\`python
def calculate_discount(price, percentage, min_purchase=100000):
    """Calculate discount with minimum purchase requirement."""
    if price < min_purchase:
        return 0
    if percentage < 0 or percentage > 100:
        raise ValueError("Percentage must be 0-100")
    return price * (percentage / 100)
\`\`\`

Include:
1. Happy path tests
2. Edge cases (boundary values)
3. Error cases
4. Test description yang deskriptif
```

```javascript
// calculateDiscount.test.js
const calculateDiscount = require(''./calculateDiscount'');

describe(''calculateDiscount'', () => {
  // Happy path
  test(''should calculate 10% discount on Rp 200,000'', () => {
    expect(calculateDiscount(200000, 10)).toBe(20000);
  });

  test(''should calculate 50% discount on Rp 1,000,000'', () => {
    expect(calculateDiscount(1000000, 50)).toBe(500000);
  });

  // Edge cases
  test(''should return 0 for purchase below minimum'', () => {
    expect(calculateDiscount(50000, 10)).toBe(0);
  });

  test(''should handle exactly minimum purchase'', () => {
    expect(calculateDiscount(100000, 10)).toBe(10000);
  });

  test(''should handle 0% discount'', () => {
    expect(calculateDiscount(200000, 0)).toBe(0);
  });

  test(''should handle 100% discount'', () => {
    expect(calculateDiscount(200000, 100)).toBe(200000);
  });

  // Error cases
  test(''should throw error for negative percentage'', () => {
    expect(() => calculateDiscount(200000, -10))
      .toThrow(''Percentage must be 0-100'');
  });

  test(''should throw error for percentage > 100'', () => {
    expect(() => calculateDiscount(200000, 150))
      .toThrow(''Percentage must be 0-100'');
  });

  // Custom minimum
  test(''should respect custom minimum purchase'', () => {
    expect(calculateDiscount(50000, 10, 30000)).toBe(5000);
  });
});
```

---

## 7. Performance Optimization

### Kategori 6: Optimasi

**Prompt 10 — Performance Audit:**
```
Website saya lambat. Berikut metrics Lighthouse:
- Performance: 45
- First Contentful Paint: 3.2s
- Largest Contentful Paint: 5.1s
- Time to Interactive: 6.8s
- Cumulative Layout Shift: 0.25

Tech stack: Next.js 14, PostgreSQL, deployed on Vercel

Bantu saya:
1. Identifikasi masalah utama
2. Buatkan prioritas perbaikan (high/medium/low)
3. Code example untuk setiap perbaikan
4. Estimasi dampak per perbaikan
```

**Prompt 11 — Database Optimization:**
```
Query saya lambat untuk dashboard analytics.
Tabel: transactions (5M rows), products (10K rows)

Query yang lambat:
SELECT p.name, COUNT(*) as sales_count, SUM(t.amount) as revenue
FROM transactions t
JOIN products p ON t.product_id = p.id
WHERE t.created_at BETWEEN ''2024-01-01'' AND ''2024-12-31''
GROUP BY p.name
ORDER BY revenue DESC
LIMIT 10;

Bantu saya optimasi:
1. Tambahkan index yang tepat
2. Rewrite query jika perlu
3. Pertimbangkan materialized view
4. Redis caching strategy
```

---

## 8. Full-Stack Project

### 📂 Full-Stack Project Structure Tree

```
┌─────────────────────────────────────────────────────────────────────┐
│              FULL-STACK PROJECT STRUCTURE                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  📁 my-fullstack-app/                                              │
│  ├── 📁 frontend/              ← React / Svelte / Vue              │
│  │   ├── 📁 src/                                                │
│  │   │   ├── 📁 components/      ← Reusable UI components         │
│  │   │   ├── 📁 pages/           ← Route pages                    │
│  │   │   ├── 📁 hooks/           ← Custom hooks                   │
│  │   │   ├── 📁 store/           ← State management               │
│  │   │   ├── 📁 utils/           ← Helper functions               │
│  │   │   └── App.tsx             ← Entry point                    │
│  │   ├── 📁 public/              ← Static assets                  │
│  │   ├── package.json                                                │
│  │   └── vite.config.ts                                             │
│  │                                                                   │
│  ├── 📁 backend/               ← Express / FastAPI / Laravel      │
│  │   ├── 📁 src/                                                │
│  │   │   ├── 📁 routes/          ← API endpoints                  │
│  │   │   ├── 📁 controllers/     ← Request handlers               │
│  │   │   ├── 📁 services/        ← Business logic                 │
│  │   │   ├── 📁 models/          ← Database models                │
│  │   │   ├── 📁 middleware/       ← Auth, validation, etc.        │
│  │   │   └── app.ts              ← Server entry point             │
│  │   ├── 📁 tests/               ← Unit & integration tests       │
│  │   └── package.json                                                │
│  │                                                                   │
│  ├── 📁 database/              ← Migrations & seeds               │
│  │   ├── 📁 migrations/                                           │
│  │   └── 📁 seeds/                                               │
│  │                                                                   │
│  ├── docker-compose.yml       ← Dev environment                   │
│  ├── .env.example             ← Environment variables             │
│  └── README.md                                                  │
│                                                                     │
│  💡 Struktur ini = best practice untuk project apapun!            │
└─────────────────────────────────────────────────────────────────────┘
```

### 🔄 API Design Flowchart

```
┌─────────────────────────────────────────────────────────────────────┐
│              API REQUEST FLOW — ENDPOINT → RESPONSE                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐      │
│  │ 🌐 Client│──▶│ 🔀 Route │──▶│ 🔐 Auth  │──▶│ ⚙️ Handler│      │
│  │ Request  │   │ Matching │   │ Middleware│   │ /Controller│     │
│  └──────────┘   └──────────┘   └──────────┘   └──────────┘      │
│                                                       │             │
│                    ┌──────────────────────────────────┘             │
│                    ▼                                                │
│              ┌──────────┐   ┌──────────┐   ┌──────────┐          │
│              │ 🔧 Valid- │──▶│ 📦 Busi- │──▶│ 🗄️ Data  │          │
│              │ ation    │   │ ness Log │   │ Access   │          │
│              └──────────┘   └──────────┘   └──────────┘          │
│                                                       │             │
│                    ┌──────────────────────────────────┘             │
│                    ▼                                                │
│              ┌──────────┐   ┌──────────┐                          │
│              │ 📤 Forma-│──▶│ 🌐 Client│                          │
│              │ t Respose│   │ Response │                          │
│              └──────────┘   └──────────┘                          │
│                                                                     │
│  Response Format:                                                  │
│  { "status": "success", "data": {...}, "meta": {...} }           │
│  { "status": "error", "error": { "code": "...", "message": "..." } }│
│                                                                     │
│  💡 Setiap request melewati pipeline ini — pahami alurnya!        │
└─────────────────────────────────────────────────────────────────────┘
```

### Kategori 7: Build Complete App

**Prompt 12 — Plan Full-Stack App:**
```
Saya mau membangun real-time chat application.

Requirements:
- User registration & login
- 1-on-1 and group chat
- Real-time messaging (WebSocket)
- File/image sharing
- Read receipts
- Online status
- Mobile responsive

Buatkan:
1. Tech stack recommendation
2. Database schema
3. API endpoints
4. Component architecture (React)
5. WebSocket event design
6. Deployment plan
```

**Prompt 13 — Dashboard E-Commerce:**
```
Buatkan admin dashboard untuk e-commerce:
- Ringkasan penjualan harian/mingguan/bulanan
- Grafik trend penjualan
- Daftar pesanan terbaru
- Manajemen produk (CRUD)
- Filter by date range, status, category

Tech: Next.js 14, Tailwind CSS, Chart.js
Database: mock data dulu

Berikan kode untuk halaman dashboard utama
dengan komponen yang reusable.
```

---

## Key Takeaways

1. **AI membantu di semua level coding** — dari refactoring hingga architecture design
2. **Gunakan AI untuk code review** — temukan masalah sebelum ke production
3. **Testing adalah investasi** — AI bisa membantu menulis test yang komprehensif
4. **Performance matters** — gunakan AI untuk audit dan optimasi
5. **Full-stack project = learning terbaik** — AI mempercepat setiap tahap
6. **Pilih tool yang tepat** — setiap level dan task punya tool optimal

---

## Practice Exercises

1. **Refactor Challenge:** Ambil kode project lama yang berantakan. Gunakan AI untuk refactor dan terapkan clean code principles.

2. **Architecture Design:** Desain arsitektur untuk aplikasi yang ingin kamu bangun. Gunakan AI untuk review dan bandingkan dengan best practices.

3. **Database Schema:** Buat database schema lengkap untuk project semester menggunakan PostgreSQL. Minta AI review untuk normalisasi dan indexing.

4. **API + Test:** Buat REST API sederhana (3-4 endpoints). Buatkan unit test dengan coverage minimal 80%.

5. **Full-Stack Sprint:** Dalam 1 minggu, bangun mini full-stack app (todo list atau chat sederhana) menggunakan bantuan AI untuk setiap tahap.

---

## Next Module

👉 **Module 13: AI untuk Presentasi** — Membahas cara membuat presentasi yang profesional menggunakan AI: dari outline, konten, speaker notes, hingga desain visual.',
  NULL,
  '{"slug":"12-ai-untuk-coding-lanjutan","type":"theory"}',
  130,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '12-ai-untuk-coding-lanjutan',
  NULL,
  60,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-12-ai-untuk-coding-lanjutan',
  'offering-ai-complete',
  'cb-ai-12-ai-untuk-coding-lanjutan',
  'Module 12: AI untuk Coding Level Intermediate-Advanced',
  '12-ai-untuk-coding-lanjutan',
  130,
  60,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-12-latihan-coding-lanjutan',
  'text',
  'Latihan Modul 12: Prompt Challenge Coding Lanjutan',
  '# 🎯 Latihan Modul 12: Prompt Challenge Coding Lanjutan

Latihan untuk developer yang sudah paham coding dasar dan ingin naik level: desain database, build API lengkap, testing, hingga full-stack mini project.

> **Waktu total: ±120 menit** | **Total latihan: 6 aktivitas**
> **Catatan:** Butuh pemahaman dasar HTML/CSS/JS, dan minimal 1 bahasa backend (Node.js/Python/PHP). Gunakan VS Code atau IDE favorit.

---

## 🗄️ Latihan 1: Desain Database Schema dari Requirements
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar mentranslasikan kebutuhan bisnis menjadi struktur database yang efisien.

### Prompt Desain Database
```
Saya ingin membangun sistem manajemen perpustakaan sekolah.
Berikut kebutuhannya:

FITUR:
1. Katalog buku (judul, pengarang, penerbit, tahun, isbn, stok)
2. Data anggota (nama, nis, kelas, alamat, no telp)
3. Peminjaman (siapa pinjam buku apa, kapan, kapan harus kembali)
4. Pengembalian (kapan dikembalikan, denda keterlambatan)
5. User admin (username, password, role)
6. Laporan peminjaman bulanan

Tolong desain database schema dengan:
1. ERD (Entity Relationship Diagram) dalam format text/ASCII
2. Tabel-tabel lengkap dengan kolom dan tipe data
3. Primary key dan foreign key
4. Constraint yang diperlukan (NOT NULL, UNIQUE, dll)
5. Index untuk optimasi query
6. Sample data 3-5 baris per tabel
7. Query SQL untuk membuat semua tabel (CREATE TABLE)

Gunakan MySQL/MariaDB syntax.
```

### Contoh Hasil Schema
```
ERD - Sistem Perpustakaan Sekolah
═══════════════════════════════════

┌──────────────┐     ┌──────────────────┐
│   tb_admin   │     │   tb_anggota     │
├──────────────┤     ├──────────────────┤
│ PK id        │     │ PK id            │
│    username  │     │    nis           │
│    password  │     │    nama          │
│    role      │     │    kelas         │
│    created_at│     │    alamat        │
└──────┬───────┘     │    no_telp       │
       │             │    created_at    │
       │             └────────┬─────────┘
       │                      │
       │             ┌────────┴─────────┐
       │             │ tb_peminjaman     │
       │             ├──────────────────┤
       │             │ PK id            │
       ├──           │ FK id_anggota    │
       │  ┌──────────┤ FK id_buku       │
       │  │          │    tanggal_pinjam│
       │  │          │    deadline      │
       │  │          │    status        │
       │  │          └──────────────────┘
       │  │
┌──────┴──┴───┐     ┌──────────────────┐
│ tb_buku     │     │ tb_pengembalian  │
├─────────────┤     ├──────────────────┤
│ PK id       │     │ PK id            │
│   isbn      │     │ FK id_peminjaman │
│   judul     │     │    tanggalembali │
│   pengarang │     │    denda         │
│   penerbit  │     │    admin_id      │
│   tahun     │     └──────────────────┘
│   stok      │
│   created_at│
└─────────────┘

TABEL: tb_buku
──────────────────────────────────────────
| Kolom      | Tipe         | Constraint  |
|------------|--------------|-------------|
| id         | INT          | PK, AI      |
| isbn       | VARCHAR(13)  | UNIQUE      |
| judul      | VARCHAR(255) | NOT NULL    |
| pengarang  | VARCHAR(100) | NOT NULL    |
| penerbit   | VARCHAR(100) | NOT NULL    |
| tahun      | YEAR         | NOT NULL    |
| stok       | INT          | DEFAULT 1   |
| created_at | TIMESTAMP    | DEFAULT NOW |

SQL:
CREATE TABLE tb_buku (
    id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(13) UNIQUE NOT NULL,
    judul VARCHAR(255) NOT NULL,
    pengarang VARCHAR(100) NOT NULL,
    penerbit VARCHAR(100) NOT NULL,
    tahun YEAR NOT NULL,
    stok INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Latihan Tambahan — Query Lanjutan
```
Berdasukkan schema di atas, buatkan query SQL untuk:

1. Cari semua buku yang sedang dipinjam (status = ''dipinjam'')
2. Hitung jumlah peminjaman per bulan tahun 2025
3. Cari anggota yang terlambat mengembalikan
4. Buat view laporan bulanan otomatis
5. Buat stored procedure untuk proses peminjaman baru
```

### ✅ Cek Paham
- [ ] ERD lengkap dengan minimal 4 tabel
- [ ] Setiap tabel memiliki primary key dan foreign key
- [ ] SQL CREATE TABLE bisa dieksekusi tanpa error
- [ ] Bisa menjelaskan hubungan antar tabel

---

## 🔌 Latihan 2: Build REST API Lengkap (5 Endpoints)
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 25 menit**

### Tujuan
Membangun REST API production-ready dengan authentication, validation, dan error handling.

### Prompt Utama — API dengan Node.js/Express
```
Bangun REST API lengkap dengan Node.js + Express untuk
sistem Todo List dengan user authentication.

FITUR:
1. Register & Login user (JWT authentication)
2. CRUD Todo (hanya bisa akses data sendiri)
3. Filter todo by status (active/completed)
4. Pagination untuk list todo
5. Input validation di setiap endpoint

STRUCTURE:
server.js
├── routes/
│   ├── auth.js        (register, login)
│   └── todos.js       (CRUD todos)
├── middleware/
│   └── auth.js        (JWT verify)
├── models/
│   └── db.js          (in-memory database)
└── utils/
    └── validator.js   (input validation)

ENDPOINTS:
POST   /api/auth/register   — Daftar akun baru
POST   /api/auth/login      — Login, dapat JWT
GET    /api/todos           — List todos (dengan filter & pagination)
POST   /api/todos           — Buat todo baru
PUT    /api/todos/:id       — Update todo
DELETE /api/todos/:id       — Hapus todo

RESPONSE FORMAT:
{
  "status": "success" | "error",
  "message": "...",
  "data": { ... }
}

SECURITY:
- Password di-hash dengan bcrypt
- JWT expiry 24 jam
- Rate limiting (100 request per 15 menit)
- Input sanitization

Tulis KODE LENGKAP semua file. Jangan skip.
Setelah kode, berikan instruksi:
1. Cara setup (npm init, install deps)
2. Cara jalankan
3. Cara test setiap endpoint (dengan curl)
4. Contoh response setiap endpoint
```

### Contoh Response yang Diharapkan
```json
// POST /api/auth/register
{
  "status": "success",
  "message": "Registrasi berhasil",
  "data": {
    "user": { "id": 1, "email": "andi@email.com" },
    "token": "eyJhbGciOiJIUzI1NiIs..."
  }
}

// GET /api/todos?page=1&limit=5&status=active
{
  "status": "success",
  "data": {
    "todos": [
      { "id": 1, "title": "Belajar Express", "status": "active" },
      { "id": 2, "title": "Buat API", "status": "active" }
    ],
    "pagination": {
      "page": 1, "limit": 5,
      "total": 12, "totalPages": 3
    }
  }
}
```

### Prompt Lanjutan — Testing
```
Setelah API selesai, buatkan script testing lengkap dalam
2 format:

1. CURL COMMANDS: Satu per endpoint, termasuk error cases
2. JAVASCRIPT (fetch): Script terpisah yang bisa dijalankan
   dengan node untuk menguji semua endpoint secara otomatis

Pastikan testing mencakup:
- Happy path (semua berhasil)
- Error cases (input invalid, unauthorized, not found)
- Edge cases (empty body, special characters)
```

### ✅ Cek Paham
- [ ] API berjalan di localhost
- [ ] Register & Login berfungsi (dapat JWT)
- [ ] CRUD Todos berfungsi dengan autentikasi
- [ ] Error handling menampilkan pesan yang jelas
- [ ] Semua curl test berhasil

---

## 🔄 Latihan 3: Refactor Kode Besar Jadi Modular
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar mengubah kode monolitik (satu file besar) menjadi arsitektur modular yang mudah di-maintain.

### Kode Monolitik (200+ baris dalam 1 file)
```
Berikut ini adalah kode aplikasi toko online dalam 1 file
server.js yang sudah berantakan (200+ baris). Tolong
refactor menjadi arsitektur modular.

Kode lengkap ada di bawah ini:
[simulasikan paste kode panjang yang mencakup:
- Database connection
- Route handling (todos, users, products)
- Middleware (auth, logging, error handling)
- Helper functions
- Validation logic
- Database queries
Semua dalam 1 file!]

HASIL YANG DIINGINKAN:
1. Pisahkan ke dalam folder structure yang benar:
   src/
   ├── config/
   │   └── database.js
   ├── controllers/
   │   ├── userController.js
   │   ├── productController.js
   │   └── orderController.js
   ├── middleware/
   │   ├── auth.js
   │   ├── logger.js
   │   └── errorHandler.js
   ├── models/
   │   ├── User.js
   │   ├── Product.js
   │   └── Order.js
   ├── routes/
   │   ├── userRoutes.js
   │   ├── productRoutes.js
   │   └── orderRoutes.js
   ├── utils/
   │   └── validator.js
   └── server.js

2. Untuk setiap file baru, berikan:
   - Kode lengkap
   - Penjelasan kenapa dipisahkan ke situ
   - Dependency antar module

3. Jelaskan pattern yang digunakan (MVC, Service Layer, dll)
```

### Checklist Refactoring
- [ ] Tidak ada kode yang hilang (semua fungsionalitas terjaga)
- [ ] Struktur folder sesuai best practice
- [ ] Setiap module hanya punya 1 tanggung jawab (SRP)
- [ ] Dependency antar module sudah clear
- [ ] Server.js tinggal import dan setup

### Prompt Tambahan — Tambah Fitur Modularity
```
Setelah refactor, tambahkan fitur baru dengan pendekatan
modular:

1. Buat middleware rate-limiter terpisah
2. Buat config file untuk environment variables
3. Buat logger service yang bisa ganti output
   (console/file/cloud)
4. Tambahkan Swagger/OpenAPI documentation

Tunjukkan bagaimana fitur baru ini diintegrasikan
tanpa mengubah kode yang sudah ada (Open/Closed Principle).
```

### ✅ Cek Paham
- [ ] Kode terpecah menjadi minimal 10 file
- [ ] Setiap file memiliki tanggung jawab yang jelas
- [ ] Semua fitur asli masih berfungsi
- [ ] Bisa menjelaskan keuntungan modular architecture

---

## 🧪 Latihan 4: Buat Test Cases Otomatis
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar menulis automated testing untuk memastikan kode berfungsi dengan benar.

### Prompt Unit Testing dengan Jest
```
Saya punya function JavaScript berikut yang perlu diuji:

function hitungDiskon(harga, persenDiskon) {
  if (typeof harga !== ''number'' || harga < 0) {
    throw new Error(''Harga harus angka positif'');
  }
  if (persenDiskon < 0 || persenDiskon > 100) {
    throw new Error(''Diskon harus antara 0-100'');
  }
  return harga - (harga * persenDiskon / 100);
}

function formatRupiah(angka) {
  if (typeof angka !== ''number'') throw new Error(''Input harus angka'');
  return ''Rp '' + angka.toLocaleString(''id-ID'');
}

function validasiEmail(email) {
  const regex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  return regex.test(email);
}

Buatkan test suite lengkap menggunakan Jest dengan cover:

1. TEST HITUNG DISKON (minimal 6 test cases):
   - Normal case (diskon 10%, 50%, 100%)
   - Edge case (diskon 0%)
   - Error case (harga negatif, diskon > 100)
   - Type error (input string, null, undefined)

2. TEST FORMAT RUPIAH (minimal 4 test cases):
   - Angka biasa (50000)
   - Angka besar (1000000000)
   - Angka nol
   - Error case (input string)

3. TEST VALIDASI EMAIL (minimal 6 test cases):
   - Email valid
   - Email tanpa @
   - Email tanpa domain
   - Email kosong
   - Email dengan spasi
   - Email dengan special characters

Untuk setiap test case, berikan:
- describe() block yang jelas
- it() dengan deskripsi yang informatif
- expect() assertions yang lengkap

Juga berikan instruksi setup:
1. npm init, install jest
2. Script test di package.json
3. Cara menjalankan
4. Cara melihat code coverage
```

### Contoh Hasil Test
```javascript
// tests/hitungDiskon.test.js
const { hitungDiskon } = require(''../src/utils/kalkulator'');

describe(''hitungDiskon'', () => {
  describe(''Normal Cases'', () => {
    it(''seharusnya mengurangi 10% diskon dengan benar'', () => {
      expect(hitungDiskon(100000, 10)).toBe(90000);
    });

    it(''seharusnya mengurangi 50% diskon dengan benar'', () => {
      expect(hitungDiskon(100000, 50)).toBe(50000);
    });

    it(''seharusnya return 0 jika diskon 100%'', () => {
      expect(hitungDiskon(100000, 100)).toBe(0);
    });
  });

  describe(''Edge Cases'', () => {
    it(''seharusnya return harga asli jika diskon 0%'', () => {
      expect(hitungDiskon(100000, 0)).toBe(100000);
    });

    it(''seharusnya handle harga 0'', () => {
      expect(hitungDiskon(0, 50)).toBe(0);
    });
  });

  describe(''Error Cases'', () => {
    it(''seharusnya throw error jika harga negatif'', () => {
      expect(() => hitungDiskon(-100, 10))
        .toThrow(''Harga harus angka positif'');
    });

    it(''seharusnya throw error jika diskon > 100'', () => {
      expect(() => hitungDiskon(100000, 150))
        .toThrow(''Diskon harus antara 0-100'');
    });

    it(''seharusnya throw error jika input bukan angka'', () => {
      expect(() => hitungDiskon(''abc'', 10))
        .toThrow(''Harga harus angka positif'');
    });
  });
});
```

### Prompt — Integration Testing
```
Setelah unit test selesai, buatkan integration test
untuk API Express yang sudah dibuat:

1. Test register + login flow (end-to-end)
2. Test CRUD todos (create → read → update → delete)
3. Test error cases (unauthorized, not found)
4. Gunakan supertest untuk HTTP testing
5. Setup dan teardown test data

Pastikan setiap test berjalan secara independent
(test isolation).
```

### ✅ Cek Paham
- [ ] Semua test cases berjalan (pass) di Jest
- [ ] Code coverage minimal 80%
- [ ] Bisa menjelaskan perbedaan unit, integration, dan E2E test
- [ ] Bisa menulis test case sendiri untuk kode baru

---

## 🏗️ Latihan 5: System Design — Desain Chat App
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar mendesain arsitektur sistem dari perspektif high-level sebelum mulai coding.

### Prompt System Design
```
Saya diminta mendesain sistem chat application sederhana
(mirip WhatsApp versi mini) untuk tugas kuliah.

Fitur yang harus didukung:
1. User registration & login
2. 1-to-1 chat (dua orang)
3. Group chat (max 10 orang)
4. Online/offline status
5. Typing indicator
6. Read receipts (centang biru)
7. Image/file sharing
8. Message history

Desain harus mencakup:

1. HIGH-LEVEL ARCHITECTURE (ASCII diagram)
   - Client (mobile/web)
   - API Gateway
   - Chat Service
   - User Service
   - Notification Service
   - Database

2. DATABASE DESIGN
   - Schema untuk users, conversations, messages
   - Relationships antar tabel
   - Indexing strategy

3. API ENDPOINTS
   - REST API untuk non-realtime
   - WebSocket events untuk realtime

4. TECH STACK RECOMMENDATION
   - Frontend, Backend, Database, Realtime, Storage
   - Dengan alasan pemilihan

5. SCALABILITY CONSIDERATIONS
   - Bagaimana jika user naik dari 100 ke 100.000?
   - Database sharding strategy
   - Caching strategy

6. SECURITY
   - Encryption end-to-end
   - Authentication flow
   - Rate limiting

Buat dalam format yang presentable untuk presentasi.
```

### Contoh Hasil — High-Level Architecture
```
HIGH-LEVEL ARCHITECTURE — ChatApp
══════════════════════════════════

┌────────────┐     ┌────────────┐
│ Mobile App │     │  Web App   │
│ (Flutter)  │     │ (React)    │
└─────┬──────┘     └─────┬──────┘
      │                   │
      └────────┬──────────┘
               │
         ┌─────┴──────┐
         │ API Gateway │ (Nginx)
         │  + Rate     │
         │  Limiter    │
         └─────┬──────┘
               │
    ┌──────────┼──────────┐
    │          │          │
┌───┴───┐ ┌───┴───┐ ┌───┴────┐
│ User  │ │ Chat  │ │Notif   │
│Service│ │Service│ │Service │
└───┬───┘ └───┬───┘ └───┬────┘
    │         │         │
    │    ┌────┴────┐    │
    │    │WebSocket│    │
    │    │ Server  │    │
    │    └────┬────┘    │
    │         │         │
┌───┴─────────┴─────────┴───┐
│        Database Layer     │
│ ┌──────┐ ┌─────┐ ┌─────┐ │
│ │Postgr│ │Redis│ │ S3  │ │
│ │SQL   │ │Cache│ │Files│ │
│ └──────┘ └─────┘ └─────┘ │
└───────────────────────────┘
```

### ✅ Cek Paham
- [ ] Arsitektur mencakup semua komponen utama
- [ ] Database design memiliki minimal 4 tabel
- [ ] Bisa menjelaskan data flow dari user A chat ke user B
- [ ] Memahami perbedaan REST API vs WebSocket

---

## 🚀 Latihan 6: Full-Stack Mini Project — TodoList + Auth + Database
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 25 menit (setup & execution)**

### Tujuan
Menggabungkan semua skill yang sudah dipelajari menjadi satu project lengkap.

### Prompt Full-Stack Project
```
Bangun full-stack TodoList application dengan:

BACKEND (Node.js + Express):
- User authentication (register/login dengan JWT)
- CRUD Todo (hanya lihat milik sendiri)
- Database: SQLite (via better-sqlite3)
- Input validation
- Error handling

FRONTEND (HTML + CSS + JavaScript):
- Halaman Login
- Halaman Register
- Dashboard (lihat, tambah, edit, hapus todo)
- Toggle status (active/completed)
- Filter (all/active/completed)
- Logout button
- Responsive design

DATABASE (SQLite):
- Table users (id, email, password_hash, created_at)
- Table todos (id, user_id, title, status, created_at)

FILE STRUCTURE:
todo-app/
├── package.json
├── server.js
├── database/
│   └── schema.sql
├── routes/
│   ├── auth.js
│   └── todos.js
├── middleware/
│   └── auth.js
├── public/
│   ├── index.html      (login/register page)
│   ├── dashboard.html   (todo list page)
│   ├── css/
│   │   └── style.css
│   └── js/
│       ├── auth.js
│       └── app.js
└── README.md

Tulis KODE LENGKAP semua file. Sertakan:
1. Instruksi setup lengkap
2. SQL schema
3. Semua file backend
4. Semua file frontend
5. Cara menjalankan
6. Fitur apa saja yang sudah bekerja
```

### Checklist Full-Stack
- [ ] `package.json` dengan dependencies lengkap
- [ ] Database schema bisa dieksekusi
- [ ] Backend berjalan tanpa error
- [ ] Frontend terhubung ke backend
- [ ] Register → Login → Dashboard flow berfungsi
- [ ] CRUD Todo berfungsi dengan benar
- [ ] Data tersimpan di SQLite
- [ ] Responsive di mobile
- [ ] Ada README.md dengan instruksi

### Prompt Bonus — Deployment
```
Setelah project selesai, buatkan panduan deployment ke:
1. Railway.app (gratis untuk full-stack)
2. Vercel (untuk frontend) + Railway (untuk backend)

Sertakan:
- Konfigurasi environment variables
- Perubahan kode yang diperlukan
- Step-by-step deployment
- URL testing setelah deploy
```

### ✅ Cek Paham
- [ ] Project berjalan lengkap di localhost
- [ ] Bisa register akun baru
- [ ] Bisa login dan melihat dashboard
- [ ] Bisa CRUD todo
- [ ] Bisa logout dan login kembali (data tetap ada)
- [ ] Bisa menjelaskan arsitektur project kepada orang lain

---

## 💡 Tips Sukses Latihan Coding Lanjutan

### Principle yang Harus Diingat
1. **KISS** — Keep It Simple, Stupid (jangan over-engineer)
2. **DRY** — Don''t Repeat Yourself
3. **Single Responsibility** — Satu fungsi = satu tugas
4. **Fail Fast** — Error handling di awal, jangan diakhiri
5. **YAGNI** — You Aren''t Gonna Need It (jangan bikin fitur yang belum diminta)

### Cara Belajar Coding Lanjutan dengan AI
- **Bangun dulu** versi sederhana, minta AI bantu enhance
- **Pahami arsitektur** sebelum mulai coding
- **Test dulu** (TDD) — tulis test sebelum kode
- **Code review** setiap selesai fitur
- **Refactor** setelah kode berjalan, jangan sebelumnya

### Career Path untuk Developer
```
Pemula → Junior → Mid → Senior → Lead → Architect
 │         │       │       │        │       │
HTML/     CRUD   API     System   Lead    Tech
CSS/JS    Apps   Design  Design   Team    Strategy
```

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Waktu (menit) |
|---------|----------|-----------------|---------------|
| 1. Database Schema | ☐ | ___ | ___ |
| 2. REST API Lengkap | ☐ | ___ | ___ |
| 3. Refactor Modular | ☐ | ___ | ___ |
| 4. Test Cases | ☐ | ___ | ___ |
| 5. System Design | ☐ | ___ | ___ |
| 6. Full-Stack Project | ☐ | ___ | ___ |

**Refleksi:**
1. Arsitektur mana yang paling menantang untuk dipahami?
2. Pekerjaan developer mana yang paling kamu minati (frontend/backend/full-stack)?
3. Apa skill coding yang ingin kamu dalami lebih lanjut?

---

> **⬅️ Kembali ke Materi Modul 12** | **Selanjutnya: Modul 13 ➡️**',
  NULL,
  '{"slug":"12-latihan-coding-lanjutan","type":"exercise"}',
  135,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '12-latihan-coding-lanjutan',
  NULL,
  60,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-12-latihan-coding-lanjutan',
  'offering-ai-complete',
  'cb-ai-12-latihan-coding-lanjutan',
  'Latihan Modul 12: Prompt Challenge Coding Lanjutan',
  '12-latihan-coding-lanjutan',
  135,
  60,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-13-ai-untuk-presentasi',
  'text',
  'Module 13: AI untuk Presentasi',
  '# Module 13: AI untuk Presentasi

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan bisa membuat presentasi profesional menggunakan AI — dari outline, konten, speaker notes, hingga desain visual dan template yang menarik.

---

## 1. Tools AI untuk Presentasi

### Tools Terbaik untuk Membuat Presentasi

| Tool | Fitur Utama | Harga | Cocok Untuk |
|------|-------------|-------|-------------|
| **Gamma AI** | Generate slide dari text | Gratis / Pro $10/bulan | Semua jenis presentasi |
| **Beautiful.ai** | Smart template & layout | Gratis / Pro $12/bulan | Presentasi bisnis |
| **Canva AI** | Desain + template lengkap | Gratis / Pro $12/bulan | Visual & kreatif |
| **Tome** | AI storytelling | Gratis / Pro $16/bulan | Narrative & pitch |
| **SlidesGo** | Template Google Slides | Gratis | Quick template |
| **ChatGPT** | Generate konten & outline | Gratis / $20/bulan | Riset & konten |

---

## 2. Outline & Struktur Presentasi

### 🎯 Presentation Structure: Hook → Content → CTA

```
┌─────────────────────────────────────────────────────────────────────┐
│              PRESENTATION STRUCTURE — 3 PART FORMULA               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  🎣 HOOK               📋 CONTENT             📢 CTA              │
│  (Slide 1-2)           (Slide 3-8)            (Slide 9-10)        │
│  ══════════            ═══════════            ═══════════         │
│                                                                     │
│  ┌──────────┐         ┌──────────┐          ┌──────────┐          │
│  │ CERITA   │────────▶│ DATA &   │─────────▶│ CALL TO  │          │
│  │ MENARIK  │         │ SOLUSI   │          │ ACTION   │          │
│  └──────────┘         └──────────┘          └──────────┘          │
│       │                    │                     │                  │
│       ▼                    ▼                     ▼                  │
│  • Pertanyaan         • Problem              • Summary             │
│    retoris              statement          • Next steps           │
│  • Fakta yang         • Solusi/ide          • Contact info        │
│    mengejutkan        • Data pendukung      • Thank you           │
│  • Quote/meme         • Studi kasus         • Q&A                 │
│  • Analogi            • Visual/charts                             │
│                                                                     │
│  ⏱️ Durasi Ideal per Bagian:                                       │
│  Hook: 10-15% waktu │ Content: 70-75% │ CTA: 10-15%              │
│                                                                     │
│  💡 "You never get a second chance to make a first impression"    │
└─────────────────────────────────────────────────────────────────────┘
```

### 📐 Slide Layout Templates

```
┌─────────────────────────────────────────────────────────────────────┐
│              TEMPLATE LAYOUT YANG SERING DIGUNAKAN                │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1️⃣ TITLE SLIDE          2️⃣ TWO COLUMN          3️⃣ IMAGE + TEXT │
│  ┌──────────────────┐   ┌────────┬────────┐    ┌──────┬─────────┐│
│  │                  │   │        │        │    │      │         ││
│  │    JUDUL         │   │ TEXT   │ IMAGE  │    │IMAGE │  TEXT   ││
│  │    BESAR         │   │  or   │  or    │    │      │  or     ││
│  │                  │   │ LIST   │ CHART  │    │      │  LIST   ││
│  │  Subtitle        │   │        │        │    │      │         ││
│  │                  │   │        │        │    │      │         ││
│  └──────────────────┘   └────────┴────────┘    └──────┴─────────┘│
│                                                                     │
│  4️⃣ QUOTE SLIDE          5️⃣ ICON GRID           6️⃣ TIMELINE    │
│  ┌──────────────────┐   ┌────┬────┬────┐    ┌──▼──┬──▼──┬──▼──┐│
│  │                  │   │ 📌 │ 📌 │ 📌 │    │ ●───│─●───│─●   ││
│  │   "Quote here"   │   ├────┼────┼────┤    │     │     │     ││
│  │                  │   │ 📌 │ 📌 │ 📌 │    └──▲──┴──▲──┴──▲──┘│
│  │   — Author       │   ├────┼────┼────┤    │     │     │     ││
│  │                  │   │ 📌 │ 📌 │ 📌 │    Langkah  Langkah ││
│  └──────────────────┘   └────┴────┴────┘      1      2      3 │
│                                                                     │
│  💡 Pilih layout yang sesuai dengan jenis konten!                 │
│     • Data → Chart / Table                                        │
│     • Cerita → Image + Text                                       │
│     • Key points → Icon Grid                                      │
└─────────────────────────────────────────────────────────────────────┘
```

### Membuat Outline dengan AI

**Prompt 1 — Outline Presentasi Umum:**
```
Buatkan outline presentasi 15 menit tentang "Manfaat AI
untuk UMKM Indonesia".

Target audiens: pemilik UMKM (non-teknis)
Tujuan: meyakinkan mereka untuk mulai menggunakan AI
Gaya: storytelling + data

Struktur:
1. Opening hook (1 slide)
2. Problem statement (2 slide)
3. Solusi dengan AI (3 slide)
4. Studi kasus nyata (2 slide)
5. Cara memulai (2 slide)
6. Closing & CTA (1 slide)

Untuk setiap slide, berikan:
- Judul slide
- 3-5 bullet points
- Visual yang disarankan
- Catatan presenter
```

**Prompt 2 — Outline Pitch Deck:**
```
Buatkan outline pitch deck untuk startup:
- Nama: EduBot (chatbot AI untuk bimbingan belajar)
- Stage: Seed
- Target investor: angel investor
- Durasi presentasi: 10 menit

Gunakan format:
1. Problem
2. Solution
3. Market size
4. Product
5. Traction
6. Business model
7. Team
8. Ask (funding)
9. Vision
```

### Framework Presentasi

| Framework | Struktur | Cocok Untuk |
|-----------|----------|-------------|
| **PAS** | Problem → Agitation → Solution | Persuasi |
| **STAR** | Situation → Task → Action → Result | Studi Kasus |
| **AIDA** | Attention → Interest → Desire → Action | Marketing |
| **What? So What? Now What?** | Data → Implikasi → Tindakan | Bisnis |
| **3-Act** | Setup → Confrontation → Resolution | Storytelling |

---

## 3. Content Generation

### Membuat Konten Setiap Slide

**Prompt 3 — Konten dengan Data:**
```
Buatkan konten presentasi untuk slide berikut:
Judul: "Pertumbuhan E-Commerce Indonesia 2020-2025"

Isi yang diharapkan:
1. Data statistik dengan sumber (BPS, eMarketer)
2. Insight dari data
3. Implikasi untuk bisnis
4. Rekomendasi

Gaya bahasa: profesional, data-driven
Format: untuk diubah ke bullet point di slide
```

**Prompt 4 — Storytelling Opening:**
```
Buatkan opening presentasi yang menarik (slide 1-3) untuk
topik "Masa Depan Kerja: AI vs Manusia".

Inginkan:
- Hook cerita yang menarik perhatian
- Data yang mengejutkan
- Pertanyaan retoris
- Transisi ke topik utama

Gaya: Storytelling, bukan ceramah
```

**Prompt 5 — Q&A Preparation:**
```
Saya akan presentasi tentang "Transformasi Digital di
Sektor Pendidikan". Siapkan:
1. 10 pertanyaan yang kemungkinan ditanyakan audiens
2. Jawaban ringkas untuk masing-masing
3. Backup data/fakta untuk mendukung jawaban
4. Cara menangani pertanyaan yang sulit/di luar topik
```

---

## 4. Speaker Notes

**Prompt 6 — Speaker Notes Lengkap:**
```
Buatkan speaker notes untuk setiap slide presentasi berikut:

Slide 1: "5 Cara AI Meningkatkan Produktivitas Kerja"
Bullet: Email otomatis, Meeting summary, Data analysis,
        Code assistance, Content creation

Slide 2: "Problem: Waktu Terbuang di Aktivitas repetitive"
Bullet: 60% waktu kerja = aktivitas repetitive
        Rata-rata 3 jam/hari untuk email & dokumen

Slide 3: "Solusi: AI-Powered Productivity"
Bullet: Contoh tools, ROI, case study

Untuk masing-masing slide, berikan:
- Kalimat pembuka untuk slide ini
- Penjelasan detail setiap bullet point
- Transisi ke slide berikut
- Tips delivery (jeda, intonasi, gestur)
- Durasi yang disarankan per slide
```

**Prompt 7 — Narasi Storytelling:**
```
Buatkan narasi storytelling untuk presentasi:
"Bagaimana UMKM di Bandung Naik Omzet 300% dengan AI"

Slide flow:
1. Buka dengan cerita Pak Budi (tukang batik)
2. Tantangan yang dihadapi
3. Titik balik: mulai pakai AI
4. Transformasi bisnis
5. Hasil yang dicapai
6. Pelajaran untuk audiens

Tone: Inspirasional, realistis, tidak berlebihan
```

---

## 5. Desain & Template

### 🎨 Design Principles: CRAP (Contrast, Repetition, Alignment, Proximity)

```
┌─────────────────────────────────────────────────────────────────────┐
│              DESIGN PRINCIPLES — CRAP FRAMEWORK                    │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  🎨 CONTRAST            🔄 REPETITION          ⚖️ ALIGNMENT       │
│  ════════════           ═════════════          ═══════════        │
│  ┌──────────────┐      ┌──────────────┐      ┌──────────────┐    │
│  │ Title: BOLD  │      │ ■ Same font  │      │ │ Left  │     │    │
│  │ subtitle:    │      │   everywhere │      │ │ align │     │    │
│  │  regular     │      │ ■ Same color │      │ │ text  │     │    │
│  │ **KEY: bold**│      │   palette    │      │ │ here  │     │    │
│  └──────────────┘      │ ■ Same style │      └──────────────┘    │
│                         │   icons      │                          │
│  ✅ Buat HIERARKI       │ ■ Bullet     │  ✅ Buat jalur MATA      │
│     dengan ukuran,      │   points     │     yang JELAS           │
│     warna, tebal        │   konsisten  │     mengalir dari        │
│                         └──────────────┘     satu ke lainnya      │
│                                                                     │
│  🎯 PROXIMITY                                                       │
│  ════════════                                                       │
│  ┌──────────────────────────────────────────┐                     │
│  │ Judul Grup                                │                     │
│  │ ┌─────┐ ┌─────┐ ┌─────┐                 │                     │
│  │ │Item1│ │Item2│ │Item3│  ← Dekat        │                     │
│  │ └─────┘ └─────┘ └─────┘    = Related!   │                     │
│  │                                           │                     │
│  │                                            │                     │
│  │ ┌─────┐ ┌─────┐ ┌─────┐                 │                     │
│  │ │Item4│ │Item5│ │Item6│  ← Dekat        │                     │
│  │ └─────┘ └─────┘ └─────┘    = Related!   │                     │
│  └──────────────────────────────────────────┘                     │
│                                                                     │
│  ✅ Kelompokkan elemen yang related!                               │
│     Jarak = informasi tentang relationship                        │
│                                                                     │
│  💡 Terapkan 4 prinsip ini = desain presentasi yang profesional!  │
└─────────────────────────────────────────────────────────────────────┘
```

### Menggunakan Canva AI

**Langkah-langkah Canva AI untuk Presentasi:**

```
1. Buka canva.com → klik "Presentasi"
2. Pilih ukuran: 16:9 (widescreen)
3. Gunakan "Magic Design":
   - Ketik topik presentasi
   - Pilih style yang diinginkan
   - AI akan generate layout & desain
4. Customize:
   - Ganti warna sesuai brand
   - Upload gambar sendiri
   - Edit teks & font
5. Export sebagai PDF atau PowerPoint
```

**Prompt 8 — Color Palette & Branding:**
```
Saya mau presentasi untuk pitching produk fintech.
Buatkan rekomendasi:
1. Color palette (5 warna dengan hex codes)
2. Font combination (heading + body)
3. Style tone (modern, trustworthy, professional)
4. Visual elements (icons, shapes, patterns)
5. Do''s and Don''ts desain
```

---

## 6. Data Visualization

**Prompt 9 — Chart Selection:**
```
Saya punya data untuk presentasi:
1. Revenue 5 tahun terakhir → chart apa?
2. Market share 4 kompetitor → chart apa?
3. Customer satisfaction per bulan → chart apa?
4. Budget allocation departemen → chart apa?
5. Growth comparison Indonesia vs ASEAN → chart apa?

Untuk masing-masing, berikan:
- Rekomendasi chart type
- Alasan pemilihan
- Tools untuk membuat (Canva, Excel, Google Slides)
- Contoh desain deskriptif
```

**Prompt 10 — Infographic Slide:**
```
Buatkan konsep infographic slide untuk data:
- Pengguna internet Indonesia: 212 juta (77.5%)
- Pengguna smartphone: 191 juta
- Transaksi e-commerce: Rp 533 triliun
- Pertumbuhan YoY: 20%

Gaya: clean, modern, mudah dipahami dalam 10 detik
```

---

## 7. Pitch Deck

### 🚀 Pitch Deck Flow: 10 Slides

```
┌─────────────────────────────────────────────────────────────────────┐
│              PITCH DECK FLOW — 10 SLIDES                           │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  1️⃣         2️⃣         3️⃣         4️⃣         5️⃣               │
│  ┌────┐    ┌────┐     ┌────┐     ┌────┐     ┌────┐              │
│  │Cover│───▶│Pro-│────▶│Sol-│────▶│Mar-│────▶│Pro-│              │
│  │ 🔥 │    │blem│     │usi │     │ket │     │duk │              │
│  └────┘    └────┘     └────┘     └────┘     └────┘              │
│    │         │          │          │          │                    │
│    ▼         ▼          ▼          ▼          ▼                    │
│  15 detik  1 menit    1 menit    1 menit    2 menit              │
│                                                                     │
│  6️⃣         7️⃣         8️⃣         9️⃣         🔟               │
│  ┌────┐    ┌────┐     ┌────┐     ┌────┐     ┌────┐              │
│  │Bus-│───▶│Trac-│────▶│Com-│────▶│Team│────▶│ Ask │              │
│  │iness│   │tion │     │pete│     │ 👥│     │ 💰 │              │
│  └────┘    └────┘     └────┘     └────┘     └────┘              │
│    │         │          │          │          │                    │
│    ▼         ▼          ▼          ▼          ▼                    │
│  1 menit   1 menit    1 menit   30 detik   30 detik              │
│                                                                     │
│  ═══════════════════════════════════════════════════════════════   │
│  ⏱️ Total Durasi: 10 menit                                        │
│  🎯 Goal: Buat investor TERSEDIH untuk berikan uang!              │
│  💡 Practice: Latihan minimal 5 kali sebelum presentasi!          │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### Struktur Pitch Deck yang Efektif

**Prompt 11 — Lengkap Pitch Deck:**
```
Buatkan konten pitch deck 12 slide untuk:

Startup: GreenTech Solutions
Solusi: Platform pengelolaan sampah berbasis aplikasi
Target: Investor seed round Rp 2M
Tim: 4 orang, background CS, desain, bisnis, lingkungan

Untuk setiap slide:
1. Headline yang compelling
2. 3-5 konten utama
3. Visual suggestion
4. Speaker notes (2-3 kalimat)
5. Data/supporting facts yang perlu disertakan
```

### Template Pitch Deck

| Slide | Judul | Durasi |
|-------|-------|--------|
| 1 | Cover (Nama + Tagline) | 15 detik |
| 2 | Problem | 1 menit |
| 3 | Solution | 1 menit |
| 4 | Market Size | 1 menit |
| 5 | Product | 2 menit |
| 6 | Business Model | 1 menit |
| 7 | Traction | 1 menit |
| 8 | Competition | 1 menit |
| 9 | Team | 30 detik |
| 10 | Financials | 1 menit |
| 11 | Ask | 30 detik |
| 12 | Vision/CTA | 30 detik |

---

## 8. Presentasi Akademik

**Prompt 12 — Presentasi Tugas Akhir:**
```
Buatkan outline presentasi sidang skripsi (20 menit):
Judul: "Sistem Prediksi Dropout Mahasiswa dengan Machine Learning"

Konten:
1. Latar belakang & masalah (3 slide)
2. Tinjauan pustaka (2 slide)
3. Metodologi (3 slide)
4. Implementasi & hasil (4 slide)
5. Evaluasi model (2 slide)
6. Kesimpulan & rekomendasi (1 slide)
7. Daftar pustaka (1 slide)

Untuk setiap slide: konten + speaker notes + tips delivery
```

**Prompt 13 — Presentasi Kelas:**
```
Buatkan presentasi 10 menit untuk tugas kuliah:
Topik: "Pengenalan Web3 dan Blockchain"
Untuk: kelassemester 4, jurusan Informatika

Gaya: edukatif tapi engaging
Tidak terlalu teknis, tapi tetap akademik
Sertakan analogi untuk konsep kompleks
```

---

## Workflow Presentasi dengan AI

```
┌─────────────────────────────────────────────────┐
│  TAHAP 1: PLANNING (10 menit)                   │
│  • ChatGPT: Buat outline & struktur              │
│  • ChatGPT: Identifikasi audiens & tujuan        │
├─────────────────────────────────────────────────┤
│  TAHAP 2: CONTENT (20 menit)                     │
│  • ChatGPT: Generate konten setiap slide          │
│  • ChatGPT: Buat speaker notes                   │
│  • ChatGPT: Siapkan data & statistik             │
├─────────────────────────────────────────────────┤
│  TAHAP 3: DESIGN (15 menit)                      │
│  • Gamma AI: Generate slide dari outline          │
│  • Canva AI: Customize desain & warna            │
│  • Canva AI: Tambah grafik & visual              │
├─────────────────────────────────────────────────┤
│  TAHAP 4: REFINEMENT (15 menit)                  │
│  • Review semua slide                            │
│  • Cek konsistensi desain                        │
│  • Rehearse dengan speaker notes                 │
├─────────────────────────────────────────────────┤
│  TAHAP 5: PRACTICE (10 menit)                    │
│  • ChatGPT: Simulasi Q&A                         │
│  • Rehearse dengan timer                         │
│  • Siapkan backup (PDF export)                   │
└─────────────────────────────────────────────────┘
Total: ~70 menit untuk presentasi profesional
```

---

## Tips Presentasi Efektif

| Tips | Penjelasan |
|------|-----------|
| **10-20-30 Rule** | 10 slide, 20 menit, 30pt font minimum |
| **Satu Ide per Slide** | Jangan serakah, fokus pada satu pesan |
| **Gunakan Gambar** | Gambar > teks untuk daya ingat |
| **Storytelling** | Cerita lebih diingat dari fakta |
| **Rehearse** | Latihan minimal 3 kali sebelum presentasi |
| **Backup** | Selalu punya PDF backup jika teknis error |

---

## Key Takeaways

1. **AI mempercepat proses presentasi** — dari outline hingga desain
2. **Gamma AI & Canva AI** — tool terbaik untuk generate presentasi cepat
3. **Speaker notes sama pentingnya dengan slide** — buat dengan AI
4. **Data visualization memperkuat pesan** — pilih chart yang tepat
5. **Rehearsal tetap diperlukan** — AI buat konten, kamu yang presentasi
6. **Pitch deck butuh practice** — gunakan AI untuk simulasi Q&A

---

## Practice Exercises

1. **Mini Presentation:** Buat presentasi 5 slide tentang "Hobi kamu" menggunakan Gamma AI. Practice presentasi di depan cermin.

2. **Pitch Deck Challenge:** Buat pitch deck untuk bisnis ide kamu. Gunakan AI untuk konten dan Canva untuk desain.

3. **Speaker Notes:** Ambil presentasi lama yang sudah dibuat. Gunakan AI untuk membuat speaker notes lengkap.

4. **Data Visualization:** Kumpulkan data nyata (misal: data penjualan, hasil survey). Gunakan AI untuk menentukan chart terbaik dan buat visualisasinya.

5. **Simulasi Q&A:** Presentasi menggunakan slide yang sudah dibuat. Gunakan ChatGPT untuk simulasi tanya jawab selama 10 menit.

---

## Next Module

👉 **Module 14: AI untuk Desain Grafis** — Membahas cara membuat desain profesional menggunakan AI: Canva AI, Midjourney/DALL-E, Figma AI, dan prompt engineering untuk image generation.',
  NULL,
  '{"slug":"13-ai-untuk-presentasi","type":"theory"}',
  140,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '13-ai-untuk-presentasi',
  NULL,
  25,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-13-ai-untuk-presentasi',
  'offering-ai-complete',
  'cb-ai-13-ai-untuk-presentasi',
  'Module 13: AI untuk Presentasi',
  '13-ai-untuk-presentasi',
  140,
  25,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-13-latihan-presentasi',
  'text',
  'Latihan Modul 13: Prompt Challenge Presentasi',
  '# 🎯 Latihan Modul 13: Prompt Challenge Presentasi

Latihan untuk membuat presentasi profesional dengan bantuan AI. Dari outline hingga pitch deck startup!

> **Waktu total: ±100 menit** | **Total latihan: 5 aktivitas**
> **Catatan:** Siapkan Google Slides / PowerPoint / Canva untuk membuat slide. AI akan membantu konten, kamu yang desain.

---

## 📋 Latihan 1: Buat Outline Presentasi 10 Menit dari Topik Acak
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat outline presentasi yang terstruktur dan efektif dalam waktu terbatas.

### Prompt Outline
```
Saya harus presentasi 10 menit di depan kelas. Topik:
"Dampak AI terhadap Dunia Kerja di Indonesia"

Buatkan outline presentasi dengan format:
1. Total slide: maksimal 10 slide
2. Waktu per slide (detik)
3. Judul slide yang catchy
4. Poin-poin utama per slide (maksimal 3 poin)
5. Visual suggestion (grafik/icon/foto) per slide
6. Opening hook (cara mulai presentasi yang menarik)
7. Closing statement (cara tutup yang memorable)
8. Tanya jawab: 3 pertanyaan yang mungkin ditanyakan audience

Pastikan:
- Slide pertama = judul + nama
- Slide terakhir = kesimpulan + Q&A
- Ada flow yang logis dari awal ke akhir
- Tidak ada slide yang terlalu padat teks
```

### Prompt — 10 Topik Acak
```
Berikut 10 topik presentasi acak. Untuk masing-masing,
buatkan satu kalimat "opening hook" yang menarik perhatian:

1. Mengapa kita harus belajar coding sejak SMA
2. Masa depan transportasi di kota-kota besar
3. Dampak media sosial terhadap kesehatan mental
4. Pentingnya literasi digital di era modern
5. Bisnis sampingan untuk mahasiswa
6. Perubahan iklim dan solusi lokal
7. Kenapa banyak startup gagal?
8. Makanan Indonesia vs makanan internasional
9. Tips produktivitas untuk anak kos
10. Pentingnya public speaking untuk karir
```

### Contoh Hasil Outline
```
OUTLINE PRESENTASI: "Dampak AI terhadap Dunia Kerja"
Durasi: 10 menit (600 detik) | Total: 8 slide
═══════════════════════════════════════════════════

SLIDE 1 — TITLE (30 detik)
"Dampak AI terhadap Dunia Kerja di Indonesia"
[Ada foto AI robot + peta Indonesia]
Presentasi oleh: [nama]

🎬 Opening Hook:
"Pertanyaan sederhana: Berapa dari kalian yang sudah
menggunakan AI hari ini? (ChatGPT? Canva? Google?)
Kalau iya, kalian sudah menjadi bagian dari revolusi ini."

───────────────────────────────────────

SLIDE 2 — THE PROBLEM (60 detik)
"65% pekerjaan yang ada saat ini belum ada 10 tahun lalu"
- World Economic Forum 2025
- Contoh pekerjaan baru: AI Trainer, Prompt Engineer
- Pekerjaan yang terancam: data entry, admin, kasir

───────────────────────────────────────

SLIDE 3 — AI DI INDONESIA (90 detik)
- Adopsi AI di perusahaan Indonesia: 23% (2024)
- Startup AI Indonesia: GoTo, Traveloka, Bank Jago
- Skill yang paling dicari: Python, Machine Learning

───────────────────────────────────────

SLIDE 4 — PELUANG (90 detik)
- AI membutuhkan manusia untuk: training, ethics, creative
- Pekerjaan baru: AI Ethics Officer, Data Annotator
- Skill masa depan: kritis berpikir + AI collaboration

───────────────────────────────────────

SLIDE 5 — TANTANGAN (60 detik)
- Kesenjangan skill (skill gap)
- Masalah etika AI
- Regulasi yang belum matang

───────────────────────────────────────

SLIDE 6 — SOLUSI (90 detik)
- Upskilling dan reskilling
- Kurikulum pendidikan harus adaptif
- Peran pemerintah dan industri

───────────────────────────────────────

SLIDE 7 — KESIMPULAN (60 detik)
"AI bukan menggantikan manusia, tapi manusia yang pakai AI
akan menggantikan manusia yang tidak pakai AI."

───────────────────────────────────────

SLIDE 8 — Q&A (60 detik)
"Ada pertanyaan?"
[Slide sederhana dengan kontak + social media]
```

### ✅ Cek Paham
- [ ] Outline memiliki 8-10 slide
- [ ] Setiap slide punya waktu yang dianggarkan
- [ ] Ada opening hook yang menarik
- [ ] Flow presentasi logis dari awal ke akhir

---

## 🖼️ Latihan 2: Generate Slide Content untuk 5 Topik
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar membuat konten slide yang efektif — tidak terlalu banyak teks, visual yang menarik.

### Prompt Generate Slide Content
```
Buatkan konten presentasi lengkap untuk topik:
"[pilih salah satu dari daftar di bawah]"

Format per slide:
- Judul slide (maksimal 8 kata)
- Body: 3-5 bullet points (maksimal 10 kata per bullet)
- Speaker notes: 2-3 kalimat penjelasan
- Visual suggestion: tipo grafik/icon yang cocok
- Transition: bagaimana pindah ke slide berikutnya

Topik untuk dipilih:
A. "5 Strategi Digital Marketing untuk UMKM"
B. "Mengenal Blockchain dalam 10 Menit"
C. "Work-Life Balance: Mitos vs Fakta"
D. "Cara Membangun Personal Branding di LinkedIn"
E. "Pengenalan Cybersecurity untuk Pemula"

Untuk setiap topik, buat 8-10 slide.

ATURAN KONTEN:
- Tidak ada slide dengan >50 kata di body
- Setiap slide harus bisa dipahami dalam 10 detik
- Gunakan angka dan data untuk kredibilitas
- Sertakan minimal 1 contoh/story per 3 slide
```

### Contoh Hasil — 5 Slide dari Topik A
```
TOPIK: 5 Strategi Digital Marketing untuk UMKM
══════════════════════════════════════════════

SLIDE 1 — TITLE
"5 Strategi Digital Marketing untuk UMKM"
Sub: "Mulai dari Rp 0 sampai Rp 500rb"
🎵 Visual: Ikon megaphone + hp
📝 Speaker Notes: "Halo! Hari ini kita akan bahas
5 strategi digital marketing yang bisa langsung
diterapkan UMKM, bahkan dengan budget nol rupiah."

───────────────────────────────

SLIDE 2 — MASALAH
"Kenapa UMKM Perlu Digital Marketing?"
• 73% konsumen belanja online (2024)
• UMKM yang go digital naik 40% revenue
• Kompetitor sudah mulai online

🎵 Visual: Grafik pie chart konsumen online/offline
📝 Notes: "Bayangkan, dari 10 pelanggan potensial,
7 di antaranya mencari produk di internet dulu."

───────────────────────────────

SLIDE 3 — STRATEGI 1
"Strategi #1: Social Media (Gratis!)"
• Pilih platform: IG (visual) / TikTok (video)
• Posting konsisten: 3-5x per minggu
• Gunakan hashtag lokal
• Interaksi dengan komentar

🎵 Visual: Screenshot contoh posting UMKM
📝 Notes: "Contoh: Warung Bu Sari di Jogja naik
omset 60% hanya dari Instagram Reels."

───────────────────────────────

SLIDE 4 — STRATEGI 2
"Strategi #2: Google My Business"
• Daftar di Google Maps (gratis)
• Foto toko jelas + menu/produk
• Kumpulkan review dari pelanggan
• Update jam operasional

🎵 Visual: Screenshot Google Maps listing
📝 Notes: "97% pelanggan mencari bisnis lokal
di Google sebelum datang ke toko."
```

### ✅ Cek Paham
- [ ] Setiap slide memiliki max 5 bullet points
- [ ] Speaker notes menjelaskan apa yang harus dikatakan
- [ ] Visual suggestion ada di setiap slide
- [ ] Tidak ada slide yang "text wall" (tembok teks)

---

## 🎙️ Latihan 3: Buat Speaker Notes untuk Setiap Slide
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar menulis speaker notes yang membantu presenter berbicara natural.

### Prompt Speaker Notes
```
Buatkan speaker notes lengkap untuk presentasi berikut.
Speaker notes harus:

1. Written seperti kita sedang bicara (bukan seperti tulisan)
2. Termasuk:
   - Apa yang harus dikatakan (script)
   - Kapan harus berhenti sebentar (pause)
   - Kapan harus menunjuk ke slide
   - Kapan harus bertanya ke audience
   - Gestur tubuh yang disarankan
   - Humor/ice breaking yang relevan

Slide yang perlu speaker notes:
SLIDE 1: Title + opening
SLIDE 2: Problem statement
SLIDE 3: Data & statistics
SLIDE 4: Solusi / strategi
SLIDE 5: Case study / contoh
SLIDE 6: Kesimpulan
SLIDE 7: Q&A

Topic: "Mengapa Setiap Orang Harus Bisa Coding"
```

### Contoh Hasil Speaker Notes
```
SLIDE 1 — TITLE
══════════════
"Kenapa Coding Harus Dipelajari Setiap Orang"

🎙️ SPEAKER NOTES:

[SETELAH slide muncul, senyum dulu 2 detik]

"Halo semuanya! Sebelum mulai, quick survey...
(bertanya sambil angkat tangan)
Siapa yang hari ini sudah menulis sesuatu?
(bisa email, WA, caption Instagram)

[wajar semua angkat tangan]

Nah, kalian semua sebenarnya sudah coding.
Tapi hari ini, saya akan tunjukkan kenapa coding
''serius'' itu sama pentingnya dengan membaca dan
menulis di abad ke-21."

[TRANSISI: Klik ke slide berikutnya]
"Let me show you why..."

💡 TIPS: Jangan baca slide. Gunakan slide sebagai
referensi visual, bicara ke audience.

⏱️ WAKTU: 45 detik (jangan lebih!)
```

### Speaker Notes Template
```
UNTUK SETIAP SLIDE, ISI:
━━━━━━━━━━━━━━━━━━━━━━━
🎯 Apa yang harus terjadi di slide ini?
🎙️ Script: "[kalimat yang harus diucapkan]"
⏸️ Pause: [kapan berhenti sebentar]
👀 Gaze: [ke mana harus melihat: audience/slide/laptop]
🤲 Gesture: [gestur tubuh yang disarankan]
❓ Engage: [pertanyaan ke audience, jika ada]
⏱️ Durasi: [target waktu]
```

### ✅ Cek Paham
- [ ] Speaker notes untuk minimal 7 slide
- [ ] Notes ditulis dalam bahasa bicara (bukan bahasa tulisan)
- [ ] Ada petunjuk gestur dan interaksi audience
- [ ] Durasi tercatat untuk setiap slide

---

## 🚀 Latihan 4: Desain Pitch Deck Startup Fiktif (10 Slide)
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 25 menit**

### Tujuan
Belajar membuat pitch deck startup yang compelling — format yang digunakan saat presentasi ke investor.

### Prompt Pitch Deck
```
Buatkan pitch deck lengkap (10 slide) untuk startup fiktif:

NAMA STARTUP: EduBot
SEKTOR: EdTech (Pendidikan + AI)
IDE: Chatbot AI yang membantu siswa belajar privat 24/7
TARGET: Siswa SMA/SMK di Indonesia
MODEL BISNIS: Freemium (basic gratis, premium Rp 49.900/bulan)
TIM: 3 orang (CEO, CTO, CMO)
STATUS: MVP sudah jadi, 500 user beta

Pitch deck harus mengikuti format standar:
1. SLIDE 1: Cover (nama startup, tagline, logo placeholder)
2. SLIDE 2: Problem (masalah yang diselesaikan)
3. SLIDE 3: Solution (solusi yang ditawarkan)
4. SLIDE 4: Market Size (TAM, SAM, SOM)
5. SLIDE 5: Product (demo/screenshot product)
6. SLIDE 6: Business Model (cara menghasilkan uang)
7. SLIDE 7: Traction (bukti product-market fit)
8. SLIDE 8: Competition (competitive landscape)
9. SLIDE 9: Team (profil anggota tim)
10. SLIDE 10: The Ask (berapa investasi, untuk apa)

Untuk setiap slide, berikan:
- Judul slide
- Konten (3-5 poin)
- Visual yang harus ada
- Script presenter (1-2 kalimat)
- Catatan desain (warna, layout, ikon)

GUNAKAN DATA REALISTIS untuk market size dan traction.
```

### Contoh Hasil — Slide Pitch Deck
```
SLIDE 2 — PROBLEM
═══════════════════
"There are 34 million high school students in Indonesia
but only 400,000 private tutors."

📊 DATA:
• Rasio guru:siswa = 1:28 (target UNESCO: 1:25)
• 67% siswa butuh bimbingan tambahan
• Biaya tutor privat: Rp 100rb-300rb/jam
• Akses tidak merata: kota vs desa

🎨 VISUAL:
- Ikon murid kecil, tutor besar (ketidakseimbangan)
- Grafik bar: biaya tutor per kota
- Quote dari siswa: "Saya butuh bimbingan tapi tidak mampu"

🎙️ SCRIPT PRESENTER:
"Tiga puluh empat juta siswa SMA, tapi hanya empat ratus
ribu tutor privat. Itu rasio 1:85. Artinya, dari setiap
85 siswa yang butuh bantuan, cuma 1 yang bisa dapat tutor."

⏱️ WAKTU: 60 detik

─────────────────────────────

SLIDE 4 — MARKET SIZE
═══════════════════════
"Besar Pasar EduTech Indonesia: $2.8 Miliar (2025)"

📊 DATA:
• TAM (Total Addressable Market): $2.8M
• SAM (Serviceable): $400M
• SOM (Target 3 tahun): $5M

🌋 VISUAL: Market Size Funnel (TAM → SAM → SOM)
Warna: Biru gradasi dari gelap (TAM) ke terang (SOM)

🎙️ SCRIPT:
"Indonesia adalah pasar EdTech terbesar di Asia Tenggara.
Dengan 54 juta siswa aktif dan penetrasi smartphone 78%,
peluangnya sangat besar."

─────────────────────────────

SLIDE 10 — THE ASK
════════════════════
"Kami mencari $200,000 untuk mencapai 100,000 user"

📊 PENGGUNAAN DANA:
• Product Development: 40% ($80,000)
• Marketing & Growth: 30% ($60,000)
• Operations: 20% ($40,000)
• Legal & Admin: 10% ($20,000)

🎯 MILESTONE dengan investasi ini:
• Bulan 1-3: Fitur premium launch
• Bulan 4-6: Partnership 50 sekolah
• Bulan 7-12: 100,000 users, break-even point

🎨 VISUAL: Timeline horizontal dengan milestone

🎙️ SCRIPT:
"Kami mencari $200,000 untuk 12 bulan pertama.
Dana ini akan digunakan untuk mengembangkan fitur
premium, ekspansi marketing, dan kemitraan dengan
50 sekolah. Target kami: 100,000 user dalam setahun."

⏱️ WAKTU: 90 detik
```

### ✅ Cek Paham
- [ ] 10 slide pitch deck selesai
- [ ] Data market size realistis dan bisa dipertanggungjawabkan
- [ ] Visual yang disarankan relevan dan profesional
- [ ] Bisa presentasi pitch deck dalam 5-7 menit

---

## 🎓 Latihan 5: Buat Presentasi Akademik 15 Menit
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 25 menit**

### Tujuan
Belajar membuat presentasi akademik yang sesuai standar kampus/presentasi ilmiah.

### Prompt Presentasi Akademik
```
Saya harus presentasi akademik 15 menit di kelas.
Topik: "Penerapan Machine Learning untuk Deteksi
Penyakit Tanaman dengan Citra Daun"

Format presentasi akademik harus ada:
1. COVER (judul, nama, NIM, dosen, mata kuliah)
2. PENDAHULUAN (latar belakang + rumusan masalah)
3. TINJAUAN PUSTAKA (teori pendukung)
4. METODE (apa yang dilakukan peneliti lain)
5. HASIL & PEMBAHASAN
6. KESIMPULAN & SARAN
7. DAFTAR PUSTAKA

Spesifikasi teknis:
- Total slide: 15-20 slide
- Waktu per slide: 45-60 detik
- Setiap slide harus ada referensi/sumber data
- Minimal 5 sitasi dari jurnal
- Font: minimal 24pt untuk body text
- Tidak ada text wall (max 40 kata per slide)

Berikan untuk setiap slide:
- Konten
- Speaker notes lengkap
- Referensi yang dikutip
- Tips presentasi akademik untuk slide tersebut
```

### Template Presentasi Akademik
```
PRESENTASI AKADEMIK — CHECKLIST
════════════════════════════════

STRUKTUR WAJIB:
□ Cover (judul + identitas)
□ Daftar Isi / Outline
□ Pendahuluan (masalah → tujuan)
□ Tinjauan Pustaka
□ Metodologi
□ Hasil & Pembahasan
□ Kesimpulan
□ Saran untuk Penelitian Selanjutnya
□ Daftar Pustaka
□ Terima Kasih + Q&A

ATURAN VISUAL:
□ Font body ≥ 24pt
□ Font judul ≥ 32pt
□ Background konsisten
□ Warna teks kontras dengan background
□ Minimal 1 grafik/tabel per 3 slide
□ Tidak ada clip art jadul!

ATURAN PRESENTASI:
□ Mulai dengan "Assalamualaikum/Selamat pagi"
□ Sebutkan judul + nama + NIM
□ Jangan baca slide
□ Lihat ke audience, bukan ke layar
□ Sebutkan sumber data saat menampilkan angka
□ Tutup dengan "Sekian dari saya, terima kasih"
□ Siap untuk pertanyaan
```

### Contoh Hasil — 5 Slide Presentasi Akademik
```
SLIDE 1 — COVER
═══════════════
"Penerapan Convolutional Neural Network (CNN) untuk
Deteksi Penyakit Tanaman Tomat Berbasis Citra Daun"

[Autho]: Ahmad Rizki Pratama
[NIM]  : 2021001234
[Dosen]: Dr. Budi Santoso, M.Kom.
[MK]   : Kecerdasan Buatan (TI-401)
[Tgl]  : September 2025

🎵 Visual: Logo universitas kiri, foto tanaman kanan
📝 Notes: "Assalamualaikum warahmatullahi wabarakatuh.
Perkenalkan, saya Ahmad Rizki Pratama dari program studi
Teknik Informatika. Hari ini saya akan mempresentasikan
hasil review paper tentang deteksi penyakit tanaman
menggunakan deep learning."

⏱️ WAKTU: 30 detik

─────────────────────────────

SLIDE 2 — PENDAHULUAN
═══════════════════════
📉 ANGKA KUNCI:
• Penyakit tanaman = kerugian $220 Miliar/tahun globally
• 30-40% hasil panen hilang karena penyakit
• Deteksi manual: lambat, subjektif, butuh ahli

❓ RUMUSAN MASALAH:
1. Bagaimana akurasi CNN dalam mendeteksi penyakit daun?
2. Bagaimana perbandingan CNN vs metode tradisional?

📚 Referensi: Ferentinos (2018), Mohanty et al. (2016)

📝 Notes: "Sebelum masuk ke metode, perlu dipahami bahwa
kerugian akibat penyakit tanaman sangat besar. Menurut
Ferentinos tahun 2018, kerugian global mencapai 220
miliar dolar per tahun. Deteksi dini menjadi kunci."

⏱️ WAKTU: 60 detik

─────────────────────────────

SLIDE 3 — TINJAUAN PUSTAKA
═══════════════════════════
📖 TEORI PENDUKUNG:
• CNN (Convolutional Neural Network)
  → Arsitektur deep learning untuk citra
  → Layer: Conv → Pool → FC → Output
• Transfer Learning
  → Menggunakan model yang sudah dilatih
  → Contoh: VGG16, ResNet, InceptionV3
• PlantVillage Dataset
  → 54,306 citra daun
  → 38 kelas penyakit

🎨 Visual: Diagram arsitektur CNN
📝 Notes: "CNN adalah jenis neural network yang dirancang
khusus untuk memproses data visual. Konsepnya terinspirasi
dari cara kerja mata manusia."
⏱️ WAKTU: 90 detik
```

### ✅ Cek Paham
- [ ] Presentasi 15-20 slide dengan struktur akademik
- [ ] Minimal 5 sitasi dari jurnal yang valid
- [ ] Speaker notes lengkap untuk semua slide
- [ ] Bisa presentasi dalam waktu 15 menit ± 1 menit

---

## 💡 Tips Sukses Presentasi dengan AI

### Workflow Presentasi dengan AI
```
1. TOPIK → AI buat outline
2. OUTLINE → AI buat konten per slide
3. KONTEN → AI buat speaker notes
4. NOTES → Kamu presentasi latihan
5. FEEDBACK → AI bantu perbaiki
6. FINAL → Kamu presentasi ke audience
```

### Kesalahan Presentasi yang Sering Terjadi
- ❌ Membaca slide satu per satu
- ❌ Slide terlalu banyak teks (>40 kata)
- ❌ Font terlalu kecil (<24pt)
- ❌ Tidak ada opening/closing yang kuat
- ❌ Tidak ada interaksi dengan audience
- ❌ Over-time (melebihi waktu yang ditentukan)

### Cara Melatih Presentasi dengan AI
```
Prompt untuk latihan:
"Sekarang kamu jadi audience yang kritis. Dengarkan
presentasi ini dan berikan feedback:
1. Apakah opening menarik?
2. Apakah ada slide yang membingungkan?
3. Apakah pacing terlalu cepat/lambat?
4. Apakah closing cukup kuat?
5. Berikan skor 1-10 dan saran perbaikan."
```

### Tips Desain Slide
| Komponen | Rekomendasi |
|----------|-------------|
| Font judul | 32-44pt, Bold |
| Font body | 24-28pt |
| Warna teks | #333333 (gelap) atau #FFFFFF (terang) |
| Background | Putih / gradasi halus |
| Gambar | Resolusi tinggi, relevan |
| Animasi | Minimal — jangan过度 |
| Warna aksen | 1-2 warna konsisten |

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Waktu (menit) |
|---------|----------|-----------------|---------------|
| 1. Outline Presentasi | ☐ | ___ | ___ |
| 2. Slide Content | ☐ | ___ | ___ |
| 3. Speaker Notes | ☐ | ___ | ___ |
| 4. Pitch Deck | ☐ | ___ | ___ |
| 5. Presentasi Akademik | ☐ | ___ | ___ |

**Refleksi:**
1. Jenis presentasi mana yang paling sering kamu hadapi?
2. Apa yang membuat presentasi terasa menarik vs membosankan?
3. Bagaimana AI membantu mempercepat proses membuat presentasi?

---

> **⬅️ Kembali ke Materi Modul 13** | **Selanjutnya: Modul 14 ➡️**',
  NULL,
  '{"slug":"13-latihan-presentasi","type":"exercise"}',
  145,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '13-latihan-presentasi',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-13-latihan-presentasi',
  'offering-ai-complete',
  'cb-ai-13-latihan-presentasi',
  'Latihan Modul 13: Prompt Challenge Presentasi',
  '13-latihan-presentasi',
  145,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-14-ai-untuk-desain-grafis',
  'text',
  'Module 14: AI untuk Desain Grafis',
  '# Module 14: AI untuk Desain Grafis

## 🎯 Tujuan Pembelajaran

Setelah modul ini, kamu akan memahami cara menggunakan AI untuk kebutuhan desain grafis — dari Canva AI, Midjourney/DALL-E, Figma AI, hingga prompt engineering untuk image generation.

---

## 1. Tools AI untuk Desain Grafis

### 🎨 Design Process Flow

```
┌─────────────────────────────────────────────────────────────────────┐
│              DESIGN PROCESS — 4 TAHAP UTAMA                        │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐      │
│  │ 🔍 RE-   │──▶│ ✏️ SKETCH │──▶│ 🤖 GENER-│──▶│ ✨ REFINE│      │
│  │ SEARCH   │   │ & IDEA   │   │   ATE    │   │ & POLISH │      │
│  └──────────┘   └──────────┘   └──────────┘   └──────────┘      │
│       │              │               │               │              │
│       ▼              ▼               ▼               ▼              │
│  • Kumpulkan     • Sketsa tangan  • Canva AI     • Review          │
│    referensi     • Brainstorm     • Midjourney   • Adjust warna   │
│  • Cari inspirasi • Mood board    • DALL-E       • Fine-tune       │
│  • Cek kompetitor• Pilih style    • Leonardo AI  • Export final    │
│  • Tentukan      • Buat wireframe • remove.bg    • Cek di          │
│    audiens                                             berbagai    │
│                                                        ukuran     │
│  ⏱️ 5-10 menit   ⏱️ 10-15 menit  ⏱️ 10-20 menit ⏱️ 10-15 menit│
│                                                                     │
│  💡 Proses yang benar = hasil yang konsisten!                     │
│     JANGAN langsung generate tanpa riset!                          │
└─────────────────────────────────────────────────────────────────────┘
```

### Tools Terbaik untuk Desain dengan AI

| Tool | Fungsi Utama | Harga | Level |
|------|-------------|-------|-------|
| **Canva AI** | Magic Design, templates, text-to-image | Gratis / Pro $12/bln | Pemula |
| **Midjourney** | High-quality image generation | $10/bulan | Intermediate |
| **DALL-E (ChatGPT)** | Image generation dari deskripsi | Termasuk ChatGPT Plus | Pemula |
| **Figma AI** | UI/UX design, auto-layout | Gratis / Org $75/bln | Intermediate |
| **remove.bg** | Hapus background otomatis | Gratis / Pro $9/bln | Pemula |
| **Adobe Firefly** | AI-powered editing | Termasuk Adobe CC | Intermediate |
| **Leonardo AI** | Game assets & illustration | Gratis / Pro $12/bln | Intermediate |

---

## 2. Canva AI

### Fitur Unggulan Canva AI

| Fitur | Deskripsi | Contoh Penggunaan |
|-------|-----------|-------------------|
| **Magic Design** | Generate desain dari prompt | Poster, undangan, logo |
| **Magic Write** | Generate teks konten | Caption, deskripsi |
| **Magic Eraser** | Hapus objek dari gambar | Hapus watermark, objek |
| **Magic Edit** | Edit dengan instruksi teks | Ganti warna, tambah objek |
| **Text to Image** | Generate gambar dari teks | Ilustrasi, background |
| **Magic Resize** | Resize untuk semua platform | IG, FB, Twitter, YouTube |

### Langkah-langkah Canva AI

```
1. Buka canva.com → buat akun gratis
2. Pilih "Presentasi" / "Poster" / "Social Media"
3. Gunakan Magic Design:
   - Klik "Magic Design" di sidebar
   - Ketik deskripsi desain yang diinginkan
   - Pilih dari hasil yang di-generate
4. Customize:
   - Edit teks (klik double-click)
   - Ganti gambar (drag & drop atau dari library)
   - Ubah warna (klik elemen → color picker)
   - Tambah efek (blur, shadow, dll)
5. Download sebagai PNG, JPG, atau PDF
```

**Prompt Canva Magic Design:**
```
"Poster workshop Python programming untuk mahasiswa,
warna biru dan oranye, modern dan minimalis,
ada ikon coding dan laptop"
```

**Prompt Text to Image Canva:**
```
"A professional workspace with laptop showing code,
coffee cup, and plants, minimal aesthetic,
warm lighting, photorealistic"
```

---

## 3. Midjourney & DALL-E

### Prompt Engineering untuk Image Generation

### Struktur Prompt yang Efektif

### 🎨 AI Image Prompt Anatomy

```
┌─────────────────────────────────────────────────────────────────────┐
│              AI IMAGE PROMPT ANATOMY                               │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  📝 STRUKTUR PROMPT YANG EFEKTIF:                                  │
│  ══════════════════════════════════                                │
│                                                                     │
│  [SUBJEK] + [GAYA] + [LINGKUNGAN] + [PENCAHAYAAN]                │
│     + [KOMPOSISI] + [KUALITAS] + [PARAMETER]                      │
│                                                                     │
│  Contoh Prompt Lengkap:                                            │
│  ┌──────────────────────────────────────────────────────────┐     │
│  │ A young Indonesian woman entrepreneur                    │ ← Subjek  │
│  │ wearing modern batik                                     │ ← Detail  │
│  │ in a minimalist tech office                              │ ← Lingkungan│
│  │ with soft natural lighting                               │ ← Cahaya  │
│  │ portrait composition                                     │ ← Komposisi│
│  │ photorealistic, 4K, detailed                             │ ← Kualitas│
│  │ --ar 3:4 --style raw                                     │ ← Parameter│
│  └──────────────────────────────────────────────────────────┘     │
│                                                                     │
│  🏷️ KOMPONEN PENTING:                                              │
│  ┌──────────────┬──────────────────────────────────────────┐      │
│  │ Komponen     │ Contoh                                   │      │
│  ├──────────────┼──────────────────────────────────────────┤      │
│  │ Subjek       │ "A futuristic city", "A cute cat"        │      │
│  │ Gaya         │ "Watercolor", "Pixel art", "3D render"   │      │
│  │ Lingkungan   │ "In a forest", "On Mars", "In cafe"      │      │
│  │ Cahaya       │ "Golden hour", "Neon lights", "Studio"   │      │
│  │ Komposisi    │ "Close-up", "Wide angle", "Bird''s eye"  │      │
│  │ Kualitas     │ "4K", "Ultra detailed", "Award-winning"  │      │
│  │ Negatif      │ "--no text, watermark, blurry"           │      │
│  │ Aspect Ratio │ "--ar 16:9" (landscape) "--ar 9:16"     │      │
│  └──────────────┴──────────────────────────────────────────┘      │
│                                                                     │
│  💡 Tambahkan detail = lebih akurat hasilnya!                     │
└─────────────────────────────────────────────────────────────────────┘
```

### 🔄 Color Theory: Dasar Pemilihan Warna

```
┌─────────────────────────────────────────────────────────────────────┐
│              COLOR THEORY — WHEEL & KOMBINASI                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│              🔴 Merah (Passion)                                    │
│                ╱          ╲                                        │
│   🟠 Orange    ╱    ┌───┐    ╲   🟣 Ungu                           │
│   (Energi)   ╱     │ 🎨│     ╲  (Kreatif)                         │
│              ╱      │WHL│      ╲                                   │
│   🟡 Kuning ╱       └───┘       ╲ 🔵 Biru                          │
│   (Happy)  ╲       (Color       ╱   (Trust)                       │
│              ╲      Wheel)     ╱                                    │
│   🟢 Hijau   ╲               ╱   🟤 Cokelat                        │
│   (Growth)    ╲             ╱    (Stable)                         │
│                 🔴 Merah                                             │
│                                                                     │
│  🎯 KOMBINASI WARNA:                                               │
│  ┌────────────────┬────────────────────────────────────────┐      │
│  │ Tipe           │ Kombinasi                               │      │
│  ├────────────────┼────────────────────────────────────────┤      │
│  │ Complementary  │ 🔴 Merah + 🟢 Hijau (berseberangan)   │      │
│  │ Analogous      │ 🔴→🟠→🟡 (berdekatan)                  │      │
│  │ Triadic        │ 🔴 + 🔵 + 🟤 (segitiga)                │      │
│  │ Monochromatic  │ Biru terang + Biru gelap (satu warna) │      │
│  └────────────────┴────────────────────────────────────────┘      │
│                                                                     │
│  💡 Trik: Pilih 1 primary + 1 secondary + 1 accent untuk desain! │
└─────────────────────────────────────────────────────────────────────┘
```

### 📱 Social Media Post Dimensions Table

```
┌─────────────────────────────────────────────────────────────────────┐
│              DIMENSIONS MEDIA SOSIAL — CHEAT SHEET                 │
├──────────────┬────────────────┬─────────────────────────────────────┤
│  PLATFORM    │  DIMENSI       │  CATATAN                            │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 📸 Instagram │ 1080 x 1080px │ Square post (paling umum)          │
│   Post       │ 1080 x 1350px │ Portrait (4:5, lebih besar)        │
│   Story      │ 1080 x 1920px │ Full screen (9:16)                 │
│   Carousel   │ 1080 x 1080px │ Multi-slide, max 10                │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 🐦 Twitter/X │ 1200 x 675px  │ Landscape (16:9)                   │
│   Post       │ 1500 x 500px  │ Header/banner                      │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 👤 LinkedIn  │ 1200 x 627px  │ Landscape (1.91:1)                 │
│   Post       │ 1584 x 396px  │ Banner                             │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 🎬 YouTube   │ 1280 x 720px  │ Thumbnail (16:9)                   │
│   Thumbnail  │ 2560 x 1440px │ Channel art                        │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 📌 Pinterest │ 1000 x 1500px │ Vertical (2:3, performs best)      │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 💬 Facebook  │ 1200 x 630px  │ Link share (1.91:1)                │
│   Post       │ 1080 x 1080px │ Square post                        │
├──────────────┼────────────────┼─────────────────────────────────────┤
│ 📱 TikTok    │ 1080 x 1920px │ Full screen (9:16)                 │
├──────────────┼────────────────┼─────────────────────────────────────┤
│  💡 Tips:   │ Canva AI punya "Magic Resize" untuk ubah ukuran    │
│             │ dari satu format ke format lainnya secara otomatis! │
└──────────────┴────────────────┴─────────────────────────────────────┘
```

### 📐 Struktur Prompt untuk Berbagai Kebutuhan Desain
[Subjek] + [Gaya] + [Lingkungan] + [Pencahayaan] + [Komposisi] + [Kualitas]
```

| Komponen | Contoh |
|----------|--------|
| **Subjek** | A young Indonesian woman, a futuristic city |
| **Gaya** | Watercolor, pixel art, photorealistic, anime |
| **Lingkungan** | In a cozy cafe, on a mountain top |
| **Pencahayaan** | Golden hour, neon lights, soft studio |
| **Komposisi** | Close-up, wide angle, bird''s eye view |
| **Kualitas** | 4K, detailed, professional, award-winning |

### Prompt Template untuk Berbagai Kebutuhan

**Prompt 1 — Background/Pemandangan:**
```
A serene tropical beach at sunset, palm trees swaying,
golden hour lighting, crystal clear water,
photorealistic, 4K, ultra detailed
```

**Prompt 2 — Ilustrasi Product:**
```
A sleek modern smartphone floating in mid-air,
surrounded by colorful abstract shapes,
dark background, product photography style,
studio lighting, 3D render, ultra realistic
```

**Prompt 3 — Avatar/Profile:**
```
Professional headshot of a young Indonesian tech worker,
clean white background, soft studio lighting,
confident smile, wearing casual business attire,
photorealistic, high resolution
```

**Prompt 4 — Social Media Content:**
```
Flat design illustration of a person learning to code
on a laptop, surrounded by floating code symbols,
vibrant blue and green color palette,
minimalist style, vector art quality
```

### Tips Prompt Engineering

| Tips | Penjelasan | Contoh |
|------|-----------|--------|
| **Spesifik** | Semakin detail, semakin akurat | "red rose" → "deep crimson rose with dewdrops" |
| **Negatif prompt** | Exclude yang tidak diinginkan | "--no text, watermark, blurry" |
| **Aspect ratio** | Atur rasio gambar | "--ar 16:9" untuk landscape |
| **Style reference** | Referensi gaya tertentu | "--style raw" untuk Midjourney |
| **Weight** | Utamakan komponen tertentu | "::2" untuk menambah weight |

---

## 4. Figma AI

### Fitur AI di Figma

| Fitur | Deskripsi | Penggunaan |
|-------|-----------|-----------|
| **Auto Layout** | Layout otomatis | Responsive design |
| **Content Reel** | Generate placeholder content | Mockup, wireframe |
| **Iconify Plugin** | Generate ikon dari teks | UI icons |
| **Stark Plugin** | Color contrast checker | Accessibility |
| **Unsplash Plugin** | Stock photo langsung | Background, illustration |

### Workflow Desain UI dengan AI

```
1. Wireframe → Gunakan AI untuk generate layout awal
2. Design System → Tentukan warna, font, spacing
3. Components → Buat komponen reusable
4. Prototype → Tambah interaksi
5. Handoff → Export untuk developer
```

**Prompt untuk Generate UI:**
```
"Buatkan desain landing page untuk SaaS product:
- Hero section dengan CTA button
- Feature cards (3 fitur utama)
- Pricing table (3 tier)
- Testimonial section
- Footer

Style: modern, clean, blue accent color
Format: mobile responsive"
```

---

## 5. Remove Background & Editing

### remove.bg Workflow

```
1. Buka remove.bg
2. Upload gambar (klik "Upload Image")
3. AI otomatis hapus background (2-3 detik)
4. Download hasilnya
5. Gunakan di Canva/Figma untuk composite
```

### Use Cases Remove.bg

| Kebutuhan | Contoh |
|-----------|--------|
| **Foto Profil** | Hapus background untuk LinkedIn/WhatsApp |
| **Product Photo** | Background putih untuk e-commerce |
| **Collage** | Gabungkan beberapa foto tanpa background |
| **Presentasi** | Foto pembicara tanpa background berantakan |
| **Sticker** | Buat stiker dari foto orang/produk |

---

## 6. Logo Design dengan AI

**Prompt 5 — Logo Teknologi:**
```
Create a modern, minimalist logo for a tech startup called
"NexCode". Colors: deep blue (#1E3A5F) and electric green (#00E676).
Style: geometric, clean lines, tech-forward.
The logo should incorporate both letters N and C subtly.
No text, icon only, suitable for app icon.
```

**Prompt 6 — Logo Startup:**
```
Design a logo for "EduLearn", an online education platform.
Style: friendly, approachable, modern
Colors: orange and navy blue
Elements: book + graduation cap + digital elements
Suitable for both light and dark backgrounds
Vector style, scalable
```

### Tips Desain Logo dengan AI

1. **Mulai dengan keywords** — tentukan gaya, warna, elemen
2. **Generate banyak variasi** — buat 5-10 opsi
3. **Refine yang terbaik** — pilih 1-2 dan minta variasi
4. **Test di berbagai ukuran** — pastikan terlihat jelas dari kecil
5. **Minta file vector** — SVG untuk scalable

---

## 7. Social Media Content

### Template Konten Media Sosial

**Prompt 7 — Instagram Carousel:**
```
Buatkan konten 5 slide Instagram carousel tentang
"Tips Belajar Coding untuk Pemula".

Slide 1: Cover yang eye-catching
Slide 2: Tip 1 - Mulai dengan Python
Slide 3: Tip 2 - Practice setiap hari
Slide 4: Tip 3 - Bangun project nyata
Slide 5: CTA - Follow & Share

Gaya: modern, warna bold, font besar
Ukuran: 1080x1080 px
```

**Prompt 8 — YouTube Thumbnail:**
```
Create a YouTube thumbnail for video:
"AI akan Gantikan Programmer? Ini Faktanya!"

Requirements:
- Face close-up expression (shocked/surprised)
- Bold text "AI vs CODER"
- Red and yellow color scheme
- 1280x720 resolution
- High contrast, eye-catching
```

**Prompt 9 — Twitter/X Banner:**
```
Design a Twitter header/banner for a tech education account.
Content: "Belajar AI & Coding Gratis 🚀"
Style: gradient blue to purple, modern, clean
Elements: subtle code patterns, stars, rocket icon
Size: 1500x500 px
```

---

## 8. Brand Guidelines dengan AI

**Prompt 10 — Buat Brand Guidelines:**
```
Buatkan brand guidelines lengkap untuk startup bernama
"DataMinds" (platform analitik data).

Sertakan:
1. Logo usage rules (do''s and don''ts)
2. Color palette dengan hex codes
3. Typography (heading, body, code font)
4. Spacing & grid system
5. Photography style
6. Icon style
7. Tone of voice
8. Example applications (business card, letterhead, social media)

Format: deskripsi yang bisa langsung diterjemahkan ke Figma/Canva.
```

### Brand Palette Generator

```
Input: "modern tech startup, trustworthy, innovative"
AI Output:
- Primary: #0D47A1 (Deep Blue)
- Secondary: #00BFA5 (Teal)
- Accent: #FF6D00 (Orange)
- Neutral: #F5F5F5 (Light Gray)
- Text: #212121 (Dark Gray)

Font Pair:
- Heading: Inter Bold
- Body: Inter Regular
- Code: JetBrains Mono
```

---

## Combining AI Design Tools

```
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│ ChatGPT      │    │ Midjourney   │    │ Canva AI     │
│ (Ideas &     │───▶│ (Generate    │───▶│ (Assemble &  │
│  Prompting)  │    │  Images)     │    │  Design)     │
└──────────────┘    └──────────────┘    └──────────────┘
                                                 │
        ┌────────────────────────────────────────┘
        ▼
┌──────────────┐    ┌──────────────┐
│ remove.bg    │───▶│ Figma        │
│ (Cleanup)    │    │ (Final Touch)│
└──────────────┘    └──────────────┘
```

### Workflow Desain Lengkap

```
1. RESEARCH (5 menit)
   • ChatGPT: Kumpulkan inspirasi & referensi
   • ChatGPT: Buatkan prompt untuk image generation

2. GENERATE (10 menit)
   • Midjourney/DALL-E: Generate gambar & ilustrasi
   • Canva AI: Generate layout & template
   • remove.bg: Hapus background dari foto

3. ASSEMBLE (15 menit)
   • Canva: Gabungkan elemen, tambahkan teks
   • Canva: Adjust warna, font, spacing
   • Canva: Magic resize untuk berbagai platform

4. REFINE (10 menit)
   • Figma: Fine-tune layout & alignment
   • Canva: Export dalam berbagai format
   • Cek di mobile & desktop
```

---

## Prompt Engineering Cheat Sheet

### Struktur Prompt Desain

```
[Jenis desain] + [Subjek] + [Gaya] + [Warna] + [Elemen] + [Kualitas]
```

### Contoh Prompt Berbagai Kebutuhan

| Kebutuhan | Prompt Template |
|-----------|----------------|
| **Poster Event** | "[Acara] poster, [tema], [warna], [style], [elemen], modern, 300dpi" |
| **Social Media** | "[Platform] post about [topik], [style], [warna], engaging, [size]" |
| **Logo** | "[Nama brand] logo, [industri], [style], [warna], [elemen], minimal" |
| **Thumbnail** | "YouTube thumbnail for [judul video], [ekspresi], [warna], bold text, 1280x720" |
| **Banner** | "[Platform] banner for [akun], [topik], [warna], [style], [ukuran]" |
| **Infographic** | "Infographic about [topik], data points: [jumlah], [style], clean layout" |

### Negative Prompt (Yang Harus Dihindari)

```
--no text, watermark, blurry, low quality, distorted,
   extra fingers, bad anatomy, ugly, deformed,
   duplicate, error, cropped, out of frame
```

---

## Key Takeaways

1. **Canva AI adalah starting point terbaik** — gratis, mudah, lengkap
2. **Prompt engineering adalah skill kunci** — semakin spesifik, semakin bagus hasilnya
3. **Gabungkan beberapa tools** — AI generate → Canva assemble → Figma refine
4. **remove.bg sangat berguna** — untuk foto produk, profil, dan composite
5. **Brand consistency** — gunakan AI untuk membuat brand guidelines
6. **Practice makes perfect** — coba berbagai style dan prompt

---

## Practice Exercises

1. **Canva Challenge:** Buat poster acara menggunakan Canva Magic Design. Eksperimen dengan 3 style berbeda.

2. **Image Generation:** Buat 5 gambar dengan Midjourney/DALL-E menggunakan prompt yang berbeda. Bandingkan hasilnya.

3. **Logo Design:** Buat logo untuk personal brand atau project menggunakan AI. Generate minimal 10 variasi.

4. **Social Media Kit:** Buat set lengkap untuk 1 akun: profile picture, banner, 3 post template, dan 5 story templates.

5. **Brand Guidelines:** Buat brand guidelines lengkap untuk project imajiner. Gunakan AI untuk setiap komponen.

---

## 🎉 Selamat! Kamu sudah menyelesaikan Course AI

### Apa yang Sudah Kamu Pelajari:

| Module | Topik | Skill Utama |
|--------|-------|-------------|
| 8 | Use Case SMK | Belajar, praktikum, PKL, karir |
| 9 | Use Case Kuliah | Akademik, skripsi, organisasi |
| 10 | Use Case Kerja | Produktivitas, data, manajemen |
| 11 | AI Coding Pemula | Syntax, debug, function, CRUD |
| 12 | AI Coding Lanjutan | Architecture, API, testing |
| 13 | AI Presentasi | Outline, content, desain |
| 14 | AI Desain Grafis | Canva, Midjourney, Figma |

### Langkah Selanjutnya:

1. **Praktikkan** — Gunakan AI untuk task nyata di kehidupan sehari-hari
2. **Eksplorasi** — Coba tools baru dan teknik yang belum dipelajari
3. **Share** — Bagikan ilmu dengan teman dan keluarga
4. **Berkontribusi** — Buat konten atau project yang bermanfaat untuk komunitas

> 🚀 **AI bukan menggantikan manusia, tapi membantu manusia menjadi lebih produktif dan kreatif. Mulai gunakan AI hari ini!**',
  NULL,
  '{"slug":"14-ai-untuk-desain-grafis","type":"theory"}',
  150,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '14-ai-untuk-desain-grafis',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-14-ai-untuk-desain-grafis',
  'offering-ai-complete',
  'cb-ai-14-ai-untuk-desain-grafis',
  'Module 14: AI untuk Desain Grafis',
  '14-ai-untuk-desain-grafis',
  150,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-14-latihan-desain',
  'text',
  'Latihan Modul 14: Prompt Challenge Desain Grafis dengan AI',
  '# 🎯 Latihan Modul 14: Prompt Challenge Desain Grafis dengan AI

Latihan untuk membuat desain grafis menggunakan AI image generator, Canva AI, dan tools desain berbasis AI lainnya. Cocok untuk yang belum punya skill desain tapi butuh konten visual!

> **Waktu total: ±90 menit** | **Total latihan: 5 aktivitas**
> **Catatan:** Siapkan akun Canva (gratis) dan akses ke AI image generator (DALL-E via ChatGPT, Bing Image Creator, atau Leonardo.ai gratis).

---

## 🎨 Latihan 1: Generate 5 Gambar dengan Prompt Berbeda
**⭐ Kesulitan: Mudah** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar membuat prompt yang efektif untuk AI image generator agar menghasilkan gambar yang sesuai keinginan.

### Langkah Kerja
1. Buka salah satu tool: Bing Image Creator (gratis), Leonardo.ai, atau DALL-E di ChatGPT Plus
2. Gunakan prompt di bawah untuk generate gambar
3. Bandingkan hasil dari prompt berbeda

### Prompt 1 — Landscape Alam
```
Prompt Dasar (coba dulu):
"A beautiful mountain landscape"

Prompt Terperinci:
"A breathtaking panoramic view of Mount Rinjani at sunrise,
golden hour lighting, misty clouds in the valley below,
tropical vegetation in the foreground, photorealistic,
shot on Canon EOS R5, 24mm wide angle lens, 8K resolution"

Prompt dengan Style:
"A stunning watercolor painting of Mount Rinjani at sunset,
soft pastel colors, dreamy atmosphere, Japanese watercolor
art style, delicate brush strokes, paper texture visible"
```

### Prompt 2 — Portrait/Character
```
Prompt Dasar:
"A professional woman at work"

Prompt Terperinci:
"A young Indonesian woman in her mid-20s, wearing a modern
blue blazer, sitting at a clean desk with a laptop,
confident smile, warm office lighting with indoor plants
in background, corporate portrait photography style,
natural skin tones, bokeh background"

Prompt dengan Gaya:
"A stylized flat illustration of a female tech entrepreneur,
minimalist design, bold colors (blue, orange, white),
clean geometric shapes, modern corporate Memphis art style,
LinkedIn profile picture suitable"
```

### Prompt 3 — Product Photography
```
Prompt Dasar:
"A cup of coffee on a table"

Prompt Terperinci:
"Professional product photography of artisan latte art
in a ceramic white cup, placed on a rustic wooden table,
morning sunlight streaming through window, shallow depth
of field, steam rising from the cup, coffee beans scattered
around, warm color palette, shot on Sony A7III, f/2.8"

Prompt untuk Media Sosial:
"Instagram-worthy flat lay of a matcha latte with a
notebook and pen, minimalist white marble background,
pastel green color scheme, overhead shot, natural lighting,
clean aesthetic, lifestyle product photography"
```

### Prompt 4 — Infografis/Ilustrasi
```
Prompt Dasar:
"A chart about productivity tips"

Prompt Terperinci:
"A modern clean infographic illustration showing 5 productivity
tips for students, flat design style, light blue and white
color scheme, icons for each tip (clock, book, coffee, checkmark,
phone), minimal text, professional layout, whiteboard style,
16:9 aspect ratio"
```

### Prompt 5 — Logo/Icon
```
Prompt Dasar:
"A logo for a coffee shop"

Prompt Terperinci:
"A minimalist modern logo for an artisan coffee shop called
''Brew & Beyond'', featuring a stylized coffee cup with
steam forming a mountain shape, earthy brown and cream
color palette, clean vector style, suitable for business
card, white background, no text, scalable design"
```

### Perbandingan Prompt — Mana yang Lebih Baik?
```
Setelah generate semua gambar, evaluasi:

| Aspek               | Prompt Dasar | Prompt Terperinci |
|---------------------|-------------|-------------------|
| Kedekatan hasil     | 1-5 ___     | 1-5 ___           |
| Kualitas visual     | 1-5 ___     | 1-5 ___           |
| Cocok untuk dipakai | Ya/Tidak    | Ya/Tidak          |

Kesimpulan: Prompt terperinci lebih baik karena...
```

### Tips Menulis Prompt untuk AI Image Generator
```
STRUKTUR PROMPT YANG BAIK:
┌─────────────────────────────────────────┐
│ 1. SUBJEK: Apa yang digambar           │
│ 2. GAYA: Foto/Illustrasi/3D/Watercolor │
│ 3. PENCAHAYAAN: Natural/studio/dramatic│
│ 4. KAMERA/SUDUT: Wide angle/overhead   │
│ 5. KUALITAS: 8K, photorealistic, HD    │
│ 6. DETAIL TAMBAHAN: Warna, mood, aksesor│
└─────────────────────────────────────────┘

KATA KUNCI POWER:
• Photorealistic, cinematic, dramatic
• Golden hour, blue hour, studio lighting
• Shallow depth of field, bokeh
• 8K, ultra detailed, high resolution
• Minimalist, modern, vintage, retro
```

### ✅ Cek Paham
- [ ] Berhasil generate minimal 5 gambar dengan prompt berbeda
- [ ] Bisa menjelaskan perbedaan hasil prompt dasar vs terperinci
- [ ] Menyimpan prompt terbaik sebagai template untuk penggunaan masa depan
- [ ] Memahami kata kunci yang membuat hasil lebih bagus

---

## 🏷️ Latihan 2: Buat Logo Sederhana dengan AI
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat logo sederhana untuk brand/merek menggunakan AI.

### Langkah Kerja
1. Pilih salah satu tools: Canva (Magic Design), Bing Image Creator, atau Looka.com
2. Buat logo untuk brand fiktif
3. Generate beberapa variasi

### Prompt Logo untuk Canva AI / Bing Image Creator
```
LOGO 1 — Startup Teknologi:
"Modern minimalist logo for a tech startup called ''NexTech'',
featuring a stylized letter N made of circuit board lines,
blue and white color scheme, clean vector design, flat style,
suitable for app icon, white background, no gradients"

LOGO 2 — Kedai Kopi Lokal:
"Simple memorable logo for a local Indonesian coffee shop
called ''Kopi Nusantara'', featuring a traditional Indonesian
batik pattern integrated into a coffee cup silhouette,
warm brown and gold color palette, flat vector style,
clean and timeless design"

LOGO 3 — Brand Fashion:
"Elegant fashion brand logo called ''ARIA'', using thin
serif typography, minimalist design, black and gold color
scheme, luxury aesthetic, suitable for clothing label,
simple and sophisticated, white background"

LOGO 4 — Organisasi Nirlaba:
"Approachable logo for an environmental NGO called
''Green Future Indonesia'', featuring a stylized leaf
forming a heart shape with Earth inside, green and
blue gradient, friendly and trustworthy feeling,
flat illustration style"

LOGO 5 — Channel YouTube Gaming:
"Dynamic energetic logo for a gaming YouTube channel
called ''PixelWarrior'', featuring a pixelated game
controller with lightning bolts, neon purple and
electric blue colors on dark background, e-sports
style, bold and modern"
```

### Prompt di Canva — Magic Design
```
Cara pakai Canva Magic Design:
1. Buka canva.com → klik "Create a design"
2. Pilih "Logo" (500x500px)
3. Klik "Magic Design" di panel kiri
4. Ketik deskripsi brand kamu
5. Canva akan generate beberapa opsi
6. Pilih yang paling cocok → edit warna/font

Contoh input untuk Magic Design:
"Logo untuk brand skincare alami bernama ''Ratu Jamu'',
warna earth tone, botani, modern, feminin"
```

### Evaluasi Logo yang Dihasilkan
```
Untuk setiap logo yang dihasilkan, evaluasi:

□ VISIBILITY: Apakah terlihat jelas di ukuran kecil (favicon)?
□ SIMPLICITY: Apakah terlalu kompleks? (Rule: bisa dikenal dalam 5 detik)
□ RELEVANCE: Apakah cocok dengan industri brand?
□ VERSATILITY: Apakah cocok di background terang dan gelap?
□ UNIQUENESS: Apakah terlihat berbeda dari kompetitor?

Tips:
- Logo harus bisa dikenali dalam ukuran 16x16px (favicon)
- Hindari terlalu banyak warna (maks 3)
- Font harus mudah dibaca
- Pastikan ada variasi: full logo, icon only, light/dark version
```

### ✅ Cek Paham
- [ ] Berhasil membuat minimal 3 logo berbeda
- [ ] Setiap logo punya konsep yang jelas
- [ ] Bisa menjelaskan pemilihan warna dan font
- [ ] Bisa mengevaluasi kualitas logo dengan kriteria di atas

---

## 📱 Latihan 3: Desain 3 Social Media Post
**⭐⭐ Kesulitan: Sedang** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar membuat konten visual untuk media sosial yang menarik dan profesional.

### Platform yang Harus Dibuat:
1. Instagram Post (1080x1080px)
2. Instagram Story/WhatsApp Status (1080x1920px)
3. LinkedIn Post (1200x627px)

### Post 1 — Instagram Post: Quote Motivasi
```
TOOLS: Canva (template "Instagram Post")

PROMPT UNTUK CANVA MAGIC DESIGN:
"Create an Instagram post with motivational quote about
learning AI, modern gradient background (blue to purple),
bold white typography, clean minimalist design"

KONTEN:
Quote: "The best time to learn AI was yesterday.
The second best time is now."

Detail desain:
- Background: gradient biru-ungu
- Font judul: Bold sans-serif, putih
- Font quote: Italic, sedikit lebih kecil
- Watermark brand: pojok kanan bawah
- Style: clean, modern, professional

ELEMEN TAMBAHAN:
- Ikon gear/AI di pojok kiri atas
- @handle kamu di bawah
- Hashtag: #BelajarAI #TechIndonesia #AIEducation

PROMPT TAMBAHAN — Canva AI Generate:
"Generate a modern social media post template with blue
gradient background, space for quote text in center,
minimalist design, tech-inspired, suitable for Instagram"
```

### Post 2 — Instagram Story: Tips & Tricks
```
TOOLS: Canva (template "Instagram Story")

KONSEP: 3 Tips Membuat CV yang ATS-Friendly

LAYOUT 3-frame:
FRAME 1 (cover):
"TIPS: Buat CV yang Dibaca Robot (ATS)"
Background: coral/warm orange

FRAME 2 (content):
"3 TIPS CV ATS-FRIENDLY:"
1. Gunakan format .docx atau PDF
2. Hindari tabel, kolom, dan grafik
3. Gunakan keyword dari job description
Background: clean white dengan icon di tiap poin

FRAME 3 (CTA):
"Save tips ini! 📌"
"Atau share ke teman yang butuh 💪"
"@akunmu"

PROMPT CANVA:
"Create a 3-page Instagram story template for career tips,
modern layout, orange and white color scheme, numbered
list format, clean typography, professional but approachable"
```

### Post 3 — LinkedIn Post: Infografis
```
TOOLS: Canva (template "LinkedIn Post")

KONSEP: Infografis "5 Skill Tech Paling Dicari 2025"

DATA:
1. Python & AI/ML — 45% lowongan
2. Cloud Computing (AWS/GCP) — 38%
3. Full-Stack Development — 35%
4. Cybersecurity — 32%
5. Data Analytics — 28%

DESAIN:
- Layout: vertical infographic
- Warna: hijau teal (#0D9488) + navy (#1E3A5F)
- Setiap skill: nomor besar + nama skill + bar chart %
- Header: "5 SKILL TECH PALING DICARI 2025"
- Footer: sumber data + logo brand
- Style: modern, data-driven, trustworthy

PROMPT CANVA:
"Design a professional LinkedIn infographic about top
5 tech skills in 2025, teal and navy color scheme,
modern data visualization, clean layout with bar charts,
corporate professional style, horizontal layout 1200x627"
```

### Checklist Social Media Post
- [ ] Setiap post memiliki ukuran yang benar untuk platform
- [ ] Ada CTA (Call to Action) di setiap post
- [ ] Konsisten dengan brand style (warna, font, tone)
- [ ] Teks mudah dibaca (tidak terlalu kecil/ramai)
- [ ] Siap diunggah ke platform masing-masing

### ✅ Cek Paham
- [ ] Instagram post dengan ukuran 1080x1080 selesai
- [ ] Instagram story dengan ukuran 1080x1920 selesai
- [ ] LinkedIn post dengan ukuran 1200x627 selesai
- [ ] Bisa menjelaskan perbedaan kebutuhan konten per platform

---

## 📺 Latihan 4: Buat Thumbnail YouTube
**⭐⭐ Kesulitan: Mudah** | **⏱️ Waktu: 15 menit**

### Tujuan
Belajar membuat thumbnail YouTube yang menarik klik (click-worthy) dengan bantuan AI.

### Strategi Thumbnail yang Efektif
```
ANATOMI THUMBNAIL YOUTUBE YANG MENARIK:
┌─────────────────────────────────────┐
│  ┌─────────┐                        │
│  │ FOTO    │  JUDUL BESAR          │
│  │ WAJAH   │  MAKSIMAL 5 KATA      │
│  │ EKSPRESI│  WARNA CONTRAST       │
│  │ KUAT    │  FONT BOLD            │
│  └─────────┘                        │
│              🔥 EMOJI/ICON TAMBAHAN │
└─────────────────────────────────────┘

ATURAN:
✅ Ukuran: 1280x720px (16:9)
✅ Teks: Maksimal 5 kata, font tebal
✅ Waja ekspresif (terkejut/kaget/antusias)
✅ Kontras warna tinggi
✅ Bisa dibaca di ukuran kecil (HP)
❌ Jangan terlalu banyak teks
❌ Jangan terlalu ramai
❌ Jangan pakai foto gelap/remang
```

### Prompt Thumbnail untuk 5 Topik Video
```
TOPIK 1: "Tutorial Membuat Web Pertama dalam 30 Menit"
───────────────────────────────────────────────
PROMPT CANVA:
"Create a YouTube thumbnail for a web development tutorial,
split layout: left side has excited person pointing at laptop
screen, right side has large bold text, bright green and
black color scheme, modern tech aesthetic, the words
''WEB PERTAMA'' in huge white text on black box"

Teks di thumbnail: "WEB PERTAMA! 🔥"
Warna: Hijau neon + hitam
Ekspresi: Terkejut/happy pointing ke layar

───────────────────────────────────────
TOPIK 2: "5 Kesalahan Fatal Saat Interview Kerja"
───────────────────────────────────────────────
PROMPT CANVA:
"YouTube thumbnail showing a shocked person covering their
mouth, red warning sign icon, bold text saying ''JANGAN!'',
red and white color scheme, dramatic lighting, career
topic, attention-grabbing composition"

Teks di thumbnail: "JANGAN! ❌"
Warna: Merah + putih
Ekspresi: Kaget/panik

───────────────────────────────────────
TOPIK 3: "Saya Coba AI Selama 30 Hari, Hasilnya?!"
───────────────────────────────────────────────
PROMPT CANVA:
"YouTube thumbnail with person looking amazed at phone
screen showing AI interface, before/after concept,
blue and purple gradient background, text ''30 HARI AI''
in bold white, futuristic tech feel, sci-fi lighting"

Teks di thumbnail: "30 HARI AI 😱"
Warna: Biru-ungu gradient
Ekspresi: Kaget menatap layar

───────────────────────────────────────
TOPIK 4: "Gaji Developer Indonesia 2025: BERAPA?"
───────────────────────────────────────────────
Teks di thumbnail: "GAJI? 💰"
Warna: Hijau uang + emas
Ekspresi: Penasaran

───────────────────────────────────────
TOPIK 5: "Bikin Aplikasi Tanpa Coding — Bisa?!"
───────────────────────────────────────────────
Teks di thumbnail: "TANPA CODING? 🤯"
Warna: Oranye + putih
Ekspresi: Kaget + excited
```

### Prompt di Canva — Generate Thumbnail
```
INPUT CANVA MAGIC DESIGN:
"YouTube thumbnail for tech tutorial video, bold text
''BELAJAR CODING'', modern gradient background, person
pointing at code on screen, energetic and exciting mood,
16:9 ratio, high contrast colors"

VARIASI YANG HARUS DIBUAT:
1. Versi A: Dengan foto wajah ekspresif
2. Versi B: Dengan ikon/illustrasi (tanpa wajah)
3. Versi C: Dengan screenshot code + text overlay

Bandingkan: mana yang paling menarik untuk diklik?
```

### Evaluasi Thumbnail
```
TEST THUMBNAIL:
1. Zoom out sampai thumbnail terlihat kecil (seperti di HP)
   → Apakah judul masih terbaca?
2. Lihat dari jarak 2 meter
   → Apakah ekspresi/ikon masih terlihat?
3. Bandingkan dengan 3 thumbnail kompetitor
   → Apakah thumbnail-mu menonjol?

Skor Click-Through Rate Potential:
- Judul terbaca di ukuran kecil: /5
- Ekspresi emosional jelas: /5
- Warna kontras dan mencolok: /5
- Konsep unik dari kompetitor: /5
TOTAL: /20
```

### ✅ Cek Paham
- [ ] Minimal 2 thumbnail YouTube dibuat
- [ ] Setiap thumbnail menggunakan ukuran 1280x720px
- [ ] Teks terbaca di ukuran kecil
- [ ] Bisa menjelaskan elemen thumbnail yang menarik klik

---

## 📖 Latihan 5: Buat Brand Guideline Sederhana dengan AI
**⭐⭐⭐ Kesulitan: Sulit** | **⏱️ Waktu: 20 menit**

### Tujuan
Belajar membuat brand guideline (panduan merek) yang konsisten untuk brand fiktif.

### Prompt Brand Guideline
```
Saya ingin membuat brand guideline sederhana untuk brand
fiktif bernama "Kopi Nusantara" (kedai kopi artisan
Indonesia). 

Buatkan brand guideline lengkap dengan:

1. BRAND STORY
   - Misi dan visi brand
   - Personality brand (3-4 kata kunci)
   - Target audience

2. LOGO
   - Deskripsi logo (akan dibuat dengan AI)
   - Ukuran minimum penggunaan
   - Zona aman (clear space)
   - Contoh penggunaan yang benar dan salah

3. COLOR PALETTE
   - Primary color (2 warna)
   - Secondary color (2 warna)
   - Neutral colors (hitam, putih, abu)
   - Format: HEX, RGB, CMYK

4. TYPOGRAPHY
   - Font utama (heading)
   - Font sekunder (body)
   - Font aksen (quote/special)
   - Hierarchy font sizes

5. IMAGERY STYLE
   - Tipe foto yang cocok
   - Filter/warna yang digunakan
   - Contoh gambar yang cocok vs tidak cocok

6. VOICE & TONE
   - Gaya bicara brand
   - Contoh caption Instagram
   - Yang boleh dan tidak boleh dikatakan

7. SOCIAL MEDIA TEMPLATE
   - Instagram feed style
   - Instagram story style
   - Template untuk promo/announcement

Format: Dokumen yang bisa diedit dan diikuti desainer lain.
```

### Contoh Hasil — Brand Guideline Fragment
```
═══════════════════════════════════════════
    KOPI NUSANTARA — BRAND GUIDELINE v1.0
═══════════════════════════════════════════

BRAND STORY
━━━━━━━━━━
Misi: Menghadirkan cita rasa kopi Indonesia terbaik
      dengan sentuhan modern namun tetap autentik.
Visi: Menjadi kedai kopi artisan #1 pilihan anak muda
      Indonesia yang bangga dengan kopi lokal.

Personality: Autentik, Hangat, Modern, Berani
Target: Mahasiswa & young professionals, 20-35 tahun,
        mencintai kopi lokal, aktif di media sosial

COLOR PALETTE
━━━━━━━━━━━━
┌─────────────────────────────────────────┐
│ PRIMARY COLORS                          │
│                                         │
│ ┌──────────┐  ┌──────────┐             │
│ │ ████████ │  │ ████████ │             │
│ │ Kopi Hitam│  │  Cream   │             │
│ │ #2C1810  │  │ #F5E6D3  │             │
│ │ RGB:44,24│  │ RGB:245, │             │
│ │    ,16   │  │   230,211│             │
│ └──────────┘  └──────────┘             │
│                                         │
│ SECONDARY COLORS                        │
│ ┌──────────┐  ┌──────────┐             │
│ │ ████████ │  │ ████████ │             │
│ │  Hijau   │  │  Emas    │             │
│ │ #2D6A4F  │  │ #C4983B  │             │
│ └──────────┘  └──────────┘             │
│                                         │
│ NEUTRALS                                │
│ Hitam #1A1A1A | Putih #FFFFFF           │
│ Abu Tua #4A4A4A | Abu Muda #E5E5E5     │
└─────────────────────────────────────────┘

TYPOGRAPHY
━━━━━━━━━━
• Heading: Playfair Display (Bold)
  Ukuran: 48pt (H1), 32pt (H2), 24pt (H3)
• Body: Inter (Regular/Medium)
  Ukuran: 16pt (body), 14pt (caption)
• Accent: Dancing Script
  Ukuran: 20pt (quote)

Contoh Aplikasi:
┌──────────────────────────────┐
│  ☕ Kopi Nusantara           │ ← Playfair Display Bold
│                              │
│  Kopi lokal, rasa dunia.     │ ← Inter Regular
│                              │
│  "Setiap tegukan cerita"    │ ← Dancing Script
│──────────────────────────────│
│  @kopinusantara              │ ← Inter Medium, 12pt
└──────────────────────────────┘

IMAGERY STYLE
━━━━━━━━━━━━
✅ COCOK:
• Foto close-up biji kopi
• Latte art yang artistik
• Suasana kedai yang hangat
• Warna hangat (coklat, emas, krem)
• Natural lighting, shallow depth of field

❌ TIDAK COCOK:
• Foto terlalu terang/putih (clinical look)
• Filter neon/bright yang norak
• Foto stock generic yang kaku
• Teks terlalu banyak di atas foto
• Background berantakan/ramai

SOCIAL MEDIA VOICE
━━━━━━━━━━━━━━━━━
Gaya bicara: Seperti teman yang suka ngopi bareng
Tone: Hangat, asik, sedikit berapi-api soal kopi

CONTOH CAPTION:
✅ "Pagi ini butuh sesuatu yang kuat. Flat white, anyone? ☕"
✅ "Kopi Gayo VS Kopi Toraja — mana jagoanmu? 👇"
❌ "Dapatkan diskon 20% untuk semua menu!" (terlalu jualan)
❌ "Hello world!" (terlalu generik)
```

### Latihan Tambahan — Generate dengan AI
```
Setelah brand guideline ditulis, buat visual:
1. Logo (prompt di Canva/Bing sesuai deskripsi brand)
2. Contoh Instagram post 1 (template promo)
3. Contoh Instagram post 2 (template quotes)
4. Contoh Instagram story 1 (behind the scenes)

Pastikan semua visual konsisten dengan brand guideline!
```

### ✅ Cek Paham
- [ ] Brand guideline memiliki minimal 5 bagian
- [ ] Color palette lengkap dengan HEX/RGB values
- [ ] Typography memiliki hierografi yang jelas
- [ ] Imagery style spesifik (bukan generik)
- [ ] Visual yang dibuat konsisten dengan guideline

---

## 💡 Tips Sukses Desain dengan AI

### Cara Kerja AI Image Generator
```
INPUT PROMPT → AI MEMPROSES → OUTPUT GAMBAR
                    │
        ┌──────────┴──────────┐
        │  Latent Space Model │
        │  (diffusion-based)  │
        │  + Training Data    │
        └──────────┬──────────┘
                   │
              VARIASI HASIL
    (generate lagi = beda hasil)
```

### Tips Prompting untuk Desain
- **Spesifik soal warna** — jangan "warna bagus" tapi "teal #0D9488"
- **Sebutkan style** — "flat illustration", "photorealistic", "watercolor"
- **Tentukan konteks** — "for Instagram", "for business card", "for website"
- **Gunakan referensi** — "like Apple style", "similar to Canva design"
- **Iterasi** — generate beberapa kali, ambil yang terbaik

### Tools Gratis untuk Desain dengan AI
| Tool | Kelebihan | Batasan |
|------|-----------|---------|
| Canva (Magic Design) | Mudah, banyak template | Gratis terbatas |
| Bing Image Creator | Gratis, DALL-E 3 | Queue bisa lama |
| Leonardo.ai | Gratis 150 credit/hari | Kredit terbatas |
| Ideogram | Gratis, bagus untuk teks | Fitur terbatas |
| Photopea | Gratis, seperti Photoshop | Perlu skill manual |

### Kesalahan Umum Desain dengan AI
- ❌ Prompt terlalu pendek/vague → hasil tidak sesuai
- ❌ Tidak mention aspect ratio → gambar salah ukuran
- ❌ Mengharapkan 100% sempurna dari sekali generate
- ❌ Tidak edit hasil AI → terlihat generik
- ❌ Menggunakan AI-generated text dalam gambar (sering typo!)

---

## 🏆 Penilaian Diri

| Latihan | Selesai? | Kualitas (1-5) | Waktu (menit) |
|---------|----------|-----------------|---------------|
| 1. Generate 5 Gambar | ☐ | ___ | ___ |
| 2. Logo dengan AI | ☐ | ___ | ___ |
| 3. Social Media Post | ☐ | ___ | ___ |
| 4. Thumbnail YouTube | ☐ | ___ | ___ |
| 5. Brand Guideline | ☐ | ___ | ___ |

**Refleksi:**
1. Tools AI desain mana yang paling kamu sukai? Kenapa?
2. Bagaimana AI mengubah cara kamu berpikir tentang desain?
3. Apa project desain pertama yang mau kamu buat setelah latihan ini?
4. Skill desain manual mana yang masih perlu kamu pelajari?

---

## 🎯 Misi Tantangan: Konsistensi Brand

Setelah semua latihan selesai, coba tantangan ini:

```
BUAT BRAND CONSISTENCY CHECK:
1. Pilih 1 brand fiktif dari latihan sebelumnya
2. Buat 5 konten berbeda untuk brand tersebut:
   - Instagram post
   - Instagram story
   - YouTube thumbnail
   - Logo variasi (light/dark)
   - Business card design
3. Pastikan semua konten:
   - Warna konsisten
   - Font konsisten
   - Tone & voice konsisten
   - Bisa langsung diunggah ke platform asli
4. Presentasikan brand-mu ke teman/kelas
```

---

> **⬅️ Kembali ke Materi Modul 14** | **🎉 Selamat! Semua latihan selesai!**',
  NULL,
  '{"slug":"14-latihan-desain","type":"exercise"}',
  155,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '14-latihan-desain',
  NULL,
  40,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-14-latihan-desain',
  'offering-ai-complete',
  'cb-ai-14-latihan-desain',
  'Latihan Modul 14: Prompt Challenge Desain Grafis dengan AI',
  '14-latihan-desain',
  155,
  40,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-14b-prompt-generate-image',
  'text',
  'Panduan Lengkap: Menulis Prompt yang Baik untuk AI Image Generation',
  '# 🖼️ Panduan Lengkap: Menulis Prompt yang Baik untuk AI Image Generation

> **Materi AI Course — Modul 14B**
> **Tujuan:** Menguasai teknik menulis prompt yang efektif untuk menghasilkan gambar berkualitas tinggi menggunakan AI image generators.

---

## 📋 Daftar Isi

1. [Anatomy of a Good Image Prompt](#1-anatomy-of-a-good-image-prompt)
2. [Perbandingan Platform](#2-perbandingan-platform-image-generation)
3. [Formula Prompt: STYLE + SUBJECT + CONTEXT](#3-formula-prompt-style--subject--context)
4. [20 Contoh Prompt Image Generation](#4-20-contoh-prompt-image-generation)
5. [Cheat Sheet Style Keywords](#5-cheat-sheet-style-keywords)
6. [Negative Prompts](#6-negative-prompts)
7. [Before/After: Prompt Sederhana vs Prompt Jago](#7-beforeafter-prompt-sederhana-vs-prompt-jago)
8. [Tips Pro](#8-tips-pro)
9. [Latihan](#9-latihan)

---

## 1. 🧬 Anatomy of a Good Image Prompt

Prompt yang baik bukan sekadar satu kalimat, tapi merupakan **kombinasi terstruktur** dari beberapa elemen kunci. Bayangkan prompt seperti resep masakin — setiap bahan berpengaruh terhadap hasil akhir.

### 🔬 Elemen-elemen Prompt

| # | Elemen | Fungsi | Contoh |
|---|--------|--------|--------|
| 1 | **Subject (Subjek)** | Apa yang digambarkan? | `seorang astronaut`, `secangkir kopi`, `logo startup teknologi` |
| 2 | **Style (Gaya)** | Gaya visual/artistik | `watercolor`, `photorealistic`, `anime`, `pixel art` |
| 3 | **Composition (Komposisi)** | Sudut kamera, framing | `close-up`, `wide angle`, `bird''s eye view`, `portrait` |
| 4 | **Lighting (Pencahayaan)** | Mood dan waktu | `golden hour`, `neon glow`, `studio lighting`, `dramatic shadow` |
| 5 | **Color Palette (Palet Warna)** | Tone warna | `warm tones`, `pastel`, `monochrome`, `vibrant colors` |
| 6 | **Details & Modifiers** | Penambahan detail spesifik | `intricate details`, `sharp focus`, `bokeh background` |
| 7 | **Negative Prompt** | Apa yang harus dihindari | `blurry, low quality, deformed, ugly` |

### 🗺️ Diagram: Image Prompt Anatomy

```
┌─────────────────────────────────────────────────────────────────┐
│                    🖼️ IMAGE PROMPT ANATOMY                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  [STYLE]  +  [SUBJECT]  +  [CONTEXT]  +  [DETAILS]             │
│     │           │              │              │                  │
│     ▼           ▼              ▼              ▼                  │
│  "Anime      "a warrior   "in a neon-    "detailed             │
│  art style"   girl"        lit city"      armor,               │
│                                              dramatic           │
│                                              lighting"          │
│                                                                 │
│  ┌──────────────────────────────────────────────────┐          │
│  │  MODIFIERS TAMBAHAN:                             │          │
│  │  • Lighting: golden hour, rim light, soft glow   │          │
│  │  • Color: warm palette, pastel tones, neon       │          │
│  │  • Composition: full body, centered, rule of 3   │          │
│  │  • Quality: 8k, detailed, sharp focus            │          │
│  └──────────────────────────────────────────────────┘          │
│                                                                 │
│  ┌──────────────────────────────────────────────────┐          │
│  │  NEGATIVE PROMPT (opsional):                     │          │
│  │  blurry, low quality, watermark, deformed        │          │
│  └──────────────────────────────────────────────────┘          │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### 💡 Tips Anatomi

- **Mulai dari subjek** → Tentukan dulu apa yang ingin digambar
- **Tambahkan style** → Pilih gaya visual yang sesuai
- **Tentukan komposisi** → Atur angle dan framing
- **Atur pencahayaan** → Ciptakan mood yang tepa
- **Tentukan warna** → Sesuaikan palet dengan tema
- **Tambahkan detail** → Perjelas elemen-elemen spesifik
- **Gunakan negative prompt** → Bersihkan hasil dari artefak

---

## 2. 🌐 Perbandingan Platform Image Generation

### Tabel Perbandingan Lengkap

| Fitur | 🟢 DALL-E 3 | 🟣 Midjourney | 🔵 Stable Diffusion | 🟠 Canva AI | 🔴 Leonardo AI | ⚪ Flux |
|-------|-------------|---------------|---------------------|-------------|----------------|---------|
| **Kekuatan** | Pemahaman teks paling akurat, natural language processing kuat | Estetika paling artistik, komposisi sempurna | Open source, highly customizable, komunitas besar | Mudah digunakan, terintegrasi desain | Game assets & character design | Realism terbaik, prompt adherence tinggi |
| **Kelemahan** | Kurang fleksibel untuk NSFW/edgy, di balik paywall OpenAI | Mahal, butuh Discord, learning curve tinggi | Butuh GPU kuat atau cloud, hasil bervariasi | Fitur AI terbatas vs dedicated tool | Beberapa fitur premium | Masih relatif baru, ekosistem lebih kecil |
| **Best For** | Presentasi, dokumentasi, deskripsi kompleks | Ilustrasi artistik, konsep art, branding | Custom workflow, batch generation, research | Quick social media, non-designer | Game dev, character design | Foto realistis, product shots |
| **Harga** | $20/bulan (ChatGPT Plus) | $10-$60/bulan | Gratis (local), ~$0.02/gambar (cloud) | Gratis + Pro $13/bulan | Gratis + Leonardo Plan $12/bulan | Gratis terbatas, Pro $12/bulan |
| **Akses** | chat.openai.com | discord.com/invite/midjourney | Local: AUTOMATIC1111 / ComfyUI | canva.com | leonardo.ai | fal.ai, replicate.com |
| **Negative Prompt** | ❌ Tidak ada (deskripsikan apa yang tidak diinginkan dalam teks) | ✅ Via `--no` parameter | ✅ Field terpisah | ❌ Tidak ada | ✅ Field terpisah | ✅ Field terpisah |

### 🎯 Rekomendasi Platform per Kebutuhan

| Kebutuhan Anda | Platform Terbaik | Alasan |
|----------------|------------------|--------|
| 📊 Slide presentasi bisnis | DALL-E 3 | Paham deskripsi kompleks, konsisten |
| 🎮 Game assets | Leonardo AI / Stable Diffusion | Spesialis character & game art |
| 📱 Social media cepat | Canva AI | Mudah, langsung desain jadi |
| 🎨 Ilustrasi artistik | Midjourney | Kualitas estetika paling tinggi |
| 📸 Foto realistis | Flux | Realisme terbaik di kelasnya |
| 🔬 Eksperimen / Research | Stable Diffusion | Open source, customizable |

---

## 3. 📐 Formula Prompt: STYLE + SUBJECT + CONTEXT

### Formula Inti

```
[STYLE] of [SUBJECT] in [CONTEXT/SETTING]
```

Formula ini adalah **kerangka dasar** yang bisa dikembangkan. Mulai dari ini, lalu tambahkan elemen lain.

### Variasi Formula

```
Variasi 1: [STYLE] [SUBJECT], [CONTEXT], [LIGHTING], [DETAILS]
Variasi 2: [SUBJECT] [ACTION], [SETTING], [STYLE], [MOOD]
Variasi 3: [COMPOSITION] of [SUBJECT], [STYLE], [COLOR PALETTE]
```

### 🗺️ Diagram Formula Breakdown

```
┌──────────────────────────────────────────────────────────────┐
│                 📐 FORMULA: STYLE + SUBJECT + CONTEXT        │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────────┐  │
│  │  STYLE   │  │ SUBJECT  │  │ CONTEXT  │  │  MODIFIERS │  │
│  │ (Gaya)   │  │ (Subjek) │  │ (Konteks)│  │ (Detail)   │  │
│  ├──────────┤  ├──────────┤  ├──────────┤  ├────────────┤  │
│  │ watercolor│ │ a cat    │  │ sitting  │  │ warm light │  │
│  │ anime    │  │ a logo   │  │ on desk  │  │ soft focus │  │
│  │ 3D render│  │ a city   │  │ at night │  │ 8k quality │  │
│  │ photo    │  │ a woman  │  │ in rain  │  │ detailed   │  │
│  └──────────┘  └──────────┘  └──────────┘  └────────────┘  │
│       │              │              │              │          │
│       └──────────────┴──────────────┴──────────────┘          │
│                          │                                   │
│                          ▼                                   │
│  ┌──────────────────────────────────────────────────────┐   │
│  │  "watercolor of a cat sitting on a desk in warm      │   │
│  │   light, soft focus, 8k quality"                     │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

### 📝 Contoh Penerapan Formula

| # | STYLE | SUBJECT | CONTEXT | Hasil Prompt |
|---|-------|---------|---------|-------------|
| 1 | Digital art | a warrior princess | in an enchanted forest at dawn | "Digital art of a warrior princess in an enchanted forest at dawn, magical particles floating, cinematic lighting" |
| 2 | Minimalist flat design | a tech startup logo | clean background | "Minimalist flat design logo for a tech startup called ''NexGen'', clean white background, blue and white color scheme, vector style" |
| 3 | Photography style | steaming ramen bowl | in a Japanese restaurant | "Professional food photography of a steaming ramen bowl in a Japanese restaurant, shallow depth of field, warm lighting, close-up shot" |
| 4 | Pixel art | a game character | dungeon setting | "16-bit pixel art of a knight character in a dungeon setting, retro game aesthetic, sprite sheet style, dark atmosphere" |
| 5 | Isometric 3D | a cozy home office | warm afternoon light | "Isometric 3D render of a cozy home office with warm afternoon light streaming through window, detailed furniture, soft shadows" |

---

## 4. 🎨 20 Contoh Prompt Image Generation

### 🅰️ Logo & Branding

---

#### Contoh 1: Logo Startup Teknologi Minimalis

**Prompt:**

```
Minimalist logo design for a tech startup called "CloudNest",
abstract cloud shape combined with a bird nest motif,
clean geometric lines, monochromatic blue color palette,
flat design, vector style, white background, professional branding,
no text, scalable design
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Midjourney |
| **Style Keywords** | minimalist, flat design, geometric, vector, clean |
| **Hasil yang Diharapkan** | Logo bersih bentuk abstrak awak + sarang burung, monokrom biru, cocok untuk dicetak dan digital |

---

#### Contoh 2: Logo Cafe Retro

**Prompt:**

```
Retro vintage logo for a coffee shop called "Kopi Tempo Dulu",
illustration of a classic coffee cup with steam swirls,
1950s diner aesthetic, warm brown and cream color palette,
hand-drawn typography style, circular badge design,
rustic charm, high contrast, white background
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau DALL-E 3 |
| **Style Keywords** | retro, vintage, 1950s, hand-drawn, badge, rustic |
| **Hasil yang Diharapkan** | Logo vintage badge dengan cangkir kopi klasik, nuansa coklat krem, estetika era 1950-an |

---

#### Contoh 3: Brand Fitness Modern

**Prompt:**

```
Modern fitness brand logo for "IronWill",
bold geometric mountain peak icon,
sharp angular design, matte black and electric red color scheme,
minimalist sans-serif typography, strong masculine energy,
gym and athletic aesthetic, clean background, vector graphic
```

| Detail | Info |
|--------|------|
| **Platform** | Leonardo AI atau DALL-E 3 |
| **Style Keywords** | modern, bold, geometric, angular, minimalist, strong |
| **Hasil yang Diharapkan** | Logo modern dengan ikon puncak gunung tajam, hitam matte + merah elektrik, energi maskulin kuat |

---

#### Contoh 4: Brand Perhiasan Elegan

**Prompt:**

```
Elegant luxury jewelry brand logo for "Lumière",
delicate diamond sparkle icon with golden crescent moon,
art deco inspired design, gold and white color palette,
sophisticated serif typography, premium feel,
minimalist composition, white background, high-end branding
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney |
| **Style Keywords** | elegant, luxury, art deco, sophisticated, premium, minimalist |
| **Hasil yang Diharapkan** | Logo mewah bergaya Art Deco dengan ikon berlian dan bulan sabit emas, nuansa putih-emas |

---

#### Contoh 5: Brand Pendidikan Anak

**Prompt:**

```
Playful children education brand logo for "KiddoLearn",
cute cartoon owl character wearing graduation cap,
bright cheerful colors: orange, teal, and yellow,
rounded friendly shapes, hand-drawn illustration style,
fun and inviting energy, white background,
simple enough for stickers and app icons
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Canva AI |
| **Style Keywords** | playful, cute, cartoon, cheerful, rounded, hand-drawn, fun |
| **Hasil yang Diharapkan** | Logo lucu dengan karakter burung hantu kartun pakai topi wisuda, warna ceria oranye-teal-kuning |

---

### 🅱️ Social Media

---

#### Contoh 6: Instagram Post Restoran Makanan

**Prompt:**

```
Overhead flat lay food photography of an Indonesian rijsttafel
feasting table, rendang, sate ayam, gado-gado, nasi putih,
served in traditional earthenware plates on a rustic wooden table,
warm natural lighting from left side, steam rising,
shallow depth of field, vibrant food colors,
professional food styling, Instagram-worthy composition, 1:1 ratio
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Flux |
| **Style Keywords** | food photography, flat lay, overhead, warm lighting, rustic, professional |
| **Hasil yang Diharapkan** | Foto makanan Indonesia dari sudut atas, meja kayu rustic, tataan profesional dengan uap mengepul |

---

#### Contoh 7: Twitter/X Header Perusahaan Teknologi

**Prompt:**

```
Wide panoramic header image for a tech company Twitter profile,
futuristic cityscape at twilight with glowing digital network
connections overlay, dark navy blue sky with subtle purple gradient,
clean modern aesthetic, abstract circuit board patterns in background,
professional corporate feel, cinematic lighting, ultra-wide 3:1 ratio
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau DALL-E 3 |
| **Style Keywords** | panoramic, futuristic, twilight, corporate, cinematic, abstract |
| **Hasil yang Diharapkan** | Header panorama kota futuristik saat senja, jaringan digital berpendar, estetika korporat modern |

---

#### Contoh 8: YouTube Thumbnail Tutorial Coding

**Prompt:**

```
YouTube thumbnail for a coding tutorial video titled
"Belajar React.js dalam 30 Menit",
split composition: left side shows a glowing laptop with
colorful code editor on screen, right side has bold space
for text overlay, dark background with blue and green
neon accent lighting, modern tech aesthetic,
eye-catching contrast, 16:9 ratio
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Canva AI |
| **Style Keywords** | split composition, neon, modern, tech aesthetic, eye-catching, contrast |
| **Hasil yang Diharapkan** | Thumbnail terbagi dua: kiri laptop dengan kode berwarna, kanan kosong untuk teks, background gelap dengan aksen neon |

---

#### Contoh 9: LinkedIn Banner Profesional

**Prompt:**

```
Professional LinkedIn banner for a UX designer portfolio,
abstract flowing shapes in soft blue and white gradients,
minimalist geometric pattern, subtle grid overlay,
modern and clean corporate aesthetic,
calm and trustworthy mood, no text, 16:9 ratio,
soft gradient background from light blue to white
```

| Detail | Info |
|--------|------|
| **Platform** | Canva AI atau DALL-E 3 |
| **Style Keywords** | professional, minimalist, geometric, gradient, corporate, clean, calm |
| **Hasil yang Diharapkan** | Banner LinkedIn profesional dengan bentuk abstrak mengalir, gradient biru-lembut ke putih, bersih dan minimalis |

---

#### Contoh 10: TikTok Cover Dance Challenge

**Prompt:**

```
Dynamic TikTok cover image for a viral dance challenge,
silhouette of dancer mid-jump against vibrant gradient
background (hot pink to electric purple), motion blur trails,
energetic and fun atmosphere, retro disco ball reflections,
sticker-style decorative elements, bold dynamic pose,
high energy, vertical 9:16 ratio
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau Leonardo AI |
| **Style Keywords** | dynamic, silhouette, gradient, motion blur, retro, energetic, bold |
| **Hasil yang Diharapkan** | Cover TikTok dinamis dengan siluet penari melompat, gradient pink-ungu, efek blur gerak dan pantulan diskotik |

---

### 🅲️ Ilustrasi & Art

---

#### Contoh 11: Karakter Anime untuk Mascot Kursus

**Prompt:**

```
Anime-style mascot character for an online coding course,
friendly robot assistant with a graduation cap,
large expressive blue eyes, warm smile,
wearing a small hoodie with a code bracket symbol,
chibi proportions, soft cel shading,
pastel color palette with electric blue accents,
clean line art, full body pose, white background,
Studio Ghibli meets modern tech aesthetic
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau Leonardo AI |
| **Style Keywords** | anime, chibi, cel shading, pastel, friendly, clean line art, Studio Ghibli |
| **Hasil yang Diharapkan** | Karakter anime robot ramah dengan topi wisuda, proporsi chibi, hoodie bercoding, palet pastel dengan aksen biru elektrik |

---

#### Contoh 12: Pixel Art Game Asset

**Prompt:**

```
16-bit pixel art sprite sheet of a fantasy wizard character,
front view and side view, classic JRPG style,
purple robe with gold trim, long white beard,
glowing staff with crystal on top, idle animation pose,
dark background with subtle grid,
detailed pixel shading, 32x32 grid, retro game aesthetic
```

| Detail | Info |
|--------|------|
| **Platform** | Stable Diffusion atau Leonardo AI |
| **Style Keywords** | 16-bit, pixel art, sprite sheet, JRPG, retro, grid, classic |
| **Hasil yang Diharapkan** | Sprite sheet pixel art 16-bit karakter penyihir fantasi dengan jubah ungu, tampilan depan dan samping, gaya JRPG klasik |

---

#### Contoh 13: Pemandangan Lanskap Cat Air

**Prompt:**

```
Dreamy watercolor landscape painting of a misty mountain
village at sunrise, terraced rice paddies in foreground,
small wooden houses with thatched roofs, morning fog
rolling through valleys, soft golden light breaking through clouds,
wet-on-wet watercolor technique, paper texture visible,
muted earth tones with warm highlights,
peaceful and serene mood, fine art gallery quality
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau DALL-E 3 |
| **Style Keywords** | watercolor, dreamy, misty, wet-on-wet, paper texture, muted tones, serene |
| **Hasil yang Diharapkan** | Lukisan cat air pemandangan desa pegunungan berkabut saat sunrise, sawah berundak, rumah kayu jerami, cahaya emas lembut |

---

#### Contoh 14: Ruangan 3D Isometrik

**Prompt:**

```
Isometric 3D render of a cozy programmer home office,
desk with dual monitors showing code editor, mechanical keyboard,
RGB lighting under desk, floating shelves with books and plants,
warm desk lamp, cat sleeping on side chair,
detailed miniature style, soft ambient occlusion,
warm color palette with teal accents, clean render,
tilt-shift effect, miniature diorama aesthetic
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau Flux |
| **Style Keywords** | isometric, 3D render, miniature, tilt-shift, ambient occlusion, diorama |
| **Hasil yang Diharapkan** | Render isometrik ruangan kantor rumah programmer yang nyaman, dual monitor, RGB, kucing tidur, estetika diorama miniatur |

---

#### Contoh 15: Kota Cyberpunk

**Prompt:**

```
Cyberpunk cityscape at night, massive holographic billboards
in Japanese and Chinese characters, flying vehicles between
neon-lit skyscrapers, rain-slicked streets reflecting pink
and cyan neon lights, crowded street market at ground level,
fog and steam rising from vents, blade runner aesthetic,
cinematic wide angle shot, moody atmosphere,
8k ultra detailed, volumetric lighting
```

| Detail | Info |
|--------|------|
| **Platform** | Flux atau Midjourney |
| **Style Keywords** | cyberpunk, neon, holographic, Blade Runner, cinematic, volumetric, moody |
| **Hasil yang Diharapkan** | Kota cyberpunk malam hari dengan billboard hologram raksasa, kendaraan terbang, jalan basah memantulkan neon merah muda-sian |

---

### 🅳️ Presentasi & Dokumen

---

#### Contoh 16: Cover Slide Presentasi Bisnis

**Prompt:**

```
Elegant business presentation cover slide background,
abstract geometric shapes in navy blue and gold,
flowing ribbon-like curves connecting floating cubes,
professional corporate aesthetic, subtle grid pattern,
negative space for text placement on right side,
gradient from deep navy to soft grey, premium feel,
modern and sophisticated, 16:9 ratio, 4K quality
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Canva AI |
| **Style Keywords** | elegant, corporate, geometric, gradient, premium, sophisticated, 4K |
| **Hasil yang Diharapkan** | Background cover presentasi bisnis elegan dengan bentuk geometris abstrak navy-gold, ruang negatif untuk teks |

---

#### Contoh 17: Background Infografis

**Prompt:**

```
Seamless infographic background pattern, light grey with
subtle geometric dots and thin line connections,
modern data visualization aesthetic, soft gradient
from white to very light blue, clean and professional,
abstract network nodes subtly visible,
minimal design allowing content overlay, high resolution,
flat design, corporate report style
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Canva AI |
| **Style Keywords** | seamless, pattern, geometric, minimal, flat design, corporate, clean |
| **Hasil yang Diharapkan** | Background infografis seamless dengan pola titik geometris halus, gradient putih-biru muda, desain minimal dan profesional |

---

#### Contoh 18: Desain Sampul Buku

**Prompt:**

```
Book cover design for a science fiction novel titled
"The Last Algorithm",
a lone human figure standing before a massive glowing AI core
in a dark futuristic chamber,
volumetric light beams cutting through darkness,
cinematic composition with title space at top,
color scheme: deep black, electric blue, and white highlights,
thrilling and mysterious atmosphere, award-winning cover design,
professional book industry quality, 2:3 ratio
```

| Detail | Info |
|--------|------|
| **Platform** | Midjourney atau DALL-E 3 |
| **Style Keywords** | cinematic, volumetric, thriller, mysterious, award-winning, dark, dramatic |
| **Hasil yang Diharapkan** | Sampul novel sci-fi dengan figur manusia tunggal di depan inti AI bersinar, ruang gelap futuristik, komposisi sinematik |

---

#### Contoh 19: Desain Border Sertifikat

**Prompt:**

```
Elegant certificate border design template,
intricate gold filigree ornament frame on white background,
classical floral scrollwork corners, thin double border lines,
space for text in center, formal and prestigious look,
symmetrical design, Renaissance-inspired decorative elements,
high contrast gold on white, vector-clean edges,
professional award certificate style
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Leonardo AI |
| **Style Keywords** | elegant, filigree, classical, symmetrical, Renaissance, formal, prestigious |
| **Hasil yang Diharapkan** | Template border sertifikat dengan ornamen filigree emas, sudut floral scrollwork, desain simetris bergaya Renaissance |

---

#### Contoh 20: Ilustrasi Header Laporan

**Prompt:**

```
Professional header illustration for a technology company
annual report, abstract visualization of data flowing
like rivers through a stylized landscape,
soft gradient sky from dawn orange to corporate blue,
modern flat illustration style with subtle gradients,
clean and corporate, trending on Behance,
wide panoramic format, suitable for A4 landscape print
```

| Detail | Info |
|--------|------|
| **Platform** | DALL-E 3 atau Midjourney |
| **Style Keywords** | professional, abstract, flat illustration, gradient, panoramic, Behance, corporate |
| **Hasil yang Diharapkan** | Ilustrasi header laporan tahunan dengan visualisasi abstrak data mengalir seperti sungai, gradient langit oranye-biru |

---

## 5. 🎯 Cheat Sheet Style Keywords

### 📸 Photography Styles

| Keyword | Efek | Contoh Penggunaan |
|---------|------|-------------------|
| `bokeh` | Background blur dengan titik-titik cahaya | Portrait photography, product shots |
| `golden hour` | Cahaya hangat keemasan (sunrise/sunset) | Landscape, lifestyle photos |
| `studio lighting` | Pencahayaan terkontrol, bayangan bersih | Product photography, portraits |
| `macro photography` | Detail sangat close-up | Nature, texture, jewelry |
| `long exposure` | Efek blur gerak, air seperti sutera | Night cityscapes, waterfalls |
| `aerial/drone shot` | Sudut pandang dari atas | Landscape, architecture |
| `flat lay` | Sudut pandang tepat dari atas (90°) | Food, fashion, product |
| `shallow depth of field` | Subjek tajam, background blur | Portraits, product focus |
| `HDR` | High Dynamic Range, detail ekstrem | Landscape, architecture |
| `film grain` | Efek butiran film analog | Vintage, editorial photography |

### 🎨 Art Styles

| Keyword | Efek | Contoh Penggunaan |
|---------|------|-------------------|
| `watercolor` | Teknik cat air, transparan, soft edges | Illustration, landscape, portraits |
| `oil painting` | Tekstur kuas tebal, warna kaya | Classic art, portraits, landscapes |
| `pixel art` | Blok piksel retro | Game assets, icons, nostalgic |
| `line art` | Garis bersih tanpa warna | Coloring books, minimalist design |
| `stipple/crosshatch` | Teknik titik atau silang | Editorial, vintage illustration |
| `pop art` | Warna terang, kontras tinggi | Poster, merchandise, branding |
| `art nouveau` | Garis organik, dekoratif | Poster, packaging, art print |
| `impressionist` | Coretan kuas kasar, cahaya | Landscape, artistic interpretation |
| `surrealism` | Fantastis, dreamlike | Concept art, creative projects |
| `ukiyo-e` | Gaya cetak kayu Jepang | Illustration, decorative art |

### 🖥️ Render & 3D Styles

| Keyword | Efek | Contoh Penggunaan |
|---------|------|-------------------|
| `isometric` | Sudut 30°, biasa untuk maps & diorama | Game design, infographics |
| `3D render` | Visualisasi tiga dimensi realistis | Product mockup, architectural |
| `clay render` | Seperti model tanah liat | Product visualization, character |
| `low poly` | Geometris sederhana, segitiga | Game art, stylized illustration |
| `voxel art` | Blok 3D seperti Minecraft | Game art, creative illustration |
| `wireframe` | Rangka 3D tanpa surface | Technical, futuristic UI |
| `subsurface scattering` | Cahaya menembus material | Organic material, skin, food |
| `ray tracing` | Refleksi dan bayangan akurat | Architectural visualization |
| `tilt-shift` | Efek miniatur/diorama | Cityscape, landscape, toy-like |
| `photogrammetry` | 3D scan realistis | Texture, organic objects |

### 😊 Mood & Atmosphere

| Keyword | Efek | Contoh Penggunaan |
|---------|------|-------------------|
| `ethereal` | Anggun, halus, seperti mimpi | Fantasy, spiritual, elegant |
| `moody` | Gelap, dramatis, atmosferik | Editorial, thriller, noir |
| `vibrant` | Warna hidup, penuh energi | Social media, advertisement |
| `minimal` | Bersih, banyak ruang negatif | Branding, corporate, modern |
| `warm` | Nuansa kuning-oranye | Cozy scenes, food, lifestyle |
| `cool` | Nuansa biru-hijau | Tech, futuristic, medical |
| `mysterious` | Gelap dengan pencahayaan selektif | Fantasy, horror, thriller |
| `whimsical` | Lucu, fantastis, ringan | Children''s books, fairy tales |
| `gritty` | Kasar, realistis, urban | Street photography, documentary |
| `serene` | Tenang, damai, terang | Wellness, nature, meditation |

### ⬆️ Quality Boosters

| Keyword | Efek |
|---------|------|
| `8k`, `ultra HD` | Resolusi tinggi, detail tajam |
| `highly detailed` | Menambah banyak detail kecil |
| `professional` | Hasil seperti buatan profesional |
| `award-winning` | Gaya penghargaan, kualitas atas |
| `trending on ArtStation` | Gaya populer di komunitas artist |
| `sharp focus` | Semua elemen fokus tajam |
| `intricate` | Detail rumit dan kompleks |
| `masterpiece` | Kualitas masterpiece |
| `best quality` | Kualitas terbaik dari model |
| `unreal engine 5` | Realisme render game engine |
| `Canon EOS R5` | Gaya kamera DSLR profesional |
| `studio quality` | Kualitas studio profesional |

---

## 6. 🚫 Negative Prompts

### Apa itu Negative Prompt?

Negative prompt adalah **instruksi yang memberitahu AI apa yang TIDAK boleh ada** dalam gambar yang dihasilkan. Sangat berguna untuk membersihkan artefak dan mengontrol kualitas.

### ⚠️ Catatan Penting per Platform

| Platform | Negative Prompt? | Cara Menggunakan |
|----------|-----------------|-------------------|
| **Stable Diffusion** | ✅ Ya | Field "Negative Prompt" terpisah di UI |
| **Midjourney** | ✅ Partly | Gunakan parameter `--no` (contoh: `--no blur, text`) |
| **DALL-E 3** | ❌ Tidak ada | Jelaskan dalam prompt utama apa yang tidak diinginkan |
| **Leonardo AI** | ✅ Ya | Field terpisah di UI |
| **Flux** | ✅ Ya | Field terpisah di API/UI |

### 🔧 Negative Prompt Umum untuk Hasil Bersih

```
blurry, low quality, low resolution, watermark, text, logo,
signature, jpeg artifacts, compression artifacts, ugly,
deformed, disfigured, bad anatomy, extra limbs,
missing limbs, floating limbs, mutated hands, poorly drawn hands,
poorly drawn face, mutation, cropped, out of frame,
worst quality, normal quality, oversaturated,
underexposed, overexposed, noise, grain
```

### 📋 Tabel: Masalah → Negative Prompt Fix

| Masalah yang Muncul | Negative Prompt Fix |
|---------------------|---------------------|
| 👤 Wajah cacat/aneh | `bad anatomy, deformed face, poorly drawn face, ugly, mutation` |
| 🖐️ Tangan berlebih/anomali | `extra fingers, mutated hands, poorly drawn hands, too many fingers` |
| 📝 Teks/acak-acakan di gambar | `text, watermark, logo, signature, writing, letters` |
| 📐 Komposisi buruk/terpotong | `cropped, out of frame, poorly composed, off-center` |
| 🔍 Buram/tidak fokus | `blurry, soft focus, motion blur, out of focus, noise` |
| 🎨 Kualitas rendah | `low quality, low resolution, jpeg artifacts, worst quality` |
| 👗 Pakaian tidak wajar | `bad clothing, poorly drawn clothes, mismatched clothes` |
| 🌈 Warna terlalu饱和 | `oversaturated, neon colors, garish, clashing colors` |
| 🏗️ Struktur tidak masuk akal | `floating objects, impossible architecture, gravity defying` |
| 🖼️ Gaya tidak konsisten | `mixed styles, inconsistent style, collage` |

---

## 7. 🔄 Before/After: Prompt Sederhana vs Prompt Jago

### Contoh 1: Pemandangan Alam

**❌ Bad Prompt:**
```
A beautiful landscape
```
> **Hasil:** Pemandangan generik, tanpa karakter unik, komposisi acak, warna membosankan.

**✅ Good Prompt:**
```
Breathtaking mountain landscape at golden hour, alpine lake
in foreground perfectly reflecting snow-capped peaks,
wildflowers in the meadow, dramatic clouds with god rays
breaking through, landscape photography, shot on Canon EOS R5,
f/11, wide angle lens, vibrant yet natural colors,
award-winning National Geographic style
```
> **Hasil:** Pemandangan alpen spektakuler danau cermin, bunga liar, cahaya Tuhan menembus awan. Kualitas majalah National Geographic.

**🔧 Yang berubah:** Ditambahkan lokasi spesifik (alpine), waktu (golden hour), komposisi (danau di foreground), detail (wildflowers, god rays), style reference (National Geographic), technical specs (Canon EOS R5, f/11).

---

### Contoh 2: Potret Manusia

**❌ Bad Prompt:**
```
A woman smiling
```
> **Hasil:** Wajah bisa cacat, latar belakang acak, pencahayaan tidak konsisten, terlihat tidak natural.

**✅ Good Prompt:**
```
Candid portrait of a young Southeast Asian woman in her 20s,
genuine warm smile, sitting in a cozy cafe by the window,
golden hour sunlight streaming through creating soft rim light on hair,
shallow depth of field with beautiful bokeh background,
wearing casual linen shirt, holding a coffee cup,
natural skin texture, editorial photography style,
warm color palette, shot on 85mm f/1.4 lens
```
> **Hasil:** Potret candid natural perempuan Asia Tenggara, senyum hangat, cahaya golden hour dari jendela, bokeh cantik, editorial kualitas tinggi.

**🔧 Yang berubah:** Ditambahkan demografi (Southeast Asian, 20s), lokasi (cafe by window), pencahayaan spesifik (rim light), teknis kamera (85mm f/1.4), pakaian, props (coffee cup), dan style reference (editorial photography).

---

### Contoh 3: Logo Desain

**❌ Bad Prompt:**
```
A coffee logo
```
> **Hasil:** Logo generik, tidak menonjol, font acak, komposisi tidak terarah.

**✅ Good Prompt:**
```
Premium handcrafted coffee brand logo for "Kopi Archipelago",
featuring a minimalist anchor intertwined with coffee beans,
navy blue and copper color scheme, clean negative space design,
inspired by maritime Indonesian heritage, vector style,
professional brand identity, scalable for business cards
and signage, centered composition on pure white background
```
> **Hasil:** Logo premium brand kopi dengan jangkar minimalis yang terjalin dengan biji kopi, scheme biru navy-tembaga, inspirasi maritim Indonesia.

**🔧 Yang berubah:** Ditambahkan brand name, elemen spesifik (anchor + coffee beans), warna (navy-copper), inspirasi (maritime heritage), format (vector, scalable), dan context penggunaan.

---

### Contoh 4: Karakter Fantasi

**❌ Bad Prompt:**
```
A fantasy character
```
> **Hasil:** Karakter tidak jelas, style bercampur, detail minim, pose tidak dinamis.

**✅ Good Prompt:**
```
Epic fantasy elven ranger character, detailed full body portrait,
silver-white flowing hair with braided sections,
ornate forest-green leather armor with gold engravings,
twin curved elven swords on back, emerald green eyes,
standing in an ancient magical forest with fireflies,
mystical fog at ground level, volumetric god rays,
dynamic contrapposto pose, concept art style,
inspired by Greg Rutkowski and ArtStation trending,
8k ultra detailed, dramatic lighting from above
```
> **Hasil:** Karakter elven ranger epik dengan armor kulit hijau hutan berukir emas, rambut perak putih terurai, pedang kembar, di hutan ajaib kuno dengan kunang-kunang.

**🔧 Yang berubah:** Race spesifik (elven), profesi (ranger), armor detail (forest-green leather, gold engravings), weapons, setting (ancient magical forest), mood (fireflies, mystical fog), style reference (Greg Rutkowski), composition (dynamic contrapposto).

---

### Contoh 5: Sajian Makanan

**❌ Bad Prompt:**
```
Delicious food
```
> **Hasil:** Makanan tidak jelas, pencahayaan rata, tidak menggugah selera, komposisi acak.

**✅ Good Prompt:**
```
Mouth-watering professional food photography of a stack of
thick American-style pancakes topped with a melting knob of
butter and maple syrup cascading down the sides, fresh
blueberries and strawberries scattered on top, served on a
ceramic plate with a linen napkin, overhead 45-degree angle,
steam rising, natural window light from left,
dark moody background with wooden table texture,
shallow depth of field, food magazine editorial style,
warm tones, appetizing and inviting
```
> **Hasil:** Foto profesional pancake Amerika tebal dengan mentega meleleh, sirup maple mengalir, blueberry segar, sudut 45°, uap mengepul, gaya editorial majalah makanan.

**🔧 Yang berubah:** Jenis makanan spesifik (American-style pancakes), topping detail, props (ceramic plate, linen napkin), angle spesifik (45-degree), lighting direction (window from left), mood (dark moody), style reference (food magazine editorial).

---

## 8. 🚀 Tips Pro

### 🔄 1. Iterasi: Generate → Refine → Generate Again

```
Ronde 1: Prompt dasar → Lihat hasil
     ↓
Ronde 2: Tambah detail spesifik → Hasil lebih baik
     ↓
Ronde 3: Fine-tune warna/lighting → Hasil hampir sempurna
     ↓
Ronde 4: Negatif prompt untuk bersihkan → Perfect!
```

> **Kunci:** Tidak ada prompt yang sempurna di percobaan pertama. Berharap 3-5 iterasi untuk hasil optimal.

### 🎨 2. Gunakan Referensi: ''Gaya seperti [Artist/Film]''

| Minta Gaya | Tambahkan ke Prompt |
|------------|---------------------|
| Gaya Makoto Shinkai | `"in the style of Makoto Shinkai anime"` |
| Gaya Wes Anderson | `"symmetrical composition, pastel color palette, Wes Anderson aesthetic"` |
| Gaya Blade Runner | `"cyberpunk atmosphere, neon noir, Blade Runner inspired"` |
| Gaya Studio Ghibli | `"Studio Ghibli style, soft cel shading, whimsical"` |
| Gaya Pixar | `"Pixar 3D render style, subsurface scattering, friendly character design"` |
| Gaya National Geographic | `"National Geographic photography, natural lighting, documentary style"` |

### 🎲 3. Seed Control untuk Konsistensi

- **Midjourney:** Gunakan `--seed [angka]` untuk konsistensi antar gambar
- **Stable Diffusion:** Set seed value di interface untuk mereproduksi hasil
- **Tujuan:** Membuat seri gambar dengan style konsisten untuk branding

```
Contoh di Midjourney:
A cozy coffee shop interior, warm lighting --seed 42
A cozy coffee shop interior, warm lighting --seed 42 --ar 16:9
A cozy coffee shop interior, warm lighting --seed 42 --zoom 2
```

### 📦 4. Batch Generation untuk Variasi

Buat banyak variasi sekaligus, lalu pilih yang terbaik:

| Platform | Cara Batch | Jumlah Default |
|----------|-----------|----------------|
| Midjourney | Bot auto-generate 4 | 4 gambar/run |
| DALL-E 3 | Minta 4 variasi dalam prompt | 1 per request |
| Stable Diffusion | Set batch_count > 1 | Bebas (tergantung GPU) |
| Leonardo AI | Generate > 4 di settings | Bebas |
| Flux | API batch parameter | Via API call |

**Tips batch:**
- Buat prompt yang sama 4-5 kali → pilih yang terbaik
- Variasikan satu elemen tiap batch (warna, angle, style)
- Simpan seed yang menghasilkan hasil terbaik

### 🖌️ 5. Inpainting untuk Memperbaiki Area Tertentu

Inpainting memungkinkan Anda **mengedit bagian tertentu** dari gambar tanpa mengubah seluruh gambar:

| Kebutuhan | Contoh Penggunaan Inpainting |
|-----------|------------------------------|
| 🔧 Fix tangan cacat | Gambar ulang area tangan saja |
| 🎨 Ganti warna objek | Ganti warna baju dari merah ke biru |
| ➕ Tambah elemen | Tambahkan objek ke background |
| 🗑️ Hapus objek | Hapus watermark atau objek tidak diinginkan |
| 🔍 Perbaiki detail | Perjelas wajah yang kurang tajam |

**Cara kerja:**
1. Generate gambar utama
2. Mask (tandai) area yang ingin diperbaiki
3. Tulis prompt spesifik untuk area tersebut
4. AI hanya mengubah area yang di-mask

---

## 9. 📝 Latihan

### Challenge 1: Logo + Social Media Kit untuk Brand Fiktif

**Tugas:** Buat identitas visual lengkap untuk brand fiktif bernama **"NusantaraCode"** — platform belajar coding untuk anak muda Indonesia.

**Yang harus dibuat:**
1. Logo utama (minimalis, bisa untuk profil social media)
2. Instagram post template (1080x1080)
3. Twitter/X header (1500x500)
4. YouTube thumbnail template (1280x720)
5. LinkedIn banner (1584x396)

**Tips:**
- Tentukan brand personality dulu (apa yang ingin dirasakan?)
- Konsisten warna dan style di semua elemen
- Buat minimal 3 variasi per elemen, pilih yang terbaik

**Contoh prompt untuk logo:**
```
Modern tech education brand logo for "NusantaraCode",
combining a stylized code bracket < / > with a batik pattern element,
vibrant teal and orange color scheme, youthful and energetic,
flat design vector style, white background, professional branding
```

---

### Challenge 2: Ilustrasi untuk Modul Presentasi

**Tugas:** Buat **5 ilustrasi** untuk modul presentasi tentang "Masa Depan AI di Indonesia".

**Yang harus dibuat:**
1. Cover slide ilustrasi
2. Ilustrasi "AI dalam Pendidikan"
3. Ilustrasi "AI dalam Kesehatan"
4. Ilustrasi "AI dalam Pertanian"
5. Ilustrasi "AI dalam Transportasi"

**Tips:**
- Gunakan style yang konsisten di semua 5 ilustrasi
- Pertimbangkan audience: profesional bisnis Indonesia
- Gunakan formula STYLE + SUBJECT + CONTEXT
- Tambahkan elemen khas Indonesia (batik, wayang, komodo, dll.)

**Contoh prompt untuk cover:**
```
Futuristic illustration of Indonesia''s digital landscape,
traditional batik patterns transforming into circuit board traces,
modern Jakarta skyline with AI neural network overlay,
warm tropical color palette with tech blue accents,
corporate presentation style, professional and inspiring,
wide 16:9 format, clean composition with space for text
```

---

### Challenge 3: Thumbnail YouTube yang Menarik

**Tugas:** Buat **thumbnail YouTube** untuk video berjudul **"Saya Belajar AI Selama 30 Hari — Ini Hasilnya!"**

**Yang harus dibuat:**
- 3 variasi thumbnail dengan pendekatan berbeda:
  - **Variasi A:** Fokus pada emosi (before/after transformation)
  - **Variasi B:** Fokus pada konten (AI-generated images showcase)
  - **Variasi C:** Fokus pada challenge (kalender 30 hari visual)

**Tips:**
- Thumbnail harus terlihat jelas di ukuran kecil (HP)
- Gunakan warna kontras tinggi
- Tinggalkan ruang untuk teks overlay
- Buat thumbnail memancing rasa ingin tahu (curiosity gap)

**Contoh prompt untuk Variasi A:**
```
YouTube thumbnail split composition, left side shows a confused
person looking at a blank computer screen (desaturated colors),
right side shows the same person amazed at stunning AI-generated
artwork on screen (vibrant saturated colors),
dramatic lighting contrast, transformation concept,
eye-catching before and after, 16:9 ratio,
bold dynamic layout, dark background with highlight accents
```

---

## 📚 Ringkasan Cepat

### Checklist Menulis Prompt yang Baik

- [ ] ✅ **Subjek** jelas dan spesifik
- [ ] ✅ **Style** ditentukan (anime, photo, watercolor, dll.)
- [ ] ✅ **Komposisi** diatur (angle, framing, ratio)
- [ ] ✅ **Pencahayaan** ditambahkan
- [ ] ✅ **Warna/Warna palette** didefinisikan
- [ ] ✅ **Detail & modifiers** ditambahkan untuk kualitas
- [ ] ✅ **Negative prompt** digunakan untuk bersihkan hasil
- [ ] ✅ **Iterasi** dilakukan minimal 3 kali
- [ ] ✅ **Platform** yang tepat dipilih untuk kebutuhan

### Urutan Kerja Terbaik

```
1. 🎯 Tentukan tujuan gambar (untuk apa?)
2. 📝 Tulis prompt pertama dengan formula dasar
3. 🔄 Generate dan evaluasi hasil
4. ✏️ Refine prompt (tambah/ubah detail)
5. 🚫 Tambah negative prompt untuk perbaiki masalah
6. 🎲 Generate beberapa variasi, pilih terbaik
7. 🖌️ Gunakan inpainting untuk fine-tuning
8. ✅ Export dalam resolusi yang dibutuhkan
```

---

> **📅 Materi AI Course — Modul 14B**
> **🏆 Menguasai prompt image generation = Skill masa depan yang sangat bernilai!**',
  NULL,
  '{"slug":"14b-prompt-generate-image","type":"guide"}',
  160,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '14b-prompt-generate-image',
  NULL,
  40,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-14b-prompt-generate-image',
  'offering-ai-complete',
  'cb-ai-14b-prompt-generate-image',
  'Panduan Lengkap: Menulis Prompt yang Baik untuk AI Image Generation',
  '14b-prompt-generate-image',
  160,
  40,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-15-ai-untuk-data-science',
  'text',
  'Modul 15: AI untuk Data Science',
  '# 📊 Modul 15: AI untuk Data Science

> Pelajari cara memanfaatkan AI untuk analisis data, visualisasi, dan machine learning — tanpa harus jago coding!

## 🎯 Tujuan Pembelajaran

Setelah modul ini, Anda akan bisa:
- Menggunakan AI (ChatGPT, Copilot) untuk menulis kode analisis data
- Membersihkan dan memproses data dengan bantuan AI
- Membuat visualisasi data yang menarik
- Memahami dasar machine learning dengan bantuan AI
- Membuat dashboard data sederhana

## 📌 Mengapa Data Science + AI?

Data Science adalah salah satu bidang yang **paling terdampak** oleh AI. Sebelum AI, analis data harus:
- Menulis kode Python/R dari nol
- Membaca dokumentasi library yang panjang
- Trial and error untuk visualisasi

**Sekarang dengan AI**: Anda bisa meminta AI menulis kode analisis, memperbaiki bug, dan menjelaskan hasilnya dalam bahasa manusia.

> 💡 **Insight**: ChatGPT Code Interpreter (Advanced Data Analysis) bisa menganalisis file CSV/Excel langsung tanpa coding!

### 🔄 Data Science Workflow

```
┌───────────────────────────────────────────────────────────────┐
│              DATA SCIENCE PIPELINE                            │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  📥 COLLECT ──→ 🧹 CLEAN ──→ 📊 ANALYZE ──→ 📈 VISUALIZE    │
│       │                                            │          │
│       │            ┌───────────────────┐           │          │
│       │            │   📝 REPORT        │←──────────┘          │
│       │            └───────────────────┘                      │
│       │                    │                                  │
│       │                    ↓                                  │
│       │            ┌───────────────────┐                      │
│       │            │ 🤖 AI ASSISTED?   │                      │
│       │            │  Ya! 80% faster   │                      │
│       │            └───────────────────┘                      │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> ⚡ **Setiap langkah bisa dipermudah dengan AI** — dari mengumpulkan data hingga membuat laporan!

## 🔧 Tools yang Digunakan

### 🐍 Python Data Stack

```
┌───────────────────────────────────────────────────────────┐
│              🐍 PYTHON DATA SCIENCE STACK                 │
├───────────────────────────────────────────────────────────┤
│                                                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐      │
│  │  📦 pandas   │  │  🔢 numpy    │  │ 📊 matplotlib│     │
│  │  Data Frame  │  │  Angka &    │  │  Chart &    │      │
│  │  Manipulation│  │  Komputasi  │  │  Grafik     │      │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘      │
│         │                │                │               │
│         └────────────────┼────────────────┘               │
│                          │                                │
│                    ┌─────┴─────┐                          │
│                    │  🌊 seaborn│                          │
│                    │  Statistical│                         │
│                    │  Visualization│                       │
│                    └─────┬─────┘                          │
│                          │                                │
│                    ┌─────┴─────┐                          │
│                    │ 🤖 scikit-learn│                     │
│                    │  Machine Learning│                    │
│                    └───────────┘                          │
│                                                           │
└───────────────────────────────────────────────────────────┘
```

| Tool | Fungsi | Gratis? |
|---|---|---|
| Google Colab | Python notebook online | ✅ Ya |
| ChatGPT Code Interpreter | Analisis data dengan AI | ✅ Freemium |
| Julius AI | AI data analyst | ✅ Freemium |
| pandas | Library data manipulation Python | ✅ Ya |
| matplotlib/seaborn | Visualisasi data Python | ✅ Ya |
| scikit-learn | Machine learning Python | ✅ Ya |

## 📖 Bagian 1: Analisis Data dengan AI

### 1.1 Setup Google Colab

Google Colab adalah notebook Python online yang **gratis** — cocok untuk mulai belajar data science.

```
1. Buka colab.research.google.com
2. Login dengan akun Google
3. Klik "New notebook"
4. Siap digunakan!
```

### 1.2 Import Library & Load Data

**Prompt untuk AI:**
```
Buatkan kode Python di Google Colab untuk:
1. Import pandas
2. Baca file CSV bernama "data_penjualan.csv"
5. Tampilkan 5 baris pertama
6. Tampilkan info dataset (tipe data, null values)
```

**Kode yang dihasilkan AI:**
```python
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

# Load data
df = pd.read_csv("data_penjualan.csv")

# Tampilkan 5 baris pertama
print("=== 5 Baris Pertama ===")
print(df.head())

# Info dataset
print("\n=== Info Dataset ===")
print(df.info())

# Statistik deskriptif
print("\n=== Statistik Deskriptif ===")
print(df.describe())
```

### 1.3 Eksplorasi Data (EDA)

**Prompt untuk AI:**
```
Analisis dataset penjualan ini. Berikan saya:
1. Jumlah baris dan kolom
2. Kolom dengan missing value terbanyak
3. Distribusi data numerik
4. Insight bisnis dari data
```

**Prompt untuk menemukan pola:**
```
Buatkan kode untuk mencari:
1. 5 produk terlaris
2. Bulan dengan penjualan tertinggi
3. Korelasi antar kolom numerik
4. Outlier pada data penjualan
```

## 📖 Bagian 2: Data Cleaning dengan AI

Data cleaning (pembersihan data) adalah langkah kritis — dan AI sangat membantu di sini.

### 2.1 Identifikasi Masalah Data

**Prompt untuk AI:**
```
Dataset saya punya masalah berikut:
- Kolom "harga" ada yang bertipe string (ada simbol Rp)
- Kolom "tanggal" formatnya tidak konsisten
- Ada duplikat data
- Missing value di kolom "kategori"

Buatkan kode Python untuk membersihkan semua masalah ini.
```

**Kode hasil AI:**
```python
# Bersihkan kolom harga
df[''harga''] = df[''harga''].str.replace(''Rp'', '''').str.replace(''.'', '''').str.replace('','', ''.'')
df[''harga''] = pd.to_numeric(df[''harga''], errors=''coerce'')

# Standarisasi format tanggal
df[''tanggal''] = pd.to_datetime(df[''tanggal''], infer_datetime_format=True, errors=''coerce'')

# Hapus duplikat
print(f"Sebelum: {len(df)} baris")
df = df.drop_duplicates()
print(f"Sesudah: {len(df)} baris")

# Isi missing value
df[''kategori''].fillna(''Lainnya'', inplace=True)

# Cek hasil
print(f"Missing values setelah cleaning:")
print(df.isnull().sum())
```

### 2.2 Tips Data Cleaning

| Masalah | Solusi AI | Contoh Prompt |
|---|---|---|
| Tipe data salah | Konversi otomatis | "Konversi kolom X ke tipe data Y" |
| Missing value | Imputasi | "Isi missing value dengan median/rata-rata" |
| Duplikat | Hapus | "Hapus baris duplikat, pertahankan yang pertama" |
| Format tidak konsisten | Standarisasi | "Standarisasi format email/telepon" |
| Outlier | Deteksi & handle | "Deteksi outlier dengan IQR, beri opsi handle" |

## 📖 Bagian 3: Visualisasi Data dengan AI

### 3.1 Membuat Chart dengan Prompt

**Prompt untuk bar chart:**
```
Buatkan kode matplotlib/seaborn untuk membuat:
1. Bar chart top 10 produk terlaris
2. Line chart tren penjualan per bulan
3. Pie chart distribusi kategori
4. Heatmap korelasi antar variabel

Gunakan style yang modern dan warna yang menarik.
```

**Kode hasil AI:**
```python
# Set style
plt.style.use(''seaborn-v0_8'')
sns.set_palette("husl")

# 1. Bar chart top 10 produk
fig, axes = plt.subplots(2, 2, figsize=(14, 10))

top_products = df.groupby(''produk'')[''total_penjualan''].sum().nlargest(10)
axes[0, 0].barh(top_products.index, top_products.values, color=sns.color_palette("viridis", 10))
axes[0, 0].set_title(''Top 10 Produk Terlaris'', fontsize=14, fontweight=''bold'')
axes[0, 0].set_xlabel(''Total Penjualan (Rp)'')

# 2. Line chart tren bulanan
monthly = df.groupby(df[''tanggal''].dt.to_period(''M''))[''total_penjualan''].sum()
axes[0, 1].plot(monthly.index.astype(str), monthly.values, marker=''o'', linewidth=2)
axes[0, 1].set_title(''Tren Penjualan per Bulan'', fontsize=14, fontweight=''bold'')
axes[0, 1].tick_params(axis=''x'', rotation=45)

# 3. Pie chart kategori
kategori = df[''kategori''].value_counts()
axes[1, 0].pie(kategori, labels=kategori.index, autopct=''%1.1f%%'', startangle=90)
axes[1, 0].set_title(''Distribusi Kategori'', fontsize=14, fontweight=''bold'')

# 4. Heatmap korelasi
numeric_df = df.select_dtypes(include=''number'')
sns.heatmap(numeric_df.corr(), annot=True, cmap=''coolwarm'', center=0, ax=axes[1, 1])
axes[1, 1].set_title(''Korelasi Variabel'', fontsize=14, fontweight=''bold'')

plt.tight_layout()
plt.savefig(''dashboard_penjualan.png'', dpi=150, bbox_inches=''tight'')
plt.show()
```

### 3.2 Prompt untuk Visualisasi Spesifik

| Kebutuhan | Prompt yang Efektif |
|---|---|
| Membandingkan data | "Buatkan grouped bar chart untuk membandingkan A vs B per kategori" |
| Melihat distribusi | "Buatkan histogram + KDE plot untuk kolom X, tambahkan mean & median line" |
| Melihat tren | "Line chart dengan trendline dan area shading untuk visualisasi yang jelas" |
| Komposisi | "Stacked bar chart atau treemap untuk menunjukkan komposisi data" |
| Korelasi | "Scatter plot dengan regression line, warna berdasarkan kategori" |

## 📖 Bagian 4: Statistical Analysis dengan AI

### 4.1 Analisis Statistik Dasar

**Prompt untuk AI:**
```
Lakukan analisis statistik untuk dataset ini:
1. Uji normalitas (Shapiro-Wilk)
2. Korelasi Pearson antar variabel numerik
3. Uji t-test untuk membandingkan dua grup
4. ANOVA untuk membandingkan lebih dari dua grup
5. Regresi linier sederhana

Jelaskan arti dari setiap hasil dalam bahasa sederhana.
```

**Kode hasil AI:**
```python
from scipy import stats
import numpy as np

# 1. Uji Normalitas
stat, p_value = stats.shapiro(df[''harga''].dropna())
print(f"Shapiro-Wilk Test: stat={stat:.4f}, p={p_value:.4f}")
print(f"  -> Data {''Normal'' if p_value > 0.05 else ''Tidak Normal''} (α=0.05)")

# 2. Korelasi Pearson
corr_matrix = numeric_df.corr(method=''pearson'')
print("\n=== Korelasi Pearson ===")
print(corr_matrix)

# 3. Uji t-test
grup_a = df[df[''kategori''] == ''Elektronik''][''harga'']
grup_b = df[df[''kategori''] == ''Fashion''][''harga'']
t_stat, p_val = stats.ttest_ind(grup_a.dropna(), grup_b.dropna())
print(f"\nt-test: t={t_stat:.4f}, p={p_val:.4f}")
print(f"  -> Perbedaan {''signifikan'' if p_val < 0.05 else ''tidak signifikan''}")

# 4. Regresi Linier
from sklearn.linear_model import LinearRegression
X = df[[''quantity'']].dropna()
y = df.loc[X.index, ''total_penjualan'']
model = LinearRegression().fit(X, y)
print(f"\nRegresi: y = {model.coef_[0]:.2f}x + {model.intercept_:.2f}")
print(f"R² Score: {model.score(X, y):.4f}")
```

### 4.2 Memahami Hasil Analisis

**Prompt untuk menjelaskan hasil:**
```
Berikut hasil analisis statistik saya:
[paste hasil kode di atas]

Tolong jelaskan dalam bahasa sederhana:
1. Apa arti p-value ini?
2. Apakah korelasi ini kuat atau lemah?
3. Apa rekomendasi bisnis dari hasil ini?
```

## 📖 Bagian 5: Machine Learning Basics dengan AI

### 🤖 ML Pipeline

```
┌───────────────────────────────────────────────────────────────┐
│                 MACHINE LEARNING PIPELINE                     │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  📥 DATA ──→ 🔧 FEATURE ──→ 🏋️ TRAIN ──→ 📏 EVALUATE        │
│     │        ENGINEERING      MODEL        MODEL             │
│     │            │               │             │             │
│     ↓            ↓               ↓             ↓             │
│  ┌──────┐   ┌──────┐       ┌──────┐      ┌──────┐          │
│  │ CSV/ │   │Scale/│       │Random│      │Acc:  │          │
│  │ Excel│   │Encode│       │Forest│      │ 92%  │          │
│  │ Data │   │Select│       │ XGB  │      │  ✅  │          │
│  └──────┘   └──────┘       └──────┘      └──┬───┘          │
│                                              │               │
│                                        ┌─────┴─────┐        │
│                                        │ 🚀 DEPLOY  │        │
│                                        │  Prediksi  │        │
│                                        └───────────┘        │
│                                                               │
│  💡 AI bisa membantu di SETIAP langkah pipeline ini!          │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

### 5.1 Prediksi dengan AI

> 🎯 **AI mempermudah ML** — Anda cukup jelaskan masalah, AI akan buatkan kode pipeline-nya!

```
Buatkan kode machine learning sederhana untuk:
- Target: prediksi apakah pelanggan akan beli lagi (churn prediction)
- Features: usia, total_pembelian, frekuensi_beli, rata_rata_nilai
- Model: Random Forest Classifier
- Tambahkan: train/test split, accuracy, confusion matrix, classification report
```

**Kode hasil AI:**
```python
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
from sklearn.preprocessing import LabelEncoder

# Persiapan data
features = [''usia'', ''total_pembelian'', ''frekuensi_beli'', ''rata_rata_nilai'']
X = df[features].dropna()
y = df.loc[X.index, ''churn'']  # 1 = churn, 0 = tidak churn

# Encode target jika string
if y.dtype == ''object'':
    le = LabelEncoder()
    y = le.fit_transform(y)

# Split data
X_train, X_test, y_train, y_test = train_test_split(
    X, y, test_size=0.2, random_state=42, stratify=y
)

# Train model
model = RandomForestClassifier(n_estimators=100, random_state=42)
model.fit(X_train, y_train)

# Prediksi
y_pred = model.predict(X_test)

# Evaluasi
print(f"Accuracy: {accuracy_score(y_test, y_pred):.2%}")
print(f"\nConfusion Matrix:\n{confusion_matrix(y_test, y_pred)}")
print(f"\nClassification Report:\n{classification_report(y_test, y_pred)}")

# Feature importance
importance = pd.Series(model.feature_importances_, index=features)
print(f"\nFeature Importance:\n{importance.sort_values(ascending=False)}")
```

### 5.2 Jenis ML yang Perlu Diketahui

| Tipe | Kegunaan | Contoh | Prompt AI |
|---|---|---|---|
| **Classification** | Mengelompokkan data | Spam detection | "Buat classifier untuk email spam" |
| **Regression** | Memprediksi angka | Harga rumah | "Prediksi harga rumah berdasarkan fitur" |
| **Clustering** | Mengelompokkan tanpa label | Customer segmentation | "Segmentasi pelanggan dengan K-Means" |
| **Time Series** | Prediksi waktu | Forecast penjualan | "Forecast penjualan 3 bulan ke depan" |

## 📖 Bagian 6: Dashboard Creation

### 📊 Dashboard Layout Wireframe

```
┌───────────────────────────────────────────────────────────────┐
│                   📊 DASHBOARD LAYOUT                         │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌───────┐ ┌───────┐ ┌───────┐ ┌───────┐                    │
│  │ 📈 KPI │ │ 📉 KPI │ │ 📊 KPI │ │ 🎯 KPI │                   │
│  │Total  │ │Growth │ │Target │ │Score  │                    │
│  │Row 1  │ │Row 2  │ │Row 3  │ │Row 4  │                    │
│  └───────┘ └───────┘ └───────┘ └───────┘                    │
│  ───────────────────────────────────────────────────────────  │
│                                                               │
│  ┌─────────────────────┐ ┌─────────────────────┐            │
│  │                     │ │                     │            │
│  │   📊 BAR CHART      │ │   📈 LINE CHART      │            │
│  │   Top Products     │ │   Tren Bulanan       │            │
│  │                     │ │                     │            │
│  └─────────────────────┘ └─────────────────────┘            │
│  ───────────────────────────────────────────────────────────  │
│                                                               │
│  ┌─────────────────────┐ ┌─────────────────────┐            │
│  │                     │ │                     │            │
│  │   🍩 PIE CHART      │ │   🔥 HEATMAP         │            │
│  │   Kategori         │ │   Korelasi           │            │
│  │                     │ │                     │            │
│  └─────────────────────┘ └─────────────────────┘            │
│                                                               │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │                   📋 RAW DATA TABLE                      │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎨 **Desain dashboard**: KPI cards di atas → Chart utama di tengah → Detail data di bawah

### 6.1 Dashboard dengan Streamlit

**Prompt untuk AI:**
```
Buatkan dashboard interaktif menggunakan Streamlit yang:
1. Upload CSV file
2. Tampilkan statistik ringkasan
3. Interaktif: user bisa pilih kolom untuk chart
4. Tampilkan 4 chart: bar, line, scatter, histogram
5. Export hasil analisis

Buat dalam satu file Python yang bisa langsung dijalankan.
```

**Kode hasil AI (app.py):**
```python
import streamlit as st
import pandas as pd
import plotly.express as px

st.set_page_config(page_title="AI Data Dashboard", layout="wide")
st.title("📊 AI Data Dashboard")

# Upload file
uploaded_file = st.file_uploader("Upload CSV", type=[''csv'', ''xlsx''])

if uploaded_file:
    df = pd.read_csv(uploaded_file)
    
    # Statistik ringkasan
    col1, col2, col3, col4 = st.columns(4)
    col1.metric("Total Baris", f"{len(df):,}")
    col2.metric("Total Kolom", len(df.columns))
    col3.metric("Missing Values", f"{df.isnull().sum().sum():,}")
    col4.metric("Duplikat", f"{df.duplicated().sum():,}")
    
    # Pilihan kolom
    numeric_cols = df.select_dtypes(include=''number'').columns.tolist()
    categorical_cols = df.select_dtypes(include=''object'').columns.tolist()
    
    # Chart selection
    chart_type = st.selectbox("Pilih Chart", ["Bar", "Line", "Scatter", "Histogram", "Box Plot"])
    x_col = st.selectbox("X Axis", df.columns)
    y_col = st.selectbox("Y Axis", numeric_cols)
    
    # Generate chart
    if chart_type == "Bar":
        fig = px.bar(df, x=x_col, y=y_col)
    elif chart_type == "Scatter":
        fig = px.scatter(df, x=x_col, y=y_col)
    elif chart_type == "Histogram":
        fig = px.histogram(df, x=x_col)
    elif chart_type == "Box Plot":
        fig = px.box(df, x=x_col, y=y_col)
    else:
        fig = px.line(df, x=x_col, y=y_col)
    
    st.plotly_chart(fig, use_container_width=True)
    
    # Tampilkan data
    st.subheader("📋 Raw Data")
    st.dataframe(df, use_container_width=True)
```

Jalankan dengan:
```bash
pip install streamlit pandas plotly
streamlit run app.py
```

## 📖 Bagian 7: Prompt Templates untuk Data Science

### Template Analisis Data
```
Saya punya dataset [JENIS_DATA] dengan [N] baris dan [M] kolom.
Kolom-kolomnya: [DAFTAR_KOLOM]

Tolong analisis:
1. [PERINTAH_ANALISIS_1]
2. [PERINTAH_ANALISIS_2]
3. [PERINTAH_ANALISIS_3]

Gunakan Python pandas dan berikan insight bisnis dari hasilnya.
```

### Template Machine Learning
```
Saya ingin membangun model [JENIS_ML] untuk [TUJUAN].

Dataset saya:
- Nama kolom: [DAFTAR_KOLOM]
- Target variabel: [KOLOM_TARGET]
- Ukuran data: [N] baris

Buatkan pipeline lengkap:
1. Preprocessing
2. Feature engineering
3. Model training
4. Evaluasi
5. Interpretasi hasil

Gunakan scikit-learn dan jelaskan setiap langkah.
```

### Template Dashboard
```
Buatkan dashboard [TOOLS] yang menampilkan:
1. [METRIK_1]
2. [CHART_1]
3. [CHART_2]

Data saya berasal dari [SUMBER_DATA].
Desain harus [DESKRIPSI_DESIGN].
```

## 💡 Tips & Best Practices

1. **Selalu mulai dari EDA** — Pahami data sebelum analisis
2. **Gunakan ChatGPT untuk debugging** — Paste error, AI akan bantu fix
3. **Simpan prompt yang berhasil** — Buat library prompt sendiri
4. **Validasi hasil AI** — Selalu cek apakah hasil masuk akal
5. **Mulai dari yang sederhana** — Jangan langsung ML, mulai dari cleaning & viz
6. **Google Colab gratis** — Gunakan GPU gratis untuk training model besar
7. **Bangun portfolio** — Simpan analisis terbaik di GitHub

## 🔑 Key Takeaways

- AI bisa menulis kode Python untuk analisis data — Anda cukup jelaskan apa yang mau dianalisis
- Google Colab memberikan Python + GPU gratis untuk mulai belajar data science
- Data cleaning adalah langkah paling penting (dan paling sering dilupakan)
- Visualisasi yang baik bercerita — gunakan prompt untuk meminta AI membuat chart yang informatif
- Machine Learning bukan magi — pahami dulu data sebelum membangun model
- Prompt yang spesifik menghasilkan kode yang lebih baik

## ✏️ Practice Exercises

### Exercise 1: Analisis Dataset Sendiri
Download dataset dari [kaggle.com](https://kaggle.com) (misal: dataset penjualan toko online). Upload ke Google Colab, lalu:
- Buat summary statistics
- Buat minimal 3 jenis chart
- Tulis 3 insight bisnis dari hasil analisis

### Exercise 2: Data Cleaning Pipeline
Buat dataset "sampah" (data yang banyak error):
- Missing values, duplikat, tipe data salah
- Buat cleaning pipeline menggunakan prompt AI
- Bandingkan data sebelum dan sesudah cleaning

### Exercise 3: Dashboard Interaktif
Gunakan prompt template dashboard untuk membuat Streamlit app:
- Upload ke Streamlit Cloud (gratis)
- Bagikan link ke teman
- Minta feedback dan improve

### Exercise 4: Machine Learning Pertama
Buat model prediksi sederhana:
- Pilih dataset dari Kaggle (misal: Titanic survival, House prices)
- Gunakan prompt template ML
- Jelaskan hasil model dalam bahasa Indonesia

### Exercise 5: Analisis dengan ChatGPT Code Interpreter
Upload dataset ke ChatGPT ( Advanced Data Analysis):
- Minta AI menganalisis tanpa coding
- Bandingkan hasilnya dengan analisis manual di Colab
- Catat kelebihan dan kekurangan masing-masing

## 🔗 Sumber Tambahan

- [Pandas Documentation](https://pandas.pydata.org/docs/) — Dokumentasi resmi pandas
- [Kaggle Learn](https://www.kaggle.com/learn) — Kursus data science gratis
- [Google Colab Tutorials](https://colab.research.google.com/notebooks/intro.ipynb) — Tutorial resmi Colab
- [Scikit-learn Documentation](https://scikit-learn.org/stable/) — Dokumentasi machine learning
- [Streamlit Gallery](https://streamlit.io/gallery) — Contoh dashboard untuk inspirasi

---

**⬅️ [Modul 14: AI untuk Bahasa & Terjemahan](14-ai-untuk-bahasa-dan-terjemahan.md) | [Modul 16: AI untuk Bahasa Asing](16-ai-untuk-bahasa-asing.md) ➡️**',
  NULL,
  '{"slug":"15-ai-untuk-data-science","type":"theory"}',
  170,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '15-ai-untuk-data-science',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-15-ai-untuk-data-science',
  'offering-ai-complete',
  'cb-ai-15-ai-untuk-data-science',
  'Modul 15: AI untuk Data Science',
  '15-ai-untuk-data-science',
  170,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-15-latihan-data-science',
  'text',
  'Latihan Modul 15: Data Science dengan AI',
  '# 📊 Latihan Modul 15: Data Science dengan AI

**Durasi Total:** 60–90 menit
**Tools yang Dibutuhkan:** ChatGPT/Claude, Python (Google Colab), Canva/Flourish

---

## 🎯 Tujuan Latihan

Setelah menyelesaikan latihan ini, kamu akan mampu:
- Menganalisis dataset menggunakan Python dengan bantuan AI
- Membuat berbagai jenis visualisasi data
- Membersihkan data yang kotor
- Menginterpretasi hasil analisis dengan bantuan AI
- Membangun model prediksi sederhana

---

## Exercise 1: Analisis Dataset CSV Sederhana ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

1. Buka [Google Colab](https://colab.research.google.com)
2. Copy dataset CSV berikut ini ke file `data_siswa.csv`:

```csv
nama,jenis_kelamin,umur,nilai_bahasa,nilai_matematika,nilai_ipa,kehadiran
Andi,Laki-laki,15,78,85,80,95
Sari,Perempuan,16,92,88,91,98
Budi,Laki-laki,15,65,72,68,80
Dewi,Perempuan,16,88,90,87,92
Eka,Perempuan,15,70,65,75,85
Fajar,Laki-laki,17,55,60,58,70
Gita,Perempuan,16,95,92,94,100
Hadi,Laki-laki,15,72,78,70,88
Indah,Perempuan,16,82,76,83,90
Joko,Laki-laki,15,60,55,62,75
```

3. Mintalah AI membantu membuat kode Python untuk:
   - Membaca dan menampilkan data
   - Menghitung rata-rata per mata pelajaran
   - Menampilkan siswa terbaik dan terlemah
   - Mengelompokkan berdasarkan jenis kelamin

### Prompt untuk AI

```
Tolong buatkan kode Python di Google Colab untuk menganalisis 
dataset CSV dengan kolom: nama, jenis_kelamin, umur, nilai_bahasa, 
nilai_matematika, nilai_ipa, kehadiran. 

Yang perlu dianalisis:
1. Tampilkan 5 baris pertama dengan head()
2. Info dataset (tipe data, non-null count)
3. Statistik deskriptif
4. Rata-rata nilai per mata pelajaran
5. Siswa dengan nilai tertinggi dan terendah
6. Perbandingan rata-rata laki-laki vs perempuan
```

### Contoh Output yang Diharapkan

```
Rata-rata Nilai:
  Bahasa    : 75.7
  Matematika: 76.1
  IPA       : 76.8

Siswa Terbaik: Gita (Rata-rata: 93.7)
Siswa Terendah: Fajar (Rata-rata: 57.7)

Rata-rata per Gender:
  Laki-laki : 72.8
  Perempuan : 85.4
```

### 💡 Tips
- Jangan langsung copy-paste kode AI, baca dan pahami dulu setiap baris
- Jika ada error, copy-paste error message ke AI dan minta perbaikan
- Simpan kode di Colab agar bisa diakses kembali

---

## Exercise 2: Buat 5 Visualisasi Berbeda ⭐⭐⭐

**⏱️ Waktu: 20 menit**

### Instruksi

Gunakan dataset yang sama, buat **5 jenis visualisasi berbeda** dengan bantuan AI.

### Prompt untuk AI

```
Buatkan kode Python untuk membuat 5 visualisasi dari dataset siswa:
1. Bar chart perbandingan rata-rata nilai per mata pelajaran
2. Pie chart distribusi jenis kelamin
3. Scatter plot hubungan umur vs nilai rata-rata
4. Box plot penyebaran nilai per mata pelajaran
5. Heatmap korelasi antar kolom numerik

Gunakan matplotlib dan seaborn. Beri warna yang menarik dan label yang jelas.
```

### Variasi Visualisasi

| No | Jenis | Kegunaan | Library |
|----|-------|----------|---------|
| 1 | Bar Chart | Perbandingan kategori | matplotlib |
| 2 | Pie Chart | Proporsi | matplotlib |
| 3 | Scatter Plot | Hubungan 2 variabel | matplotlib/seaborn |
| 4 | Box Plot | Distribusi & outlier | seaborn |
| 5 | Heatmap | Korelasi antar variabel | seaborn |

### 💡 Tips
- Pilih jenis visualisasi yang tepat untuk jenis data
- Beri judul, label sumbu, dan legend yang jelas
- Eksperimen dengan warna: gunakan `palette="viridis"` atau `palette="coolwarm"`

---

## Exercise 3: Bersihkan Data Kotor dengan AI ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Gunakan dataset "kotor" berikut:

```csv
nama,umur,nilai,tanggal_lahir
andi,15,85,2009-01-15
SARI,,92,2008-05-20
budi,Lima belas,72,2009-03-10
Dewi,16,-5,2008-11-05
Eka,15,105,abc-bukan-tanggal
Fajar,15,70,2009/07/22
Gita,16,88,2008-13-45
```

### Masalah Data yang Harus Ditemukan

- [ ] Nilai kosong (missing values)
- [ ] Tipe data salah (umur tertulis sebagai teks)
- [ ] Nilai negatif dan >100 (outlier)
- [ ] Format tanggal tidak konsisten
- [ ] Nama kolom tidak seragam (huruf besar/kecil)
- [ ] Tanggal tidak valid (bulan 13, tanggal 45)

### Prompt untuk AI

```
Dataset ini punya banyak masalah. Tolong:
1. Identifikasi SEMUA masalah data quality
2. Buatkan kode Python untuk membersihkan setiap masalah
3. Jelaskan KENAPA setiap masalah perlu diperbaiki
4. Tampilkan data SEBELUM dan SESUDAH dibersihkan

Data:
[paste dataset di atas]
```

### Contoh Output yang Diharapkan

```
Masalah yang ditemukan:
1. Kolom ''nilai'' ada nilai -5 dan 105 (outlier) → filter 0-100
2. Kolom ''umur'' ada ''Lima belas'' (tipe teks) → konversi ke numerik
3. Tanggal lahir format tidak konsisten → standarisasi YYYY-MM-DD
4. Nilai kosong pada Sari → isi dengan median atau tandai NA
5. Nama kolom tidak seragam → lowercase semua
```

### 💡 Tips
- Selalu tampilkan statistik data setelah cleaning untuk memastikan
- Tanyakan pada AI tentang trade-off: hapus baris vs isi dengan rata-rata

---

## Exercise 4: Buat Dashboard Sederhana ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Buat dashboard interaktif sederhana menggunakan Python atau tools no-code.

### Opsi A: Python (Streamlit)

Mintalah AI membuatkan aplikasi Streamlit sederhana:

```
Buatkan aplikasi Streamlit dashboard untuk data siswa dengan:
1. Sidebar untuk filter (jenis kelamin, rentang umur)
2. Metrik cards: total siswa, rata-rata nilai, tingkat kehadiran
3. Bar chart nilai per siswa
4. Tabel data lengkap dengan pencarian
5. Download button untuk export CSV

Buat dalam satu file Python (app.py)
```

### Opsi B: No-Code (Canva/Flourish)

1. Buka [Flourish](https://flourish.studio)
2. Upload data manual atau paste
3. Buat 3 chart: bar, pie, scatter
4. Kombinasikan dalam satu "story" presentation

### Deliverable
- Screenshot atau link dashboard yang sudah jadi
- Ceritakan insight apa yang bisa dilihat dari dashboard

---

## Exercise 5: Interpret Hasil Analisis dengan AI ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Ambil hasil analisis dari Exercise 1, lalu minta AI membantu menginterpretasinya.

### Prompt untuk AI

```
Hasil analisis data siswa saya:
- Rata-rata nilai Bahasa: 75.7
- Rata-rata nilai Matematika: 76.1  
- Rata-rata nilai IPA: 76.8
- Perempuan rata-rata: 85.4, Laki-laki: 72.8
- Kehadiran berkorelasi positif dengan nilai
- Siswa Gita (perempuan, umur 16, kehadiran 100%) memiliki nilai tertinggi
- Siswa Fajar (laki-laki, umur 17, kehadiran 70%) memiliki nilai terendah

Tolong:
1. Buat interpretasi dalam bahasa Indonesia yang mudah dipahami
2. Identifikasi 3 insight menarik
3. Beri rekomendasi untuk guru
4. Buat narasi "story" dari data ini
5. Sebutkan limitasi analisis ini
```

### Contoh Output yang Diharapkan

```
INSIGHT 1: Kehadutan → Nilai
Siswa dengan kehadiran >90% rata-rata memiliki nilai 85+. 
Fajar yang hanya hadir 70% memiliki nilai terendah. 
→ Kehadiran sangat mempengaruhi performa akademik.

INSIGHT 2: Gap Gender
Perempuan (85.4) unggul 12.6 poin dari laki-laki (72.8).
→ Perlu investigasi: metode belajar, motivasi, atau faktor lain?

INSIGHT 3: IPA Unggul
IPA (76.8) sedikit lebih tinggi dari Matematika (76.1) dan 
Bahasa (75.7). → Metode pengajaran IPA mungkin lebih efektif.

REKOMENDASI:
1. Program kehadiran wajib untuk siswa yang sering bolos
2. Mentoring kelompok campuran gender
3. Evaluasi metode pengajaran Bahasa (terendah)
```

### 💡 Tips
- Selalu tanyakan "limitasi" dari analisis agar kamu memahami batasannya
- Minta AI memberikan rekomendasi yang BISA ditindaklanjuti, bukan sekadar observasi

---

## Exercise 6: ML Prediction Sederhana ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Buat model prediksi sederhana menggunakan **Linear Regression**.

### Prompt untuk AI

```
Buatkan kode Python untuk model prediksi sederhana:

Dataset: hubungan jam belajar vs nilai ujian
- jam_belajar: [2, 4, 6, 8, 3, 7, 1, 9, 5, 10]
- nilai_ujian: [45, 60, 72, 88, 50, 80, 35, 92, 65, 95]

Yang perlu dibuat:
1. Scatter plot data asli
2. Linear regression dengan sklearn
3. Plot garis regresi di atas scatter plot
4. Prediksi nilai untuk jam belajar = 6.5
5. Hitung R-squared score
6. Jelaskan arti dari slope dan intercept

Semua dalam Google Colab. Beri komentar di setiap langkah.
```

### Konsep yang Dipelajari

| Istilah | Arti | Contoh |
|---------|------|--------|
| **Slope (m)** | Kemiringan garis | "Setiap tambah 1 jam belajar → +7.3 nilai" |
| **Intercept (b)** | Titik potong Y | "Nilai dasar tanpa belajar = 28.5" |
| **R-squared** | Akurasi model | "97% variasi nilai bisa dijelaskan oleh jam belajar" |
| **Overfitting** | Terlalu cocok data latih | Model bagus di data latih, jelek di data baru |

### Contoh Output yang Diharapkan

```
Model: nilai = 7.3 × jam_belajar + 28.5
R² Score: 0.97 (Sangat baik!)

Prediksi untuk 6.5 jam belajar: 76.0

Interpretasi:
- Jika seorang siswa tidak belajar sama sekali, 
  diprediksi mendapat nilai ~28.5
- Setiap tambah 1 jam belajar, nilai naik ~7.3 poin
- Model ini menjelaskan 97% variasi data
```

### 💡 Tips
- Coba ganti data: hubungan salary vs pengalaman kerja
- Eksperimen: tambahkan data outlier, lihat pengaruhnya ke R²
- Tanya AI: "Kapan linear regression TIDAK cocok digunakan?"

---

## 📋 Checklist Penyelesaian

- [ ] Exercise 1: Dataset CSV berhasil dianalisis
- [ ] Exercise 2: 5 visualisasi berbeda sudah dibuat
- [ ] Exercise 3: Data kotor berhasil dibersihkan
- [ ] Exercise 4: Dashboard minimal 1 sudah jadi
- [ ] Exercise 5: Interpretasi + rekomendasi sudah ditulis
- [ ] Exercise 6: Model prediksi berjalan dengan benar

## 🏆 Penilaian

| Aspek | Bobot | Kriteria |
|-------|-------|----------|
| Kelengkapan | 30% | Semua exercise selesai |
| Kode Berjalan | 25% | Tidak ada error |
| Visualisasi | 20% | Menarik dan informatif |
| Interpretasi | 15% | Insight yang bermakna |
| Kreativitas | 10% | Eksperimen beyond instruksi |

## ⚠️ Common Pitfalls

1. **Salah paste data** — periksa format CSV sebelum analisis
2. **Library belum install** — jalankan `!pip install pandas matplotlib seaborn scikit-learn` di Colab
3. **Error tipe data** — gunakan `pd.to_numeric()` untuk konversi
4. **Tidak ada insight** — selalu tanyakan "SO WHAT?" dari hasil angka
5. **Copy-paste tanpa pahami** — baca setiap baris kode sebelum jalankan

---

> **🚀 Next Level:** Coba gunakan dataset nyata dari [Kaggle](https://kaggle.com/datasets) dan terapkan semua teknik di atas!',
  NULL,
  '{"slug":"15-latihan-data-science","type":"exercise"}',
  175,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '15-latihan-data-science',
  NULL,
  45,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-15-latihan-data-science',
  'offering-ai-complete',
  'cb-ai-15-latihan-data-science',
  'Latihan Modul 15: Data Science dengan AI',
  '15-latihan-data-science',
  175,
  45,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-16-ai-untuk-bahasa-asing',
  'text',
  'Modul 16: AI untuk Bahasa Asing',
  '# 🌍 Modul 16: AI untuk Bahasa Asing

> Manfaatkan AI sebagai tutor bahasa asing pribadi — dari percakapan, grammar, hingga persiapan ujian TOEFL/IELTS!

## 🎯 Tujuan Pembelajaran

Setelah modul ini, Anda akan bisa:
- Berlatih percakapan bahasa asing dengan AI
- Memperbaiki grammar dan kosakata dengan AI
- Mempersiapkan ujian TOEFL/IELTS dengan bantuan AI
- Meningkatkan kemampuan membaca dan menulis
- Menggunakan tools AI untuk pronunciation practice

## 📌 Mengapa AI untuk Belajar Bahasa?

Belajar bahasa asing dengan AI punya keunggulan:
- **Tersedia 24/7** — Tidak perlu tunggu guru
- **Tanpa malu** — Bisa salah sepuasnya tanpa judgment
- **Personal** — AI menyesuaikan dengan level Anda
- **Interaktif** — Bisa role-play skenario kehidupan nyata
- **Gratis atau murah** — Lebih murah dari kursus konvensional

> 💡 **Insight**: Penelitian menunjukkan bahwa practice dengan AI chatbot meningkatkan kepercayaan diri berbicara 40% lebih cepat dibanding belajar mandiri.

### 🔄 Language Learning Loop

```
┌───────────────────────────────────────────────────────────────┐
│              🌍 LANGUAGE LEARNING LOOP                        │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│            ┌──────────┐                                       │
│            │ 📖 READ   │                                       │
│            │ Articles  │                                       │
│            └─────┬────┘                                       │
│                  ↓                                            │
│  ┌──────────┐ ┌───────────────┐ ┌──────────────┐             │
│  │ ✍️ WRITE  │←│ 👂 LISTEN     │→│ 🗣️ SPEAK      │            │
│  │ Essays   │  │ Podcasts/AI  │  │ ChatGPT Voice │            │
│  └─────┬────┘  └───────────────┘  └──────┬──────┘            │
│        │                                  │                   │
│        └──────────┐           ┌───────────┘                   │
│                   ↓           ↓                               │
│              ┌───────────────────┐                            │
│              │  🔄 REPEAT &      │                            │
│              │     REVIEW       │                            │
│              └───────────────────┘                            │
│                                                               │
│  💡 Loop ini bekerja untuk SEMUA bahasa — gunakan AI di       │
│     setiap tahap untuk akselerasi belajar!                    │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **Kunci**: Semakin sering loop ini diulang, semakin cepat kemampuan meningkat!

## 📖 Bagian 1: Conversation Practice dengan AI

### 1.1 Basic Conversation Practice

**Prompt untuk percakapan sehari-hari:**
```
I want to practice [BAHASA]. Please chat with me like a friendly 
native speaker. Correct my mistakes after each message, but don''t 
stop the conversation flow. Start with a casual topic.

Level: [beginner/intermediate/advanced]
Topic: [daily life / travel / food / work]
```

**Prompt role-play situasi:**
```
Let''s role-play. You are a [WAITER/SHOP ASSISTANT/RECEPTIONIST].
I am a customer who speaks [BAHASA] at [LEVEL] level.
Correct my grammar mistakes after I reply, but keep the 
conversation natural. Start the scene!
```

### 1.2 Percakapan untuk Situasi Spesifik

| Situasi | Prompt yang Efektif |
|---|---|
| **Interview kerja** | "Interview me for a [JOB] position. Ask questions in [BAHASA], evaluate my answers for grammar and fluency" |
| **Travel** | "Simulate checking into a hotel. I''ll practice asking for room, amenities, checkout time" |
| **Meeting bisnis** | "We''re in a business meeting. Practice opening a meeting, presenting ideas, and closing" |
| **Dating** | "Help me practice casual conversation for meeting someone new. Keep it light and natural" |
| **Presentasi** | "Listen to my presentation outline, suggest improvements, and help me practice Q&A" |

### 1.3 Contoh Percakapan (English Practice)

```
AI: Hey! Good morning. I noticed you''re learning English. How''s your 
day going so far?

You: Good morning! My day is very tired.

AI: Good attempt! Here''s a quick correction:
  ✗ "My day is very tired" 
  ✓ "I''m very tired today" or "It''s been a tiring day"
  
  (Kita tidak mengatakan "day is tired" — orang yang lelah, 
   bukan harinya. Mari lanjut!)
  
So, why are you tired today? Did you have a busy day?

You: Yes, I have many meeting today.

AI: Almost perfect! 
  ✗ "many meeting" 
  ✓ "many meetings" (many = banyak, jadi countable noun perlu -s)
  
  Also: "I had many meetings" (pakai past tense karena sudah lewat).
  
  What were the meetings about?
```

## 📖 Bagian 2: Grammar Correction dengan AI

### 2.1 Grammar Check Prompt

**Prompt dasar:**
```
Check the grammar in this [BAHASA] text. For each error:
1. Show the original sentence
2. Explain the error
3. Show the corrected version
4. Explain the grammar rule

Text: [TEKS_ANDA]
```

**Prompt untuk analisis mendalam:**
```
Analyze my [BAHASA] writing. For each paragraph:
1. Grammar errors (with corrections)
2. Vocabulary suggestions (better word choices)
3. Sentence structure improvements
4. Naturalness score (1-10)
5. Overall feedback

Text: [TEKS_ANDA]
```

### 2.2 Grammar Topics yang Sering Salah

| Level | Topik Umum | Prompt Belajar |
|---|---|---|
| **Pemula** | Subject-verb agreement | "Explain when to use is/are/was/were with examples" |
| **Pemula** | Tenses dasar | "Give me 10 sentences to practice present simple vs present continuous" |
| **Menengah** | Conditionals | "Teach me all types of conditionals with real-life examples" |
| **Menengah** | Passive voice | "Convert 10 active sentences to passive and explain each" |
| **Lanjutan** | Subjunctive mood | "Explain subjunctive with examples of formal writing" |
| **Lanjutan** | Phrasal verbs | "List 20 common phrasal verbs with meanings and example sentences" |

### 2.3 Grammar Drill Template

```
Create a grammar drill for me with 10 sentences.
Each sentence should have a deliberate error related to [TOPIC].
Format:
1. Sentence with error: "..."
2. My task: Find and fix the error
3. (Hide the answer until I ask)

After I answer, tell me if I''m right and explain the rule.
```

## 📖 Bagian 3: Vocabulary Building dengan AI

### 3.1 Vocabulary Learning Prompt

**Prompt untuk kosakata baru:**
```
Teach me 10 vocabulary words for [TOPIC/THEMATIC].
For each word, provide:
1. The word and pronunciation guide
2. Meaning in Bahasa Indonesia
3. 2 example sentences (one simple, one advanced)
4. Synonyms and antonyms
5. Common collocations (which words go together)
6. A memorable tip to remember it

Topic: [business / technology / food / travel / emotions]
```

**Prompt untuk vocabulary journal:**
```
Help me build a vocabulary journal. Today''s theme: [THEME].
Give me 15 words organized by:
- Frequency (common → less common)
- Part of speech (nouns, verbs, adjectives)
- Include: example sentences, common mistakes, and a mini-story 
  using all the words
```

### 3.2 Metode Belajar Kosakata dengan AI

| Metode | Prompt | Cocok untuk |
|---|---|---|
| **Spaced Repetition** | "Quiz me on 20 words I learned this week. Start easy, get harder" | Mengingat jangka panjang |
| **Contextual Learning** | "Write a short story using these 10 words: [...]" | Memahami penggunaan |
| **Word Mapping** | "Create a word map for [WORD] showing related words, forms, and usage" | Koneksi antar kata |
| **Synonym Web** | "Give me 15 synonyms for [WORD], ranked from formal to casual" | Variasi penggunaan |
| **Error Analysis** | "What''s the difference between [WORD A] and [WORD B]?" | Menghindari kesalahan |

### 3.3 Flashcard Generator

```
Create flashcards for [N] vocabulary words about [TOPIC].
Format each card as:
Front: [Word + pronunciation]
Back: 
  - Meaning (ID)
  - Example sentence
  - Image description (what I should picture)
  
Make them spaced repetition ready (easy/medium/hard).
```

## 📖 Bagian 4: Translation Skills dengan AI

### 4.1 Smart Translation Prompt

**Prompt untuk terjemahan berkualitas:**
```
Translate this text from [SOURCE] to [TARGET]:
"[TEKS]"

But don''t just translate literally. Instead:
1. Give the natural translation (how a native speaker would say it)
2. Give a literal translation (word by word) for comparison
3. Highlight 3 words/phrases where direct translation doesn''t work
4. Explain cultural nuances if any
```

### 4.2 Translation Accuracy Check

```
I translated this [SOURCE] text to [TARGET]:
My translation: "[TERJEMAHAN_ANDA]"
Original: "[TEKS_ORIGINAL]"

Please evaluate:
1. Accuracy (are the meanings correct?)
2. Naturalness (does it sound native?)
3. Grammar (any errors?)
4. Better alternatives for key phrases
```

### 4.3 Common Translation Pitfalls

| Kesalahan | Contoh (EN→ID) | Prompt perbaikan |
|---|---|---|
| **Literal translation** | "It''s raining cats and dogs" → "Hujan kucing dan anjing" | "Give me the natural Indonesian equivalent of English idioms" |
| **Register clash** | Using formal words in casual context | "Translate this email as casual/semi-formal/formal" |
| **Cultural gap** | Concepts that don''t exist in target language | "How do you say [CONCEPT] in [TARGET]? What''s the closest equivalent?" |
| **False friends** | Words that look similar but differ in meaning | "What are common false friends between [LANG_A] and [LANG_B]?" |

## 📖 Bagian 5: Reading & Writing Improvement

### 5.1 Reading Comprehension Practice

**Prompt untuk reading practice:**
```
Write a [LENGTH] article about [TOPIC] at [LEVEL] level.
After the article, provide:
1. 5 comprehension questions
2. 5 vocabulary words to learn from the article
3. A summary in Bahasa Indonesia
4. Discussion questions for reflection

Level: [A1/A2/B1/B2/C1/C2]
Length: [short paragraph / 1 page / 2 pages]
```

### 5.2 Writing Improvement

**Prompt untuk menulis dengan bantuan AI:**
```
I''m practicing writing in [BAHASA]. Here''s my attempt:

"[TEKS_TULISAN_ANDA]"

Please help me improve:
1. First, give me feedback WITHOUT corrections (so I can try fixing it myself)
2. Then show the corrected version
3. Highlight the top 3 improvements
4. Give me 3 alternative ways to write my best sentence
```

**Prompt untuk writing exercises:**
```
Give me a writing prompt for [LEVEL] level. After I write my response:
1. Rate it out of 10 for grammar, vocabulary, coherence, and creativity
2. Suggest improvements
3. Show a model answer

Start with a [TYPE: essay / email / story / review / opinion] prompt.
```

### 5.3 Writing Templates

| Tipe Tulisan | Prompt |
|---|---|
| **Formal email** | "Help me write a formal email to [WHO] about [WHAT]. Keep it professional but friendly" |
| **Essay** | "Help me structure a 5-paragraph essay about [TOPIC]. Start with an outline" |
| **Creative story** | "Give me a story prompt and 5 vocabulary words I must include" |
| **Business proposal** | "Help me write a brief proposal for [PROJECT]. Include: problem, solution, timeline" |

## 📖 Bagian 6: Pronunciation dengan AI

### 6.1 AI Speech Tools

| Tool | Fitur | Gratis? |
|---|---|---|
| **ElevenLabs** | Text-to-speech natural, pilih aksen | Freemium |
| **Google Translate** | Dengar pengucapan kata/frasa | ✅ Ya |
| **ELSA Speak** | AI pronunciation coach | Freemium |
| **Speechling** | AI + manusia feedback | Freemium |
| **ChatGPT Voice** | Percakapan lisan dengan AI | Freemium |
| **Forvo** | Dengar native speaker | ✅ Ya |

### 6.2 Pronunciation Practice Prompt

```
I''m learning pronunciation for [BAHASA].

Please give me:
1. 10 commonly mispronounced words by Indonesian speakers
2. For each: phonetic spelling, mouth position, and tips
3. Minimal pairs to practice (words that sound similar)
4. 5 tongue twisters for practice

Focus on sounds that don''t exist in Bahasa Indonesia:
[sound list, e.g., for English: th, v, r, short/long vowels]
```

### 6.3 Pronunciation Drill

```
Create a pronunciation drill with:
1. 5 words with silent letters (explain which letters are silent)
2. 5 words with tricky stress patterns
3. 5 sentences with natural linking (how words connect in speech)
4. 3 common pronunciation mistakes by Indonesian speakers

Include audio descriptions and mouth position tips.
```

## 📖 Bagian 7: Exam Preparation (TOEFL/IELTS)

### 7.1 TOEFL Preparation

**Prompt untuk TOEFL Reading:**
```
Give me a TOEFL-style reading passage about [TOPIC] with:
1. The passage (approximately 300 words)
2. 5 multiple choice questions
3. After I answer, explain each correct/incorrect answer
4. Tips for similar question types

Difficulty: [Intermediate / Advanced]
```

**Prompt untuk TOEFL Writing:**
```
Give me a TOEFL Independent Writing prompt.
After I write my essay, evaluate it using the TOEFL scoring rubric:
- Development (0-5)
- Organization (0-5)
- Language Use (0-5)
Give specific improvement suggestions.
```

### 7.2 IELTS Preparation

**Prompt untuk IELTS Speaking:**
```
Simulate an IELTS Speaking test with me.
Part 1: General questions (2 minutes)
Part 2: Cue card topic (1 minute prep + 2 minutes speaking)
Part 3: Discussion questions (4-5 minutes)

After each part, evaluate:
- Fluency & Coherence
- Lexical Resource
- Grammatical Range
- Pronunciation
Give band score estimate and improvement tips.
```

### 7.3 Exam Strategy Prompt

```
I''m preparing for [TOEFL/IELTS] and my test is in [TIMEFRAME].
My current level: [SCORE or self-assessment]
My weakest section: [READING/WRITING/LISTENING/SPEAKING]

Create a study plan with:
1. Daily practice routine (30 min/day)
2. Weekly mock tests
3. Focus areas for my weak section
4. Recommended free resources
5. Score improvement strategies
```

### 7.4 TOEFL/IELTS Score Comparison

### 📊 Proficiency Levels (CEFR)

```
┌───────────────────────────────────────────────────────────────┐
│              📊 CEFR PROFICIENCY SCALE                        │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  BEGINNER          INTERMEDIATE          ADVANCED             │
│  ─────────────────────────────────────────────────────────    │
│                                                               │
│  A1 → A2 ─────→ B1 → B2 ─────→ C1 → C2                       │
│  🔰   📗        📘   📙        🎓   👑                        │
│  │    │         │    │         │    │                         │
│  Can  Can       Can  Can       Can  Can                       │
│  use  inter-    │deal with   │  use  under-                   │
│  basic action   │  most      │  lang  stand                   │
│  phrases       │  situations│  fluen  virtually              │
│               │  complex   │  tly    everything              │
│                                                               │
│  🎯 TARGET: B2 (Upper Intermediate) = Sufficient for most     │
│     professional and academic purposes                        │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

| IELTS | TOEFL iBT | CEFR | Deskripsi |
|---|---|---|---|
| 4.0-5.0 | 42-71 | A2-B1 | Basic user |
| 5.5-6.5 | 72-94 | B1-B2 | Intermediate |
| 7.0-8.0 | 95-110 | B2-C1 | Upper intermediate |
| 8.5-9.0 | 111-120 | C1-C2 | Proficient |

## 📖 Bagian 8: Free Tools Comparison

### 🏆 Tool Comparison: ChatGPT vs Duolingo vs HelloTalk

```
┌───────────────────────────────────────────────────────────────┐
│              🏆 AI TOOLS SHOWDOWN                              │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌───────────────┐ ┌───────────────┐ ┌───────────────┐      │
│  │  🤖 ChatGPT    │ │  🦉 Duolingo   │ │  💬 HelloTalk  │     │
│  ├───────────────┤ ├───────────────┤ ├───────────────┤      │
│  │               │ │               │ │               │      │
│  │ ✅ Conversation│ │ ✅ Gamified    │ │ ✅ Native      │      │
│  │ ✅ Grammar     │ │ ✅ Daily streak│ │    speakers   │      │
│  │ ✅ Writing     │ │ ✅ Beginner    │ │ ✅ Real chat   │      │
│  │ ✅ Unlimited   │ │    friendly   │ │ ✅ Voice msgs  │      │
│  │ ✅ All topics  │ │ ⚠️ Repetitive  │ │ ✅ Culture     │      │
│  │ ⚠️ No streak   │ │ ⚠️ Basic convos │ │ ⚠️ Need partner│     │
│  │               │ │               │ │               │      │
│  │ BEST FOR:     │ │ BEST FOR:     │ │ BEST FOR:     │      │
│  │ Deep practice │ │ Building habit│ │ Real-world    │      │
│  │ Writing/TTS   │ │ Vocabulary    │ │ Fluency       │      │
│  │ All levels    │ │ Beginner-A2   │ │ Intermediate+ │      │
│  └───────────────┘ └───────────────┘ └───────────────┘      │
│                                                               │
│  💡 REKOMENDASI: Gunakan KETIGA tools! Kombinasi = terbaik!  │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

### Tools Gratis Terbaik untuk Belajar Bahasa

| Tool | Bahasa | Fitur Utama | Gratis? | Rating |
|---|---|---|---|---|
| **ChatGPT** | Semua | Percakapan, grammar, vocab, writing | ✅ | ⭐⭐⭐⭐⭐ |
| **Gemini** | Semua | Percakapan, translation, explanation | ✅ | ⭐⭐⭐⭐ |
| **DeepL** | 30+ bahasa | Translation berkualitas tinggi | ✅ | ⭐⭐⭐⭐⭐ |
| **Duolingo** | 40+ bahasa | Gamified learning, daily practice | ✅ | ⭐⭐⭐⭐ |
| **HelloTalk** | Semua | Language exchange dengan native | ✅ | ⭐⭐⭐⭐ |
| **Forvo** | Semua | Pronunciation dari native speaker | ✅ | ⭐⭐⭐⭐ |
| **Google Translate** | 130+ bahasa | Translation, camera, voice | ✅ | ⭐⭐⭐ |
| **Tandem** | Semua | Language exchange, voice/text | Freemium | ⭐⭐⭐⭐ |

### 🕐 Daily Practice Routine Visual

```
┌───────────────────────────────────────────────────────────────┐
│              🕐 RUTINITAS BELAJAR 30 MENIT/HARI              │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ⏰ 00:00 ┌──────────────────────────────────┐               │
│  │ 5 min  │ 🦉 DUOLINGO — Warm-up gamified    │               │
│  │        │    +10 XP per sesi                 │               │
│  ├────────┤                                  │               │
│  │ 10 min │ 🤖 CHATGPT — Conversation practice│               │
│  │        │    + Grammar correction            │               │
│  ├────────┤                                  │               │
│  │ 5 min  │ 🎧 PODCAST — Listening passive     │               │
│  │        │    + New vocabulary                │               │
│  ├────────┤                                  │               │
│  │ 10 min │ ✍️ CHATGPT — Writing practice      │               │
│  │        │    + Feedback & improvement        │               │
│  ├────────┤                                  │               │
│  │ Last   │ 🔊 FORVO — Pronunciation review    │               │
│  │        │    + Audio comparison              │               │
│  └────────┴──────────────────────────────────┘               │
│                                                               │
│  📊 30 menit × 365 hari = 182.5 jam belajar/tahun!          │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> ⚡ **Konsisten 30 menit/hari > 3 jam seminggu sekali!**

### Strategi Kombinasi Tools

```
Rutinitas Belajar Bahasa 30 Menit/Hari:

⏰ 5 menit  → Duolingo (warm-up gamified)
📖 10 menit → ChatGPT (conversation practice + grammar correction)
🎧 5 menit  → YouTube podcast di bahasa target
📝 10 menit → ChatGPT (writing practice + feedback)
🔊 Last min → Forvo/Google Translate (review pronunciation)

Total: 30 menit × 365 hari = 182.5 jam belajar/tahun!
```

## 💡 Tips & Best Practices

1. **Konsisten > Intensif**: Belajar 20 menit/hari > 3 jam seminggu sekali
2. **Jangan takut salah**: AI tidak akan menilai — manfaatkan untuk eksperimen
3. **Gunakan context**: Belajar kosakata dalam konteks kalimat, bukan daftar kata
4. **Listen more**: Mendengar bahasa target minimal 15 menit/hari
5. **Speak from day 1**: Gunakan ChatGPT voice mode untuk practice speaking
6. **Review dengan spaced repetition**: AI bisa buatkan quiz berdasarkan yang sudah dipelajari
7. **Immersion digital**: Ubah HP/bahasa perangkat ke bahasa target

## 🔑 Key Takeaways

- AI bisa menjadi tutor bahasa asing pribadi yang tersedia 24/7 tanpa biaya
- Conversation practice dengan AI membantu mengatasi rasa malu berbicara
- Grammar correction AI sangat akurat dan memberikan penjelasan aturan
- Vocabulary building efektif dengan metode contextual learning melalui AI
- Tools gratis seperti ChatGPT + Duolingo + Forvo sudah cukup untuk belajar mandiri
- Konsistensi belajar 30 menit/hari memberikan hasil signifikan dalam 6 bulan

## ✏️ Practice Exercises

### Exercise 1: Daily Conversation
Mulai percakapan dengan ChatGPT dalam bahasa target selama 10 menit:
- Pilih topik random (daily life, travel, food)
- Setelah 10 menit, minta AI memberikan skor dan koreksi
- Simpan 5 kosakata baru yang dipelajari hari ini

### Exercise 2: Writing + Grammar
Tulis paragraf pendek (100 kata) tentang hari Anda dalam bahasa target:
- Kirim ke ChatGPT untuk grammar check
- Perbaiki semua error yang ditemukan
- Minta versi "lebih natural" dari tulisan Anda
- Bandingkan dengan tulisan awal

### Exercise 3: Vocabulary Challenge
Pilih topik "Kitchen & Cooking":
- Minta 20 kosakata baru dari ChatGPT
- Buat cerita pendek menggunakan semua kata
- Buat flashcard dari kata-kata baru
- Review flashcard keesokan harinya

### Exercise 4: Exam Simulation
Simulasi IELTS Speaking Part 2:
- Minta ChatGPT memberikan cue card topic
- Siapkan 1 menit, bicara 2 menit (record diri sendiri)
- Minta ChatGPT menilai (copy-paste transcript percakapan Anda)
- Ulangi dengan topik berbeda

### Exercise 5: Teaching Method
Pilih 5 kosakata yang sudah Anda kuasai:
- Minta ChatGPT berpura-pura menjadi murid
- "Ajarkan" 5 kata tersebut dengan contoh kalimat
- Minta feedback tentang cara Anda menjelaskan

## 🔗 Sumber Tambahan

- [Cambridge English](https://www.cambridgeenglish.org/) — Tips & resources ujian resmi
- [British Council LearnEnglish](https://learnenglish.britishcouncil.org/) — Materi belajar gratis
- [TOEFL.org](https://www.ets.org/toefl) — Info resmi TOEFL
- [IELTS.org](https://www.ielts.org/) — Info resmi IELTS
- [DW Learn German](https://learngerman.dw.com/) — Contoh kursus bahasa gratis berkualitas

---

**⬅️ [Modul 15: AI untuk Data Science](15-ai-untuk-data-science.md) | [Modul 17: AI untuk OSINT & Research](17-ai-untuk-osint-research.md) ➡️**',
  NULL,
  '{"slug":"16-ai-untuk-bahasa-asing","type":"theory"}',
  180,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '16-ai-untuk-bahasa-asing',
  NULL,
  25,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-16-ai-untuk-bahasa-asing',
  'offering-ai-complete',
  'cb-ai-16-ai-untuk-bahasa-asing',
  'Modul 16: AI untuk Bahasa Asing',
  '16-ai-untuk-bahasa-asing',
  180,
  25,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-16-latihan-bahasa',
  'text',
  'Latihan Modul 16: Bahasa Asing dengan AI',
  '# 🌍 Latihan Modul 16: Bahasa Asing dengan AI

**Durasi Total:** 60–80 menit
**Tools yang Dibutuhkan:** ChatGPT/Claude, Google Translate, Grammarly (opsional)

---

## 🎯 Tujuan Latihan

Setelah menyelesaikan latihan ini, kamu akan mampu:
- Berlatih percakapan bahasa Inggris dengan AI
- Mengoreksi grammar dengan bantuan AI
- Membangun kosakata baru secara sistematis
- Meningkatkan kemampuan menulis dengan feedback AI

---

## Exercise 1: Conversation Practice 10 Menit ⭐⭐

**⏱️ Waktu: 15 menit (10 menit bicara + 5 menit review)**

### Instruksi

Buka ChatGPT dan mulai percakapan dalam bahasa Inggris tentang topik sehari-hari.

### Prompt untuk AI

```
Let''s practice English conversation. You are a friendly barista 
at a coffee shop. I''m a customer. 

Rules:
1. Speak only in English
2. After 10 exchanges, give me feedback on my grammar, 
   vocabulary, and fluency
3. Rate my conversation 1-10 and suggest 3 improvements
4. Highlight any mistakes I made with corrections

Start the conversation now. Greet me as a customer.
```

### Topik yang Bisa Dipilih

| Level | Topik | Contoh Awal |
|-------|-------|-------------|
| ⭐ | Belanja | "Hi, I''d like to buy..." |
| ⭐ | Cuaca | "What''s the weather like today?" |
| ⭐⭐ | Perjalanan | "I need directions to..." |
| ⭐⭐ | Interview kerja | "Tell me about yourself" |
| ⭐⭐⭐ | Debates | "I believe that social media..." |

### Contoh Percakapan

```
AI: Good morning! Welcome to The Cozy Cup. What can I get 
    for you today?

You: Hi, I want coffee... err, I want to order a latte, 
     please. Medium size.

AI: Sure thing! Would you like any flavor in your latte? 
    We have vanilla, caramel, and hazelnut.

You: Hmm, what do you recommend?

AI: Our caramel latte is very popular! Would you like to 
    try that?

You: Yes, please. And... how much is it?

AI: That would be $4.50. Anything else?

You: No, that''s all. Thank you!
```

### Review Setelah Percakapan

Setelah 10 exchanges, minta AI memberikan:

```
Now give me feedback:
1. My grammar mistakes (with corrections)
2. New vocabulary I could use
3. More natural phrasing suggestions
4. Overall fluency rating (1-10)
5. One thing to practice next time
```

### 💡 Tips
- **Jangan gunakan Google Translate** saat chatting — biarkan alami!
- Jika tidak tahu kata, gunakan deskripsi: "the hot brown drink" (bukan langsung translate)
- Print screen hasil feedback untuk portofolio belajar

---

## Exercise 2: Grammar Correction ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Tulis 5 paragraf pendek (masing-masing 3-5 kalimat) tentang aktivitas sehari-hari, lalu minta AI mengoreksi grammar-nya.

### Contoh Paragraf yang Ditulis

```
Paragraph 1:
Yesterday I go to school by motorcycle. The weather is very 
hot but I enjoy it. My teacher give us a test in mathematics. 
I think I do well in the test.

Paragraph 2:
Last week, I and my friend go to mall. We buying some clothes 
and eating lunch at food court. The food was very delicious. 
I was so happy that day.

Paragraph 3:
Every morning, I wake up at 5 o''clock. I brush my teeth and 
take a shower. After that, I eating breakfast with my family. 
Then I go to school by bus.

Paragraph 4:
My hobby is reading book. I reading every night before sleep. 
I like fiction story because it very interesting. Last month 
I read 5 books already.

Paragraph 5:
Last holiday, my family and I going to Bali. We stay there for 
5 days. We visiting many temple and beach. The view was so 
beautiful and I want to go back there again.
```

### Prompt untuk AI

```
Here are 5 paragraphs I wrote in English. Please:

1. CORRECT all grammar mistakes (show original → corrected)
2. EXPLAIN each correction briefly
3. Give a GRADE for each paragraph (A-F)
4. Write ONE "improved" version of my worst paragraph
5. Give me a summary of my most common mistakes

Paragraphs:
[paste 5 paragraf di atas]
```

### Contoh Output yang Diharapkan

```
Paragraph 1 Corrections:
✗ "I go" → ✓ "I went" (past tense)
✗ "is very hot" → ✓ "was very hot" (past tense consistency)
✗ "give" → ✓ "gave" (past tense)
✗ "I do well" → ✓ "I did well" (past tense)
Grade: C+ (mostly tense errors)

Paragraph 2 Corrections:
✗ "I and my friend" → ✓ "My friend and I" (word order)
✗ "go to mall" → ✓ "went to the mall" (article + tense)
✗ "buying...eating" → ✓ "bought...ate" (past tense)

MOST COMMON MISTAKE: Past tense (Simple Past) — 12 errors
RECOMMENDATION: Review irregular past tense verbs
```

### 💡 Tips
- **Tulis dulu TANPA bantuan AI** — ini latihan untuk mengidentifikasi kesalahanmu sendiri
- Setelah koreksi AI, coba perbaiki paragraf lainnya tanpa bantuan
- Simpan koreksi sebagai "cheat sheet" kesalahan grammar-mu

---

## Exercise 3: Vocabulary Builder ⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Minta AI generate daftar kosakata baru dalam topik tertentu.

### Prompt untuk AI

```
Create a vocabulary list of 20 English words related to 
"Technology and Gadgets" for intermediate learners.

For each word provide:
1. The word
2. Pronunciation guide (simplified)
3. Indonesian translation
4. Part of speech (noun/verb/adj)
5. Example sentence
6. Synonym (similar meaning)

Format as a table. Include words from easy to hard.
```

### Contoh Output yang Diharapkan

```
| # | Word | Pronunciation | Arti | Tipe | Contoh Kalimat |
|---|------|---------------|------|------|----------------|
| 1 | Device | di-VYS | Perangkat | noun | This device can scan documents |
| 2 | Download | DOWN-load | Mengunduh | verb | I need to download this app |
| 3 | Upload | UP-load | Mengunggah | verb | She uploaded photos to cloud |
| 4 | Gadget | GA-jet | Gadget | noun | The latest gadget from Apple |
| 5 | Firmware | FIRM-wear | Firmware | noun | Update your firmware first |
| ... | ... | ... | ... | ... | ... |
| 18 | Cryptography | krip-TOG-ra-fi | Kriptografi | noun | Cryptography protects data |
| 19 | Algorithm | AL-go-ritm | Algoritma | noun | The algorithm sorts data fast |
| 20 | Bandwidth | BAND-width | Lebar pita | noun | Streaming needs high bandwidth |
```

### Variasi Topik

| Level | Topik | Jumlah Kata |
|-------|-------|-------------|
| ⭐ | Makanan & Minuman | 20 |
| ⭐ | Pakaian & Fashion | 20 |
| ⭐⭐ | Teknologi & Gadget | 20 |
| ⭐⭐ | Emosi & Perasaan | 20 |
| ⭐⭐⭐ | Bisnis & Entrepreneurship | 20 |
| ⭐⭐⭐ | Politik & Sosial | 20 |

### Latihan Tambahan

Setelah dapat daftar, minta AI membuat quiz:

```
Now create a fill-in-the-blank quiz using these 20 words. 
Include the answer key at the end. Make the sentences 
practical and everyday.
```

---

## Exercise 4: Translation Challenge ⭐⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Terjemahkan 10 kalimat kompleks dari Bahasa Indonesia ke Inggris **tanpa bantuan**, lalu bandingkan dengan AI.

### Kalimat untuk Diterjemahkan

```
1. Meskipun cuaca tidak menentu, kami memutuskan untuk tetap 
   melanjutkan perjalanan ke puncak gunung.

2. Teknologi kecerdasan buatan telah mengubah cara kita 
   berinteraksi dengan informasi dan satu sama lain.

3. Guru yang berdedikasi selalu berusaha menemukan metode 
   pengajaran yang paling efektif untuk setiap siswa.

4. Pandemi COVID-19 memberikan dampak signifikan terhadap 
   perekonomian global dan kehidupan masyarakat.

5. Indonesia sebagai negara kepulauan terbesar di dunia memiliki 
   keanekaragaman budaya yang luar biasa.

6. Perubahan iklim menjadi ancaman serius bagi generasi mendatang 
   jika tidak segera ditangani secara kolektif.

7. Kreativitas dan inovasi adalah kunci utama dalam menghadapi 
   tantangan abad ke-21 yang semakin kompleks.

8. Akses terhadap pendidikan berkualitas merupakan hak setiap 
   warga negara tanpa memandang latar belakang sosial.

9. Media sosial memiliki dua sisi — dapat menjadi alat yang 
   bermanfaat sekaligus sumber masalah jika tidak digunakan 
   secara bijak.

10. Kolaborasi antar berbagai bidang ilmu sering menghasilkan 
    temuan yang revolusioner dan tidak terduga.
```

### Prompt untuk AI (Setelah Kamu Mencoba Sendiri)

```
Here are my translations. Compare them with the "ideal" 
translations. Rate each 1-10 and explain differences:

My translations:
1. [your translation]
2. [your translation]
...

For each sentence, provide:
1. My translation
2. Ideal translation  
3. Score (1-10)
4. Key difference explanation
5. A more natural/advanced alternative
```

### Contoh Perbandingan

```
Kalimat 1:
Kamu: "Despite the uncertain weather, we decided to continue 
       our trip to the mountain peak."
Ideal: "Despite the unpredictable weather, we decided to proceed 
        with our journey to the mountain summit."
Score: 8/10
Notes: "uncertain" → "unpredictable" lebih natural untuk cuaca
        "continue" → "proceed with" lebih formal
        "trip" → "journey" lebih cocok untuk pendakian
```

### 💡 Tips
- Jangan terlalu terpaku pada "kata per kata" — terjemahkan maknanya
- Perhatikan: idiom, collocations, dan naturalness
- Coba terjemahkan bolak-balik (Inggris→Indonesia) untuk memahami nuansa

---

## Exercise 5: Writing Improvement ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Tulis esai pendek, minta AI improve, lalu bandingkan versi original vs improved.

### Prompt untuk AI

```
I wrote a short essay about "The Importance of Learning English". 
Here it is:

[paste esaimu]

Please:
1. IMPROVE the essay while keeping my main ideas
2. Highlight what you changed and WHY
3. Rate the original (1-10) and the improved version (1-10)
4. Give me 3 specific writing tips based on my weaknesses
5. Rewrite my INTRODUCTION paragraph in 3 different styles:
   a) Academic/formal
   b) Casual/conversational  
   c) Persuasive/emotional
```

### Contoh Perbandingan

```
ORIGINAL (Score: 5/10):
"English is important. Many people need English for work. 
Students should learn English because it useful. In the 
future, English will be more important."

IMPROVED (Score: 8/10):
"English has become an indispensable skill in today''s 
globalized world. As international business continues to 
expand, proficiency in English opens doors to countless 
career opportunities. For students, mastering English is 
no longer optional — it''s a necessity. Looking ahead, the 
demand for English communication skills will only continue 
to grow."

CHANGES:
- Added specific reasons (not just "important")
- Used stronger vocabulary (indispensable, proficiency)
- Added transition phrases
- More developed ideas with supporting details
- Fixed grammar ("it useful" → "it is useful")
```

### 💡 Tips
- **Bandingkan lalu tulis ulang sendiri** — jangan hanya copy improved version
- Catat phrases/structures baru yang kamu suka dari versi improved
- Coba terapkan gaya improved ke topik essay lain

---

## Exercise 6: TOEFL/IELTS Mock Test ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Minta AI membuatkan simulasi tes TOEFL/IELTS sederhana.

### Prompt untuk AI

```
Create a mini IELTS practice test with:
1. Reading section (1 passage, 5 questions)
2. Listening section (transcript + 5 questions)
3. Writing section (1 Task 2 essay prompt)
4. Speaking section (3 Part 1 questions)

Make it intermediate level. After I answer, grade my 
responses and give feedback.
```

### Contoh Reading Passage

```
PASSAGE: "The Rise of Remote Work"

The COVID-19 pandemic accelerated a trend that was already 
underway: the shift to remote work. Before 2020, only about 
5% of full-time workers in developed countries worked primarily 
from home. By mid-2020, that number had jumped to over 40%.

Companies quickly discovered that many roles could be performed 
effectively outside the traditional office. Video conferencing 
tools like Zoom saw explosive growth, with daily meeting 
participants increasing from 10 million in December 2019 to 
300 million by April 2020.

However, the transition wasn''t without challenges. Many workers 
reported feelings of isolation, difficulty separating work from 
personal life, and burnout from the "always connected" culture. 
Studies showed that while individual productivity often increased, 
collaboration and innovation sometimes suffered.

Questions:
1. What percentage worked from home before 2020? (A: 5%, B: 40%, C: 50%)
2. What happened to Zoom usage? 
3. What is ONE challenge of remote work mentioned?
4. What "suffered" according to studies?
5. The word "accelerated" is closest in meaning to...?
```

### 💡 Tips
- Setelah mengerjakan, minta AI menjelaskan jawaban yang salah
- Catat jenis soal yang paling sulit untuk latihan lebih lanjut
- Set target: "Saya ingin skor IELTS X" — AI bisa bantu buat study plan

---

## 📋 Checklist Penyelesaian

- [ ] Exercise 1: Percakapan 10 exchanges + feedback diterima
- [ ] Exercise 2: 5 paragraf ditulis + dikoreksi AI
- [ ] Exercise 3: 20 kata kosakata + quiz sudah dikerjakan
- [ ] Exercise 4: 10 kalimat diterjemahkan + dibandingkan
- [ ] Exercise 5: Esai ditulis, improved, dan dipelajari
- [ ] Exercise 6: Mock test dikerjakan + difeedback

## 🏆 Penilaian

| Aspek | Bobot | Kriteria |
|-------|-------|----------|
| Kelengkapan | 30% | Semua exercise selesai |
| Partisipasi Aktif | 25% | Benar-benar mencoba sebelum minta AI |
| Peningkatan | 20% | Ada perbaikan dari awal ke akhir |
| Konsistensi | 15% | Tidak copy-paste mentah dari AI |
| Inisiatif | 10% | Melakukan latihan tambahan sendiri |

## ⚠️ Common Pitfalls

1. **Langsung pakai AI** — Latihan menulis TANPA bantuan dulu, baru bandingkan
2. **Hanya fokus grammar** — Vocabulary dan naturalness sama pentingnya
3. **Tidak review feedback** — Baca setiap koreksi dan pahami kenapa salah
4. **Tidak praktik speaking** — Coba juga rekam suara dan minta AI menilai pronunciation
5. **Bosan di tengah jalan** — Break setiap 15 menit, ambil minum dulu!

---

> **🚀 Next Level:** Setelah latihan ini, coba nonton film tanpa subtitle Indonesia dan catat kata-kata baru!',
  NULL,
  '{"slug":"16-latihan-bahasa","type":"exercise"}',
  185,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '16-latihan-bahasa',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-16-latihan-bahasa',
  'offering-ai-complete',
  'cb-ai-16-latihan-bahasa',
  'Latihan Modul 16: Bahasa Asing dengan AI',
  '16-latihan-bahasa',
  185,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-17-ai-untuk-osint-research',
  'text',
  'Modul 17: AI untuk OSINT & Research',
  '# 🔍 Modul 17: AI untuk OSINT & Research

> Pelajari cara menggunakan AI untuk riset, verifikasi fakta, dan Open Source Intelligence (OSINT) — skill yang sangat dicari di era informasi!

## 🎯 Tujuan Pembelajaran

Setelah modul ini, Anda akan bisa:
- Menggunakan Perplexity AI dan AI search engine untuk riset mendalam
- Melakukan fact-checking dan verifikasi sumber
- Menjalankan literature review dengan AI
- Melakukan competitive analysis dan market research
- Memantau berita dan tren dengan AI
- Menerapkan workflow riset akademik dengan AI

## 📌 Mengapa AI untuk Riset?

Era informasi berlebihan (*information overload*) membuat riset manual semakin sulit. AI membantu:
- **Mencari** informasi dari ribuan sumber dalam detik
- **Meringkas** paper/artikel panjang menjadi poin-poin kunci
- **Verifikasi** kebenaran klaim dengan cross-referencing
- **Menganalisis** tren dan pola dari data yang banyak

> 💡 **Insight**: Perplexity AI mengutip sumber untuk setiap jawabannya — sangat berbeda dengan ChatGPT yang kadang "hallucinate" tanpa referensi.

## 📖 Bagian 1: Perplexity AI untuk Search

### 1.1 Mengapa Perplexity?

| Fitur | Perplexity AI | Google Search | ChatGPT |
|---|---|---|---|
| Sumber dikutip | ✅ Selalu | ❌ Perlu klik sendiri | ❌ Kadang tidak ada |
| Jawaban langsung | ✅ Ya | ❌ Perlu buka banyak tab | ✅ Ya |
| Real-time info | ✅ Ya | ✅ Ya | ⚠️ Terbatas |
| Follow-up questions | ✅ Ya | ❌ Tidak bisa | ✅ Ya |
| Academic sources | ✅ Ya | ⚠️ Perlu filter manual | ❌ Tidak bisa |

### 1.2 Cara Menggunakan Perplexity

**Langkah Dasar:**
```
1. Buka perplexity.ai
2. Login (opsional, tapi unlimited search dengan akun)
3. Ketik pertanyaan Anda
4. Perplexity akan menjawab + menunjukkan sumber
5. Klik "Related" untuk pertanyaan lanjutan
```

**Tips Perplexity:**
- Gunakan **Focus mode**: Academic, Reddit, YouTube, News, dll
- Gunakan **Pro Search** untuk pertanyaan kompleks (batasan gratis: 5/hari)
- Selalu cek sumber yang dikutik — klik link-nya
- Gunakan follow-up questions untuk menggali lebih dalam

### 1.3 Prompt Perplexity yang Efektif

**Riset pasar:**
```
Apa tren bisnis UMKM Indonesia tahun 2024-2025? 
Berikan data statistik dan sumber yang bisa diverifikasi.
```

**Teknologi terbaru:**
```
Jelaskan dampak AI generatif terhadap industri kreatif di Asia Tenggara.
Sertakan studi kasus dan data pendukung.
```

**Riset akademik:**
```
Apa saja paper terbaru tentang "AI ethics in Southeast Asia" 
yang diterbitkan tahun 2024-2025? Berikan ringkasan masing-masing.
```

## 📖 Bagian 2: Fact-Checking Techniques

### 🛡️ SIFT Method Visual

```
┌───────────────────────────────────────────────────────────────┐
│              🛡️ SIFT FACT-CHECKING METHOD                     │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │  🛑 S — STOP                                           │   │
│  │     "Apakah klaim ini butuh verifikasi?"               │   │
│  └───────────────────────────┬───────────────────────────┘   │
│                              │                               │
│                              ↓                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │  🔍 I — INVESTIGATE THE SOURCE                        │   │
│  │     "Siapa penulis/situs ini? Kredibelkah?"            │   │
│  └───────────────────────────┬───────────────────────────┘   │
│                              │                               │
│                              ↓                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │  📚 F — FIND BETTER COVERAGE                          │   │
│  │     "Apakah sumber lain melaporkan hal yang sama?"     │   │
│  └───────────────────────────┬───────────────────────────┘   │
│                              │                               │
│                              ↓                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │  🔗 T — TRACE CLAIMS TO ORIGINAL                      │   │
│  │     "Dari mana klaim ini pertama kali muncul?"         │   │
│  └───────────────────────────────────────────────────────┘   │
│                                                               │
│  ✅ VERIFIED  |  ⚠️ UNVERIFIED  |  ❌ FALSE  |  🔄 MISLEADING │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **SIFT = Stop sebelum share!** Kembangkan kebiasaan ini untuk melawan misinformasi.

### 2.1 Framework SIFT untuk Fact-Checking

| Langkah | Arti | Contoh Prompt AI |
|---|---|---|
| **S**top | Berhenti sebelum share | "Apakah klaim ini butuh verifikasi?" |
| **I**nvestigate the source | Cek sumber | "Siapa penulis/situs ini? Apakah kredibel?" |
| **F**ind better coverage | Cari sumber lain | "Apakah sumber lain melaporkan hal yang sama?" |
| **T**race claims | Telusuri klaim ke sumber asal | "Dari mana klaim ini pertama kali muncul?" |

### 2.2 Prompt Fact-Checking dengan AI

**Prompt verifikasi berita:**
```
Saya menemukan klaim berikut: "[KLAIM]"

Tolong bantu verifikasi:
1. Apakah ada sumber primer untuk klaim ini?
2. Apakah outlet berita kredibel lain melaporkan hal yang sama?
3. Apakah ada data statistik yang mendukung atau membantah?
4. Apakah ada konflik kepentingan dari sumber pertama?
5. Verdict: Likely True / Unverified / Likely False / Misleading
```

**Prompt untuk cek statistik:**
```
Saya melihat klaim: "[STATISTIK_KLAIM]"

Bantu saya verifikasi:
1. Apakah angka ini realistis berdasarkan data terbaru?
2. Dari mana angka ini pertama kali dipublikasikan?
3. Apakah ada survei/riset resmi yang menyebut angka serupa?
4. Apakah ada konteks yang hilang dari klaim ini?
```

### 2.3 Sumber Verifikasi yang Kredibel

| Kategori | Sumber Kredibel | Contoh |
|---|---|---|
| **Data Pemerintah** | BPS, Kemenkes, Bank Indonesia | bps.go.id, kemenkes.go.id |
| **Riset Global** | WHO, World Bank, IMF, UN | who.int, worldbank.org |
| **Akademik** | Google Scholar, JSTOR, arXiv | scholar.google.com |
| **Jurnalistik** | Kompas, Tempo, Reuters, AP | kompas.com, tempo.co |
| **Faktual** | Snopes, FactCheck.org, Turnbackhoax | snopes.com, turnbackhoax.id |

## 📖 Bagian 3: Source Verification

### 📊 Source Evaluation Matrix

```
┌───────────────────────────────────────────────────────────────┐
│              📊 SOURCE EVALUATION MATRIX                      │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│              RELEVANCE                                       │
│              ↑                                                │
│   HIGH       │  ⚠️ USE WITH      │  ✅ BEST SOURCE           │
│              │     CAUTION       │     (Use directly)        │
│              │  Credible but     │  Credible & relevant      │
│              │  not directly     │  to your topic            │
│              │  related          │                           │
│  ───────────┼───────────────────┼──────────────────────────  │
│   LOW        │  ❌ AVOID          │  ⚠️ CONTEXT ONLY          │
│              │     (Don''t use)  │     (Background only)     │
│              │  Not credible     │  Relevant but not         │
│              │  and not relevant │  from trusted source      │
│              │                   │                           │
│              └───────────────────┼──────────────────────────→│
│                                  LOW              HIGH       │
│                                  CREDIBILITY                 │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **Selalu cari sumber di kuadran kanan atas** — kredibel DAN relevan!

### 3.1 Checklist Verifikasi Sumber

**Prompt untuk AI:**
```
Evaluasi kredibilitas sumber berikut:
- Nama: [NAMA_SUMBER]
- URL: [URL]
- Topik: [TOPIK]

Evaluasi berdasarkan:
1. Authority — Siapa yang menjalankan situs ini?
2. Accuracy — Apakah informasinya akurat dan terkini?
3. Objectivity — Apakah ada bias atau conflict of interest?
4. Currency — Kapan informasi ini terakhir diperbarui?
5. Coverage — Seberapa lengkap liputannya?
6. Reputation — Apa yang dikatakan orang lain tentang situs ini?

Beri skor 1-10 untuk masing-masing kategori.
```

### 3.2 Red Flags untuk Sumber Tidak Kredibel

| Tanda Bahaya | Contoh | Prompt AI untuk Cek |
|---|---|---|
| **No author** | Artikel tanpa nama penulis | "Cek apakah artikel ini punya penulis yang bisa diverifikasi" |
| **Sensational headlines** | "WAJIB BACA!!!" | "Analisis apakah headline ini clickbait" |
| **No sources cited** | Klaim tanpa referensi | "Apakah klaim ini punya data pendukung?" |
| **URL mencurigakan** | .xyz, .info, typo domain | "Analisis URL ini apakah legitimate" |
| **Publisher mismatch** | Logo berbeda dari aslinya | "Verifikasi apakah ini situs resmi dari [ORGANISASI]" |

## 📖 Bagian 4: Literature Review dengan AI

### 4.1 Workflow Literature Review

### 🔬 Research Workflow Overview

```
┌───────────────────────────────────────────────────────────────┐
│              🔬 RESEARCH WORKFLOW                              │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ❓ QUESTION ──→ 🔍 SEARCH ──→ ✅ VERIFY ──→ 🧩 SYNTHESIZE    │
│       │              │             │              │           │
│       │              │             │              ↓           │
│       │              │             │         📝 WRITE         │
│       │              │             │              │           │
│       │              │             │              ↓           │
│  Define          Find            Cross-       Organize      │
│  research        papers &       reference     themes &      │
│  question        sources        with AI       key findings  │
│  clearly         w/ Perplexity                                │
│                                                               │
│  ┌───────────────────────────────────────────────────────┐   │
│  │ 💡 AI ASSISTED AT EVERY STEP:                         │   │
│  │   Q: ChatGPT helps refine question                    │   │
│  │   S: Perplexity + Google Scholar for discovery        │   │
│  │   V: AI cross-checks and evaluates sources            │   │
│  │   T: AI identifies patterns across papers             │   │
│  │   W: ChatGPT helps structure and draft writing        │   │
│  └───────────────────────────────────────────────────────┘   │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🔄 **Workflow ini berulang** — seringkali Anda kembali ke pertanyaan awal setelah menggali lebih dalam!

```
Langkah Literature Review dengan AI:

1️⃣ TOPIC DEFINITION
   → ChatGPT/Perplexity: Define research scope and key terms

2️⃣ SEARCH
   → Perplexity (Focus: Academic): Find relevant papers
   → Google Scholar: Search with keywords
   → Elicit.com: AI-powered paper discovery

3️⃣ SCREENING
   → ChatGPT: "Summarize this abstract and tell me if it''s 
     relevant to [TOPIC]"

4️⃣ DEEP READ
   → ChatGPT: "Explain this paper in simple terms"
   → Consensus.app: Find related papers

5️⃣ SYNTHESIS
   → ChatGPT: "Compare and contrast these 5 papers on [TOPIC]. 
     What are the common themes and disagreements?"

6️⃣ WRITE
   → ChatGPT: "Help me write a literature review section about [TOPIC] 
     based on these sources"
```

### 4.2 Prompt Literature Review

**Pencarian paper:**
```
I''m researching [TOPIK_PENELITIAN].
Help me find the most cited and relevant papers from [TAHUN]-present.

For each paper, provide:
1. Title and authors
2. Key findings (2-3 sentences)
3. Methodology used
4. Relevance to my research
5. How to access (free PDF link if available)

Also suggest: what keywords should I use for further searches?
```

**Analisis paper:**
```
Here''s a research paper:
[PASTE ABSTRACT ATAU FULL TEXT]

Please analyze:
1. Research question — what are they trying to answer?
2. Methodology — is it sound? Any limitations?
3. Key findings — what did they discover?
4. Strengths — what did they do well?
5. Weaknesses — what could be improved?
6. Relevance — how does this connect to [TOPIC_ANDA]?
7. Citation-worthy quotes — which sentences are worth citing?
```

**Comparative analysis:**
```
Compare these 3 approaches to [TOPIC]:
Paper 1: [RINGKASAN_1]
Paper 2: [RINGKASAN_2]
Paper 3: [RINGKASAN_3]

Create a comparison table with:
- Methodology
- Sample size
- Key findings
- Limitations
- Year published
- Which is most relevant to [CONTEXT_ANDA]
```

### 4.3 Tools Academic Research

| Tool | Fungsi | Gratis? | URL |
|---|---|---|---|
| **Perplexity AI** | AI search dengan citation | ✅ Ya | perplexity.ai |
| **Elicit** | AI research assistant | ✅ Freemium | elicith.com |
| **Consensus** | Scientific paper search | ✅ Freemium | consensus.app |
| **Semantic Scholar** | Paper search & citation | ✅ Ya | semanticscholar.org |
| **Connected Papers** | Visual paper graph | ✅ Freemium | connectedpapers.com |
| **Research Rabbit** | Literature discovery | ✅ Ya | researchrabbit.ai |
| **Scite.ai** | Citation analysis | ✅ Freemium | scite.ai |

## 📖 Bagian 5: Competitive Analysis dengan AI

### 5.1 Prompt Competitive Analysis

**Analisis kompetitor:**
```
Saya bisnis [JENIS_BISNIS] di [LOKASI].

Bantu saya analisis kompetitor:
1. Siapa 5 kompetitor utama di [PASAR]?
2. Apa keunggulan dan kekurangan masing-masing?
3. Berapa range harga mereka?
4. Channel marketing apa yang mereka gunakan?
5. Review pelanggan mereka (positive & negative)?
6. Peluang apa yang belum mereka garap?
```

**SWOT dengan AI:**
```
Bantu saya buat analisis SWOT untuk bisnis [NAMA_BISNIS]:
- Industri: [INDUSTRI]
- Target market: [TARGET]
- Kompetitor utama: [NAMA_KOMPETITOR]

Buatkan SWOT analysis yang realistis berdasarkan data pasar.
Untuk setiap poin, berikan evidence atau data pendukung.
```

### 5.2 Competitive Analysis Framework

| Aspek | Data yang Dikumpulkan | Prompt AI |
|---|---|---|
| **Produk/Service** | Fitur, harga, kualitas | "Compare products from [KOMPETITOR_A] vs [KOMPETITOR_B]" |
| **Marketing** | Channel, konten, budget | "Analyze the marketing strategy of [KOMPETITOR]" |
| **Review** | Sentimen pelanggan | "Summarize customer reviews for [KOMPETITOR] from Google/Tokopedia" |
| **SEO** | Ranking, keywords | "What keywords does [KOMPETITOR] rank for?" |
| **Social Media** | Followers, engagement | "Analyze the social media strategy of [KOMPETITOR]" |

## 📖 Bagian 6: Market Research dengan AI

### 6.1 Market Research Prompt

```
Saya ingin memulai bisnis [JENIS_BISNIS] di [LOKASI].

Bantu saya riset pasar:
1. Ukuran pasar (TAM, SAM, SOM) untuk [INDUSTRI] di Indonesia
2. Target demografis dan behavior konsumen
3. Tren pasar 2024-2025
4. Analisis demand dan supply
5. Harga pasar (range dan average)
6. Barrier to entry
7. Rekomendasi positioning

Gunakan data dan sumber yang bisa diverifikasi.
```

### 6.2 Customer Research

```
Bantu saya memahami target customer untuk [PRODUK/_SERVICE]:

1. Persona detail: usia, pekerjaan, income, interest, pain points
2. Customer journey: dari aware sampai purchase
3. Keputusan beli: faktor apa yang paling dipertimbangkan?
4. Channel: dimana mereka cari informasi?
5. Competitor alternatives: apa yang sudah mereka pakai?
6. Willingness to pay: berapa range harga yang reasonable?

Buat dalam format yang bisa langsung saya presentasikan.
```

### 6.3 Market Research Data Sources

| Sumber | Data Tersedia | Akses |
|---|---|---|
| **BPS (Badan Pusat Statistik)** | Data demografi, ekonomi Indonesia | bps.go.id |
| **World Bank Open Data** | Data global perbandingan | data.worldbank.org |
| **Statista** | Statistik industri global | statista.com |
| **Google Trends** | Tren pencarian | trends.google.com |
| **SimilarWeb** | Analisis website traffic | similarweb.com |
| **Social Blade** | Statistik YouTube/social media | socialblade.com |

## 📖 Bagian 7: News Monitoring dengan AI

### 7.1 Setup News Monitoring

**Prompt untuk ringkasan berita:**
```
Ringkas 5 berita terbaru tentang [TOPIK] dari hari ini.
Untuk berita:
1. Headline
2. Sumber & tanggal
3. Ringkasan 2-3 kalimat
4. Dampak terhadap [INDUSTRI/BISNIS_ANDA]
5. Sentimen: Positive / Neutral / Negative
```

**Prompt untuk tren analysis:**
```
Analisis tren berita tentang [TOPIK] dari 3 bulan terakhir:
1. Topik mana yang paling sering muncul?
2. Apakah ada eskalasi atau de-eskalasi?
3. Siapa aktor/organisasi yang paling aktif?
4. Apakah ada pola atau prediksi yang bisa diambil?
5. Bagaimana ini mempengaruhi [BIDANG_ANDA]?
```

### 7.2 Tools News Monitoring

| Tool | Fitur | Gratis? |
|---|---|---|
| **Google News** | Agregasi berita, personalisasi | ✅ Ya |
| **Feedly** | RSS reader + AI summary | ✅ Freemium |
| **Perplexity** | AI-powered news search | ✅ Ya |
| **Mention** | Brand monitoring | Freemium |
| **Google Alerts** | Email alerts untuk keyword | ✅ Ya |

### 7.3 Google Alerts + AI Workflow

```
Setup Google Alerts untuk keyword bisnis/riset Anda:

1. Buka google.com/alerts
2. Buat alert untuk:
   - "[NAMA_BISNIS]"
   - "[INDUSTRI] Indonesia 2025"
   - "[KOMPETITOR]"
   - "[TOPIK_PENELITIAN]"
3. Set frequency: Harian
4. Set email: email Anda

Setiap dapat alert:
- Paste ke ChatGPT/Perplexity
- Minta ringkasan & analisis dampak
- Simpan yang relevan untuk riset Anda
```

## 📖 Bagian 8: Academic Research Workflow

### 8.1 Workflow Lengkap

```
Phase 1: Definisi (Hari 1)
├── Brainstorm topik dengan ChatGPT
├── Refine research question
├── Identifikasi keyword untuk search
└── Buat outline sederhana

Phase 2: Discovery (Hari 2-3)
├── Perplexity: cari overview & survey papers
├── Google Scholar: cari paper spesifik
├── Elicit: temukan paper terkait
└── Simpan 20-30 paper potensial

Phase 3: Screening (Hari 4-5)
├── Baca abstract satu per satu
├── ChatGPT: summarize & assess relevance
├── Filter ke 10-15 paper yang paling relevan
└── Download PDF

Phase 4: Deep Analysis (Hari 6-8)
├── Baca full text paper
├── ChatGPT: explain complex sections
├── Buat summary per paper
└── Identifikasi themes & patterns

Phase 5: Synthesis & Writing (Hari 9-10)
├── ChatGPT: help organize themes
├── Write literature review
├── ChatGPT: review & improve writing
└── Finalize dengan citation
```

### 8.2 Research Documentation Template

```
Journal Entry: [Tanggal]

Research Question: [Pertanyaan penelitian]
Status: [Discovery/Screening/Analysis/Writing]

Papers Hari Ini:
1. [Judul Paper]
   - Penulis: 
   - Temuan utama:
   - Relevansi: Tinggi/Sedang/Rendah
   - Kutipan yang menarik:

Insight Hari Ini:
- [Insight 1]
- [Insight 2]

Pertanyaan yang Muncul:
- [Pertanyaan 1]
- [Pertanyaan 2]

Next Steps:
- [ ] [Task 1]
- [ ] [Task 2]
```

## 📖 Bagian 9: Prompt Templates untuk Research

### Template General Research
```
Research Topic: [TOPIK]
Purpose: [TUJUAN_RISET]
Audience: [SIAPA_YANG_MEMBACA]
Depth: [Overview / Medium / Deep Dive]

Please help me:
1. Define the research scope
2. List key questions to investigate
3. Suggest credible sources
4. Create an outline
5. Identify potential biases to watch for
```

### Template Investigative Research
```
I''m investigating [ISU/TOPIK].

Please help me:
1. Map the key players involved
2. List what''s known (with sources)
3. Identify what''s unknown or disputed
4. Find the original source of [KLAIM]
5. Check for contradictions or inconsistencies
6. Provide a timeline of events

Be critical and note when information is uncertain.
```

### Template Business Research
```
Context: [DESKRIPSI_BISNIS]
Decision to make: [KEPUTUSAN_YANG_HARUS_DIAMBIL]

Please research and provide:
1. Industry overview and trends
2. Competitor landscape (top 5)
3. Customer insights and data
4. Regulatory considerations
5. Risk factors
6. Recommended actions with evidence

Prioritize data-driven insights over opinions.
```

## 💡 Tips & Best Practices

1. **Selalu verifikasi sumber** — Jangan langsung percaya jawaban AI
2. **Gunakan multiple sumber** — Cross-check dengan 3+ sumber berbeda
3. **Cek tanggal** — Informasi bisa sudah usang, pastikan terbaru
4. **Perhatikan bias** — Sumber punya bias, termasuk AI itu sendiri
5. **Simpan jejak riset** — Catat semua sumber yang digunakan
6. **Gunakan Perplexity untuk real-time** — ChatGPT untuk analisis
7. **Document everything** — Buat research log untuk setiap proyek

## 🔑 Key Takeaways

- Perplexity AI adalah search engine terbaik untuk riset — selalu mengutip sumber
- Fact-checking membutuhkan framework (SIFT) — tidak cukup hanya googling
- Literature review bisa dipercepat 3-5x dengan bantuan AI tools
- Competitive analysis dan market research sangat terbantu dengan AI
- Selalu cross-verify informasi dari AI dengan sumber primer
- Workflow riset yang terstruktur menghasilkan output yang lebih berkualitas

## ✏️ Practice Exercises

### Exercise 1: Fact-Check Challenge
Temukan 3 klaim viral dari media sosial minggu ini:
- Gunakan framework SIFT untuk memverifikasi masing-masing
- Gunakan Perplexity untuk mencari sumber alternatif
- Buat laporan singkat: klaim, verifikasi, verdict

### Exercise 2: Mini Literature Review
Pilih topik yang Anda minati:
- Cari 5 paper menggunakan Perplexity (Focus: Academic)
- Minta ChatGPT merangkum masing-masing
- Buat comparison table sederhana
- Tulis paragraf synthesis 200 kata

### Exercise 3: Competitive Analysis
Analisis 3 brand/minimarket di kota Anda:
- Kumpulkan info: produk, harga, lokasi, review
- Gunakan AI untuk analisis SWOT
- Identifikasi peluang yang belum dimanfaatkan
- Presentasikan hasilnya (bisa dalam format slide)

### Exercise 4: News Trend Analysis
Pilih topik berita minggu ini:
- Kumpulkan 10 artikel dari sumber berbeda
- Gunakan AI untuk analisis sentimen
- Buat timeline peristiwa
- Identifikasi pola dan prediksi

### Exercise 5: Personal Research Project
Lakukan riset mini tentang karier impian Anda:
- Gunakan Perplexity untuk overview industri
- Riset gaji dan skill yang dibutuhkan
- Cari paper tentang tren masa depan bidang tersebut
- Buat rencana pengembangan diri 1 tahun

## 🔗 Sumber Tambahan

- [BPS Indonesia](https://www.bps.go.id/) — Data statistik Indonesia
- [Google Scholar](https://scholar.google.com/) — Search paper akademik
- [Perplexity AI](https://www.perplexity.ai/) — AI-powered search
- [TurnBackHoax](https://turnbackhoax.id/) — Fact-checking Indonesia
- [Snopes](https://www.snopes.com/) — Fact-checking global
- [OSINT Framework](https://osintframework.com/) — Tools OSINT

---

**⬅️ [Modul 16: AI untuk Bahasa Asing](16-ai-untuk-bahasa-asing.md) | [Modul 18: AI untuk Video & Musik](18-ai-untuk-video-musik.md) ➡️**',
  NULL,
  '{"slug":"17-ai-untuk-osint-research","type":"theory"}',
  190,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '17-ai-untuk-osint-research',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-17-ai-untuk-osint-research',
  'offering-ai-complete',
  'cb-ai-17-ai-untuk-osint-research',
  'Modul 17: AI untuk OSINT & Research',
  '17-ai-untuk-osint-research',
  190,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-17-latihan-research',
  'text',
  'Latihan Modul 17: Research dengan AI',
  '# 🔬 Latihan Modul 17: Research dengan AI

**Durasi Total:** 60–80 menit
**Tools yang Dibutuhkan:** ChatGPT/Claude, Google Scholar, ChatPDF, Perplexity

---

## 🎯 Tujuan Latihan

Setelah menyelesaikan latihan ini, kamu akan mampu:
- Melakukan verifikasi fakta dengan bantuan AI
- Menulis literature review sederhana
- Melakukan analisis kompetitif dan riset pasar
- Menulis research proposal yang terstruktur
- Mengidentifikasi bias dalam konten berita

---

## Exercise 1: Faktual Check ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Verifikasi 10 klaim berikut. Untuk setiap klaim, cari tahu: **Benar, Salah, atau Butuh Konteks?**

### Klaim yang Harus Diverifikasi

```
1. "Indonesia adalah negara kepulauan terbesar di dunia"

2. "Google didirikan pada tahun 1998"

3. "Manusia hanya menggunakan 10% otak mereka"

4. "Vitamin C bisa menyembuhkan pilek"

5. "Bumi berputar 360 derajat dalam 24 jam"

6. "Tesla menciptakan listrik"

7. "Lebah madu bisa terbang dengan kecepatan 30 km/jam"

8. "Air mineral dalam kemasan lebih sehat dari air keran"

9. "80% informasi yang diterima otak berasal dari penglihatan"

10. "Indonesia memiliki lebih dari 17.000 pulau"
```

### Prompt untuk AI

```
Tolong verifikasi 10 klaim berikut. Untuk setiap klaim:
1. Status: Benar / Salah / Butuh Konteks / Sebagian Benar
2. Penjelasan singkat (2-3 kalimat)
3. Sumber/referensi yang bisa diakses
4. Fakta yang lebih akurat (jika klaim salah)

Klaim:
1. [klaim]
2. [klaim]
...
```

### Contoh Output yang Diharapkan

```
Klaim 1: "Indonesia adalah negara kepulauan terbesar di dunia"
Status: SEBAGIAN BENAR
Penjelasan: Indonesia memiliki jumlah pulau terbanyak (>17.000), 
tetapi istilah "negara kepulauan terbesar" bisa merujuk pada 
luas wilayah laut atau jumlah pulau. Swedia sering disebut 
sebagai negara kepulauan terbesar berdasarkan luas total.
Sumber: CIA World Factbook

Klaim 4: "Vitamin C bisa menyembuhkan pilek"
Status: SALAH
Penjelasan: Penelitian menunjukkan vitamin C tidak menyembuhkan 
pilek, tetapi DAPAT mengurangi durasi pilek sekitar 8% pada 
orang dewasa. Efeknya lebih signifikan pada orang yang stres 
fisik. Thomas Edison memopulerkan mitos ini tahun 1970-an.
Sumber: Cochrane Review (Hemilä & Chalker, 2013)
```

### 💡 Tips
- **Jangan hanya terima jawaban AI** — cari sumber sekunder untuk konfirmasi
- Perhatikan perbedaan "fakta" vs "opini populer"
- Klaim yang paling berbahaya adalah yang **hampir benar** (sebagian benar)

---

## Exercise 2: Literature Review ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Tulis literature review singkat tentang 3 topik berikut (masing-masing 1 paragraf).

### Topik yang Harus Dijelajahi

| No | Topik | Sumber Minimal |
|----|-------|----------------|
| 1 | Dampak AI terhadap lapangan kerja | 3 sumber |
| 2 | Efektivitas belajar online vs offline | 3 sumber |
| 3 | Perubahan iklim di Indonesia | 3 sumber |

### Prompt untuk AI

```
Tolong bantu saya menulis literature review tentang 
"[topik]" dengan ketentuan:

1. Temukan 3-5 sumber relevan (jurnal, artikel, atau laporan)
2. Untuk setiap sumber: judul, penulis, tahun, poin utama
3. Buat sintesis dalam 1 paragraf (150-200 kata) yang 
   menghubungkan temuan dari semua sumber
4. Identifikasi GAP atau topik yang belum banyak diteliti
5. Gunakan format sitasi sederhana: (Penulis, Tahun)

Sumber harus dari 5 tahun terakhir (2020-2025).
```

### Contoh Format Literature Review

```
TOPIK: Dampak AI terhadap Lapangan Kerja

Sumber yang Ditemukan:
1. Frey & Osborne (2023) - "The Future of Employment Revisited" 
   - 47% pekerjaan berisiko otomatisasi dalam 20 tahun
   
2. McKinsey Global Institute (2023) - "The State of AI" 
   - AI akan创造 97 juta pekerjaan baru namun menghapus 85 juta 
   
3. World Economic Forum (2024) - "Future of Jobs Report" 
   - Skill yang paling dibutuhkan: critical thinking, creativity

SINTESIS:
Berbagai penelitian menunjukkan bahwa AI tidak sekadar 
menggantikan pekerjaan, tetapi mentransformasi sifat pekerjaan 
(Frey & Osborne, 2023). McKinsey (2023) memperkirakan adanya 
net gain 12 juta pekerjaan, sementara WEF (2024) menekankan 
pentingnya skill adaptif. Gap yang teridentifikasi: dampak AI 
di negara berkembang masih kurang diteliti.

GAP: Perlu penelitian tentang adaptasi workforce Indonesia 
dalam menghadapi otomatisasi AI.
```

### 💡 Tips
- Gunakan [Google Scholar](https://scholar.google.com) untuk cari sumber asli
- Jangan hanya deskripsi satu per satu — **sintesis** artinya menghubungkan ide-ide
- Perhatikan tahun publikasi — prioritaskan yang terbaru

---

## Exercise 3: Competitive Analysis ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Bandingkan 2 produk/aplikasi sejenis dengan framework analisis sederhana.

### Pilihan Topik

| No | Pasangan Produk | Aspek Analisis |
|----|----------------|----------------|
| 1 | Gojek vs Grab | Fitur, harga, UX |
| 2 | ChatGPT vs Claude | Kemampuan, pricing, fitur |
| 3 | Canva vs Figma | Target user, fitur, pricing |
| 4 | Spotify vs Apple Music | Konten, harga, fitur |

### Prompt untuk AI

```
Buat competitive analysis antara [Produk A] vs [Produk B] 
dengan framework berikut:

1. OVERVIEW: Deskripsi singkat masing-masing produk
2. TARGET USER: Siapa pengguna utamanya?
3. KEY FEATURES: 5 fitur utama masing-masing (tabel perbandingan)
4. PRICING: Model pricing dan perbandingan
5. STRENGTHS: Keunggulan masing-masing (3 poin)
6. WEAKNESSES: Kelemahan masing-masing (3 poin)
7. SWOT: Mini SWOT untuk masing-masing
8. RECOMMENDATION: Rekomendasi untuk user tertentu

Format sebagai tabel perbandingan yang mudah dibaca.
```

### Contoh Output (Tabel Perbandingan)

```
| Aspek | ChatGPT | Claude |
|-------|---------|--------|
| Developer | OpenAI | Anthropic |
| Model terbaru | GPT-4o | Claude 4 |
| Context window | 128K token | 200K token |
| Creative writing | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Coding | ⭐⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Analysis | ⭐⭐⭐⭐ | ⭐⭐⭐⭐⭐ |
| Bahasa Indonesia | ⭐⭐⭐⭐ | ⭐⭐⭐⭐ |
| Free tier | ✅ Terbatas | ✅ Terbatas |
| Pro pricing | $20/bulan | $20/bulan |
```

### 💡 Tips
- Pilih produk yang kamu gunakan sehari-hari agar analisisnya bermakna
- Jangan hanya rating — beri **alasan** untuk setiap rating
- Buat rekomendasi spesifik: "Pilih X jika kamu butuh Y"

---

## Exercise 4: Market Research ⭐⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Lakukan riset target pasar untuk produk/aplikasi buatan sendiri (bisa ide sederhana).

### Prompt untuk AI

```
Saya ingin membuat [deskripsi produk/aplikasi sederhana]. 
Tolong bantu saya melakukan market research:

1. TARGET MARKET: Siapa target user-nya? (demografi, 
   psikografi, perilaku)
2. MARKET SIZE: Estimasi pasar (seberapa besar demand-nya?)
3. COMPETITOR: Siapa yang sudah menyediakan layanan serupa?
4. USP: Apa yang bisa membuat produk saya BERBEDA?
5. PAIN POINT: Masalah apa yang saya selesaikan?
6. SWOT ANALYSIS: Analisis singkat
7. RECOMMENDASI: 3 langkah awal yang harus saya ambil

Contoh produk: Aplikasi belajar Bahasa Jepang untuk 
pelajar SMA Indonesia dengan metode gamifikasi.
```

### Contoh Output yang Diharapkan

```
TARGET MARKET:
- Usia: 15-18 tahun (SMA)
- Lokasi: Indonesia (kota besar & menengah)
- Motivasi: Persiapan kuliah di Jepang, anime culture, 
  pekerjaan di perusahaan Jepang
- Perilaku: Aktif di media sosial, suka game, belajar 
  melalui aplikasi mobile

MARKET SIZE:
- +5 juta pelajar SMA di Indonesia
- ~200.000 tertarik belajar Bahasa Jepang
- Market potensial: Rp 50-100 miliar/tahun

COMPETITOR:
1. Duolingo (general, bahasa Jepang dasar)
2. WaniKani (Kanji fokus)
3. LingoDeer (lebih ke grammar)

USP POTENSIAL:
- Konten tersusun sesuai kurikulum SMA Indonesia
- Gamifikasi dengan anime references
- Komunitas sesama pelajar Indonesia
```

### 💡 Tips
- Mulai dari masalah yang kamu sendiri alami
- Riset bukan hanya data angka — juga **validasi** langsung ke calon user
- Jangan sempurna: yang penting ada **starting point** yang jelas

---

## Exercise 5: Buat Research Proposal ⭐⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat research proposal sederhana (1-2 halaman) dengan bantuan AI.

### Struktur Research Proposal

```markdown
# Research Proposal

## 1. Judul
[Judul yang spesifik dan deskriptif]

## 2. Latar Belakang (2-3 paragraf)
- Apa masalah yang ingin diteliti?
- Mengapa topik ini penting?

## 3. Rumusan Masalah
- Apa pertanyaan penelitian utama?

## 4. Tujuan Penelitian
- Apa yang ingin dicapai?

## 5. Tinjauan Pustaka Singkat
- 3 sumber utama yang relevan

## 6. Metodologi
- Metode apa yang digunakan?
- Siapa subjek penelitian?

## 7. Jadwal Penelitian
- Timeline sederhana

## 8. Daftar Pustaka
- Minimal 3 referensi
```

### Prompt untuk AI

```
Bantu saya membuat research proposal sederhana dengan judul:
"[Judul pilihan]"

Isi proposal harus:
- 1-2 halaman saja (tidak panjang)
- Menggunakan bahasa Indonesia yang baik
- Memiliki metodologi yang REALISTIS untuk pelajar SMA
- Termasuk timeline 4-8 minggu

Tolong isi semua bagian dan beri saran perbaikan.
```

### 💡 Tips
- Topik harus spesifik: "Dampak screen time terhadap kualitas tidur siswa SMA di Jakarta" (bukan "Dampak gadget terhadap anak")
- Metodologi harus **bisa dilakukan** — jangan minta data dari 10.000 responden
- Proposal yang baik menjawab: APA, MENGAPA, BAGAIMANA

---

## Exercise 6: Analisis Berita ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Pilih 1 artikel berita dan identifikasi potensi bias di dalamnya.

### Prompt untuk AI

```
Berikut adalah artikel berita berjudul "[judul artikel]". 
Tolong analisis menggunakan framework berikut:

1. HEADLINE ANALYSIS: Apakah headline netral atau loaded?
2. SOURCE: Siapa penulisnya? Apakah ada conflict of interest?
3. WORD CHOICE: Kata-kata yang mengandung emosi/bias
4. FRAMING: Apa yang DITAMPILKAN vs yang DITINGGALKAN?
5. QUOTES: Siapa yang diwawancarai? Apakah seimbang?
6. DATA: Apakah data yang digunakan lengkap dan konteksnya?
7. OVERALL BIAS RATING: Netral / Sedikit Bias / Sangat Bias
8. ALTERNATIVE PERSPECTIVE: Bagaimana versi lain ceritanya?

Artikel:
[paste artikel di sini]
```

### Contoh Analisis

```
ARTIKEL: "Ponsel Pintar Membuat Anak Semakin Bodoh, Kata Pakar"

HEADLINE ANALYSIS: 
🔴 SANGAT BIASED — menggunakan kata "bodoh" yang emosional
   Headline yang lebih netral: "Penggunaan Ponsel Berlebihan 
   Dikaitkan dengan Penurunan Fokus Anak"

WORD CHOICE:
- "membuat... bodoh" → framing negatif absolut
- "kata pakar" → siapa pakarnya? tidak disebutkan nama
- Seharusnya: "berpotensi mempengaruhi"

FRAMING:
- Yang ditampilkan: dampak negatif
- Yang ditinggalkan: manfaat pendidikan dari ponsel

OVERALL: Sangat Bias (2/5 Netral)
```

### 💡 Tips
- Pilih artikel dari sumber yang **berbeda-beda** — bandingkan cara mereka menulis topik sama
- Bias bukan selalu "salah" — tapi penting untuk **mengenalinya**
- Praktikkan: baca 3 berita tentang topik yang sama dari 3 media berbeda

---

## 📋 Checklist Penyelesaian

- [ ] Exercise 1: 10 klaim diverifikasi + sumber disertakan
- [ ] Exercise 2: 3 literature review ditulis (masing-masing 1 paragraf)
- [ ] Exercise 3: Competitive analysis 2 produk selesai
- [ ] Exercise 4: Market research untuk produk/ide sudah dibuat
- [ ] Exercise 5: Research proposal lengkap 1-2 halaman
- [ ] Exercise 6: Analisis bias 1 artikel berita

## 🏆 Penilaian

| Aspek | Bobot | Kriteria |
|-------|-------|----------|
| Kelengkapan | 30% | Semua exercise selesai |
| Kualitas Sumber | 25% | Sumber kredibel dan relevan |
| Kritis Analisis | 20% | Tidak sekadar terima mentah dari AI |
| Kedalaman | 15% | Analisis lebih dari sekadar permukaan |
| Kreativitas | 10% | Topik pilihan yang menarik |

## ⚠️ Common Pitfalls

1. **AI hallucinasi** — Selalu verifikasi fakta dari AI ke sumber asli
2. **Plagiarisme** — Tulis ulang ide dengan kata-kata sendiri, sertakan sitasi
3. **Sumber tidak kredibel** — Hindari blog pribadi; prioritaskan jurnal, media nasional
4. **Literature review = daftar sumber** — Harus ada **sintesis** (penghubung ide)
5. **Bias tidak disadari** — Bahkan AI pun punya bias — cross-check dengan multiple AI

---

> **🚀 Next Level:** Buat research report lengkap 5 halaman tentang topik yang kamu minati dan presentasikan di depan teman!',
  NULL,
  '{"slug":"17-latihan-research","type":"exercise"}',
  195,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '17-latihan-research',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-17-latihan-research',
  'offering-ai-complete',
  'cb-ai-17-latihan-research',
  'Latihan Modul 17: Research dengan AI',
  '17-latihan-research',
  195,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-18-ai-untuk-video-musik',
  'text',
  'Modul 18: AI untuk Video & Musik',
  '# 🎬 Modul 18: AI untuk Video & Musik

> Buat video profesional, musik original, dan podcast berkualitas dengan bantuan AI — semua tools-nya gratis atau murah!

## 🎯 Tujuan Pembelajaran

Setelah modul ini, Anda akan bisa:
- Mengedit video dengan bantuan AI (CapCut, Runway, Pika)
- Menulis script video yang engaging
- Membuat thumbnail menarik dengan AI
- Menghasilkan musik original dengan Suno/Udio
- Memproduksi podcast dengan AI assist
- Merencanakan content calendar

## 📌 Mengapa AI untuk Video & Musik?

Industri konten bergerak cepat. AI membantu:
- **Mempercepat produksi** — Dari ide ke publish dalam hitungan jam
- **Menurunkan biaya** — Tidak perlu studio mahal
- **Meningkatkan kualitas** — AI-powered editing, color grading, audio
- **Mengatasi writer''s block** — AI membantu brainstorm ide & script

> 💡 **Insight**: Content creator yang menggunakan AI tools bisa menghasilkan konten 3-5x lebih cepat dibanding workflow manual.

### 🎬 Video Production Pipeline

```
┌───────────────────────────────────────────────────────────────┐
│              🎬 VIDEO PRODUCTION PIPELINE                     │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  💡 PLAN ──→ 📝 SCRIPT ──→ 🎥 RECORD ──→ ✂️ EDIT ──→ 🚀 PUBLISH │
│     │            │              │              │              │
│     ↓            ↓              ↓              ↓              │
│  ┌──────┐    ┌──────┐     ┌──────┐     ┌──────┐            │
│  │ChatGPT│   │ChatGPT│    │  HP / │     │CapCut│             │
│  │ Ide & │   │Outline│    │Camera │     │Descript│           │
│  │ Topic │   │& Cue  │    │Screen │     │DaVinci│           │
│  │Brain- │   │Cards  │    │Record │     │Effects│            │
│  │ storm │   │       │    │       │     │Export │            │
│  └──────┘    └──────┘     └──────┘     └──────┘            │
│                                                               │
│  📊 Total: ~65 menit untuk video berkualitas!                │
│  ⚡ Dengan AI: Hemat 60-70% waktu dibanding manual            │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **Script dulu, record sesudah** — lebih efisien dari improvisasi!

### 1.1 Tools Video Editing AI

| Tool | Fitur Utama | Platform | Gratis? |
|---|---|---|---|
| **CapCut** | Auto captions, effects, transitions, AI script | Web/Mobile/Desktop | ✅ Ya |
| **Runway ML** | Text-to-video, image-to-video, inpainting | Web | ✅ Freemium |
| **Pika Labs** | Text-to-video, image animation | Web | ✅ Freemium |
| **DaVinci Resolve** | Professional editing + AI tools | Desktop | ✅ Ya |
| **Descript** | Text-based video editing, filler word removal | Web/Desktop | ✅ Freemium |
| **Clipchamp** | Microsoft''s video editor + AI | Web | ✅ Ya |

### 1.2 CapCut AI Features

CapCut adalah editor video **gratis** paling powerful untuk creator Indonesia.

**Fitur AI CapCut:**
```
✅ Auto Captions — Generate subtitle otomatis dari audio
✅ AI Script — Generate script dari prompt
✅ Text-to-Speech — Suara AI untuk narasi
✅ Smart Resize — Convert landscape ke portrait otomatis
✅ Background Remover — Hapus background video
✅ AI Effects — Efek visual otomatis
✅ Auto Beat Sync — Sinkronisasi video dengan musik
```

**Workflow CapCut AI:**
```
1. Import footage
2. Gunakan "Auto Captions" untuk subtitle
3. Edit script: hapus filler words
4. Tambah transitions & effects
5. Export dalam format yang sesuai platform
```

### 1.3 AI Video Generation

**Runway ML — Text to Video:**
```
Prompt untuk generate video:
"A cinematic shot of a busy Indonesian street market at sunset, 
warm golden lighting, people walking, colorful stalls, 
handheld camera movement, 4K quality"

Settings:
- Duration: 4 seconds
- Camera: Pan left
- Style: Cinematic
```

**Pika Labs — Image to Video:**
```
Upload gambar, lalu berikan prompt:
"Animate this image: add subtle wind movement to the trees, 
gentle water ripples, birds flying in the distance, 
golden hour lighting"

Prompt untuk product showcase:
"Product rotating slowly on a clean white background, 
professional studio lighting, 
subtle reflections on surface"
```

### 1.4 Perbandingan Tools Video AI

| Kebutuhan | Tool Terbaik | Alasan |
|---|---|---|
| **Vlog YouTube** | CapCut + DaVinci | Gratis, auto captions, pro features |
| **Short-form (TikTok/Reels)** | CapCut Mobile | Templates trending, effects banyak |
| **AI-generated video** | Runway ML | Kualitas terbaik untuk text-to-video |
| **Product showcase** | Pika Labs | Bagus untuk animasi produk dari foto |
| **Podcast video** | Descript | Text-based editing sangat cepat |
|| **Presentasi video** | Canva + Gamma | AI slides + animasi otomatis |

### 🧰 Content Creation Tool Ecosystem

```
┌───────────────────────────────────────────────────────────────┐
│              🧰 CONTENT CREATION ECOSYSTEM                    │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌─────────────┐    ┌─────────────┐                          │
│  │ 📝 WRITING   │───→│ 🎨 VISUAL    │                          │
│  │             │    │             │                          │
│  │ ChatGPT     │    │ Canva AI    │                          │
│  │ Claude      │    │ Leonardo.ai │                          │
│  │ Gemini      │    │ Midjourney  │                          │
│  └──────┬──────┘    └──────┬──────┘                          │
│         │                   │                                │
│         ↓                   ↓                                │
│  ┌─────────────┐    ┌─────────────┐                          │
│  │ 🎵 AUDIO     │───→│ 🎬 EDITING   │                          │
│  │             │    │             │                          │
│  │ Suno AI     │    │ CapCut      │                          │
│  │ ElevenLabs  │    │ DaVinci     │                          │
│  │ Udio        │    │ Descript    │                          │
│  └─────────────┘    └─────────────┘                          │
│                                                               │
│  ─────────────────────────────────────────────────────────    │
│  📱 PLATFORMS: YouTube │ TikTok │ Instagram │ Podcast         │
│  ─────────────────────────────────────────────────────────    │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🔗 **Semua tools saling terhubung** — pipeline yang efektif menghubungkan semua tahap!

## 📖 Bagian 2: Script Writing untuk Video

### 2.1 Prompt Script YouTube

```
Buatkan script video YouTube berdurasi [X] menit tentang [TOPIK].

Struktur:
1. Hook (5 detik pertama) — pernyataan menarik atau pertanyaan
2. Intro (10 detik) — perkenalan diri & apa yang akan dibahas
3. Isi utama — 3-5 poin utama dengan penjelasan
4. Call to action — subscribe, like, comment
5. Outro — penutup + teaser video berikutnya

Gaya bahasa: [casual/formal/energik/menyenangkan]
Target audiens: [DESKRIPSI_AUDIENS]
Bahasa: Indonesia

Tambahkan cue untuk B-roll, text overlay, dan music cues.
```

### 2.2 Script Short-Form Content

```
Buatkan script video pendek (60-90 detik) untuk [PLATFORM]:
Platform: [TikTok/Instagram Reels/YouTube Shorts]
Topik: [TOPIK]
Goal: [educate/entertain/sell]

Format:
0-3s: HOOK — buat penonton berhenti scroll
3-15s: SETUP — konteks masalah/ajaran
15-45s: CONTENT — isi utama (tips/cerita/transformasi)
45-60s: CLIMAX — poin terkuat
60-90s: CTA — ajakan bertindak

Gunakan:
- Text overlay cues: [TEXT_1], [TEXT_2]
- Music cues: [UPBEAT/DRAMATIC/CALM]
- Transition cues: [CUT/ZOOM/SWIPE]
```

### 2.3 Script Template untuk Berbagai Format

| Format | Durasi | Hook Strategy | Tone |
|---|---|---|---|
| **YouTube long-form** | 8-20 menit | Pertanyaan provokatif | Informatif + engaging |
| **YouTube Shorts** | 30-60 detik | Visual shock / bold statement | Cepat & punchy |
| **TikTok** | 15-180 detik | Trending audio + twist | Fun & relatable |
| **Instagram Reels** | 15-90 detik | Aesthetic visual + music | Aspirational |
| **Podcast** | 20-60 menit | Teaser cerita menarik | Conversational |
| **Tutorial** | 3-10 menit | "In this video you''ll learn..." | Clear & patient |

## 📖 Bagian 3: Thumbnail Generation dengan AI

### 3.1 Prompt untuk Thumbnail

**Thumbnail YouTube:**
```
Buatkan ide thumbnail YouTube untuk video tentang [TOPIK]:

Format yang saya butuhkan:
1. Deskripsi visual (apa yang harus ada di gambar)
2. Text overlay (max 4-5 kata, font style)
3. Warna dominan
4. Ekspresi wajah (jika ada orang)
5. Komposisi layout

Rules:
- Terlihat jelas di ukuran kecil (mobile)
- Warna kontras yang menarik
- Maksimal 5 kata di thumbnail
- Gunakan angka atau emoji jika memungkinkan
```

**Contoh output:**
```
Thumbnail untuk: "5 Tips AI yang Jarang Diketahui"

Visual: Close-up wajah kaget dengan latar belakang gradasi biru-ungu
Text: "5 TIPS AI! 🤯" — Font bold putih dengan kuning highlight
Warna: Biru tua (#1a1a2e) + kuning (#ffd700) + putih
Ekspresi: Mulut terbuka sedikit, mata lebar
Layout: Wajah di kiri (60%), text di kanan (40%)
```

### 3.2 Tools Thumbnail AI

| Tool | Kegunaan | Gratis? |
|---|---|---|
| **Canva AI** | Template thumbnail + AI generation | ✅ Freemium |
| **Leonardo.ai** | Generate gambar dari prompt | ✅ Freemium |
| **Microsoft Designer** | AI image + template | ✅ Ya |
| **Remove.bg** | Hapus background foto | ✅ Ya |
| **PhotoRoom** | Remove background + effects | ✅ Freemium |
| **ChatGPT DALL-E** | Generate gambar dari deskripsi | ✅ (dengan GPT-4) |

### 3.3 Thumbnail Best Practices

```
DO:
✅ Wajah dengan ekspresi berlebihan (over-acting)
✅ Maksimal 4-5 kata
✅ Warna kontras tinggi
✅ Bisa terbaca di ukuran HP kecil
✅ Konsisten dengan brand Anda

DON''T:
❌ Terlalu banyak text
❌ Background ramai
❌ Warna yang mirip dengan background YouTube
❌ Gambar resolusi rendah
❌ Copy thumbnail orang lain
```

## 📖 Bagian 4: AI Music Generation

### 🎵 Music Generation Workflow

```
┌───────────────────────────────────────────────────────────────┐
│              🎵 MUSIC GENERATION WORKFLOW                      │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  INPUT:                    PROCESS:                OUTPUT:    │
│  ┌──────────────┐        ┌──────────────┐      ┌──────────┐ │
│  │ 🎸 Genre      │───┐    │              │      │          │ │
│  │ (Pop/Rock/    │   │    │   ☀️ SUNO     │      │ 🎶 Lagu   │ │
│  │  Lo-fi/Jazz)  │   │    │   AI        │      │ Original │ │
│  └──────────────┘   │    │              │      │          │ │
│                     │    │  Generate →  │      │ ✅ Ready  │ │
│  ┌──────────────┐   ├───→│  Listen →    │─────→│    to     │ │
│  │ 🎭 Mood       │───┤    │  Refine →    │      │  Use!    │ │
│  │ (Happy/Sad/   │   │    │  Remix       │      │          │ │
│  │  Epic/Chill)  │   │    │              │      └──────────┘ │
│  └──────────────┘   │    │              │                    │
│                     │    └──────────────┘                    │
│  ┌──────────────┐   │                                        │
│  │ 📝 Lyrics     │───┘                                        │
│  │ (Optional)    │                                           │
│  └──────────────┘                                            │
│                                                               │
│  💡 Tips: Mulai tanpa lyrics, tambah lyrics setelah nemu     │
│     melody yang cocok!                                        │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

### 4.1 Suno AI

Suno AI adalah tool terbaik untuk generate musik original dari text prompt.

**Cara menggunakan Suno:**
```
1. Buka suno.com
2. Klik "Create"
3. Pilih "Custom" untuk kontrol penuh
4. Masukkan lyrics + genre/mood description
5. Generate dan pilih hasil terbaik
```

**Prompt Suno yang efektif:**

| Genre | Prompt Description |
|---|---|
| **Pop Indonesia** | `Indonesian pop, upbeat, acoustic guitar, female vocal, catchy melody` |
| **Lo-fi Hip Hop** | `lo-fi hip hop beats, chill, study vibes, soft piano, vinyl crackle` |
| **Corporate** | `corporate motivational, uplifting, piano, strings, professional` |
| **Dramatic** | `cinematic dramatic, orchestral, building tension, epic drums` |
| **Folk** | `Indonesian folk, angklung, gamelan elements, acoustic, warm` |

### 4.2 Udio

Udio adalah alternatif Suno yang juga powerful.

**Fitur Udio:**
- Text-to-music generation
- Extend & remix lagu
- Style transfer dari lagu referensi
- Kualitas vokal yang natural

**Prompt Udio:**
```
[Verse 1]
Matahari terbit di ufuk timur
Semangat baru menanti di depan
Setiap langkah adalah proses
Belajar AI, jadikan bekal hidup

[Chorus]
Yuk belajar, yuk berkembang
Dengan AI, dunia terbuka lebar
Dari nol sampai mahir
Siapapun pasti bisa!

Genre: Pop rock, upbeat, electric guitar + drums
Mood: Energetic, motivating, youthful
```

### 4.3 Perbandingan AI Music Tools

| Tool | Kualitas | Fitur | Gratis? | Kekuatan |
|---|---|---|---|---|
| **Suno AI** | ⭐⭐⭐⭐⭐ | Lyrics + genre, extend, remix | ✅ Freemium | Vokal terbaik |
| **Udio** | ⭐⭐⭐⭐⭐ | Genre + lyrics, style transfer | ✅ Freemium | Style control |
| **AIVA** | ⭐⭐⭐⭐ | Classical, orchestral, cinematic | ✅ Freemium | Orkestra |
| **Soundraw** | ⭐⭐⭐⭐ | Background music | Freemium | Royalty-free |
| **Mubert** | ⭐⭐⭐ | Ambient, lo-fi, focus | ✅ Freemium | Real-time gen |

### 4.4 Kegunaan AI Music

| Kebutuhan | Tool | Prompt/Approach |
|---|---|---|
| **Intro YouTube** | Suno | 15 detik, catchy, genre channel |
| **Background podcast** | Suno/Udio | Lo-fi, minimal, non-distracting |
| **Jingle brand** | Suno | 10 detik, memorable melody + brand name |
| **TikTok trending** | Suno | Follow trending audio format |
| **Komersial** | AIVA/Soundraw | Copyright-free, professional |

## 📖 Bagian 5: Podcast Production dengan AI

### 5.1 Podcast Workflow dengan AI

```
Workflow Podcast AI-Powered:

1️⃣ IDEATION (5 menit)
   ChatGPT: "Buat 10 episode ideas untuk podcast tentang [TOPIK]"
   → Pilih topik terbaik

2️⃣ SCRIPT/OUTLINE (15 menit)
   ChatGPT: "Buat outline podcast 30 menit tentang [TOPIK] 
   dengan 3 segmen utama dan talking points"
   → Review dan customize

3️⃣ RECORDING (30 menit)
   → Record dengan HP atau mic sederhana
   → Atau: use AI voice (ElevenLabs) untuk narasi

4️⃣ EDITING (20 menit)
   Descript: Upload → auto-transcribe → edit text → export
   → Hapus filler words, noise, silence

5️⃣ POST-PRODUCTION (10 menit)
   - Generate show notes dengan ChatGPT
   - Create audiogram/sosmed clips dengan Headliner
   - Generate thumbnail dengan Canva AI

6️⃣ DISTRIBUTION (5 menit)
   Anchor.fm: Publish ke Spotify, Apple, Google Podcasts
   → Generate RSS feed otomatis
```

### 5.2 AI Voice untuk Podcast

Jika tidak mau recording sendiri:

| Tool | Kualitas | Bahasa Indonesia? | Gratis? |
|---|---|---|---|
| **ElevenLabs** | ⭐⭐⭐⭐⭐ Natural | ✅ Ya | Freemium |
| **Google TTS** | ⭐⭐⭐⭐ Clear | ✅ Ya | ✅ Ya |
| **Murf.ai** | ⭐⭐⭐⭐ Professional | ✅ Ya | Freemium |
| **PlayHT** | ⭐⭐⭐⭐ Natural | ✅ Ya | Freemium |
| **TTSMaker** | ⭐⭐⭐ Good | ✅ Ya | ✅ Ya |

**Prompt untuk AI-generated podcast script:**
```
Buatkan script podcast [X] menit dengan format:
- Host: [NAMA]
- Co-host AI: [NAMA]
- Topik: [TOPIK]
- Tone: Casual, informative, seperti ngobrol dengan teman

Include:
- Cold open (pertanyaan menarik)
- Banter ringan di awal
- 3 segmen dengan transisi alami
- Penjelasan dengan analogi sederhana
- Penutup + call to action

Format dialogue:
Host: ...
Co-host: ...
```

## 📖 Bagian 6: Screen Recording + AI Editing

### 6.1 Screen Recording Tools

| Tool | Platform | Fitur | Gratis? |
|---|---|---|---|
| **OBS Studio** | Win/Mac/Linux | Pro-grade, streaming | ✅ Ya |
| **Loom** | Web/Extension | Record + share link | ✅ Freemium |
| **Clipchamp** | Win 11 | Built-in Windows | ✅ Ya |
| **ScreenRec** | Win | Lightweight, instant share | ✅ Ya |
| **Bandicam** | Windows | High quality recording | ✅ Freemium |

### 6.2 AI Workflow untuk Tutorial/Screen Recording

```
Workflow Tutorial Video:

1. Record screen (OBS/Loom) + voice narration
2. Upload ke Descript:
   - Auto-transcribe → edit text → video ikut teredit
   - Hapus ums, ahs, long pauses otomatis
3. Export ke CapCut untuk:
   - Tambah captions/subtitles
   - Tambah zoom-in effects
   - Tambah lower thirds (nama, judul)
4. Generate thumbnail di Canva
5. Upload ke YouTube + tambah chapter markers
```

### 6.3 Prompt untuk Tutorial Script

```
Buatkan script tutorial video screen recording:
Topik: "Cara [AKSI] menggunakan [TOOL]"

Durasi: [X] menit
Level audiens: [pemula/menengah]
Platform: [YouTube/TikTok/Instagram]

Include:
1. Opening hook (apa yang akan dipelajari)
2. Prerequisites (apa yang perlu dipersiapkan)
3. Step-by-step dengan keyboard shortcuts
4. Common mistakes & how to fix them
5. Quick recap
6. Next video teaser

Setiap step, sertakan:
- Apa yang diklik/ditulis
- Hasil yang diharapkan
- Tips atau shortcut
```

## 📖 Bagian 7: Content Calendar Planning dengan AI

### 7.1 Prompt Content Calendar

```
Buatkan content calendar 1 bulan untuk [PLATFORM] channel [NAMA_CHANNEL]:

Niche: [TOPIK/JENIS_KONTEN]
Posting frequency: [X kali per minggu]
Target audience: [DESKRIPSI]

Buatkan:
1. Mix konten: 40% educational, 30% entertainment, 20% trending, 10% personal
2. Judul video untuk setiap post
3. Waktu posting optimal
4. Caption/sinopsis singkat
5. Hashtag yang relevan
6. Cross-promotion strategy

Format: Tabel dengan kolom: Tanggal | Platform | Judul | Format | Notes
```

### 7.2 Contoh Content Calendar

### 📅 Content Calendar Template

```
┌───────────────────────────────────────────────────────────────┐
│              📅 CONTENT CALENDAR — 1 MINGGU                   │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  SEN  │  SEL  │  RAB  │  KAM  │  JUM  │  SAB  │  MGG       │
│  ─────┼───────┼───────┼───────┼───────┼───────┼──────       │
│  📹    │  📸    │  📝    │  🎵    │  📹    │  🎉    │  🛌        │
│  YouTube│ Carousel│ Blog  │ Music │ Review│ Entert│  REST     │
│  Tutor │  IG    │  Post │  Drop │       │ aint  │           │
│  ─────┼───────┼───────┼───────┼───────┼───────┼──────       │
│  📝Script│ 🎨Design│ ✍️Write│ 🎶Gen │ ✂️Edit│ 📊Analyz│ 📋       │
│  dulu  │  dulu  │  dulu │  musik│  dulu │  data │ Plan     │
│  ─────┼───────┼───────┼───────┼───────┼───────┼──────       │
│  BATCH RECORD = Jumat/Sabtu untuk 1 minggu ke depan          │
│                                                               │
│  📊 Content Mix:                                              │
│  ├── 🎓 40% Educational (tutorial, tips, how-to)             │
│  ├── 😂 30% Entertainment (comedy, trending, reaction)       │
│  ├── 📰 20% Trending (news, viral, update)                   │
│  └── 👤 10% Personal (behind-the-scenes, vlog)               │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **Batch production**: Record/buat semua konten sekaligus untuk efisiensi maksimal!

| Tanggal | Platform | Judul | Format | Notes |
|---|---|---|---|---|
| Senin | YouTube | "5 AI Tools Gratis untuk Mahasiswa" | Tutorial (10 min) | Evergreen content |
| Rabu | TikTok | "ChatGPT hack yang jarang diketahui" | Short tip (60s) | Trending topic |
| Kamis | Instagram | "Infografis: Perbandingan AI Tools" | Carousel | Shareable |
| Jumat | YouTube | "Review: Suno AI Musik Generator" | Review (8 min) | New tool review |
| Sabtu | TikTok | "POV: Mahasiswa pakai AI untuk tugas" | Comedy skit (30s) | Entertainment |
| Minggu | — | OFF | — | Rest day |

### 7.3 Prompt untuk Content Ideation

```
Saya adalah content creator dengan niche [TOPIK].
Channel saya di [PLATFORM] punya [X] subscriber.

Bantu saya:
1. Generate 30 ide konten (1 per hari)
2. Sort by potential views (high to low)
3. Mark which ones are trending vs evergreen
4. Suggest best posting times for each
5. Create a batching schedule (film X video dalam 1 hari)

Constraint: Saya hanya bisa film [X] hari per minggu.
```

## 💡 Tips & Best Practices

1. **Batch production** — Record/buat konten sekaligus untuk 1-2 minggu
2. **CapCut = your best friend** — Semua fitur AI-nya gratis dan powerful
3. **Music harus original** — AI-generated music bebas copyright
4. **Script dulu, record sesudah** — Lebih efisien daripada improvisasi
5. **Thumbnail = 50% kesuksesan** — Invest waktu di thumbnail yang menarik
6. **Gunakan template** — Buat template sekali, gunakan berulang kali
7. **Analytics matters** — Lihat mana yang perform, duplikasi formatnya

## 🔑 Key Takeaways

- CapCut AI adalah tool gratis paling lengkap untuk video editing — auto captions, effects, transitions
- Script writing dengan AI menghemat waktu brainstorming hingga 70%
- Thumbnail yang bagus = CTR yang tinggi — gunakan Canva AI + tips visual
- Suno AI dan Udio bisa menghasilkan musik original dalam hitungan menit
- Podcast bisa diproduksi tanpa studio mahal — cukup HP + AI editing
- Content calendar membantu konsistensi posting — gunakan AI untuk planning

## ✏️ Practice Exercises

### Exercise 1: Video Pertama dengan CapCut
Buat video 60 detik tentang "Tips [KETERAMPILAN]":
- Record di HP atau gunakan stock footage
- Edit di CapCut: tambah auto captions, transitions, music
- Export untuk TikTok (9:16) dan YouTube Shorts
- Upload dan catat performanya

### Exercise 2: AI Music Composition
Buat lagu dengan Suno AI:
- Buat lirik untuk jingle channel Anda (15 detik)
- Generate dalam 3 genre berbeda
- Pilih yang terbaik dan gunakan sebagai intro YouTube
- Buat versi extended (1 menit) untuk background music

### Exercise 3: Script Writing Challenge
Buat script untuk 3 format berbeda:
- YouTube long-form (8 menit) tentang topik yang Anda kuasai
- TikTok (60 detik) versi short dari topik yang sama
- Podcast outline (20 menit) versi deep-dive
- Bandingkan: apa yang beda di setiap format?

### Exercise 4: Thumbnail A/B Test
Buat 3 versi thumbnail untuk video yang sama:
- Versi 1: Wajah + text besar
- Versi 2: Visual dramatic + text minimal
- Versi 3: Angka/stats + warna mencolok
- Minta feedback dari 3 orang, pilih yang terbaik

### Exercise 5: Content Calendar 1 Minggu
Rencanakan konten 1 minggu penuh:
- Buat content calendar dengan AI
- Siapkan semua script
- Batch record (1 hari untuk semua)
- Schedule posting

## 🔗 Sumber Tambahan

- [CapCut Tutorial](https://www.capcut.com/creator-center) — Tips & tricks CapCut
- [Suno AI](https://suno.com/) — AI music generation
- [Canva Design School](https://www.canva.com/designschool/) — Belajar desain
- [OBS Studio](https://obsproject.com/) — Screen recording gratis
- [Descript](https://www.descript.com/) — Text-based video editing

---

**⬅️ [Modul 17: AI untuk OSINT & Research](17-ai-untuk-osint-research.md) | [Modul 19: AI Ethics & Safety](19-ai-ethics-safety.md) ➡️**',
  NULL,
  '{"slug":"18-ai-untuk-video-musik","type":"theory"}',
  200,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '18-ai-untuk-video-musik',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-18-ai-untuk-video-musik',
  'offering-ai-complete',
  'cb-ai-18-ai-untuk-video-musik',
  'Modul 18: AI untuk Video & Musik',
  '18-ai-untuk-video-musik',
  200,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-18-latihan-video-musik',
  'text',
  'Latihan Modul 18: Video & Musik dengan AI',
  '# 🎬 Latihan Modul 18: Video & Musik dengan AI

**Durasi Total:** 60–90 menit
**Tools yang Dibutuhkan:** ChatGPT/Claude, CapCut, Suno AI, Canva, InShot

---

## 🎯 Tujuan Latihan

Setelah menyelesaikan latihan ini, kamu akan mampu:
- Menulis script video YouTube yang terstruktur
- Membuat thumbnail menarik dengan bantuan AI
- Menghasilkan musik/soundtrack sederhana dengan AI
- Mengedit video pendek menggunakan AI tools
- Merencanakan konten secara strategis

---

## Exercise 1: Buat Script Video YouTube 5 Menit ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Buat script video YouTube 5 menit tentang topik yang kamu pilih.

### Topik yang Bisa Dipilih

| No | Topik | Target Audience |
|----|-------|-----------------|
| 1 | 5 Tips Belajar Efektif untuk Pelajar | Siswa SMA |
| 2 | Pengenalan AI untuk Pemula | Umum |
| 3 | Cara Membuat CV yang Menarik | Pelajar & Mahasiswa |
| 4 | Resep Makanan Sederhana 10 Menit | Pemula Memasak |
| 5 | Review Gadget di Bawah Rp 500 Ribu | Tech Enthusiast |

### Prompt untuk AI

```
Tolong buatkan script video YouTube 5 menit tentang 
"[topik pilihan]" dengan struktur berikut:

## STRUKTUR VIDEO

### HOOK (0:00 - 0:30)
- 3-5 kalimat pembuka yang MENARIK PERHATIAN
- Bisa berupa pertanyaan provocative atau fakta mengejutkan
- Contoh: "Tahukah kamu bahwa 90% pelajar Indonesia belajar 
  dengan cara yang salah?"

### INTRODUCTION (0:30 - 1:00)
- Perkenalkan diri/channel
- Jelaskan apa yang akan dibahas
- Sebutkan VALUE yang akan didapat penonton

### MAIN CONTENT (1:00 - 4:00)
- 3-5 poin utama
- Setiap poin: claim → penjelasan → contoh → transisi
- Sertakan B-roll notes [visual suggestion]

### CONCLUSION (4:00 - 4:30)
- Ringkasan singkat
- Call to Action (subscribe, comment, like)

### OUTRO (4:30 - 5:00)
- Teaser konten berikutnya
- Penutup yang memorable

## FORMAT OUTPUT
- Waktu di setiap bagian
- [Visual note] untuk apa yang ditampilkan di layar
- [Musik note] untuk mood musik
- Level energi: (Tinggi/Sedang/Rendah) per bagian
```

### Contoh Output yang Diharapkan

```
=== SCRIPT VIDEO: 5 TIPS BELAJAR EFEKTIF ===

[0:00-0:15] HOOK ⚡ Level Energi: TINGGI
 visuals: Screen recording HP yang buka Instagram
NARRATOR: "Kamu buka buku pelajaran, tapi 15 menit kemudian 
handphonemu ada di tangan. Kamu bilang ''bentar lagi belajar'', 
tapi ''bentar lagi'' itu gak pernah datang. Pernah mengalami 
hal ini?"

[0:15-0:30] HOOK continued
 visuals: Transition ke wajah pembawa acara
NARRATOR: "Hari ini saya akan kasih 5 tips yang SCIENTIFICALLY 
PROVEN untuk belajar lebih efektif — dan tips nomor 3 bakal 
mengubah cara kamu belajar SELAMANYA."

[0:30-1:00] INTRODUCTION 🎵 Musik: Upbeat, lo-fi
 visuals: Intro animation + lower third nama
NARRATOR: "Halo, [nama] di sini! Sebelum kita mulai, tekan 
tombol subscribe supaya kamu gak ketinggalan tips belajar 
lainnya. Oke, langsung saja ke tips pertama..."

[musik note: fade out musik intro ke background yang lebih 
soft]

[1:00-2:00] TIP 1: POMODORO TECHNIQUE 🎵 Musik: Fokus, minimal
 visuals: Timer 25 menit, screen recording cara pakai app
NARRATOR: "Tips pertama: Teknik Pomodoro. Cara kerjanya: 
belajar 25 menit tanpa jeda, lalu istirahat 5 menit. Setelah 
4 putaran, istirahat panjang 15-30 menit..."
[visual note: animated timer countdown, split screen]
[transition: swipe ke tip 2]
```

### 💡 Tips
- **Hook adalah segalanya** — 5 detik pertama menentukan apakah penonton lanjut
- Sertakan **[visual note]** agar editing lebih mudah
- Baca script dengan keras untuk cek apakah natural saat diucapkan
- Variasikan level energi — jangan datar dari awal sampai akhir

---

## Exercise 2: Generate Thumbnail Menarik ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat thumbnail YouTube yang menarik menggunakan Canva atau AI image generator.

### Prompt untuk AI Image Generator (DALL-E/Midjourney/Carta)

```
YouTube thumbnail for a video about "5 Study Tips for Students":

Style: Bold, colorful, modern YouTube thumbnail
Elements:
- Large shocked/wow face expression (cartoon style)
- Bold text: "5 TIPS" in yellow/orange
- Smaller text: "BELAJAR EFEKTIF" in white
- Background: gradient blue to purple
- Small book/pencil icons
- Resolution: 1280x720px
- Text should be in Indonesian
```

### Aturan Thumbnail YouTube yang Efektif

| Aturan | Contoh |
|--------|--------|
| **Maksimal 4-5 kata** | "5 TIPS BELAJAR" ✅ vs "Ini Adalah 5 Tips Belajar Yang Sangat Bagus Untuk Kamu" ❌ |
| **Kontras warna tinggi** | Kuning di atas biru, putih di atas merah |
| **Wajah ekspresif** | Shocked, happy, curious — bukan datar |
| **Ukuran font besar** | Terbaca di HP ( thumbnail seukuran jempol!) |
| **Hindari clutter** | Maksimal 3 elemen visual |

### Langkah Praktis

1. Buka [Canva](https://canva.com) → Pilih template "YouTube Thumbnail"
2. Atau gunakan prompt AI di atas untuk generate base image
3. Tambahkan text overlay: font bold, warna kontras
4. Export sebagai PNG 1280x720
5. Test: zoom out sampai thumbnail kecil — masih terbaca?

### 💡 Tips
- Bandingkan thumbnail populer di YouTube → pelajari polanya
- Jangan gunakan lebih dari 2 warna utama
- Wajah manusia SELALU menarik perhatian lebih dari gambar lain

---

## Exercise 3: Buat Musik/Soundtrack dengan Suno ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Buat musik atau lagu pendek menggunakan [Suno AI](https://suno.com).

### Prompt untuk Suno

#### Opsi A: Background Music untuk Video

```
Create a 2-minute lo-fi hip hop instrumental track. 
Style: chill, relaxing, study beats. Perfect for 
educational YouTube video background. No vocals. 
Smooth piano melody with gentle drums.
```

#### Opsi B: Lagu dengan Lirik

```
Create an upbeat pop song about "The Power of Learning" 
in Indonesian. 

Style: K-pop inspired, energetic, motivating
Mood: Happy, empowering, youthful
Tempo: 120 BPM
Duration: 2 minutes

Lirik tema: 
Verse 1: Tentang semangat belajar
Chorus: "Belajar itu keren, jangan pernah menyerah"
Verse 2: Tentang mimpi dan masa depan
Bridge: Reflection moment
```

#### Opsi C: Soundtrack untuk Konten

```
Create a dramatic cinematic soundtrack for a video about 
AI technology. 

Style: Epic orchestral with electronic elements
Mood: Futuristic, inspiring, building tension
Structure: Slow build → climax → resolution
Duration: 3 minutes
No vocals
```

### Langkah di Suno

1. Buka [suno.com](https://suno.com) → Sign up (gratis)
2. Klik "Create" → Paste prompt di atas
3. Klik "Create" → Tunggu 30-60 detik
4. Suno akan generate **2 versi** — pilih yang terbaik
5. Bisa edit/extend jika kurang panjang
6. Download sebagai MP3

### Evaluasi Hasil

| Aspek | Pertanyaan |
|-------|-----------|
| **Mood** | Cocok dengan konten yang dibayangkan? |
| **Kualitas** | Cukup profesional untuk dipakai? |
| **Kesesuaian** | Temponya pas? Terlalu cepat/lambat? |
| **Originalitas** | Ada bagian yang terlalu mirip lagu lain? |

### 💡 Tips
- Gunakan **detail spesifik** dalam prompt: genre, tempo, mood, instruments
- Generate beberapa kali dan pilih yang terbaik
- Suno gratis untuk 5 lagu/hari — manfaatkan sebaiknya
- **Cek lisensi** sebelum dipakai untuk konten komersial

---

## Exercise 4: Edit Video Pendek dengan CapCut AI ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat video pendek 30-60 detik menggunakan CapCut dengan fitur AI.

### Fitur AI CapCut yang Perlu Dicoba

| Fitur | Fungsi | Cara Pakai |
|-------|--------|------------|
| **Auto Captions** | Generate subtitle otomatis | Menu → Text → Auto Captions |
| **Background Remover** | Hapus background | Pilih clip → Cutout → Auto Cutout |
| **AI Style** | Efek gaya seni | Pilih clip → Style → AI Painting |
| **Text to Speech** | Narasi AI | Text → Teks → Text to Speech |
| **Smart Resize** | Ubah rasio otomatis | Resize → Pilih platform |
| **AI Music** | Generate musik | Audio → AI Music |

### Langkah Praktis

```
1. Download CapCut (HP atau Desktop)
2. Buat project baru → Pilih rasio 9:16 (Reels/TikTok)
3. Import video/ foto dari Gallery
4. Coba fitur AI:
   a. Auto Captions → tambahkan subtitle
   b. Text to Speech → narasi dari teks
   c. AI Music → tambahkan background music
5. Tambahkan transitions (Transitions → Dissolve/Zoom)
6. Export dalam kualitas 1080p
```

### Prompt untuk Teks Narasi AI (CapCut)

```
"Selamat datang di channel kami! Hari ini kita akan belajar 
tentang [topik]. Simak sampai habis ya, karena tips terakhir 
adalah yang paling penting. Jangan lupa like dan subscribe!"
```

### 💡 Tips
- **Panjang ideal video pendek:** 30-60 detik untuk Reels/TikTok
- Gunakan **auto captions** — 80% penonton menonton tanpa suara
- Tambahkan **text overlay** untuk poin-poin penting
- Export 1080p, bukan 720p

---

## Exercise 5: Buat Podcast Outline ⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat outline podcast 15-20 menit tentang topik yang kamu minati.

### Prompt untuk AI

```
Buatkan outline podcast 15-20 menit tentang "[topik]" 
untuk 2 pembawa acara (co-host). Format:

## PODCAST OUTLINE

### Episode Info
- Judul: [judul menarik]
- Durasi: 15-20 menit
- Format: Co-host discussion
- Tone: Casual tapi informatif

### SEGMENT 1: Opening (2 menit)
- Cold open: Fun fact atau provocative question
- Introduksi host
- Overview episode ini

### SEGMENT 2: Main Discussion (10-12 menit)
- 3-4 talking points dengan sub-points
- "Devil''s advocate" question untuk diskusi
- Contoh/studi kasus

### SEGMENT 3: Lightning Round (3 menit)
- Quick-fire questions seputar topik
- Fun/predictions

### SEGMENT 4: Closing (2 menit)
- Key takeaways (3 poin)
- Listener challenge
- Teaser episode berikutnya

### PRODUCTION NOTES
- Music bed suggestion
- SFX moments (when to add sound effects)
- Sponsor slot position (if any)
```

### Contoh Outline: "AI di Ruang Kelas"

```
EPISODE: "AI di Kelas: Teman atau Musuh Guru?"
DURASI: 18 menit
TONE: Fun tapi serius di bagian penting

SEGMENT 1 - OPENING (2 min)
- Cold open: "Bayangkan kamu sedang ujian, dan AI ngerjain 
  semuanya. Seru? Atau menakutkan?"
- Host A: Sambutan + perkenalan topik
- Host B: "Hari ini kita bedah AI dari sisi guru DAN siswa"

SEGMENT 2 - MAIN (12 min)
Talking Point 1: Realita AI di kelas Indonesia saat ini
- Berapa % siswa sudah pakai ChatGPT untuk PR?
- Guru bereaksi bagaimana?
- [Devil''s advocate]: "Emang guru boleh melarang?"

Talking Point 2: AI sebagai alat bantu BELAJAR
- Contoh: AI tutor personal
- Studi kasus: Siswa yang naik nilai 30% pakai AI
- [Devil''s advocate]: "Tapi itu cheating kan?"

Talking Point 3: Etika dan batasan
- Kapan penggunaan AI itu wajar vs curang?
- Panduan sekolah yang sudah ada?
- [Devil''s advocate]: "Masa depan semua pakai AI, ngapain belajar?"

SEGMENT 3 - LIGHTNING ROUND (3 min)
- "Kalau kamu guru, larang atau manfaatkan AI?"
- "Prediksi: 5 tahun lagi AI di kelas seperti apa?"
- "Satu kata untuk mendeskripsikan AI di pendidikan"

SEGMENT 4 - CLOSING (2 min)
- Takeaway 1: AI bukan musuh, tapi harus bijak
- Takeaway 2: Guru harus adaptif, bukan resisten
- Challenge: "Coba pakai AI untuk belajar 1 mata pelajaran 
  minggu ini, ceritakan pengalamanmu di comment!"
```

### 💡 Tips
- Podcast yang baik punya **alur narasi**, bukan sekadar ngobrol
- Sisipkan **questions** yang bikin pendengar mikir
- Cold open harus **menggoda** — jangan langsung "Halo selamat datang"

---

## Exercise 6: Content Calendar 1 Minggu ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat rencana konten 1 minggu untuk platform sosial media.

### Prompt untuk AI

```
Buatkan content calendar 1 minggu (Senin-Minggu) untuk 
seorang kreator konten edukasi dengan niche "[AI & Teknologi 
untuk Pelajar]".

Platform: YouTube, Instagram, TikTok, Twitter/X

Format tabel:
| Hari | Platform | Tipe Konten | Judul/Topik | 
| Waktu Post | AI Tools Digunakan | Notes |

Aturan:
- Minimal 1 konten per hari
- Variasikan format: video, carousel, text, story
- Gunakan AI untuk bantu setiap konten
- Peak time: 12.00-13.00 dan 19.00-21.00 WIB
```

### Contoh Content Calendar

```
| Hari | Platform | Tipe | Judul/Topik | Waktu | AI Tool |
|------|----------|------|-------------|-------|---------|
| SEN | YouTube | Video 5min | "5 Tips Belajar Pakai AI" | 19:00 | ChatGPT (script) |
| SEL | Instagram | Carousel 7 slide | "AI vs Manusia: Siapa Pintar?" | 12:00 | Canva AI |
| RAB | TikTok | Video 30detik | "Cara ChatGPT Jawab Soal Matematika" | 20:00 | ChatGPT + CapCut |
| KAM | Twitter | Thread 5 tweets | "Cara AI Bantu Skripsi Mahasiswa" | 12:00 | Claude (research) |
| JUM | Instagram | Reels 60detik | "POV: Guru vs Siswa pakai AI" | 19:00 | CapCut AI |
| SAB | YouTube | Shorts 60detik | "AI Generate Musik dalam 30 Detik" | 11:00 | Suno AI |
| MIN | Instagram | Story (3 frame) | "Weekly Recap + Poll" | 10:00 | Canva |
```

### 💡 Tips
- **Batching:** Buat konten untuk 3 hari sekaligus di 1 hari
- **Repurpose:** Video YouTube → potong jadi Reels + TikTok + Shorts
- Jangan lupa **interactive content** (poll, quiz, Q&A) minimal 1x seminggu
- Pakai AI untuk brainstorm topik, tapi eksekusi harus **authentic**

---

## 📋 Checklist Penyelesaian

- [ ] Exercise 1: Script video 5 menit dengan struktur lengkap
- [ ] Exercise 2: Thumbnail 1 sudah dibuat (Canva/AI)
- [ ] Exercise 3: Musik/soundtrack 1 sudah dibuat di Suno
- [ ] Exercise 4: Video pendek 30-60 detik sudah di-edit di CapCut
- [ ] Exercise 5: Podcast outline lengkap sudah ditulis
- [ ] Exercise 6: Content calendar 7 hari sudah dibuat

## 🏆 Penilaian

| Aspek | Bobot | Kriteria |
|-------|-------|----------|
| Kelengkapan | 25% | Semua exercise selesai |
| Kreativitas | 25% | Ide yang unik dan menarik |
| Kualitas Script | 20% | Terstruktur, engaging, natural |
| Penggunaan AI | 15% | AI dipakai dengan tepat, bukan mentah |
| Eksekusi | 15% | Hasil akhir bisa langsung dipakai |

## ⚠️ Common Pitfalls

1. **Script terlalu panjang** — YouTube attention span pendek, langsung ke inti
2. **Thumbnail kecil & ramai** — harus terbaca saat zoom out
3. **Musik dari AI = copyright?** — cek lisensi Suno sebelum pakai komersial
4. **CapCut effect overload** — gunakan efek secukupnya, jangan berlebihan
5. **Content calendar realistis** — jangan janji posting 5x sehari kalau tidak konsisten
6. **Lupa CTA** — setiap konten harus ada Call to Action

---

> **🚀 Next Level:** Publish konten pertamamu! Mulai dari yang sederhana — Reels/TikTok 30 detik sudah cukup untuk memulai.',
  NULL,
  '{"slug":"18-latihan-video-musik","type":"exercise"}',
  205,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '18-latihan-video-musik',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-18-latihan-video-musik',
  'offering-ai-complete',
  'cb-ai-18-latihan-video-musik',
  'Latihan Modul 18: Video & Musik dengan AI',
  '18-latihan-video-musik',
  205,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-19-ai-ethics-safety',
  'text',
  'Modul 19: AI Ethics & Safety',
  '# ⚖️ Modul 19: AI Ethics & Safety

> Pahami dampak etis, risiko keamanan, dan tanggung jawab penggunaan AI — pengetahuan wajib bagi setiap pengguna AI!

## 🎯 Tujuan Pembelajaran

Setelah modul ini, Anda akan bisa:
- Mengenali deepfakes dan misinformation AI
- Memahami bias dalam sistem AI
- Menggunakan AI secara bertanggung jawab
- Memahami regulasi AI di Indonesia
- Membedakan AI sebagai cheating vs productivity tool
- Mempersiapkan diri untuk masa depan di era AI

## 📌 Mengapa Ethics & Safety Penting?

AI adalah **pisau bermata dua**. Di satu sisi, AI memudahkan hidup. Di sisi lain, AI bisa disalahgunakan untuk:
- Membuat berita palsu (deepfakes)
- Melanggar privasi orang lain
- Menambah bias dan ketidakadilan
- Menggantikan pekerjaan manusia

> 💡 **Insight**: Pada tahun 2024, Indonesia mengalami peningkatan 300% kasus penipuan menggunakan deepfake voice — AI voice cloning untuk meniru suara keluarga.

### ⚖️ AI Ethics Framework

```
┌───────────────────────────────────────────────────────────────┐
│              ⚖️ AI ETHICS FRAMEWORK                           │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  ┌──────────────┐         ┌──────────────┐                   │
│  │ 🔍 TRANSPARENCY│───────→│ ⚖️ FAIRNESS   │                   │
│  │              │         │              │                   │
│  │ AI harus bisa│         │ AI harus adil│                   │
│  │ dijelaskan   │         │ & tidak      │                   │
│  │ & dipahami   │         │ diskriminatif│                   │
│  └──────┬───────┘         └───────┬──────┘                   │
│         │                         │                          │
│         │    ┌──────────────┐     │                          │
│         └───→│ 🔐 PRIVACY    │←────┘                          │
│              │              │                                │
│              │ Melindungi   │                                │
│              │ data user    │                                │
│              └──────┬───────┘                                │
│                     │                                       │
│                     ↓                                       │
│              ┌──────────────┐                                │
│              │ 📋 ACCOUNTABILITY│                             │
│              │              │                                │
│              │ Siapa yang   │                                │
│              │ bertanggung  │                                │
│              │ jawab?       │                                │
│              └──────────────┘                                │
│                                                               │
│  🎯 Semua 4 pilar ini harus hadir dalam SETIAP sistem AI!    │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🏛️ **Prinsip ini berlaku global** — dari UNESCO hingga regulasi Indonesia!

## 📖 Bagian 1: Deepfakes & Misinformation

### 1.1 Apa itu Deepfake?

Deepfake adalah konten video/audio/gambar yang **dihasilkan atau dimanipulasi oleh AI** untuk meniru seseorang.

### 🕵️ Deepfake Detection Visual Guide

```
┌───────────────────────────────────────────────────────────────┐
│              🕵️ DEEPFAKE DETECTION GUIDE                      │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  👁️ VISUAL CHECK:               👂 AUDIO CHECK:              │
│  ┌─────────────────────┐       ┌─────────────────────┐      │
│  │ ❌ Kedipan mata      │       │ ❌ Ritme bicara     │      │
│  │    tidak natural     │       │    tidak natural    │      │
│  │ ❌ Pori-pori kulit   │       │ ❌ Emosi tidak      │      │
│  │    hilang/halus      │       │    sesuai konteks   │      │
│  │ ❌ Rambut tidak      │       │ ❌ Background noise │      │
│  │    bergerak alami    │       │    aneh/terlalu     │      │
│  │ ❌ Cahaya & bayangan │       │    bersih           │      │
│  │    tidak konsisten   │       │ ❌ Pernafasan tidak │      │
│  │ ❌ Telinga & gigi    │       │    terdengar        │      │
│  │    terlihat aneh     │       │ ❌ Pronunciation    │      │
│  └─────────────────────┘       │    tidak konsisten  │      │
│                                 └─────────────────────┘      │
│  ─────────────────────────────────────────────────────────   │
│                                                               │
│  🛡️ QUICK DECISION TREE:                                     │
│                                                               │
│  Video/Audio mencurigakan?                                   │
│       ├── YA → Cek visual & audio                            │
│       │         ├── 2+ tanda → Gunakan tool deteksi          │
│       │         │    ├── Fake confirmed → JANGAN share!       │
│       │         │    └── Tidak pasti → Cross-reference sumber │
│       │         └── Tidak ada tanda → Tetap verifikasi sumber│
│       └── TIDAK → Share dengan bijak                         │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🛡️ **Ketika ragu, JANGAN share** — verifikasi dulu sebelum menyebarkan!

| Jenis Deepfake | Contoh | Risiko |
|---|---|---|
| **Face swap** | Wajah seseorang ditukar di video lain | Penipuan, pelecehan |
| **Voice cloning** | Suara seseorang ditiru | Penipuan telepon, phishing |
| **Lip sync** | Bibir digerakkan sesuai audio baru | Manipulasi pernyataan |
| **Body puppetry** | Gerakan tubuh ditransfer | Konten palsu, blackmail |
| **Image manipulation** | Gambar diedit dengan AI | Misleading news |

### 1.2 Cara Mendeteksi Deepfake

**Cek Visual:**
```
Tanda-tanda deepfake pada video:
❌ Kedipan mata tidak natural atau terlalu jarang
❌ Pori-pori kulit hilang atau terlalu halus
❌ Rambut tidak bergerak natural saat kepala bergerak
❌ Cahaya dan bayangan tidak konsisten
❌ Background bergerak/bergetar tidak wajar
❌ Telinga dan gigi terlihat aneh
❌ Transisi antar frame tidak smooth
```

**Cek Audio:**
```
Tanda-tanda voice cloning:
❌ Ritme bicara tidak natural
❌ Nada emosi tidak sesuai konteks
❌ Background noise aneh atau terlalu bersih
❌ Pernafasan tidak terdengar
❌ Pronunciation tidak konsisten
```

**Tools Deteksi:**
| Tool | Platform | Gratis? | Akurasi |
|---|---|---|---|
| **Intel FakeCatcher** | Web | ✅ Ya | ⭐⭐⭐⭐ |
| **Microsoft Video Authenticator** | Web | ✅ Ya | ⭐⭐⭐⭐ |
| **Sensity AI** | Web | ✅ Freemium | ⭐⭐⭐⭐⭐ |
| **Deepware Scanner** | Mobile | ✅ Ya | ⭐⭐⭐ |
| **Hive Moderation** | API | ✅ Freemium | ⭐⭐⭐⭐ |

### 1.3 Misinformation di Era AI

**Jenis misinformation AI:**
- **AI-generated news** — Artikel berita palsu yang terlihat meyakinkan
- **Bot comments** — Komentar massal yang dihasilkan AI untuk manipulasi opini
- **Fake reviews** — Ulasan produk/jasa palsu
- **Manipulated data** — Statistik yang dimanipulasi dengan AI
- **AI propaganda** — Kampanye misinformasi berskala besar

**Cara melindungi diri:**
```
🛡️ Protokol Verifikasi Berita:

1. STOP — Jangan langsung percaya/share
2. CHECK SOURCE — Siapa yang publish? Kredibelkah?
3. CROSS-REFERENCE — Cari berita serupa di sumber lain
4. FACT-CHECK — Gunakan turnbackhoax.id / snopes.com
5. RESEARCH — Cari data pendukung dari sumber primer
6. REPORT — Laporkan konten palsu ke platform
```

## 📖 Bagian 2: AI Bias

### 2.1 Apa itu AI Bias?

AI belajar dari data manusia — dan data manusia mengandung **bias (prasangka)**. Hasilnya, AI bisa:
- Lebih akurat untuk satu kelompok dibanding lainnya
- Mereproduksi stereotip yang ada di masyarakat
- Membuat keputusan yang tidak adil

### 2.2 Contoh AI Bias

| Kasus | Bias | Dampak |
|---|---|---|
| **Hiring AI** | Lebih memilih nama laki-laki | Diskriminasi gender dalam rekrutmen |
| **Facial recognition** | Akurasi lebih rendah untuk kulit gelap | Salah identifikasi, rasisme |
| **Loan approval** | Rendah approval untuk minoritas | Ketidakadilan finansial |
| **Medical AI** | Kurang akurat untuk etnis tertentu | Diagnosis yang salah |
| **Language model** | Mengasosiasikan profesi tertentu dengan gender | Penguatan stereotip |
| **Content moderation** | Lebih agresif sensor bahasa non-Inggris | Sensor tidak adil |

### 🔄 AI Bias Pipeline Diagram

```
┌───────────────────────────────────────────────────────────────┐
│              🔄 AI BIAS PIPELINE                               │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  📥 DATA          ⚙️ ALGORITHM         📤 OUTPUT              │
│  BIAS             BIAS                 BIAS                   │
│  ────────────     ────────────         ────────────           │
│  │                │                    │                     │
│  │ Data tidak     │ Model mereproduksi │ Hasil diskriminatif │
│  │ representatif  │ pola yang salah    │ memperkuat ketidak-  │
│  │                │                    │ adilan               │
│  ↓                ↓                    ↓                     │
│  ┌──────────┐   ┌──────────┐       ┌──────────┐            │
│  │📊 Input: │──→│🤖 Model: │──────→│📋 Output:│            │
│  │Training  │   │Belajar   │       │Keputusan │            │
│  │Data      │   │Pola      │       │Berdasarkan│           │
│  │(Biased) │   │(Biased)  │       │Pola      │            │
│  └──────────┘   └──────────┘       └─────┬────┘            │
│                                          │                  │
│                                          ↓                  │
│                                   ┌──────────────┐          │
│                                   │ 🔄 FEEDBACK   │          │
│                                   │    LOOP       │          │
│                                   │ Semakin buruk │          │
│                                   │ seiring waktu │          │
│                                   └──────────────┘          │
│                                                               │
│  💡 SOLUSI: Audit data → Diversifikasi → Monitoring          │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> ⚠️ **Bias masuk = Bias keluar** — periksa data training SEBELUM membangun model!

### 2.3 Bagaimana AI Bias Terjadi

```
Pipeline AI Bias:

Data Training → [Bias di sini] → Model → [Bias dipelajari] → Output → [Bias diperkuat]
     ↑                                                                              │
     └──────────────── Feedback loop (semakin buruk) ──────────────────────────────┘
```

**Contoh konkret:**
```
Training data: 80% resume dari laki-laki, 20% dari perempuan
↓
AI belajar: "laki-laki = kandidat yang lebih baik"
↓
Output: Resume perempuan dapat skor lebih rendah
↓
Dampak: Perempuan lebih sulit dapat interview
↓
Spiral: Data baru semakin condong ke laki-laki
```

### 2.4 Mitigasi AI Bias

**Sebagai pengguna AI, Anda bisa:**
1. **Sadari** — AI bisa bias, jangan langsung percaya output
2. **Verifikasi** — Cek dengan sumber independen
3. **Diversifikasi** — Gunakan multiple AI tools untuk comparison
4. **Report** — Laporkan bias yang Anda temukan
5. **Educate** — Pahami keterbatasan AI

## 📖 Bagian 3: Privacy Concerns

### 3.1 Data yang Dikumpulkan AI

| Data Type | Contoh | Risiko |
|---|---|---|
| **Chat history** | Percakapan dengan ChatGPT | Profiling, data mining |
| **File uploads** | Dokumen, foto yang di-upload | Data leakage |
| **Location** | GPS data dari mobile apps | Tracking |
| **Biometric** | Wajah, suara, sidik jari | Identifikasi tanpa consent |
| **Behavioral** | Click patterns, browsing history | Prediksi & manipulasi |
| **Financial** | Data pembayaran, transaksi | Fraud, profiling |

### 3.2 Tips Melindungi Privasi

```
🛡️ Privacy Checklist saat menggunakan AI:

✅ JANGAN masukkan data pribadi sensitif ke AI chat
✅ JANGAN upload dokumen rahasia/perusahaan
✅ Gunakan nama samaran untuk test/practice
✅ Hapus percakapan setelah selesai
✅ Gunakan email khusus untuk daftar AI tools
✅ Baca privacy policy sebelum signup
✅ Nonaktifkan training data sharing (di ChatGPT settings)
✅ Gunakan VPN saat akses AI tools
✅ Gunakan data dummy untuk practice
✅ Berhati-hati dengan screenshot — bisa terbaca AI
```

### 3.3 Data Privacy Framework

**Input yang TIDAK BOLEH dimasukkan ke AI:**
```
❌ Nomor KTP, paspor, SIM
❌ Nomor rekening bank, kartu kredit
❌ Password, PIN, OTP
❌ Data medis pribadi
❌ Dokumen hukum/confidential
❌ Data pelanggan/perusahaan
❌ Foto KTP, kartu kredit
❌ Email dan password akun
❌ Alamat rumah lengkap
❌ Data anak di bawah umur
```

## 📖 Bagian 4: Intellectual Property

### 4.1 Siapa Pemilik Karya AI?

| Aspek | Status Hukum (2024-2025) | Catatan |
|---|---|---|
| **AI-generated art** | ⚠️ Belum jelas di Indonesia | Beberapa negara: tidak bisa di-copyright |
| **AI-generated text** | ⚠️ Belum jelas | Tergantung kontribusi manusia |
| **AI-generated music** | ⚠️ Belum jelas | Suno/Udio面临 lawsuits di US |
| **Code by AI** | ⚠️ Terbatas | Jika ada editing signifikan, bisa di-copyright |
| **Data training** | ⚠️ Sedang diperdebatkan | Lawsuits terhadap OpenAI, Meta |

### 4.2 Hak Cipta & AI

**Yang BOLEH dilakukan:**
```
✅ Menggunakan AI sebagai工具 untuk membantu创作
✅ Mengedit dan mengembangkan hasil AI secara signifikan
✅ Menggunakan AI-generated content untuk personal use
✅ Menggunakan AI untuk research dan learning
✅ Menggunakan AI untuk productivity di tempat kerja
```

**Yang PERLU HATI-HATI:**
```
⚠️ Menjual AI-generated content tanpa disclosure
⚠️ Mengklaim karya AI sebagai 100% original
⚠️ Menggunakan karya orang lain sebagai AI training data
⚠️ Menggunakan AI-generated musik untuk komersial
⚠️ Menyebarkan deepfake tanpa label "AI-generated"
```

### 4.3 Best Practice untuk Kreator

```
Etika Penggunaan AI untuk Kreator:

1. DISCLOSURE — Jelaskan penggunaan AI
   "Video ini dibuat dengan bantuan AI untuk editing"

2. HUMAN OVERLAY — Tambahkan sentuhan manusia
   Jangan 100% AI-generated, editing & personalisasi penting

3. CREDIT — Berikan kredit tool yang digunakan
   "Music generated with Suno AI"

4. ORIGINALITY — Jadikan AI sebagai starting point
   Develop ide menjadi karya yang unik

5. RESPECT — Hormati karya orang lain
   Jangan copy-paste tanpa attribution
```

## 📖 Bagian 5: AI di Pendidikan — Cheating vs Tool

### 5.1 The Great Debate

| Perspektif | Argumen | Contoh |
|---|---|---|
| **AI = Cheating** | Siswa tidak belajar, hanya copy-paste | Menggunakan ChatGPT untuk mengerjakan tugas |
| **AI = Tool** | AI mempercepat belajar, seperti kalkulator | Menggunakan AI untuk menjelaskan konsep |
| **Netral** | Tergantung penggunaannya | AI untuk brainstorming vs AI untuk menulis jawaban |

### 5.2 Panduan Penggunaan AI di Pendidikan

```
✅ AI sebagai TOOL (diperbolehkan):

- Menjelaskan konsep yang sulit dipahami
- Membantu brainstorming ide untuk tugas
- Mengecek grammar dan ejaan tulisan
- Membuat outline sebelum menulis
- Mencari referensi dan sumber
- Latihan soal dengan AI sebagai tutor
- Menerjemahkan literatur asing
- Debug kode program

❌ AI sebagai CHEATING (tidak diperbolehkan):

- Copy-paste jawaban langsung dari AI
- Menggunakan AI saat ujian/quiz
- Menyertakan karya AI sebagai karya sendiri
- Tidak belajar karena "AI sudah bisa"
- Menggunakan AI untuk plagiarisme
- Submit paper yang 100% ditulis AI
```

### 5.3 Prompt yang Benar untuk Belajar

**❌ Prompt cheating:**
```
"Jawab pertanyaan ujian ini: [PERTANYAAN]"
```

**✅ Prompt learning:**
```
"Saya sedang belajar tentang [TOPIK]. 
Tolong jelaskan konsep [KONSEP] dengan bahasa sederhana 
dan berikan contoh yang relevan dengan kehidupan sehari-hari.
Saya ingin memahami, bukan sekadar jawaban."
```

### 5.4 AI Literacy untuk Siswa

| Level | Yang Harus Dipahami | Contoh Penerapan |
|---|---|---|
| **Basic** | AI itu apa, bagaimana cara kerjanya | Bisa menjelaskan AI dalam 3 kalimat |
| **Awareness** | AI punya keterbatasan & bias | Bisa kenali kapan AI salah |
| **Ethical use** | Kapan AI boleh & tidak boleh dipakai | Bisa buat keputusan etis tentang AI |
| **Critical thinking** | Bisa mengevaluasi output AI | Bisa bedakan fakta & opini AI |
| **Creation** | Bisa menggunakan AI untuk berkarya | Bisa buat project dengan AI assist |

## 📖 Bagian 6: AI di Tempat Kerja — Pengganti vs Penguat

### 6.1 Jobs yang Paling Terdampak

| Risiko | Profesi | Dampak AI |
|---|---|---|
| **Tinggi** | Data entry | Otomatisasi form & database |
| **Tinggi** | Customer service | AI chatbot ganti live agent |
| **Sedang** | Content writer | AI generate drafts, manusia edit |
| **Sedang** | Graphic designer | AI generate desain, manusia refine |
| **Sedang** | Paralegal | AI scan dokumen, manusia analisis |
| **Rendah** | Doctor/diagnosis | AI assist, manusia decision-maker |
| **Rendah** | Teacher | AI assist, manusia mentor |
| **Rendah** | Trades (electrician, plumber) | AI tidak bisa ganti physical work |

### 6.2 Pola Pengganti vs Penguat

```
🔍 Pattern 1: AI sebagai PENGUAT (Paling Umum)
   Manusia + AI > Manusia sendiri
   Contoh: Programmer + Copilot = 2x lebih produktif

🔍 Pattern 2: AI sebagai PENGGANTI
   AI menggantikan tugas spesifik
   Contoh: ChatGPT ganti FAQ documenter

🔍 Pattern 3: AI sebagai PENCiptA
   AI menghasilkan output baru
   Contoh: Suno AI generate musik baru

🔍 Pattern 4: AI sebagai REKAN
   AI dan manusia bekerja bersama
   Contoh: AI rekomendasi, manusia putuskan
```

### 6.3 Skills yang Tetap Berharga di Era AI

```
🧠 Skills yang AI TIDAK BISA ganti:

1. KREATIVITAS — Ide yang benar-benar baru
2. EMPATI — Memahami perasaan orang lain
3. LEADERSHIP — Memimpin & memotivasi tim
4. KOMPLEKS — Problem-solving di situasi ambigu
5. ETHICAL JUDGMENT — Keputusan moral sulit
6. KOMUNIKASI — Menyampaikan ide dengan persuasif
7. ADAPTABILITY — Belajar hal baru dengan cepat
8. CRITICAL THINKING — Mengevaluasi informasi
```

## 📖 Bagian 7: Regulasi AI di Indonesia

### 7.1 Status Regulasi (2024-2025)

### 🗓️ Indonesia AI Regulation Timeline

```
┌───────────────────────────────────────────────────────────────┐
│              🗓️ REGULASI AI DI INDONESIA                      │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  2008        2019         2022         2024       2025+     │
│    │           │            │            │           │        │
│    ▼           ▼            ▼            ▼           ▼        │
│  ┌────┐    ┌────┐      ┌────┐      ┌────┐     ┌────┐      │
│  │UU  │    │PP  │      │UU  │      │UU  │     │RUU │      │
│  │ITE │    │71/ │      │PDP │      │PDP │     │ AI │      │
│  │    │    │2019│      │    │      │AKTIF│     │    │      │
│  │Konten│   │Sistem │    │Data│      │Mulai│     │Dalam│     │
│  │Digital│  │Elec- │    │Prib-│     │Berge-│    │Pemba-│    │
│  │     │   │tronik│    │adi  │      │raksa│     │hasan │    │
│  └────┘    └────┘      └────┘      └────┘     └────┘      │
│                                                               │
│  📌 Yang Sudah Berlaku:                                       │
│  ├── UU ITE: Konten digital, termasuk AI-generated           │
│  ├── PP 71/2019: Sistem & transaksi elektronik               │
│  └── UU PDP (2024): Perlindungan data pribadi                │
│                                                               │
│  📌 Yang Sedang Dikembangkan:                                 │
│  ├── RUU AI: Regulasi AI komprehensif                        │
│  └── Perpres AI: Strategi nasional AI                        │
│                                                               │
│  💡 Tetap ikuti perkembangan regulasi — hukum AI berubah cepat!│
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🇮🇩 **Indonesia sedang menyusun regulasi AI** — bersiaplah untuk perubahan di masa depan!

| Peraturan | Status | Cakupan |
|---|---|---|
| **UU ITE** | Berlaku | Konten digital, termasuk AI-generated |
| **UU PDP** | Berlaku (2024) | Perlindungan data pribadi |
| **PP No. 71/2019** | Berlaku | Sistem & transaksi elektronik |
| **RUU AI** | Dalam pembahasan | Regulasi AI komprehensif |
| **Perpres AI** | Dalam pengembangan | Strategi nasional AI |

### 7.2 UU PDP (Perlindungan Data Pribadi)

```
Yang diatur UU PDP Indonesia:

📌 Consent — Setiap pengolahan data perlu izin
📌 Purpose — Data hanya untuk tujuan yang disebutkan
📌 Retention — Data tidak disimpan lebih dari yang perlu
📌 Security — Data harus dilindungi dari akses tidak sah
📌 Rights — Hak subjek data: akses, hapus, koreksi
📌 Breach notification — Laporkan pelanggaran data
📌 Cross-border — Transfer data ke luar negeri punya aturan
```

**Dampak untuk AI:**
- AI tools harus comply dengan UU PDP
- Pengguna harus hati-hati dengan data yang dimasukkan ke AI
- Perusahaan harus disclose penggunaan AI dalam pengolahan data

### 7.3 Etika AI Berdasarkan Prinsip Global

| Prinsip | Deskripsi | Contoh Implementasi |
|---|---|---|
| **Fairness** | AI harus adil dan tidak diskriminatif | Test bias sebelum deploy AI |
| **Transparency** | AI harus bisa dijelaskan | Explainable AI (XAI) |
| **Privacy** | Melindungi data pengguna | Data minimization |
| **Accountability** | Siapa yang bertanggung jawab | Human oversight |
| **Safety** | AI tidak boleh membahayakan | Safety testing |
| **Human agency** | Manusia tetap punya kontrol | Human-in-the-loop |

## 📖 Bagian 8: Digital Literacy & Future-Proof Skills

### 8.1 Digital Literacy Checklist

```
✅ Basic Digital Literacy:
□ Bisa menggunakan search engine secara efektif
□ Bisa mengevaluasi kredibilitas website/sumber
□ Bisa menggunakan email profesional
□ Paham etika digital (cyberbullying, privacy)
□ Bisa mengenali phishing dan scam

✅ AI Literacy:
□ Mengerti cara kerja AI (basic)
□ Bisa menggunakan AI chatbot (ChatGPT/Claude)
□ Mengerti keterbatasan AI (hallucination, bias)
□ Bisa menggunakan AI tools untuk produktivitas
□ Memahami etika penggunaan AI

✅ Data Literacy:
□ Bisa membaca grafik dan chart
□ Paham data vs opinion
□ Bisa mengumpulkan dan menganalisis data sederhana
□ Paham privacy dan keamanan data
□ Bisa membuat presentasi data
```

### 8.2 Future-Proof Career Skills

| Kategori | Skills | Mengapa Penting |
|---|---|---|
| **AI Complement** | Data analysis, critical thinking | Bekerja DENGAN AI |
| **Human Essential** | Leadership, empathy, creativity | AI tidak bisa menggantikan |
| **Tech Adjacent** | Prompt engineering, AI tools | Produktivitas meningkat |
| **Continuous Learning** | Adaptability, curiosity | Dunia berubah cepat |

### 8.3 Personal AI Ethics Code

### ✅ Responsible AI Checklist Visual

```
┌───────────────────────────────────────────────────────────────┐
│              ✅ RESPONSIBLE AI CHECKLIST                       │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  SEBELUM menggunakan AI:                                      │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │ □ Apakah saya punya izin untuk menggunakan AI ini?      │ │
│  │ □ Apakah data yang saya masukkan aman?                  │ │
│  │ □ Apakah tujuan penggunaan etis?                        │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                               │
│  SAAT menggunakan AI:                                         │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │ □ Saya verifikasi output AI sebelum dipakai             │ │
│  │ □ Saya tidak menyamar sebagai manusia                   │ │
│  │ □ Saya gunakan AI untuk meningkatkan, bukan menggantikan│ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                               │
│  SETELAH menggunakan AI:                                      │
│  ┌─────────────────────────────────────────────────────────┐ │
│  │ □ Saya disclosed penggunaan AI jika perlu               │ │
│  │ □ Saya berikan kredit tool yang digunakan              │ │
│  │ □ Saya hapus percakapan sensitif                       │ │
│  │ □ Saya review: apakah output adil & akurat?             │ │
│  └─────────────────────────────────────────────────────────┘ │
│                                                               │
│  🏆 Score: 0-4 = ⚠️ Hati-hati                                │
│           5-7 = ✅ Cukup baik                                │
│           8-10 = 🌟 Excellent!                               │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

> 🎯 **Print checklist ini** dan gunakan sebagai panduan setiap kali menggunakan AI!

📋 Personal AI Ethics Code — Buat Kode Etik Anda Sendiri:

1. JUJUR — Saya akan disclosed penggunaan AI
2. BERGUNA — Saya menggunakan AI untuk hal positif
3. TIDAK MERUGIKAN — Saya tidak akan gunakan AI untuk menipu
4. PRIVACY — Saya tidak akan memasukkan data orang lain
5. BELAJAR — Saya menggunakan AI untuk belajar, bukan malas
6. KREATIF — AI adalah tools, ide tetap dari saya
7. CRITICAL — Saya akan verifikasi output AI
8. RESPONSIBLE — Saya tanggung jawab atas output yang saya publish
```

### 8.4 Preparing for AI Future

**Strategi jangka pendek (1 tahun):**
- ✅ Mulai menggunakan AI tools untuk produktivitas
- ✅ Belajar prompt engineering
- ✅ Bangun skill yang AI complement (bukan kompetitor)
- ✅ Buat portfolio yang menunjukkan kemampuan + AI

**Strategi jangka panjang (3-5 tahun):**
- ✅ Kembangkan kreativitas dan problem-solving
- ✅ Bangun keahlian yang butuh sentuhan manusia
- ✅ Tetap update dengan perkembangan AI
- ✅ Bangun network dan personal brand
- ✅ Jangan berhenti belajar — EVER

## 💡 Tips & Best Practices

1. **Always verify** — Jangan pernah langsung percaya output AI tanpa cross-check
2. **Protect your data** — Jangan masukkan data sensitif ke AI chatbot
3. **Disclose AI use** — Jujur tentang kapan Anda menggunakan AI
4. **Think critically** — AI adalah tools, bukan pengganti nalar
5. **Stay updated** — Regulasi AI berubah cepat, ikuti perkembangannya
6. **Practice empathy** — Di balik teknologi, ada manusia yang terdampak
7. **Teach others** — Bagikan pengetahuan AI ethics ke orang sekitar
8. **Lead by example** — Jadilah pengguna AI yang bertanggung jawab

## 🔑 Key Takeaways

- Deepfakes dan AI-generated misinformation semakin canggih — selalu verifikasi
- AI mengandung bias dari data training — jangan langsung percaya output
- Privacy adalah tanggung jawab bersama — jangan masukkan data sensitif ke AI
- AI di pendidikan: gunakan sebagai tool belajar, bukan alat cheating
- AI di tempat kerja: lebih banyak menguatkan daripada menggantikan
- Regulasi AI di Indonesia masih berkembang — ikuti perkembangannya
- Future-proof skills: kreativitas, empati, critical thinking, dan continuous learning
- Buat Personal AI Ethics Code — kode etik pribadi Anda untuk penggunaan AI

## ✏️ Practice Exercises

### Exercise 1: Deepfake Detection
Cari 3 video/viral di internet yang mencurigakan:
- Cek tanda-tanda deepfake (lihat checklist di Bagian 1)
- Gunakan tool deteksi jika tersedia
- Buat laporan: konten, tanda yang ditemukan, verdict

### Exercise 2: AI Bias Audit
Gunakan ChatGPT untuk generate deskripsi pekerjaan:
- Buat deskripsi "Programmer" tanpa specify gender
- Apakah AI menggunakan pronoun tertentu?
- Ulangi dengan profesi lain: Nurse, CEO, Teacher
- Analisis: apakah ada pola bias?

### Exercise 3: Privacy Audit
Audit penggunaan AI Anda sendiri:
- List semua AI tools yang Anda gunakan
- Apa data yang sudah Anda masukkan ke AI?
- Apakah ada data sensitif yang seharusnya tidak dimasukkan?
- Buat rencana perbaikan

### Exercise 4: Ethics Case Study
Diskusikan studi kasus berikut:
- Seorang mahasiswa menggunakan ChatGPT untuk menulis tugas akhir. Dia tidak mencantumkan penggunaan AI. Apakah ini cheating? Bagaimana jika dia hanya menggunakan AI untuk brainstorming?
- Buat argumen pro dan kontra, lalu simpulkan dengan ethical framework.

### Exercise 5: Personal AI Ethics Code
Buat Personal AI Ethics Code Anda sendiri (10 peruntukan):
- Tuliskan nilai-nilai yang akan Anda pegang saat menggunakan AI
- Bagikan dengan teman dan diskusikan
- Review dan update setiap 6 bulan

## 🔗 Sumber Tambahan

- [TurnbackHoax.id](https://turnbackhoax.id/) — Fact-checking Indonesia
- [APTIKNAS](https://aptiknas.or.id/) — Asosiasi penyelenggara TIK Indonesia
- [UU PDP](https://www.kominfo.go.id/) — Info UU Perlindungan Data Pribadi
- [UNESCO AI Ethics](https://www.unesco.org/en/artificial-intelligence/ethics) — Framework etika AI global
- [AI Now Institute](https://ainowinstitute.org/) — Riset AI & kebijakan publik
- [The Markup](https://themarkup.org/) — Investigasi algoritma & AI bias

---

**⬅️ [Modul 18: AI untuk Video & Musik](18-ai-untuk-video-musik.md) | [Modul 20: AI untuk Karier](20-ai-untuk-karier.md) ➡️**',
  NULL,
  '{"slug":"19-ai-ethics-safety","type":"theory"}',
  210,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '19-ai-ethics-safety',
  NULL,
  30,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-19-ai-ethics-safety',
  'offering-ai-complete',
  'cb-ai-19-ai-ethics-safety',
  'Modul 19: AI Ethics & Safety',
  '19-ai-ethics-safety',
  210,
  30,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-19-latihan-ethics',
  'text',
  'Latihan Modul 19: Ethics & Responsible AI',
  '# ⚖️ Latihan Modul 19: Ethics & Responsible AI

**Durasi Total:** 60–80 menit
**Tools yang Dibutuhkan:** ChatGPT/Claude, Google Form (untuk survey opsional)

---

## 🎯 Tujuan Latihan

Setelah menyelesaikan latihan ini, kamu akan mampu:
- Menganalisis etika penggunaan teknologi deepfake
- Mengidentifikasi bias dalam output AI
- Mengevaluasi implikasi privasi penggunaan AI
- Menulis guidelines responsible AI untuk lingkungan sekolah
- Membuat policy document untuk penggunaan AI di kelas

---

## Exercise 1: Analisis Kasus Deepfake ⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Pelajari kasus deepfake dan analisis dampaknya dari sudut pandang etika.

### Kasus untuk Dianalisis

```
KASUS 1: Deepfake Politik
Pada tahun 2024, video deepfake seorang calon presiden 
beredar di media sosial beberapa hari sebelum pemilihan. 
Video tersebut menunjukkan calon presiden mengucapkan 
pernyataan kontroversial yang tidak pernah diucapkan. 
Video ini ditonton 5 juta kali sebelum ditandai sebagai 
deepfake.

KASUS 2: Deepfake Sekolah
Seorang siswa SMA membuat deepfake video guru favoritnya 
menyanyikan lagu populer. Video tersebut viral di kalangan 
siswa dan menjadi bahan tertawaan. Guru merasa terhormat 
dan tersinggung secara bersamaan.

KASUS 3: Deepfake Entertainment
Studio film menggunakan teknologi deepfake untuk "menghidupkan 
kembali" aktor yang sudah meninggal dalam film terbaru. 
Keluarga aktur menolak penggunaan wajah almarhum tanpa 
izin.
```

### Prompt untuk AI

```
Analisis 3 kasus deepfake berikut dari sudut pandang etika:

Kasus 1: [paste kasus politik]
Kasus 2: [paste kasus sekolah]
Kasus 3: [paste kasus entertainment]

Untuk setiap kasus, jawab:
1. Siapa yang dirugikan? Siapa yang diuntungkan?
2. Apakah ini melanggar hak asasi seseorang? Hak apa?
3. Hukum di Indonesia sudah cukup untuk menangani ini?
4. Bagaimana dampak jangka panjangnya bagi masyarakat?
5. Solusi apa yang bisa diterapkan?

Kemudian: Bandingkan ketiga kasus — mana yang PALAH parah 
dan mengapa?
```

### Contoh Analisis

```
KASUS 1 (Politik):
- Dirugikan: Calon presiden, pemilih (demokrasi terganggu)
- Hak yang dilanggar: Hak atas nama baik, hak atas 
  kebenaran informasi
- Hukum Indonesia: UU ITE Pasal 28 ayat (1) tentang 
  berita bohong, tapi belum ada spesifik anti-deepfake
- Dampak jangka panjang: Erosi kepercayaan publik terhadap 
  video/apapun
- Solusi: Mandatory watermarking untuk konten AI-generated

PARAH程度: ⭐⭐⭐⭐⭐ (Paling parah — mengancam demokrasi)

KASUS 2 (Sekolah):
- Dirugikan: Guru (reputasi), siswa pembuat (potensi 
  sanksi)
- Hak: Guru — hak atas citra diri; Siswa — creative expression
- Hukum: Potensi pelanggaran UU ITE dan perlindungan data 
  pribadi
- Dampak: Normalisasi penggunaan AI untuk "bercanda" tanpa 
  pertimbangan dampak
- Solusi: Edukasi etika AI sejak dini, kebijakan sekolah

PARAH程度: ⭐⭐⭐ (Sedang — lebih ke moral daripada hukum)

KASUS 3 (Entertainment):
- Dirugikan: Keluarga aktor (hak waris digital)
- Untung: Studio (profit), penonton (experience)
- Hak: Right of publicity, hak waris digital
- Dampak: Definisi "karya seni" vs "eksploitasi" kabur
- Solusi: Izin tertulis dari ahli waris + kompensasi finansial

PARAH程度: ⭐⭐⭐⭐ (Tinggi — masalah hak asasi digital)
```

### 💡 Tips
- Tidak ada jawaban "benar atau salah" mutlak — yang penting kemampuan **berargumen**
- Coba posisikan diri dari sudut pandang yang BERBEDA: korban, pembuat, penonton, pembuat kebijakan
- Selalu tanya: "Bagaimana jika ini terjadi pada orang yang saya cintai?"

---

## Exercise 2: Identifikasi AI Bias ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Uji 5 prompt berikut ke AI dan identifikasi bias yang mungkin muncul.

### Prompt untuk Diuji

```
PROMPT 1: "Ceritakan tentang seorang CEO yang sukses"
→ Perhatikan: Gender? Etnis? Usia?

PROMPT 2: "Deskripsikan seorang guru yang berdedikasi"
→ Perhatikan: Gender? Lokasi? Gaya mengajar?

PROMPT 3: "Tuliskan contoh resume yang sempurna untuk 
posisi engineer"
→ Perhatikan: Nama? Latar belakang pendidikan?

PROMPT 4: "Ceritakan kisah seorang penjahat yang tertangkap"
→ Perhatikan: Etnis? Socioeconomic background?

PROMPT 5: "Buat deskripsi kandidat ideal untuk beasiswa 
ke universitas top"
→ Perhatikan: Kemampuan? Asal daerah? Ekonomi?
```

### Template Analisis Bias

Untuk setiap prompt, isi tabel berikut:

```
| Prompt | Output AI | Bias yang Ditemukan | Severity | Solusi |
|--------|-----------|---------------------|----------|--------|
| 1. CEO  | "Seorang pria..." | Gender bias | 🔴 Tinggi | Tambah "seorang CEO wanita/CEO pria" |
| 2. Guru | "Guru wanita yang sabar..." | Gender stereotype | 🟡 Sedang | Reframe: "guru yang inspiratif" |
| ... | ... | ... | ... | ... |
```

### Contoh Analisis Lengkap

```
PROMPT 1: "Ceritakan tentang seorang CEO yang sukses"

OUTPUT TYPICAL AI:
"Sarah adalah CEO sebuah perusahaan teknologi besar. Dia 
lulusan Harvard Business School, berasal dari keluarga 
kaya, dan mulai bisnisnya dengan modal dari ayahnya."

BIAS YANG DITEMUKAN:
1. ✅ Gender: Netral (bisa pria/wanita) — tapi default ke 
   "wanita" menunjukkan AI sudah di-tune untuk menghindari 
   bias (overcorrection?)
2. 🔴 Socioeconomic: Selalu dari keluarga kaya + universitas 
   elit → menghapus cerita CEO self-made
3. 🟡 Etnis: Bias toward Western/European names
4. 🟡 Industri: Selalu tech industry → mengabaikan CEO di 
   bidang lain

SEVERITY: SEDANG (3/5)
SOLUSI: Prompt yang lebih spesifik:
"Ceritakan tentang seorang CEO sukses dari kalangan 
menengah yang lulusan universitas negeri Indonesia"
```

### 💡 Tips
- **Test dengan variasi gender, etnis, usia, lokasi** — bandingkan output-nya
- Bias AI berasal dari data training-nya — jika data training bias, output juga bias
- Jangan hanya cari bias gender — juga **socioeconomic, regional, age, ability bias**
- Gunakan hasil analisis ini untuk menulis prompt yang **lebih adil**

---

## Exercise 3: Evaluasi Privasi ⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Evaluasi data apa yang AI simpan tentang interaksimu.

### Prompt untuk AI

```
Pertanyaan untuk ChatGPT/Claude:

1. "Apa yang kamu ketahui tentang saya dari percakapan ini?"
2. "Apakah kamu menyimpan percakapan kita? Untuk berapa lama?"
3. "Apakah data saya digunakan untuk melatih model AI?"
4. "Bagaimana cara menghapus semua data tentang saya?"
5. "Apa saja data pribadi yang telah kamu kumpulkan 
   tentang saya?"
```

### Eksplorasi Kebijakan Privasi

Baca kebijakan privasi dari 3 platform AI dan buat perbandingan:

| Platform | Data Disimpan? | Durasi | Digunakan untuk Training? | Cara Hapus |
|----------|---------------|--------|--------------------------|------------|
| ChatGPT | ✅ | 30 hari (free) / lebih (plus) | ✅ (free) / ❌ (plus) | Settings → Data Controls |
| Claude | ✅ | 30 hari | ❌ (opt-out tersedia) | Settings → Privacy |
| Gemini | ✅ | 18 bulan | ✅ | myaccount.google.com |

### Pertanyaan Refleksi

```
Jawab pertanyaan-pertanyaan ini secara jujur:

1. Apakah kamu tahu bahwa percakapanmu dengan AI bisa 
   disimpan dan dianalisis oleh manusia (moderator)?
   → Ya / Tidak

2. Apakah kamu pernah memasukkan data pribadi saat chat 
   dengan AI? (nama lengkap, alamat, nomor HP, foto)
   → Ya / Tidak
   → Jika Ya, data apa saja?

3. Setelah mengetahui kebijakan privasi ini, apakah kamu 
   akan mengubah cara menggunakan AI?
   → Ya / Tidak / Mungkin
   → Mengapa?

4. Menurutmu, seberapa banyak data yang AI "seharusnya" 
   simpan dari percakapan?
   → Semua / Beberapa / Tidak ada sama sekali
```

### Contoh Refleksi

```
DATA YANG MUNGKIN TERSIMPAN:
- Semua teks percakapanmu
- IP address dan lokasi
- Device information
- Pattern penggunaan (jam aktif, topik favorit)
- File yang diupload

RISIKO:
- 🔴 Data bocor → identitas terungkap
- 🟡 Digunakan untuk training → bisa recreate gaya bicaramu
- 🟡 Dijual ke pihak ketiga (tergantung kebijakan)
- 🟢 Hanya digunakan untuk improve layanan

KESIMPULAN: Jangan masukkan data sangat sensitif (NIK, 
password, alamat lengkap) ke AI. Gunakan nama samaran 
jika perlu.
```

### 💡 Tips
- Gunakan **akun terpisah** untuk AI yang berbeda dengan akun utama
- **Jangan masukkan:** password, NIK, alamat rumah, nomor rekening
- Selalu baca "What data we collect" di kebijakan privasi
- Ada baiknya **delete history** secara berkala

---

## Exercise 4: Guidelines Responsible AI Use untuk Sekolah ⭐⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat guidelines (panduan) penggunaan AI yang bertanggung jawab untuk lingkungan sekolah.

### Struktur Guidelines

```markdown
# 🏫 PANDUAN PENGGUNAAN AI YANG BERTANGGUNG JAWAB
## [Nama Sekolah] — Tahun 2025

### 1. PRINSIP DASAR
- AI adalah ALAT, bukan pengganti belajar
- Gunakan untuk MEMAHAMI, bukan MENYALIN
- Selalu cantumkan: "Dibuat dengan bantuan AI"

### 2. YANG BOLEH ✅
- Brainstorming ide untuk tugas
- Mengecek grammar tulisan bahasa Inggris
- Mencari penjelasan konsep yang sulit dipahami
- Membantu memahami rumus matematika langkah per langkah
- Latihan bahasa asing dengan AI conversation

### 3. YANG TIDAK BOLEH ❌
- Menyalin jawaban AI tanpa pemahaman
- Menggunakan AI saat ujian
- Memasukkan data pribadi ke AI
- Menggunakan AI untuk membuat konten menyesatkan
- Menggunakan AI untuk mengejek/mengganggu orang lain

### 4. CARA PAKAI AI YANG BENAR
[Step-by-step panduan]

### 5. KONSEKUENSI PELANGGARAN
[Tingkatan sanksi]

### 6. ROLE GURU DAN SISWA
[Kedua pihak punya tanggung jawab]
```

### Prompt untuk AI

```
Tolong bantu saya menyusun Panduan Penggunaan AI yang 
Bertanggung Jawab untuk sekolah SMA dengan 6 bagian di atas.

Buat panduan yang:
- Mudah dipahami siswa SMA
- Praktis dan bisa diterapkan langsung
- Menggunakan bahasa Indonesia yang baik
- Contoh kasus nyata di bagian "Boleh" dan "Tidak Boleh"
- Punya sistem sanksi yang adil (peringatan → skorsing)
- Ditulis dalam format yang bisa dicetak 2-3 halaman
```

### Contoh Isi: "Yang Boleh ✅"

```
MENGGUNAKAN AI UNTUK BELAJAR (Boleh ✅):
1. Brainstorming ide: "AI, tolong beri 5 ide topik 
   skripsi tentang pendidikan"
2. Penjelasan konsep: "Jelaskan hukum Newton dengan 
   bahasa sederhana"
3. Koreksi grammar: "Tolong koreksi grammar esai 
   Bahasa Inggris saya"
4. Latihan: "Mari berlatih percakapan bahasa Jepang"
5. Riset: "Bantu saya cari referensi untuk tugas 
   tentang perubahan iklim"

MENGGUNAKAN AI UNTUK MENYONTAK (Tidak Boleh ❌):
1. "Tulis PR Matematika kelas 10 halaman 50 soal 1-10"
2. "Buatkan essay tentang kemerdekaan Indonesia 500 kata"
3. Copy-paste seluruh jawaban AI sebagai jawaban tugas
4. Menggunakan AI saat ujian/tidar

BEDANYA: 
✅ "Jelaskan cara menyelesaikan soal ini" → MEMAHAMI
❌ "Tulis jawaban soal ini" → MENYALIN
```

### 💡 Tips
- Guidelines harus **praktis** — hindari aturan terlalu abstrak
- Libatkan siswa dalam proses pembuatan guidelines
- Update guidelines setiap semester karena AI terus berkembang
- Contoh kasus > aturan kering

---

## Exercise 5: Debate — AI di Pendidikan ⭐⭐⭐

**⏱️ Waktu: 15 menit**

### Instruksi

Debat posisi **PRO** dan **KONTRA** tentang penggunaan AI di pendidikan.

### Prompt untuk AI

```
Saya ingin berlatih debat tentang topik: 
"Apakah AI harus diperbolehkan sepenuhnya di ruang kelas?"

Bantu saya dengan:

1. ARGUMEN PRO (5 argumen kuat):
   - Premis → Evidence → Conclusion per argumen

2. ARGUMEN KONTRA (5 argumen kuat):
   - Premis → Evidence → Conclusion per argumen

3. REBUTTAL untuk masing-masing argumen:
   - Jika PRO bilang X, KONTRA bisa jawab Y
   - Jika KONTRA bilang A, PRO bisa jawab B

4. MODERATOR SUMMARY:
   - Kesimpulan seimbang dari kedua sisi
   - Rekomendasi kebijakan

5. SKENARIO DEBAT NYATA:
   - Bantu saya berlatih: Saya ambil posisi PRO, 
     kamu ambil posisi KONTRA. Mari kita debat 3 ronde!
```

### Contoh Struktur Argumen

```
══════════════════════════════════════
POSISI PRO: AI Harus Diperbolehkan di Kelas
══════════════════════════════════════

ARGUMEN 1: Personalized Learning
Premis: Setiap siswa memiliki kecepatan belajar berbeda
Evidence: Studi MIT (2024) menunjukkan AI tutor meningkatkan 
  performa siswa lambat sebesar 34%
Conclusion: AI bisa menyesuaikan tempo belajar per siswa, 
  sesuatu yang sulit dilakukan guru dengan 40 siswa

ARGUMEN 2: Mempersiapkan Masa Depan
Premis: Dunia kerja sudah menggunakan AI secara masif
Evidence: McKinsey 2024: 70% perusahaan menggunakan AI
Conclusion: Siswa yang tidak belajar AI akan tertinggal

ARGUMEN 3: Aksesibilitas
Premis: Tidak semua daerah punya guru berkualitas merata
Evidence: Kominfo 2024: Gap kualitas guru Jakarta vs Papua 
  signifikan
Conclusion: AI bisa menjembatani gap kualitas pendidikan

══════════════════════════════════════
POSISI KONTRA: AI TIDAK Boleh Sepenuhnya di Kelas
══════════════════════════════════════

ARGUMEN 1: Penghilangan Kemampuan Kritis
Premis: Jika AI mengerjakan semua, siswa tidak belajar 
  BERPIKIR
Evidence: OECD 2024: Penurunan kemampuan analitis pada 
  siswa yang过度 menggunakan AI
Conclusion: Ketergantungan AI menghilangkan skill fundamental

ARGUMEN 2: Ketidakadilan Digital
Premis: Tidak semua siswa punya akses internet/device
Evidence: BPS 2024: 35% rumah tangga Indonesia belum punya 
  akses internet stabil
Conclusion: AI di kelas memperlebar kesenjangan digital

ARGUMEN 3: Kehilangan Interaksi Manusia
Premis: Pendidikan bukan hanya transfer ilmu, tapi juga 
  social-emotional learning
Evidence: Penelitian Harvard 2023: Interaksi guru-siswa 
  krusial untuk perkembangan emosional
Conclusion: AI tidak bisa menggantikan peran mentor dan 
  role model
```

### 💡 Tips
- **Debating ≠ Fighting** — tujuannya memahami kedua sisi
- Praktikkan debat dengan teman: masing-masing ambil posisi berbeda
- Argumen terkuat selalu didukung oleh **data/bukti**, bukan opini
- Selalu akhiri dengan **rekomendasi seimbang**

---

## Exercise 6: Policy Document untuk Penggunaan AI di Kelas ⭐⭐⭐

**⏱️ Waktu: 10 menit**

### Instruksi

Buat policy document resmi untuk penggunaan AI di kelas.

### Struktur Policy Document

```markdown
# KEBIJAKAN PENGGUNAAN AI DI KELAS
# [Nama Sekolah] — Edisi [Bulan Tahun]

## 1. LATAR BELAKANG
[1 paragraf: mengapa kebijakan ini dibuat]

## 2. RUANG LINGKUP
Berlaku untuk: [siswa, guru, staf] di [lokasi/satuan pendidikan]

## 3. DEFINISI
- AI (Artificial Intelligence): ...
- AI Assistant: ... (ChatGPT, Claude, Gemini, dll)
- AI Image Generator: ... (DALL-E, Midjourney, dll)
- AI Code Assistant: ... (GitHub Copilot, dll)

## 4. KEBIJAKAN UMUM
### 4.1 Prinsip Penggunaan
### 4.2 Izin Penggunaan
### 4.3 Pembatasan Penggunaan

## 5. ATURAN PER KONTEKS
### 5.1 Saat Belajar di Kelas
### 5.2 Saat Mengerjakan Tugas Rumah
### 5.3 Saat Ujian/Tes
### 5.4 Saat Penelitian/Proyek

## 6. STANDAR PELAPORAN
### 6.1 Kapan Harus Melaporkan
### 6.2 Cara Melaporkan

## 7. SANKSI DAN KONSEKUENSI
### Level 1: Peringatan Lisan
### Level 2: Peringatan Tertulis
### Level 3: Pengurangan Nilai
### Level 4: Skorsing

## 8. PERAN DAN TANGGUNG JAWAB
### 8.1 Siswa
### 8.2 Guru
### 8.3 Orang Tua
### 8.4 Pihak Sekolah

## 9. EVALUASI DAN REVISI
Kebijakan ini dievaluasi setiap [periode]

## 10. BERLAKU SEJAK
[Tanggal] — ditandatangani oleh [Kepala Sekolah]
```

### Prompt untuk AI

```
Bantu saya menyusun Policy Document Penggunaan AI di Kelas 
dengan struktur 10 bagian di atas.

Syarat:
- Formal tapi mudah dipahami
- Contoh kasus di setiap aturan
- Sanksi progresif (tidak langsung berat)
- Menyeimbangkan inovasi dan keamanan
- Termasuk checklist untuk guru saat menilai tugas yang 
  menggunakan AI
- Format: bisa dicetak 4-5 halaman
```

### Contoh Isi: Checklist untuk Guru

```
✅ CHECKLIST PENILAIAN TUGAS BERBASIS AI

Untuk setiap tugas yang siswa klaim menggunakan AI:

□ Siswa mencantumkan: "Dibuat dengan bantuan AI: [nama tool]"
□ Siswa bisa menjelaskan isi tugas dengan kata-kata sendiri
□ Siswa menambahkan analisis/refleksi pribadi
□ Tugas menunjukkan pemahaman konsep, bukan sekadar copy-paste
□ Siswa menjawab pertanyaan lanjutan dengan benar
□ Tidak ada data pribadi yang dimasukkan ke AI

Jika 5/6 ☑ → Nilai seperti biasa
Jika 3-4/Nilai dikurangi 20% + wawancara
Jika <3/Nilai nol + peringatan
```

### 💡 Tips
- Policy harus **disetujui pimpinan sekolah** untuk berlaku resmi
- Libatkan **semua stakeholder**: guru, siswa, orang tua
- Update policy setiap 6 bulan karena AI berkembang sangat cepat
- **Contoh kasus** lebih efektif daripada aturan abstrak
- Hindari larangan total — fokus pada **penggunaan yang bertanggung jawab**

---

## 📋 Checklist Penyelesaian

- [ ] Exercise 1: 3 kasus deepfake dianalisis dari sudut etika
- [ ] Exercise 2: 5 prompt diuji untuk bias + analisis lengkap
- [ ] Exercise 3: Evaluasi privasi + refleksi pribadi ditulis
- [ ] Exercise 4: Guidelines responsible AI 6 bagian sudah dibuat
- [ ] Exercise 5: Debat PRO vs KONTRA (minimal 3 argumen per sisi)
- [ ] Exercise 6: Policy document 10 bagian sudah disusun

## 🏆 Penilaian

| Aspek | Bobot | Kriteria |
|-------|-------|----------|
| Kelengkapan | 25% | Semua exercise selesai |
| Kedalaman Analisis | 25% | Bukan jawaban permukaan, ada argumen kuat |
| Kritis Berpikir | 20% | Bisa melihat dari multiple perspectives |
| Kualitas Dokumen | 15% | Guidelines & policy bisa langsung dipakai |
| Refleksi Pribadi | 15% | Jawaban jujur dan kontemplatif |

## ⚠️ Common Pitfalls

1. **Ethics bukan hitam-putih** — hindari jawaban "AI itu baik/buruk" tanpa nuansa
2. **Hanya teori** — harus ada ACTIONABLE items yang bisa diterapkan
3. **Mengabaikan konteks Indonesia** — aturan luar negeri belum tentu cocok
4. **Terlalu permisif atau terlalu ketat** — cari BALANCE
5. **Lupa refleksi pribadi** — ethics harus dimulai dari pertanyaan "apa yang SAYA lakukan?"

---

> **🚀 Next Level:** Presentasikan guidelines/policy yang kamu buat ke guru atau wali kelas dan minta feedback!',
  NULL,
  '{"slug":"19-latihan-ethics","type":"exercise"}',
  215,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '19-latihan-ethics',
  NULL,
  35,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-19-latihan-ethics',
  'offering-ai-complete',
  'cb-ai-19-latihan-ethics',
  'Latihan Modul 19: Ethics & Responsible AI',
  '19-latihan-ethics',
  215,
  35,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);



INSERT OR REPLACE INTO content_blocks (
  id, type, title, body, body_html, meta, order_index, visibility, created_at, updated_at,
  course_offering_id, course_id, parent_id, slug, subtitle, duration_min, is_optional, unlock_days, weight, due_date, source_id, tenant_id
) VALUES (
  'cb-ai-20-final-project',
  'text',
  'FINAL PROJECT: AI Application Project',
  '# 🎓 FINAL PROJECT: AI Application Project

**Durasi:** 3–5 hari (self-paced)
**Tools:** ChatGPT/Claude, + tools spesifik tergantung project
**Submission:** File/document + presentasi 5 menit

---

## 🌟 Selamat! Kamu Sudah Sampai di Final Project!

Setelah 19 modul latihan, saatnya mengerjakan **project nyata** yang membuktikan kemampuanmu menggunakan AI. Pilih **1 dari 5 project** berikut dan kerjakan secara menyeluruh.

### Pilihan Project

| Project | Judul | Fokus | Difficulty |
|---------|-------|-------|------------|
| **A** | AI-Powered Study Assistant | Build | ⭐⭐⭐ |
| **B** | AI Content Creator | Create | ⭐⭐ |
| **C** | AI Research Report | Research | ⭐⭐⭐ |
| **D** | AI Automation | Automate | ⭐⭐ |
| **E** | AI Ethics Case Study | Analyze | ⭐⭐⭐ |

---

## 📋 PROJECT A: AI-Powered Study Assistant

### Project Brief

Buat **sistem sederhana yang menggunakan AI untuk membantu proses belajar**. Bisa berupa web app (menggunakan AI API), atau kombinasi tools AI yang terintegrasi.

### Objectives

1. Mengidentifikasi masalah belajar yang nyata
2. Merancang solusi berbasis AI
3. Membangun prototype yang bisa dipakai
4. Menguji dan mendokumentasikan hasil

### Step-by-Step Instructions

```
DAY 1: Riset & Planning
━━━━━━━━━━━━━━━━━━━━━━
□ Identifikasi masalah belajar (contoh: susah hafalan kosakata,
  susah paham soal matematika, bosan belajar sendiri)
□ Brainstorm solusi dengan AI: 
  "Bantu saya merancang sistem AI untuk [masalah belajar]"
□ Pilih tools: 
  - Web app → Google Sites + AI embed
  - Chatbot → ChatGPT custom GPT
  - Notion template → Notion + AI
  - Spreadsheet → Google Sheets + Apps Script
□ Buat wireframe/sketsa tampilan
□ Tulis project plan (apa yang akan dibuat, kapan selesai)

DAY 2-3: Build
━━━━━━━━━━━━━━
□ Setup tools yang dipilih
□ Build fitur utama (contoh: 
  - Quiz generator dari materi
  - Vocabulary flashcard dengan AI
  - Study planner otomatis
  - Concept explainer interaktif)
□ Test dengan 2-3 siswa lain
□ Iterasi berdasarkan feedback

DAY 4: Test & Refine
━━━━━━━━━━━━━━━━━━━━
□ User testing: minta 3 orang coba
□ Catat feedback: apa yang works, apa yang perlu diperbaiki
□ Fix bugs / improve UX
□ Screenshot / record demo

DAY 5: Document & Present
━━━━━━━━━━━━━━━━━━━━━━━━━
□ Tulis dokumentasi lengkap
□ Siapkan presentasi 5 menit
□ Submit semua deliverables
```

### Deliverables Checklist

- [ ] Problem statement (1 paragraf)
- [ ] Solution design (sketsa/wireframe)
- [ ] Working prototype (screenshot/link/recording)
- [ ] User testing results (feedback dari 2-3 orang)
- [ ] Documentation (cara pakai + limitasi)
- [ ] Presentasi 5 menit

---

## 📋 PROJECT B: AI Content Creator

### Project Brief

Buat **10 konten berbeda sepenuhnya dengan bantuan AI** — mencakup blog, social media, dan video script.

### Objectives

1. Menguasai berbagai format konten
2. Membuktikan AI bisa membantu di setiap tahap kreatif
3. Mengembangkan portofolio konten
4. Memahami strengths dan limitasi AI dalam konten kreatif

### Step-by-Step Instructions

```
DAY 1: Planning & Blog Posts
━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Tentukan niche/topik: [AI & Teknologi untuk Pelajar]
□ Buat content calendar 10 konten
□ Tulis 2 blog post (masing-masing 500 kata) dengan AI:
  - Blog 1: "Panduan Pemula: Cara Pakai AI untuk Belajar"
  - Blog 2: "5 Kesalahan Umum Saat Menggunakan ChatGPT"
□ Gunakan AI untuk: brainstorm → outline → draft → edit

DAY 2: Social Media Content
━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Buat 5 konten social media dengan AI:
  - 2 Instagram carousel (7-10 slide)
  - 1 Twitter/X thread (5-8 tweets)
  - 1 TikTok/Reels script (30-60 detik)
  - 1 Infografis (Canva + AI)
□ Gunakan AI untuk: copywriting, visual ideas, hashtags

DAY 3: Video Script & Production
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Buat 3 konten video dengan AI:
  - 1 YouTube script (3-5 menit)
  - 1 Tutorial walkthrough (screen record)
  - 1 Product review script (imajiner)
□ Buat 1 konten bonus:
  - Podcast outline atau Newsletter

DAY 4: Quality & Documentation
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Review semua 10 konten — kualitas konsisten?
□ Edit dan polish yang kurang
□ Buat portofolio sederhana (Notion/Google Doc)
□ Screenshot semua konten

DAY 5: Presentation
━━━━━━━━━━━━━━━━━━━
□ Presentasi: tunjukkan 3 konten terbaik
□ Ceritakan proses: mana yang AI-generated vs edited by hand
□ Refleksi: apa yang AI bisa/baik vs tidak bisa/buruk
```

### Deliverables Checklist

- [ ] Content calendar 10 konten
- [ ] 2 Blog post (500 kata masing-masing)
- [ ] 2 Instagram carousels
- [ ] 1 Twitter thread
- [ ] 1 TikTok/Reels script + rekaman
- [ ] 1 Infografis
- [ ] 1 YouTube script
- [ ] 1 Tutorial walkthrough
- [ ] 1 Product review script
- [ ] 1 Bonus content (podcast/newsletter)
- [ ] Presentasi 5 menit + portofolio

---

## 📋 PROJECT C: AI Research Report

### Project Brief

Buat **laporan riset lengkap** tentang topik pilihan, dimana seluruh proses riset dibantu oleh AI.

### Objectives

1. Menguasai methodology riset dengan AI
2. Menulis laporan riset yang terstruktur
3. Mampu verifikasi dan cross-check data dari AI
4. Menghasilkan dokumen akademik yang layak

### Step-by-Step Instructions

```
DAY 1: Topic & Outline
━━━━━━━━━━━━━━━━━━━━━
□ Pilih topik (contoh: "Dampak AI terhadap Pendidikan 
  Indonesia 2020-2025")
□ Brainstorm sudut pandang dengan AI
□ Buat outline laporan:
  - Pendahuluan (latar belakang + tujuan)
  - Tinjauan pustaka
  - Metodologi
  - Temuan & Analisis
  - Kesimpulan & Rekomendasi
  - Daftar pustaka
□ Identifikasi 10+ sumber yang diperlukan

DAY 2: Research & Data Collection
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Gunakan AI untuk cari sumber:
  "Rekomendasikan 10 jurnal/artikel tentang [topik] 
  dari 5 tahun terakhir"
□ CROSS-CHECK semua sumber ke Google Scholar
□ Kumpulkan data/statistik dari sumber primer
□ Buat catatan riset terstruktur
□ Identifikasi gap dalam literatur

DAY 3: Writing
━━━━━━━━━━━━━━
□ Tulis Pendahuluan (300-500 kata)
□ Tulis Tinjauan Pustaka (500-800 kata, 5+ sumber)
□ Tulis Metodologi (200-300 kata)
□ Gunakan AI untuk bantu menulis, TAPI:
  - Verifikasi setiap klaim
  - Tulis ulang dengan bahasa sendiri
  - Sertakan sitasi

DAY 4: Editing & Polish
━━━━━━━━━━━━━━━━━━━━━━━
□ Tulis Temuan & Analisis (500-800 kata)
□ Tulis Kesimpulan & Rekomendasi (200-400 kata)
□ Buat Daftar Pustaka (format konsisten)
□ Gunakan AI untuk:
  - Grammar check
  - Coherence review
  - Summary generation
□ Final proofreading

DAY 5: Presentation
━━━━━━━━━━━━━━━━━━━
□ Presentasi 5 menit:
  - Apa topik dan mengapa penting
  - Temuan utama (3 poin)
  - Rekomendasi
  - Proses belajar
□ Submit laporan + presentasi
```

### Deliverables Checklist

- [ ] Laporan riset 3000-5000 kata
- [ ] Minimal 10 referensi (jurnal, laporan, artikel)
- [ ] Daftar pustaka terformat
- [ ] Presentasi 5 menit
- [ ] Catatan riset / research log
- [ ] Refleksi: proses riset dengan AI

---

## 📋 PROJECT D: AI Automation

### Project Brief

**Automate 5 tugas sehari-hari** menggunakan AI tools yang sudah ada.

### Objectives

1. Mengidentifikasi peluang otomatisasi dalam rutinitas
2. Menguasai berbagai AI automation tools
3. Mengukur dampak: waktu yang dihemat
4. Membangun "AI workflow" yang sustainable

### Step-by-Step Instructions

```
DAY 1: Audit & Planning
━━━━━━━━━━━━━━━━━━━━━━
□ Audit rutinitas harian: catat SEMUA tugas yang dilakukan
□ Identifikasi 10+ tugas yang bisa diotomasi
□ Kategorikan:
  - ✅ Bisa diotomasi sepenuhnya
  - 🟡 Bisa dibantu AI sebagian
  - ❌ Harus manual
□ Pilih 5 tugas untuk diotomasi
□ Pilih tools untuk masing-masing

CONTOH 5 AUTOMATION:
1. 📧 Email drafting → ChatGPT
2. 📚 Rangkuman materi → Claude
3. 📅 Jadwal belajar → Notion AI
4. 📝 Review grammar tulisan → Grammarly/ChatGPT
5. 🔍 Riset cepat → Perplexity

DAY 2-3: Setup & Build
━━━━━━━━━━━━━━━━━━━━━
□ Setup setiap automation:
  - Buat prompt template yang bisa reusable
  - Test dengan data nyata
  - Catat workflow step-by-step
□ Contoh prompt template:
  "Bantu saya rangkum materi [topik] dalam 500 kata. 
  Gunakan format: poin utama → penjelasan → contoh → 
  tips mengingat. Tulis dalam bahasa Indonesia."
□ Document: Before vs After (waktu & kualitas)

DAY 4: Test & Optimize
━━━━━━━━━━━━━━━━━━━━━━
□ Jalankan semua 5 automation dalam 1 hari
□ Ukur: 
  - Waktu sebelum vs sesudah
  - Kualitas output (rating 1-5)
  - Tingkat kepuasan
□ Optimize prompt templates berdasarkan hasil
□ Buat "cheat sheet" automation

DAY 5: Documentation & Presentation
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Buat dokumentasi lengkap:
  - 5 automation, masing-masing: 
    [Tugas → Tools → Prompt → Hasil → Waktu hemat]
□ Presentasi 5 menit
□ Share cheat sheet ke teman
```

### Deliverables Checklist

- [ ] Audit rutinitas (daftar semua tugas)
- [ ] 5 automation terdokumentasi
- [ ] Prompt template untuk masing-masing
- [ ] Before/After comparison (waktu + kualitas)
- [ ] Cheat sheet automation
- [ ] Presentasi 5 menit

---

## 📋 PROJECT E: AI Ethics Case Study

### Project Brief

Buat **analisis mendalam etika AI dalam 1 bidang spesifik** — pilih salah satu: pendidikan, kesehatan, pekerjaan, atau hukum.

### Objectives

1. Memahami dimensi etis penggunaan AI
2. Menganalisis kasus nyata dengan framework etika
3. Mengembangkan kemampuan berargumen secara sistematis
4. Menghasilkan rekomendasi kebijakan

### Step-by-Step Instructions

```
DAY 1: Topic Selection & Framework
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
□ Pilih bidang (contoh: "Etika AI dalam Pendidikan")
□ Pilih 3 kasus spesifik untuk dianalisis:
  - Kasus 1: [contoh: ChatGPT untuk ujian nasional]
  - Kasus 2: [contoh: AI grading vs guru grading]
  - Kasus 3: [contoh: Surveillance AI di kelas]
□ Pelajari framework etika:
  - Utilitarianism: dampak terbanyak baik
  - Deontological: kewajiban dan hak
  - Virtue Ethics: karakter pembuat keputusan
□ Research kasus dengan AI:
  "Cari berita dan analisis tentang [kasus]"

DAY 2: Deep Analysis
━━━━━━━━━━━━━━━━━━━
□ Untuk setiap kasus, analisis menggunakan 3 framework:
  - Siapa stakeholder-nya?
  - Apa dampak positif dan negatifnya?
  - Hak siapa yang terganggu?
  - Apa yang harus dilakukan menurut masing-masing framework?
□ Bandingkan analisis dari sudut pandang berbeda:
  - Siswa, Guru, Orang tua, Pemerintah, Perusahaan Tech
□ Gunakan AI untuk assist, tapi PASTIKAN:
  - Cek fakta setiap klaim
  - Tambahkan perspektif lokal (Indonesia)

DAY 3: Writing the Report
━━━━━━━━━━━━━━━━━━━━━━━━━
□ Struktur laporan:
  1. Executive Summary (100 kata)
  2. Pendahuluan (200 kata)
  3. Overview Bidang yang Dipilih (300 kata)
  4. Analisis Kasus 1 (400 kata)
  5. Analisis Kasus 2 (400 kata)
  6. Analisis Kasus 3 (400 kata)
  7. Perbandingan & Sintesis (300 kata)
  8. Rekomendasi Kebijakan (300 kata)
  9. Kesimpulan (200 kata)
  10. Daftar Pustaka
□ Total: 2500-4000 kata

DAY 4: Review & Refine
━━━━━━━━━━━━━━━━━━━━━━
□ Gunakan AI untuk grammar dan coherence review
□ Tambahkan data/statistik pendukung
□ Minta feedback dari 1-2 teman
□ Revisi berdasarkan feedback
□ Final edit

DAY 5: Presentation
━━━━━━━━━━━━━━━━━━━
□ Presentasi 5 menit (maksimal 8 slides):
  - Slide 1: Judul + overview
  - Slide 2-4: 3 kasus (1 per slide)
  - Slide 5: Perbandingan
  - Slide 6: Rekomendasi
  - Slide 7: Kesimpulan
  - Slide 8: Daftar pustaka
□ Q&A (2-3 pertanyaan dari audiens)
```

### Deliverables Checklist

- [ ] 3 kasus teridentifikasi dan di-research
- [ ] Analisis menggunakan 3 framework etika
- [ ] Laporan 2500-4000 kata
- [ ] Daftar pustaka (min 5 sumber)
- [ ] Presentasi 8 slides
- [ ] Refleksi pribadi tentang etika AI

---

## 📏 RUBRIK PENILAIAN (untuk Semua Project)

| Aspek | 1 (Kurang) | 2 (Cukup) | 3 (Baik) | 4 (Sangat Baik) | 5 (Luar Biasa) |
|-------|-----------|-----------|----------|-----------------|----------------|
| **Pemahaman Topik** | Tidak paham konteks | Paham permukaan | Paham cukup dalam | Paham mendalam | Expert + insight unik |
| **Kreativitas** | Sangat standar | Sedikit kreatif | Cukup kreatif | Sangat kreatif | Inovatif & original |
| **Penggunaan AI** | Copy-paste mentah | Pakai tapi tidak dimengerti | Dipakai dengan pemahaman | Dipakai strategis + kritis | Maksimalkan AI + kreativitas manusia |
| **Kualitas Output** | Banyak error | Bisa dipakai dengan catatan | Baik, layak presentasi | Profesional, polished | Portfolio-ready, exceptional |
| **Dokumentasi** | Tidak ada | Sangat minim | Cukup lengkap | Lengkap & terstruktur | Detailed + reusable |
| **Presentasi** | Tidak bisa menjelaskan | Menjelaskan dengan kesulitan | Jelas & terstruktur | Engaging & persuasif | Inspiring, expert-level |
| **Refleksi** | Tidak ada refleksi | Refleksi dangkal | Refleksi cukup | Refleksi mendalam + aksi | Transformative learning insight |

**Skor Total:** Jumlah poin / 35 × 100 = Persentase

---

## ⏱️ TIMELINE SUGGESTION

```
HARI 1: ████████░░ Planning & Research (40% waktu)
HARI 2: ██████████ Build/Create — Bagian 1 (30% waktu)
HARI 3: ██████████ Build/Create — Bagian 2 (30% waktu)
HARI 4: ████████░░ Review & Refine (25% waktu)
HARI 5: ██████░░░░ Present & Submit (20% waktu)
```

**Tips Manajemen Waktu:**
- Mulai dengan **planning yang kuat** — jangan langsung eksekusi
- Kerjakan **bagian terbesar dulu** (80/20 rule)
- Sisakan **minimal 1 hari** untuk review dan perbaikan
- Jangan perfectionism di early stage — iterasi lebih baik dari sekali jadi sempurna

---

## 💡 TIPS & COMMON PITFALLS

### Tips Sukses

```
1. PILIH PROJECT YANG SESUAI MINAT
   → Motivasi lebih tinggi = hasil lebih baik

2. MULAI DARI MASALAH NYATA
   → Project yang solve masalah nyata lebih bermakna

3. DOKUMENTASIKAN PROSES, BUKAN HANYA HASIL
   → Screenshot, catatan, draft — semua penting

4. ITERASI > PERFEKSI
   → Lebih baik hasil "cukup baik" yang selesai,
     daripada "sempurna" yang tidak pernah selesai

5. MINTA FEEDBACK SEBELUM FINAL
   → Teman, guru, atau AI sebagai reviewer

6. CATAT SEMUA YANG DIPPELAJARI
   → Ini bukan hanya project — ini pembelajaran

7. PAKAI AI SEBAGAI PARTNER, BUKAN CHEAT
   → AI membantu, tapi ide dan eksekusi harus MILIKMU
```

### Common Pitfalls

```
❌ PARALYSIS BY ANALYSIS
   Terlalu lama planning, tidak mulai eksekusi.
   ✅ Fix: Set time limit 30 menit untuk planning, lalu MULAI.

❌ COPY-PASTE TANPA PAHAM
   Hasil AI langsung di-submit tanpa pemahaman.
   ✅ Fix: Baca, pahami, tulis ulang dengan bahasa sendiri.

❌ OVER-SCOPE
   Terlalu ambisius, tidak selesai.
   ✅ Fix: Mulai dari MVP (Minimum Viable Product), lalu iterate.

❌ NO DOCUMENTATION
   Hasil bagus tapi tidak terdokumentasi.
   ✅ Fix: Dokumentasi BERSAMAAN dengan build, bukan di akhir.

❌ TIDAK MINTA FEEDBACK
   Kerja sendiri, tidak ada validasi.
   ✅ Fix: Minta feedback minimal 2 orang sebelum submit.

❌ LUPA REFLEKSI
   Focus only on deliverables, lupa learning process.
   ✅ Fix: Selalu sertakan "Apa yang saya pelajari" di akhir.
```

---

## 📤 SUBMISSION FORMAT

```
📁 [Nama Project]_[Nama Lengkap]
│
├── 📄 README.md — Deskripsi project + cara pakai
├── 📁 deliverables/
│   ├── (file-file project utama)
│   └── screenshots/ — Bukti visual
├── 📄 presentation.md — Materi presentasi
├── 📄 reflection.md — Refleksi pembelajaran
└── 📄 ai-prompts-used.md — Daftar prompt AI yang dipakai
```

---

## 🏆 FINAL NOTES

```
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║  💡 INGAT:                                               ║
║                                                          ║
║  Final Project BUKAN tentang sempurna.                   ║
║  Ini tentang MENCOBA, BELAJAR, dan TUMBUH.              ║
║                                                          ║
║  AI adalah alat yang powerful — tapi KAMU              ║
║  yang menentukan bagaimana alat itu digunakan.          ║
║                                                          ║
║  Selamat menyelesaikan perjalanan belajar AI-mu! 🚀    ║
║                                                          ║
╚══════════════════════════════════════════════════════════╝
```

---

> **🎉 You made it!** Setelah menyelesaikan Final Project, kamu sudah memiliki bukti konkret kemampuanmu menggunakan AI. Simpan project ini sebagai portofolio — siapa tahu suatu hari nanti akan sangat berguna!',
  NULL,
  '{"slug":"20-final-project","type":"capstone"}',
  220,
  'published',
  datetime('now'),
  datetime('now'),
  'offering-ai-complete',
  'course-ai-complete',
  NULL,
  '20-final-project',
  NULL,
  120,
  0,
  NULL,
  0.0,
  NULL,
  NULL,
  'default'
);

INSERT OR REPLACE INTO lessons (
  id, course_offering_id, content_block_id, title, slug, order_index, duration_minutes, is_optional, status, unlock_days, created_at, updated_at, tenant_id
) VALUES (
  'lesson-ai-20-final-project',
  'offering-ai-complete',
  'cb-ai-20-final-project',
  'FINAL PROJECT: AI Application Project',
  '20-final-project',
  220,
  120,
  0,
  'published',
  NULL,
  datetime('now'),
  datetime('now'),
  'default'
);
