import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_paths.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../../matches/presentation/providers/matches_provider.dart';
import '../../domain/entities/profile_photo.dart';
import '../providers/user_profile_provider.dart';

/// User Profile Page - Shows another user's public profile.
/// Displays profile info, photos, and action buttons (Chat, Follow, etc.)
class UserProfilePage extends ConsumerWidget {
  const UserProfilePage({super.key, required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final currentUser = ref.watch(currentUserProvider);
    final profileAsync = ref.watch(userProfileProvider(userId));

    // Check if it's own profile
    final isMyProfile = currentUser?.uid == userId;

    if (isMyProfile) {
      // Redirect to my profile page
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go(RoutePaths.profile);
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppScaffold(
      title: '', // Show username in body
      showBackButton: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert),
          onPressed: () => _showMoreOptions(context, ref, userId),
          tooltip: 'Más opciones',
        ),
      ],
      body: profileAsync.when(
        data: (profile) {
          if (profile == null) {
            return _buildNotFound(context, theme);
          }
          return _buildProfile(context, ref, theme, profile, currentUser?.uid);
        },
        loading: () => const LoadingState(),
        error: (error, _) => _buildError(context, ref, theme, error.toString()),
      ),
    );
  }

  Widget _buildNotFound(BuildContext context, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_off_outlined,
            size: 80,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text('Perfil no encontrado', style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Volver'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    String error,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text('Error al cargar perfil', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            error,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              ),
              const SizedBox(width: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(userProfileProvider(userId)),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfile(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    dynamic profile,
    String? currentUserId,
  ) {
    // Check if there's a match with this user
    final matchesAsync = ref.watch(matchesProvider);
    final hasMatch = matchesAsync.maybeWhen(
      data: (matches) =>
          matches.any((match) => match.participants.contains(userId)),
      orElse: () => false,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),

          // Avatar
          Hero(
            tag: 'avatar_$userId',
            child: CircleAvatar(
              radius: AppConstants.avatarSizeLarge,
              backgroundColor: theme.colorScheme.primaryContainer,
              backgroundImage: profile.photoUrl != null
                  ? NetworkImage(profile.photoUrl!)
                  : null,
              child: profile.photoUrl == null
                  ? Icon(
                      Icons.person,
                      size: 60,
                      color: theme.colorScheme.onPrimaryContainer,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),

          // Name
          Text(
            profile.fullName.isNotEmpty ? profile.fullName : 'Sin nombre',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          // Username
          if (profile.username.isNotEmpty)
            Text(
              '@${profile.username}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),

          const SizedBox(height: 8),

          // Bio
          if (profile.bio != null && profile.bio!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                profile.bio!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Sin biografía',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            ),

          const SizedBox(height: 24),

          // Stats row (placeholder - will be real in social_graph sprint)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStat(theme, '0', 'Posts'),
                _buildStat(theme, '0', 'Seguidores'),
                _buildStat(theme, '0', 'Siguiendo'),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: _buildActionButtons(context, ref, theme, userId, hasMatch),
          ),

          const SizedBox(height: 16),
          const Divider(),

          // Photos grid
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fotos',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                // Show user photos (read-only)
                _buildUserPhotosGrid(context, ref, theme, userId),
              ],
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildStat(ThemeData theme, String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    String userId,
    bool hasMatch,
  ) {
    if (hasMatch) {
      // Has match: show Chat button prominently
      return Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                // Navigate to chat with this match
                // We need to find the matchId first
                final matchesAsync = ref.read(matchesProvider);
                matchesAsync.whenData((matches) {
                  final match = matches.firstWhere(
                    (m) => m.participants.contains(userId),
                  );
                  // Navigate to chat room
                  context.push(RoutePaths.chatThreadPath(match.id));
                });
              },
              icon: const Icon(Icons.chat_bubble),
              label: const Text('Chatear'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Secondary action: View profile on Discovery/Unmatch
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                context.go(RoutePaths.discovery);
              },
              icon: const Icon(Icons.explore),
              label: const Text('Descubrir'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      );
    }

    // No match: show Discover button or Follow (future)
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              context.go(RoutePaths.discovery);
            },
            icon: const Icon(Icons.explore),
            label: const Text('Descubrir'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Aún no hay match',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildUserPhotosGrid(
    BuildContext context,
    WidgetRef ref,
    ThemeData theme,
    String userId,
  ) {
    final photosAsync = ref.watch(userPhotosProvider(userId));

    return photosAsync.when(
      data: (photos) {
        if (photos.isEmpty) {
          return Container(
            height: 120,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.photo_library_outlined,
                    size: 40,
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sin fotos',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Sort by order
        final sortedPhotos = [...photos]
          ..sort((a, b) => a.order.compareTo(b.order));

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
          ),
          itemCount: sortedPhotos.length,
          itemBuilder: (context, index) {
            final photo = sortedPhotos[index];
            return GestureDetector(
              onTap: () {
                // TODO: Open photo viewer (fullscreen gallery)
                _showPhotoViewer(context, sortedPhotos, index);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                  border: photo.isPrimary
                      ? Border.all(color: theme.colorScheme.primary, width: 2)
                      : null,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(photo.downloadUrl, fit: BoxFit.cover),
                      if (photo.isPrimary)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Principal',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, _) => Container(
        height: 120,
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(
            'Error al cargar fotos',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
        ),
      ),
    );
  }

  void _showPhotoViewer(
    BuildContext context,
    List<ProfilePhoto> photos,
    int initialIndex,
  ) {
    // TODO: Implement fullscreen photo viewer (PageView)
    // For now, just show a simple dialog
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Stack(
          children: [
            Image.network(photos[initialIndex].downloadUrl),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMoreOptions(BuildContext context, WidgetRef ref, String userId) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.flag_outlined),
              title: const Text('Reportar'),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Navigate to report page
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Funcionalidad de reportar próximamente'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: const Text('Bloquear'),
              onTap: () {
                Navigator.of(context).pop();
                // TODO: Block user
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Funcionalidad de bloqueo próximamente'),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel_outlined),
              title: const Text('Cancelar'),
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
