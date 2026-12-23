import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/composition/grid_type.dart';

/// Satu materi singkat tentang aturan fotografi.
class Lesson {
  const Lesson({
    required this.id,
    required this.rule,
    required this.title,
    required this.why,
    required this.practice,
    this.anglHelp,
    this.tryGrid,
  });

  final String id;

  /// Aturan yang sama dengan yang disebut saran AI.
  final PhotoRule rule;
  final String title;

  /// Kenapa aturan ini membuat foto lebih enak dilihat.
  final String why;

  /// Langkah latihan yang bisa langsung dicoba.
  final List<String> practice;

  /// Fitur Angl yang membantu, bila ada.
  final String? anglHelp;

  /// Garis bantu yang dipasang saat menekan "Coba di kamera".
  final GridType? tryGrid;
}

const List<Lesson> lessons = [
  Lesson(
    id: 'rule-of-thirds',
    rule: PhotoRule.ruleOfThirds,
    title: 'Rule of thirds',
    why:
        'Mata manusia cenderung bosan bila objek tepat di tengah. Membagi '
        'bingkai menjadi 3×3 dan meletakkan objek di garis atau titik '
        'potongnya membuat foto terasa lebih hidup dan seimbang.',
    practice: [
      'Nyalakan garis Rule of thirds.',
      'Letakkan objek utama di salah satu dari empat titik potong.',
      'Untuk potret, taruh mata di garis atas.',
    ],
    anglHelp: 'Garis bantu Rule of thirds dan Golden ratio di kamera.',
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'subject-placement',
    rule: PhotoRule.subjectPlacement,
    title: 'Posisi objek dan ruang gerak',
    why:
        'Objek yang menghadap atau bergerak ke satu arah butuh ruang kosong '
        'di depannya. Tanpa ruang itu, foto terasa sesak dan "menabrak" tepi.',
    practice: [
      'Bila orang menoleh ke kanan, letakkan dia di sepertiga kiri.',
      'Sisakan lebih banyak ruang ke arah pandangan atau langkahnya.',
    ],
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'horizon',
    rule: PhotoRule.horizon,
    title: 'Horizon lurus',
    why:
        'Horizon yang miring sedikit saja langsung terasa salah, karena kita '
        'terbiasa melihat permukaan air dan tanah yang datar.',
    practice: [
      'Nyalakan indikator horizon, tunggu sampai tertulis "Lurus".',
      'Jangan taruh horizon tepat di tengah, kecuali untuk pantulan simetris.',
    ],
    anglHelp: 'Indikator horizon dari sensor HP, dengan toleransi 1°.',
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'sky-ground',
    rule: PhotoRule.skyGroundRatio,
    title: 'Perbandingan langit dan tanah',
    why:
        'Bagian yang paling menarik layak mendapat porsi lebih besar. Langit '
        'polos tanpa awan jarang perlu lebih dari sepertiga bingkai.',
    practice: [
      'Langit berawan dramatis: horizon di garis bawah (langit 2/3).',
      'Langit polos atau pucat: horizon di garis atas (tanah 2/3).',
    ],
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'leading-lines',
    rule: PhotoRule.leadingLines,
    title: 'Garis pengarah',
    why:
        'Jalan, pagar, rel, atau barisan pohon menuntun mata dari tepi foto '
        'menuju objek utama, sekaligus memberi kesan kedalaman.',
    practice: [
      'Cari garis yang berawal dari sudut bawah foto.',
      'Atur posisi supaya garis itu mengarah ke objek utama.',
      'Coba garis bantu Diagonal untuk mengecek arahnya.',
    ],
    tryGrid: GridType.diagonal,
  ),
  Lesson(
    id: 'framing',
    rule: PhotoRule.framing,
    title: 'Bingkai alami',
    why:
        'Pintu, jendela, ranting, atau lengkungan di depan objek membentuk '
        'bingkai yang memusatkan perhatian dan menambah lapisan pada foto.',
    practice: [
      'Mundur beberapa langkah dan cari benda di depan yang bisa membingkai.',
      'Biarkan bingkai sedikit gelap atau buram agar objek tetap menonjol.',
    ],
  ),
  Lesson(
    id: 'depth',
    rule: PhotoRule.depth,
    title: 'Kedalaman: depan, tengah, belakang',
    why:
        'Foto pemandangan terasa datar bila semua benda berada di jarak yang '
        'sama. Benda di latar depan membuat mata "masuk" ke dalam foto.',
    practice: [
      'Turunkan kamera dan masukkan batu, bunga, atau pagar di latar depan.',
      'Pastikan ada sesuatu di tengah dan latar belakang juga.',
    ],
  ),
  Lesson(
    id: 'symmetry',
    rule: PhotoRule.symmetry,
    title: 'Simetri',
    why:
        'Bangunan, lorong, dan pantulan air terlihat megah bila sisi kiri dan '
        'kanan seimbang tepat terhadap garis tengah.',
    practice: [
      'Nyalakan garis Simetri dan berdiri tepat di tengah objek.',
      'Jaga horizon lurus; simetri yang miring sedikit terlihat jelas salah.',
    ],
    anglHelp: 'Garis bantu Simetri dan indikator horizon.',
    tryGrid: GridType.symmetry,
  ),
  Lesson(
    id: 'clean-background',
    rule: PhotoRule.cleanBackground,
    title: 'Latar belakang bersih',
    why:
        'Benda yang ramai di belakang orang (tiang, tempat sampah, kerumunan) '
        'menarik perhatian dari objek utama.',
    practice: [
      'Sebelum memotret, lihat dulu tepi dan latar belakang bingkai.',
      'Geser posisi sedikit ke samping atau rendahkan kamera.',
      'Jangan sampai tiang atau pohon tampak "tumbuh" dari kepala.',
    ],
  ),
  Lesson(
    id: 'lighting',
    rule: PhotoRule.lighting,
    title: 'Cahaya',
    why:
        'Cahaya lembut membuat kulit dan warna terlihat bagus. Matahari '
        'siang yang keras menimbulkan bayangan tajam di wajah.',
    practice: [
      'Pilih pagi atau sore saat matahari rendah (golden hour).',
      'Siang hari, cari tempat teduh yang terang merata.',
      'Hindari matahari tepat di belakang orang, kecuali ingin siluet.',
    ],
  ),
  Lesson(
    id: 'headroom',
    rule: PhotoRule.headroom,
    title: 'Ruang di atas kepala',
    why:
        'Terlalu banyak ruang kosong di atas kepala membuat orang terlihat '
        'kecil; terlalu sedikit membuatnya terasa terjepit.',
    practice: [
      'Sisakan sedikit ruang di atas kepala, kira-kira selebar dahi.',
      'Untuk close-up, memotong sedikit bagian atas kepala masih boleh.',
    ],
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'crop-joints',
    rule: PhotoRule.cropJoints,
    title: 'Jangan potong di sendi',
    why:
        'Memotong tepat di leher, siku, lutut, atau pergelangan membuat '
        'badan terlihat "terputus". Potongan di tengah paha atau lengan '
        'terasa lebih alami.',
    practice: [
      'Potret setengah badan: potong di pinggang atau tengah paha.',
      'Potret seluruh badan: jangan potong ujung kaki.',
    ],
    anglHelp: 'Mode Pose meminta seluruh badan terlihat sebelum mencocokkan.',
  ),
  Lesson(
    id: 'focus',
    rule: PhotoRule.focus,
    title: 'Fokus dan ketajaman',
    why:
        'Foto yang buram di bagian penting, apalagi mata, sulit diperbaiki. '
        'Tangan yang goyang adalah penyebab paling umum.',
    practice: [
      'Ketuk layar di bagian yang ingin tajam.',
      'Pegang HP dengan dua tangan, siku menempel ke badan.',
      'Di tempat gelap, sandarkan HP atau pakai timer.',
    ],
    anglHelp: 'Mode Sendiri memotret beruntun dan menyimpan yang paling tajam.',
  ),
];

/// Materi untuk [rule], atau null bila tidak ada.
Lesson? lessonFor(PhotoRule rule) {
  for (final l in lessons) {
    if (l.rule == rule) return l;
  }
  return null;
}
