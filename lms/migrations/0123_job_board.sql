-- Migration 0123: Recruiter Job Postings and 1-Click PoW Applications
CREATE TABLE IF NOT EXISTS job_postings (
    id TEXT PRIMARY KEY,
    recruiter_id TEXT,
    company_name TEXT NOT NULL,
    company_logo TEXT,
    title TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    location_type TEXT DEFAULT 'remote',
    location_name TEXT DEFAULT 'Remote (APAC / Worldwide)',
    salary_range TEXT,
    track_slug TEXT,
    description TEXT NOT NULL,
    requirements TEXT,
    required_skills TEXT DEFAULT '[]',
    min_defense_score INTEGER DEFAULT 75,
    status TEXT DEFAULT 'active',
    created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS job_applications (
    id TEXT PRIMARY KEY,
    job_id TEXT NOT NULL,
    candidate_id TEXT NOT NULL,
    pow_document_id TEXT,
    defense_score INTEGER DEFAULT 0,
    cover_note TEXT,
    status TEXT DEFAULT 'applied',
    created_at TEXT DEFAULT (datetime('now')),
    FOREIGN KEY (job_id) REFERENCES job_postings(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_job_postings_status ON job_postings(status);
CREATE INDEX IF NOT EXISTS idx_job_applications_job ON job_applications(job_id);
CREATE INDEX IF NOT EXISTS idx_job_applications_candidate ON job_applications(candidate_id);
