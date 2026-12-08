import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

// Uses a conditional import so native builds use dart:io file storage
// while web builds safely fall back to in-memory/base64 image handling.
import 'local_image_stub.dart'
    if (dart.library.io) 'local_image_io.dart' as platform_image;

/// Handles picking, loading, and storing custom product photos across platforms.
class ProductImageStorage {
  ProductImageStorage._();

  /// Reads bytes from the picked camera/gallery [XFile] and copies the photo
  /// into permanent app storage on native platforms.
  static Future<({String path, Uint8List bytes})> savePickedImage(
    XFile picked,
  ) async {
    final bytes = await picked.readAsBytes();
    var savedPath = '';
    try {
      savedPath = await platform_image.persistImageBytes(bytes, picked.name);
    } catch (_) {
      savedPath = '';
    }
    return (path: savedPath, bytes: bytes);
  }

  /// Renders a product photo stored on the local filesystem.
  static Widget buildFileImage(
    String path, {
    required BoxFit fit,
    required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
  }) {
    return platform_image.buildLocalFileImage(
      path,
      fit: fit,
      errorBuilder: errorBuilder,
    );
  }

  /// Deletes a saved custom photo file when its product is edited or removed.
  static Future<void> deleteSavedImage(String path) {
    return platform_image.deleteLocalImageIfCustom(path);
  }
}
