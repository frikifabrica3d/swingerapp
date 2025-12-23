import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../providers/followers_provider.dart';
import '../widgets/user_list_tile.dart';

/// Page displaying the list of users following a specific user.
/// Supports pagination and pull-to-refresh.
class FollowersPage extends ConsumerStatefulWidget {
  const FollowersPage({
    required this.uid,
    super.key,
  });

  final String uid;

  @override
  ConsumerState<FollowersPage> createState() => _FollowersPageState();
}

class _FollowersPageState extends ConsumerState<FollowersPage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final notifier = ref.read(followersProvider(widget.uid).notifier);
      if (notifier.hasMore) {
        notifier.loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(followersProvider(widget.uid));
    final notifier = ref.read(followersProvider(widget.uid).notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seguidores'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await notifier.refresh();
        },
        child: state.when(
          data: (edges) {
            if (edges.isEmpty) {
              return const EmptyState(
                icon: Icons.people_outline,
                title: 'Sin seguidores',
                message: 'Aún no tienes seguidores',
              );
            }

            return ListView.builder(
              controller: _scrollController,
              itemCount: edges.length + (notifier.hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == edges.length) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final edge = edges[index];
                return UserListTile(
                  key: ValueKey(edge.fromUid),
                  uid: edge.fromUid,
                );
              },
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => ErrorState(
            message: error.toString(),
            onRetry: () {
              notifier.refresh();
            },
          ),
        ),
      ),
    );
  }
}
