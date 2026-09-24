<script lang="ts">
  const stats = [
    { value: '203+', label: 'Verified Tests' },
    { value: '21', label: 'Modul AI Course' },
    { value: '100%', label: 'Hands-on Browser' },
    { value: 'Edge', label: 'Cloudflare D1 & R2' },
  ];

  const features = [
    { emoji: '🚀', title: 'NextWork Labs', desc: 'Lab runner interaktif dengan in-browser bash terminal simulator dan verifikasi step otomatis.' },
    { emoji: '🤖', title: 'AI Step Copilot', desc: 'Asisten AI Socratic terintegrasi untuk bimbingan coding tanpa halusinasi pada setiap step.' },
    { emoji: '📐', title: 'Architecture Visualizer', desc: 'Diagram arsitektur sistem interaktif dengan inspeksi spesifikasi teknis dan data flow.' },
    { emoji: '🏆', title: 'Proof of Work & Resume', desc: 'Dokumen bukti karya terverifikasi, ATS-friendly dev resume, dan 1-klik share LinkedIn.' },
    { emoji: '📜', title: 'Track Specialization Certs', desc: 'Sertifikasi keahlian jalur belajar resmi dengan hash verifikasi kriptografis unik.' },
    { emoji: '🏛️', title: 'Builders Hall of Fame', desc: 'Leaderboard kompetitif real-time dengan leveling XP, streak harian, dan gelar rekayasa.' },
  ];
</script>

<svelte:head>
  <title>RPL AI LMS — NextWork Engineering Ecosystem</title>
  <meta name="description" content="Platform pembelajaran software engineering dan AI modern: hands-on interactive labs, AI Copilot, in-browser terminal, verified proof of work portfolio." />
</svelte:head>

<section class="hero">
  <div class="hero-badge">⚡ NextWork Engineering Ecosystem</div>
  <h1>Belajar Rekayasa Perangkat Lunak & AI Secara Nyata</h1>
  <p class="hero-subtitle">Bukan sekadar nonton video. Bangun arsitektur cloud, jalankan perintah terminal di browser, verifikasi kode dengan AI Copilot, dan terbitkan Proof of Work terverifikasi untuk portofolio Anda.</p>
  <div class="hero-actions">
    <a href="/projects" class="cta-button primary-cta">Mulai Hands-on Lab →</a>
    <a href="/portfolio" class="cta-button secondary-cta">Lihat Showcase Builder</a>
  </div>
</section>

<section class="stats-row">
  {#each stats as stat}
    <div class="stat">
      <span class="stat-value">{stat.value}</span>
      <span class="stat-label">{stat.label}</span>
    </div>
  {/each}
</section>

<section class="features-section">
  <h2>Ekosistem Rekayasa Terintegrasi</h2>
  <div class="features-grid">
    {#each features as feature}
      <div class="feature-card">
        <span class="feature-emoji">{feature.emoji}</span>
        <h3>{feature.title}</h3>
        <p>{feature.desc}</p>
      </div>
    {/each}
  </div>
</section>

<section class="cta-section">
  <h2>Siap membangun portofolio engineering Anda?</h2>
  <div class="hero-actions">
    <a href="/register" class="cta-button primary-cta">Daftar Akun Gratis →</a>
    <a href="/ai-course" class="cta-button secondary-cta">Baca 21 Modul AI</a>
  </div>
</section>

<style>
  /* ── Hero ── */
  .hero {
    text-align: center;
    padding: 120px 24px 80px;
    max-width: 720px;
    margin: 0 auto;
  }

  .hero h1 {
    font-family: 'Source Serif 4', Georgia, serif;
    font-size: clamp(2.5rem, 6vw, 4rem);
    font-weight: 700;
    color: var(--text);
    margin: 0 0 16px;
    line-height: 1.1;
    letter-spacing: -0.02em;
  }

  .hero-subtitle {
    font-family: 'Inter', system-ui, sans-serif;
    font-size: clamp(1rem, 2.5vw, 1.25rem);
    color: var(--text-secondary);
    margin: 0 0 40px;
    line-height: 1.6;
  }

  .cta-button {
    display: inline-block;
    font-family: 'Inter', system-ui, sans-serif;
    font-size: 15px;
    font-weight: 600;
    color: white;
    background: var(--accent);
    padding: 12px 26px;
    border-radius: 6px;
    text-decoration: none;
    transition: all 0.15s ease;
  }

  .hero-badge {
    display: inline-block;
    padding: 4px 14px;
    background: #f8f6f1;
    border: 1px solid #ded8cc;
    border-radius: 999px;
    font-size: 12px;
    font-weight: 600;
    color: var(--accent);
    margin-bottom: 20px;
    letter-spacing: 0.02em;
  }

  .hero-actions {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 12px;
    flex-wrap: wrap;
  }

  .primary-cta {
    background: var(--accent);
    color: white;
    border: 1px solid var(--accent);
  }

  .primary-cta:hover {
    opacity: 0.9;
  }

  .secondary-cta {
    background: #f8f6f1;
    color: var(--accent);
    border: 1px solid #ded8cc;
  }

  .secondary-cta:hover {
    background: #f0ece3;
  }

  /* ── Stats Row ── */
  .stats-row {
    display: flex;
    justify-content: center;
    gap: 64px;
    padding: 48px 24px;
    border-top: 1px solid var(--border);
    border-bottom: 1px solid var(--border);
    margin: 0 auto;
    max-width: 900px;
  }

  .stat {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 4px;
  }

  .stat-value {
    font-family: 'Source Serif 4', Georgia, serif;
    font-size: 1.75rem;
    font-weight: 700;
    color: var(--text);
  }

  .stat-label {
    font-family: 'Inter', system-ui, sans-serif;
    font-size: 0.875rem;
    color: var(--text-muted);
  }

  /* ── Features ── */
  .features-section {
    padding: 80px 24px;
    max-width: 1180px;
    margin: 0 auto;
  }

  .features-section h2 {
    font-family: 'Source Serif 4', Georgia, serif;
    font-size: 1.75rem;
    font-weight: 700;
    color: var(--text);
    text-align: center;
    margin: 0 0 48px;
  }

  .features-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 24px;
  }

  .feature-card {
    border: 1px solid var(--border);
    border-radius: 8px;
    padding: 32px 24px;
    background: var(--surface);
    text-align: center;
  }

  .feature-emoji {
    font-size: 2rem;
    display: block;
    margin-bottom: 12px;
  }

  .feature-card h3 {
    font-family: 'Inter', system-ui, sans-serif;
    font-size: 1rem;
    font-weight: 600;
    color: var(--text);
    margin: 0 0 6px;
  }

  .feature-card p {
    font-family: 'Inter', system-ui, sans-serif;
    font-size: 0.875rem;
    color: var(--text-secondary);
    margin: 0;
  }

  /* ── CTA Section ── */
  .cta-section {
    text-align: center;
    padding: 80px 24px;
    border-top: 1px solid var(--border);
  }

  .cta-section h2 {
    font-family: 'Source Serif 4', Georgia, serif;
    font-size: 1.75rem;
    font-weight: 700;
    color: var(--text);
    margin: 0 0 24px;
  }

  /* ── Responsive ── */
  @media (max-width: 900px) {
    .features-grid {
      grid-template-columns: repeat(2, 1fr);
    }

    .stats-row {
      gap: 40px;
    }
  }

  @media (max-width: 600px) {
    .hero {
      padding: 80px 16px 60px;
    }

    .features-grid {
      grid-template-columns: 1fr;
      max-width: 400px;
      margin: 0 auto;
    }

    .stats-row {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 32px;
    }
  }

  @media (max-width: 480px) {
    .hero h1 {
      font-size: 2rem;
    }
    .hero-subtitle {
      font-size: 0.95rem;
    }
    .cta-button {
      display: block;
      width: 100%;
      text-align: center;
      padding: 14px 24px;
      box-sizing: border-box;
    }
    .stats-row {
      gap: 20px;
      padding: 32px 16px;
    }
    .stat-value {
      font-size: 1.5rem;
    }
    .features-section {
      padding: 48px 16px;
    }
    .features-section h2 {
      font-size: 1.4rem;
    }
    .cta-section {
      padding: 48px 16px;
    }
    .cta-section h2 {
      font-size: 1.4rem;
    }
  }
</style>
