enum SpotCategory {
  city('Kota'),
  nature('Alam');

  const SpotCategory(this.label);
  final String label;
}

/// Gaya foto yang cocok di sebuah spot.
enum SpotStyle {
  portrait('Potret'),
  landscape('Pemandangan'),
  architecture('Arsitektur'),
  street('Jalanan');

  const SpotStyle(this.label);
  final String label;
}

/// Tempat foto beserta tips komposisinya.
class PhotoSpot {
  const PhotoSpot({
    required this.id,
    required this.name,
    required this.area,
    required this.category,
    required this.bestTime,
    required this.goodFor,
    required this.tips,
    required this.mapsQuery,
  });

  final String id;
  final String name;
  final String area;
  final SpotCategory category;
  final String bestTime;
  final Set<SpotStyle> goodFor;
  final List<String> tips;

  /// Teks pencarian di Google Maps. Dipakai nama tempat, bukan koordinat,
  /// supaya Maps menunjuk tempat resminya.
  final String mapsQuery;

  Uri get mapsUri => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': mapsQuery,
  });
}
