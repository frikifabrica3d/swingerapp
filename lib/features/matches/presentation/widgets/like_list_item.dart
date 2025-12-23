import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../discovery/domain/repositories/discovery_repository.dart';
import '../../../discovery/presentation/providers/discovery_candidates_provider.dart';
import '../../../swipes/domain/entities/swipe.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

final likerProfileProvider =
    FutureProvider.family<DiscoveryProfile?, Map<String, String>>((
      ref,
      params,
    ) async {
      final currentUid = params['currentUid']!;
      final likerUid = params['likerUid']!;
      final repository = ref.watch(discoveryRepositoryProvider);

      final result = await repository.getCandidateById(
        currentUserId: currentUid,
        candidateId: likerUid,
      );

      return switch (result) {
        DiscoverySuccess(data: final profile) => profile,
        _ => null,
      };
    });

class LikeListItem extends ConsumerWidget {
  const LikeListItem({super.key, required this.swipe, this.onTap});

  final Swipe swipe;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUserId = ref.watch(currentUserProvider)?.uid;

    if (currentUserId == null) return const SizedBox.shrink();

    final profileAsync = ref.watch(
      likerProfileProvider({
        'currentUid': currentUserId,
        'likerUid': swipe.fromUid,
      }),
    );

    final isSuperlike = swipe.direction == SwipeDirection.superlike;

    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 50,
        height: 50,
        child: Stack(
          children: [
            profileAsync.when(
              data: (profile) => CircleAvatar(
                radius: 25,
                backgroundImage:
                    (profile?.photoUrl != null && profile!.photoUrl.isNotEmpty)
                    ? NetworkImage(profile.photoUrl)
                    : null,
                child: (profile?.photoUrl == null || profile!.photoUrl.isEmpty)
                    ? const Icon(Icons.person)
                    : null,
              ),
              loading: () => const CircleAvatar(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, __) => const CircleAvatar(child: Icon(Icons.person)),
            ),
            if (isSuperlike)
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.star, color: Colors.blue, size: 16),
                ),
              ),
          ],
        ),
      ),
      title: profileAsync.when(
        data: (profile) => Text(
          profile?.displayName ?? 'Usuario',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        loading: () =>
            Container(width: 100, height: 16, color: Colors.grey[300]),
        error: (_, __) => const Text('Usuario'),
      ),
      subtitle: Text(
        isSuperlike ? '¡Le encantas!' : 'Le gustas',
        style: theme.textTheme.bodyMedium?.copyWith(
          color: isSuperlike ? Colors.blue : null,
          fontWeight: isSuperlike ? FontWeight.bold : null,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
    );
  }
}
