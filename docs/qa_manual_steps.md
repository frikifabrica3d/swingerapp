# Manual QA Steps - Authentication & Profile Flow

## Prerequisites

1. Firebase project configured with:
   - Firebase Auth (Email/Password enabled)
   - Firestore database
   - Security rules deployed (`firebase deploy --only firestore:rules`)

2. App running on emulator/device

3. Clean test environment (optional: delete test users between scenarios)

---

## Test Scenarios

### 1. ✅ Sign Up - Happy Path

**Steps:**
1. Open the app
2. Navigate to Sign In page
3. Tap "Create Account" tab
4. Fill in:
   - Email: `testuser@example.com`
   - Password: `SecurePass123!`
   - Full Name: `John Doe`
   - Username: `johndoe`
   - Date of Birth: Any date making user 18+ years old
5. Check all required consent checkboxes:
   - ☑️ Terms & Conditions
   - ☑️ Privacy Policy
   - ☑️ Legal Notice
6. Tap "Create Account"

**Expected Result:**
- Loading indicator appears
- User is created in Firebase Auth
- Profile document created in `users/{uid}`
- Username reserved in `usernames/johndoe`
- User navigates to Home page
- Home page shows user profile info

---

### 2. ❌ Sign Up - Duplicate Username

**Steps:**
1. Complete Scenario 1 first (user `johndoe` exists)
2. Open app in incognito/different device
3. Go to Create Account tab
4. Fill valid data with username: `johndoe`
5. Tap "Create Account"

**Expected Result:**
- Error message: "Username already taken"
- User NOT created in Firebase Auth
- No orphan data in Firestore

---

### 3. ❌ Sign Up - Under 18 Years Old

**Steps:**
1. Go to Create Account tab
2. Fill valid data
3. Select Date of Birth: 5 years ago
4. Tap "Create Account"

**Expected Result:**
- Error message: "You must be at least 18 years old"
- Form prevented from submitting

---

### 4. ❌ Sign Up - Missing Required Consents

**Steps:**
1. Go to Create Account tab
2. Fill all fields correctly
3. Uncheck "Terms & Conditions"
4. Tap "Create Account"

**Expected Result:**
- Error message indicating terms must be accepted
- Form prevented from submitting

---

### 5. ✅ Sign In - Complete Profile

**Steps:**
1. Complete Scenario 1 first (user exists with complete profile)
2. Sign out
3. Go to Sign In tab
4. Enter: `testuser@example.com` / `SecurePass123!`
5. Tap "Sign In"

**Expected Result:**
- User signs in successfully
- Navigates directly to Home page
- Profile info displayed correctly

---

### 6. ✅ Sign In - Incomplete Profile (Redirect to Complete Profile)

**Setup:**
1. Create user in Firebase Auth console manually
   - Email: `incomplete@example.com`
   - Password: `Test1234!`
2. In Firestore, create minimal profile:
```json
{
  "uid": "<auth-uid>",
  "email": "incomplete@example.com",
  "fullName": "",
  "username": "",
  "isAdultVerified": false,
  "isOnboardingComplete": false,
  "onboardingStep": "profile_incomplete",
  "consents": null,
  "createdAt": "<server-timestamp>"
}
```

**Steps:**
1. Sign in with: `incomplete@example.com` / `Test1234!`

**Expected Result:**
- User redirected to `/complete-profile` page
- Cannot navigate to Home until profile is complete
- Complete Profile form shows empty fields

**Complete the Profile:**
1. Fill Full Name: `Incomplete User`
2. Fill Username: `incompleteuser`
3. Select DOB (18+ years)
4. Check all required consents
5. Tap "Complete Profile"

**Expected Result:**
- Profile updated in Firestore
- Username reserved in `usernames/incompleteuser`
- Navigates to Home page
- All profile info displayed

---

### 7. ❌ Complete Profile - Duplicate Username

**Steps:**
1. Set up Scenario 6 (incomplete profile user)
2. Sign in
3. On Complete Profile page, enter username: `johndoe` (already taken)
4. Fill other fields correctly
5. Tap "Complete Profile"

**Expected Result:**
- Error: "Username already taken"
- User stays on Complete Profile page
- Can try different username

---

### 8. ✅ Sign Out

**Steps:**
1. Sign in with completed profile
2. On Home page, tap "Sign Out" button

**Expected Result:**
- User signed out
- Navigates to Sign In page
- Cannot access Home page

---

### 9. ✅ Auth Guard - Protected Routes

**Steps:**
1. Without signing in, try to navigate to `/home-feed` directly

**Expected Result:**
- Redirected to Sign In page

---

### 10. 🔄 Session Persistence

**Steps:**
1. Sign in successfully
2. Close the app completely
3. Reopen the app

**Expected Result:**
- User still signed in
- Navigates directly to appropriate page:
  - Home (if profile complete)
  - Complete Profile (if profile incomplete)

---

## Security Rules QA (Hardened)

> ⚠️ These tests require Firebase CLI or direct API calls to verify.

### 11. 🔒 User A Cannot Read User B's Profile

**Setup:**
- User A: `usera@example.com` (authenticated)
- User B: `userb@example.com` (different user)

**Test (via Firebase Console or SDK):**
```javascript
// As User A, try to read User B's profile
await firebase.firestore().doc('users/USER_B_UID').get();
```

**Expected Result:**
- ❌ Permission denied
- Error: "Missing or insufficient permissions"

---

### 12. 🔒 User A Cannot Write User B's Profile

**Test:**
```javascript
// As User A, try to write to User B's profile
await firebase.firestore().doc('users/USER_B_UID').update({
  fullName: 'Hacked Name'
});
```

**Expected Result:**
- ❌ Permission denied

---

### 13. 🔒 Cannot Create Duplicate Username

**Setup:**
- Username `johndoe` already exists in `usernames/johndoe`

**Test:**
```javascript
// As User C, try to create same username
await firebase.firestore().doc('usernames/johndoe').set({
  uid: 'USER_C_UID',
  createdAt: firebase.firestore.FieldValue.serverTimestamp()
});
```

**Expected Result:**
- ❌ Permission denied (due to `!exists()` check)

---

### 14. 🔒 Cannot Update Username Document

**Test:**
```javascript
// As username owner, try to update
await firebase.firestore().doc('usernames/johndoe').update({
  uid: 'NEW_UID'
});
```

**Expected Result:**
- ❌ Permission denied (`allow update: if false`)

---

### 15. 🔒 Cannot Delete Username Document

**Test:**
```javascript
await firebase.firestore().doc('usernames/johndoe').delete();
```

**Expected Result:**
- ❌ Permission denied (`allow delete: if false`)

---

### 16. 🔒 Cannot Inject Extra Fields in Username

**Test:**
```javascript
await firebase.firestore().doc('usernames/newuser').set({
  uid: 'MY_UID',
  createdAt: firebase.firestore.FieldValue.serverTimestamp(),
  maliciousField: 'attack'  // Extra field!
});
```

**Expected Result:**
- ❌ Permission denied (`hasOnly(['uid', 'createdAt'])`)

---

After each scenario, verify in Firebase Console:

### `users/{uid}` Document
```json
{
  "uid": "abc123...",
  "email": "test@example.com",
  "fullName": "John Doe",
  "username": "johndoe",
  "birthDate": "1990-01-15T00:00:00.000Z",
  "isAdultVerified": true,
  "isOnboardingComplete": true,
  "onboardingStep": "complete",
  "createdAt": "2024-01-01T12:00:00.000Z",
  "consents": {
    "termsAccepted": true,
    "termsAcceptedAt": "2024-01-01T12:00:00.000Z",
    "privacyAccepted": true,
    "privacyAcceptedAt": "2024-01-01T12:00:00.000Z",
    "legalNoticeAccepted": true,
    "legalNoticeAcceptedAt": "2024-01-01T12:00:00.000Z",
    "marketingOptIn": false,
    "cookiesAccepted": false
  }
}
```

### `usernames/{username}` Document
```json
{
  "uid": "abc123...",
  "createdAt": "2024-01-01T12:00:00.000Z"
}
```

---

## Error States to Test

| Error | Trigger | Expected UI |
|-------|---------|-------------|
| Invalid email | Enter `notanemail` | Form validation error |
| Weak password | Enter `123` | "Password too weak" |
| Short username | Enter `ab` | "Min 3 characters" |
| Long username | Enter 25+ chars | "Max 20 characters" |
| Invalid chars | Enter `user@name` | "Letters, numbers, underscore only" |
| Network offline | Disable network | "Network error" |
| Wrong password | Wrong credentials | "Invalid email or password" |

---

## Onboarding Flow QA

### 17. ✅ Onboarding - Complete Flow

**Preconditions:**
- User has completed profile (full name, username, DOB, consents)
- `isOnboardingComplete = false`

**Steps:**
1. Sign in with valid user
2. App redirects to `/onboarding/start`
3. Tap "Comenzar"
4. **Photo step**: Add photo or tap "Omitir"
5. **Details step**: Fill bio (min 10 chars), select gender, tap "Continuar"
6. **Interests step**: Select at least 3 interests, tap "Continuar"
7. **Location step**: Select country, enter city, tap "Continuar"
8. **Done step**: Review summary, tap "Empezar a explorar"

**Expected Result:**
- Each step updates `onboardingStep` in Firestore
- Final step sets `isOnboardingComplete = true`
- User navigates to Home (`/`)
- Cannot navigate back to onboarding routes

---

### 18. ✅ Onboarding - Skip Steps

**Steps:**
1. Start onboarding
2. Skip photo step (tap "Omitir")
3. Skip details step (tap "Omitir")
4. Skip interests step (tap "Omitir")
5. Skip location step (tap "Omitir")
6. Complete at Done step

**Expected Result:**
- User can skip optional steps
- `onboardingStep` still progresses
- Onboarding completes successfully
- Fields remain null/empty in Firestore

---

### 19. ✅ Onboarding - Persistence on App Refresh

**Steps:**
1. Start onboarding, reach Interests step
2. Close app completely (kill process)
3. Reopen app

**Expected Result:**
- App redirects to `/onboarding/interests` (current step)
- Progress is preserved from Firestore
- User continues from where they left off

---

### 20. 🔒 Onboarding - Cannot Access Home Before Complete

**Steps:**
1. User with `isOnboardingComplete = false`
2. Try to navigate manually to `/`

**Expected Result:**
- App redirects to current onboarding step
- Cannot access Home until onboarding complete

---

### 21. ✅ Onboarding - Navigation Guards

**Steps:**
1. Complete onboarding (isOnboardingComplete = true)
2. Try to navigate manually to `/onboarding/start`

**Expected Result:**
- App redirects to Home (`/`)
- Completed users cannot access onboarding routes

---

### 22. ✅ Onboarding - Logout and Return

**Steps:**
1. User with incomplete onboarding
2. Sign out
3. Sign in again

**Expected Result:**
- App redirects to current onboarding step
- User resumes onboarding

---

## Cleanup

To reset test data:

```bash
# Delete test users from Firebase Auth console
# Or use Firebase Admin SDK

# Delete Firestore documents
firebase firestore:delete users/TEST_UID --force
firebase firestore:delete usernames/testusername --force
```

---

## Automated Test Ideas (Future)

- [ ] Widget tests for form validation
- [ ] Integration tests for auth flow
- [ ] Mock Firestore for unit tests
- [ ] E2E tests with Firebase Emulator
- [ ] Onboarding flow tests
- [ ] Navigation guard tests

