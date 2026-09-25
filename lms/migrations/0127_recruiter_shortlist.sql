-- Migration 0127: Recruiter Shortlist and Incident Drills
CREATE TABLE IF NOT EXISTS recruiter_shortlists (
    id TEXT PRIMARY KEY,
    recruiter_id TEXT NOT NULL,
    candidate_id TEXT NOT NULL,
    notes TEXT DEFAULT '',
    rating INTEGER DEFAULT 5,
    created_at TEXT DEFAULT (datetime('now')),
    updated_at TEXT DEFAULT (datetime('now')),
    UNIQUE(recruiter_id, candidate_id)
);

CREATE INDEX IF NOT EXISTS idx_recruiter_shortlists_recruiter ON recruiter_shortlists(recruiter_id);
CREATE INDEX IF NOT EXISTS idx_recruiter_shortlists_candidate ON recruiter_shortlists(candidate_id);

CREATE TABLE IF NOT EXISTS incident_drill_attempts (
    id TEXT PRIMARY KEY,
    drill_slug TEXT NOT NULL,
    user_id TEXT NOT NULL,
    status TEXT DEFAULT 'in_progress', -- in_progress, resolved, failed
    mttr_seconds INTEGER DEFAULT 0,
    score INTEGER DEFAULT 0,
    actions_taken TEXT DEFAULT '[]',
    post_mortem TEXT DEFAULT '',
    created_at TEXT DEFAULT (datetime('now')),
    resolved_at TEXT
);

CREATE INDEX IF NOT EXISTS idx_drill_attempts_user ON incident_drill_attempts(user_id);
CREATE INDEX IF NOT EXISTS idx_drill_attempts_slug ON incident_drill_attempts(drill_slug);

ALTER TABLE pair_programming_rooms ADD COLUMN shared_code TEXT;
ALTER TABLE pair_programming_rooms ADD COLUMN chat_messages TEXT DEFAULT '[]';
ALTER TABLE pair_programming_rooms ADD COLUMN milestones_json TEXT DEFAULT '[]';
