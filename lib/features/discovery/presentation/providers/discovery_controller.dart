// =============================================================================
// DISCOVERY CONTROLLER
// =============================================================================
// Riverpod controller for discovery state management.
// Manages the deck of candidates, swiping, and pagination.
// =============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/discovery_filters.dart';
import '../../domain/entities/discovery_profile.dart';
import '../../domain/repositories/discovery_repository.dart' as repo;
import '../../../swipes/domain/entities/swipe.dart';
import '../../../swipes/domain/repositories/swipes_repository.dart';

// ===========================================================================
// STATE
// ===========================================================================

/// State for the discovery deck.
sealed class DiscoveryState {
  const DiscoveryState();
}

/// Initial state - not loaded yet
class DiscoveryInitial extends DiscoveryState {
  const DiscoveryInitial();
}

/// Loading candidates
class DiscoveryLoading extends DiscoveryState {
  const DiscoveryLoading();
}

/// Candidates loaded successfully
class DiscoveryLoaded extends DiscoveryState {
  const DiscoveryLoaded({
    required this.candidates,
    required this.currentIndex,
    this.filters,
    this.hasMore = false,
    this.isRefreshing = false,
    this.lastSwipedProfile,
    this.canUndo = false,
    this.limits,
  });

  /// List of candidate profiles
  final List<DiscoveryProfile> candidates;

  /// Current card index in the deck
  final int currentIndex;

  /// Active filters
  final DiscoveryFilters? filters;

  /// Whether more candidates are available
  final bool hasMore;

  /// Whether currently refreshing in background
  final bool isRefreshing;

  /// Last swiped profile (for undo)
  final DiscoveryProfile? lastSwipedProfile;

  /// Whether undo is available
  final bool canUndo;

  /// Swipe limits
  final SwipeLimits? limits;

  /// Current profile to display
  DiscoveryProfile? get currentProfile =>
      currentIndex < candidates.length ? candidates[currentIndex] : null;

  /// Next profile (for peek animation)
  DiscoveryProfile? get nextProfile => currentIndex + 1 < candidates.length
      ? candidates[currentIndex + 1]
      : null;

  /// Remaining candidates
  int get remainingCount => candidates.length - currentIndex;

  /// Whether deck is empty
  bool get isEmpty => currentIndex >= candidates.length;

  /// Whether running low on candidates (trigger prefetch)
  bool get isRunningLow => remainingCount <= 3 && hasMore;

  /// Whether user can like
  bool get canLike => limits?.canLike ?? true;

  /// Whether user can superlike
  bool get canSuperlike => limits?.canSuperlike ?? false;

  DiscoveryLoaded copyWith({
    List<DiscoveryProfile>? candidates,
    int? currentIndex,
    DiscoveryFilters? filters,
    bool? hasMore,
    bool? isRefreshing,
    DiscoveryProfile? lastSwipedProfile,
    bool? canUndo,
    SwipeLimits? limits,
  }) {
    return DiscoveryLoaded(
      candidates: candidates ?? this.candidates,
      currentIndex: currentIndex ?? this.currentIndex,
      filters: filters ?? this.filters,
      hasMore: hasMore ?? this.hasMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      lastSwipedProfile: lastSwipedProfile ?? this.lastSwipedProfile,
      canUndo: canUndo ?? this.canUndo,
      limits: limits ?? this.limits,
    );
  }
}

/// No candidates available (empty state)
class DiscoveryEmpty extends DiscoveryState {
  const DiscoveryEmpty({this.message});
  final String? message;
}

/// Error loading candidates
class DiscoveryErrorState extends DiscoveryState {
  const DiscoveryErrorState(this.message, {this.code});
  final String message;
  final String? code;
}

// ===========================================================================
// CONTROLLER
// ===========================================================================

/// Controller for discovery operations.
class DiscoveryController extends StateNotifier<DiscoveryState> {
  DiscoveryController({
    required repo.DiscoveryRepository discoveryRepository,
    required SwipesRepository swipesRepository,
  }) : _discoveryRepository = discoveryRepository,
       _swipesRepository = swipesRepository,
       super(const DiscoveryInitial());

  final repo.DiscoveryRepository _discoveryRepository;
  final SwipesRepository _swipesRepository;

  String? _currentUserId;
  bool _isPrefetching = false;

  // ===========================================================================
  // INITIALIZATION
  // ===========================================================================

  /// Initialize discovery for a user.
  Future<void> initialize(String userId) async {
    _currentUserId = userId;
    await loadCandidates();
  }

  /// Load initial candidates.
  Future<void> loadCandidates({DiscoveryFilters? filters}) async {
    if (_currentUserId == null) return;

    state = const DiscoveryLoading();

    final result = await _discoveryRepository.getCandidates(
      currentUserId: _currentUserId!,
      filters: filters,
      limit: 20,
    );

    switch (result) {
      case repo.DiscoverySuccess<DiscoveryCandidatesResult>(:final data):
        if (data.isEmpty) {
          state = const DiscoveryEmpty(
            message: 'No hay más perfiles por ahora. ¡Vuelve más tarde!',
          );
        } else {
          // Load limits
          final limits = await _swipesRepository.getSwipeLimits(
            userId: _currentUserId!,
          );

          state = DiscoveryLoaded(
            candidates: data.candidates,
            currentIndex: 0,
            filters: filters,
            hasMore: data.hasMore,
            limits: limits,
          );
        }

      case repo.DiscoveryError(:final message, :final code):
        state = DiscoveryErrorState(message, code: code);
    }
  }

  // ===========================================================================
  // SWIPING
  // ===========================================================================

  /// Swipe on the current profile.
  Future<SwipeResult?> swipe(SwipeDirection direction) async {
    final currentState = state;
    if (currentState is! DiscoveryLoaded) return null;
    if (currentState.currentProfile == null) return null;
    if (_currentUserId == null) return null;

    final targetProfile = currentState.currentProfile!;

    // Check limits for positive swipes
    if (direction.isPositive) {
      if (direction == SwipeDirection.like && !currentState.canLike) {
        return const SwipeFailure(
          'Has agotado tus likes de hoy',
          code: 'limit-exceeded',
        );
      }
      if (direction == SwipeDirection.superlike && !currentState.canSuperlike) {
        return const SwipeFailure(
          'Has agotado tus super likes de hoy',
          code: 'limit-exceeded',
        );
      }
    }

    // Optimistic UI update - move to next card
    state = currentState.copyWith(
      currentIndex: currentState.currentIndex + 1,
      lastSwipedProfile: targetProfile,
      canUndo: true,
    );

    // Send swipe to backend
    final result = await _swipesRepository.sendSwipe(
      fromUid: _currentUserId!,
      toUid: targetProfile.uid,
      direction: direction,
      source: SwipeSource.discovery,
    );

    // Handle match
    if (result is SwipeSuccess && result.isMatch) {
      // TODO: Trigger match celebration
    }

    // Update limits
    if (result is SwipeSuccess) {
      final newLimits = await _swipesRepository.getSwipeLimits(
        userId: _currentUserId!,
      );

      final currentLoadedState = state;
      if (currentLoadedState is DiscoveryLoaded) {
        state = currentLoadedState.copyWith(limits: newLimits);
      }
    }

    // Check if we need to prefetch
    _checkAndPrefetch();

    // Check if deck is empty
    _checkEmptyDeck();

    return result;
  }

  /// Like the current profile.
  Future<SwipeResult?> like() => swipe(SwipeDirection.like);

  /// Pass on the current profile.
  Future<SwipeResult?> nope() => swipe(SwipeDirection.nope);

  /// Superlike the current profile.
  Future<SwipeResult?> superlike() => swipe(SwipeDirection.superlike);

  /// Undo the last swipe.
  Future<bool> undo() async {
    final currentState = state;
    if (currentState is! DiscoveryLoaded) return false;
    if (!currentState.canUndo) return false;
    if (currentState.lastSwipedProfile == null) return false;
    if (_currentUserId == null) return false;

    final lastProfile = currentState.lastSwipedProfile!;

    // Undo in backend
    final result = await _swipesRepository.undoSwipe(
      fromUid: _currentUserId!,
      toUid: lastProfile.uid,
    );

    if (result is SwipeSuccess) {
      state = currentState.copyWith(
        currentIndex: currentState.currentIndex - 1,
        lastSwipedProfile: null,
        canUndo: false,
      );

      return true;
    }

    return false;
  }

  // ===========================================================================
  // PREFETCH
  // ===========================================================================

  void _checkAndPrefetch() {
    final currentState = state;
    if (currentState is! DiscoveryLoaded) return;
    if (_isPrefetching) return;
    if (!currentState.isRunningLow) return;

    _prefetchMore();
  }

  Future<void> _prefetchMore() async {
    if (_currentUserId == null) return;
    if (_isPrefetching) return;

    final currentState = state;
    if (currentState is! DiscoveryLoaded) return;

    _isPrefetching = true;

    state = currentState.copyWith(isRefreshing: true);

    final result = await _discoveryRepository.prefetchCandidates(
      currentUserId: _currentUserId!,
      filters: currentState.filters,
    );

    _isPrefetching = false;

    switch (result) {
      case repo.DiscoverySuccess<DiscoveryCandidatesResult>(:final data):
        final updatedState = state;
        if (updatedState is DiscoveryLoaded) {
          state = updatedState.copyWith(
            candidates: [...updatedState.candidates, ...data.candidates],
            hasMore: data.hasMore,
            isRefreshing: false,
          );
        }

      case repo.DiscoveryError():
        final updatedState = state;
        if (updatedState is DiscoveryLoaded) {
          state = updatedState.copyWith(isRefreshing: false);
        }
    }
  }

  void _checkEmptyDeck() {
    final currentState = state;
    if (currentState is! DiscoveryLoaded) return;

    if (currentState.isEmpty && !currentState.hasMore) {
      state = const DiscoveryEmpty(
        message: 'No hay más perfiles por ahora. ¡Vuelve más tarde!',
      );
    }
  }

  // ===========================================================================
  // REFRESH
  // ===========================================================================

  /// Force refresh all candidates.
  Future<void> refresh() async {
    if (_currentUserId == null) return;

    await _discoveryRepository.clearCache(userId: _currentUserId!);
    await loadCandidates();
  }

  /// Apply filters and reload.
  Future<void> applyFilters(DiscoveryFilters filters) async {
    if (_currentUserId == null) return;

    await _discoveryRepository.saveFilters(
      userId: _currentUserId!,
      filters: filters,
    );
    await _discoveryRepository.clearCache(userId: _currentUserId!);
    await loadCandidates(filters: filters);
  }

  // ===========================================================================
  // CLEANUP
  // ===========================================================================

  @override
  void dispose() {
    _currentUserId = null;
    super.dispose();
  }
}
