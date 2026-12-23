import 'package:angl/features/spots/photo_spot.dart';

/// Spot foto populer di Bandung dan sekitarnya. Jam buka dan tiket bisa
/// berubah, jadi aplikasi selalu mengarahkan ke Google Maps untuk info
/// terbaru.
const List<PhotoSpot> bandungSpots = [
  PhotoSpot(
    id: 'gedung-sate',
    name: 'Gedung Sate',
    area: 'Bandung Wetan',
    category: SpotCategory.city,
    bestTime: 'Pagi, sebelum ramai',
    goodFor: {SpotStyle.architecture, SpotStyle.portrait},
    tips: [
      'Berdiri tepat di tengah depan gedung untuk foto simetri.',
      'Pakai garis bantu Simetri dan jaga horizon tetap lurus.',
      'Untuk potret, taruh orang di garis sepertiga dan gedung di belakang.',
    ],
    mapsQuery: 'Gedung Sate, Bandung',
  ),
  PhotoSpot(
    id: 'jalan-braga',
    name: 'Jalan Braga',
    area: 'Sumur Bandung',
    category: SpotCategory.city,
    bestTime: 'Pagi untuk jalan sepi, malam untuk lampu',
    goodFor: {SpotStyle.street, SpotStyle.portrait, SpotStyle.architecture},
    tips: [
      'Gunakan garis trotoar dan deretan gedung sebagai garis pengarah.',
      'Untuk potret, minta orang berjalan pelan lalu pakai jepret beruntun.',
      'Di malam hari, pegang HP dengan dua tangan atau sandarkan.',
    ],
    mapsQuery: 'Jalan Braga, Bandung',
  ),
  PhotoSpot(
    id: 'asia-afrika',
    name: 'Jalan Asia Afrika dan Gedung Merdeka',
    area: 'Sumur Bandung',
    category: SpotCategory.city,
    bestTime: 'Pagi atau sore',
    goodFor: {SpotStyle.architecture, SpotStyle.street, SpotStyle.portrait},
    tips: [
      'Deretan bola batu di trotoar bagus sebagai garis pengarah.',
      'Turunkan kamera sedikit agar bangunan tampak megah.',
      'Jangan potong kaki tepat di sendi saat foto seluruh badan.',
    ],
    mapsQuery: 'Gedung Merdeka, Jalan Asia Afrika, Bandung',
  ),
  PhotoSpot(
    id: 'alun-alun',
    name: 'Alun-Alun dan Masjid Raya Bandung',
    area: 'Regol',
    category: SpotCategory.city,
    bestTime: 'Sore menjelang matahari terbenam',
    goodFor: {SpotStyle.architecture, SpotStyle.portrait},
    tips: [
      'Menara kembar masjid cocok untuk foto simetri dari tengah alun-alun.',
      'Untuk potret, duduk di rumput dan ambil dari posisi rendah.',
      'Sisakan ruang di atas kepala, jangan terlalu banyak langit kosong.',
    ],
    mapsQuery: 'Masjid Raya Bandung',
  ),
  PhotoSpot(
    id: 'jembatan-pasupati',
    name: 'Jembatan Pasupati',
    area: 'Coblong',
    category: SpotCategory.city,
    bestTime: 'Malam',
    goodFor: {SpotStyle.street, SpotStyle.architecture},
    tips: [
      'Lengkung jembatan dan lampu jalan membentuk garis pengarah.',
      'Pakai mode Sendiri dengan timer agar HP tidak goyang saat memotret.',
      'Cari sudut aman dari lalu lintas sebelum memotret.',
    ],
    mapsQuery: 'Jembatan Pasupati, Bandung',
  ),
  PhotoSpot(
    id: 'tebing-keraton',
    name: 'Tebing Keraton',
    area: 'Cimenyan, Bandung Utara',
    category: SpotCategory.nature,
    bestTime: 'Matahari terbit, saat ada kabut',
    goodFor: {SpotStyle.landscape, SpotStyle.portrait},
    tips: [
      'Taruh garis cakrawala di garis sepertiga atas atau bawah, jangan di tengah.',
      'Untuk potret, posisikan orang membelakangi lembah sebagai siluet.',
      'Tetap di area aman dan jauh dari tepi tebing.',
    ],
    mapsQuery: 'Tebing Keraton, Bandung',
  ),
  PhotoSpot(
    id: 'tahura',
    name: 'Taman Hutan Raya Ir. H. Djuanda',
    area: 'Dago, Bandung Utara',
    category: SpotCategory.nature,
    bestTime: 'Pagi, cahaya lembut di antara pohon',
    goodFor: {SpotStyle.landscape, SpotStyle.portrait},
    tips: [
      'Jalan setapak di antara pohon bagus sebagai garis pengarah.',
      'Pakai batang pohon di kiri dan kanan sebagai bingkai alami.',
      'Hindari sinar matahari langsung di wajah, cari tempat teduh merata.',
    ],
    mapsQuery: 'Taman Hutan Raya Ir. H. Djuanda, Bandung',
  ),
  PhotoSpot(
    id: 'kawah-putih',
    name: 'Kawah Putih',
    area: 'Ciwidey, Kabupaten Bandung',
    category: SpotCategory.nature,
    bestTime: 'Pagi, sebelum kabut tebal dan ramai',
    goodFor: {SpotStyle.landscape, SpotStyle.portrait},
    tips: [
      'Warna air yang pucat cocok dengan baju berwarna gelap atau cerah.',
      'Ambil dari tempat lebih tinggi agar tepi kawah membentuk lengkung.',
      'Jangan terlalu lama di dekat kawah karena uap belerang.',
    ],
    mapsQuery: 'Kawah Putih, Ciwidey',
  ),
  PhotoSpot(
    id: 'kebun-teh-rancabali',
    name: 'Kebun Teh Rancabali',
    area: 'Rancabali, Kabupaten Bandung',
    category: SpotCategory.nature,
    bestTime: 'Pagi atau sore, saat cahaya miring',
    goodFor: {SpotStyle.landscape, SpotStyle.portrait},
    tips: [
      'Barisan tanaman teh membentuk garis pengarah ke arah bukit.',
      'Ambil dari posisi rendah agar barisan teh tampak berlapis.',
      'Untuk potret, taruh orang di salah satu titik pertemuan garis sepertiga.',
    ],
    mapsQuery: 'Kebun Teh Rancabali, Ciwidey',
  ),
  PhotoSpot(
    id: 'dusun-bambu',
    name: 'Dusun Bambu',
    area: 'Lembang, Bandung Barat',
    category: SpotCategory.nature,
    bestTime: 'Pagi atau sore',
    goodFor: {SpotStyle.portrait, SpotStyle.landscape},
    tips: [
      'Pantulan di danau cocok untuk foto simetri, jaga horizon lurus.',
      'Gunakan bangunan bambu sebagai bingkai alami untuk potret.',
      'Pilih latar yang bersih, hindari kerumunan di belakang orang.',
    ],
    mapsQuery: 'Dusun Bambu, Lembang',
  ),
];

/// Spot pada [category], atau semua spot bila null.
List<PhotoSpot> spotsIn(SpotCategory? category) => category == null
    ? bandungSpots
    : bandungSpots.where((s) => s.category == category).toList();
