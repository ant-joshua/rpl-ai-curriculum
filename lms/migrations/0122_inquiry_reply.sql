-- Migration 0122: Recruiter candidate reply columns
ALTER TABLE recruiter_inquiries ADD COLUMN reply_message TEXT;
ALTER TABLE recruiter_inquiries ADD COLUMN replied_at TEXT;
