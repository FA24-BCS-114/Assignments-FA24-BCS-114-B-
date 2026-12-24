-- =============================================================================
-- VeritasReg 114 — Supabase PostgreSQL Schema
-- Student: Harry (FA24-BCS-114)
-- Offline-First Student Management System with Conflict-Safe Sync & Tombstones
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.students (
  id UUID PRIMARY KEY,
  name TEXT NOT NULL,
  roll_number TEXT NOT NULL,
  registration_number TEXT NOT NULL,
  email TEXT NOT NULL,
  phone TEXT NOT NULL,
  department TEXT NOT NULL,
  semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
  address TEXT,
  gender TEXT,
  notes TEXT,
  version INTEGER NOT NULL DEFAULT 1 CHECK (version >= 1),
  created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc', now()),
  deleted_at TIMESTAMPTZ NULL
);

-- Partial unique indexes enforce case-insensitive uniqueness ONLY for active
-- (non-deleted) records so soft-deleted tombstones never block re-enrollment.
CREATE UNIQUE INDEX IF NOT EXISTS idx_students_active_roll_number_unique
  ON public.students (LOWER(roll_number))
  WHERE deleted_at IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_students_active_registration_number_unique
  ON public.students (LOWER(registration_number))
  WHERE deleted_at IS NULL;

-- Performance indexes for sorting, filtering, and delta synchronization.
CREATE INDEX IF NOT EXISTS idx_students_updated_at
  ON public.students (updated_at DESC);

CREATE INDEX IF NOT EXISTS idx_students_department_semester
  ON public.students (department, semester)
  WHERE deleted_at IS NULL;

-- Automatically preserves client UTC updated_at when explicitly sent,
-- or stamps current UTC timestamp on direct server-side updates.
CREATE OR REPLACE FUNCTION public.set_students_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.updated_at IS NULL THEN
    NEW.updated_at := timezone('utc', now());
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_students_updated_at ON public.students;
CREATE TRIGGER trg_students_updated_at
  BEFORE INSERT OR UPDATE ON public.students
  FOR EACH ROW
  EXECUTE FUNCTION public.set_students_updated_at();

-- Enable Row Level Security (RLS)
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;

-- Policies for public anon / authenticated academic lab testing.
-- In production institutional deployments, restrict these policies to
-- authenticated registrar roles using auth.jwt().
DROP POLICY IF EXISTS "Allow read access to students" ON public.students;
CREATE POLICY "Allow read access to students"
  ON public.students
  FOR SELECT
  TO anon, authenticated
  USING (true);

DROP POLICY IF EXISTS "Allow insert access to students" ON public.students;
CREATE POLICY "Allow insert access to students"
  ON public.students
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow update access to students" ON public.students;
CREATE POLICY "Allow update access to students"
  ON public.students
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow delete access to students" ON public.students;
CREATE POLICY "Allow delete access to students"
  ON public.students
  FOR DELETE
  TO anon, authenticated
  USING (true);
