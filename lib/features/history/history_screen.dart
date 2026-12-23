import 'dart:async';
import 'dart:io';

import 'package:angl/features/analysis/analysis_view.dart';
import 'package:angl/features/history/history_store.dart';
import 'package:angl/features/pose/pose_overlay.dart';
import 'package:material_ui/material_ui.dart';

String _date(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final l = d.toLocal();
  return '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}:${two(l.minute)}';
}

/// Daftar hasil analisis yang tersimpan di HP.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.store});

  final HistoryStore store;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<HistoryEntry>? _entries;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final entries = await widget.store.list();
    if (mounted) setState(() => _entries = entries);
  }

  Future<void> _remove(HistoryEntry e) async {
    await widget.store.remove(e.id);
    await _reload();
  }

  Future<void> _clear() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text(
          'Foto dan hasil analisis di riwayat akan dihapus '
          'dari HP. Foto di galeri tidak ikut terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (sure ?? false) {
      await widget.store.clear();
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat analisis'),
        actions: [
          if (entries != null && entries.isNotEmpty)
            IconButton(
              tooltip: 'Hapus semua',
              onPressed: _clear,
              icon: const Icon(Icons.delete_sweep),
            ),
        ],
      ),
      body: switch (entries) {
        null => const Center(child: CircularProgressIndicator()),
        [] => const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Belum ada riwayat. Tekan tombol ✨ di kamera untuk '
              'menganalisis foto.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        _ => ListView.separated(
          itemCount: entries.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final e = entries[i];
            return Dismissible(
              key: ValueKey(e.id),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red.shade900,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete),
              ),
              onDismissed: (_) => unawaited(_remove(e)),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    File(e.photoPath),
                    width: 56,
                    height: 56,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const Icon(Icons.broken_image, size: 40),
                  ),
                ),
                title: Text(e.analysis.summary, maxLines: 2),
                subtitle: Text('${e.mode.label} · ${_date(e.createdAt)}'),
                trailing: Text(
                  '${e.analysis.score}',
                  style: TextStyle(
                    color: scoreColor(e.analysis.score.toDouble()),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => HistoryDetailScreen(entry: e),
                  ),
                ),
              ),
            );
          },
        ),
      },
    );
  }
}

class HistoryDetailScreen extends StatelessWidget {
  const HistoryDetailScreen({super.key, required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_date(entry.createdAt))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CroppedPhoto(
              image: FileImage(File(entry.photoPath)),
              aspectRatio: entry.aspectRatio,
              crop: entry.analysis.crop,
            ),
          ),
          const SizedBox(height: 16),
          AnalysisDetails(analysis: entry.analysis),
        ],
      ),
    );
  }
}
