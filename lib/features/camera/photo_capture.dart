import 'dart:io';

import 'package:angl/features/self_shoot/sharpness.dart';
import 'package:camera/camera.dart';
import 'package:gal/gal.dart';

const String albumName = 'Angl';

/// Mengambil [count] foto berturut-turut, menyimpan yang paling tajam ke
/// album [albumName], dan menghapus sisanya. Mengembalikan kalimat hasil.
///
/// Melempar [CameraException] atau [GalException] bila gagal.
Future<String> captureBest(CameraController controller, {int count = 1}) async {
  final paths = <String>[];
  for (var i = 0; i < count; i++) {
    paths.add((await controller.takePicture()).path);
  }

  final best = count == 1 ? 0 : (await pickSharpest(paths) ?? 0);
  await Gal.putImage(paths[best], album: albumName);
  for (final p in paths) {
    await _deleteQuietly(p);
  }

  return count == 1
      ? 'Tersimpan di galeri (album $albumName).'
      : 'Foto tersimpan. Dipilih yang paling tajam dari $count.';
}

Future<void> _deleteQuietly(String path) async {
  try {
    await File(path).delete();
  } on FileSystemException {
    // File sementara; sistem akan membersihkannya nanti.
  }
}
