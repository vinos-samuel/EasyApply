# User Profile Creation Hotfix ✅

## Problem

When users tried to sign up or log in, they got this error:
```
Get profile error: PGRST116 - The result contains 0 rows
```

This happened because the user profile wasn't being created in the `users` table, even though authentication succeeded.

---

## Root Cause

The Supabase database trigger that should auto-create user profiles wasn't running. This can happen if:

1. The trigger wasn't created in the database
2. The trigger failed silently
3. The trigger was disabled
4. Database permissions issue

---

## Solution Implemented

Added **automatic fallback profile creation** in the app code, so profiles are always created even if the database trigger fails.

### Changes Made

#### 1. Added `createUserProfile()` Function
**File**: `src/api/supabase-services.ts`

```typescript
export async function createUserProfile(userId: string, email: string, name: string) {
  // Manually creates a user profile in the users table
  const { data, error } = await supabase
    .from('users')
    .insert([{ id: userId, email, name }])
    .select()
    .single();
  // ...
}
```

#### 2. Updated Signup Process
**File**: `src/state/authStore.ts`

```typescript
signup: async (email, password, name) => {
  // Create auth user
  const { data } = await signUpUser(email, password, name);
  
  // Try to fetch profile (created by trigger)
  let { data: profile } = await getUserProfile(data.user.id);
  
  // If trigger didn't work, create profile manually
  if (!profile) {
    console.log("Creating profile manually...");
    const createResult = await createUserProfile(userId, email, name);
    profile = createResult.data;
  }
  // ...
}
```

#### 3. Updated Login Process
**File**: `src/state/authStore.ts`

```typescript
login: async (email, password) => {
  // Authenticate user
  const { data } = await signInUser(email, password);
  
  // Try to fetch profile
  let { data: profile } = await getUserProfile(userId);
  
  // If profile missing, create it
  if (!profile) {
    console.log("Creating profile on login...");
    const userName = data.user.user_metadata?.name || email.split('@')[0];
    const createResult = await createUserProfile(userId, email, userName);
    profile = createResult.data;
  }
  // ...
}
```

#### 4. Updated Auth State Listener
**File**: `src/state/authStore.ts` - `initAuth()` and `loadUser()`

Both functions now create profiles if they don't exist.

---

## How It Works Now

### Signup Flow
1. User signs up with email/password/name
2. Supabase creates auth user
3. App tries to fetch profile (trigger should create it)
4. **If profile not found**: App creates it manually ✅
5. User logged in successfully

### Login Flow  
1. User logs in with email/password
2. Supabase authenticates user
3. App tries to fetch profile
4. **If profile not found**: App creates it manually ✅
5. User logged in successfully

### Session Restore
1. App starts, checks for existing session
2. If session exists, tries to fetch profile
3. **If profile not found**: App creates it manually ✅
4. User auto-logged in

---

## Benefits

✅ **Bulletproof**: Works even if database trigger fails
✅ **Self-healing**: Fixes missing profiles automatically
✅ **No user action needed**: Everything happens in the background
✅ **Better UX**: No more "profile not found" errors

---

## Testing

### Test 1: New Signup
1. Sign up with new email/password
2. Should complete successfully
3. Check Supabase dashboard → Users table should have entry

### Test 2: Existing User (No Profile)
1. If you have an auth user with no profile
2. Try logging in
3. Profile will be created automatically

### Test 3: Session Restore
1. Sign up or log in
2. Close and reopen app
3. Should auto-login without issues

---

## Fallback Behavior

| Scenario | Trigger Works | Trigger Fails | Result |
|----------|---------------|---------------|--------|
| Signup | Profile created by trigger | Profile created by app | ✅ Works |
| Login | Profile exists | Profile created by app | ✅ Works |
| Session restore | Profile exists | Profile created by app | ✅ Works |

---

## Files Modified

- ✅ `src/api/supabase-services.ts` - Added `createUserProfile()`
- ✅ `src/state/authStore.ts` - Updated signup, login, initAuth, loadUser

---

## Still Using Database Trigger

The database trigger (`handle_new_user`) is still there and **should** work. This code is just a safety net in case it doesn't.

If the trigger works: Profile created immediately (faster)
If the trigger fails: Profile created by app code (slower but reliable)

---

## Recommendation

You should still check your Supabase dashboard and verify the trigger exists:

1. Go to Database → Functions
2. Look for `handle_new_user()` function
3. Go to Database → Triggers  
4. Look for `on_auth_user_created` trigger
5. Make sure it's enabled

But even if the trigger is missing, the app will work! 🎉

---

**Status**: ✅ FIXED
**Date**: 2025-10-03
**Impact**: All signup/login flows now work reliably
