import 'package:angl/features/analysis/analysis_result.dart';
import 'package:angl/features/composition/grid_type.dart';

/// Kelompok materi di layar Belajar.
enum LessonCategory {
  basics('Dasar komposisi'),
  advanced('Komposisi lanjutan'),
  perspective('Sudut & perspektif'),
  light('Cahaya & warna'),
  people('Foto orang');

  const LessonCategory(this.label);

  final String label;
}

/// Satu materi singkat tentang aturan fotografi.
class Lesson {
  const Lesson({
    required this.id,
    required this.category,
    required this.rule,
    required this.title,
    required this.why,
    required this.practice,
    this.anglHelp,
    this.tryGrid,
  });

  final String id;
  final LessonCategory category;

  /// Aturan yang sama dengan yang disebut saran AI.
  final PhotoRule rule;
  final String title;

  /// Kenapa aturan ini membuat foto lebih enak dilihat.
  final String why;

  /// Langkah latihan yang bisa langsung dicoba.
  final List<String> practice;

  /// Fitur Angl yang membantu, bila ada.
  final String? anglHelp;

  /// Garis bantu yang dipasang saat menekan "Mulai tutorial di kamera".
  final GridType? tryGrid;
}

const List<Lesson> lessons = [
  Lesson(
    id: 'rule-of-thirds',
    category: LessonCategory.basics,
    rule: PhotoRule.ruleOfThirds,
    title: 'Rule of thirds',
    why:
        'Membagi bingkai menjadi 3×3 adalah cara sederhana untuk berlatih '
        'menata objek dengan sengaja, bukan asal di tengah. Objek di titik '
        'potong menyisakan ruang untuk latar atau arah pandang. Tapi riset '
        'menemukan objek tunggal di tengah juga disukai, jadi pilih sesuai '
        'fotonya.',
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
    category: LessonCategory.basics,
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
    category: LessonCategory.basics,
    rule: PhotoRule.horizon,
    title: 'Horizon lurus',
    why:
        'Horizon yang miring sedikit saja mudah terlihat, karena mata kita '
        'lebih peka terhadap garis datar dan tegak daripada garis miring.',
    practice: [
      'Nyalakan indikator horizon, tunggu sampai tertulis "Lurus".',
      'Jangan taruh horizon tepat di tengah, kecuali untuk pantulan simetris.',
    ],
    anglHelp: 'Indikator horizon dari sensor HP, dengan toleransi 1°.',
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'sky-ground',
    category: LessonCategory.basics,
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
    category: LessonCategory.basics,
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
    anglHelp:
        'Garis bantu Diagonal dan Segitiga emas. Segitiga emas cocok untuk '
        'garis miring: taruh objek di titik pertemuan garisnya.',
    tryGrid: GridType.diagonal,
  ),
  Lesson(
    id: 'framing',
    category: LessonCategory.basics,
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
    category: LessonCategory.basics,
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
    category: LessonCategory.basics,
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
    category: LessonCategory.people,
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
    category: LessonCategory.light,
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
    category: LessonCategory.people,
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
    category: LessonCategory.people,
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
    category: LessonCategory.people,
    rule: PhotoRule.focus,
    title: 'Fokus dan ketajaman',
    why:
        'Foto yang buram di bagian penting, apalagi mata, sulit diperbaiki. '
        'Tangan yang goyang adalah penyebab paling umum.',
    practice: [
      'Di kamera bawaan HP, ketuk layar di bagian yang ingin tajam.',
      'Pegang HP dengan dua tangan, siku menempel ke badan.',
      'Di tempat gelap, sandarkan HP atau pakai timer.',
    ],
    anglHelp:
        'Angl memperingatkan saat HP goyang atau gambar buram, dan Mode '
        'Sendiri memotret beruntun lalu menyimpan yang paling tajam.',
  ),
  Lesson(
    id: 'negative-space',
    category: LessonCategory.advanced,
    rule: PhotoRule.negativeSpace,
    title: 'Ruang kosong',
    why:
        'Area kosong seperti langit polos, tembok, atau air membuat objek '
        'kecil justru terlihat menonjol, dan memberi kesan tenang atau luas.',
    practice: [
      'Cari latar yang polos dan luas.',
      'Buat objek utama kecil, sekitar seperlima tinggi foto.',
      'Taruh objek di salah satu titik rule of thirds, bukan di tengah.',
    ],
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'visual-balance',
    category: LessonCategory.advanced,
    rule: PhotoRule.visualBalance,
    title: 'Keseimbangan visual',
    why:
        'Benda besar, gelap, atau berwarna terang terasa "berat". Foto '
        'enak dilihat bila beratnya diimbangi, misalnya objek besar di kiri '
        'dengan objek kecil yang mencolok di kanan.',
    practice: [
      'Bayangkan foto sebagai timbangan dengan titik tumpu di tengah.',
      'Bila satu sisi terlalu berat, geser kamera atau cari objek pengimbang.',
      'Coba spiral emas: objek utama di pusat lilitan, sisanya mengikuti '
          'lengkung.',
    ],
    anglHelp: 'Garis bantu Spiral emas di kamera.',
    tryGrid: GridType.goldenSpiral,
  ),
  Lesson(
    id: 'rule-of-odds',
    category: LessonCategory.advanced,
    rule: PhotoRule.ruleOfOdds,
    title: 'Jumlah ganjil',
    why:
        'Fotografer sering menyarankan tiga atau lima objek, karena satu '
        'objek bisa menjadi pusat di tengah. Namun eksperimen besar belum '
        'menemukan bukti bahwa jumlah ganjil memang lebih disukai. Yang '
        'lebih penting: susunannya rapi dan objek tidak berdempet.',
    practice: [
      'Untuk foto bersama, susun 3 orang: satu di tengah sedikit ke depan.',
      'Untuk benda (cangkir, buah, bunga), ambil 3 dan atur membentuk '
          'segitiga.',
    ],
  ),
  Lesson(
    id: 'patterns',
    category: LessonCategory.advanced,
    rule: PhotoRule.patterns,
    title: 'Pola dan pengulangan',
    why:
        'Bentuk yang berulang, seperti jendela gedung, anak tangga, atau '
        'barisan kebun teh, menarik bagi mata. Pola makin kuat bila ada satu '
        'bagian yang memutus pengulangannya.',
    practice: [
      'Isi seluruh bingkai dengan pola sampai ke tepi.',
      'Cari satu "pemutus pola": orang, warna berbeda, atau bentuk lain.',
      'Foto dari depan dan lurus supaya pola terlihat rapi.',
    ],
  ),
  Lesson(
    id: 'fill-frame',
    category: LessonCategory.advanced,
    rule: PhotoRule.fillFrame,
    title: 'Isi penuh bingkai',
    why:
        'Bila objek terlalu kecil dan latarnya ramai, mata bingung harus '
        'melihat ke mana. Mendekat sampai objek mengisi hampir seluruh foto '
        'menghilangkan gangguan dan memperlihatkan detail.',
    practice: [
      'Maju beberapa langkah, jangan zoom digital bila bisa dihindari.',
      'Untuk wajah, boleh memotong sedikit dahi, tetapi jangan dagu.',
      'Cek tepi foto: buang apa pun yang tidak membantu cerita.',
    ],
  ),
  Lesson(
    id: 'camera-height',
    category: LessonCategory.perspective,
    rule: PhotoRule.cameraHeight,
    title: 'Tinggi kamera',
    why:
        'Tinggi kamera mengubah kesan. Sejajar mata terasa netral. Dari '
        'bawah (low angle) objek terlihat lebih besar, dari atas (high '
        'angle) terlihat lebih kecil. Riset iklan menemukan benda yang '
        'dipotret dari bawah atau sejajar mata dinilai lebih positif, walau '
        'sebagian temuannya gagal diulang.',
    practice: [
      'Untuk potret biasa, pegang HP setinggi mata atau dada orangnya.',
      'Untuk anak kecil atau hewan, jongkok sampai sejajar mata mereka.',
      'Coba foto gedung dari dekat tanah untuk kesan megah.',
    ],
  ),
  Lesson(
    id: 'lens-distortion',
    category: LessonCategory.perspective,
    rule: PhotoRule.lensDistortion,
    title: 'Distorsi lensa',
    why:
        'Lensa lebar (0,6× atau 1×) dari jarak dekat membuat bagian yang '
        'paling dekat ke kamera terlihat besar, misalnya hidung atau tangan. '
        'Riset mengukur foto dari jarak 30 cm membuat pangkal hidung tampak '
        'sekitar 30% lebih lebar. Mundur dan pakai zoom 2× atau 3× membuat '
        'wajah lebih proporsional.',
    practice: [
      'Untuk potret, mundur 2–3 langkah lalu pakai kamera 2× atau 3×.',
      'Jauhkan wajah orang dari tepi foto, karena distorsi paling kuat di '
          'sana.',
      'Untuk selfie, rentangkan tangan sejauh mungkin.',
    ],
  ),
  Lesson(
    id: 'vertical-lines',
    category: LessonCategory.perspective,
    rule: PhotoRule.verticalLines,
    title: 'Garis tegak',
    why:
        'Bila HP didongakkan ke atas, gedung terlihat miring ke belakang '
        'seperti mau jatuh. Garis tegak yang benar-benar tegak membuat foto '
        'bangunan terlihat rapi dan profesional.',
    practice: [
      'Pegang HP tegak lurus, jangan didongakkan.',
      'Mundur atau cari tempat lebih tinggi supaya seluruh gedung masuk.',
      'Sejajarkan tepi gedung dengan garis vertikal grid.',
    ],
    anglHelp: 'Indikator horizon juga menunjukkan bila HP miring ke samping.',
    tryGrid: GridType.thirds,
  ),
  Lesson(
    id: 'color-harmony',
    category: LessonCategory.light,
    rule: PhotoRule.colorHarmony,
    title: 'Harmoni warna',
    why:
        'Riset menemukan pasangan warna yang mirip atau bertetangga '
        '(kuning, oranye, merah) dinilai paling harmonis. Warna '
        'berseberangan (biru dengan oranye) memberi kontras kuat yang '
        'membuat objek menonjol, tapi belum tentu terasa harmonis.',
    practice: [
      'Cari satu warna utama dan maksimal dua warna pendukung.',
      'Untuk potret, pilih baju yang kontras dengan latar.',
      'Hindari terlalu banyak warna mencolok dalam satu foto.',
    ],
  ),
  Lesson(
    id: 'tonal-contrast',
    category: LessonCategory.light,
    rule: PhotoRule.tonalContrast,
    title: 'Kontras terang-gelap',
    why:
        'Mata cenderung tertarik ke bagian paling terang dan paling kontras. '
        'Objek terang di latar gelap (atau sebaliknya) langsung menjadi pusat '
        'perhatian.',
    practice: [
      'Cari objek yang terkena cahaya dengan latar yang teduh.',
      'Di kamera bawaan HP, ketuk objek lalu turunkan kecerahan sedikit '
          'supaya bagian terang tidak putih polos.',
    ],
  ),
  Lesson(
    id: 'subject-separation',
    category: LessonCategory.light,
    rule: PhotoRule.subjectSeparation,
    title: 'Objek menonjol dari latar',
    why:
        'Objek yang warnanya mirip atau menyatu dengan latar akan '
        'tenggelam. Perbedaan warna, terang, atau jarak membuat objek '
        '"lepas" dari latarnya.',
    practice: [
      'Minta orang maju menjauh dari tembok atau semak di belakangnya.',
      'Pakai mode Potret di kamera bawaan HP untuk mengaburkan latar.',
      'Geser posisi sampai latar di belakang kepala polos.',
    ],
  ),
  Lesson(
    id: 'silhouette',
    category: LessonCategory.light,
    rule: PhotoRule.silhouette,
    title: 'Siluet',
    why:
        'Saat matahari atau lampu terang ada di belakang objek, objek bisa '
        'dibuat hitam pekat. Bentuknya yang jelas menjadi kekuatan foto, '
        'terutama saat senja.',
    practice: [
      'Hadapkan kamera ke arah sumber cahaya, objek di depannya.',
      'Di kamera bawaan HP, ketuk langit supaya cahaya diukur dari langit.',
      'Pilih pose dengan bentuk jelas: tangan dan kaki tidak menempel badan.',
    ],
  ),
];

/// Materi untuk [rule], atau null bila tidak ada.
Lesson? lessonFor(PhotoRule rule) {
  for (final l in lessons) {
    if (l.rule == rule) return l;
  }
  return null;
}
