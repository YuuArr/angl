import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_result.dart';

/// Satu hasil analisis yang disimpan di HP.
class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.createdAt,
    required this.mode,
    required this.analysis,
    required this.photoPath,
    this.aspectRatio = 1,
  });

  final String id;
  final DateTime createdAt;
  final AnalysisMode mode;
  final PhotoAnalysis analysis;
  final String photoPath;

  /// Lebar dibagi tinggi foto.
  final double aspectRatio;
}

/// Riwayat analisis. Antarmuka ini memisahkan layar dari cara penyimpanan,
/// supaya nanti bisa diganti penyimpanan cloud tanpa mengubah layar.
abstract interface class HistoryStore {
  Future<List<HistoryEntry>> list();
  Future<HistoryEntry> add(
    PhotoAnalysis analysis,
    AnalysisMode mode,
    Uint8List jpeg, {
    double aspectRatio,
  });
  Future<void> remove(String id);
  Future<void> clear();
}

/// Riwayat di folder aplikasi: `history.json` berisi daftar, dan satu file
/// JPEG kecil per hasil.
class FileHistoryStore implements HistoryStore {
  FileHistoryStore(
    this.directory, {
    this.maxEntries = 30,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Directory directory;
  final int maxEntries;
  final DateTime Function() _now;

  File get _index => File('${directory.path}/history.json');

  @override
  Future<List<HistoryEntry>> list() async {
    if (!await _index.exists()) return const [];
    try {
      final raw = jsonDecode(await _index.readAsString());
      if (raw is! List) return const [];
      final entries = raw.map(_fromJson).whereType<HistoryEntry>().toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return List.unmodifiable(entries);
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<HistoryEntry> add(
    PhotoAnalysis analysis,
    AnalysisMode mode,
    Uint8List jpeg, {
    double aspectRatio = 1,
  }) async {
    await directory.create(recursive: true);
    final createdAt = _now();
    final id = createdAt.microsecondsSinceEpoch.toString();
    final photo = File('${directory.path}/photo_$id.jpg');
    await photo.writeAsBytes(jpeg, flush: true);
    final entry = HistoryEntry(
      id: id,
      createdAt: createdAt,
      mode: mode,
      analysis: analysis,
      photoPath: photo.path,
      aspectRatio: aspectRatio,
    );

    final all = [entry, ...await list()];
    final kept = all.take(maxEntries).toList();
    for (final old in all.skip(maxEntries)) {
      await _deletePhoto(old);
    }
    await _write(kept);
    return entry;
  }

  @override
  Future<void> remove(String id) async {
    final all = await list();
    for (final e in all.where((e) => e.id == id)) {
      await _deletePhoto(e);
    }
    await _write(all.where((e) => e.id != id).toList());
  }

  @override
  Future<void> clear() async {
    for (final e in await list()) {
      await _deletePhoto(e);
    }
    await _write(const []);
  }

  Future<void> _write(List<HistoryEntry> entries) async {
    await directory.create(recursive: true);
    final tmp = File('${_index.path}.tmp');
    await tmp.writeAsString(jsonEncode(entries.map(_toJson).toList()));
    await tmp.rename(_index.path);
  }

  Future<void> _deletePhoto(HistoryEntry e) async {
    try {
      await File(e.photoPath).delete();
    } on FileSystemException {
      // Sudah tidak ada.
    }
  }

  // Nama file saja, karena folder aplikasi bisa berpindah (misalnya di iOS).
  static Map<String, Object?> _toJson(HistoryEntry e) => {
    'id': e.id,
    'createdAt': e.createdAt.toIso8601String(),
    'mode': e.mode.wire,
    'aspect': e.aspectRatio,
    'photo': e.photoPath.split('/').last,
    'analysis': e.analysis.toJson(),
  };

  HistoryEntry? _fromJson(Object? raw) {
    if (raw case {
      'id': final String id,
      'createdAt': final String createdAt,
      'mode': final String mode,
      'photo': final String photo,
      'analysis': final Map<String, Object?> analysis,
    }) {
      final date = DateTime.tryParse(createdAt);
      if (date == null) return null;
      try {
        return HistoryEntry(
          id: id,
          createdAt: date,
          mode: AnalysisMode.values.firstWhere(
            (m) => m.wire == mode,
            orElse: () => AnalysisMode.landscape,
          ),
          analysis: PhotoAnalysis.fromJson(analysis),
          photoPath: '${directory.path}/${photo.split('/').last}',
          aspectRatio: switch (raw['aspect']) {
            final num a when a > 0 => a.toDouble(),
            _ => 1,
          },
        );
      } on FormatException {
        return null;
      }
    }
    return null;
  }
}
