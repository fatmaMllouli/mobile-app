import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Native implementation for loading and persisting product images on disk.
Widget buildLocalFileImage(
  String path, {
  required BoxFit fit,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) {
  return Image.file(
    File(path),
    fit: fit,
    width: double.infinity,
    height: double.infinity,
    errorBuilder: errorBuilder,
  );
}

/// Copies picked photo bytes into `<appDocuments>/product_images/` so the
/// image stays available even after Android clears temporary camera cache.
Future<String> persistImageBytes(Uint8List bytes, String fileName) async {
  final docsDir = await getApplicationDocumentsDirectory();
  final imagesDir = Directory('${docsDir.path}${Platform.pathSeparator}product_images');
  if (!await imagesDir.exists()) {
    await imagesDir.create(recursive: true);
  }
  final ext = _safeExtension(fileName);
  final outPath =
      '${imagesDir.path}${Platform.pathSeparator}prod_${DateTime.now().microsecondsSinceEpoch}$ext';
  final file = File(outPath);
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

/// Removes a custom photo file from disk (ignoring built-in asset paths).
Future<void> deleteLocalImageIfCustom(String path) async {
  if (path.isEmpty || path.startsWith('assets/')) return;
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {
    // Ignore cleanup failures.
  }
}

String _safeExtension(String name) {
  final dot = name.lastIndexOf('.');
  if (dot < 0 || dot == name.length - 1) return '.jpg';
  final ext = name.substring(dot).toLowerCase();
  if (ext.length > 5 || !RegExp(r'^\.[a-z0-9]+$').hasMatch(ext)) {
    return '.jpg';
  }
  return ext;
}
