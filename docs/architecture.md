# SwingerApp - Architecture Documentation

## Overview

SwingerApp follows **Clean Architecture** with a **feature-first** organization pattern. This document explains the architecture rules, dependency flow, and patterns used throughout the codebase.

---

## 1. Directory Structure

```
lib/
├── app/                    # Application bootstrap, DI, router
│   ├── bootstrap/          # Firebase & app initialization
│   ├── di/                 # Dependency injection (providers)
│   ├── interceptors/       # Network interceptors
│   └── router/             # GoRouter configuration
│
├── core/                   # Cross-cutting infrastructure
│   ├── config/             # Environment config
│   ├── constants/          # App-wide constants
│   ├── errors/             # Error types & mappers
│   ├── l10n/               # Internationalization
│   ├── logging/            # Logging & crash reporting
│   ├── network/            # Network utilities
│   ├── theme/              # App theming
│   ├── utils/              # Pure utility functions
│   └── widgets/            # Base UI widgets
│
├── shared/                 # Reusable cross-feature components
│   ├── extensions/         # Dart extensions
│   ├── models/             # Shared data models
│   ├── services/           # Shared services
│   └── widgets/            # Shared UI widgets
│
├── features/               # Feature modules (feature-first)
│   └── <feature>/
│       ├── data/           # Data layer
│       │   ├── datasources/
│       │   ├── models/
│       │   ├── mappers/
│       │   └── repositories/
│       ├── domain/         # Domain layer
│       │   ├── entities/
│       │   ├── repositories/
│       │   └── usecases/
│       └── presentation/   # Presentation layer
│           ├── providers/
│           ├── pages/
│           └── widgets/
│
├── main.dart               # Entry point
└── firebase_options.dart   # Firebase config (generated)
```

---

## 2. Dependency Rules

### Allowed Dependencies

| Layer | Can Import |
|-------|------------|
| **presentation** | domain, core, shared |
| **domain** | Dart core only (no Flutter, no Firebase) |
| **data** | domain, core, Firebase/SDKs |
| **core** | Dart core, Flutter (no features) |
| **shared** | core (no features) |
| **app** | All (for wiring only) |

### Forbidden Dependencies

❌ `presentation` → `data` (NEVER import directly)  
❌ `domain` → `Flutter`, `Firebase`, `Riverpod`  
❌ `core` → `features/*`  
❌ `shared` → `features/*`  

---

## 3. Layer Responsibilities

### Domain Layer (Pure Dart)

- **Entities**: Core business objects
- **Repository Interfaces**: Contracts for data operations
- **Use Cases**: Single-responsibility business actions

```dart
// Example: domain/usecases/sign_in.dart
class SignInUseCase {
  final AuthRepository _repository;
  
  SignInUseCase(this._repository);
  
  Future<Either<Failure, User>> call(String email, String password) {
    return _repository.signIn(email, password);
  }
}
```

### Data Layer (Firebase/SDKs)

- **Models/DTOs**: JSON-serializable data classes
- **Datasources**: Firebase/API calls
- **Mappers**: DTO ↔ Entity conversion
- **Repository Implementations**: Fulfill domain contracts

```dart
// Example: data/repositories/auth_repository_impl.dart
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;
  final AuthMapper _mapper;
  
  @override
  Future<Either<Failure, User>> signIn(String email, String password) async {
    try {
      final model = await _datasource.signIn(email, password);
      return Right(_mapper.toEntity(model));
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure.fromFirebase(e));
    }
  }
}
```

### Presentation Layer (Flutter + Riverpod)

- **Providers/Controllers**: State management with Riverpod
- **Pages**: Screen-level widgets
- **Widgets**: Reusable UI components

```dart
// Example: presentation/providers/auth_controller.dart
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final signIn = ref.watch(signInUseCaseProvider);
  return AuthController(signIn);
});
```

---

## 4. State Management (Riverpod)

### Provider Types Used

| Type | Use Case |
|------|----------|
| `Provider` | Constant/computed values |
| `FutureProvider` | One-time async fetch |
| `StreamProvider` | Real-time streams (Firebase) |
| `StateNotifierProvider` | Complex mutable state |
| `AsyncNotifierProvider` | Async state with methods |

### State Pattern

Every page must handle these states explicitly:

- ⏳ **Loading**: Show progress indicator
- ❌ **Error**: Show error message with retry
- 📭 **Empty**: Show empty state
- ✅ **Data**: Show content

Use the core widgets:
- `LoadingState` for loading
- `ErrorState` for errors
- `EmptyState` for empty data

---

## 5. Router (GoRouter)

### Route Guard Flow

```
Request to navigate
        │
        ▼
┌───────────────────┐
│  Is Authenticated? │
└─────────┬─────────┘
          │
    No ───┴─── Yes
     │            │
     ▼            ▼
/sign-in   ┌─────────────────┐
           │ Profile Complete? │
           └────────┬────────┘
                    │
          No ───────┴─────── Yes
           │                   │
           ▼                   ▼
   /complete-profile   ┌──────────────────┐
                       │ Onboarding Done? │
                       └────────┬─────────┘
                                │
                      No ───────┴─────── Yes
                       │                   │
                       ▼                   ▼
                /onboarding/*         Requested Route
```

### Loop Prevention

Guards check `currentPath` before redirecting to avoid infinite loops.

---

## 6. Firebase Integration

### Providers Location

All Firebase instances live in `lib/app/di/firebase_providers.dart`:

```dart
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);
```

### Paths

- Firestore: `lib/core/constants/firestore_paths.dart`
- Storage: `lib/core/constants/storage_paths.dart`

---

## 7. Error Handling

### Error Flow

```
Firebase/SDK Error
        │
        ▼
  Catch in datasource
        │
        ▼
  Map to Failure (core/errors)
        │
        ▼
  Return Either<Failure, T>
        │
        ▼
  Handle in presentation
        │
        ▼
  Show i18n error message
```

### Failure Types

Located in `core/errors/failure.dart`:
- `AuthFailure`
- `NetworkFailure`
- `StorageFailure`
- `ValidationFailure`

---

## 8. Adding a New Feature

1. Create folder: `lib/features/<feature_name>/`
2. Add subfolders: `data/`, `domain/`, `presentation/`
3. Start with domain (entities → repository interface → usecases)
4. Implement data layer (models → mappers → datasource → repository impl)
5. Create presentation (providers → pages → widgets)
6. Add routes in `app/router/route_paths.dart` and `app_router.dart`
7. Export providers in `app/di/providers.dart`

---

## 9. Testing Strategy

| Layer | Test Type | Location |
|-------|-----------|----------|
| Domain | Unit tests | `test/features/<f>/domain/` |
| Data | Unit tests | `test/features/<f>/data/` |
| Presentation | Widget tests | `test/features/<f>/presentation/` |
| Integration | E2E tests | `test/integration/` |
| Fixtures | Shared mocks | `test/fixtures/` |

---

## 10. Key Files Reference

| Purpose | File |
|---------|------|
| App entry | `lib/main.dart` |
| App widget | `lib/app/app.dart` |
| Router | `lib/app/router/app_router.dart` |
| Route paths | `lib/app/router/route_paths.dart` |
| Guards | `lib/app/router/guards.dart` |
| Firebase DI | `lib/app/di/firebase_providers.dart` |
| Theme | `lib/core/theme/app_theme.dart` |
| Constants | `lib/core/constants/app_constants.dart` |
