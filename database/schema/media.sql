-- ============================================================
-- MEDIA SCHEMA — Source of Truth
-- File storage and attachment tables.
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
