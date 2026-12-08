import 'dart:typed_data';

import 'package:flutter/widgets.dart';

/// Web/fallback stub for local filesystem image loading.
Widget buildLocalFileImage(
  String path, {
  required BoxFit fit,
  required Widget Function(BuildContext, Object, StackTrace?) errorBuilder,
}) {
  return Builder(
    builder: (context) => errorBuilder(context, 'Unsupported local file', null),
  );
}

Future<String> persistImageBytes(Uint8List bytes, String fileName) async => '';

Future<void> deleteLocalImageIfCustom(String path) async {}
