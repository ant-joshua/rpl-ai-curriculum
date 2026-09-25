-- Migration 0120: Recruiter candidate inquiries and interview invitations

CREATE TABLE IF NOT EXISTS recruiter_inquiries (
  id TEXT PRIMARY KEY,
  candidate_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  recruiter_name TEXT NOT NULL,
  company_name TEXT NOT NULL,
  recruiter_email TEXT NOT NULL,
  target_role TEXT NOT NULL,
  message TEXT NOT NULL,
  status TEXT DEFAULT 'pending',
  created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_recruiter_inquiries_candidate ON recruiter_inquiries(candidate_id, created_at DESC);
