PRAGMA foreign_keys=OFF;

-- NextWork Peer Review & Architecture Teardown Exchange
CREATE TABLE IF NOT EXISTS project_peer_reviews (
  id TEXT PRIMARY KEY,
  document_id TEXT NOT NULL,
  project_slug TEXT NOT NULL,
  reviewer_id TEXT NOT NULL,
  author_id TEXT NOT NULL,
  architecture_score INTEGER NOT NULL DEFAULT 5,
  security_score INTEGER NOT NULL DEFAULT 5,
  code_quality_score INTEGER NOT NULL DEFAULT 5,
  feedback_markdown TEXT NOT NULL,
  created_at TEXT DEFAULT (datetime('now')),
  UNIQUE(document_id, reviewer_id)
);

CREATE INDEX IF NOT EXISTS idx_peer_reviews_doc ON project_peer_reviews(document_id);
CREATE INDEX IF NOT EXISTS idx_peer_reviews_reviewer ON project_peer_reviews(reviewer_id);
CREATE INDEX IF NOT EXISTS idx_peer_reviews_author ON project_peer_reviews(author_id);
