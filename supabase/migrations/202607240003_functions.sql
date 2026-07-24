-- ============================================================
-- 0003: Functions
-- Reusable PostgreSQL functions (generators, utilities).
-- ============================================================

-- ---- updated_at trigger function ----
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ---- Generate archive_number (trigger function) ----
-- Format: AR-{YY}-{CC}-{NNNN}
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

-- ---- Generate collector_code (trigger function) ----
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

-- ---- Generate batch_code (trigger function) ----
-- Format: BATCH-{YYYYMMDD}-{NNN}
CREATE OR REPLACE FUNCTION generate_batch_code()
RETURNS TRIGGER AS $$
DECLARE
  v_date_prefix TEXT;
  v_next_seq    INTEGER;
BEGIN
  v_date_prefix := 'BATCH-' || TO_CHAR(now(), 'YYYYMMDD') || '-';

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(batch_code FROM '(\d+)$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM token_batches
  WHERE batch_code LIKE v_date_prefix || '%';

  NEW.batch_code := v_date_prefix || LPAD(v_next_seq::TEXT, 3, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ---- Generate token_code (trigger function) ----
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

-- ---- Generate transfer token code (trigger function) ----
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

-- ---- Generate event_code (trigger function) ----
-- Format: EV-{YYYYMMDD}-{NNN}
CREATE OR REPLACE FUNCTION generate_event_code()
RETURNS TRIGGER AS $$
DECLARE
  v_date_prefix TEXT;
  v_next_seq    INTEGER;
BEGIN
  v_date_prefix := 'EV-' || TO_CHAR(COALESCE(NEW.event_at, now()), 'YYYYMMDD') || '-';

  SELECT COALESCE(MAX(
    CAST(SUBSTRING(event_code FROM '(\d+)$') AS INTEGER)
  ), 0) + 1
  INTO v_next_seq
  FROM timeline_events
  WHERE event_code LIKE v_date_prefix || '%';

  NEW.event_code := v_date_prefix || LPAD(v_next_seq::TEXT, 3, '0');

  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ---- is_admin helper ----
CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM admin_roles
    WHERE user_id = auth.uid()
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;

-- ---- document tsvector update ----
CREATE OR REPLACE FUNCTION documents_tsvector_update()
RETURNS TRIGGER AS $$
BEGIN
  NEW.content_tsvector :=
    setweight(to_tsvector('english', COALESCE(NEW.title, '')), 'A') ||
    setweight(to_tsvector('english', COALESCE(NEW.body, '')), 'B');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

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
