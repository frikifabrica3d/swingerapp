import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_paths.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../swipes/presentation/providers/swipes_controller.dart';
import '../providers/matches_controller.dart';
import '../widgets/match_list_item.dart';
import '../widgets/like_list_item.dart';

class MatchesPage extends ConsumerStatefulWidget {
  const MatchesPage({super.key});

  @override
  ConsumerState<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends ConsumerState<MatchesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _loadData() {
    final userId = ref.read(currentUserProvider)?.uid;
    if (userId != null) {
      ref.read(matchesControllerProvider.notifier).loadMatches(userId: userId);
      ref
          .read(swipeHistoryControllerProvider.notifier)
          .loadLikesReceived(userId: userId);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userId = ref.watch(currentUserProvider)?.uid;

    if (userId == null) return const LoadingState();

    return AppScaffold(
      title: 'Conexiones',
      showBackButton: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: _loadData,
          tooltip: 'Actualizar',
        ),
      ],
      body: Column(
        children: [
          TabBar(
            controller: _tabController,
            labelColor: theme.colorScheme.primary,
            unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
            indicatorColor: theme.colorScheme.primary,
            tabs: const [
              Tab(text: 'Matches'),
              Tab(text: 'Likes recibidos'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildMatchesTab(userId), _buildLikesTab(userId)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchesTab(String currentUserId) {
    final state = ref.watch(matchesControllerProvider);

    return switch (state) {
      MatchesInitial() || MatchesLoading() => const LoadingState(),
      MatchesError(message: final msg) => ErrorState(
        message: msg,
        onRetry: _loadData,
      ),
      MatchesLoaded(matches: final matches) =>
        matches.isEmpty
            ? EmptyState(
                message: 'Aún no tienes matches',
                icon: Icons.favorite_border,
                actionLabel: 'Descubrir personas',
                onAction: () => context.go(RoutePaths.discovery),
              )
            : ListView.separated(
                itemCount: matches.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final match = matches[index];
                  return MatchListItem(
                    match: match,
                    currentUserId: currentUserId,
                    onTap: (profile) {
                      // Navigate to chat
                      context.push(
                        RoutePaths.chatThreadPath(match.id),
                        extra: profile,
                      );
                    },
                  );
                },
              ),
    };
  }

  Widget _buildLikesTab(String currentUserId) {
    final state = ref.watch(swipeHistoryControllerProvider);

    return switch (state) {
      SwipeHistoryInitial() || SwipeHistoryLoading() => const LoadingState(),
      SwipeHistoryError(message: final msg) => ErrorState(
        message: msg,
        onRetry: _loadData,
      ),
      SwipeHistoryLoaded(swipes: final swipes) =>
        swipes.isEmpty
            ? const EmptyState(
                message: 'Nadie te ha dado like aún',
                icon: Icons.favorite_outline,
              )
            : ListView.separated(
                itemCount: swipes.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final swipe = swipes[index];
                  return LikeListItem(
                    swipe: swipe,
                    onTap: () {
                      // Navigate to profile details?
                      context.push(RoutePaths.userProfilePath(swipe.fromUid));
                    },
                  );
                },
              ),
    };
  }
}
