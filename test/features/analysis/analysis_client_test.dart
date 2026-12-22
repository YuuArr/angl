import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:angl/features/analysis/analysis_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _okBody = {
  'success': true,
  'data': {
    'score': 80,
    'summary': 'Bagus.',
    'strengths': <String>[],
    'suggestions': <Object>[],
    'crop': null,
  },
  'error': null,
};

AnalysisClient _client(
  Future<http.Response> Function(http.Request) handler, {
  String baseUrl = 'https://angl.example.com',
  String token = '',
}) => AnalysisClient(
  baseUrl: baseUrl,
  appToken: token,
  httpClient: MockClient(handler),
  timeout: const Duration(milliseconds: 200),
);

void main() {
  final bytes = utf8.encode('fake-jpeg');

  test('sends the photo and mode, and returns the analysis', () async {
    late http.Request seen;
    final c = _client((r) async {
      seen = r;
      return http.Response(jsonEncode(_okBody), 200);
    }, token: 'rahasia');

    final result = await c.analyze(bytes, AnalysisMode.portrait);

    expect(result, isA<AnalysisSuccess>());
    expect((result as AnalysisSuccess).analysis.score, 80);
    expect(seen.url.toString(), 'https://angl.example.com/v1/analyze');
    expect(seen.headers['X-Angl-Token'], 'rahasia');
    expect(seen.body, contains('name="mode"'));
    expect(seen.body, contains('portrait'));
  });

  test('server error message is passed on to the user', () async {
    final c = _client(
      (_) async => http.Response(
        jsonEncode({'success': false, 'data': null, 'error': 'Kuota habis.'}),
        503,
      ),
    );

    final result = await c.analyze(bytes, AnalysisMode.landscape);

    expect((result as AnalysisFailure).message, 'Kuota habis.');
  });

  test('a non-JSON reply becomes a friendly failure', () async {
    final c = _client((_) async => http.Response('<html>502</html>', 502));

    expect(
      await c.analyze(bytes, AnalysisMode.landscape),
      isA<AnalysisFailure>(),
    );
  });

  test('no network becomes a friendly failure', () async {
    final c = _client((_) async => throw const SocketException('offline'));

    final result = await c.analyze(bytes, AnalysisMode.landscape);

    expect((result as AnalysisFailure).message, contains('internet'));
  });

  test('a slow server times out', () async {
    final c = _client((_) => Completer<http.Response>().future);

    final result = await c.analyze(bytes, AnalysisMode.landscape);

    expect((result as AnalysisFailure).message, contains('lama'));
  });

  test('is not configured without a base URL', () {
    expect(
      _client((_) async => http.Response('', 200), baseUrl: '').isConfigured,
      isFalse,
    );
  });

  test('refuses plain http except for local testing', () {
    expect(
      _client(
        (_) async => http.Response('', 200),
        baseUrl: 'http://angl.example.com',
      ).isConfigured,
      isFalse,
    );
    expect(
      _client(
        (_) async => http.Response('', 200),
        baseUrl: 'http://10.0.2.2:8000',
      ).isConfigured,
      isTrue,
    );
  });
}
