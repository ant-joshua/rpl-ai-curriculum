PRAGMA foreign_keys=OFF;

-- Table for DSA problem submissions
CREATE TABLE IF NOT EXISTS algo_submissions (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    problem_slug TEXT NOT NULL,
    language TEXT NOT NULL,
    code TEXT NOT NULL,
    status TEXT NOT NULL, -- 'PASSED' | 'FAILED' | 'ERROR'
    runtime_ms REAL DEFAULT 0,
    tests_passed INTEGER DEFAULT 0,
    total_tests INTEGER DEFAULT 0,
    created_at TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_algo_sub_user_prob ON algo_submissions(user_id, problem_slug);
CREATE INDEX IF NOT EXISTS idx_algo_sub_created ON algo_submissions(created_at DESC);

-- Table for user DSA progress tracking (solved status & best score)
CREATE TABLE IF NOT EXISTS algo_progress (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    problem_slug TEXT NOT NULL,
    status TEXT NOT NULL, -- 'SOLVED' | 'ATTEMPTED'
    best_runtime_ms REAL DEFAULT 0,
    solved_at TEXT,
    updated_at TEXT NOT NULL,
    UNIQUE(user_id, problem_slug)
);

CREATE INDEX IF NOT EXISTS idx_algo_prog_user ON algo_progress(user_id);

-- Table for user interactive tools progress & state
CREATE TABLE IF NOT EXISTS tools_user_progress (
    id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    tool_id TEXT NOT NULL,
    progress_pct INTEGER DEFAULT 0,
    state_data TEXT,
    updated_at TEXT NOT NULL,
    UNIQUE(user_id, tool_id)
);

CREATE INDEX IF NOT EXISTS idx_tools_prog_user ON tools_user_progress(user_id);
