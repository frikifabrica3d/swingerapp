import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Service for picking images from camera or gallery.
class ImagePickerService {
  ImagePickerService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Pick image from gallery.
  /// Returns the file path or null if cancelled.
  Future<String?> pickFromGallery({
    int maxWidth = 1024,
    int maxHeight = 1024,
    int imageQuality = 85,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: imageQuality,
      );
      return image?.path;
    } catch (e) {
      return null;
    }
  }

  /// Pick image from camera.
  /// Returns the file path or null if cancelled.
  Future<String?> pickFromCamera({
    int maxWidth = 1024,
    int maxHeight = 1024,
    int imageQuality = 85,
    CameraDevice preferredCamera = CameraDevice.front,
  }) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: maxWidth.toDouble(),
        maxHeight: maxHeight.toDouble(),
        imageQuality: imageQuality,
        preferredCameraDevice: preferredCamera,
      );
      return image?.path;
    } catch (e) {
      return null;
    }
  }

  /// Check if camera is available.
  bool isCameraAvailable() {
    try {
      return _picker.supportsImageSource(ImageSource.camera);
    } catch (e) {
      return false;
    }
  }
}

/// Provider for ImagePickerService.
final imagePickerServiceProvider = Provider<ImagePickerService>((ref) {
  return ImagePickerService();
});
