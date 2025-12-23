/// ============================================================
/// Application Dependency Injection - Main Providers Registry
/// ============================================================
///
/// This file serves as the central registry for DI providers.
/// It re-exports feature providers and defines app-level providers.
///
/// Architecture:
/// - Firebase providers: lib/app/di/firebase_providers.dart
/// - Feature providers: lib/features/<feature>/presentation/providers/
///
/// Dependency Flow (presentation → domain → data):
/// 1. Presentation layer uses controllers/notifiers
/// 2. Controllers use usecases from domain
/// 3. Usecases use repository interfaces from domain
/// 4. Repository implementations in data fulfill contracts
///
/// ============================================================
library;

// Re-export Firebase providers for convenience
export 'firebase_providers.dart';

// ============ Feature Provider Re-exports ============
// These are the main entry points for each feature's state

// Auth
export '../../features/auth/presentation/providers/auth_state_provider.dart';
export '../../features/auth/presentation/providers/auth_controller.dart';

// Profile
export '../../features/profile/presentation/providers/my_profile_provider.dart';
export '../../features/profile/presentation/providers/profile_controller.dart';

// Onboarding
export '../../features/onboarding/presentation/providers/onboarding_state_provider.dart';
export '../../features/onboarding/presentation/providers/onboarding_controller.dart';

// ============ Notes on Adding New Providers ============
//
// When adding a new feature:
// 1. Create presentation/providers/ in the feature
// 2. Define StateNotifier or AsyncNotifier for UI state
// 3. Wire usecases in the provider
// 4. Add export here for discoverability
//
// Example structure for a new feature "stories":
//   lib/features/stories/
//   ├─ data/
//   │  ├─ datasources/story_remote_datasource.dart
//   │  ├─ models/story_model.dart
//   │  ├─ mappers/story_mapper.dart
//   │  └─ repositories/story_repository_impl.dart
//   ├─ domain/
//   │  ├─ entities/story.dart
//   │  ├─ repositories/story_repository.dart
//   │  └─ usecases/create_story.dart
//   └─ presentation/
//      ├─ providers/story_controller.dart
//      ├─ pages/stories_page.dart
//      └─ widgets/story_tile.dart
//
// Then add: export '../../features/stories/presentation/providers/story_controller.dart';
//
// ============================================================
