import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/analysis/analysis_view.dart';
import 'package:angl/features/analysis/consent.dart';
import 'package:angl/features/analysis/photo_prep.dart';
import 'package:angl/features/camera/photo_capture.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:gal/gal.dart';
import 'package:material_ui/material_ui.dart';

/// Setelah selama ini tanpa jawaban, beri tahu bahwa server mungkin sedang
/// bangun dari tidur (paket hosting gratis).
const Duration _slowNotice = Duration(seconds: 8);

/// Menganalisis satu foto dengan AI dan menampilkan saran serta potongan.
/// Foto sementara di [photoPath] dihapus saat layar ditutup.
class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({
    super.key,
    required this.photoPath,
    required this.client,
    this.initialMode = AnalysisMode.landscape,
    this.history,
  });

  final String photoPath;
  final AnalysisClient client;
  final AnalysisMode initialMode;

  /// Tempat menyimpan hasil yang berhasil. Null berarti tidak disimpan.
  final Future<HistoryStore>? history;

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  late AnalysisMode _mode = widget.initialMode;
  PreparedPhoto? _photo;
  PhotoAnalysis? _analysis;
  String? _error;
  bool _loading = true;
  bool _slow = false;
  bool _saving = false;
  Timer? _slowTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_begin());
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    unawaited(_deleteTemp());
    super.dispose();
  }

  Future<void> _deleteTemp() async {
    try {
      await File(widget.photoPath).delete();
    } on FileSystemException {
      // Sudah terhapus atau tidak ada.
    }
  }

  Future<void> _begin() async {
    final agreed = await ensureAnalysisConsent(context);
    if (!mounted) return;
    if (!agreed) {
      Navigator.pop(context);
      return;
    }
    final photo = await prepareForUpload(widget.photoPath);
    if (!mounted) return;
    if (photo == null) {
      setState(() {
        _loading = false;
        _error = 'Foto tidak bisa dibaca.';
      });
      return;
    }
    setState(() => _photo = photo);
    await _analyze();
  }

  Future<void> _analyze() async {
    final photo = _photo;
    if (photo == null) return;
    setState(() {
      _loading = true;
      _slow = false;
      _error = null;
    });
    _slowTimer?.cancel();
    _slowTimer = Timer(_slowNotice, () {
      if (mounted) setState(() => _slow = true);
    });

    final mode = _mode;
    final outcome = await widget.client.analyze(photo.jpeg, mode);
    _slowTimer?.cancel();
    if (outcome case AnalysisSuccess(:final analysis)) {
      unawaited(_remember(analysis, mode, photo));
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      switch (outcome) {
        case AnalysisSuccess(:final analysis):
          _analysis = analysis;
        case AnalysisFailure(:final message):
          _error = message;
      }
    });
  }

  Future<void> _remember(
    PhotoAnalysis analysis,
    AnalysisMode mode,
    PreparedPhoto photo,
  ) async {
    final history = widget.history;
    if (history == null) return;
    try {
      await (await history).add(
        analysis,
        mode,
        photo.jpeg,
        aspectRatio: photo.width / photo.height,
      );
    } on FileSystemException catch (e) {
      debugPrint('Riwayat gagal disimpan: ${e.message}');
    }
  }

  void _setMode(AnalysisMode mode) {
    if (mode == _mode || _loading) return;
    setState(() => _mode = mode);
    unawaited(_analyze());
  }

  Future<void> _save({required bool cropped}) async {
    final crop = _analysis?.crop;
    setState(() => _saving = true);
    try {
      if (cropped && crop != null) {
        final Uint8List? bytes = await cropFullResolution(
          widget.photoPath,
          crop,
        );
        if (bytes == null) {
          _toast('Foto tidak bisa dipotong.');
          return;
        }
        await Gal.putImageBytes(bytes, album: albumName);
      } else {
        await Gal.putImage(widget.photoPath, album: albumName);
      }
      _toast('Tersimpan di galeri (album $albumName).');
    } on GalException catch (e) {
      _toast('Foto gagal disimpan: ${e.type.message}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final analysis = _analysis;
    return Scaffold(
      appBar: AppBar(title: const Text('Analisis foto')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<AnalysisMode>(
            segments: [
              for (final m in AnalysisMode.values)
                ButtonSegment(value: m, label: Text(m.label)),
            ],
            selected: {_mode},
            showSelectedIcon: false,
            onSelectionChanged: (s) => _setMode(s.first),
          ),
          const SizedBox(height: 16),
          if (photo != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CroppedPhoto(
                image: MemoryImage(photo.jpeg),
                aspectRatio: photo.width / photo.height,
                crop: _loading ? null : analysis?.crop,
              ),
            ),
          const SizedBox(height: 16),
          if (_loading) _Loading(slow: _slow),
          if (!_loading && _error != null)
            _ErrorBox(message: _error!, onRetry: _analyze),
          if (!_loading && _error == null && analysis != null) ...[
            AnalysisDetails(analysis: analysis),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (analysis.crop != null)
                  FilledButton.icon(
                    onPressed: _saving ? null : () => _save(cropped: true),
                    icon: const Icon(Icons.crop),
                    label: const Text('Simpan versi crop'),
                  ),
                OutlinedButton.icon(
                  onPressed: _saving ? null : () => _save(cropped: false),
                  icon: const Icon(Icons.save_alt),
                  label: const Text('Simpan foto asli'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading({required this.slow});

  final bool slow;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 12),
        Text(
          slow
              ? 'Server sedang bangun, bisa sampai satu menit…'
              : 'AI sedang menilai foto…',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    );
  }
}
