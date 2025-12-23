import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/profile_repository.dart';
import 'my_profile_provider.dart';

/// Parameters for completing profile from UI.
class CompleteProfileFormParams {
  const CompleteProfileFormParams({
    required this.fullName,
    required this.username,
    required this.birthDate,
    required this.termsAccepted,
    required this.privacyAccepted,
    required this.legalNoticeAccepted,
    this.marketingOptIn = false,
    this.cookiesAccepted = false,
  });

  final String fullName;
  final String username;
  final DateTime birthDate;
  final bool termsAccepted;
  final bool privacyAccepted;
  final bool legalNoticeAccepted;
  final bool marketingOptIn;
  final bool cookiesAccepted;

  CompleteProfileParams toRepositoryParams() {
    return CompleteProfileParams(
      fullName: fullName,
      username: username,
      birthDate: birthDate,
      termsAccepted: termsAccepted,
      privacyAccepted: privacyAccepted,
      legalNoticeAccepted: legalNoticeAccepted,
      marketingOptIn: marketingOptIn,
      cookiesAccepted: cookiesAccepted,
    );
  }
}

/// UI state for profile operations.
sealed class ProfileUiState {
  const ProfileUiState();
}

class ProfileUiInitial extends ProfileUiState {
  const ProfileUiInitial();
}

class ProfileUiLoading extends ProfileUiState {
  const ProfileUiLoading([this.message]);
  final String? message;
}

class ProfileUiSuccess extends ProfileUiState {
  const ProfileUiSuccess([this.message]);
  final String? message;
}

class ProfileUiError extends ProfileUiState {
  const ProfileUiError(this.message, [this.field]);
  final String message;
  final String? field;
}

/// Controller for profile UI actions.
class ProfileController extends StateNotifier<ProfileUiState> {
  ProfileController(this._repository, this._ref)
    : super(const ProfileUiInitial());

  final ProfileRepository _repository;
  final Ref _ref;

  /// Completes an incomplete profile.
  Future<bool> completeProfile(CompleteProfileFormParams formParams) async {
    state = const ProfileUiLoading('Saving profile...');

    // Get current user's uid from auth state
    final myProfile = _ref.read(myProfileProvider).valueOrNull;
    if (myProfile == null) {
      state = const ProfileUiError('Not signed in. Please sign in again.');
      return false;
    }

    final result = await _repository.completeProfile(
      uid: myProfile.uid,
      params: formParams.toRepositoryParams(),
    );

    switch (result) {
      case ProfileSuccess():
        state = const ProfileUiSuccess('Profile completed!');
        // Invalidate profile to force refresh
        _ref.invalidate(myProfileProvider);
        return true;
      case ProfileError(:final message, :final code):
        if (code == 'username-taken') {
          state = ProfileUiError(message, 'username');
        } else {
          state = ProfileUiError(message);
        }
        return false;
    }
  }

  /// Updates profile fields.
  Future<bool> updateProfile({
    String? fullName,
    String? bio,
    String? photoUrl,
  }) async {
    state = const ProfileUiLoading('Updating profile...');

    final myProfile = _ref.read(myProfileProvider).valueOrNull;
    if (myProfile == null) {
      state = const ProfileUiError('Not signed in. Please sign in again.');
      return false;
    }

    final result = await _repository.updateProfile(
      uid: myProfile.uid,
      fullName: fullName,
      bio: bio,
      photoUrl: photoUrl,
    );

    switch (result) {
      case ProfileSuccess():
        state = const ProfileUiSuccess('Profile updated!');
        return true;
      case ProfileError(:final message):
        state = ProfileUiError(message);
        return false;
    }
  }

  void reset() {
    state = const ProfileUiInitial();
  }
}

/// Provider for profile controller.
final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileUiState>((ref) {
      final repository = ref.watch(profileRepositoryProvider);
      return ProfileController(repository, ref);
    });
