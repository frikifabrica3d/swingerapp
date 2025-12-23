import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Provider for the profile repository.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl();
});

/// Provider for the current user's profile.
/// Watches the profile in real-time.
final myProfileProvider = StreamProvider<UserProfile?>((ref) {
  final authState = ref.watch(authStateProvider);
  final repository = ref.watch(profileRepositoryProvider);

  return authState.when(
    data: (user) {
      if (user == null) return Stream.value(null);
      return repository.watchMyProfile(user.uid);
    },
    loading: () => Stream.value(null),
    error: (_, __) => Stream.value(null),
  );
});

/// Provider to check username availability.
final usernameAvailabilityProvider = FutureProvider.family<bool, String>((
  ref,
  username,
) async {
  if (username.isEmpty || username.length < 3) {
    return false;
  }

  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.isUsernameAvailable(username);

  return switch (result) {
    ProfileSuccess(:final data) => data,
    ProfileError() => false,
  };
});
