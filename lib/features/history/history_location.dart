import 'dart:io';

import 'package:angl/features/history/history_store.dart';
import 'package:path_provider/path_provider.dart';

/// Riwayat di folder dokumen aplikasi. Terhapus saat aplikasi dihapus.
Future<HistoryStore> openDeviceHistory() async {
  final docs = await getApplicationDocumentsDirectory();
  return FileHistoryStore(Directory('${docs.path}/history'));
}
