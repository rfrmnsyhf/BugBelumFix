-- ============================================================
-- 0002: Enums
-- All ENUM types used across the schema.
-- ============================================================

CREATE TYPE content_publish_status AS ENUM (
  'draft',
  'published',
  'archived'
);

CREATE TYPE case_file_lore_status AS ENUM (
  'locked',
  'active',
  'archived'
);

CREATE TYPE character_lore_status AS ENUM (
  'locked',
  'active',
  'archived'
);

CREATE TYPE season_status AS ENUM (
  'upcoming',
  'active',
  'completed',
  'archived'
);

CREATE TYPE threat_level AS ENUM (
  'low',
  'medium',
  'high',
  'critical',
  'unknown'
);

CREATE TYPE document_type AS ENUM (
  'signal_log',
  'operator_note',
  'system_report',
  'recovered_file',
  'transmission',
  'archive_entry'
);

CREATE TYPE document_visibility AS ENUM (
  'public',
  'collector_only',
  'operator_only',
  'classified'
);

CREATE TYPE unit_status AS ENUM (
  'unclaimed',
  'claimed',
  'locked',
  'transferred',
  'revoked'
);

CREATE TYPE unit_variant AS ENUM (
  'standard',
  'glitch',
  'corrupted',
  'pristine'
);

CREATE TYPE reward_claim_status AS ENUM (
  'pending',
  'claimed',
  'expired',
  'revoked'
);

CREATE TYPE admin_role_type AS ENUM (
  'admin',
  'super_admin'
);

CREATE TYPE token_batch_type AS ENUM (
  'seasonal',
  'special',
  'compensation',
  'testing'
);
