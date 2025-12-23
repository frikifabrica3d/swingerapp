import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Permission status enum (domain-friendly).
enum AppPermissionStatus {
  /// Permission is granted.
  granted,

  /// Permission is denied but can be requested again.
  denied,

  /// Permission is permanently denied (user must go to settings).
  permanentlyDenied,

  /// Permission is restricted by the system (e.g., parental controls).
  restricted,

  /// Permission status is unknown.
  unknown,
}

/// Result of a permission request.
class PermissionRequestResult {
  const PermissionRequestResult({
    required this.permission,
    required this.status,
    this.shouldShowRationale = false,
  });

  /// The permission that was requested.
  final Permission permission;

  /// The resulting status.
  final AppPermissionStatus status;

  /// Whether to show rationale before requesting.
  final bool shouldShowRationale;

  /// Whether permission is granted.
  bool get isGranted => status == AppPermissionStatus.granted;

  /// Whether user needs to go to settings.
  bool get needsSettings => status == AppPermissionStatus.permanentlyDenied;
}

/// Service for managing app permissions.
/// Provides a clean API for requesting and checking permissions.
class PermissionsService {
  const PermissionsService();

  // ============ Camera Permission ============

  /// Check camera permission status.
  Future<AppPermissionStatus> checkCamera() async {
    return _mapStatus(await Permission.camera.status);
  }

  /// Request camera permission.
  Future<PermissionRequestResult> requestCamera() async {
    final status = await Permission.camera.request();
    return PermissionRequestResult(
      permission: Permission.camera,
      status: _mapStatus(status),
    );
  }

  // ============ Photos/Gallery Permission ============

  /// Check photos permission status.
  /// Uses appropriate permission based on platform.
  Future<AppPermissionStatus> checkPhotos() async {
    final permission = await _getPhotosPermission();
    return _mapStatus(await permission.status);
  }

  /// Request photos permission.
  Future<PermissionRequestResult> requestPhotos() async {
    final permission = await _getPhotosPermission();
    final status = await permission.request();
    return PermissionRequestResult(
      permission: permission,
      status: _mapStatus(status),
    );
  }

  /// Get the appropriate photos permission for the platform.
  Future<Permission> _getPhotosPermission() async {
    // On Android 13+ (API 33+), use photos permission
    // On older Android and iOS, use storage/photos
    return Permission.photos;
  }

  // ============ Combined Camera + Photos ============

  /// Request both camera and photos permissions.
  /// Returns a map of permission to status.
  Future<Map<Permission, AppPermissionStatus>> requestCameraAndPhotos() async {
    final statuses = await [Permission.camera, Permission.photos].request();

    return statuses.map((key, value) => MapEntry(key, _mapStatus(value)));
  }

  /// Check if camera and photos are both granted.
  Future<bool> hasCameraAndPhotosPermission() async {
    final camera = await checkCamera();
    final photos = await checkPhotos();
    return camera == AppPermissionStatus.granted &&
        photos == AppPermissionStatus.granted;
  }

  // ============ Open Settings ============

  /// Open app settings for the user to grant permissions manually.
  Future<bool> openSettings() async {
    return await openAppSettings();
  }

  // ============ Helpers ============

  /// Map permission_handler status to app status.
  AppPermissionStatus _mapStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
      case PermissionStatus.limited:
        return AppPermissionStatus.granted;
      case PermissionStatus.denied:
        return AppPermissionStatus.denied;
      case PermissionStatus.permanentlyDenied:
        return AppPermissionStatus.permanentlyDenied;
      case PermissionStatus.restricted:
        return AppPermissionStatus.restricted;
      case PermissionStatus.provisional:
        return AppPermissionStatus.granted;
    }
  }

  /// Show permission rationale dialog.
  ///
  /// Returns true if user wants to proceed with permission request.
  Future<bool> showRationaleDialog({
    required BuildContext context,
    required String title,
    required String message,
    String continueLabel = 'Continuar',
    String cancelLabel = 'Cancelar',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(continueLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  /// Show dialog to open settings.
  ///
  /// Returns true if user opened settings.
  Future<bool> showSettingsDialog({
    required BuildContext context,
    required String title,
    required String message,
    String openSettingsLabel = 'Abrir ajustes',
    String cancelLabel = 'Cancelar',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context, true);
              await openSettings();
            },
            child: Text(openSettingsLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

/// Provider for PermissionsService.
final permissionsServiceProvider = Provider<PermissionsService>((ref) {
  return const PermissionsService();
});

/// Provider for camera permission status.
final cameraPermissionProvider = FutureProvider<AppPermissionStatus>((
  ref,
) async {
  final service = ref.watch(permissionsServiceProvider);
  return service.checkCamera();
});

/// Provider for photos permission status.
final photosPermissionProvider = FutureProvider<AppPermissionStatus>((
  ref,
) async {
  final service = ref.watch(permissionsServiceProvider);
  return service.checkPhotos();
});
