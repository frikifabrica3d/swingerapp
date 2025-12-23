import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/profile_photo.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_user_profile.dart';
import 'photo_grid_provider.dart';

/// Provider for GetUserProfile use case.
final getUserProfileUseCaseProvider = Provider<GetUserProfileUseCase>((ref) {
  final repository = ref.watch(profileRepositoryProvider);
  return GetUserProfileUseCase(repository);
});

/// Provider para cargar el perfil de otro usuario.
/// [uid] - ID del usuario a cargar.
///
/// Uso: `ref.watch(userProfileProvider(uid))`
final userProfileProvider = FutureProvider.autoDispose
    .family<UserProfile?, String>((ref, uid) async {
      final useCase = ref.watch(getUserProfileUseCaseProvider);
      final result = await useCase(uid);

      return switch (result) {
        ProfileSuccess(:final data) => data,
        ProfileError(:final message) => throw Exception(message),
      };
    });

/// Provider para las fotos de un usuario específico (para ver perfil público).
/// [uid] - ID del usuario.
final userPhotosProvider = StreamProvider.autoDispose
    .family<List<ProfilePhoto>, String>((ref, uid) {
      final repository = ref.watch(profileRepositoryProvider);
      return repository.watchGridPhotos(uid: uid);
    });
