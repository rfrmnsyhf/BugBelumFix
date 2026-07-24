-- ============================================================
-- ENUMS
-- All PostgreSQL ENUM types used across the schema.
-- Run order: 0001
-- ============================================================

-- Editorial status (content lifecycle, separate from lore)
CREATE TYPE content_publish_status AS ENUM (
  'draft',
  'published',
  'archived'
);

-- Case file lore status
CREATE TYPE case_file_lore_status AS ENUM (
  'locked',
  'active',
  'archived'
);

-- Character lore status
CREATE TYPE character_lore_status AS ENUM (
  'locked',
  'active',
  'archived'
);

-- Season lifecycle
CREATE TYPE season_status AS ENUM (
  'upcoming',
  'active',
  'completed',
  'archived'
);

-- Threat classification
CREATE TYPE threat_level AS ENUM (
  'low',
  'medium',
  'high',
  'critical',
  'unknown'
);

-- Document classification
CREATE TYPE document_type AS ENUM (
  'signal_log',
  'operator_note',
  'system_report',
  'recovered_file',
  'transmission',
  'archive_entry'
);

-- Document visibility
CREATE TYPE document_visibility AS ENUM (
  'public',
  'collector_only',
  'operator_only',
  'classified'
);

-- Unit lifecycle
CREATE TYPE unit_status AS ENUM (
  'unclaimed',
  'claimed',
  'locked',
  'transferred',
  'revoked'
);

-- Unit rarity variant
CREATE TYPE unit_variant AS ENUM (
  'standard',
  'glitch',
  'corrupted',
  'pristine'
);

-- Reward claim lifecycle
CREATE TYPE reward_claim_status AS ENUM (
  'pending',
  'claimed',
  'expired',
  'revoked'
);

-- Admin role classification
CREATE TYPE admin_role_type AS ENUM (
  'admin',
  'super_admin'
);

-- Token batch type
CREATE TYPE token_batch_type AS ENUM (
  'seasonal',
  'special',
  'compensation',
  'testing'
);
