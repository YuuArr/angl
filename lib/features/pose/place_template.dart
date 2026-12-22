import 'dart:math';
import 'dart:ui';

import 'package:angl/features/pose/skeleton.dart';

/// Panjang badan (bahu ke pinggul) contoh pose bila belum ada orang,
/// sebagai bagian dari tinggi gambar.
const double _defaultTorsoFraction = 0.17;

/// Posisi pinggul contoh pose bila belum ada orang, dari atas gambar.
const double _defaultHipFraction = 0.55;

/// Memindahkan dan menskalakan contoh pose supaya menempel di badan [live]:
/// titik tengah pinggul sama dan panjang badan sama.
/// Bila [live] tidak punya bahu dan pinggul, contoh diletakkan di tengah.
Skeleton placeTemplate(Skeleton template, Skeleton? live, Size image) {
  final tHip = template.hipCenter!;
  final tTorso = _distance(template.shoulderCenter!, tHip);

  final lHip = live?.hipCenter;
  final lShoulder = live?.shoulderCenter;
  final Point<double> anchor;
  final double torso;
  if (lHip != null && lShoulder != null) {
    anchor = lHip;
    torso = _distance(lShoulder, lHip);
  } else {
    anchor = Point(image.width / 2, image.height * _defaultHipFraction);
    torso = image.height * _defaultTorsoFraction;
  }

  final scale = torso / tTorso;
  return Skeleton({
    for (final MapEntry(key: j, value: p) in template.joints.entries)
      j: Point(
        anchor.x + (p.x - tHip.x) * scale,
        anchor.y + (p.y - tHip.y) * scale,
      ),
  });
}

double _distance(Point<double> a, Point<double> b) => a.distanceTo(b);
