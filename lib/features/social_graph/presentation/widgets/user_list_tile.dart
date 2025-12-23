import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../profile/presentation/providers/user_profile_provider.dart';

/// Widget for displaying a user in a list (followers/following).
/// Shows avatar, display name, and optionally a follow/unfollow button.
class UserListTile extends ConsumerWidget {
  const UserListTile({
    required this.uid,
    this.trailing,
    super.key,
  });

  final String uid;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider(uid));

    return profileAsync.when(
      loading: () => const ListTile(
        leading: CircleAvatar(child: CircularProgressIndicator()),
        title: Text('Cargando...'),
      ),
      error: (error, stack) => ListTile(
        leading: const CircleAvatar(child: Icon(Icons.error)),
        title: Text('Error: $error'),
      ),
      data: (profile) {
        if (profile == null) {
          return const ListTile(
            leading: CircleAvatar(child: Icon(Icons.person_off)),
            title: Text('Usuario no encontrado'),
          );
        }

        return ListTile(
          leading: CircleAvatar(
            backgroundImage: profile.photoUrl != null
                ? NetworkImage(profile.photoUrl!)
                : null,
            child: profile.photoUrl == null
                ? Text(
                    profile.displayName.isNotEmpty
                        ? profile.displayName[0].toUpperCase()
                        : '?',
                  )
                : null,
          ),
          title: Text(
            profile.displayName,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: profile.bio != null && profile.bio!.isNotEmpty
              ? Text(
                  profile.bio!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: trailing,
          onTap: () {
            context.push('/profile/$uid');
          },
        );
      },
    );
  }
}
