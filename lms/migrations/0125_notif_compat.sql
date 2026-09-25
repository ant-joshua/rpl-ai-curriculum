-- Migration 0125: Notification Compatibility Sync (body <-> message, link <-> action_url)
ALTER TABLE notifications ADD COLUMN message TEXT;
ALTER TABLE notifications ADD COLUMN action_url TEXT;
UPDATE notifications SET message = body WHERE message IS NULL;
UPDATE notifications SET action_url = link WHERE action_url IS NULL;

CREATE TRIGGER IF NOT EXISTS trg_notif_body_message_ins AFTER INSERT ON notifications
BEGIN
    UPDATE notifications SET 
        body = COALESCE(NEW.body, NEW.message),
        message = COALESCE(NEW.message, NEW.body),
        link = COALESCE(NEW.link, NEW.action_url),
        action_url = COALESCE(NEW.action_url, NEW.link)
    WHERE id = NEW.id;
END;
