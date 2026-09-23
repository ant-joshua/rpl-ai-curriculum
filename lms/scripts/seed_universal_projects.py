import json

path = '/home/midory/rpl-ai-curriculum/lms/static/content/projects.json'
with open(path, 'r', encoding='utf-8') as f:
    data = json.load(f)

# Ensure existing projects have categories and metadata
for p in data:
    if 'category' not in p:
        if 'docker' in p['slug']:
            p['category'] = 'devops'
        elif 'ai' in p['slug']:
            p['category'] = 'ai'
        elif 'auth' in p['slug']:
            p['category'] = 'cybersecurity'
        else:
            p['category'] = 'software'
    if 'skills' not in p:
        p['skills'] = p.get('techs', [])
    if 'scenario' not in p or not p['scenario']:
        p['scenario'] = p.get('description', '')
    if 'architectureDiag' not in p or not p['architectureDiag']:
        p['architectureDiag'] = f"Client Browser -> Application Layer ({p['title']}) -> Persistence / API"

new_projects = [
    {
        'slug': 'aws-s3-cloudfront-cdn',
        'title': 'High-Availability Static Web on AWS S3 & CloudFront CDN',
        'category': 'cloud',
        'difficulty': 'beginner',
        'timeEstimate': '45 menit',
        'techs': ['AWS S3', 'CloudFront', 'Route53', 'ACM SSL'],
        'skills': ['Cloud Storage', 'Global CDN Caching', 'TLS Certificate Provisioning', 'OAC Security'],
        'scenario': 'Perusahaan e-commerce butuh hosting global ultra cepat dengan SSL gratis, zero-server maintenance, dan proteksi origin S3 bucket via Origin Access Control (OAC).',
        'architectureDiag': 'User -> CloudFront Edge (SSL/TLS) -> OAC Auth -> S3 Bucket (Private Origin)',
        'description': 'Deploy global secure web asset pipeline di AWS S3 dengan CloudFront CDN distribution dan Origin Access Control.',
        'steps': [
            {
                'id': 1,
                'title': 'S3 Bucket Creation & Policy Lockdown',
                'instruction': 'Buat S3 bucket privat tanpa public access. Blokir semua akses publik default (BlockPublicAcls, BlockPublicPolicy). Simpan nama bucket dan ARN.',
                'expectedElements': ['s3', 'bucket', 'private'],
                'hint': 'Origin S3 harus strictly private; hanya CloudFront distribution yang punya permission baca lewat OAC.'
            },
            {
                'id': 2,
                'title': 'CloudFront Distribution & OAC Setup',
                'instruction': 'Konfigurasi CloudFront Web Distribution mengarah ke S3 origin domain. Aktifkan Origin Access Control (OAC) dan enforce HTTPS redirect.',
                'expectedElements': ['cloudfront', 'oac', 'https'],
                'hint': 'Pilih Security policy TLSv1.2_2021 dan viewer protocol Redirect HTTP to HTTPS.'
            },
            {
                'id': 3,
                'title': 'S3 Bucket Policy Attachment for CloudFront',
                'instruction': 'Generate S3 Bucket Policy yang memberi izin s3:GetObject ke Service Principal cloudfront.amazonaws.com dengan kondisi AWS:SourceArn CloudFront distribution.',
                'expectedElements': ['policy', 'cloudfront.amazonaws.com', 's3:GetObject'],
                'hint': 'Pastikan Condition StringEquals matching dengan ARN CloudFront distribution.'
            },
            {
                'id': 4,
                'title': 'Cache Invalidation & Performance Validation',
                'instruction': 'Test latency via curl/browser edge response headers (x-cache: Hit from cloudfront). Jalankan invalidation test saat konten diupdate.',
                'expectedElements': ['invalidation', 'x-cache', 'hit'],
                'hint': 'Periksa response header X-Cache untuk konfirmasi cache hit dari PoP terdekat.'
            }
        ]
    },
    {
        'slug': 'cf-edge-worker-api',
        'title': 'Serverless Edge API with Cloudflare Workers & KV',
        'category': 'cloud',
        'difficulty': 'intermediate',
        'timeEstimate': '60 menit',
        'techs': ['Cloudflare Workers', 'Workers KV', 'TypeScript', 'Wrangler'],
        'skills': ['Edge Computing', 'Global Low-Latency KV', 'Serverless Routing', 'Wrangler CLI'],
        'scenario': 'Startup fintech butuh API rate limiter dan geo-routing yang mengeksekusi request di <10ms dari 300+ kota global tanpa server terpusat.',
        'architectureDiag': 'Client -> Cloudflare Anycast Network -> Worker Execution (V8 Isolate) -> KV Cache / D1',
        'description': 'Bangun dan deploy sub-millisecond latency microservice di Cloudflare Workers dengan distributed KV storage.',
        'steps': [
            {
                'id': 1,
                'title': 'Wrangler Project & TypeScript Edge Scaffolding',
                'instruction': 'Inisialisasi Cloudflare Worker dengan template TypeScript. Setup wrangler.toml dengan compatibility_date dan environment variables.',
                'expectedElements': ['wrangler.toml', 'export default', 'fetch'],
                'hint': 'Gunakan standard FetchEvent handler async fetch(request, env, ctx).'
            },
            {
                'id': 2,
                'title': 'Workers KV Binding & Cache Layer',
                'instruction': 'Bind namespace KV ke worker. Implementasikan fungsi GET dengan fallback query dan TTL cache expiration 300 detik.',
                'expectedElements': ['env.KV.get', 'env.KV.put', 'expirationTtl'],
                'hint': 'KV sangat cepat untuk read-heavy workloads (10M+ read/sec edge).'
            },
            {
                'id': 3,
                'title': 'Geo-Aware Request Personalization',
                'instruction': 'Ekstrak metadata geolocation dari request.cf (country, city, timezone, ASN). Return payload yang disesuaikan dengan negara pengunjung.',
                'expectedElements': ['request.cf.country', 'request.cf.city'],
                'hint': 'Header cf-ray dan request.cf menyediakan data edge location otomatis.'
            },
            {
                'id': 4,
                'title': 'Edge Deployment & Global Latency Test',
                'instruction': 'Deploy worker ke remote Cloudflare network (npx wrangler deploy). Jalankan benchmark latency dari multi-region menggunakan ping/curl.',
                'expectedElements': ['deploy', 'latency', 'cf-ray'],
                'hint': 'Ukur response time; cold start V8 Isolate Cloudflare adalah 0ms (instant).'
            }
        ]
    },
    {
        'slug': 'owasp-threat-defense',
        'title': 'OWASP Top 10 Web Security Audit & Defense',
        'category': 'cybersecurity',
        'difficulty': 'intermediate',
        'timeEstimate': '90 menit',
        'techs': ['Web Security', 'OWASP', 'Burp Suite / ZAP', 'Helmet.js'],
        'skills': ['SQL Injection Defense', 'XSS Sanitization', 'CSP Headers', 'Rate Limiting'],
        'scenario': 'Aplikasi perbankan lulus audit penetration testing setelah memitigasi celah injeksi SQL, Cross-Site Scripting (XSS), dan Broken Access Control.',
        'architectureDiag': 'Untrusted Request -> WAF / Rate Limiter -> Input Sanitizer -> Parametric SQL -> Safe Response',
        'description': 'Audit dan perkuat aplikasi web dari ancaman OWASP Top 10 paling kritis dengan pertahanan berlapis.',
        'steps': [
            {
                'id': 1,
                'title': 'SQL Injection Identification & Prepared Statements',
                'instruction': 'Deteksi raw SQL string concatenation yang rentan injection. Refactor query menggunakan parameterized / prepared statement bindings.',
                'expectedElements': ['prepare', 'bind', 'parameterized'],
                'hint': 'Jangan pernah concatenate string SQL dengan user input. Selalu gunakan placeholder parameter.'
            },
            {
                'id': 2,
                'title': 'XSS Prevention & Strict Content Security Policy (CSP)',
                'instruction': 'Terapkan output encoding untuk user input. Konfigurasikan response header Content-Security-Policy yang memblokir inline script sembarangan.',
                'expectedElements': ['Content-Security-Policy', 'script-src', 'default-src'],
                'hint': 'CSP menghentikan 95% serangan XSS bahkan jika ada script tag yang lolos sanitasi.'
            },
            {
                'id': 3,
                'title': 'Broken Object Level Authorization (BOLA) Fix',
                'instruction': 'Audit endpoint GET /api/documents/:id. Pastikan server memvalidasi kepemilikan dokumen (doc.user_id === session.user_id) sebelum return data.',
                'expectedElements': ['user_id', 'authorization', 'forbidden', '403'],
                'hint': 'BOLA / IDOR adalah celah nomor 1 API. Validasi izin di layer database subquery atau ORM.'
            },
            {
                'id': 4,
                'title': 'Automated Security Header & Vulnerability Scan',
                'instruction': 'Tambahkan headers HSTS, X-Content-Type-Options: nosniff, Referrer-Policy, dan Frame-Options. Jalankan automated vulnerability check.',
                'expectedElements': ['Strict-Transport-Security', 'X-Frame-Options', 'X-Content-Type-Options'],
                'hint': 'Gunakan securityheaders.com grade A+ sebagai standar benchmark.'
            }
        ]
    },
    {
        'slug': 'rag-vector-knowledge-base',
        'title': 'Enterprise RAG Knowledge Base with Vector Search',
        'category': 'ai',
        'difficulty': 'advanced',
        'timeEstimate': '90 menit',
        'techs': ['Vector Embeddings', 'LLM RAG', 'Cosine Similarity', 'Python / TS'],
        'skills': ['Document Chunking', 'Embedding Generation', 'Vector Search Retrieval', 'Context Grounding'],
        'scenario': 'Perusahaan asuransi butuh bot AI yang menjawab klaim polis nasabah dengan akurasi 100% tanpa halusinasi, berbasis 500+ halaman dokumen regulasi.',
        'architectureDiag': 'Docs -> Chunker -> Embedding Model -> Vector DB -> Cosine Search -> Prompt Context -> LLM Answer',
        'description': 'Bangun sistem Retrieval-Augmented Generation (RAG) end-to-end dengan semantic vector search dan source citation.',
        'steps': [
            {
                'id': 1,
                'title': 'Intelligent Document Chunking & Text Cleaning',
                'instruction': 'Implementasikan chunking dokumen berbasis recursive character atau markdown heading (chunk size 500 tokens, overlap 50 tokens) untuk menjaga konteks kalimat.',
                'expectedElements': ['chunk_size', 'chunk_overlap', 'chunks'],
                'hint': 'Chunk overlap memastikan informasi di batas antar potongan tidak hilang.'
            },
            {
                'id': 2,
                'title': 'Vector Embedding Generation',
                'instruction': 'Generate numerical embeddings (vektor float32 1536-dimensi) untuk setiap chunk dokumen menggunakan embedding model API.',
                'expectedElements': ['embedding', 'vector', 'float'],
                'hint': 'Setiap embedding merepresentasikan posisi semantik dokumen dalam ruang multidimensi.'
            },
            {
                'id': 3,
                'title': 'Cosine Similarity Vector Retrieval',
                'instruction': 'Saat user bertanya, embed pertanyaan user, lalu hitung cosine similarity terhadap seluruh chunk vektor. Ambil Top-K (K=3) chunk dengan skor tertinggi.',
                'expectedElements': ['cosine', 'dot_product', 'top_k'],
                'hint': 'Cosine similarity 1.0 berarti identik; ambang batas >0.78 biasanya relevan.'
            },
            {
                'id': 4,
                'title': 'Context Injection & Hallucination Guardrails',
                'instruction': 'Kombinasikan chunk hasil retrieval ke dalam system prompt LLM dengan instruksi strict: Jawab HANYA berdasarkan konteks yang diberikan, sertakan nomor referensi dokumen.',
                'expectedElements': ['system prompt', 'context', 'citation', 'strictly based'],
                'hint': 'Guardrail prompt: Jika informasi tidak ada di konteks, jawab Tidak tahu, jangan berhalusinasi.'
            }
        ]
    },
    {
        'slug': 'autonomous-research-agent',
        'title': 'Multi-Agent Autonomous Research & Fact-Checking System',
        'category': 'ai',
        'difficulty': 'advanced',
        'timeEstimate': '120 menit',
        'techs': ['AI Agents', 'Function Calling', 'ReAct Loop', 'TypeScript'],
        'skills': ['Agent Orchestration', 'Tool Definition & Calling', 'Self-Reflection Loop', 'Structured JSON Output'],
        'scenario': 'Platform berita finansial butuh AI agent yang mandiri mencari berita saham, membandingkan laporan keuangan, dan memvalidasi fakta sebelum publikasi.',
        'architectureDiag': 'User Goal -> Planner Agent -> Tool Executor (Web/API) -> Critic Agent -> Final Report',
        'description': 'Bangun sistem multi-agent otonom dengan pola ReAct (Reasoning + Acting) dan self-correction feedback loop.',
        'steps': [
            {
                'id': 1,
                'title': 'Tool Schema Definition & Function Declaration',
                'instruction': 'Definisikan JSON schema untuk tools yang bisa dipanggil agent: web_search(query), calculate_metrics(expr), dan extract_table(url).',
                'expectedElements': ['tools', 'function', 'parameters', 'properties'],
                'hint': 'Schema tool harus sangat presisi menjelaskan deskripsi parameter agar model tidak salah format.'
            },
            {
                'id': 2,
                'title': 'ReAct Execution Loop (Thought -> Action -> Observation)',
                'instruction': 'Bangun runtime loop yang memparsing tool_calls dari LLM response, mengeksekusi function di server, dan mengembalikan hasil ke LLM sampai agent menyatakan task selesai.',
                'expectedElements': ['tool_calls', 'function.name', 'tool_call_id', 'role: tool'],
                'hint': 'Batasi loop maksimal 10 iterasi untuk mencegah infinite tool calling recursion.'
            },
            {
                'id': 3,
                'title': 'Critic / Fact-Checker Reflection Agent',
                'instruction': 'Buat sub-agent kedua yang bertugas memeriksa draft output agent pertama: mengecek apakah klaim memiliki bukti dari tool observation.',
                'expectedElements': ['critic', 'fact_check', 'verification', 'refine'],
                'hint': 'Pemisahan generator dan discriminator (critic) melipatgandakan akurasi AI.'
            },
            {
                'id': 4,
                'title': 'End-to-End Autonomous Mission Run',
                'instruction': 'Jalankan misi riset kompleks dan verifikasi hasil laporan akhir memiliki format terstruktur, data valid, dan timestamp akurat.',
                'expectedElements': ['mission', 'structured output', 'complete'],
                'hint': 'Simpan riwayat execution trace untuk observabilitas agent.'
            }
        ]
    },
    {
        'slug': 'docker-github-actions-cicd',
        'title': 'Automated Multi-Stage CI/CD Pipeline with GitHub Actions',
        'category': 'devops',
        'difficulty': 'intermediate',
        'timeEstimate': '60 menit',
        'techs': ['Docker', 'GitHub Actions', 'Container Registry', 'Lint / Test'],
        'skills': ['Multi-Stage Dockerfile', 'GitHub Workflows', 'Zero-Downtime Deploy', 'Image Optimization'],
        'scenario': 'Engineering team butuh pipeline CI/CD otomatis: setiap pull request di-test, di-build jadi slim container image (<50MB), dan auto-deploy ke cloud.',
        'architectureDiag': 'Git Push -> GitHub Actions Runner -> Lint & Test -> Multi-stage Docker Build -> GHCR Push -> Deploy Hook',
        'description': 'Rancang pipeline otomatisasi software release modern dari commit hingga cloud deployment tanpa intervensi manual.',
        'steps': [
            {
                'id': 1,
                'title': 'Optimized Multi-Stage Dockerfile',
                'instruction': 'Tulis Dockerfile dengan 2 stage: builder stage untuk install dependencies dan build assets, serta production stage berbasis alpine minimal tanpa build tools.',
                'expectedElements': ['FROM', 'AS builder', 'COPY --from=builder', 'USER node'],
                'hint': 'Multi-stage build memangkas ukuran image dari 800MB ke <60MB dan mengeliminasi security vulnerabilities.'
            },
            {
                'id': 2,
                'title': 'GitHub Actions Workflow CI Automation',
                'instruction': 'Buat .github/workflows/ci.yml yang trigger pada setiap push ke branch main. Jalankan job linting, type-check, dan unit test.',
                'expectedElements': ['name: CI', 'on: push', 'actions/checkout', 'actions/setup-node'],
                'hint': 'Gunakan cache npm dependencies untuk memangkas waktu run workflow hingga 70%.'
            },
            {
                'id': 3,
                'title': 'Automated Image Build & GHCR Push',
                'instruction': 'Integrasikan docker/build-push-action untuk login ke GitHub Container Registry (ghcr.io) dan push image dengan commit SHA tag.',
                'expectedElements': ['docker/login-action', 'ghcr.io', 'docker/build-push-action'],
                'hint': 'Gunakan GitHub Token bawaan secrets.GITHUB_TOKEN untuk otentikasi aman tanpa hardcode credentials.'
            },
            {
                'id': 4,
                'title': 'Deployment Webhook & Health Check Gate',
                'instruction': 'Tambahkan step deployment trigger via webhook atau SSH runner, disusul health check automated curl ke /api/health dengan retry 3x.',
                'expectedElements': ['curl', 'health', 'retry', 'status 200'],
                'hint': 'Health check gate memastikan deploy baru tidak merusak uptime production.'
            }
        ]
    },
    {
        'slug': 'prometheus-sre-monitoring',
        'title': 'SRE Observability Architecture — Metrics, Alertmanager & SLO',
        'category': 'devops',
        'difficulty': 'advanced',
        'timeEstimate': '90 menit',
        'techs': ['Prometheus', 'Grafana', 'Alertmanager', 'OpenTelemetry'],
        'skills': ['Golden Signals Telemetry', 'PromQL Queries', 'SLO/SLI Definition', 'Alert Routing'],
        'scenario': 'SRE team membangun dashboard monitoring 4 Golden Signals (Latency, Traffic, Errors, Saturation) untuk menjamin target uptime 99.9%.',
        'architectureDiag': 'App Instrumentation (/metrics) -> Prometheus Scraper -> TSDB -> Grafana Dashboard -> Alertmanager -> Webhook',
        'description': 'Bangun sistem observabilitas dan alerting real-time kelas production untuk sistem microservices terdistribusi.',
        'steps': [
            {
                'id': 1,
                'title': 'Application Metrics Instrumentation',
                'instruction': 'Instrumentasikan aplikasi dengan client Prometheus: Counter untuk HTTP request count, Histogram untuk request duration latency, dan Gauge untuk active connections.',
                'expectedElements': ['prom-client', 'Counter', 'Histogram', 'Gauge', '/metrics'],
                'hint': 'Gunakan standard buckets histogram latency: [0.05, 0.1, 0.25, 0.5, 1, 2.5, 5] detik.'
            },
            {
                'id': 2,
                'title': 'Prometheus Scrape Configuration',
                'instruction': 'Konfigurasikan prometheus.yml dengan scrape interval 15s dan static target mengarah ke service application metrics endpoint.',
                'expectedElements': ['scrape_interval', 'job_name', 'static_configs', 'targets'],
                'hint': 'Pastikan scrape timeout lebih rendah dari scrape interval.'
            },
            {
                'id': 3,
                'title': 'SLI/SLO PromQL Dashboards in Grafana',
                'instruction': 'Tulis PromQL query untuk menghitung p99 latency (histogram_quantile) dan error rate percentage.',
                'expectedElements': ['histogram_quantile', 'rate', 'http_requests_total'],
                'hint': 'SLO 99.9% berarti error budget hanya 43 menit downtime per bulan.'
            },
            {
                'id': 4,
                'title': 'Alertmanager Routing & Pager Escalation',
                'instruction': 'Definisikan alerting rule HighErrorRate yang trigger jika error rate >1% selama 2 menit berturut-turut. Route alert ke webhook notifikasi.',
                'expectedElements': ['alert:', 'expr:', 'for: 2m', 'severity: critical'],
                'hint': 'Hindari alert fatigue dengan mengkonfigurasi inhibit_rules dan group_wait yang tepat.'
            }
        ]
    },
    {
        'slug': 'duckdb-event-lakehouse',
        'title': 'Serverless Data Lakehouse & Analytics with DuckDB & Parquet',
        'category': 'data',
        'difficulty': 'intermediate',
        'timeEstimate': '75 menit',
        'techs': ['DuckDB', 'Apache Parquet', 'SQL Analytics', 'Python'],
        'skills': ['Columnar Storage Formats', 'Vectorized Query Execution', 'OLAP Analytics', 'Parquet Partitioning'],
        'scenario': 'Data team ingin query 10 juta baris data event user dalam hitungan milidetik tanpa menyewa database cloud mahal berkapasitas besar.',
        'architectureDiag': 'JSON Events -> Partitioned Parquet (Year/Month/Day) -> DuckDB Vectorized Engine -> Instant SQL Insights',
        'description': 'Arsitekturkan modern embedded data lakehouse berkinerja tinggi menggunakan format Apache Parquet dan mesin analisis DuckDB.',
        'steps': [
            {
                'id': 1,
                'title': 'Event Ingestion & Columnar Parquet Serialization',
                'instruction': 'Konversi stream data transaksi JSON semi-terstruktur menjadi file Parquet berkolom dengan kompresi Snappy atau Zstandard.',
                'expectedElements': ['parquet', 'snappy', 'compression', 'schema'],
                'hint': 'Format Parquet hanya membaca kolom yang dibutuhkan query (projection pushdown), hemat I/O 90%.'
            },
            {
                'id': 2,
                'title': 'Hive-Style Directory Partitioning',
                'instruction': 'Organisasikan file Parquet dalam struktur partisi year=YYYY/month=MM/day=DD untuk memungkinkan partition pruning query yang sangat cepat.',
                'expectedElements': ['partition_by', 'year=', 'month='],
                'hint': 'Partition pruning memotong 99% data yang tidak relevan saat filter tanggal digunakan.'
            },
            {
                'id': 3,
                'title': 'High-Speed SQL Aggregation with DuckDB',
                'instruction': 'Jalankan query analitik OLAP langsung di atas multi-file Parquet menggunakan DuckDB tanpa perlu database server.',
                'expectedElements': ['duckdb', 'read_parquet', 'GROUP BY', 'date_trunc'],
                'hint': 'DuckDB menggunakan SIMD vectorized execution engine untuk memproses miliaran baris per detik per core CPU.'
            },
            {
                'id': 4,
                'title': 'Analytical Dashboard & View Generation',
                'instruction': 'Buat materialized view dan query summary metrics (Retention cohorts, Revenue attribution, Churn indicators) siap konsumsi visualisasi.',
                'expectedElements': ['CREATE VIEW', 'cohort', 'retention'],
                'hint': 'Materialized views atau pre-aggregated tables mempercepat response UI jadi <5ms.'
            }
        ]
    }
]

existing_slugs = {p['slug'] for p in data}
for np in new_projects:
    if np['slug'] not in existing_slugs:
        data.append(np)
    else:
        for i, p in enumerate(data):
            if p['slug'] == np['slug']:
                data[i] = np

with open(path, 'w', encoding='utf-8') as f:
    json.dump(data, f, indent=2, ensure_ascii=False)

print(f'Successfully updated projects.json. Total projects: {len(data)}')
