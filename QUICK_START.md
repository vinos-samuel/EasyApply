# Quick Start Guide - Test Your App

## What That Error Means

The error you're seeing:
```
Get profile error: PGRST116 - The result contains 0 rows
```

This is **EXPECTED** and **NOT A PROBLEM**. Here's what happens:

1. User signs up → Auth user created ✅
2. App checks for profile → Not found yet (this error appears)
3. App creates profile automatically → Profile created ✅
4. User logs in successfully ✅

**The error is just a log message saying "profile wasn't found, creating it now"**

---

## Step-by-Step Test

### Test 1: Sign Up a New User

1. **Open the app**
2. **Tap "Sign up"**
3. **Enter details:**
   - Name: `Test User`
   - Email: `test123@example.com`
   - Password: `password123`
   - Confirm Password: `password123`

4. **Tap "Sign Up"**

5. **What should happen:**
   - You'll see the PGRST116 error in console (expected)
   - Right after, you should see: "✅ User profile created successfully"
   - App should navigate to Dashboard
   - You should be logged in

### Test 2: Verify in Supabase Dashboard

1. **Go to your Supabase project dashboard**
2. **Navigate to: Authentication → Users**
   - ✅ Should see: test123@example.com

3. **Navigate to: Database → Table Editor → users**
   - ✅ Should see: Test User with email test123@example.com

If you see the user in both places, **everything is working correctly!**

---

## What the Console Should Show

When you sign up, you should see these logs in order:

```
1. "Signup process starting..."
2. "Get profile error: PGRST116..." ← This is OK!
3. "User profile not found (will be created automatically)"
4. "Creating user profile: { userId, email, name }"
5. "✅ User profile created successfully: { ... }"
6. "Login successful!"
```

---

## If You See Different Errors

### Error: "Failed to create user profile"
**Possible causes:**
- Supabase RLS policies not set up
- User table doesn't exist
- API keys incorrect

**Solution:**
1. Check `.env` has correct Supabase URL and keys
2. Run `supabase-schema.sql` in Supabase SQL Editor
3. Make sure RLS policies exist

### Error: "Insert violates row-level security policy"
**Cause:** RLS policy blocking the insert

**Solution:**
1. Go to Supabase Dashboard
2. Database → Policies
3. Find `users` table policies
4. Make sure "Users can insert own profile" policy exists:
```sql
CREATE POLICY "Users can insert own profile"
  ON public.users
  FOR INSERT
  WITH CHECK (auth.uid() = id);
```

### Error: "Duplicate key value violates unique constraint"
**Cause:** Profile already exists

**Solution:** This is actually good! It means signup worked before.
- Try logging in instead of signing up
- Or use a different email address

---

## Quick Checks

### ✅ Signup Works If:
- [ ] Console shows PGRST116 error (expected)
- [ ] Console shows "✅ User profile created successfully"
- [ ] App navigates to Dashboard
- [ ] User appears in Supabase → Authentication → Users
- [ ] Profile appears in Supabase → Database → users table

### ✅ Login Works If:
- [ ] Can log in with the email/password you just created
- [ ] App navigates to Dashboard
- [ ] No errors appear

### ✅ Data Persistence Works If:
- [ ] Close and reopen app
- [ ] You're still logged in
- [ ] Your data is still there

---

## The PGRST116 Error is Actually Good!

It proves:
1. ✅ App is checking for existing profile (good practice)
2. ✅ App detects profile doesn't exist
3. ✅ App creates profile as fallback
4. ✅ Error handling is working

**Without this check, the app would just crash!**

---

## Still Having Issues?

### Check 1: Environment Variables
```bash
# In .env file
EXPO_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=eyJxxx...
```

### Check 2: Run Schema
Make sure you ran `supabase-schema.sql` in Supabase SQL Editor

### Check 3: Check Console
After signup, look for:
- "Creating user profile" → Good!
- "✅ User profile created successfully" → Perfect!
- "Failed to create user profile" → Problem!

### Check 4: Check Supabase Dashboard
- Authentication → Users → Should have your user
- Database → users table → Should have your profile

---

## Expected Flow Diagram

```
User clicks "Sign Up"
    ↓
Create auth user in Supabase Auth
    ↓
Check if profile exists in users table
    ↓
❌ Profile not found (PGRST116 error)
    ↓
Create profile in users table
    ↓
✅ Profile created successfully
    ↓
Set user state in app
    ↓
Navigate to Dashboard
    ↓
🎉 Success!
```

---

## Bottom Line

**The PGRST116 error is part of the normal flow.** 

If you can:
- Sign up successfully
- See the Dashboard
- See your user in Supabase

Then **everything is working perfectly!** ✅

The error is just a technical log showing the app's self-healing profile creation in action.

---

**Try it now:** Sign up with a new email and watch the console logs!
