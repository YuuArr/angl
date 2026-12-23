import 'package:angl/features/spots/bandung_spots.dart';
import 'package:angl/features/spots/photo_spot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('spot ids are unique and every spot has usable content', () {
    final ids = bandungSpots.map((s) => s.id).toSet();

    expect(ids.length, bandungSpots.length);
    expect(bandungSpots.length, greaterThanOrEqualTo(8));
    for (final s in bandungSpots) {
      expect(s.name.trim(), isNotEmpty, reason: s.id);
      expect(s.area.trim(), isNotEmpty, reason: s.id);
      expect(s.bestTime.trim(), isNotEmpty, reason: s.id);
      expect(s.tips, isNotEmpty, reason: s.id);
      expect(s.goodFor, isNotEmpty, reason: s.id);
    }
  });

  test('maps link searches by place name, url-encoded', () {
    const spot = PhotoSpot(
      id: 'x',
      name: 'Jalan Braga',
      area: 'Sumur Bandung',
      category: SpotCategory.city,
      bestTime: 'Malam',
      goodFor: {SpotStyle.street},
      tips: ['Pakai garis jalan'],
      mapsQuery: 'Jalan Braga & Co, Bandung',
    );

    final uri = spot.mapsUri;

    expect(uri.scheme, 'https');
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters['api'], '1');
    expect(uri.queryParameters['query'], 'Jalan Braga & Co, Bandung');
  });

  test('filter by category keeps only matching spots', () {
    final nature = spotsIn(SpotCategory.nature);

    expect(nature, isNotEmpty);
    expect(nature.every((s) => s.category == SpotCategory.nature), isTrue);
    expect(spotsIn(null).length, bandungSpots.length);
  });
}
