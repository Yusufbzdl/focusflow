-- FocusFlow Fit — Supabase PostgreSQL Initial Schema & RLS
-- Güvenlik: Tüm kullanıcı tablolarında Row Level Security (RLS) etkindir.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Profiller (Sporcu / Koç / Admin)
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('athlete', 'coach', 'admin')) DEFAULT 'athlete',
  unit TEXT NOT NULL CHECK (unit IN ('kg', 'lb')) DEFAULT 'kg',
  coach_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Özel Egzersizler (Açık kaynak veri setine ek)
CREATE TABLE IF NOT EXISTS public.custom_exercises (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  primary_muscles TEXT[] NOT NULL,
  secondary_muscles TEXT[] NOT NULL DEFAULT '{}',
  equipment TEXT NOT NULL,
  level TEXT NOT NULL CHECK (level IN ('beginner', 'intermediate', 'expert')),
  instructions_tr TEXT[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Antrenman Programları
CREATE TABLE IF NOT EXISTS public.programs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  goal_tr TEXT,
  level TEXT NOT NULL CHECK (level IN ('beginner', 'intermediate', 'expert')),
  days_per_week INT NOT NULL CHECK (days_per_week BETWEEN 1 AND 7),
  structure_json JSONB NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Antrenman Seansları & Set Kayıtları
CREATE TABLE IF NOT EXISTS public.workout_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  athlete_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  program_id UUID REFERENCES public.programs(id) ON DELETE SET NULL,
  day_name TEXT NOT NULL,
  duration_minutes INT NOT NULL DEFAULT 0,
  performed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  notes TEXT,
  exercises_json JSONB NOT NULL DEFAULT '[]'::jsonb
);

-- 5. Haftalık Check-in Kayıtları
CREATE TABLE IF NOT EXISTS public.check_ins (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  athlete_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  weight_kg NUMERIC(5,2) NOT NULL,
  waist_cm NUMERIC(5,2),
  sleep_hours NUMERIC(4,2),
  energy_score INT CHECK (energy_score BETWEEN 1 AND 10),
  stress_score INT CHECK (stress_score BETWEEN 1 AND 10),
  soreness_score INT CHECK (soreness_score BETWEEN 1 AND 10),
  notes TEXT,
  recorded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 6. Form Video İncelemeleri
CREATE TABLE IF NOT EXISTS public.form_video_reviews (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  athlete_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  coach_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  exercise_name TEXT NOT NULL,
  storage_path TEXT NOT NULL,
  weight_kg NUMERIC(6,2),
  reps INT,
  status TEXT NOT NULL CHECK (status IN ('pending', 'reviewed')) DEFAULT 'pending',
  feedback TEXT,
  cue_timestamps JSONB DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 7. Koç - Sporcu Mesajlaşma
CREATE TABLE IF NOT EXISTS public.coach_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  recipient_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  body TEXT NOT NULL,
  attachment_path TEXT,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- İndeksler
CREATE INDEX IF NOT EXISTS idx_sessions_athlete_date ON public.workout_sessions (athlete_id, performed_at DESC);
CREATE INDEX IF NOT EXISTS idx_checkins_athlete_date ON public.check_ins (athlete_id, recorded_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_participants ON public.coach_messages (sender_id, recipient_id, created_at DESC);

-- Row Level Security (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.custom_exercises ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.programs ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workout_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.check_ins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.form_video_reviews ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.coach_messages ENABLE ROW LEVEL SECURITY;

-- Kullanıcı kendi profilini ve koçu bağlı olduğu sporcuyu görebilir
CREATE POLICY "profiles_select_own_or_coach" ON public.profiles
  FOR SELECT USING (auth.uid() = id OR auth.uid() = coach_id);
CREATE POLICY "profiles_update_own" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "custom_exercises_owner" ON public.custom_exercises
  FOR ALL USING (auth.uid() = owner_id) WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "programs_owner_or_coach" ON public.programs
  FOR ALL USING (
    auth.uid() = owner_id
    OR EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = owner_id AND p.coach_id = auth.uid())
  )
  WITH CHECK (auth.uid() = owner_id);

CREATE POLICY "sessions_own_or_coach" ON public.workout_sessions
  FOR ALL USING (
    auth.uid() = athlete_id
    OR EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = athlete_id AND p.coach_id = auth.uid())
  )
  WITH CHECK (auth.uid() = athlete_id);

CREATE POLICY "checkins_own_or_coach" ON public.check_ins
  FOR ALL USING (
    auth.uid() = athlete_id
    OR EXISTS (SELECT 1 FROM public.profiles p WHERE p.id = athlete_id AND p.coach_id = auth.uid())
  )
  WITH CHECK (auth.uid() = athlete_id);

CREATE POLICY "videos_own_or_coach" ON public.form_video_reviews
  FOR ALL USING (auth.uid() = athlete_id OR auth.uid() = coach_id)
  WITH CHECK (auth.uid() = athlete_id OR auth.uid() = coach_id);

CREATE POLICY "messages_participant" ON public.coach_messages
  FOR SELECT USING (auth.uid() = sender_id OR auth.uid() = recipient_id);
CREATE POLICY "messages_send" ON public.coach_messages
  FOR INSERT WITH CHECK (auth.uid() = sender_id);
