PRAGMA foreign_keys=OFF;

CREATE TABLE IF NOT EXISTS portfolio_document_endorsements (
    id TEXT PRIMARY KEY,
    document_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    comment TEXT,
    created_at TEXT NOT NULL,
    UNIQUE(document_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_pow_endorse_doc ON portfolio_document_endorsements(document_id);
CREATE INDEX IF NOT EXISTS idx_pow_endorse_user ON portfolio_document_endorsements(user_id);

-- Alter portfolio_documents to track cached endorsement count
ALTER TABLE portfolio_documents ADD COLUMN endorsements_count INTEGER DEFAULT 0;
