import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angl/features/analysis/analysis_result.dart';
import 'package:http/http.dart' as http;

/// Alamat layanan AI, diisi saat build:
/// `--dart-define=ANGL_API_URL=https://...`.
const String configuredApiUrl = String.fromEnvironment('ANGL_API_URL');

/// Token aplikasi untuk layanan AI. Bukan rahasia sungguhan (ada di APK),
/// hanya menyaring permintaan iseng.
const String configuredAppToken = String.fromEnvironment('ANGL_APP_TOKEN');

/// Server gratis bisa "tidur" dan butuh hampir satu menit untuk bangun.
const Duration _defaultTimeout = Duration(seconds: 90);

enum AnalysisMode {
  landscape('landscape', 'Pemandangan'),
  portrait('portrait', 'Potret');

  const AnalysisMode(this.wire, this.label);

  final String wire;
  final String label;
}

sealed class AnalysisOutcome {
  const AnalysisOutcome();
}

final class AnalysisSuccess extends AnalysisOutcome {
  const AnalysisSuccess(this.analysis);
  final PhotoAnalysis analysis;
}

final class AnalysisFailure extends AnalysisOutcome {
  const AnalysisFailure(this.message);
  final String message;
}

/// Mengirim foto ke layanan analisis Angl.
class AnalysisClient {
  AnalysisClient({
    this.baseUrl = configuredApiUrl,
    this.appToken = configuredAppToken,
    http.Client? httpClient,
    this.timeout = _defaultTimeout,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final String appToken;
  final Duration timeout;
  final http.Client _http;

  /// True bila alamat sudah diisi dan aman (HTTPS, atau jaringan lokal
  /// untuk uji coba).
  bool get isConfigured {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null || baseUrl.isEmpty || uri.host.isEmpty) return false;
    if (uri.scheme == 'https') return true;
    return uri.scheme == 'http' && _isLocal(uri.host);
  }

  Future<AnalysisOutcome> analyze(List<int> jpeg, AnalysisMode mode) async {
    if (!isConfigured) {
      return const AnalysisFailure('Layanan AI belum diatur di aplikasi ini.');
    }
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final request = http.MultipartRequest('POST', Uri.parse('$base/v1/analyze'))
      ..fields['mode'] = mode.wire
      ..files.add(
        http.MultipartFile.fromBytes('image', jpeg, filename: 'photo.jpg'),
      );
    if (appToken.isNotEmpty) request.headers['X-Angl-Token'] = appToken;

    try {
      final streamed = await _http.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed)
          .timeout(timeout);
      return _read(response);
    } on TimeoutException {
      return const AnalysisFailure(
        'Server terlalu lama menjawab. Coba lagi sebentar lagi.',
      );
    } on SocketException {
      return const AnalysisFailure(
        'Tidak ada koneksi internet. Analisis butuh internet.',
      );
    } on http.ClientException {
      return const AnalysisFailure(
        'Gagal menghubungi server. Periksa koneksi internet.',
      );
    }
  }

  AnalysisOutcome _read(http.Response response) {
    final Object? body;
    try {
      body = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      return AnalysisFailure(
        'Server memberi jawaban yang tidak dikenali (${response.statusCode}).',
      );
    }
    if (body case {'success': true, 'data': final Map<String, Object?> data}) {
      try {
        return AnalysisSuccess(PhotoAnalysis.fromJson(data));
      } on FormatException {
        return const AnalysisFailure('Hasil analisis tidak lengkap.');
      }
    }
    if (body case {'error': final String error}) return AnalysisFailure(error);
    return AnalysisFailure('Analisis gagal (${response.statusCode}).');
  }

  static bool _isLocal(String host) =>
      host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '10.0.2.2' ||
      host.startsWith('192.168.');
}
