# 🧪 QA & TESTING - QUICK START GUIDE

## ⚡ FAST TRACK: Start Testing in 5 Minutes

###  **Prerequisites**
```bash
# 1. Install Firebase CLI (if not installed)
npm install -g firebase-tools

# 2. Verify installation
firebase --version  # Should be 12.x+ o 13.x+
flutter --version   # Should be 3.x+
```

---

## 🚀 **COMMANDS QUICK REFERENCE**

### **1. Clean & Setup**
```bash
cd c:\Users\Seijaku\Desktop\Programacion\swingerapp\swingerapp

flutter clean
flutter pub get
flutter analyze
```

Expected: No critical errors

---

### **2. Start Firebase Emulators**

**Terminal 1**:
```bash
# Start all emulators (Firestore, Auth, Storage, Functions)
firebase emulators:start
```

**Expected Output**:
```
✔  firestore: http://localhost:8080
✔  auth: http://localhost:9099
✔  storage: http://localhost:9199
✔  ui: http://localhost:4000

All emulators ready!
```

Leave this terminal running!

---

### **3. Run App with Emulators**

**Terminal 2**:
```bash
# Run with emulators enabled
flutter run --dart-define=USE_EMULATORS=true

# OR for release mode
flutter run --release --dart-define=USE_EMULATORS=true
```

**Verify Connection**:
- Check console for: "🔥 Firestore Emulator: localhost:8080"
- Open http://localhost:4000 (Emulator UI)
- Sign up a user in app → See it in "Authentication" tab

---

### **4. Run Unit Tests**
```bash
# Run all tests
flutter test

# Run specific feature
flutter test test/features/swipes/

# Run with coverage
flutter test --coverage
```

---

### **5. View Test Coverage**
```bash
# Generate HTML report
genhtml coverage/lcov.info -o coverage/html

# Open in browser (Windows)
start coverage/html/index.html
```

**Goal**: >70% overall coverage

---

## 📋 **MANUAL QA CHECKLIST** (2 Users)

### Setup (10 min)
1. Start emulators: `firebase emulators:start`
2. Run app on Device A: `flutter run --dart-define=USE_EMULATORS=true`
3. Run app on Device B (or another emulator)
4. Both: Sign up → Complete onboarding

### Core Flows (30 min)

| Flow | User | Action | Expected | ✓ |
|------|------|--------|----------|---|
| **Auth** | A | Sign up + Onboarding | Redirect to Discovery | [ ] |
| **Discovery** | A | Swipe right on B | Swipe recorded | [ ] |
| **Match** | B | Swipe right on A | Match created | [ ] |
| **Chat** | A & B | Send 10 messages each | All delivered | [ ] |
| **Post** | A | Create post | Appears in feed | [ ] |
| **Like** | B | Like A's post | Count increases | [ ] |
| **Comment** | B | Comment on post | Appears below post | [ ] |
| **Block** | A | Block fake user C | C disappears | [ ] |
| **Report** | B | Report post | Saved in Firestore | [ ] |
| **Logout** | A | Logout | Redirect to sign-in | [ ] |

---

## 🐛 **BUG SEVERITY GUIDE**

| Severity | Description | Example | Action |
|----------|-------------|---------|--------|
| 🔴 **CRITICAL** | App crash, data loss | App closes on swipe | Fix immediately |
| 🟡 **HIGH** | Feature broken | Can't send messages | Fix before release |
| 🟢 **MEDIUM** | Minor UX issue | Button misaligned | Can defer |
| 🔵 **LOW** | Enhancement | Add animation | Backlog |

---

## 📊 **TEST EXECUTION MATRIX**

### Priority 1 (MUST PASS)
- [ ] Auth: Sign up, Sign in, Logout
- [ ] Discovery: Load deck, Swipe
- [ ] Match: Reciprocal likes create match
- [ ] Chat: Send/receive messages
- [ ] Feed: Posts appear, Like/Comment works

### Priority 2 (SHOULD PASS)
- [ ] Onboarding: All steps complete
- [ ] Moderation: Block, Report
- [ ] Notifications: Appear in list
- [ ] Settings: Edit profile

### Priority 3 (NICE TO HAVE)
- [ ] Undo swipe
- [ ] Delete post
- [ ] Unmatch
- [ ] Delete account

---

## 🔍 **DEBUGGING** TIPS

### Issue: Emulators not connecting

**Symptoms**: App uses production Firebase

**Fix**:
1. Check emulators running: http://localhost:4000
2. Verify app logs: "🔥 Firestore Emulator: localhost:8080"
3. Re-run with flag: `--dart-define=USE_EMULATORS=true`

---

### Issue: Empty discovery deck

**Symptoms**: "No candidates" message

**Fix**:
1. Open Emulator UI: http://localhost:4000
2. Go to "Firestore" tab
3. Create test users manually:
   - Collection: `users`
   - Document ID: `test_user_1`
   - Fields: `displayName`, `isOnboardingComplete: true`, `isAdultVerified: true`

---

### Issue: Tests failing

**Symptoms**: `flutter test` errors

**Common Causes**:
1. **Missing mocks**: Add `mocktail` package
   ```bash
   flutter pub add dev:mocktail
   ```

2. **Firebase not initialized**: Wrap in `setUp()`
   ```dart
   setUp(() async {
     await Firebase.initializeApp();
   });
   ```

3. **Async issues**: Use `await tester.pumpAndSettle()`

---

## 📱 **DEVICE/EMULATOR SETUP**

### Android Emulator
```bash
# List emulators
emulator -list-avds

# Start specific emulator
emulator -avd Pixel_5_API_33
```

### iOS Simulator (macOS)
```bash
# List simulators
xcrun simctl list devices

# Boot simulator
open -a Simulator
```

### Physical Device
1. Enable Developer Mode
2. USB Debugging ON (Android) / Trust Computer (iOS)
3. Run: `flutter devices` to verify

---

## 📂 **SEED DATA** (Optional)

### Quick Seed with Firebase Console

1. Open Emulator UI: http://localhost:4000
2. Go to "Firestore"
3. Click "Start collection"
4. Collection ID: `users`
5. Add documents:
   - Document ID: `seed_user_1`
   - Fields:
     ```json
     {
       "displayName": "Test User 1",
       "bio": "Test bio",
       "isOnboardingComplete": true,
       "isAdultVerified": true,
       "createdAt": <timestamp>
     }
     ```

Repeat for 10 users.

---

### Import/Export Data

```bash
# Export (after creating seed data)
firebase emulators:export ./seed-data

# Import on next run
firebase emulators:start --import=./seed-data
```

**Benefit**: Reuse same dataset every QA session

---

## ✅ **FINAL CHECKLIST** (Before Release)

- [ ] All Priority 1 tests pass
- [ ] No critical bugs
- [ ] Test coverage >70%
- [ ] Manual QA completed (2 users)
- [ ] Emulator tests pass
- [ ] Security rules tested (pentest checklist)
- [ ] Performance: No ANRs, smooth 60fps
- [ ] Crashlytics: No critical crashes
- [ ] Push notifications working (if implemented)

---

## 🆘 **GETTING HELP**

### Resources
- **Manual QA Plan**: `docs/qa_manual_plan.md`
- **Automated Tests**: `docs/testing_automated_plan.md`
- **Firebase Emulators**: https://firebase.google.com/docs/emulator-suite
- **Flutter Testing**: https://docs.flutter.dev/testing

### Common Issues
- Emulators won't start → Check port conflicts (8080, 9099, 9199)
- App won't connect → Verify `USE_EMULATORS=true` flag
- Tests timeout → Increase timeout in test file

---

**Last Updated**: 2025-12-23  
**Version**: 1.0.0  
**Status**: ✅ Ready untuk Execution
