# 🧪 TESTING AUTOMATIZADO & EMULATOR SUITE - Production-Grade

## 📋 DOCUMENT OVERVIEW

Parte 2 del Master QA Plan, cubriendo:
1. ✅ **Unit Tests** (Mappers, Usecases, Repositories)
2. ✅ **Widget Tests** (Screens con estados)
3. ✅ **Integration Tests** (E2E automatiz

ados)
4. ✅ **Firebase Emulator Suite** (desarrollo sin costos)
5. ✅ **Seed Data Strategy** (evitar pantallas vacías)
6. ✅ **CI/CD Integration** (opcional)

---

## 🎯 TESTING STRATEGY

### Coverage Goals

| Layer | Test Type | Files to Test | Coverage Goal |
|-------|-----------|---------------|---------------|
| Domain | Unit Tests | Entities, Usecases | 80%+ |
| Data | Unit Tests | Mappers, Repositories | 70%+ |
| Presentation | Widget Tests | Pages, Widgets | 50%+ |
| Integration | E2E | Full flows | 100% happy paths |

---

## 🔬 PART 2A: UNIT TESTS

### **Unit Tests = Tests Isolated from Firebase/Flutter**

**Characteristics**:
- ✅ Run in seconds
- ✅ No network calls
- ✅ No database dependencies
- ✅ Use mocks/fakes for dependencies

---

### **Category 1: Mapper Tests** (High Priority)

**Why**: Mappers are pure functions and critical for data integrity.

#### Example: `swipes/data/mappers/swipe_mapper_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

import 'package:swingerapp/features/swipes/domain/entities/swipe.dart';
import 'package:swingerapp/features/swipes/data/mappers/swipe_mapper.dart';
import 'package:swingerapp/features/swipes/data/models/swipe_model.dart';

void main() {
  group('SwipeMapper', () {
    late SwipeMapper mapper;

    setUp(() {
      mapper = SwipeMapper();
    });

    test('should convert SwipeModel to Swipe entity', () {
      // Arrange
      final model = SwipeModel(
        fromUid: 'user1',
        toUid: 'user2',
        direction: 'like',
        createdAt: DateTime(2025, 1, 1),
      );

      // Act
      final entity = mapper.toEntity(model);

      // Assert
      expect(entity, isA<Swipe>());
      expect(entity.fromUid, 'user1');
      expect(entity.toUid, 'user2');
      expect(entity.direction, SwipeDirection.like);
      expect(entity.createdAt, DateTime(2025, 1, 1));
    });

    test('should convert Swipe entity to SwipeModel', () {
      // Arrange
      final entity = Swipe(
        fromUid: 'user1',
        toUid: 'user2',
        direction: SwipeDirection.nope,
        createdAt: DateTime(2025, 1, 1),
      );

      // Act
      final model = mapper.toModel(entity);

      // Assert
      expect(model, isA<SwipeModel>());
      expect(model.fromUid, 'user1');
      expect(model.toUid, 'user2');
      expect(model.direction, 'nope');
      expect(model.createdAt, DateTime(2025, 1, 1));
    });

    test('should handle superlike direction', () {
      final model = SwipeModel(
        fromUid: 'user1',
        toUid: 'user2',
        direction: 'superlike',
        createdAt: DateTime.now(),
      );

      final entity = mapper.toEntity(model);

      expect(entity.direction, SwipeDirection.superlike);
    });

    test('should throw on invalid direction', () {
      final model = SwipeModel(
        fromUid: 'user1',
        toUid: 'user2',
        direction: 'invalid',
        createdAt: DateTime.now(),
      );

      expect(() => mapper.toEntity(model), throwsException);
    });
  });
}
```

**Test Goals**:
- ✅ Round-trip conversion (entity → model → entity)
- ✅ Edge cases (null values, empty strings)
- ✅ Invalid data handling (throws exceptions)

---

### **Category 2: Usecase Tests** (Critical Priority)

**Why**: Usecases contain business logic and should be 100% testable without Firebase.

#### Example: `swipes/domain/usecases/send_swipe_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:swingerapp/features/swipes/domain/entities/swipe.dart';
import 'package:swingerapp/features/swipes/domain/repositories/swipes_repository.dart';
import 'package:swingerapp/features/swipes/domain/usecases/send_swipe.dart';
import 'package:swingerapp/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

// Mock
class MockSwipesRepository extends Mock implements SwipesRepository {}

void main() {
  late SendSwipe usecase;
  late MockSwipesRepository mockRepository;

  setUp(() {
    mockRepository = MockSwipesRepository();
    usecase = SendSwipe(mockRepository);
  });

  final tSwipe = Swipe(
    fromUid: 'user1',
    toUid: 'user2',
    direction: SwipeDirection.like,
    createdAt: DateTime.now(),
  );

  test('should return Right(void) when swipe is sent successfully', () async {
    // Arrange
    when(() => mockRepository.sendSwipe(any()))
        .thenAnswer((_) async => const Right(null));

    // Act
    final result = await usecase(tSwipe);

    // Assert
    expect(result, const Right<Failure, void>(null));
    verify(() => mockRepository.sendSwipe(tSwipe)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });

  test('should return Left(Failure) when repository fails', () async {
    // Arrange
    const tFailure = ServerFailure('Network error');
    when(() => mockRepository.sendSwipe(any()))
        .thenAnswer((_) async => const Left(tFailure));

    // Act
    final result = await usecase(tSwipe);

    // Assert
    expect(result, const Left<Failure, void>(tFailure));
    verify(() => mockRepository.sendSwipe(tSwipe)).called(1);
  });

  test('should not call repository if swipe is invalid', () async {
    // Arrange
    final invalidSwipe = Swipe(
      fromUid: '',  // Invalid: empty fromUid
      toUid: 'user2',
      direction: SwipeDirection.like,
      createdAt: DateTime.now(),
    );

    // Act & Assert
    expect(
      () => usecase(invalidSwipe),
      throwsA(isA<ArgumentError>()),
    );
    verifyNever(() => mockRepository.sendSwipe(any()));
  });
}
```

**Test Goals**:
- ✅ Happy path (success)
- ✅ Error path (repository fails)
- ✅ Validation (invalid input)
- ✅ Call verification (mock called correctly)

---

### **Category 3: Repository Tests** (Mock Datasource)

**Why**: Repositories orchestrate datasources and handle errors.

#### Example: `swipes/data/repositories/swipes_repository_impl_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:swingerapp/features/swipes/data/datasources/swipes_firestore_datasource.dart';
import 'package:swingerapp/features/swipes/data/repositories/swipes_repository_impl.dart';
import 'package:swingerapp/features/swipes/data/models/swipe_model.dart';
import 'package:swingerapp/features/swipes/domain/entities/swipe.dart';
import 'package:swingerapp/core/errors/failure.dart';
import 'package:dartz/dartz.dart';

class MockSwipesFirestoreDatasource extends Mock implements SwipesFirestoreDatasource {}

void main() {
  late SwipesRepositoryImpl repository;
  late MockSwipesFirestoreDatasource mockDatasource;

  setUp(() {
    mockDatasource = MockSwipesFirestoreDatasource();
    repository = SwipesRepositoryImpl(firestoreDatasource: mockDatasource);
  });

  group('sendSwipe', () {
    final tSwipe = Swipe(
      fromUid: 'user1',
      toUid: 'user2',
      direction: SwipeDirection.like,
      createdAt: DateTime.now(),
    );

    test('should call datasource.sendSwipe with correct data', () async {
      // Arrange
      when(() => mockDatasource.sendSwipe(any()))
          .thenAnswer((_) async => Future.value());

      // Act
      await repository.sendSwipe(tSwipe);

      // Assert
      verify(() => mockDatasource.sendSwipe(any())).called(1);
    });

    test('should return Right(void) on success', () async {
      // Arrange
      when(() => mockDatasource.sendSwipe(any()))
          .thenAnswer((_) async => Future.value());

      // Act
      final result = await repository.sendSwipe(tSwipe);

      // Assert
      expect(result, const Right<Failure, void>(null));
    });

    test('should return Left(ServerFailure) on FirebaseException', () async {
      // Arrange
      when(() => mockDatasource.sendSwipe(any()))
          .thenThrow(FirebaseException(plugin: 'firestore', message: 'Network error'));

      // Act
      final result = await repository.sendSwipe(tSwipe);

      // Assert
      expect(result, isA<Left<Failure, void>>());
      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('getSwipedIds', () {
    const tUserId = 'user1';
    final tSwipeIds = {'user2', 'user3', 'user4'};

    test('should return Set of swiped user IDs', () async {
      // Arrange
      when(() => mockDatasource.getSwipedIds(userId: tUserId))
          .thenAnswer((_) async => tSwipeIds);

      // Act
      final result = await repository.getSwipedIds(tUserId);

      // Assert
      expect(result, const Right<Failure, Set<String>>(tSwipeIds));
    });
  });
}
```

---

### **Category 4: Firestore Rules Tests** (Security Critical)

**Why**: Rules are the **last line of defense**. Test them!

#### Setup: `firestore.rules.test.ts` (if using Jest)

**Requirements**:
- `@firebase/rules-unit-testing` package
- `firebase emulators:start` running

```typescript
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  RulesTestEnvironment,
} from '@firebase/rules-unit-testing';

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'demo-swingerapp',
    firestore: {
      rules: fs.readFileSync('firestore.rules', 'utf8'),
    },
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

describe('Swipes Security Rules', () => {
  it('should allow user to create swipe with own fromUid', async () => {
    const alice = testEnv.authenticatedContext('alice');
    const swipeRef = alice.firestore()
      .collection('users/alice/swipes')
      .doc('bob');

    await assertSucceeds(swipeRef.set({
      fromUid: 'alice',
      toUid: 'bob',
      direction: 'like',
      createdAt: new Date(),
    }));
  });

  it('should deny user creating swipe with fake fromUid', async () => {
    const alice = testEnv.authenticatedContext('alice');
    const swipeRef = alice.firestore()
      .collection('users/alice/swipes')
      .doc('bob');

    await assertFails(swipeRef.set({
      fromUid: 'FAKE_UID',  // ❌ UID spoofing
      toUid: 'bob',
      direction: 'like',
      createdAt: new Date(),
    }));
  });

  it('should deny unauthenticated user creating swipe', async () => {
    const unauthed = testEnv.unauthenticatedContext();
    const swipeRef = unauthed.firestore()
      .collection('users/alice/swipes')
      .doc('bob');

    await assertFails(swipeRef.set({
      fromUid: 'alice',
      toUid: 'bob',
      direction: 'like',
      createdAt: new Date(),
    }));
  });
});
```

**Run**:
```bash
npm test  # If using Jest/Mocha in functions/
```

---

## 🎨 PART 2B: WIDGET TESTS

### **Widget Tests = UI Tests without Full App**

**Characteristics**:
- ✅ Test individual screens/widgets
- ✅ Mock providers/repositories
- ✅ Verify loading/empty/error states
- ✅ No Firebase needed (use mocks)

---

### Example: `features/feed/presentation/pages/home_feed_page_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:swingerapp/features/feed/presentation/pages/home_feed_page.dart';
import 'package:swingerapp/features/feed/presentation/providers/feed_provider.dart';
import 'package:swingerapp/features/posts/domain/entities/post.dart';
import 'package:swingerapp/core/widgets/loading_state.dart';
import 'package:swingerapp/core/widgets/empty_state.dart';
import 'package:swingerapp/core/widgets/error_state.dart';

void main() {
  late List<Post> mockPosts;

  setUp(() {
    mockPosts = [
      Post(
        id: 'post1',
        authorId: 'user1',
        content: 'Test post 1',
        createdAt: DateTime.now(),
      ),
      Post(
        id: 'post2',
        authorId: 'user2',
        content: 'Test post 2',
        createdAt: DateTime.now(),
      ),
    ];
  });

  Widget createWidgetUnderTest({required AsyncValue<List<Post>> feedState}) {
    return ProviderScope(
      overrides: [
        feedControllerProvider.overrideWith((ref) {
          return feedState;
        }),
      ],
      child: const MaterialApp(
        home: HomeFeedPage(),
      ),
    );
  }

  group('HomeFeedPage Widget Tests', () {
    testWidgets('should show loading state initially', (tester) async {
      // Arrange
      final widget = createWidgetUnderTest(
        feedState: const AsyncValue.loading(),
      );

      // Act
      await tester.pumpWidget(widget);

      // Assert
      expect(find.byType(LoadingState), findsOneWidget);
      expect(find.byType(ListView), findsNothing);
    });

    testWidgets('should show empty state when no posts', (tester) async {
      // Arrange
      final widget = createWidgetUnderTest(
        feedState: const AsyncValue.data([]),
      );

      // Act
      await tester.pumpWidget(widget);
      await tester.pump();  // Rebuild after state change

      // Assert
      expect(find.byType(EmptyState), findsOneWidget);
      expect(find.text('No hay publicaciones'), findsOneWidget);
    });

    testWidgets('should show error state on failure', (tester) async {
      // Arrange
      final widget = createWidgetUnderTest(
        feedState: AsyncValue.error('Network error', StackTrace.current),
      );

      // Act
      await tester.pumpWidget(widget);
      await tester.pump();

      // Assert
      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.text('Error cargando publicaciones'), findsOneWidget);
    });

    testWidgets('should show list of posts when data loaded', (tester) async {
      // Arrange
      final widget = createWidgetUnderTest(
        feedState: AsyncValue.data(mockPosts),
      );

      // Act
      await tester.pumpWidget(widget);
      await tester.pump();

      // Assert
      expect(find.byType(ListView), findsOneWidget);
      expect(find.text('Test post 1'), findsOneWidget);
      expect(find.text('Test post 2'), findsOneWidget);
    });

    testWidgets('should trigger refresh on pull-to-refresh', (tester) async {
      // Arrange
      bool refreshCalled = false;
      final widget = createWidgetUnderTest(
        feedState: AsyncValue.data(mockPosts),
      );

      // Act
      await tester.pumpWidget(widget);
      await tester.pump();
      
      // Find RefreshIndicator and drag down
      await tester.drag(find.byType(RefreshIndicator), const Offset(0, 300));
      await tester.pump();

      // Assert
      // Verify refresh was triggered (check provider state, etc.)
      // This requires more setup with a real controller
    });
  });
}
```

---

## 🔗 PART 2C: INTEGRATION TESTS

### **Integration = Full Flow, Real Firebase (Emulators)**

**Example**: Create Post → Appears in Feed

#### `test/integration/post_creation_flow_test.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:swingerapp/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Post Creation Integration Test', () {
    testWidgets('create post and verify it appears in feed', (tester) async {
      // SETUP: Launch app (connected to emulators)
      app.main();
      await tester.pumpAndSettle();

      // STEP 1: Sign in (assuming already onboarded user)
      await tester.enterText(find.byKey(const Key('emailField')), 'test@example.com');
      await tester.enterText(find.byKey(const Key('passwordField')), 'password123');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      // STEP 2: Navigate to Feed
      await tester.tap(find.byIcon(Icons.home));
      await tester.pumpAndSettle();

      // STEP 3: Create Post
      await tester.tap(find.byTooltip('Create Post'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('postContentField')), 'Integration test post');
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();

      // STEP 4: Verify post appears in feed
      expect(find.text('Integration test post'), findsOneWidget);

      // CLEANUP
      // (Optional) Delete test post
    });
  });
}
```

**Run**:
```bash
flutter test integration_test/post_creation_flow_test.dart
```

---

## 🔥 PART 3: FIREBASE EMULATOR SUITE

### **Why Use Emulators?**

- ✅ **Free**: No Firestore/Storage costs during development
- ✅ **Fast**: Local, no network latency
- ✅ **Isolated**: Test data doesn't pollute production
- ✅ **Offline**: Work without internet
- ✅ **Deterministic**: Reproducible tests

---

### **Step 1: Install Firebase CLI**

```bash
# Install (if not already)
npm install -g firebase-tools

# Verify
firebase --version
```

---

### **Step 2: Initialize Emulators**

```bash
cd c:\Users\Seijaku\Desktop\Programacion\swingerapp\swingerapp

# Initialize (if not done)
firebase init emulators

# Select:
# - Authentication Emulator
# - Firestore Emulator
# - Storage Emulator
# - Functions Emulator (if using Cloud Functions)

# Accept default ports OR customize:
# - Auth: 9099
# - Firestore: 8080
# - Storage: 9199
# - Functions: 5001
```

This creates `firebase.json` with:

```json
{
  "emulators": {
    "auth": {
      "port": 9099
    },
    "firestore": {
      "port": 8080
    },
    "storage": {
      "port": 9199
    },
    "functions": {
      "port": 5001
    },
    "ui": {
      "enabled": true,
      "port": 4000
    }
  }
}
```

---

### **Step 3: Start Emulators**

```bash
firebase emulators:start
```

**Expected Output**:
```
✔  firestore: Firestore Emulator running on http://localhost:8080
✔  auth: Auth Emulator running on http://localhost:9099
✔  storage: Storage Emulator running on http://localhost:9199
✔  ui: Emulator UI running on http://localhost:4000

┌───────────────────────────────────────────────────────────────────────┐
│ ✔  All emulators ready!                                                │
└───────────────────────────────────────────────────────────────────────┘
```

**Emulator UI**: Open `http://localhost:4000` in browser to view data

---

### **Step 4: Connect Flutter App to Emulators**

#### Option A: Environment Variable (Recommended)

Create `lib/app/bootstrap/emulator_config.dart`:

```dart
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

class EmulatorConfig {
  static const bool useEmulators = bool.fromEnvironment('USE_EMULATORS', defaultValue: kDebugMode);

  static Future<void> connectToEmulators() async {
    if (!useEmulators) return;

    // Firestore
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);

    // Auth
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);

    // Storage
    await FirebaseStorage.instance.useStorageEmulator('localhost', 9199);

    if (kDebugMode) {
      print('🔥 Connected to Firebase Emulators');
      print('   Firestore: localhost:8080');
      print('   Auth: localhost:9099');
      print('   Storage: localhost:9199');
    }
  }
}
```

#### Update `firebase_bootstrap.dart`:

```dart
import 'emulator_config.dart';

static Future<FirebaseInitResult> initialize() async {
  // ... existing code ...
  await Firebase.initializeApp(...);

  // Connect to emulators if enabled
  await EmulatorConfig.connectToEmulators();

  await _activateAppCheck();
  // ... rest of code ...
}
```

---

#### Option B: Launch Configuration

Create `.vscode/launch.json`:

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter (Emulators)",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define=USE_EMULATORS=true"]
    },
    {
      "name": "Flutter (Production)",
      "request": "launch",
      "type": "dart",
      "args": ["--dart-define=USE_EMULATORS=false"]
    }
  ]
}
```

---

### **Step 5: Verify Connection**

#### Test in Emulator UI

1. Start emulators: `firebase emulators:start`
2. Run app with emulators: `flutter run --dart-define=USE_EMULATORS=true`
3. Sign up a user
4. Open http://localhost:4000
5. Go to "Authentication" tab → See test user
6. Go to "Firestore" tab → See user document

---

## 🌱 PART 4: SEED DATA STRATEGY

### **Why Seed Data?**

- ❌ **Without**: Empty feed, no candidates, boring tests
- ✅ **With**: Realistic UI, real interactions, better QA

---

### **Approach 1: Manual Seed Script** (Recommended for Emulators)

#### `scripts/seed_emulator_data.dart`

```dart
// Run with: dart scripts/seed_emulator_data.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

Future<void> main() async {
  // Initialize Firebase with emulator
  await Firebase.initializeApp();
  
  FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  
  print('🌱 Seeding emulator data...');
  
  await _seedUsers();
  await _seedPosts();
  await _seedMatches();
  
  print('✅  Seed complete!');
  exit(0);
}

Future<void> _seedUsers() async {
  final firestore = FirebaseFirestore.instance;
  
  final users = [
    {
      'uid': 'user1',
      'email': 'alice@test.com',
      'displayName': 'Alice Test',
      'bio': 'Love hiking and coffee ☕',
      'gender': 'female',
      'birthDate': Timestamp.fromDate(DateTime(1995, 5, 15)),
      'city': 'Madrid',
      'interests': ['music', 'travel', 'food'],
      'isOnboardingComplete': true,
      'isAdultVerified': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    {
      'uid': 'user2',
      'email': 'bob@test.com',
      'displayName': 'Bob Test',
      'bio': 'Foodie 🍕 and beach lover',
      'gender': 'male',
      'birthDate': Timestamp.fromDate(DateTime(1992, 8, 20)),
      'city': 'Barcelona',
      'interests': ['music', 'sports', 'art'],
      'isOnboardingComplete': true,
      'isAdultVerified': true,
      'createdAt': FieldValue.serverTimestamp(),
    },
    // Add 8 more...
  ];
  
  for (var user in users) {
    await firestore.collection('users').doc(user['uid'] as String).set(user);
    print('   ✓ Created user: ${user['displayName']}');
  }
}

Future<void> _seedPosts() async {
  final firestore = FirebaseFirestore.instance;
  
  final posts = [
    {
      'authorId': 'user1',
      'content': 'Beautiful sunset today! 🌅',
      'createdAt': FieldValue.serverTimestamp(),
      'likesCount': 5,
      'commentsCount': 2,
    },
    {
      'authorId': 'user2',
      'content': 'Best pizza in town! 🍕',
      'createdAt': FieldValue.serverTimestamp(),
      'likesCount': 12,
      'commentsCount': 4,
    },
    // Add more...
  ];
  
  for (var post in posts) {
    await firestore.collection('posts').add(post);
    print('   ✓ Created post by: ${post['authorId']}');
  }
}

Future<void> _seedMatches() async {
  final firestore = FirebaseFirestore.instance;
  
  // Create match between user1 and user2
  await firestore.collection('matches').add({
    'participants': ['user1', 'user2'],
    'user1': 'user1',
    'user2': 'user2',
    'createdAt': FieldValue.serverTimestamp(),
    'lastMessage': 'Hey!',
    'lastMessageAt': FieldValue.serverTimestamp(),
  });
  
  print('   ✓ Created match: user1 <-> user2');
}
```

**Run**:
```bash
# Start emulators first
firebase emulators:start

# In another terminal
dart scripts/seed_emulator_data.dart
```

---

### **Approach 2: Import/Export Emulator Data**

```bash
# Export current data
firebase emulators:export ./emulator-data

# Next time, import on start
firebase emulators:start --import=./emulator-data
```

**Use Case**: Save a "golden" dataset, reuse for all QA sessions

---

## 📊 TEST EXECUTION COMMANDS

### **Unit Tests**
```bash
# Run all tests
flutter test

# Run specific file
flutter test test/features/swipes/domain/usecases/send_swipe_test.dart

# Run with coverage
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html  # View in browser
```

### **Widget Tests**
```bash
flutter test test/features/feed/presentation/pages/home_feed_page_test.dart
```

### **Integration Tests**
```bash
flutter test integration_test/post_creation_flow_test.dart
```

### **Firestore Rules Tests**
```bash
cd functions
npm test  # If using Jest/Mocha
```

---

## 🎯 TEST COVERAGE REPORT

### Generate Coverage

```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

### View Report

Open `coverage/html/index.html` in browser

**Goal**: >70% overall, >80% for domain layer

---

## 🔄 CI/CD INTEGRATION (Optional)

### GitHub Actions Example

`.github/workflows/test.yml`:

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.x'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Analyze
        run: flutter analyze
      
      - name: Run tests
        run: flutter test --coverage
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
        with:
          files: ./coverage/lcov.info
```

---

## ✅ TESTING CHECKLIST

### Before Every Release

- [ ] **Unit Tests**: All pass (`flutter test`)
- [ ] **Widget Tests**: Critical screens tested
- [ ] **Manual QA**: Full regression (see Part 1)
- [ ] **Emulator Tests**: Seed data + flows
- [ ] **Security Rules**: Pentest checklist passed
- [ ] **Performance**: No ANRs, smooth 60fps
- [ ] **Crashlytics**: No critical crashes in staging

---

**Next**: Seed data scripts + example tests for each feature

---

**Last Updated**: 2025-12-23  
**Version**: 1.0.0  
**Status**: ✅ Ready for Implementation
