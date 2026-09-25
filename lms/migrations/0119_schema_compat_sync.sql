-- Migration 0119: Schema compatibility sync for user_xp and users
-- Ensures legacy code paths using 'xp', 'name', or 'avatar' never throw SQLITE_ERROR

ALTER TABLE user_xp ADD COLUMN xp INTEGER DEFAULT 0;
UPDATE user_xp SET xp = total_xp;

CREATE TRIGGER IF NOT EXISTS trg_sync_user_xp_to_total
AFTER UPDATE OF xp ON user_xp
WHEN NEW.xp != OLD.xp AND (NEW.total_xp IS NULL OR NEW.total_xp != NEW.xp)
BEGIN
    UPDATE user_xp SET total_xp = NEW.xp WHERE id = NEW.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_sync_total_to_user_xp
AFTER UPDATE OF total_xp ON user_xp
WHEN NEW.total_xp != OLD.total_xp AND (NEW.xp IS NULL OR NEW.xp != NEW.total_xp)
BEGIN
    UPDATE user_xp SET xp = NEW.total_xp WHERE id = NEW.id;
END;

ALTER TABLE users ADD COLUMN name TEXT;
UPDATE users SET name = display_name;

ALTER TABLE users ADD COLUMN avatar TEXT;
UPDATE users SET avatar = avatar_url;

CREATE TRIGGER IF NOT EXISTS trg_sync_users_display_name
AFTER UPDATE OF display_name ON users
WHEN NEW.display_name != OLD.display_name AND (NEW.name IS NULL OR NEW.name != NEW.display_name)
BEGIN
    UPDATE users SET name = NEW.display_name WHERE id = NEW.id;
END;

CREATE TRIGGER IF NOT EXISTS trg_sync_users_avatar
AFTER UPDATE OF avatar_url ON users
WHEN NEW.avatar_url != OLD.avatar_url AND (NEW.avatar IS NULL OR NEW.avatar != NEW.avatar_url)
BEGIN
    UPDATE users SET avatar = NEW.avatar_url WHERE id = NEW.id;
END;
