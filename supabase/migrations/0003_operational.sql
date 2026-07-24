-- ============================================================
-- OPERATIONAL TABLES
-- Mutable, identity-bearing tables (collector + system layer).
-- Run order: 0003 (requires 0001_enums, 0002_canon)
-- ============================================================

-- ---- UNITS ----
CREATE TABLE units (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  case_file_id  UUID NOT NULL REFERENCES case_files(id) ON DELETE RESTRICT,
  unit_number   SMALLINT NOT NULL,
  status        unit_status NOT NULL DEFAULT 'unclaimed',
  variant       unit_variant NOT NULL DEFAULT 'standard',
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (case_file_id, unit_number)
);

COMMENT ON TABLE units IS 'Individual collectible units within a case file.';

-- ---- OWNERSHIPS ----
CREATE TABLE ownerships (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  unit_id       UUID NOT NULL REFERENCES units(id) ON DELETE RESTRICT,
  collector_id  UUID NOT NULL,
  version       SMALLINT NOT NULL DEFAULT 1,
  acquired_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  released_at   TIMESTAMPTZ,
  is_current    BOOLEAN NOT NULL DEFAULT true,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE ownerships IS 'Tracks who owns (or owned) a unit. is_current = true for active owners.';

-- ---- TOKEN BATCHES ----
CREATE TABLE token_batches (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  season_id     UUID REFERENCES seasons(id) ON DELETE SET NULL,
  batch_code    TEXT UNIQUE NOT NULL,
  batch_type    token_batch_type NOT NULL DEFAULT 'seasonal',
  token_count   INTEGER NOT NULL DEFAULT 0,
  max_uses      INTEGER,
  expires_at    TIMESTAMPTZ,
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE token_batches IS 'Groups claim tokens. Seasonal = tied to a season; special = event-driven.';

-- ---- CLAIM TOKENS ----
CREATE TABLE claim_tokens (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  batch_id      UUID NOT NULL REFERENCES token_batches(id) ON DELETE RESTRICT,
  token_code    TEXT UNIQUE NOT NULL,
  used_by       UUID,
  used_at       TIMESTAMPTZ,
  expires_at    TIMESTAMPTZ,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE claim_tokens IS 'Single-use tokens within a batch. Each token maps to a unit claim.';

-- ---- TRANSFER TOKENS ----
CREATE TABLE transfer_tokens (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_owner_id UUID NOT NULL,
  to_collector_id UUID,
  unit_id       UUID NOT NULL REFERENCES units(id) ON DELETE RESTRICT,
  token_code    TEXT UNIQUE NOT NULL,
  status        TEXT NOT NULL DEFAULT 'pending',
  expires_at    TIMESTAMPTZ,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE transfer_tokens IS 'One-time tokens for peer-to-peer unit transfers.';

-- ---- USER PROFILES ----
CREATE TABLE user_profiles (
  id              UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username        TEXT UNIQUE NOT NULL,
  display_name    TEXT,
  collector_code  TEXT UNIQUE NOT NULL,
  avatar_url      TEXT,
  bio             TEXT,
  role            admin_role_type,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE user_profiles IS 'Public-facing identity. collector_code is auto-generated (BBF-XXXXXX).';

-- ---- SEASON REWARDS ----
CREATE TABLE season_rewards (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  season_id     UUID NOT NULL REFERENCES seasons(id) ON DELETE RESTRICT,
  slug          TEXT UNIQUE NOT NULL,
  name          TEXT NOT NULL,
  description   TEXT,
  reward_type   TEXT NOT NULL,
  threshold     INTEGER NOT NULL DEFAULT 0,
  publish_status content_publish_status NOT NULL DEFAULT 'draft',
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE season_rewards IS 'Unlockable rewards tied to a season. Threshold = units required.';

-- ---- REWARD CLAIMS ----
CREATE TABLE reward_claims (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  reward_id     UUID NOT NULL REFERENCES season_rewards(id) ON DELETE RESTRICT,
  collector_id  UUID NOT NULL REFERENCES user_profiles(id) ON DELETE RESTRICT,
  status        reward_claim_status NOT NULL DEFAULT 'pending',
  claimed_at    TIMESTAMPTZ,
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (reward_id, collector_id)
);

COMMENT ON TABLE reward_claims IS 'Tracks which collector claimed which reward.';

-- ---- ADMIN ROLES ----
CREATE TABLE admin_roles (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id       UUID NOT NULL REFERENCES user_profiles(id) ON DELETE CASCADE,
  role          admin_role_type NOT NULL DEFAULT 'admin',
  granted_by    UUID REFERENCES user_profiles(id),
  granted_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  config        JSONB NOT NULL DEFAULT '{}',
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE admin_roles IS 'Separate table for admin authorization. user_profiles.role is for display only.';
