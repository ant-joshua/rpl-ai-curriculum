-- Migration 0121: Align notifications table with NotificationRepository schema

ALTER TABLE notifications ADD COLUMN reference_type TEXT;
ALTER TABLE notifications ADD COLUMN reference_id TEXT;
ALTER TABLE notifications ADD COLUMN is_archived INTEGER DEFAULT 0;
ALTER TABLE notifications ADD COLUMN channel TEXT DEFAULT 'in_app';
ALTER TABLE notifications ADD COLUMN status TEXT DEFAULT 'sent';
ALTER TABLE notifications ADD COLUMN sent_at TEXT;
