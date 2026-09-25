-- Migration 0126: Recruiter ATS columns, Weekly PoW Digest, and Take-Home Submissions
ALTER TABLE portfolio_documents ADD COLUMN sha256_hash TEXT DEFAULT '';
ALTER TABLE job_applications ADD COLUMN recruiter_notes TEXT DEFAULT '';
ALTER TABLE job_applications ADD COLUMN interview_time TEXT;
ALTER TABLE job_applications ADD COLUMN interview_link TEXT;
ALTER TABLE job_applications ADD COLUMN updated_at TEXT;

CREATE TABLE IF NOT EXISTS weekly_pow_digests (
    id TEXT PRIMARY KEY,
    issue_number INTEGER UNIQUE,
    title TEXT NOT NULL,
    summary TEXT,
    top_pows TEXT NOT NULL, -- JSON array
    top_defenders TEXT NOT NULL, -- JSON array
    featured_jobs TEXT NOT NULL, -- JSON array
    stats_json TEXT NOT NULL, -- JSON object
    published_at TEXT DEFAULT (datetime('now')),
    created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS take_home_submissions (
    id TEXT PRIMARY KEY,
    challenge_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    code_submission TEXT NOT NULL,
    status TEXT NOT NULL, -- 'passed', 'failed'
    test_results TEXT NOT NULL, -- JSON
    score INTEGER DEFAULT 0,
    created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_take_home_user ON take_home_submissions(user_id, challenge_id);
