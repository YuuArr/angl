import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/features/tutorial/tutorial.dart';

const _shoot = TutorialStep(
  'Bagus! Sekarang tekan tombol jepret.',
  check: TutorialCheck.photo,
);

const _level = TutorialStep(
  'Pegang HP tegak dan lurus sampai garis horizon hijau.',
  check: TutorialCheck.level,
  demo: TutorialDemo.level,
);

const _tapObject = TutorialStep(
  'Ketuk objek utama di layar untuk menandainya.',
  check: TutorialCheck.objectTapped,
  demo: TutorialDemo.tap,
);

const _objectToThirds = TutorialStep(
  'Geser HP sampai titik oranye masuk ke lingkaran target.',
  check: TutorialCheck.objectOnThirds,
  demo: TutorialDemo.thirds,
);

const _findFace = TutorialStep(
  'Arahkan kamera ke wajah teman sampai terdeteksi.',
  check: TutorialCheck.face,
  demo: TutorialDemo.face,
);

const _faceToThirds = TutorialStep(
  'Geser HP sampai mata teman pas di lingkaran target.',
  check: TutorialCheck.faceOnThirds,
  demo: TutorialDemo.face,
);

/// Tutorial langsung di kamera untuk setiap materi belajar.
const List<Tutorial> tutorials = [
  Tutorial(
    lessonId: 'rule-of-thirds',
    grid: GridType.thirds,
    steps: [_level, _tapObject, _objectToThirds, _shoot],
  ),
  Tutorial(
    lessonId: 'subject-placement',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Cari objek yang menghadap atau bergerak ke satu arah.',
        check: TutorialCheck.manual,
      ),
      _tapObject,
      TutorialStep(
        'Taruh objek di sepertiga yang membelakangi arah hadapnya.',
        check: TutorialCheck.objectOnThirds,
        demo: TutorialDemo.thirds,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'horizon',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Arahkan kamera ke pemandangan yang ada horizonnya.',
        check: TutorialCheck.manual,
      ),
      _level,
      TutorialStep(
        'Naik-turunkan arah HP sampai horizon di garis sepertiga.',
        check: TutorialCheck.horizonOnThirds,
        demo: TutorialDemo.horizon,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'sky-ground',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Lihat bagian mana yang lebih menarik: langit atau tanah?',
        check: TutorialCheck.manual,
      ),
      _level,
      TutorialStep(
        'Taruh horizon di sepertiga supaya bagian menarik dapat dua pertiga.',
        check: TutorialCheck.horizonOnThirds,
        demo: TutorialDemo.horizon,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'leading-lines',
    grid: GridType.diagonal,
    steps: [
      TutorialStep(
        'Cari garis seperti jalan, pagar, atau rel yang menjauh.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.lines,
      ),
      TutorialStep(
        'Turunkan HP sampai garis itu berawal dari sudut bawah layar.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.lines,
      ),
      _tapObject,
      _objectToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'framing',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Cari bingkai alami: pintu, jendela, dahan, atau lorong.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.frame,
      ),
      TutorialStep(
        'Mundur sampai bingkai itu mengelilingi objek utama.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.frame,
      ),
      _level,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'depth',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Cari benda dekat (bunga, batu, pagar) untuk latar depan.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      TutorialStep(
        'Turunkan HP mendekati benda itu, objek utama tetap terlihat.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _tapObject,
      _objectToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'symmetry',
    grid: GridType.symmetry,
    steps: [
      TutorialStep(
        'Cari bangunan, lorong, atau pantulan yang simetris.',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Berdiri tepat di tengahnya, lalu luruskan HP.',
        check: TutorialCheck.level,
        demo: TutorialDemo.level,
      ),
      TutorialStep(
        'Samakan kiri dan kanan terhadap garis tengah.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'clean-background',
    steps: [
      _findFace,
      TutorialStep(
        'Cek belakang kepala: tidak ada tiang atau benda "tumbuh".',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Geser posisimu sampai latar di belakang kepala polos.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'lighting',
    steps: [
      TutorialStep(
        'Cari arah cahaya utama: matahari, jendela, atau lampu.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.sun,
      ),
      TutorialStep(
        'Putar badan sampai cahaya jatuh dari samping objek.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.sun,
      ),
      _level,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'headroom',
    grid: GridType.thirds,
    steps: [
      _findFace,
      _faceToThirds,
      TutorialStep(
        'Cek ruang di atas kepala: tidak terlalu lega, tidak terpotong.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'crop-joints',
    grid: GridType.thirds,
    steps: [
      _findFace,
      TutorialStep(
        'Lihat tepi bawah: jangan memotong di lutut, siku, atau pergelangan.',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Maju atau mundur sampai potongan di paha atau pinggang.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'focus',
    steps: [
      _tapObject,
      TutorialStep(
        'Tahan HP diam dengan dua tangan, siku menempel badan.',
        check: TutorialCheck.manual,
      ),
      _level,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'negative-space',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Cari latar luas dan polos: langit, tembok, atau air.',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Mundur sampai objek kecil, sekitar seperlima tinggi layar.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _tapObject,
      _objectToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'visual-balance',
    grid: GridType.goldenSpiral,
    steps: [
      _tapObject,
      TutorialStep(
        'Bawa objek utama ke pusat lilitan spiral.',
        check: TutorialCheck.objectOnThirds,
        demo: TutorialDemo.thirds,
      ),
      TutorialStep(
        'Cari objek kecil di sisi lain sebagai pengimbang.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'rule-of-odds',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Siapkan tiga benda atau tiga orang.',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Susun membentuk segitiga, satu di tengah sedikit ke depan.',
        check: TutorialCheck.manual,
      ),
      _level,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'patterns',
    steps: [
      TutorialStep(
        'Cari pola berulang: jendela, anak tangga, atau ubin.',
        check: TutorialCheck.manual,
      ),
      TutorialStep(
        'Hadapkan HP lurus ke pola, jangan miring.',
        check: TutorialCheck.level,
        demo: TutorialDemo.level,
      ),
      TutorialStep(
        'Maju sampai pola memenuhi seluruh layar.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'fill-frame',
    steps: [
      _tapObject,
      TutorialStep(
        'Maju beberapa langkah sampai objek hampir memenuhi layar.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      TutorialStep(
        'Cek tepi layar: buang benda yang mengganggu.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'camera-height',
    grid: GridType.thirds,
    steps: [
      _findFace,
      TutorialStep(
        'Turunkan HP sampai sejajar mata orangnya.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.tilt,
      ),
      _faceToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'lens-distortion',
    grid: GridType.thirds,
    steps: [
      _findFace,
      TutorialStep(
        'Mundur dua sampai tiga langkah dari orangnya.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _faceToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'vertical-lines',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Arahkan kamera ke gedung atau tiang yang tegak.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.tilt,
      ),
      TutorialStep(
        'Jangan dongakkan HP. Tegakkan sampai garis horizon hijau.',
        check: TutorialCheck.level,
        demo: TutorialDemo.tilt,
      ),
      TutorialStep(
        'Sejajarkan tepi gedung dengan garis tegak grid.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'color-harmony',
    steps: [
      TutorialStep(
        'Pilih satu warna utama yang paling menarik di sekitarmu.',
        check: TutorialCheck.manual,
      ),
      _tapObject,
      TutorialStep(
        'Geser HP sampai paling banyak dua warna lain yang masuk.',
        check: TutorialCheck.manual,
      ),
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'tonal-contrast',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Cari objek terang di depan latar gelap, atau sebaliknya.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.sun,
      ),
      _tapObject,
      _objectToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'subject-separation',
    grid: GridType.thirds,
    steps: [
      _findFace,
      TutorialStep(
        'Minta orangnya maju menjauhi tembok atau semak.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.zoom,
      ),
      _faceToThirds,
      _shoot,
    ],
  ),
  Tutorial(
    lessonId: 'silhouette',
    grid: GridType.thirds,
    steps: [
      TutorialStep(
        'Hadapkan kamera ke arah cahaya terang, objek di depannya.',
        check: TutorialCheck.manual,
        demo: TutorialDemo.sun,
      ),
      _level,
      TutorialStep(
        'Taruh horizon di garis sepertiga bawah, langit lebih luas.',
        check: TutorialCheck.horizonOnThirds,
        demo: TutorialDemo.horizon,
      ),
      _shoot,
    ],
  ),
];

Tutorial? tutorialFor(String lessonId) {
  for (final t in tutorials) {
    if (t.lessonId == lessonId) return t;
  }
  return null;
}
