-- ============================================================
-- INDEXES
-- Performance indexes for all tables.
-- Run order: 0005 (requires 0002_canon, 0003_operational, 0004_media_system)
-- ============================================================

-- ---- CANON INDEXES ----

-- Seasons
CREATE INDEX idx_seasons_slug ON seasons (slug);
CREATE INDEX idx_seasons_status ON seasons (status);

-- Case Files
CREATE INDEX idx_case_files_slug ON case_files (slug);
CREATE INDEX idx_case_files_case_code ON case_files (case_code);
CREATE INDEX idx_case_files_season_id ON case_files (season_id);
CREATE INDEX idx_case_files_publish_status ON case_files (publish_status);
CREATE INDEX idx_case_files_lore_status ON case_files (lore_status);

-- Characters
CREATE INDEX idx_characters_slug ON characters (slug);
CREATE INDEX idx_characters_case_file_id ON characters (case_file_id);
CREATE INDEX idx_characters_publish_status ON characters (publish_status);

-- Documents
CREATE INDEX idx_documents_slug ON documents (slug);
CREATE INDEX idx_documents_archive_number ON documents (archive_number);
CREATE INDEX idx_documents_case_file_id ON documents (case_file_id);
CREATE INDEX idx_documents_document_type ON documents (document_type);
CREATE INDEX idx_documents_publish_status ON documents (publish_status);
CREATE INDEX idx_documents_visibility ON documents (visibility);
-- GIN index for full-text search
CREATE INDEX idx_documents_search ON documents USING GIN (content_tsvector);

-- Timeline Events
CREATE INDEX idx_timeline_events_slug ON timeline_events (slug);
CREATE INDEX idx_timeline_events_event_code ON timeline_events (event_code);
CREATE INDEX idx_timeline_events_case_file_id ON timeline_events (case_file_id);
CREATE INDEX idx_timeline_events_event_at ON timeline_events (event_at);
CREATE INDEX idx_timeline_events_publish_status ON timeline_events (publish_status);

-- UI Themes
CREATE INDEX idx_ui_themes_case_file_id ON ui_themes (case_file_id);

-- ---- OPERATIONAL INDEXES ----

-- Units
CREATE INDEX idx_units_case_file_id ON units (case_file_id);
CREATE INDEX idx_units_status ON units (status);
CREATE INDEX idx_units_variant ON units (variant);
CREATE INDEX idx_units_case_file_id_unit_number ON units (case_file_id, unit_number);

-- Ownerships
CREATE INDEX idx_ownerships_unit_id ON ownerships (unit_id);
CREATE INDEX idx_ownerships_collector_id ON ownerships (collector_id);
CREATE INDEX idx_ownerships_is_current ON ownerships (is_current) WHERE is_current = true;

-- Token Batches
CREATE INDEX idx_token_batches_season_id ON token_batches (season_id);
CREATE INDEX idx_token_batches_batch_code ON token_batches (batch_code);
CREATE INDEX idx_token_batches_batch_type ON token_batches (batch_type);
CREATE INDEX idx_token_batches_publish_status ON token_batches (publish_status);

-- Claim Tokens
CREATE INDEX idx_claim_tokens_batch_id ON claim_tokens (batch_id);
CREATE INDEX idx_claim_tokens_token_code ON claim_tokens (token_code);
CREATE INDEX idx_claim_tokens_used_by ON claim_tokens (used_by) WHERE used_by IS NOT NULL;

-- Transfer Tokens
CREATE INDEX idx_transfer_tokens_unit_id ON transfer_tokens (unit_id);
CREATE INDEX idx_transfer_tokens_token_code ON transfer_tokens (token_code);
CREATE INDEX idx_transfer_tokens_from_owner_id ON transfer_tokens (from_owner_id);

-- User Profiles
CREATE INDEX idx_user_profiles_username ON user_profiles (username);
CREATE INDEX idx_user_profiles_collector_code ON user_profiles (collector_code);

-- Season Rewards
CREATE INDEX idx_season_rewards_season_id ON season_rewards (season_id);
CREATE INDEX idx_season_rewards_slug ON season_rewards (slug);

-- Reward Claims
CREATE INDEX idx_reward_claims_reward_id ON reward_claims (reward_id);
CREATE INDEX idx_reward_claims_collector_id ON reward_claims (collector_id);
CREATE INDEX idx_reward_claims_status ON reward_claims (status);

-- Admin Roles
CREATE INDEX idx_admin_roles_user_id ON admin_roles (user_id);

-- ---- MEDIA + SYSTEM INDEXES ----

-- Media Assets
CREATE INDEX idx_media_assets_owner_id ON media_assets (owner_id);
CREATE INDEX idx_media_assets_storage_path ON media_assets (storage_path);

-- Attachments (polymorphic lookup)
CREATE INDEX idx_attachments_attachable ON attachments (attachable_type, attachable_id);
CREATE INDEX idx_attachments_media_asset_id ON attachments (media_asset_id);

-- Activity Logs
CREATE INDEX idx_activity_logs_actor_id ON activity_logs (actor_id);
CREATE INDEX idx_activity_logs_entity ON activity_logs (entity_type, entity_id);
CREATE INDEX idx_activity_logs_action ON activity_logs (action);
CREATE INDEX idx_activity_logs_created_at ON activity_logs (created_at);

-- Domain Events
CREATE INDEX idx_domain_events_event_type ON domain_events (event_type);
CREATE INDEX idx_domain_events_processed ON domain_events (processed) WHERE processed = false;
CREATE INDEX idx_domain_events_dispatched_at ON domain_events (dispatched_at);

-- System Settings
CREATE INDEX idx_system_settings_key ON system_settings (key);
