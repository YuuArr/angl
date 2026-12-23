import 'dart:math';

/// Aturan fotografi yang bisa disebut dalam saran AI.
enum PhotoRule {
  ruleOfThirds('rule_of_thirds', 'Rule of thirds'),
  horizon('horizon', 'Horizon'),
  leadingLines('leading_lines', 'Garis pengarah'),
  framing('framing', 'Bingkai alami'),
  depth('depth', 'Kedalaman'),
  symmetry('symmetry', 'Simetri'),
  skyGroundRatio('sky_ground_ratio', 'Langit dan tanah'),
  cleanBackground('clean_background', 'Background'),
  lighting('lighting', 'Cahaya'),
  headroom('headroom', 'Ruang di atas kepala'),
  cropJoints('crop_joints', 'Potongan badan'),
  subjectPlacement('subject_placement', 'Posisi objek'),
  focus('focus', 'Fokus'),
  negativeSpace('negative_space', 'Ruang kosong'),
  visualBalance('visual_balance', 'Keseimbangan visual'),
  ruleOfOdds('rule_of_odds', 'Jumlah ganjil'),
  patterns('patterns', 'Pola dan pengulangan'),
  fillFrame('fill_frame', 'Isi penuh bingkai'),
  cameraHeight('camera_height', 'Tinggi kamera'),
  lensDistortion('lens_distortion', 'Distorsi lensa'),
  verticalLines('vertical_lines', 'Garis tegak'),
  colorHarmony('color_harmony', 'Harmoni warna'),
  tonalContrast('tonal_contrast', 'Kontras terang-gelap'),
  subjectSeparation('subject_separation', 'Objek menonjol'),
  silhouette('silhouette', 'Siluet'),
  other('other', 'Lainnya');

  const PhotoRule(this.wire, this.label);

  /// Nama aturan dalam JSON dari server.
  final String wire;
  final String label;

  static PhotoRule fromWire(Object? value) =>
      values.firstWhere((r) => r.wire == value, orElse: () => other);
}

class Suggestion {
  const Suggestion({
    required this.rule,
    required this.message,
    required this.priority,
  });

  final PhotoRule rule;
  final String message;

  /// 1 paling penting, 3 paling kecil.
  final int priority;
}

/// Kotak potong dalam pecahan lebar dan tinggi foto.
class NormalizedCrop {
  const NormalizedCrop(this.x, this.y, this.w, this.h);

  final double x;
  final double y;
  final double w;
  final double h;

  /// Kotak dalam piksel, dijamin tetap di dalam gambar.
  Rectangle<int> toPixels(int width, int height) {
    final left = (x * width).round().clamp(0, width - 1);
    final top = (y * height).round().clamp(0, height - 1);
    final right = ((x + w) * width).round().clamp(left + 1, width);
    final bottom = ((y + h) * height).round().clamp(top + 1, height);
    return Rectangle(left, top, right - left, bottom - top);
  }

  Map<String, Object?> toJson() => {'x': x, 'y': y, 'w': w, 'h': h};

  @override
  bool operator ==(Object other) =>
      other is NormalizedCrop &&
      other.x == x &&
      other.y == y &&
      other.w == w &&
      other.h == h;

  @override
  int get hashCode => Object.hash(x, y, w, h);
}

/// Hasil analisis foto dari layanan AI.
class PhotoAnalysis {
  const PhotoAnalysis({
    required this.score,
    required this.summary,
    required this.strengths,
    required this.suggestions,
    required this.crop,
  });

  final int score;
  final String summary;
  final List<String> strengths;
  final List<Suggestion> suggestions;
  final NormalizedCrop? crop;

  /// Bentuk JSON yang sama dengan jawaban server, untuk disimpan di HP.
  Map<String, Object?> toJson() => {
    'score': score,
    'summary': summary,
    'strengths': strengths,
    'suggestions': [
      for (final s in suggestions)
        {'rule': s.rule.wire, 'message': s.message, 'priority': s.priority},
    ],
    'crop': crop?.toJson(),
  };

  factory PhotoAnalysis.fromJson(Map<String, Object?> json) {
    if (json case {
      'score': final num score,
      'summary': final String summary,
      'strengths': final List<Object?> strengths,
      'suggestions': final List<Object?> suggestions,
    }) {
      return PhotoAnalysis(
        score: score.round().clamp(0, 100),
        summary: summary,
        strengths: List.unmodifiable(strengths.whereType<String>()),
        suggestions: List.unmodifiable(suggestions.map(_suggestion)),
        crop: _crop(json['crop']),
      );
    }
    throw const FormatException('Hasil analisis tidak lengkap.');
  }

  static Suggestion _suggestion(Object? raw) {
    if (raw case {
      'rule': final Object? rule,
      'message': final String message,
      'priority': final num priority,
    }) {
      return Suggestion(
        rule: PhotoRule.fromWire(rule),
        message: message,
        priority: priority.round().clamp(1, 3),
      );
    }
    throw const FormatException('Saran tidak lengkap.');
  }

  static NormalizedCrop? _crop(Object? raw) {
    if (raw case {
      'x': final num x,
      'y': final num y,
      'w': final num w,
      'h': final num h,
    }) {
      return NormalizedCrop(
        x.toDouble(),
        y.toDouble(),
        w.toDouble(),
        h.toDouble(),
      );
    }
    return null;
  }
}
