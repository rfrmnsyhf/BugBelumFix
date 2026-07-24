-- ============================================================
-- 0010: Row Level Security
-- Enable RLS + all policies for every table.
-- ============================================================

-- ---- Enable RLS on all tables ----
ALTER TABLE seasons ENABLE ROW LEVEL SECURITY;
ALTER TABLE ui_themes ENABLE ROW LEVEL SECURITY;
ALTER TABLE case_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE characters ENABLE ROW LEVEL SECURITY;
ALTER TABLE documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE timeline_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE units ENABLE ROW LEVEL SECURITY;
ALTER TABLE ownerships ENABLE ROW LEVEL SECURITY;
ALTER TABLE token_batches ENABLE ROW LEVEL SECURITY;
ALTER TABLE claim_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE transfer_tokens ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE season_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE reward_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE admin_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE media_assets ENABLE ROW LEVEL SECURITY;
ALTER TABLE attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE activity_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE domain_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE system_settings ENABLE ROW LEVEL SECURITY;

-- ================================================================
-- CANON POLICIES: public read for published, admin write
-- ================================================================

CREATE POLICY "seasons_select_public" ON seasons
  FOR SELECT USING (
    status = 'active' OR status = 'completed' OR is_admin()
  );
CREATE POLICY "seasons_insert_admin" ON seasons
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "seasons_update_admin" ON seasons
  FOR UPDATE USING (is_admin());
CREATE POLICY "seasons_delete_admin" ON seasons
  FOR DELETE USING (is_admin());

CREATE POLICY "ui_themes_select_public" ON ui_themes
  FOR SELECT USING (true);
CREATE POLICY "ui_themes_insert_admin" ON ui_themes
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "ui_themes_update_admin" ON ui_themes
  FOR UPDATE USING (is_admin());
CREATE POLICY "ui_themes_delete_admin" ON ui_themes
  FOR DELETE USING (is_admin());

CREATE POLICY "case_files_select_public" ON case_files
  FOR SELECT USING (
    publish_status = 'published' OR is_admin()
  );
CREATE POLICY "case_files_insert_admin" ON case_files
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "case_files_update_admin" ON case_files
  FOR UPDATE USING (is_admin());
CREATE POLICY "case_files_delete_admin" ON case_files
  FOR DELETE USING (is_admin());

CREATE POLICY "characters_select_public" ON characters
  FOR SELECT USING (
    publish_status = 'published' OR is_admin()
  );
CREATE POLICY "characters_insert_admin" ON characters
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "characters_update_admin" ON characters
  FOR UPDATE USING (is_admin());
CREATE POLICY "characters_delete_admin" ON characters
  FOR DELETE USING (is_admin());

CREATE POLICY "documents_select_public" ON documents
  FOR SELECT USING (
    (publish_status = 'published' AND visibility = 'public')
    OR is_admin()
  );
CREATE POLICY "documents_insert_admin" ON documents
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "documents_update_admin" ON documents
  FOR UPDATE USING (is_admin());
CREATE POLICY "documents_delete_admin" ON documents
  FOR DELETE USING (is_admin());

CREATE POLICY "timeline_events_select_public" ON timeline_events
  FOR SELECT USING (
    publish_status = 'published' OR is_admin()
  );
CREATE POLICY "timeline_events_insert_admin" ON timeline_events
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "timeline_events_update_admin" ON timeline_events
  FOR UPDATE USING (is_admin());
CREATE POLICY "timeline_events_delete_admin" ON timeline_events
  FOR DELETE USING (is_admin());

-- ================================================================
-- OPERATIONAL POLICIES: authenticated + admin
-- ================================================================

CREATE POLICY "units_select_public" ON units
  FOR SELECT USING (true);
CREATE POLICY "units_insert_admin" ON units
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "units_update_admin" ON units
  FOR UPDATE USING (is_admin());

CREATE POLICY "ownerships_select_own" ON ownerships
  FOR SELECT USING (
    collector_id = auth.uid() OR is_admin()
  );
CREATE POLICY "ownerships_insert_admin" ON ownerships
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "ownerships_update_own_or_admin" ON ownerships
  FOR UPDATE USING (
    collector_id = auth.uid() OR is_admin()
  );

CREATE POLICY "token_batches_select_admin" ON token_batches
  FOR SELECT USING (is_admin());
CREATE POLICY "token_batches_insert_admin" ON token_batches
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "token_batches_update_admin" ON token_batches
  FOR UPDATE USING (is_admin());

CREATE POLICY "claim_tokens_select_admin" ON claim_tokens
  FOR SELECT USING (is_admin());
CREATE POLICY "claim_tokens_insert_admin" ON claim_tokens
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "claim_tokens_update_admin" ON claim_tokens
  FOR UPDATE USING (is_admin());

CREATE POLICY "transfer_tokens_select_own" ON transfer_tokens
  FOR SELECT USING (
    from_owner_id = auth.uid()
    OR to_collector_id = auth.uid()
    OR is_admin()
  );
CREATE POLICY "transfer_tokens_insert_own" ON transfer_tokens
  FOR INSERT WITH CHECK (
    from_owner_id = auth.uid() OR is_admin()
  );
CREATE POLICY "transfer_tokens_update_own_or_admin" ON transfer_tokens
  FOR UPDATE USING (
    from_owner_id = auth.uid()
    OR to_collector_id = auth.uid()
    OR is_admin()
  );

CREATE POLICY "user_profiles_select_public" ON user_profiles
  FOR SELECT USING (true);
CREATE POLICY "user_profiles_insert_own" ON user_profiles
  FOR INSERT WITH CHECK (id = auth.uid());
CREATE POLICY "user_profiles_update_own" ON user_profiles
  FOR UPDATE USING (id = auth.uid());

CREATE POLICY "season_rewards_select_public" ON season_rewards
  FOR SELECT USING (
    publish_status = 'published' OR is_admin()
  );
CREATE POLICY "season_rewards_insert_admin" ON season_rewards
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "season_rewards_update_admin" ON season_rewards
  FOR UPDATE USING (is_admin());

CREATE POLICY "reward_claims_select_own" ON reward_claims
  FOR SELECT USING (
    collector_id = auth.uid() OR is_admin()
  );
CREATE POLICY "reward_claims_insert_own" ON reward_claims
  FOR INSERT WITH CHECK (
    collector_id = auth.uid() OR is_admin()
  );
CREATE POLICY "reward_claims_update_admin" ON reward_claims
  FOR UPDATE USING (is_admin());

CREATE POLICY "admin_roles_select_admin" ON admin_roles
  FOR SELECT USING (is_admin());
CREATE POLICY "admin_roles_insert_super_admin" ON admin_roles
  FOR INSERT WITH CHECK (
    EXISTS (
      SELECT 1 FROM admin_roles
      WHERE user_id = auth.uid() AND role = 'super_admin'
    )
  );

-- ================================================================
-- MEDIA + SYSTEM POLICIES: admin-only write
-- ================================================================

CREATE POLICY "media_assets_select_public" ON media_assets
  FOR SELECT USING (true);
CREATE POLICY "media_assets_insert_admin" ON media_assets
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "media_assets_update_admin" ON media_assets
  FOR UPDATE USING (is_admin());
CREATE POLICY "media_assets_delete_admin" ON media_assets
  FOR DELETE USING (is_admin());

CREATE POLICY "attachments_select_public" ON attachments
  FOR SELECT USING (true);
CREATE POLICY "attachments_insert_admin" ON attachments
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "attachments_delete_admin" ON attachments
  FOR DELETE USING (is_admin());

CREATE POLICY "activity_logs_select_admin" ON activity_logs
  FOR SELECT USING (is_admin());
CREATE POLICY "activity_logs_insert_authenticated" ON activity_logs
  FOR INSERT WITH CHECK (
    auth.uid() IS NOT NULL OR is_admin()
  );

CREATE POLICY "domain_events_select_admin" ON domain_events
  FOR SELECT USING (is_admin());
CREATE POLICY "domain_events_insert_admin" ON domain_events
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "domain_events_update_admin" ON domain_events
  FOR UPDATE USING (is_admin());

CREATE POLICY "system_settings_select_admin" ON system_settings
  FOR SELECT USING (is_admin());
CREATE POLICY "system_settings_insert_admin" ON system_settings
  FOR INSERT WITH CHECK (is_admin());
CREATE POLICY "system_settings_update_admin" ON system_settings
  FOR UPDATE USING (is_admin());
CREATE POLICY "system_settings_delete_admin" ON system_settings
  FOR DELETE USING (is_admin());
