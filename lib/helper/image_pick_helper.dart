import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:permission_handler/permission_handler.dart';

/// Gallery/camera picking without broad READ_MEDIA_* permissions.
/// Uses Android Photo Picker on modern Android; camera still needs CAMERA.
class ImagePickHelper {
  ImagePickHelper._();

  static bool _photoPickerConfigured = false;

  /// Call once at app startup (e.g. from main).
  static void configureAndroidPhotoPicker() {
    if (_photoPickerConfigured) return;
    if (Platform.isAndroid) {
      final ImagePickerPlatform implementation = ImagePickerPlatform.instance;
      if (implementation is ImagePickerAndroid) {
        implementation.useAndroidPhotoPicker = true;
      }
    }
    _photoPickerConfigured = true;
  }

  static Future<bool> ensureCameraPermission() async {
    if (!Platform.isAndroid && !Platform.isIOS) return true;
    var status = await Permission.camera.status;
    if (status.isGranted) return true;
    status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Storage only needed on older Android when not using Photo Picker fallbacks.
  static Future<bool> ensureLegacyGalleryPermission() async {
    if (!Platform.isAndroid) return true;
    final android = await DeviceInfoPlugin().androidInfo;
    if (android.version.sdkInt >= 33) {
      // Photo Picker — no READ_MEDIA required.
      return true;
    }
    var status = await Permission.storage.status;
    if (status.isGranted) return true;
    status = await Permission.storage.request();
    return status.isGranted || status.isLimited;
  }

  static Future<XFile?> pickImage({
    required ImageSource source,
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    configureAndroidPhotoPicker();

    if (source == ImageSource.camera) {
      if (!await ensureCameraPermission()) {
        if (kDebugMode) print('Camera permission denied');
        return null;
      }
    } else {
      if (!await ensureLegacyGalleryPermission()) {
        if (kDebugMode) print('Gallery storage permission denied (legacy)');
        // Still try Photo Picker / GET_CONTENT — often works without grant.
      }
    }

    return ImagePicker().pickImage(
      source: source,
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }

  static Future<List<XFile>> pickMultiImage({
    int imageQuality = 80,
    double? maxWidth,
    double? maxHeight,
  }) async {
    configureAndroidPhotoPicker();
    await ensureLegacyGalleryPermission();
    return ImagePicker().pickMultiImage(
      imageQuality: imageQuality,
      maxWidth: maxWidth,
      maxHeight: maxHeight,
    );
  }
}
