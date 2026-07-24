-- ============================================================
-- FUNCTIONS
-- Reusable PostgreSQL functions (generators, utilities).
-- Run order: 0006
-- ============================================================

-- ---- updated_at trigger function ----
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION update_updated_at() IS 'Generic updated_at trigger. Applied to all tables with updated_at column.';

-- ---- Generate archive_number (trigger function) ----
-- Format: AR-{season_number}-{case_code}-{sequence}
-- Example: AR-25-NS-0001
CREATE OR REPLACE FUNCTION generate_archive_number()
RETURNS TRIGGER AS $$
DECLARE
  v_season_year SMALLINT;
  v_case_code   TEXT;
  v_next_seq    INTEGER;
BEGIN
  SELECT
    s.year % 100,
    cf.case_code
  INTO v_season_year, v_case_code
  FROM case_files cf
  JOIN seasons s ON s.id = cf.season_id
  WHERE cf.id = NEW.case_file_id;

  IF v_case_code IS NULL THEN
    RAISE EXCEPTION 'case_file_id % not found', NEW.case_file_id;
  END IF;

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(d.archive_number FROM '\d+$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM documents d
  WHERE d.case_file_id = NEW.case_file_id;

  NEW.archive_number := 'AR-' || v_season_year || '-' || v_case_code || '-' || LPAD(v_next_seq::TEXT, 4, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_archive_number() IS 'Trigger function: auto-generates archive_number on documents insert. Format: AR-YY-CC-NNNN.';

-- ---- Generate collector_code ----
-- Format: BBF-{6-digit zero-padded}
-- Example: BBF-000001
CREATE OR REPLACE FUNCTION generate_collector_code()
RETURNS TRIGGER AS $$
DECLARE
  v_next_seq INTEGER;
BEGIN
  SELECT COALESCE(MAX(
    CAST(SUBSTRING(UPPER(collector_code) FROM '\d+$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM user_profiles;

  NEW.collector_code := 'BBF-' || LPAD(v_next_seq::TEXT, 6, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_collector_code() IS 'Auto-generates collector_code on user_profiles insert.';

-- ---- Generate batch_code ----
-- Format: BATCH-{YYYYMMDD}-{sequence}
CREATE OR REPLACE FUNCTION generate_batch_code()
RETURNS TRIGGER AS $$
DECLARE
  v_date_prefix TEXT;
  v_next_seq    INTEGER;
BEGIN
  v_date_prefix := 'BATCH-' || TO_CHAR(now(), 'YYYYMMDD') || '-';

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(tb.batch_code FROM '(\d+)$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM token_batches tb
  WHERE tb.batch_code LIKE v_date_prefix || '%';

  NEW.batch_code := v_date_prefix || LPAD(v_next_seq::TEXT, 3, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_batch_code() IS 'Auto-generates batch_code on token_batches insert.';

-- ---- Generate token_code ----
-- Format: TOKEN-{12-char random hex}
CREATE OR REPLACE FUNCTION generate_token_code()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.token_code IS NULL OR NEW.token_code = '' THEN
    NEW.token_code := 'TOKEN-' || UPPER(encode(gen_random_bytes(6), 'hex'));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_token_code() IS 'Auto-generates random token_code if empty.';

-- ---- Generate transfer token code ----
-- Format: XFER-{8-char random hex}
CREATE OR REPLACE FUNCTION generate_transfer_code()
RETURNS TRIGGER AS $$
BEGIN
  IF NEW.token_code IS NULL OR NEW.token_code = '' THEN
    NEW.token_code := 'XFER-' || UPPER(encode(gen_random_bytes(4), 'hex'));
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_transfer_code() IS 'Auto-generates transfer token code.';

-- ---- Generate event_code for timeline ----
-- Format: EV-{YYYYMMDD}-{sequence}
CREATE OR REPLACE FUNCTION generate_event_code()
RETURNS TRIGGER AS $$
DECLARE
  v_date_prefix TEXT;
  v_next_seq    INTEGER;
BEGIN
  v_date_prefix := 'EV-' || TO_CHAR(COALESCE(NEW.event_at, now()), 'YYYYMMDD') || '-';

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(te.event_code FROM '(\d+)$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM timeline_events te
  WHERE te.event_code LIKE v_date_prefix || '%';

  NEW.event_code := v_date_prefix || LPAD(v_next_seq::TEXT, 3, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

COMMENT ON FUNCTION generate_event_code() IS 'Auto-generates event_code on timeline_events insert.';
