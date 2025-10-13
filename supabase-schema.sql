-- ============================================
-- Referron Job Search App - Supabase Schema
-- ============================================
-- Run this script in Supabase SQL Editor (https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/sql)
-- This creates all tables, RLS policies, indexes, and triggers needed for the app

-- ============================================
-- 1. CREATE TABLES
-- ============================================

-- Users table (extends auth.users)
CREATE TABLE IF NOT EXISTS public.users (
  id UUID REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

-- Enable Row Level Security
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Resumes table
CREATE TABLE IF NOT EXISTS public.resumes (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  file_name TEXT NOT NULL,
  parsed_text TEXT NOT NULL,
  skills TEXT[] DEFAULT '{}',
  uploaded_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

ALTER TABLE public.resumes ENABLE ROW LEVEL SECURITY;

-- Job Descriptions table
CREATE TABLE IF NOT EXISTS public.job_descriptions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  company TEXT NOT NULL,
  jd_text TEXT NOT NULL,
  extracted_skills JSONB DEFAULT '[]'::jsonb NOT NULL,
  status TEXT NOT NULL DEFAULT 'wishlist' CHECK (status IN ('wishlist', 'applied', 'interview', 'offer', 'rejected')),
  applied_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

ALTER TABLE public.job_descriptions ENABLE ROW LEVEL SECURITY;

-- Applications table
CREATE TABLE IF NOT EXISTS public.applications (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  job_id UUID REFERENCES public.job_descriptions(id) ON DELETE CASCADE NOT NULL,
  resume_id UUID REFERENCES public.resumes(id) ON DELETE SET NULL,
  tailored_cv TEXT,
  cover_letter TEXT,
  status TEXT NOT NULL DEFAULT 'wishlist' CHECK (status IN ('wishlist', 'applied', 'interview', 'offer', 'rejected')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

ALTER TABLE public.applications ENABLE ROW LEVEL SECURITY;

-- Contacts table (Phase 2 - Referrals)
CREATE TABLE IF NOT EXISTS public.contacts (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.users(id) ON DELETE CASCADE NOT NULL,
  name TEXT NOT NULL,
  email TEXT,
  title TEXT,
  company TEXT,
  source TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW() NOT NULL
);

ALTER TABLE public.contacts ENABLE ROW LEVEL SECURITY;

-- ============================================
-- 2. CREATE INDEXES FOR PERFORMANCE
-- ============================================

-- Indexes on foreign keys for faster joins
CREATE INDEX IF NOT EXISTS idx_resumes_user_id ON public.resumes(user_id);
CREATE INDEX IF NOT EXISTS idx_job_descriptions_user_id ON public.job_descriptions(user_id);
CREATE INDEX IF NOT EXISTS idx_applications_job_id ON public.applications(job_id);
CREATE INDEX IF NOT EXISTS idx_applications_resume_id ON public.applications(resume_id);
CREATE INDEX IF NOT EXISTS idx_contacts_user_id ON public.contacts(user_id);

-- Index on job status for kanban filtering
CREATE INDEX IF NOT EXISTS idx_job_descriptions_status ON public.job_descriptions(status);

-- Index on updated_at for sorting (most recent first)
CREATE INDEX IF NOT EXISTS idx_job_descriptions_updated_at ON public.job_descriptions(updated_at DESC);

-- Composite index for user-specific queries
CREATE INDEX IF NOT EXISTS idx_job_descriptions_user_status ON public.job_descriptions(user_id, status);

-- ============================================
-- 3. CREATE FUNCTIONS & TRIGGERS
-- ============================================

-- Function to automatically update updated_at timestamp
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Triggers to auto-update updated_at on row modifications
CREATE TRIGGER set_updated_at_job_descriptions
  BEFORE UPDATE ON public.job_descriptions
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

CREATE TRIGGER set_updated_at_applications
  BEFORE UPDATE ON public.applications
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- Function to create user profile on signup
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.users (id, email, name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'name', 'User')
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to auto-create user profile when auth user signs up
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();

-- ============================================
-- 4. ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================

-- USERS TABLE POLICIES
-- Users can view their own profile
CREATE POLICY "Users can view own profile"
  ON public.users
  FOR SELECT
  USING (auth.uid() = id);

-- Users can insert their own profile
CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- Users can update their own profile
CREATE POLICY "Users can update own profile"
  ON public.users
  FOR UPDATE
  USING (auth.uid() = id);

-- RESUMES TABLE POLICIES
-- Users can view their own resumes
CREATE POLICY "Users can view own resumes"
  ON public.resumes
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own resumes
CREATE POLICY "Users can insert own resumes"
  ON public.resumes
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own resumes
CREATE POLICY "Users can update own resumes"
  ON public.resumes
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own resumes
CREATE POLICY "Users can delete own resumes"
  ON public.resumes
  FOR DELETE
  USING (auth.uid() = user_id);

-- JOB DESCRIPTIONS TABLE POLICIES
-- Users can view their own job descriptions
CREATE POLICY "Users can view own jobs"
  ON public.job_descriptions
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own job descriptions
CREATE POLICY "Users can insert own jobs"
  ON public.job_descriptions
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own job descriptions
CREATE POLICY "Users can update own jobs"
  ON public.job_descriptions
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own job descriptions
CREATE POLICY "Users can delete own jobs"
  ON public.job_descriptions
  FOR DELETE
  USING (auth.uid() = user_id);

-- APPLICATIONS TABLE POLICIES
-- Users can view applications for their own jobs
CREATE POLICY "Users can view own applications"
  ON public.applications
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.job_descriptions
      WHERE job_descriptions.id = applications.job_id
      AND job_descriptions.user_id = auth.uid()
    )
  );

-- Users can insert applications for their own jobs
CREATE POLICY "Users can insert own applications"
  ON public.applications
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.job_descriptions
      WHERE job_descriptions.id = job_id
      AND job_descriptions.user_id = auth.uid()
    )
  );

-- Users can update their own applications
CREATE POLICY "Users can update own applications"
  ON public.applications
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.job_descriptions
      WHERE job_descriptions.id = applications.job_id
      AND job_descriptions.user_id = auth.uid()
    )
  );

-- Users can delete their own applications
CREATE POLICY "Users can delete own applications"
  ON public.applications
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.job_descriptions
      WHERE job_descriptions.id = applications.job_id
      AND job_descriptions.user_id = auth.uid()
    )
  );

-- CONTACTS TABLE POLICIES
-- Users can view their own contacts
CREATE POLICY "Users can view own contacts"
  ON public.contacts
  FOR SELECT
  USING (auth.uid() = user_id);

-- Users can insert their own contacts
CREATE POLICY "Users can insert own contacts"
  ON public.contacts
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Users can update their own contacts
CREATE POLICY "Users can update own contacts"
  ON public.contacts
  FOR UPDATE
  USING (auth.uid() = user_id);

-- Users can delete their own contacts
CREATE POLICY "Users can delete own contacts"
  ON public.contacts
  FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- 5. GRANT PERMISSIONS
-- ============================================

-- Grant necessary permissions to authenticated users
GRANT USAGE ON SCHEMA public TO authenticated;
GRANT ALL ON public.users TO authenticated;
GRANT ALL ON public.resumes TO authenticated;
GRANT ALL ON public.job_descriptions TO authenticated;
GRANT ALL ON public.applications TO authenticated;
GRANT ALL ON public.contacts TO authenticated;

-- ============================================
-- SCHEMA CREATION COMPLETE
-- ============================================

-- Verify tables were created
SELECT 
  schemaname,
  tablename,
  tableowner
FROM pg_tables
WHERE schemaname = 'public'
AND tablename IN ('users', 'resumes', 'job_descriptions', 'applications', 'contacts')
ORDER BY tablename;
