# Supabase Backend Setup Guide

## ✅ What Has Been Created

### 1. Database Schema (`supabase-schema.sql`)
A complete SQL migration script that creates:
- **5 tables**: users, resumes, job_descriptions, applications, contacts
- **Row Level Security (RLS)** policies for all tables
- **Indexes** for optimal query performance
- **Triggers** for auto-updating timestamps
- **Auto-profile creation** on user signup

### 2. Supabase Client (`src/api/supabase.ts`)
- Configured Supabase JavaScript client
- AsyncStorage integration for session persistence
- TypeScript database type definitions
- Auto-refresh token handling

### 3. Environment Variables (`.env`)
- ✅ `EXPO_PUBLIC_SUPABASE_URL` configured
- ✅ `EXPO_PUBLIC_SUPABASE_ANON_KEY` configured

### 4. Dependencies Installed
- ✅ `@supabase/supabase-js` (v2.58.0)
- ✅ `react-native-url-polyfill` (v3.0.0)
- ✅ `expo-secure-store` (already installed)

---

## 🚀 Next Steps to Complete Setup

### Step 1: Run the SQL Migration

1. **Open Supabase SQL Editor**
   - Go to: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/sql
   - Or navigate: Dashboard → SQL Editor → "New query"

2. **Copy and Paste the Schema**
   - Open the file: `/home/user/workspace/supabase-schema.sql`
   - Copy the entire contents
   - Paste into the SQL Editor

3. **Execute the Script**
   - Click "Run" button (or press Cmd/Ctrl + Enter)
   - Wait for "Success" message
   - Verify no errors in the output

4. **Verify Tables Created**
   - Navigate to: Dashboard → Table Editor
   - You should see 5 new tables:
     - `users`
     - `resumes`
     - `job_descriptions`
     - `applications`
     - `contacts`

### Step 2: Verify RLS Policies

1. **Check RLS is Enabled**
   - Go to: Dashboard → Authentication → Policies
   - Verify each table shows RLS enabled (green shield icon)
   - Each table should have 4 policies (SELECT, INSERT, UPDATE, DELETE)

2. **Test Policies (Optional)**
   - Go to: Dashboard → SQL Editor
   - Run test queries to verify users can only access their own data:
   ```sql
   -- This should work (viewing own data)
   SELECT * FROM resumes WHERE user_id = auth.uid();
   
   -- This should return empty (can't view others' data)
   SELECT * FROM resumes WHERE user_id != auth.uid();
   ```

### Step 3: Configure Auth Settings (Optional)

1. **Email Confirmations**
   - Go to: Dashboard → Authentication → Email Templates
   - Customize signup confirmation email (optional)
   - For MVP, you can disable email confirmation:
     - Go to: Authentication → Settings
     - Disable "Confirm email" toggle

2. **Password Policy**
   - Go to: Dashboard → Authentication → Settings
   - Set minimum password length (default: 6 characters)
   - Consider requiring special characters for production

---

## 📊 Database Schema Overview

### Tables Structure

```
users (extends auth.users)
├── id (uuid, primary key)
├── email (text)
├── name (text)
└── created_at (timestamp)

resumes
├── id (uuid, primary key)
├── user_id (uuid, foreign key → users.id)
├── file_name (text)
├── parsed_text (text)
├── skills (text[])
└── uploaded_at (timestamp)

job_descriptions
├── id (uuid, primary key)
├── user_id (uuid, foreign key → users.id)
├── title (text)
├── company (text)
├── jd_text (text)
├── extracted_skills (jsonb)
├── status (enum: wishlist|applied|interview|offer|rejected)
├── applied_at (timestamp, nullable)
├── created_at (timestamp)
└── updated_at (timestamp)

applications
├── id (uuid, primary key)
├── job_id (uuid, foreign key → job_descriptions.id)
├── resume_id (uuid, foreign key → resumes.id)
├── tailored_cv (text, nullable)
├── cover_letter (text, nullable)
├── status (enum)
├── created_at (timestamp)
└── updated_at (timestamp)

contacts
├── id (uuid, primary key)
├── user_id (uuid, foreign key → users.id)
├── name (text)
├── email (text, nullable)
├── title (text, nullable)
├── company (text, nullable)
├── source (text, nullable)
├── notes (text, nullable)
└── created_at (timestamp)
```

### Key Features

✅ **Row Level Security (RLS)**: Users can only access their own data  
✅ **Cascade Deletes**: Deleting a user removes all their data  
✅ **Auto-timestamps**: `updated_at` automatically updates on changes  
✅ **Auto-profile**: User profile created automatically on signup  
✅ **Optimized Indexes**: Fast queries for kanban board and filtering  

---

## 🧪 Testing the Setup

### Test 1: Create a Test User

```sql
-- In Supabase SQL Editor
-- This simulates what happens when a user signs up via the app

-- 1. Insert auth user (normally done by Supabase Auth)
INSERT INTO auth.users (id, email, raw_user_meta_data)
VALUES (
  gen_random_uuid(),
  'test@example.com',
  '{"name": "Test User"}'::jsonb
);

-- 2. Verify user profile was auto-created
SELECT * FROM public.users WHERE email = 'test@example.com';
```

### Test 2: Test RLS Policies

```sql
-- Set session user (simulates authenticated user)
SET request.jwt.claim.sub = '<user-id-from-step-1>';

-- Try to insert resume (should work for own user_id)
INSERT INTO public.resumes (user_id, file_name, parsed_text)
VALUES (
  auth.uid(),
  'my-resume.txt',
  'Sample resume text'
);

-- Verify can read own resume
SELECT * FROM public.resumes WHERE user_id = auth.uid();
```

### Test 3: Verify Triggers Work

```sql
-- Insert a job
INSERT INTO public.job_descriptions (user_id, title, company, jd_text, status)
VALUES (
  auth.uid(),
  'Software Engineer',
  'Test Company',
  'Job description text',
  'wishlist'
);

-- Update the job
UPDATE public.job_descriptions
SET status = 'applied'
WHERE user_id = auth.uid();

-- Verify updated_at changed automatically
SELECT title, created_at, updated_at 
FROM public.job_descriptions 
WHERE user_id = auth.uid();
```

---

## 🔐 Security Checklist

- ✅ **RLS Enabled**: All tables have Row Level Security enabled
- ✅ **User Isolation**: Policies ensure users can only access their own data
- ✅ **Anon Key Used**: Using public anon key (safe for client-side)
- ✅ **Service Key Protected**: Service role key NOT added to .env (correct)
- ✅ **Cascade Deletes**: User deletion removes all related data
- ✅ **Auth Storage**: Session tokens stored in AsyncStorage (secure on mobile)

---

## 📝 Environment Variables

Your `.env` file now contains:

```bash
# Supabase Configuration
EXPO_PUBLIC_SUPABASE_URL=https://hxqucidvcbrwiuksgghr.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

⚠️ **Note**: The anon key is safe to expose in client-side code. RLS policies protect your data.

---

## 🔄 Next Implementation Steps

After completing the setup above, the next phase involves:

1. **Update Auth Store** (`src/state/authStore.ts`)
   - Replace mock auth with Supabase Auth
   - Implement `signUp()`, `signIn()`, `signOut()`
   - Add auth state listener

2. **Create Service Layer** (`src/api/supabase-services.ts`)
   - CRUD functions for resumes, jobs, applications
   - Error handling and retry logic
   - Type-safe database operations

3. **Update Zustand Stores**
   - Replace AsyncStorage with Supabase calls
   - Implement optimistic updates
   - Add loading and error states

4. **Update UI Components**
   - Add loading skeletons
   - Show sync status indicators
   - Handle error states gracefully

---

## 🐛 Troubleshooting

### Issue: "Failed to connect to Supabase"
**Solution**: Verify URL and anon key in `.env` are correct. Restart Metro bundler.

### Issue: "Row Level Security Policy violation"
**Solution**: Ensure user is authenticated (`auth.uid()` is not null). Check RLS policies are created correctly.

### Issue: "Column does not exist"
**Solution**: Verify SQL schema was executed successfully. Check for typos in column names.

### Issue: "Foreign key constraint violation"
**Solution**: Ensure parent records exist before inserting child records (e.g., user profile must exist before creating resumes).

---

## 📚 Useful Supabase Dashboard Links

- **SQL Editor**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/sql
- **Table Editor**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/editor
- **Auth Settings**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/auth/users
- **Database Policies**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/auth/policies
- **API Docs**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/api
- **Logs**: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr/logs

---

## ✅ Setup Complete Checklist

- [ ] Run SQL migration in Supabase SQL Editor
- [ ] Verify 5 tables created in Table Editor
- [ ] Verify RLS policies are enabled (green shields)
- [ ] Test creating a user profile (optional)
- [ ] Configure auth email settings (optional)
- [ ] Ready to implement app-side integration

---

**Status**: Database schema and Supabase client are ready. Next step is to run the SQL migration in your Supabase dashboard!
