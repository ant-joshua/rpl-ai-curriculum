PRAGMA foreign_keys=OFF;

-- Alter table learnlists to support user-generated and forked roadmaps
ALTER TABLE learnlists ADD COLUMN user_id TEXT DEFAULT NULL;
ALTER TABLE learnlists ADD COLUMN forked_from TEXT DEFAULT NULL;
ALTER TABLE learnlists ADD COLUMN parts_json TEXT DEFAULT '[]';

CREATE INDEX IF NOT EXISTS idx_learnlists_user ON learnlists(user_id);
CREATE INDEX IF NOT EXISTS idx_learnlists_forked ON learnlists(forked_from);
