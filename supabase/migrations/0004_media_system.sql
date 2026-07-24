-- ============================================================
-- MEDIA + SYSTEM TABLES
-- Attachments, logging, events, and settings.
-- Run order: 0004 (requires 0001_enums, 0002_canon, 0003_operational)
-- ============================================================

-- ---- MEDIA ASSETS ----
CREATE TABLE media_assets (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id      UUID REFERENCES user_profiles(id) ON DELETE SET NULL,
  storage_path  TEXT NOT NULL,
  file_name     TEXT NOT NULL,
  mime_type     TEXT,
  file_size     BIGINT,
  alt_text      TEXT,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE media_assets IS 'Metadata for files stored in Supabase Storage.';

-- ---- ATTACHMENTS (polymorphic join table) ----
CREATE TABLE attachments (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  media_asset_id  UUID NOT NULL REFERENCES media_assets(id) ON DELETE RESTRICT,
  attachable_type TEXT NOT NULL,
  attachable_id   UUID NOT NULL,
  sort_order      SMALLINT NOT NULL DEFAULT 0,
  config          JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE attachments IS 'Polymorphic join: media_assets <-> any entity. attachable_type = table name.';

-- ---- ACTIVITY LOGS ----
CREATE TABLE activity_logs (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  actor_id        UUID REFERENCES user_profiles(id) ON DELETE SET NULL,
  action          TEXT NOT NULL,
  entity_type     TEXT NOT NULL,
  entity_id       UUID NOT NULL,
  payload         JSONB NOT NULL DEFAULT '{}',
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE activity_logs IS 'Append-only audit trail. No updates, no deletes.';

-- ---- DOMAIN EVENTS ----
CREATE TABLE domain_events (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_type    TEXT NOT NULL,
  payload       JSONB NOT NULL DEFAULT '{}',
  dispatched_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  processed     BOOLEAN NOT NULL DEFAULT false
);

COMMENT ON TABLE domain_events IS 'Minimal event bus. Other systems poll and process. One table, one pattern.';

-- ---- SYSTEM SETTINGS ----
CREATE TABLE system_settings (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  key           TEXT UNIQUE NOT NULL,
  value         JSONB NOT NULL DEFAULT '{}',
  description   TEXT,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE system_settings IS 'Key-value store for global system configuration.';
