-- Seed SRE Incident Drills
INSERT OR IGNORE INTO sre_incident_drills (
  id, slug, title, severity, system_context, logs_stream, metrics_data, root_cause_options, solution_guide, xp_reward
) VALUES (
  'drill-1',
  'db-pool-exhaustion',
  'PostgreSQL Connection Pool Leak in Checkout Service',
  'P1 - Critical Outage',
  'Checkout service microservice menerima lonjakan trafik selama flash sale. Dalam 4 menit, latency P99 melonjak dari 45ms ke 12,500ms dan error rate 500 melonjak ke 48%. Service pods gagal melayani request baru.',
  '[{"ts":"14:02:11Z","level":"INFO","svc":"checkout-api","msg":"Checkout order #90211 initiated for user_id=4819"},{"ts":"14:02:15Z","level":"WARN","svc":"db-pool","msg":"Active connection count: 98/100 (idle: 2, waiting clients: 14)"},{"ts":"14:02:22Z","level":"ERROR","svc":"db-pool","msg":"Connection acquisition timeout after 5000ms. Client queued at acquire() call in handleCheckoutOrder"},{"ts":"14:02:25Z","level":"ERROR","svc":"checkout-api","msg":"PG::ConnectionTimeoutError: remaining connection slots are reserved for non-replication superuser connections"},{"ts":"14:02:30Z","level":"FATAL","svc":"k8s-probe","msg":"Liveness probe failed for pod checkout-api-7b89f-2m4xp: HTTP 500"}]',
  '[{"time":"14:00","p99":45,"errorRate":0.1,"activeConns":22},{"time":"14:01","p99":60,"errorRate":0.2,"activeConns":45},{"time":"14:02","p99":4200,"errorRate":15.4,"activeConns":98},{"time":"14:03","p99":12500,"errorRate":48.2,"activeConns":100},{"time":"14:04","p99":14800,"errorRate":62.0,"activeConns":100}]',
  '[{"id":"cause-1","label":"DDoS attack pada endpoint /api/checkout"},{"id":"cause-2","label":"Missing connection.release() dalam blok catch error saat transaksi rollback","correct":true},{"id":"cause-3","label":"PostgreSQL server kehabisan disk space pada partition /var/lib/postgresql"},{"id":"cause-4","label":"DNS resolution timeout antara pod checkout-api dan RDS proxy"}]',
  'Koneksi database dibuka dalam blok try {...} namun saat exception terjadi pada validation pembayaran, pool.release() atau conn.close() tidak diletakkan di blok finally {...}. Akibatnya koneksi menggantung (idle in transaction / leaked connection). Solusi: Selalu gunakan pattern withClient atau ensure conn.release() di blok finally, serta pasang statement_timeout dan idle_in_transaction_session_timeout pada PostgreSQL.',
  450
);

INSERT OR IGNORE INTO sre_incident_drills (
  id, slug, title, severity, system_context, logs_stream, metrics_data, root_cause_options, solution_guide, xp_reward
) VALUES (
  'drill-2',
  'cors-gateway-misconfig',
  'Wildcard Origin Drop & Preflight Failure on Auth Gateway',
  'P2 - High Latency Degradation',
  'Setelah rilis hotfix infrastruktur Cloudflare Workers & API Gateway, user web melaporkan tidak bisa login. Browser console menampilkan "Access-Control-Allow-Origin header is missing on preflight OPTIONS".',
  '[{"ts":"09:15:02Z","level":"INFO","svc":"gateway","msg":"Route /api/v1/auth/login hit from origin: https://app.example.com"},{"ts":"09:15:02Z","level":"WARN","svc":"cors-middleware","msg":"Preflight request OPTIONS /api/v1/auth/login responded with status 405 Method Not Allowed"},{"ts":"09:15:05Z","level":"ERROR","svc":"client-sdk","msg":"Cross-Origin Request Blocked: The Same Origin Policy disallows reading the remote resource"},{"ts":"09:15:08Z","level":"WARN","svc":"gateway","msg":"OPTIONS response missing headers: Access-Control-Allow-Origin, Access-Control-Allow-Methods"}]',
  '[{"time":"09:10","p99":30,"errorRate":0.0,"activeConns":15},{"time":"09:14","p99":35,"errorRate":0.5,"activeConns":18},{"time":"09:15","p99":45,"errorRate":89.4,"activeConns":20},{"time":"09:16","p99":50,"errorRate":92.1,"activeConns":22}]',
  '[{"id":"cause-1","label":"Sertifikat SSL expired pada domain auth.example.com"},{"id":"cause-2","label":"API Gateway handler tidak meng-handle HTTP method OPTIONS sebelum masuk auth middleware","correct":true},{"id":"cause-3","label":"Database auth down karena migrasi skema tabel users"},{"id":"cause-4","label":"Rate limiter gateway memblokir IP seluruh user"}]',
  'Ketika browser mengirim HTTP cross-origin request yang membawa custom header (seperti Authorization: Bearer), browser mengirim preflight OPTIONS request terlebih dahulu. Jika gateway mewajibkan Authorization token pada SEMUA request tanpa mengecualikan OPTIONS (preflight), gateway merespons 401/405 tanpa header Access-Control-Allow-Origin.',
  350
);

-- Seed Weekly Architecture Challenge
INSERT OR IGNORE INTO weekly_arch_challenges (
  id, week_number, title, problem_statement, traffic_scale, constraints, evaluation_rubric, xp_reward, is_active
) VALUES (
  'week-1',
  1,
  'Global Multi-Region Distributed Rate Limiter',
  'Rancang sistem rate limiting terdistribusi untuk melayani API publik global dengan limit 100 requests per menit per user token. Sistem harus sinkron antar 3 region (US, EU, APAC) tanpa menambahkan latency round-trip inter-region pada critical path setiap incoming request.',
  '100,000 requests / detik aggregate, 25 juta pengguna aktif harian, 3 region global.',
  '1. Latency overhead per API request < 3ms.\n2. Local cache availability 99.999% saat link antar region putus (split-brain resilience).\n3. Maksimum toleransi burst over-limit tidak melebihi 10% selama sinkronisasi asinkron.',
  'Kriteria penilaian: 1. Algoritma rate limit (Sliding Window Counter vs Token Bucket). 2. Mekanisme local in-memory/Redis counter + async batch synchronization. 3. Handling network partition dan graceful degradation.',
  500,
  1
);
