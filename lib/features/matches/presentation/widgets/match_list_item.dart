import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../discovery/domain/entities/discovery_profile.dart';
import '../../../discovery/domain/repositories/discovery_repository.dart';
import '../../../discovery/presentation/providers/discovery_candidates_provider.dart';
import '../../domain/entities/match.dart';

final partnerProfileProvider =
    FutureProvider.family<DiscoveryProfile?, Map<String, String>>((
      ref,
      params,
    ) async {
      final currentUid = params['currentUid']!;
      final partnerUid = params['partnerUid']!;
      final repository = ref.watch(discoveryRepositoryProvider);

      final result = await repository.getCandidateById(
        currentUserId: currentUid,
        candidateId: partnerUid,
      );

      return switch (result) {
        DiscoverySuccess(data: final profile) => profile,
        _ => null,
      };
    });

class MatchListItem extends ConsumerWidget {
  const MatchListItem({
    super.key,
    required this.match,
    required this.currentUserId,
    this.onTap,
  });

  final Match match;
  final String currentUserId;
  final ValueChanged<DiscoveryProfile?>? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final partnerId = match.getPartnerId(currentUserId);
    final profileAsync = ref.watch(
      partnerProfileProvider({
        'currentUid': currentUserId,
        'partnerUid': partnerId,
      }),
    );

    final hasMessage = match.lastMessage != null;
    final displayDate = match.lastMessageTime ?? match.createdAt;
    final dateStr =
        '${displayDate.day}/${displayDate.month} ${displayDate.hour}:${displayDate.minute.toString().padLeft(2, '0')}';

    final isUnread = !match.readBy.contains(currentUserId);

    return ListTile(
      onTap: () => onTap?.call(profileAsync.valueOrNull),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: SizedBox(
        width: 50,
        height: 50,
        child: profileAsync.when(
          data: (profile) => Stack(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundImage:
                    (profile?.photoUrl != null && profile!.photoUrl.isNotEmpty)
                    ? NetworkImage(profile.photoUrl)
                    : null,
                child: (profile?.photoUrl == null || profile!.photoUrl.isEmpty)
                    ? const Icon(Icons.person)
                    : null,
              ),
              if (isUnread)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.scaffoldBackgroundColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          loading: () => const CircleAvatar(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const CircleAvatar(child: Icon(Icons.person)),
        ),
      ),
      title: profileAsync.when(
        data: (profile) => Text(
          profile?.displayName ?? 'Usuario',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: isUnread
                ? FontWeight.bold
                : FontWeight.bold, // Name always bold?
          ),
        ),
        loading: () =>
            Container(width: 100, height: 16, color: Colors.grey[300]),
        error: (_, __) => const Text('Usuario'),
      ),
      subtitle: Text(
        match.lastMessage ?? '¡Han hecho match!',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: hasMessage
            ? theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                color: isUnread
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              )
            : theme.textTheme.bodyMedium?.copyWith(color: theme.primaryColor),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(dateStr, style: theme.textTheme.bodySmall),
          if (isUnread)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Icon(
                Icons.circle,
                size: 8,
                color: theme.colorScheme.primary,
              ),
            ),
        ],
      ),
    );
  }
}
