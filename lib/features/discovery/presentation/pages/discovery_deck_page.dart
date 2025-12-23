// =============================================================================
// DISCOVERY DECK PAGE
// =============================================================================
// Main discovery screen with swipeable card deck.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_scaffold.dart';
import '../../../swipes/domain/entities/swipe.dart';
import '../../../swipes/presentation/widgets/swipe_feedback_overlay.dart';
import '../../domain/entities/discovery_profile.dart';
import '../providers/discovery_candidates_provider.dart';
import '../providers/discovery_controller.dart';

import '../widgets/swipe_buttons.dart';
import '../widgets/swipe_deck.dart';

/// Discovery page - Tinder-style swipe deck.
class DiscoveryDeckPage extends ConsumerStatefulWidget {
  const DiscoveryDeckPage({super.key});

  @override
  ConsumerState<DiscoveryDeckPage> createState() => _DiscoveryDeckPageState();
}

class _DiscoveryDeckPageState extends ConsumerState<DiscoveryDeckPage> {
  // GlobalKey removed - using controller methods instead

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final discoveryState = ref.watch(discoveryControllerProvider);

    return AppScaffold(
      title: 'Descubrir',
      showBackButton: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.tune),
          onPressed: _openFilters,
          tooltip: 'Filtros',
        ),
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _refresh,
          tooltip: 'Actualizar',
        ),
      ],
      body: _buildBody(discoveryState, theme),
    );
  }

  Widget _buildBody(DiscoveryState state, ThemeData theme) {
    return switch (state) {
      DiscoveryInitial() => _buildInitialState(theme),
      DiscoveryLoading() => _buildLoadingState(theme),
      DiscoveryLoaded() => _buildLoadedState(state, theme),
      DiscoveryEmpty() => _buildEmptyState(state, theme),
      DiscoveryErrorState() => _buildErrorState(state, theme),
    };
  }

  // ===========================================================================
  // STATE WIDGETS
  // ===========================================================================

  Widget _buildInitialState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.explore_outlined,
            size: 64,
            color: theme.colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text('Iniciando Discovery...', style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _buildLoadingState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: theme.colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'Buscando perfiles cerca de ti...',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedState(DiscoveryLoaded state, ThemeData theme) {
    if (state.isEmpty) {
      return _buildEmptyState(
        const DiscoveryEmpty(message: 'No hay más perfiles'),
        theme,
      );
    }

    return SafeArea(
      child: Column(
        children: [
          // Remaining count indicator
          if (state.isRefreshing)
            LinearProgressIndicator(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            )
          else
            const SizedBox(height: 4),

          // Card deck
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SwipeDeck(
                profiles: state.candidates,
                currentIndex: state.currentIndex,
                onSwipe: _handleSwipe,
                onCardTap: _openProfileDetail,
              ),
            ),
          ),

          // Action buttons
          SwipeButtons(
            onNope: () => _swipe(SwipeDirection.nope),
            onLike: () => _swipe(SwipeDirection.like),
            onSuperlike: () => _swipe(SwipeDirection.superlike),
            onUndo: _undo,
            canLike: state.canLike,
            canSuperlike: state.canSuperlike,
            canUndo: state.canUndo,
          ),

          // Remaining count
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${state.remainingCount} perfiles restantes',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(DiscoveryEmpty state, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.3,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.explore_off,
                size: 64,
                color: theme.colorScheme.primary.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No hay más perfiles',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              state.message ??
                  'Has visto todos los perfiles disponibles. ¡Vuelve más tarde!',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _openFilters,
              icon: const Icon(Icons.tune),
              label: const Text('Ajustar filtros'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(DiscoveryErrorState state, ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            const SizedBox(height: 24),
            Text(
              'Algo salió mal',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // ACTIONS
  // ===========================================================================

  void _handleSwipe(SwipeDirection direction) async {
    final controller = ref.read(discoveryControllerProvider.notifier);

    // Capture profile before swiping (it will move to next index)
    final state = ref.read(discoveryControllerProvider);
    DiscoveryProfile? matchedProfile;
    if (state is DiscoveryLoaded &&
        state.candidates.isNotEmpty &&
        state.currentIndex < state.candidates.length) {
      matchedProfile = state.candidates[state.currentIndex];
    }

    final result = await controller.swipe(direction);

    if (result is SwipeSuccess &&
        result.isMatch &&
        mounted &&
        matchedProfile != null) {
      _showMatchCelebration(
        matchId: result.matchId,
        profileName: matchedProfile.displayName,
        profilePhotoUrl: matchedProfile.photoUrl,
      );
    }
  }

  void _swipe(SwipeDirection direction) {
    _handleSwipe(direction);
  }

  void _undo() async {
    final controller = ref.read(discoveryControllerProvider.notifier);
    final success = await controller.undo();

    if (!success && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('No se pudo deshacer')));
    }
  }

  void _refresh() async {
    final controller = ref.read(discoveryControllerProvider.notifier);
    await controller.refresh();
  }

  void _openFilters() {
    // TODO: Navigate to filters page
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Filtros próximamente')));
  }

  void _openProfileDetail(dynamic profile) {
    // TODO: Navigate to full profile view
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ver perfil de ${profile.displayName}')),
    );
  }

  void _showMatchCelebration({
    required String? matchId,
    required String profileName,
    required String profilePhotoUrl,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black54,
      builder: (context) => MatchCelebrationOverlay(
        profileName: profileName,
        profilePhotoUrl: profilePhotoUrl,
        onContinue: () => Navigator.pop(context),
        onMessage: () {
          Navigator.pop(context);
          // TODO: Navigate to chat with matchId
          if (matchId != null) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text('Ir al chat: $matchId')));
          }
        },
      ),
    );
  }
}
