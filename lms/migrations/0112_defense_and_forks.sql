PRAGMA foreign_keys=OFF;

-- NextWork Ecosystem: Architecture Defense & Technical Interview
CREATE TABLE IF NOT EXISTS project_architecture_defenses (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  project_slug TEXT NOT NULL,
  score INTEGER NOT NULL DEFAULT 0,
  passed INTEGER NOT NULL DEFAULT 0,
  questions TEXT NOT NULL DEFAULT '[]',
  answers TEXT NOT NULL DEFAULT '[]',
  critique TEXT NOT NULL DEFAULT '',
  badge_awarded TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, project_slug)
);

CREATE INDEX IF NOT EXISTS idx_defense_user ON project_architecture_defenses(user_id);
CREATE INDEX IF NOT EXISTS idx_defense_slug ON project_architecture_defenses(project_slug);

-- NextWork Ecosystem: Project Forks & Tech Stack Remixer
CREATE TABLE IF NOT EXISTS project_forks (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  source_slug TEXT NOT NULL,
  forked_slug TEXT NOT NULL,
  target_stack TEXT NOT NULL,
  remix_notes TEXT DEFAULT '',
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_forks_user ON project_forks(user_id);
CREATE INDEX IF NOT EXISTS idx_forks_source ON project_forks(source_slug);
