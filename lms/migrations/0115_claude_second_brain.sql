PRAGMA foreign_keys=OFF;

-- 1. Table for user bookmarks / hearted learnlists
CREATE TABLE IF NOT EXISTS learnlist_bookmarks (
  user_id TEXT NOT NULL,
  learnlist_id TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  PRIMARY KEY (user_id, learnlist_id)
);

CREATE INDEX IF NOT EXISTS idx_learnlist_bookmarks_user ON learnlist_bookmarks(user_id);
CREATE INDEX IF NOT EXISTS idx_learnlist_bookmarks_track ON learnlist_bookmarks(learnlist_id);

-- 2. Seed Claude AI Second Brain LearnList
INSERT OR REPLACE INTO learnlists (
  id, slug, title, description, category, icon, level, project_slugs, estimated_hours, is_featured
) VALUES (
  'll-claude-second-brain',
  'claude-ai-second-brain',
  'Claude AI Second Brain: Personal Knowledge Engine',
  'Build your personalized AI second brain using Anthropic Claude 3.5 Sonnet, Model Context Protocol (MCP), and local markdown vaults.',
  'ai',
  'brain',
  'Intermediate',
  '["claude-mcp-knowledge-vault", "obsidian-semantic-search", "rag-vector-knowledge-base", "claude-second-brain-daemon"]',
  10,
  1
);
