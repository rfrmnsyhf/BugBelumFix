-- ============================================================
-- CANON TABLES
-- Immutable world-building tables (lore layer).
-- Run order: 0002 (requires 0001_enums)
-- ============================================================

-- ---- SEASONS ----
CREATE TABLE seasons (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug          TEXT UNIQUE NOT NULL,
  name          TEXT NOT NULL,
  subtitle      TEXT,
  status        season_status NOT NULL DEFAULT 'upcoming',
  year          SMALLINT NOT NULL,
  unit_total    SMALLINT NOT NULL DEFAULT 0,
  description   TEXT,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE seasons IS 'Season container. Each season holds case files, units, and rewards.';

-- ---- UI THEMES ----
CREATE TABLE ui_themes (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  case_file_id  UUID UNIQUE NOT NULL,
  signal_color  TEXT NOT NULL,
  signal_behavior TEXT NOT NULL DEFAULT 'pulse',
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE ui_themes IS 'Visual identity per case file. Drives theme-switching UI.';

-- ---- CASE FILES ----
CREATE TABLE case_files (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  season_id     UUID NOT NULL REFERENCES seasons(id) ON DELETE RESTRICT,
  slug          TEXT UNIQUE NOT NULL,
  case_code     TEXT UNIQUE NOT NULL,
  title         TEXT NOT NULL,
  subtitle      TEXT,
  description   TEXT,
  threat_level  threat_level NOT NULL DEFAULT 'unknown',
  lore_status   case_file_lore_status NOT NULL DEFAULT 'locked',
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  unit_total    SMALLINT NOT NULL DEFAULT 0,
  sort_order    SMALLINT NOT NULL DEFAULT 0,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE case_files IS 'Primary content container. Each case file has a theme, characters, documents, and units.';

-- ---- CHARACTERS ----
CREATE TABLE characters (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  case_file_id  UUID NOT NULL REFERENCES case_files(id) ON DELETE RESTRICT,
  slug          TEXT UNIQUE NOT NULL,
  name          TEXT NOT NULL,
  role          TEXT NOT NULL,
  lore_status   character_lore_status NOT NULL DEFAULT 'locked',
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  avatar_url    TEXT,
  description   TEXT,
  bio           TEXT,
  sort_order    SMALLINT NOT NULL DEFAULT 0,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE characters IS 'Fictional personas tied to a case file.';

-- ---- DOCUMENTS ----
CREATE TABLE documents (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  case_file_id  UUID NOT NULL REFERENCES case_files(id) ON DELETE RESTRICT,
  slug          TEXT UNIQUE NOT NULL,
  archive_number TEXT UNIQUE NOT NULL,
  document_type document_type NOT NULL DEFAULT 'signal_log',
  title         TEXT NOT NULL,
  body          TEXT,
  visibility    document_visibility NOT NULL DEFAULT 'public',
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  content_tsvector TSVECTOR,
  sort_order    SMALLINT NOT NULL DEFAULT 0,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE documents IS 'Lore content pieces (signal logs, operator notes, etc). archive_number is auto-generated.';

-- ---- TIMELINE EVENTS ----
CREATE TABLE timeline_events (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  case_file_id  UUID REFERENCES case_files(id) ON DELETE SET NULL,
  slug          TEXT UNIQUE NOT NULL,
  event_code    TEXT UNIQUE NOT NULL,
  title         TEXT NOT NULL,
  description   TEXT,
  event_at      TIMESTAMPTZ NOT NULL,
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  sort_order    SMALLINT NOT NULL DEFAULT 0,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE timeline_events IS 'Chronological lore events across the universe.';
