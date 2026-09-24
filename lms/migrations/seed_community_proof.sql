INSERT OR REPLACE INTO portfolio_documents (
  id, user_id, project_slug, title, category, evidence_urls, architecture_summary, skills_gained, reflection, is_public, created_at
) VALUES (
  'doc-pow-1',
  'e7984b285ffd47c898b7e35ddb8a3a8a',
  'claude-mcp-knowledge-vault',
  'Production Obsidian MCP Server with Stdio RPC',
  'ai',
  '[{"type":"repo","label":"GitHub Repository","url":"https://github.com/nextwork-builders/claude-mcp-vault"},{"type":"demo","label":"Architecture Whiteboard","url":"https://rpl-ai-curriculum.couple-romance.workers.dev/whiteboard"}]',
  'Membangun server Model Context Protocol (MCP) resmi Anthropic untuk sinkronisasi local vault Obsidian dengan Claude Desktop.',
  '["Anthropic Claude", "Model Context Protocol (MCP)", "TypeScript", "Node.js stdio", "Frontmatter AST"]',
  'Tantangan utama adalah path traversal guard dan concurrency saat Claude melakukan batch search across 5.000 notes. Teratasi dengan scoped file locks.',
  1,
  datetime('now', '-2 days')
);

INSERT OR REPLACE INTO portfolio_documents (
  id, user_id, project_slug, title, category, evidence_urls, architecture_summary, skills_gained, reflection, is_public, created_at
) VALUES (
  'doc-pow-2',
  'oauth-google-admin_test_com',
  'obsidian-semantic-search',
  'Obsidian Hybrid KNN Vector Store & BM25 Ranker',
  'ai',
  '[{"type":"repo","label":"GitHub Repository","url":"https://github.com/nextwork-builders/obsidian-vector-knn"}]',
  'Pipeline indexing semantik menggunakan recursive Markdown heading chunker dan Reciprocal Rank Fusion untuk zero-latency vault retrieval.',
  '["Vector Embeddings", "Cosine Similarity", "RRF Fusion", "SQLite", "Obsidian"]',
  'RRF terbukti jauh lebih akurat daripada pure vector search untuk dokumen teknis yang memiliki banyak keyword variabel atau kode.',
  1,
  datetime('now', '-1 days')
);

INSERT OR REPLACE INTO portfolio_documents (
  id, user_id, project_slug, title, category, evidence_urls, architecture_summary, skills_gained, reflection, is_public, created_at
) VALUES (
  'doc-pow-3',
  '21f2215633f242b7b9314dc78d2562d3',
  'claude-second-brain-daemon',
  'Autonomous Second Brain Auto-Tagging & Wikilink Daemon',
  'ai',
  '[{"type":"repo","label":"GitHub Repository","url":"https://github.com/nextwork-builders/second-brain-daemon"}]',
  'Background daemon otomatis yang mengekstrak TODO/Decisions harian dan menautkan konsep [[Wikilink]] dua arah secara berkala.',
  '["AI Automation", "Cron Daemon", "Markdown AST", "Claude 3.5 Sonnet", "Wikilinks"]',
  'Menghemat 45 menit journaling harian. Weekly executive summary langsung ter-generate setiap hari Minggu malam.',
  1,
  datetime('now', '-4 hours')
);
