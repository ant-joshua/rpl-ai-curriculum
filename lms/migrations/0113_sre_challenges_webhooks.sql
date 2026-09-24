PRAGMA foreign_keys=OFF;

-- NextWork SRE Incident Simulator & Chaos Drills
CREATE TABLE IF NOT EXISTS sre_incident_drills (
  id TEXT PRIMARY KEY,
  slug TEXT UNIQUE NOT NULL,
  title TEXT NOT NULL,
  severity TEXT NOT NULL,
  system_context TEXT NOT NULL,
  logs_stream TEXT NOT NULL,
  metrics_data TEXT NOT NULL,
  root_cause_options TEXT NOT NULL,
  solution_guide TEXT NOT NULL,
  xp_reward INTEGER NOT NULL DEFAULT 400,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS user_drill_attempts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  drill_slug TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'in_progress',
  selected_cause TEXT,
  remediation_patch TEXT,
  post_mortem TEXT,
  score INTEGER NOT NULL DEFAULT 0,
  created_at TEXT DEFAULT (datetime('now')),
  UNIQUE(user_id, drill_slug)
);

-- NextWork Weekly Architecture Challenge
CREATE TABLE IF NOT EXISTS weekly_arch_challenges (
  id TEXT PRIMARY KEY,
  week_number INTEGER NOT NULL UNIQUE,
  title TEXT NOT NULL,
  problem_statement TEXT NOT NULL,
  traffic_scale TEXT NOT NULL,
  constraints TEXT NOT NULL,
  evaluation_rubric TEXT NOT NULL,
  xp_reward INTEGER NOT NULL DEFAULT 500,
  is_active INTEGER NOT NULL DEFAULT 1,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS challenge_submissions (
  id TEXT PRIMARY KEY,
  challenge_id TEXT NOT NULL,
  user_id TEXT NOT NULL,
  ascii_diagram TEXT NOT NULL,
  architecture_spec TEXT NOT NULL,
  tradeoff_rationale TEXT NOT NULL,
  score INTEGER NOT NULL DEFAULT 0,
  feedback TEXT,
  created_at TEXT DEFAULT (datetime('now')),
  UNIQUE(challenge_id, user_id)
);

-- Ephemeral Webhook & Event-Driven Sandbox
CREATE TABLE IF NOT EXISTS webhook_events (
  id TEXT PRIMARY KEY,
  bin_id TEXT NOT NULL,
  method TEXT NOT NULL,
  headers TEXT NOT NULL,
  query_params TEXT NOT NULL,
  body TEXT NOT NULL,
  ip_address TEXT,
  created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_webhook_events_bin ON webhook_events(bin_id, created_at DESC);
