-- ============================================================
-- SEED DATA
-- Initial data for Season 1.
-- Run order: 0010 (requires all previous migrations)
--
-- NOTE: Tokens (claim_tokens, transfer_tokens) use auth.uid()
-- for ownership. Seeds here create the structure; actual users
-- come via Supabase Auth signup.
-- ============================================================

-- ---- SEASON 1 ----
INSERT INTO seasons (id, slug, name, subtitle, status, year, unit_total, description)
VALUES (
  'a0000000-0000-0000-0000-000000000001',
  'season-1',
  'Season 1',
  'First Contact',
  'active',
  2025,
  200,
  'The first wave of signals emerged from The Static. Four case files. Four fragments of something larger. Collectors stepped forward.'
);

-- ---- 4 CASE FILES ----
INSERT INTO case_files (id, season_id, slug, case_code, title, subtitle, description, threat_level, lore_status, publish_status, unit_total, sort_order)
VALUES
  (
    'b0000000-0000-0000-0000-000000000001',
    'a0000000-0000-0000-0000-000000000001',
    'no-signal',
    'NS',
    'No Signal',
    'The Broadcast That Never Came',
    'Operator Mira was the first to notice the silence. A routine diagnostic became the beginning of everything.',
    'medium',
    'active',
    'published',
    50,
    1
  ),
  (
    'b0000000-0000-0000-0000-000000000002',
    'a0000000-0000-0000-0000-000000000001',
    'time-out',
    'TO',
    'Time Out',
    'No Response',
    'Operator 44-B detected a temporal anomaly. The system clock drifted by 0.0003 seconds. Enough to matter.',
    'high',
    'active',
    'published',
    50,
    2
  ),
  (
    'b0000000-0000-0000-0000-000000000003',
    'a0000000-0000-0000-0000-000000000001',
    'memory-full',
    'MF',
    'Memory Full',
    'Storage Critical',
    'The Bridge Node began retaining data it should have discarded. Fragments of The Static embedded in its memory banks.',
    'critical',
    'active',
    'published',
    50,
    3
  ),
  (
    'b0000000-0000-0000-0000-000000000004',
    'a0000000-0000-0000-0000-000000000001',
    'disconnected',
    'DC',
    'Disconnected',
    'Link Broken',
    'Technician severed the connection. But the data had already crossed. The Wire remembers.',
    'high',
    'active',
    'published',
    50,
    4
  );

-- ---- 4 UI THEMES ----
INSERT INTO ui_themes (case_file_id, signal_color, signal_behavior, config)
VALUES
  (
    'b0000000-0000-0000-0000-000000000001',
    '#FF4444',
    'pulse',
    '{"glitch_intensity": 0.3, "scanline_opacity": 0.1, "crt_enabled": true}'
  ),
  (
    'b0000000-0000-0000-0000-000000000002',
    '#FFAA00',
    'flicker',
    '{"glitch_intensity": 0.6, "scanline_opacity": 0.2, "crt_enabled": true}'
  ),
  (
    'b0000000-0000-0000-0000-000000000003',
    '#FF00FF',
    'static',
    '{"glitch_intensity": 0.9, "scanline_opacity": 0.4, "crt_enabled": true}'
  ),
  (
    'b0000000-0000-0000-0000-000000000004',
    '#00FFCC',
    'dead',
    '{"glitch_intensity": 1.0, "scanline_opacity": 0.6, "crt_enabled": true}'
  );

-- ---- 4 CHARACTERS ----
INSERT INTO characters (id, case_file_id, slug, name, role, lore_status, publish_status, description, sort_order)
VALUES
  (
    'c0000000-0000-0000-0000-000000000001',
    'b0000000-0000-0000-0000-000000000001',
    'mira',
    'Mira',
    'Operator',
    'active',
    'published',
    'First operator to detect the silence. Maintains the old relay stations. Last known transmission: routine.',
    1
  ),
  (
    'c0000000-0000-0000-0000-000000000002',
    'b0000000-0000-0000-0000-000000000002',
    'operator-44b',
    'Operator 44-B',
    'AI Operator',
    'active',
    'published',
    'Synthetic operator stationed at the temporal relay. The first to notice the drift.',
    2
  ),
  (
    'c0000000-0000-0000-0000-000000000003',
    'b0000000-0000-0000-0000-000000000003',
    'bridge-node',
    'Bridge Node',
    'Network Relay',
    'active',
    'published',
    'Central relay between sectors. Began retaining fragments of The Static against protocol.',
    3
  ),
  (
    'c0000000-0000-0000-0000-000000000004',
    'b0000000-0000-0000-0000-000000000004',
    'technician',
    'Technician',
    'Infrastructure',
    'active',
    'published',
    'Severed the link between The Wire and the outer nodes. The last human intervention.',
    4
  );

-- ---- TIMELINE EVENTS ----
INSERT INTO timeline_events (case_file_id, slug, title, description, event_at, publish_status, sort_order)
VALUES
  (
    'b0000000-0000-0000-0000-000000000001',
    'first-silence',
    'The First Silence',
    'Mira initiates a routine diagnostic. The expected echo never arrives.',
    '2025-01-15T08:00:00Z',
    'published',
    1
  ),
  (
    'b0000000-0000-0000-0000-000000000002',
    'the-drift',
    'The Drift',
    'Operator 44-B detects a 0.0003s temporal anomaly in the relay clock.',
    '2025-02-20T14:30:00Z',
    'published',
    2
  ),
  (
    'b0000000-0000-0000-0000-000000000003',
    'static-infection',
    'Static Infection',
    'Bridge Node begins retaining data that should have been discarded. Fragments of The Static found in memory banks.',
    '2025-03-10T22:15:00Z',
    'published',
    3
  ),
  (
    'b0000000-0000-0000-0000-000000000004',
    'the-severance',
    'The Severance',
    'Technician disconnects the outer relay nodes. The link is broken. The data has already crossed.',
    '2025-04-05T03:45:00Z',
    'published',
    4
  );

-- ---- 200 UNITS (50 per case file) ----
-- No Signal: UN-NS-001 to UN-NS-050
INSERT INTO units (case_file_id, unit_number, status, variant)
SELECT
  'b0000000-0000-0000-0000-000000000001',
  gs,
  'unclaimed',
  CASE
    WHEN gs % 10 = 0 THEN 'glitch'::unit_variant
    WHEN gs % 25 = 0 THEN 'corrupted'::unit_variant
    WHEN gs = 1 THEN 'pristine'::unit_variant
    ELSE 'standard'::unit_variant
  END
FROM generate_series(1, 50) AS gs;

-- Time Out: UN-TO-001 to UN-TO-050
INSERT INTO units (case_file_id, unit_number, status, variant)
SELECT
  'b0000000-0000-0000-0000-000000000002',
  gs,
  'unclaimed',
  CASE
    WHEN gs % 10 = 0 THEN 'glitch'::unit_variant
    WHEN gs % 25 = 0 THEN 'corrupted'::unit_variant
    WHEN gs = 1 THEN 'pristine'::unit_variant
    ELSE 'standard'::unit_variant
  END
FROM generate_series(1, 50) AS gs;

-- Memory Full: UN-MF-001 to UN-MF-050
INSERT INTO units (case_file_id, unit_number, status, variant)
SELECT
  'b0000000-0000-0000-0000-000000000003',
  gs,
  'unclaimed',
  CASE
    WHEN gs % 10 = 0 THEN 'glitch'::unit_variant
    WHEN gs % 25 = 0 THEN 'corrupted'::unit_variant
    WHEN gs = 1 THEN 'pristine'::unit_variant
    ELSE 'standard'::unit_variant
  END
FROM generate_series(1, 50) AS gs;

-- Disconnected: UN-DC-001 to UN-DC-050
INSERT INTO units (case_file_id, unit_number, status, variant)
SELECT
  'b0000000-0000-0000-0000-000000000004',
  gs,
  'unclaimed',
  CASE
    WHEN gs % 10 = 0 THEN 'glitch'::unit_variant
    WHEN gs % 25 = 0 THEN 'corrupted'::unit_variant
    WHEN gs = 1 THEN 'pristine'::unit_variant
    ELSE 'standard'::unit_variant
  END
FROM generate_series(1, 50) AS gs;

-- ---- SEASON REWARDS ----
INSERT INTO season_rewards (season_id, slug, name, description, reward_type, threshold, publish_status, config)
VALUES
  (
    'a0000000-0000-0000-0000-000000000001',
    'first-contact',
    'First Contact',
    'Claim your first unit from Season 1.',
    'badge',
    1,
    'published',
    '{"icon": "radio", "rarity": "common"}'
  ),
  (
    'a0000000-0000-0000-0000-000000000001',
    'signal-collector',
    'Signal Collector',
    'Claim 10 units across any case file.',
    'badge',
    10,
    'published',
    '{"icon": "signal", "rarity": "uncommon"}'
  ),
  (
    'a0000000-0000-0000-0000-000000000001',
    'full-spectrum',
    'Full Spectrum',
    'Claim all 4 pristine variant units.',
    'title',
    4,
    'published',
    '{"icon": "spectrum", "rarity": "rare", "variant_filter": "pristine"}'
  ),
  (
    'a0000000-0000-0000-0000-000000000001',
    'static-witness',
    'Static Witness',
    'Claim 50 units from a single case file.',
    'exclusive',
    50,
    'published',
    '{"icon": "eye", "rarity": "legendary", "single_case": true}'
  );

-- ---- SYSTEM SETTINGS ----
INSERT INTO system_settings (key, value, description)
VALUES
  ('season:current', '"season-1"', 'Currently active season slug'),
  ('collector:max_units', '25', 'Maximum units a single collector can own'),
  ('claim:cooldown_hours', '24', 'Hours between claim attempts'),
  ('transfer:enabled', 'true', 'Whether peer-to-peer transfers are enabled'),
  ('theme:default', '"crt"', 'Default UI theme for archive subdomain'),
  ('lore:public_case_files', '["no-signal", "time-out", "memory-full", "disconnected"]', 'Case files publicly visible on timeline');
