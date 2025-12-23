import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/match.dart';

/// Provider for matches stream.
/// Watches the current user's matches in real-time.
/// TODO: Implement real matches stream when observe_matches usecase is implemented.
final matchesProvider = StreamProvider.autoDispose<List<Match>>((ref) {
  final currentUser = ref.watch(currentUserProvider);

  if (currentUser == null) {
    return Stream.value([]);
  }

  // TODO: Replace with real implementation using ObserveMatchesUseCase
  // when the usecase and repository are properly implemented.
  // For now, return empty stream to avoid compilation errors.
  return Stream.value([]);
});
