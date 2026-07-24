-- ============================================================
-- SEED DATA — Minimal for development
-- Re-runnable with: supabase db reset
-- ============================================================

-- ---- Season 1 ----
INSERT INTO seasons (id, slug, name, subtitle, status, year, unit_total, description)
VALUES (
  'a0000000-0000-0000-0000-000000000001',
  'season-1',
  'Season 1',
  'First Contact',
  'active',
  2025,
  200,
  'The first wave of signals emerged from The Static. Four case files. Four fragments of something larger.'
) ON CONFLICT (id) DO NOTHING;

-- ---- 1 Case File ----
INSERT INTO case_files (id, season_id, slug, case_code, title, subtitle, description, threat_level, lore_status, publish_status, unit_total, sort_order)
VALUES (
  'b0000000-0000-0000-0000-000000000001',
  'a0000000-0000-0000-0000-000000000001',
  'no-signal',
  'NS',
  'No Signal',
  'The Broadcast That Never Came',
  'Operator Mira was the first to notice the silence.',
  'medium',
  'active',
  'published',
  50,
  1
) ON CONFLICT (id) DO NOTHING;

-- ---- 1 UI Theme ----
INSERT INTO ui_themes (case_file_id, signal_color, signal_behavior, config)
VALUES (
  'b0000000-0000-0000-0000-000000000001',
  '#FF4444',
  'pulse',
  '{"glitch_intensity": 0.3, "scanline_opacity": 0.1, "crt_enabled": true}'
) ON CONFLICT (case_file_id) DO NOTHING;

-- ---- 1 Character ----
INSERT INTO characters (id, case_file_id, slug, name, role, lore_status, publish_status, description, sort_order)
VALUES (
  'c0000000-0000-0000-0000-000000000001',
  'b0000000-0000-0000-0000-000000000001',
  'mira',
  'Mira',
  'Operator',
  'active',
  'published',
  'First operator to detect the silence.',
  1
) ON CONFLICT (id) DO NOTHING;

-- ---- A few Units for testing ----
INSERT INTO units (case_file_id, unit_number, status, variant)
SELECT
  'b0000000-0000-0000-0000-000000000001',
  gs,
  'unclaimed',
  CASE WHEN gs = 1 THEN 'pristine'::unit_variant ELSE 'standard'::unit_variant END
FROM generate_series(1, 10) AS gs
ON CONFLICT (case_file_id, unit_number) DO NOTHING;

-- ---- System Settings ----
INSERT INTO system_settings (key, value, description)
VALUES
  ('season:current', '"season-1"', 'Currently active season slug'),
  ('collector:max_units', '25', 'Maximum units a single collector can own'),
  ('claim:cooldown_hours', '24', 'Hours between claim attempts'),
  ('transfer:enabled', 'true', 'Whether peer-to-peer transfers are enabled'),
  ('theme:default', '"crt"', 'Default UI theme for archive subdomain')
ON CONFLICT (key) DO NOTHING;
