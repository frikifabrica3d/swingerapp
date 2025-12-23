# 🧪 QA & TESTING MASTER PLAN - Production-Grade

## 📋 DOCUMENT OVERVIEW

Este documento es el **plan maestro de QA y testing** para SwingerApp, cubriendo:
1. ✅ QA Manual (2 usuarios reales - checklist exhaustivo)
2. ✅ Testing Automatizado (unit, widget, integration)
3. ✅ Emulator Suite Setup (desarrollo sin costos)
4. ✅ Seed Data Strategy (evitar pantallas vacías)
5. ✅ Regression Checklist (lo que NO puede romperse)

**Objetivo**: App libre de bugs críticos, testeada end-to-end, lista para producción.

---

## 🎯 TESTING STRATEGY OVERVIEW

### Test Pyramid (Industry Standard)

```
        /\
       /  \    E2E Tests (Manual QA)
      /    \   - 2 usuarios reales
     /------\  - Flow completo
    /        \ Integration Tests
   /          \- Create post → appears in feed
  /------------\ Widget Tests
 /              \- Screens con estados (loading/empty/error)
/----------------\ Unit Tests (MAJORITY)
                  - Mappers, Usecases, Repositories
```

### Coverage Goals

| Layer | Test Type | Coverage Goal | Priority |
|-------|-----------|---------------|----------|
| **Domain** | Unit Tests | 80%+ | 🔴 CRITICAL |
| **Data** | Unit Tests (mocked) | 70%+ | 🟡 HIGH |
| **Presentation** | Widget Tests | 50%+ | 🟢 MEDIUM |
| **Integration** | E2E (manual) | 100% happy paths | 🔴 CRITICAL |

---

## 📝 PART 1: QA MANUAL (2 USUARIOS REALES)

### Test Environment Requirements

- **2 Devices/Emulators**: User A (Android), User B (iOS o Android)
- **Clean State**: Fresh Firebase project OR reset data
- **Network**: Stable WiFi (for real-time features)
- **Time**: ~2-3 hours for full regression

---

### 🔐 FEATURE 1: Authentication & Onboarding

#### Test Case 1.1: Sign Up New User
**User**: A  
**Preconditions**: Not signed in  
**Steps**:
1. Open app → Should see Sign In screen
2. Tap "Create Account"
3. Enter email: `usera@test.com`
4. Enter password: `Test1234!`
5. Tap "Sign Up"

**Expected**:
- ✅ Loading indicator appears
- ✅ Redirect to Onboarding Start Page
- ✅ No crashes

**Actual**: _____

---

#### Test Case 1.2: Complete Onboarding Flow
**User**: A  
**Preconditions**: Just signed up  
**Steps**:
1. **Start Page**: Read welcome → Tap "Comenzar"
2. **Photo Page**:
   - Tap "Add Photo" → Select from gallery
   - Upload 1 photo
   - Tap "Siguiente"
3. **Details Page**:
   - Enter display name: "User A"
   - Select gender: "Hombre"
   - Select birthdate: 25 years ago
   - Select city: "Madrid"
   - Tap "Siguiente"
4. **Interests Page**:
   - Select 3 interests: "Music", "Travel", "Food"
   - Tap "Siguiente"
5. **Location Page**:
   - Allow location permission (if prompted)
   - Tap "Finalizar"

**Expected**:
- ✅ Each page validates (can't proceed without required fields)
- ✅ Photo uploads successfully (see preview)
- ✅ Final page redirects to Home/Discovery
- ✅ User document in Firestore has `isOnboardingComplete: true`

**Actual**: _____

---

#### Test Case 1.3: Sign Up Second User
**User**: B  
**Preconditions**: User A completed onboarding  
**Steps**: Same as 1.1 and 1.2 with:
- Email: `userb@test.com`
- Display name: "User B"
- Different photo
- Different interests (overlap 1: "Music")

**Expected**:
- ✅ Both users exist independently
- ✅ Both can see Discovery deck (should see each other)

**Actual**: _____

---

### 🔍 FEATURE 2: Discovery Deck

#### Test Case 2.1: Load Candidates
**User**: A  
**Preconditions**: Onboarding complete  
**Steps**:
1. Navigate to Discovery tab
2. Wait for candidates to load

**Expected**:
- ✅ Loading state shows briefly
- ✅ First candidate appears (User B or other seed users)
- ✅ Photo loads correctly
- ✅ Name, age, city displayed
- ✅ No empty state (if seed data exists)

**Actual**: _____

---

#### Test Case 2.2: Swipe Right (Like)
**User**: A  
**Preconditions**: Viewing User B's profile  
**Steps**:
1. Tap "Like" button (heart icon) OR swipe right
2. Observe animation

**Expected**:
- ✅ Card animates away
- ✅ Next candidate appears
- ✅ Swipe recorded in Firestore: `users/A/swipes/B` with `direction: like`

**Actual**: _____

---

#### Test Case 2.3: Swipe Left (Nope)
**User**: A  
**Preconditions**: Viewing another candidate  
**Steps**:
1. Tap "Nope" button (X icon) OR swipe left

**Expected**:
- ✅ Card animates away
- ✅ Next candidate appears
- ✅ Swipe recorded with `direction: nope`

**Actual**: _____

---

#### Test Case 2.4: Undo Last Swipe (if implemented)
**User**: A  
**Preconditions**: Just swiped on someone  
**Steps**:
1. Tap "Undo" button (if visible)

**Expected**:
- ✅ Previous candidate reappears
- ✅ Swipe deleted from Firestore
- ✅ Can swipe again

**Actual**: _____
**Note**: If not implemented, mark as N/A

---

#### Test Case 2.5: Blocked User Not Shown
**User**: A  
**Preconditions**: User A blocked User C  
**Steps**:
1. Navigate to Discovery
2. Swipe through all candidates

**Expected**:
- ✅ User C does NOT appear in deck
- ✅ Discovery works normally otherwise

**Actual**: _____

---

### 💕 FEATURE 3: Matching & Chat

#### Test Case 3.1: Create Match (Reciprocal Likes)
**User**: A and B  
**Preconditions**: User A liked User B (Test 2.2)  
**Steps**:
1. **User B**: Navigate to Discovery
2. **User B**: Swipe right on User A (like)
3. **Both users**: Observe screens

**Expected**:
- ✅ Match animation appears on BOTH screens
- ✅ Match document created in Firestore: `matches/{autoId}`
- ✅ `participants: [A_UID, B_UID]`
- ✅ Notification created for both users
- ✅ Redirect to Matches tab OR match detail

**Actual**: _____

---

#### Test Case 3.2: View Match List
**User**: A  
**Preconditions**: Match with User B exists  
**Steps**:
1. Navigate to Matches tab
2. Wait for list to load

**Expected**:
- ✅ User B appears in match list
- ✅ Shows profile photo, name
- ✅ Shows "last message preview" (or empty if no messages)

**Actual**: _____

---

#### Test Case 3.3: Open Chat Thread
**User**: A  
**Preconditions**: Viewing match list  
**Steps**:
1. Tap on User B's match card

**Expected**:
- ✅ Navigates to Chat Room page
- ✅ Shows User B's name in app bar
- ✅ Empty state OR previous messages (if any)
- ✅ Message input field visible

**Actual**: _____

---

#### Test Case 3.4: Send First Message
**User**: A  
**Preconditions**: Chat room open  
**Steps**:
1. Type message: "Hello User B!"
2. Tap send button

**Expected**:
- ✅ Message appears in chat (right-aligned, blue bubble)
- ✅ Message saved in Firestore: `matches/{matchId}/messages/{autoId}`
- ✅ Timestamp shows correctly
- ✅ Input field clears after send

**Actual**: _____

---

#### Test Case 3.5: Receive Message (Real-time)
**User**: B  
**Preconditions**: User A sent message  
**Steps**:
1. Open app (if closed) OR stay on Matches tab
2. Open chat with User A

**Expected**:
- ✅ Message "Hello User B!" appears (left-aligned, grey bubble)
- ✅ Real-time: appears within 1-2 seconds
- ✅ Notification badge on Matches tab (if was on another tab)

**Actual**: _____

---

#### Test Case 3.6: Send Multiple Messages (20+)
**User**: A and B  
**Preconditions**: Chat open  
**Steps**:
1. **User A**: Send 10 messages rapidly
2. **User B**: Send 10 messages rapidly
3. Scroll up to see older messages

**Expected**:
- ✅ All messages appear in correct order (by timestamp)
- ✅ No duplicates
- ✅ Scrolling works smoothly
- ✅ Pagination loads older messages (if implemented)

**Actual**: _____

---

#### Test Case 3.7: Chat Offline/Online Behavior
**User**: A  
**Preconditions**: Chat open  
**Steps**:
1. Turn OFF WiFi/Data
2. Type message: "Offline test"
3. Tap send
4. Wait 5 seconds
5. Turn ON WiFi/Data

**Expected**:
- ✅ Message shows "pending" indicator (or greyed out)
- ✅ After reconnect, message sends automatically
- ✅ Appears for User B
- ✅ No duplicates

**Actual**: _____

---

#### Test Case 3.8: Unmatch User
**User**: A  
**Preconditions**: Match with User B exists  
**Steps**:
1. Open chat with User B
2. Tap overflow menu (3 dots)
3. Tap "Unmatch"
4. Confirm in dialog

**Expected**:
- ✅ Match deleted from Firestore
- ✅ User A returns to Matches list
- ✅ User B no longer appears
- ✅ User B sees match removed (real-time)

**Actual**: _____

---

### 📰 FEATURE 4: Posts & Feed

#### Test Case 4.1: Create Post
**User**: A  
**Preconditions**: Logged in  
**Steps**:
1. Navigate to Home/Feed tab
2. Tap "Create Post" button (+ or FAB)
3. Enter content: "This is my first post! #Testing"
4. (Optional) Add photo
5. Tap "Publish"

**Expected**:
- ✅ Loading indicator appears
- ✅ Post saved in Firestore: `posts/{autoId}`
- ✅ `authorId == A_UID`
- ✅ Redirect to feed
- ✅ Post appears at top of feed

**Actual**: _____

---

#### Test Case 4.2: View Post in Feed
**User**: B  
**Preconditions**: User A created post  
**Steps**:
1. Navigate to Home/Feed tab
2. Scroll to find User A's post

**Expected**:
- ✅ Post appears in feed
- ✅ Shows User A's name, photo
- ✅ Shows post content
- ✅ Shows timestamp ("2m ago")
- ✅ Like count: 0

**Actual**: _____

---

#### Test Case 4.3: Like Post
**User**: B  
**Preconditions**: Viewing User A's post  
**Steps**:
1. Tap "Like" button (heart icon)

**Expected**:
- ✅ Heart icon fills/turns red
- ✅ Like count increases to 1
- ✅ Like saved in Firestore: `posts/{postId}/likes/B_UID`
- ✅ Notification sent to User A (if implemented)

**Actual**: _____

---

#### Test Case 4.4: Unlike Post
**User**: B  
**Preconditions**: Just liked User A's post  
**Steps**:
1. Tap "Like" button again

**Expected**:
- ✅ Heart icon empties/turns grey
- ✅ Like count decreases to 0
- ✅ Like deleted from Firestore

**Actual**: _____

---

#### Test Case 4.5: Comment on Post
**User**: B  
**Preconditions**: Viewing User A's post  
**Steps**:
1. Tap "Comment" button
2. Type comment: "Great post!"
3. Tap "Send" or "Post"

**Expected**:
- ✅ Comment appears under post
- ✅ Shows User B's name, photo
- ✅ Shows timestamp
- ✅ Saved in Firestore: `posts/{postId}/comments/{autoId}`

**Actual**: _____

---

#### Test Case 4.6: Blocked User's Posts Hidden
**User**: A  
**Preconditions**: User A blocked User C  
**Steps**:
1. Navigate to Feed
2. Scroll through all posts

**Expected**:
- ✅ User C's posts do NOT appear
- ✅ Feed works normally otherwise

**Actual**: _____

---

### 🛡️ FEATURE 5: Moderation (Block & Report)

#### Test Case 5.1: Report User
**User**: A  
**Preconditions**: Viewing User C's profile  
**Steps**:
1. Tap overflow menu (3 dots)
2. Tap "Report"
3. Select reason: "Perfil falso"
4. (Optional) Add description
5. Tap "Send Report"

**Expected**:
- ✅ Report saved in Firestore: `reports/{autoId}`
- ✅ `reportedBy == A_UID`, `targetId == C_UID`, `type == 'user'`
- ✅ Toast message: "Reporte enviado. Gracias por ayudar"
- ✅ Navigate back

**Actual**: _____

---

#### Test Case 5.2: Report Post
**User**: A  
**Preconditions**: Viewing  inappropriate post  
**Steps**:
1. Tap overflow menu on post
2. Tap "Report"
3. Select reason: "Spam"
4. Tap "Send Report"

**Expected**:
- ✅ Report saved with `type == 'post'`
- ✅ Toast confirmation
- ✅ Post still visible (not auto-hidden)

**Actual**: _____

---

#### Test Case 5.3: Block User
**User**: A  
**Preconditions**: Viewing User C's profile  
**Steps**:
1. Tap overflow menu
2. Tap "Block"
3. Read confirmation dialog
4. Tap "Block" to confirm

**Expected**:
- ✅ Block saved in Firestore: `users/A/blocks/C_UID`
- ✅ User A returns to previous screen
- ✅ User C disappears from:
   - Discovery deck (Test 2.5)
   - Feed (Test 4.6)
   - Match list (if was matched)

**Actual**: _____

---

#### Test Case 5.4: View Blocked Users List
**User**: A  
**Preconditions**: User A blocked User C  
**Steps**:
1. Navigate to Settings
2. Tap "Blocked Users"
3. View list

**Expected**:
- ✅ User C appears in list
- ✅ Shows basic info (name, photo placeholder)
- ✅ "Unblock" button visible

**Actual**: _____

---

#### Test Case 5.5: Unblock User
**User**: A  
**Preconditions**: Viewing blocked users list  
**Steps**:
1. Find User C in list
2. Tap "Unblock"
3. Confirm in dialog

**Expected**:
- ✅ Block deleted from Firestore
- ✅ User C removed from blocked list
- ✅ User C reappears in Discovery deck (on next load)
- ✅ User C's posts reappear in Feed (on refresh)

**Actual**: _____

---

### 🔔 FEATURE 6: Notifications

#### Test Case 6.1: Receive Match Notification
**User**: A  
**Preconditions**: User B just liked User A (creating match)  
**Steps**:
1. Stay on Matches tab OR any other tab

**Expected**:
- ✅ Notification badge appears on Notifications tab
- ✅ In-app notification shows: "¡Nuevo Match! con User B"
- ✅ (Optional) Push notification if app in background

**Actual**: _____

---

#### Test Case 6.2: View Notifications List
**User**: A  
**Preconditions**: Notification received  
**Steps**:
1. Navigate to Notifications tab
2. View list

**Expected**:
- ✅ Notification appears: "¡Nuevo Match! con User B"
- ✅ Shows timestamp
- ✅ Shows unread indicator (dot or bold text)

**Actual**: _____

---

#### Test Case 6.3: Tap Notification → Navigate
**User**: A  
**Preconditions**: Viewing notifications list  
**Steps**:
1. Tap on match notification

**Expected**:
- ✅ Navigates to Chat with User B
- ✅ Notification marked as read (dot disappears)
- ✅ Badge count decreases

**Actual**: _____

---

#### Test Case 6.4: Push Notification (App in Background)
**User**: A  
**Preconditions**: App in background or closed  
**Steps**:
1. **User B**: Send message to User A
2. **User A**: Wait for push notification

**Expected**:
- ✅ Push notification appears in system tray
- ✅ Shows User B's name and message preview
- ✅ Tap notification → opens app to chat

**Actual**: _____
**Note**: Requires FCM configured and device/emulator with Google Play Services

---

### ⚙️ FEATURE 7: Settings & Account

#### Test Case 7.1: Edit Profile
**User**: A  
**Preconditions**: Logged in  
**Steps**:
1. Navigate to Profile tab
2. Tap "Edit Profile"
3. Change bio: "Updated bio text"
4. Tap "Save"

**Expected**:
- ✅ Bio updated in Firestore
- ✅ Toast: "Profile updated"
- ✅ Navigate back to profile
- ✅ New bio visible

**Actual**: _____

---

#### Test Case 7.2: Change Settings
**User**: A  
**Preconditions**: On settings page  
**Steps**:
1. Navigate to Settings
2. Tap "Notifications Settings"
3. Toggle "Push Notifications" OFF
4. Return to settings

**Expected**:
- ✅ Setting saved in Firestore: `users/A/settings/notifications`
- ✅ Toggle persists on reload

**Actual**: _____

---

#### Test Case 7.3: Logout
**User**: A  
**Preconditions**: Logged in  
**Steps**:
1. Navigate to Settings
2. Tap "Logout"
3. Confirm in dialog (if any)

**Expected**:
- ✅ User signed out (Firebase Auth)
- ✅ Redirect to Sign In page
- ✅ Can't access protected pages without re-login

**Actual**: _____

---

#### Test Case 7.4: Delete Account (if implemented)
**User**: A  
**Preconditions**: Logged in  
**Steps**:
1. Navigate to Settings
2. Tap "Delete Account"
3. Read warning
4. Type confirmation (if required)
5. Tap "Delete Permanently"

**Expected**:
- ✅ User document soft-deleted OR deleted (based on implementation)
- ✅ Firebase Auth account deleted
- ✅ Redirect to Sign In
- ✅ Can't sign in with same credentials (if hard-deleted)

**Actual**: _____
**Note**: If not implemented, mark as N/A

---

### 🎯 END-TO-END HAPPY PATH (Full Flow)

**Users**: A and B  
**Time**: ~30 minutes  
**Goal**: Verify complete user journey

**Steps**:
1. **Auth**: Both users sign up and complete onboarding
2. **Discovery**: User A swipes right on User B
3. **Matching**: User B swipes right on User A → Match created
4. **Chat**: Both send 5 messages each
5. **Post**: User A creates post
6. **Feed**: User B likes and comments on post
7. **Notification**: Both check notifications
8. **Settings**: User A updates profile
9. **Moderation**: User A blocks fake User C → verify C disappears
10. **Logout**: User A logs out

**Expected**:
- ✅ ALL steps complete without crashes
- ✅ Data persists correctly
- ✅ Real-time updates work
- ✅ No data loss

**Actual**: _____

---

## 🔄 REGRESSION CHECKLIST (What CANNOT Break)

After ANY code change, verify these critical flows:

- [ ] **Auth**: Can sign in with existing account
- [ ] **Onboarding**: Can skip if already complete
- [ ] **Discovery**: Deck loads candidates
- [ ] **Swipes**: Like/Nope records correctly
- [ ] **Matching**: Reciprocal likes create match
- [ ] **Chat**: Can send & receive messages
- [ ] **Feed**: Posts appear in feed
- [ ] **Likes**: Like/Unlike works
- [ ] **Comments**: Can comment on posts
- [ ] **Blocks**: Blocked users hidden
- [ ] **Notifications**: Appear in list
- [ ] **Navigation**: All tabs accessible
- [ ] **Logout**: Clears session

**Frequency**: Run before every release + after major refactors

---

## 📊 MANUAL QA SUMMARY

### Test Execution Log

| Feature | Test Cases | Passed | Failed | Blocked | Notes |
|---------|-----------|--------|--------|---------|-------|
| Auth & Onboarding | 1.1-1.3 | ___ | ___ | ___ | |
| Discovery | 2.1-2.5 | ___ | ___ | ___ | |
| Matching & Chat | 3.1-3.8 | ___ | ___ | ___ | |
| Posts & Feed | 4.1-4.6 | ___ | ___ | ___ | |
| Moderation | 5.1-5.5 | ___ | ___ | ___ | |
| Notifications | 6.1-6.4 | ___ | ___ | ___ | |
| Settings | 7.1-7.4 | ___ | ___ | ___ | |
| **TOTAL** | **35+** | **___** | **___** | **___** | |

### Bug Tracking Template

| ID | Severity | Feature | Description | Steps to Reproduce | Status |
|----|----------|---------|-------------|-------------------|--------|
| BUG-001 | 🔴 CRITICAL | Chat | Messages not sending | 1. Open chat 2. Type message 3. Tap send | Open |
| BUG-002 | 🟡 HIGH | Discovery | Empty deck after 5 swipes | ... | Fixed |

### Severity Levels

- 🔴 **CRITICAL**: App crash, data loss, security issue
- 🟡 **HIGH**: Feature broken, major UX issue
- 🟢 **MEDIUM**: Minor UX issue, cosmetic bug
- 🔵 **LOW**: Enhancement, nice-to-have

---

**Next Section**: Part 2 - Testing Automatizado (covered in separate doc)

---

**Last Updated**: 2025-12-23  
**Version**: 1.0.0  
**QA Lead**: [Your Name]  
**Status**: ✅ Ready for Execution
