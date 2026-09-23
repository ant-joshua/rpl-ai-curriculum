PRAGMA foreign_keys=OFF;

-- NextWork Engine: Portfolio Documents (Proof of Work)
CREATE TABLE IF NOT EXISTS portfolio_documents (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  project_slug TEXT NOT NULL,
  title TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'software',
  architecture_summary TEXT,
  skills_gained TEXT NOT NULL DEFAULT '[]',
  evidence_urls TEXT NOT NULL DEFAULT '[]',
  reflection TEXT,
  is_public INTEGER NOT NULL DEFAULT 1,
  views_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_portfolio_docs_user ON portfolio_documents(user_id);
CREATE INDEX IF NOT EXISTS idx_portfolio_docs_slug ON portfolio_documents(project_slug);
CREATE INDEX IF NOT EXISTS idx_portfolio_docs_public ON portfolio_documents(is_public, created_at DESC);

-- NextWork Engine: LearnLists (Curated role-oriented learning tracks)
CREATE TABLE IF NOT EXISTS learnlists (
  id TEXT PRIMARY KEY,
  slug TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL,
  icon TEXT NOT NULL DEFAULT 'rocket',
  level TEXT NOT NULL DEFAULT 'Beginner',
  project_slugs TEXT NOT NULL DEFAULT '[]',
  estimated_hours INTEGER NOT NULL DEFAULT 10,
  is_featured INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_learnlists_cat ON learnlists(category);
CREATE INDEX IF NOT EXISTS idx_learnlists_slug ON learnlists(slug);

-- NextWork Engine: Custom / AI-Generated Projects
CREATE TABLE IF NOT EXISTS custom_projects (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  slug TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'universal',
  difficulty TEXT NOT NULL DEFAULT 'intermediate',
  time_estimate TEXT NOT NULL DEFAULT '2-3 hours',
  techs TEXT NOT NULL DEFAULT '[]',
  architecture_diag TEXT,
  steps TEXT NOT NULL DEFAULT '[]',
  is_generated INTEGER NOT NULL DEFAULT 1,
  is_public INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_custom_projects_user ON custom_projects(user_id);
CREATE INDEX IF NOT EXISTS idx_custom_projects_slug ON custom_projects(slug);

-- NextWork Engine: Step Milestones & Proof of Work Verifications
CREATE TABLE IF NOT EXISTS project_verifications (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  project_slug TEXT NOT NULL,
  step_id TEXT NOT NULL,
  verification_type TEXT NOT NULL DEFAULT 'text',
  proof_text TEXT,
  proof_url TEXT,
  status TEXT NOT NULL DEFAULT 'verified',
  feedback TEXT,
  xp_awarded INTEGER NOT NULL DEFAULT 50,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  UNIQUE(user_id, project_slug, step_id)
);

CREATE INDEX IF NOT EXISTS idx_project_verif_user ON project_verifications(user_id, project_slug);
