# SwingerApp - QA Base Checklist

## Overview

This document provides smoke tests and QA checklists for validating the base functionality of SwingerApp.

---

## 1. Pre-Flight Checks

### Environment

- [ ] Flutter version: `flutter --version` (3.x required)
- [ ] Firebase CLI: `firebase --version`
- [ ] Emulators available (optional): `firebase emulators:start`

### Build

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
flutter run
```

- [ ] No analysis errors
- [ ] No test failures
- [ ] App launches successfully

---

## 2. Authentication Flow

### 2.1 Sign In

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Launch app without auth | Redirects to `/sign-in` | |
| Enter invalid email | Shows validation error | |
| Enter valid email, wrong password | Shows "wrong password" error | |
| Enter valid credentials | Signs in, redirects appropriately | |

### 2.2 Sign Up

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Switch to "Create Account" tab | Shows registration form | |
| Submit with missing fields | Shows validation errors | |
| Use taken username | Shows "username taken" error | |
| Use age < 18 | Shows age restriction error | |
| Don't accept terms | Button disabled | |
| Complete valid registration | Creates account, redirects | |

### 2.3 Sign Out

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Tap logout in settings | Shows confirmation dialog | |
| Confirm logout | Signs out, redirects to `/sign-in` | |
| Try to navigate back | Cannot access protected routes | |

---

## 3. Profile Completion Flow

### Conditions

User has account but missing required fields.

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Sign in with incomplete profile | Redirects to `/complete-profile` | |
| Try to navigate to home | Blocked, stays on complete-profile | |
| Fill required fields | Button becomes enabled | |
| Submit | Profile updated, continues to onboarding | |

---

## 4. Onboarding Flow

### 4.1 Navigation

| Step | Expected Result | ✓ |
|------|-----------------|---|
| After profile complete | Redirects to onboarding | |
| Complete start step | Navigates to photo step | |
| Press back on photo | Returns to start | |
| Skip allowed steps | Proceeds forward | |
| Complete all steps | Redirects to home `/` | |

### 4.2 Photo Upload

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Tap upload button | Shows camera/gallery picker | |
| Select image | Shows preview | |
| Image too large | Shows size error | |
| Wrong format | Shows format error | |
| Upload succeeds | Shows success, enables continue | |

### 4.3 Post-Onboarding

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Try to access onboarding again | Redirects to home | |
| Onboarding complete flag | Set in Firestore | |

---

## 5. Main Navigation

### 5.1 Bottom Tabs

| Tab | Route | Expected Page | ✓ |
|-----|-------|---------------|---|
| Home | `/` | HomeFeedPage | |
| Discovery | `/discovery` | DiscoveryDeckPage | |
| Matches | `/matches` | MatchesPage | |
| Notifications | `/notifications` | NotificationsPage | |
| Profile | `/profile` | MyProfilePage | |

### 5.2 Tab Persistence

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Scroll on feed, switch tab | Scroll position preserved | |
| Switch back to feed | Returns to previous scroll | |
| Enter data on one tab, switch | Data preserved | |

### 5.3 Settings Access

| Step | Expected Result | ✓ |
|------|-----------------|---|
| Tap settings icon on profile | Opens settings page | |
| Tap back | Returns to profile | |
| Tap sub-setting | Opens sub-page | |

---

## 6. Guard Testing

### 6.1 Authentication Guard

| Scenario | Expected | ✓ |
|----------|----------|---|
| Not logged in, visit `/` | Redirect to `/sign-in` | |
| Not logged in, visit `/discovery` | Redirect to `/sign-in` | |
| Not logged in, visit `/settings` | Redirect to `/sign-in` | |
| Not logged in, already on `/sign-in` | No redirect | |

### 6.2 Profile Guard

| Scenario | Expected | ✓ |
|----------|----------|---|
| Logged in, incomplete profile, visit `/` | Redirect to `/complete-profile` | |
| Logged in, incomplete profile, on complete-profile | No redirect | |
| Complete profile | Proceed to onboarding | |

### 6.3 Onboarding Guard

| Scenario | Expected | ✓ |
|----------|----------|---|
| Profile complete, onboarding incomplete, visit `/` | Redirect to onboarding step | |
| On onboarding route | No redirect | |
| Complete onboarding | Redirect to `/` | |

### 6.4 No Loops

| Scenario | Expected | ✓ |
|----------|----------|---|
| Any guard scenario | No infinite redirects | |
| Check console logs | No repeated navigation | |

---

## 7. UI/UX Checks

### 7.1 Loading States

| Screen | Has Loading State | ✓ |
|--------|-------------------|---|
| Sign in submit | ✓ | |
| Profile loading | ✓ | |
| Photo upload | ✓ | |

### 7.2 Error States

| Screen | Has Error Handling | ✓ |
|--------|-------------------|---|
| Sign in error | ✓ | |
| Profile error | ✓ | |
| Network error | ✓ | |

### 7.3 Empty States

| Screen | Has Empty State | ✓ |
|--------|----------------|---|
| Feed (no posts) | ✓ | |
| Matches (no matches) | ✓ | |
| Notifications (none) | ✓ | |

---

## 8. Firebase Verification

### 8.1 Firestore

| Check | How | ✓ |
|-------|-----|---|
| User doc created on signup | Firebase Console | |
| Profile fields updated | Firebase Console | |
| Onboarding progress tracked | Check `onboardingStep` field | |

### 8.2 Storage

| Check | How | ✓ |
|-------|-----|---|
| Avatar uploaded | Check `users/{uid}/profile/avatar.*` | |
| URL saved in Firestore | Check `photoUrl` field | |

### 8.3 Auth

| Check | How | ✓ |
|-------|-----|---|
| User created | Firebase Console > Auth | |
| Email verified (if required) | Check user record | |

---

## 9. Performance Checks

| Check | Threshold | ✓ |
|-------|-----------|---|
| App cold start | < 3 seconds | |
| Tab switch | < 100ms | |
| Feed scroll | 60 FPS | |
| Image load | < 2 seconds | |

---

## 10. Regression Checklist

After any significant change:

- [ ] App compiles without errors
- [ ] All tabs accessible
- [ ] Auth flow works end-to-end
- [ ] No console errors
- [ ] No UI overflow
- [ ] Dark mode works
- [ ] Landscape orientation (if supported)

---

## Quick Commands

```bash
# Full rebuild
flutter clean && flutter pub get && flutter run

# Run with verbose logging
flutter run --verbose

# Check for issues
flutter analyze

# Run tests
flutter test

# Check dependencies
flutter pub outdated
```
