-- Migration 0124: Engineering Team & Pair Programming Lobby
CREATE TABLE IF NOT EXISTS pair_programming_rooms (
    id TEXT PRIMARY KEY,
    creator_id TEXT NOT NULL,
    track_slug TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    level TEXT DEFAULT 'Intermediate',
    meeting_link TEXT DEFAULT '/whiteboard',
    status TEXT DEFAULT 'open',
    partner_id TEXT,
    created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_pair_rooms_status ON pair_programming_rooms(status);
CREATE INDEX IF NOT EXISTS idx_pair_rooms_track ON pair_programming_rooms(track_slug);
