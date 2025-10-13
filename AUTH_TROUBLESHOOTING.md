# Authentication Troubleshooting Guide

## ✅ NEW: Improved Error Messages

The app now shows **clear, helpful error messages** instead of technical jargon.

### What You'll See Now:

**When Account Doesn't Exist:**
- **Message**: "No account found with this email. Tap 'Sign Up' below to create an account."
- **Color**: Amber/Yellow banner (warning, not error)
- **What to do**: Tap "Sign Up" at the bottom of the screen

**When Wrong Password:**
- **Message**: "Invalid email or password. Please check your credentials."
- **Color**: Red banner (error)
- **What to do**: Re-enter your password carefully

---

## Error: "No account found with this email"

### What This Means:
You're trying to log in, but no account exists with that email address.

### Solution: Create an Account First
1. On the login screen, tap **"Sign Up"** at the bottom
2. Enter your details:
   - Name: Your name
   - Email: Use a valid email format (e.g., yourname@gmail.com)
   - Password: At least 6 characters
   - Confirm Password: Must match
3. Tap **"Sign Up"**
4. You'll be automatically logged in
5. Now you can log out and log back in with those credentials

### Why This Happens:
- ✅ **This is normal** - you need to sign up before logging in
- ✅ The amber banner color indicates this is a **guidance message**, not an error
- ✅ The app is helping you understand what to do next

---

## Error: "Invalid login credentials" (OLD)

**Note**: This error message has been improved. You should now see more specific messages like "No account found with this email."

If you still see "Invalid login credentials", it means one of the following:

### 1. User Doesn't Exist Yet
**Solution**: Create an account first
- Tap "Sign up" on the login screen
- Enter name, email, and password
- Password must be at least 6 characters
- Confirm the password matches

### 2. Wrong Password
**Solution**: Double-check your password
- Password is case-sensitive
- Make sure there are no extra spaces

### 3. Email Not Confirmed (if Supabase has email confirmation enabled)
**Solution**: Check your email
- Look for confirmation email from Supabase
- Click the confirmation link
- Then try logging in again

---

## Testing Authentication

### Step 1: Create a Test Account
1. Open the app
2. Tap "Sign up" 
3. Enter:
   - Name: Test User
   - Email: test@example.com
   - Password: test123
   - Confirm Password: test123
4. Tap "Sign Up"
5. Should see success message and auto-login

### Step 2: Test Logout
1. Go to Dashboard
2. Tap profile/logout button
3. Should return to login screen

### Step 3: Test Login
1. On login screen, enter:
   - Email: test@example.com
   - Password: test123
2. Tap "Login"
3. Should see Dashboard with your data

---

## Improved Error Messages

The app now shows specific error messages:

### Login Errors
- ❌ "Invalid email or password. Please check your credentials."
- ❌ "Please confirm your email address before logging in."
- ❌ "User profile not found. Please contact support."

### Signup Errors
- ❌ "An account with this email already exists."
- ❌ "Password must be at least 6 characters"
- ❌ "Failed to create user profile"

---

## Checking Supabase Dashboard

### View Users
1. Go to Supabase Dashboard
2. Navigate to: Authentication > Users
3. You should see your test account listed

### View User Profile
1. Go to: Database > Table Editor
2. Select "users" table
3. Should see user profile with name and email

### Check RLS Policies
1. Go to: Database > Policies
2. Verify policies are enabled for:
   - users
   - resumes
   - job_descriptions
   - applications

---

## Common Issues

### Issue: "Email not confirmed"
**Fix**: Disable email confirmation in Supabase
1. Go to Authentication > Settings
2. Find "Enable email confirmations"
3. Toggle OFF for development
4. Users can now sign up without email confirmation

### Issue: "User profile not found"
**Fix**: Check database trigger
1. Go to Database > Functions
2. Verify `handle_new_user()` function exists
3. Verify trigger `on_auth_user_created` exists
4. This auto-creates user profile on signup

### Issue: App crashes on login
**Fix**: Check environment variables
```bash
# In .env file
EXPO_PUBLIC_SUPABASE_URL=your_url_here
EXPO_PUBLIC_SUPABASE_ANON_KEY=your_key_here
```

---

## Environment Variables

Make sure these are set in your `.env` file:

```bash
EXPO_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
EXPO_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
```

You can find these in:
1. Supabase Dashboard
2. Settings > API
3. Copy "Project URL" and "anon public" key

---

## Testing Checklist

- [ ] Sign up with new email works
- [ ] Login with existing account works
- [ ] Wrong password shows error message
- [ ] Non-existent email shows error message
- [ ] Logout works
- [ ] Session persists after app reload
- [ ] Different users see different data

---

## Files Updated for Better Errors

- `src/state/authStore.ts` - Now returns detailed error messages
- `src/screens/LoginScreen.tsx` - Displays specific errors
- `src/screens/SignupScreen.tsx` - Displays specific errors

