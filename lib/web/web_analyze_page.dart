import 'dart:async';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/analysis/analysis_view.dart';
import 'package:angl/features/analysis/consent.dart';
import 'package:angl/features/analysis/photo_prep_core.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Unggah foto dari perangkat lalu nilai dengan AI (versi web).
class WebAnalyzePage extends StatefulWidget {
  const WebAnalyzePage({super.key, required this.client});

  final AnalysisClient client;

  @override
  State<WebAnalyzePage> createState() => _WebAnalyzePageState();
}

class _WebAnalyzePageState extends State<WebAnalyzePage> {
  final ImagePicker _picker = ImagePicker();
  AnalysisMode _mode = AnalysisMode.landscape;
  PreparedPhoto? _photo;
  PhotoAnalysis? _analysis;
  String? _error;
  bool _loading = false;

  Future<void> _pick() async {
    if (!widget.client.isConfigured) {
      setState(() => _error = 'Layanan AI belum diatur di versi web ini.');
      return;
    }
    final agreed = await ensureAnalysisConsent(context);
    if (!agreed) return;
    final XFile? file;
    try {
      file = await _picker.pickImage(source: ImageSource.gallery);
    } on PlatformException catch (e) {
      setState(() => _error = 'Foto tidak bisa dipilih (${e.code}).');
      return;
    }
    if (file == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _analysis = null;
    });
    final bytes = await file.readAsBytes();
    final photo = await compute(prepareBytes, bytes);
    if (!mounted) return;
    if (photo == null) {
      setState(() {
        _loading = false;
        _error = 'File ini bukan foto yang bisa dibaca (pakai JPEG atau PNG).';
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
      _error = null;
    });
    final outcome = await widget.client.analyze(photo.jpeg, _mode);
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

  void _setMode(AnalysisMode mode) {
    if (mode == _mode || _loading) return;
    setState(() => _mode = mode);
    if (_photo != null) unawaited(_analyze());
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    final analysis = _analysis;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
      children: [
        Text(
          'FIND YOUR BEST ANGLE',
          style: text.labelSmall?.copyWith(color: AnglColors.orange),
        ),
        const SizedBox(height: 8),
        SunsetText('Nilai fotomu dengan AI', style: text.displaySmall),
        const SizedBox(height: 10),
        Text(
          'Pilih foto, lalu Angl memberi skor estetika, saran komposisi, '
          'dan potongan yang disarankan.',
          style: text.bodyLarge?.copyWith(color: AnglColors.muted),
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                if (photo == null) ...[
                  const SunsetBadge(icon: Icons.add_photo_alternate, size: 60),
                  const SizedBox(height: 14),
                  Text('Unggah foto JPEG atau PNG', style: text.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Foto diperkecil dan metadatanya dibuang sebelum dikirim.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 18),
                ] else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: CroppedPhoto(
                      image: MemoryImage(photo.jpeg),
                      aspectRatio: photo.width / photo.height,
                      crop: _loading ? null : analysis?.crop,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in AnalysisMode.values)
                      ChoiceChip(
                        label: Text(m.label),
                        selected: m == _mode,
                        showCheckmark: false,
                        onSelected: (_) => _setMode(m),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: _loading ? null : _pick,
                  icon: const Icon(Icons.upload),
                  label: Text(photo == null ? 'Pilih foto' : 'Pilih foto lain'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        if (_loading)
          const Column(
            children: [
              CircularProgressIndicator(color: AnglColors.orange),
              SizedBox(height: 12),
              Text('AI sedang menilai foto…'),
            ],
          ),
        if (!_loading && _error != null)
          Text(
            _error!,
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: AnglColors.amber),
          ),
        if (!_loading && _error == null && analysis != null)
          AnalysisDetails(analysis: analysis),
      ],
    );
  }
}
