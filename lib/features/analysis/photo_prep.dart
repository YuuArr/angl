import 'dart:io';

import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/analysis/photo_prep_core.dart';
import 'package:flutter/foundation.dart';

export 'package:angl/features/analysis/photo_prep_core.dart' show PreparedPhoto;

/// Memperkecil foto di [path] di isolate terpisah.
Future<PreparedPhoto?> prepareForUpload(String path) => compute(_prepare, path);

/// Memotong foto resolusi penuh di [path] sesuai [crop].
Future<Uint8List?> cropFullResolution(String path, NormalizedCrop crop) =>
    compute(_crop, (path, crop.x, crop.y, crop.w, crop.h));

PreparedPhoto? _prepare(String path) =>
    prepareBytes(File(path).readAsBytesSync());

Uint8List? _crop((String, double, double, double, double) args) {
  final (path, x, y, w, h) = args;
  return cropBytes(File(path).readAsBytesSync(), NormalizedCrop(x, y, w, h));
}
