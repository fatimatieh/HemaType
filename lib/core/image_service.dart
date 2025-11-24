// lib/core/image_service.dart
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImageService {
  ImageService._();
  static final ImageService instance = ImageService._();

  final ImagePicker _picker = ImagePicker();

  Future<bool> _ensureMediaPermission() async {
    // Android 13+ uses READ_MEDIA_IMAGES; on older, storage permission is used
    final photos = await Permission.photos.request(); // maps to images on Android
    if (photos.isGranted) return true;

    // Fallback for Android 12 and below
    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  Future<bool> _ensureCameraPermission() async {
    final cam = await Permission.camera.request();
    return cam.isGranted;
  }

  /// Pick an image from the device gallery (recommended to verify the flow now)
  Future<File?> pickFromGallery() async {
    final ok = await _ensureMediaPermission();
    if (!ok) return null;

    final XFile? x = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1600,
      maxHeight: 1600,
      requestFullMetadata: false,
    );
    return x == null ? null : File(x.path);
  }

  /// NOTE: We'll switch to an in-app camera in Step B.
  /// For now, this method only checks permission; don't use it until Step B.
  Future<File?> captureFromCamera() async {
    final ok = await _ensureCameraPermission();
    if (!ok) return null;

    // We'll replace this with our in-app camera page in Step B.
    // Return null to avoid launching the unstable external camera.
    return null;
  }
}
