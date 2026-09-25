CREATE TABLE IF NOT EXISTS portfolio_document_reviews (
    id TEXT PRIMARY KEY,
    document_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    reviewer_name TEXT NOT NULL,
    architecture_rating INTEGER NOT NULL DEFAULT 5,
    code_quality_rating INTEGER NOT NULL DEFAULT 5,
    documentation_rating INTEGER NOT NULL DEFAULT 5,
    feedback TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    FOREIGN KEY (document_id) REFERENCES portfolio_documents(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_pow_reviews_doc ON portfolio_document_reviews(document_id);
