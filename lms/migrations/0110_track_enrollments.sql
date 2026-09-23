PRAGMA foreign_keys=OFF;

-- NextWork Engine: Track Enrollments & Specialization Certificates
CREATE TABLE IF NOT EXISTS learnlist_enrollments (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  learnlist_id TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'in_progress', -- 'in_progress' | 'completed'
  completed_projects TEXT NOT NULL DEFAULT '[]', -- JSON array of project slugs
  progress_percent INTEGER NOT NULL DEFAULT 0,
  certificate_id TEXT UNIQUE,
  completed_at TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, learnlist_id)
);

CREATE INDEX IF NOT EXISTS idx_learnlist_enroll_user ON learnlist_enrollments(user_id);
CREATE INDEX IF NOT EXISTS idx_learnlist_enroll_track ON learnlist_enrollments(learnlist_id);
CREATE INDEX IF NOT EXISTS idx_learnlist_cert ON learnlist_enrollments(certificate_id);
