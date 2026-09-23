PRAGMA foreign_keys=OFF;

-- NextWork Engine: Specialization Certificates for Completed Tracks
CREATE TABLE IF NOT EXISTS specialization_certificates (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  learnlist_id TEXT NOT NULL,
  certificate_number TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  track_title TEXT NOT NULL,
  issued_at TEXT DEFAULT (datetime('now')),
  metadata TEXT DEFAULT '{}',
  UNIQUE(user_id, learnlist_id)
);

CREATE INDEX IF NOT EXISTS idx_spec_cert_user ON specialization_certificates(user_id);
CREATE INDEX IF NOT EXISTS idx_spec_cert_track ON specialization_certificates(learnlist_id);
CREATE INDEX IF NOT EXISTS idx_spec_cert_num ON specialization_certificates(certificate_number);

-- NextWork Engine: Copilot Lab Step History & Hints
CREATE TABLE IF NOT EXISTS copilot_interactions (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  project_slug TEXT NOT NULL,
  step_id INTEGER NOT NULL,
  prompt TEXT NOT NULL,
  response TEXT NOT NULL,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_copilot_user ON copilot_interactions(user_id);
CREATE INDEX IF NOT EXISTS idx_copilot_proj ON copilot_interactions(project_slug, step_id);
