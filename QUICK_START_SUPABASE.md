# URGENT FIX: Add Missing RLS Policy for Users Table

## Problem

You're getting this error when trying to sign up:
```
Create profile error: new row violates row-level security policy for table "users"
```

## Root Cause

The `users` table is missing an **INSERT policy**. The schema has SELECT and UPDATE policies, but users can't create their own profile because there's no INSERT policy allowing it.

## Solution: Add INSERT Policy to Supabase

### Step 1: Go to Supabase Dashboard

1. Open your Supabase project: https://supabase.com/dashboard/project/hxqucidvcbrwiuksgghr
2. Navigate to: **SQL Editor** (left sidebar)
3. Click: **New Query**

### Step 2: Run This SQL

Copy and paste this SQL and click **Run**:

```sql
-- Add INSERT policy for users table
CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  WITH CHECK (auth.uid() = id);
```

### Step 3: Verify the Policy

1. Go to: **Database** → **Policies** (left sidebar)
2. Find the `users` table
3. You should now see **3 policies**:
   - ✅ "Users can view own profile" (SELECT)
   - ✅ "Users can update own profile" (UPDATE)
   - ✅ "Users can insert own profile" (INSERT) ← **NEW**

---

## Alternative: Run Complete Schema Fix

If the above doesn't work or you want to ensure everything is correct, run this complete fix:

```sql
-- Drop existing policies (if any conflicts)
DROP POLICY IF EXISTS "Users can view own profile" ON public.users;
DROP POLICY IF EXISTS "Users can update own profile" ON public.users;
DROP POLICY IF EXISTS "Users can insert own profile" ON public.users;

-- Recreate all users table policies
CREATE POLICY "Users can view own profile"
  ON public.users
  FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON public.users
  FOR UPDATE
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  WITH CHECK (auth.uid() = id);
```

---

## After Running the SQL

### Test Signup:
1. **Go back to your app**
2. **Reload** (shake device → Reload)
3. **Tap "Sign Up"**
4. **Enter:**
   - Name: Test User
   - Email: testuser123@gmail.com
   - Password: test123456
   - Confirm: test123456
5. **Tap "Sign Up"**
6. ✅ Should work now!

### What Should Happen:
```
1. User signs up → Auth user created
2. App tries to create profile → RLS allows it (new policy!)
3. Profile created successfully
4. Auto-login to Dashboard
```

---

## Why This Happened

The original `supabase-schema.sql` file was missing the INSERT policy for the users table. This was an oversight in the schema definition.

**The schema had:**
- ✅ SELECT policy (users can read their profile)
- ✅ UPDATE policy (users can update their profile)
- ❌ INSERT policy (users can create their profile) ← **MISSING!**

Without the INSERT policy, when the app tries to create a profile with:
```typescript
await supabase.from('users').insert([{ id, email, name }])
```

Supabase rejects it with RLS error because there's no policy allowing the insert operation.

---

## Updated Schema File

I've also updated the `supabase-schema.sql` file to include this policy. If you need to recreate the database from scratch in the future, the updated schema will have all the correct policies.

---

## Verification Steps

After adding the policy, verify it works:

1. **Check in Supabase Dashboard:**
   - Database → Policies → users table
   - Should see 3 policies (SELECT, UPDATE, INSERT)

2. **Test in App:**
   - Try to sign up
   - Should complete successfully
   - Check Supabase → Authentication → Users (should see new user)
   - Check Supabase → Database → users table (should see profile)

3. **Console Output:**
   - Should see: "Creating user profile: { ... }"
   - Should see: "✅ User profile created successfully"
   - No RLS errors

---

## If Still Having Issues

### Issue 1: Policy Already Exists
If you get "policy already exists" error:
```sql
-- Drop and recreate
DROP POLICY IF EXISTS "Users can insert own profile" ON public.users;
CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  WITH CHECK (auth.uid() = id);
```

### Issue 2: RLS Still Blocking
Check if RLS is enabled:
```sql
-- Check RLS status
SELECT tablename, rowsecurity 
FROM pg_tables 
WHERE schemaname = 'public' AND tablename = 'users';

-- If rowsecurity is false, enable it:
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
```

### Issue 3: Trigger Not Working
The database trigger should auto-create profiles, but as a fallback, the app creates them manually. If the trigger isn't working, the manual creation should work once the INSERT policy is added.

---

## Quick Summary

**What to do RIGHT NOW:**
1. Go to Supabase SQL Editor
2. Run: `CREATE POLICY "Users can insert own profile" ON public.users FOR INSERT WITH CHECK (auth.uid() = id);`
3. Test signup in app
4. Should work! ✅

**Time needed:** 2 minutes
**Impact:** Fixes signup completely

---

**After running the SQL, try signing up again. It should work!** 🎉
