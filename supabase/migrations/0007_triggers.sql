-- ============================================================
-- TRIGGERS
-- Wire functions to table events.
-- Run order: 0007 (requires 0006_functions)
-- ============================================================

-- ---- updated_at triggers ----
-- Applied to every table that has an updated_at column.

CREATE TRIGGER trg_seasons_updated_at
  BEFORE UPDATE ON seasons
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_ui_themes_updated_at
  BEFORE UPDATE ON ui_themes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_case_files_updated_at
  BEFORE UPDATE ON case_files
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_characters_updated_at
  BEFORE UPDATE ON characters
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_documents_updated_at
  BEFORE UPDATE ON documents
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_timeline_events_updated_at
  BEFORE UPDATE ON timeline_events
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_units_updated_at
  BEFORE UPDATE ON units
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_ownerships_updated_at
  BEFORE UPDATE ON ownerships
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_token_batches_updated_at
  BEFORE UPDATE ON token_batches
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_claim_tokens_updated_at
  BEFORE UPDATE ON claim_tokens
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_transfer_tokens_updated_at
  BEFORE UPDATE ON transfer_tokens
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_user_profiles_updated_at
  BEFORE UPDATE ON user_profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_season_rewards_updated_at
  BEFORE UPDATE ON season_rewards
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_reward_claims_updated_at
  BEFORE UPDATE ON reward_claims
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_admin_roles_updated_at
  BEFORE UPDATE ON admin_roles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_media_assets_updated_at
  BEFORE UPDATE ON media_assets
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_attachments_updated_at
  BEFORE UPDATE ON attachments
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER trg_system_settings_updated_at
  BEFORE UPDATE ON system_settings
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ---- archive_number auto-generation ----
CREATE TRIGGER trg_documents_archive_number
  BEFORE INSERT ON documents
  FOR EACH ROW
  WHEN (NEW.archive_number IS NULL OR NEW.archive_number = '')
  EXECUTE FUNCTION generate_archive_number();

-- ---- collector_code auto-generation ----
CREATE TRIGGER trg_user_profiles_collector_code
  BEFORE INSERT ON user_profiles
  FOR EACH ROW
  EXECUTE FUNCTION generate_collector_code();

-- ---- batch_code auto-generation ----
CREATE TRIGGER trg_token_batches_batch_code
  BEFORE INSERT ON token_batches
  FOR EACH ROW
  WHEN (NEW.batch_code IS NULL OR NEW.batch_code = '')
  EXECUTE FUNCTION generate_batch_code();

-- ---- token_code auto-generation ----
CREATE TRIGGER trg_claim_tokens_token_code
  BEFORE INSERT ON claim_tokens
  FOR EACH ROW
  EXECUTE FUNCTION generate_token_code();

-- ---- transfer token code auto-generation ----
CREATE TRIGGER trg_transfer_tokens_token_code
  BEFORE INSERT ON transfer_tokens
  FOR EACH ROW
  EXECUTE FUNCTION generate_transfer_code();

-- ---- event_code auto-generation ----
CREATE TRIGGER trg_timeline_events_event_code
  BEFORE INSERT ON timeline_events
  FOR EACH ROW
  WHEN (NEW.event_code IS NULL OR NEW.event_code = '')
  EXECUTE FUNCTION generate_event_code();

-- ---- ownership version bump ----
CREATE OR REPLACE FUNCTION bump_ownership_version()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.unit_id = OLD.unit_id AND NEW.is_current = false AND OLD.is_current = true THEN
    NEW.version := OLD.version + 1;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ownerships_version
  BEFORE UPDATE ON ownerships
  FOR EACH ROW EXECUTE FUNCTION bump_ownership_version();

-- ---- document tsvector auto-update ----
CREATE OR REPLACE FUNCTION documents_tsvector_update()
RETURNS TRIGGER AS $$
BEGIN
  NEW.content_tsvector :=
    setweight(to_tsvector('english', COALESCE(NEW.title, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(NEW.body, '')), 'B');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_documents_tsvector
  BEFORE INSERT OR UPDATE OF title, body ON documents
  FOR EACH ROW EXECUTE FUNCTION documents_tsvector_update();
