import 'package:angl/features/composition/grid_type.dart';

/// Seberapa kuat riset mendukung sebuah aturan atau pose.
enum EvidenceLevel {
  research(
    'Didukung riset',
    'Ada studi ilmiah yang menguji klaim ini dan hasilnya mendukung.',
  ),
  mixed(
    'Bukti campuran',
    'Riset sudah menguji, tapi hasilnya tidak konsisten atau hanya '
        'mendukung sebagian klaim.',
  ),
  tradition(
    'Tradisi fotografi',
    'Panduan dari praktik fotografer. Belum ada riset yang mengujinya '
        'langsung, jadi anggap sebagai saran, bukan fakta.',
  );

  const EvidenceLevel(this.label, this.meaning);

  final String label;

  /// Arti label ini, ditampilkan di halaman Sumber & riset.
  final String meaning;
}

/// Satu sumber rujukan: makalah, tinjauan, atau bab buku.
class Source {
  const Source({
    required this.id,
    required this.citation,
    required this.finding,
    this.url,
  });

  final String id;

  /// Kutipan gaya APA: penulis, tahun, judul, terbitan.
  final String citation;

  /// Ringkasan temuan yang relevan untuk Angl, dalam bahasa sehari-hari.
  final String finding;

  /// Tautan DOI atau halaman resmi. Null bila tidak ada tautan terbuka.
  final Uri? url;
}

/// Tingkat bukti dan catatan singkat untuk satu aturan, garis, atau pose.
class Evidence {
  const Evidence(this.level, this.note, [this.sources = const []]);

  final EvidenceLevel level;

  /// Satu atau dua kalimat: apa kata riset tentang klaim ini.
  final String note;

  /// Id sumber di [sources].
  final List<String> sources;
}

Uri _doi(String doi) => Uri.https('doi.org', '/$doi');

/// Daftar pustaka, diurutkan sesuai nomor yang tampil di aplikasi.
final List<Source> sources = [
  Source(
    id: 'amirshahi2014',
    citation:
        'Amirshahi, S. A., Hayn-Leichsenring, G. U., Denzler, J., & '
        'Redies, C. (2014). Evaluating the rule of thirds in photographs '
        'and paintings. Art & Perception, 2, 163–182.',
    finding:
        'Pada kumpulan besar foto dan lukisan berkualitas tinggi, rule of '
        'thirds hanya berperan kecil, bahkan mungkin tidak berperan sama '
        'sekali.',
    url: _doi('10.1163/22134913-00002024'),
  ),
  Source(
    id: 'palmer2008',
    citation:
        'Palmer, S. E., Gardner, J. S., & Wickens, T. D. (2008). Aesthetic '
        'issues in spatial composition: Effects of position and direction '
        'on framing single objects. Spatial Vision, 21, 421–449.',
    finding:
        'Untuk foto satu objek, posisi yang paling disukai adalah tengah '
        'bingkai. Objek yang menghadap ke samping paling disukai bila '
        'menghadap ke arah dalam bingkai, bukan ke tepi.',
    url: Uri.https('palmerlab.berkeley.edu', '/spatial.html'),
  ),
  Source(
    id: 'datta2006',
    citation:
        'Datta, R., Joshi, D., Li, J., & Wang, J. Z. (2006). Studying '
        'aesthetics in photographic images using a computational approach. '
        'ECCV 2006, LNCS 3953, 288–301.',
    finding:
        'Memperkirakan nilai estetika foto dari rating komunitas fotografi '
        'memakai ciri visual seperti pencahayaan, kejenuhan warna, rule of '
        'thirds, dan ruang tajam (depth of field).',
    url: _doi('10.1007/11744078_23'),
  ),
  Source(
    id: 'ke2006',
    citation:
        'Ke, Y., Tang, X., & Jing, F. (2006). The design of high-level '
        'features for photo quality assessment. CVPR 2006, 419–426.',
    finding:
        'Dua ciri terkuat yang membedakan foto profesional dari foto biasa '
        'adalah ketajaman (tidak blur) dan kesederhanaan, yaitu tepi dan '
        'detail yang terpusat, bukan tersebar di seluruh latar. Kecerahan '
        'dan jumlah warna juga ikut berperan.',
    url: _doi('10.1109/CVPR.2006.303'),
  ),
  Source(
    id: 'luo2008',
    citation:
        'Luo, Y., & Tang, X. (2008). Photo and video quality evaluation: '
        'Focusing on the subject. ECCV 2008, LNCS 5304, 386–399.',
    finding:
        'Memisahkan objek utama dari latar, lalu menilai perbedaan '
        'ketajaman, cahaya, dan warna di antara keduanya, mampu memilah '
        'foto bagus dengan akurasi 93%.',
    url: _doi('10.1007/978-3-540-88690-7_29'),
  ),
  Source(
    id: 'rosenholtz2007',
    citation:
        'Rosenholtz, R., Li, Y., & Nakano, L. (2007). Measuring visual '
        'clutter. Journal of Vision, 7(2), 17.',
    finding:
        'Makin padat warna, tekstur, dan tepi dalam gambar, makin lama '
        'orang menemukan benda yang dicari.',
    url: _doi('10.1167/7.2.17'),
  ),
  Source(
    id: 'jacobsen2002',
    citation:
        'Jacobsen, T., & Höfel, L. (2002). Aesthetic judgments of novel '
        'graphic patterns: Analyses of individual judgments. Perceptual '
        'and Motor Skills, 95(3), 755–766.',
    finding:
        'Simetri adalah petunjuk terkuat yang dipakai orang saat menilai '
        'indah tidaknya sebuah pola, disusul kerumitan. Selera tiap orang '
        'tetap berbeda.',
    url: Uri.https(
      'home.uni-leipzig.de',
      '/biocog/archived-20210701/index.php@page=abstract&signature='
          'jacobsen_t2002perceptmotskills95_755.html',
    ),
  ),
  Source(
    id: 'abeln2016',
    citation:
        'Abeln, J., Fresz, L., Amirshahi, S. A., McManus, I. C., Koch, M., '
        'Kreysa, H., & Redies, C. (2016). Preference for well-balanced '
        'saliency in details cropped from photographs. Frontiers in Human '
        'Neuroscience, 9, 704.',
    finding:
        'Saat memotong (crop) foto, orang memilih bagian yang paling '
        'mencolok dan menyusunnya supaya "berat" perhatian seimbang di '
        'sekitar tengah bingkai.',
    url: _doi('10.3389/fnhum.2015.00704'),
  ),
  Source(
    id: 'schloss2011',
    citation:
        'Schloss, K. B., & Palmer, S. E. (2011). Aesthetic response to '
        'color combinations: Preference, harmony, and similarity. '
        'Attention, Perception, & Psychophysics, 73(2), 551–571.',
    finding:
        'Pasangan warna dinilai makin harmonis dan makin disukai bila '
        'rona (hue) kedua warna makin mirip.',
    url: _doi('10.3758/s13414-010-0027-0'),
  ),
  Source(
    id: 'ward2018',
    citation:
        'Ward, B., Ward, M., Fried, O., & Paskhover, B. (2018). Nasal '
        'distortion in short-distance photographs: The selfie effect. JAMA '
        'Facial Plastic Surgery.',
    finding:
        'Foto dari jarak sekitar 30 cm membuat pangkal hidung tampak '
        'sekitar 30% lebih lebar. Pada jarak sekitar 1,5 m distorsinya '
        'tidak lagi berarti.',
    url: _doi('10.1001/jamafacial.2018.0009'),
  ),
  Source(
    id: 'meyerslevy1992',
    citation:
        'Meyers-Levy, J., & Peracchio, L. A. (1992). Getting an angle in '
        'advertising: The effect of camera angle on product evaluations. '
        'Journal of Marketing Research, 29(4), 454–461.',
    finding:
        'Produk yang dipotret dari bawah atau sejajar mata dinilai lebih '
        'positif daripada yang dipotret dari atas. Sebagian temuannya '
        'gagal diulang oleh peneliti lain.',
    url: _doi('10.2307/3172711'),
  ),
  Source(
    id: 'woods2016',
    citation:
        'Woods, A. T., Michel, C., & Spence, C. (2016). Odd versus even: A '
        "scientific study of the 'rules' of plating. PeerJ, 4, e1526.",
    finding:
        'Dalam serangkaian eksperimen dengan ribuan peserta, tidak ada '
        'bukti konsisten bahwa jumlah benda ganjil lebih disukai daripada '
        'genap. Yang diuji adalah susunan makanan di piring.',
    url: _doi('10.7717/peerj.1526'),
  ),
  Source(
    id: 'green1995',
    citation:
        'Green, C. D. (1995). All that glitters: A review of psychological '
        'research on the aesthetics of the golden section. Perception, '
        '24, 937–968.',
    finding:
        'Tinjauan riset sejak abad ke-19 tentang daya tarik golden ratio. '
        'Hasilnya bercampur, dan banyak studi tidak menemukan keistimewaan '
        'proporsi ini.',
    url: _doi('10.1068/p240937'),
  ),
  Source(
    id: 'appelle1972',
    citation:
        'Appelle, S. (1972). Perception and discrimination as a function of '
        'stimulus orientation: The "oblique effect" in man and animals. '
        'Psychological Bulletin, 78(4), 266–278.',
    finding:
        'Mata manusia lebih peka terhadap garis mendatar dan tegak daripada '
        'garis miring, sehingga kemiringan kecil dari garis datar mudah '
        'terlihat.',
    url: _doi('10.1037/h0033117'),
  ),
  const Source(
    id: 'cutting1995',
    citation:
        'Cutting, J. E., & Vishton, P. M. (1995). Perceiving layout and '
        'knowing distances. Dalam W. Epstein & S. Rogers (Ed.), Perception '
        'of space and motion (hlm. 69–117). Academic Press.',
    finding:
        'Mengulas petunjuk kedalaman yang dipakai mata, antara lain benda '
        'yang menutupi benda lain (occlusion), ukuran relatif, dan '
        'perspektif udara.',
  ),
  Source(
    id: 'vacharkulksemsuk2016',
    citation:
        'Vacharkulksemsuk, T., dkk. (2016). Dominant, open nonverbal '
        'displays are attractive at zero-acquaintance. PNAS, 113(15), '
        '4009–4014.',
    finding:
        'Orang dengan postur terbuka (lengan terbentang, badan tegak) lebih '
        'sering dipilih pada kesan pertama daripada orang dengan postur '
        'tertutup, karena terlihat lebih dominan.',
    url: _doi('10.1073/pnas.1508932113'),
  ),
  Source(
    id: 'gunnery2016',
    citation:
        'Gunnery, S. D., & Ruben, M. A. (2016). Perceptions of Duchenne and '
        'non-Duchenne smiles: A meta-analysis. Cognition and Emotion, '
        '30(3), 501–515.',
    finding:
        'Senyum Duchenne, yaitu senyum yang ikut mengangkat pipi dan '
        'menyipitkan mata, dinilai lebih tulus, menarik, dan dapat '
        'dipercaya.',
    url: _doi('10.1080/02699931.2015.1018817'),
  ),
];

/// Nomor urut sumber di daftar pustaka, mulai dari 1.
int sourceNumber(String id) => sources.indexWhere((s) => s.id == id) + 1;

const String _noTest =
    'Panduan dari praktik fotografer. Belum ada riset yang mengujinya '
    'langsung.';

/// Tingkat bukti tiap materi belajar, menurut id materi.
const Map<String, Evidence> lessonEvidence = {
  'rule-of-thirds': Evidence(
    EvidenceLevel.mixed,
    'Studi pada ribuan foto berkualitas menemukan rule of thirds jarang '
    'dipakai, dan untuk satu objek orang justru paling menyukai posisi '
    'tengah. Anggap sebagai alat latihan, bukan aturan wajib.',
    ['amirshahi2014', 'palmer2008', 'datta2006'],
  ),
  'subject-placement': Evidence(
    EvidenceLevel.research,
    'Eksperimen menemukan objek yang menghadap ke samping paling disukai '
    'bila menghadap ke arah dalam bingkai.',
    ['palmer2008'],
  ),
  'horizon': Evidence(
    EvidenceLevel.tradition,
    'Belum ada studi langsung tentang foto dengan horizon miring. '
    'Dasarnya: mata manusia memang lebih peka terhadap garis datar dan '
    'tegak, sehingga kemiringan kecil mudah terlihat.',
    ['appelle1972'],
  ),
  'sky-ground': Evidence(EvidenceLevel.tradition, _noTest),
  'leading-lines': Evidence(EvidenceLevel.tradition, _noTest),
  'framing': Evidence(EvidenceLevel.tradition, _noTest),
  'depth': Evidence(
    EvidenceLevel.tradition,
    'Benda yang saling menutupi dan perbedaan ukuran terbukti menjadi '
    'petunjuk kedalaman bagi mata. Bahwa foto dengan latar depan lebih '
    'indah belum diuji langsung.',
    ['cutting1995'],
  ),
  'symmetry': Evidence(
    EvidenceLevel.research,
    'Saat menilai pola, simetri adalah petunjuk keindahan terkuat, walau '
    'selera tiap orang berbeda.',
    ['jacobsen2002'],
  ),
  'clean-background': Evidence(
    EvidenceLevel.research,
    'Foto profesional cenderung sederhana dengan latar tidak ramai. '
    'Kepadatan visual juga terbukti memperlambat mata menemukan objek.',
    ['ke2006', 'rosenholtz2007'],
  ),
  'lighting': Evidence(
    EvidenceLevel.tradition,
    'Panduan umum fotografer potret. Riset estetika memakai kecerahan '
    'sebagai salah satu ciri foto bagus, tapi keunggulan golden hour '
    'belum diuji langsung.',
    ['datta2006', 'ke2006'],
  ),
  'headroom': Evidence(EvidenceLevel.tradition, _noTest),
  'crop-joints': Evidence(EvidenceLevel.tradition, _noTest),
  'focus': Evidence(
    EvidenceLevel.research,
    'Blur adalah salah satu pembeda terkuat antara foto biasa dan foto '
    'profesional.',
    ['ke2006', 'luo2008'],
  ),
  'negative-space': Evidence(EvidenceLevel.tradition, _noTest),
  'visual-balance': Evidence(
    EvidenceLevel.research,
    'Saat memotong foto, orang menyusun bagian yang paling mencolok '
    'supaya seimbang di sekitar tengah bingkai.',
    ['abeln2016'],
  ),
  'rule-of-odds': Evidence(
    EvidenceLevel.mixed,
    'Eksperimen besar pada susunan makanan tidak menemukan bukti '
    'konsisten bahwa jumlah ganjil lebih disukai. Pakai sebagai '
    'variasi, bukan keharusan.',
    ['woods2016'],
  ),
  'patterns': Evidence(EvidenceLevel.tradition, _noTest),
  'fill-frame': Evidence(
    EvidenceLevel.research,
    'Foto profesional cenderung sederhana dengan objek yang jelas. '
    'Mendekat adalah cara termudah untuk mencapainya.',
    ['ke2006'],
  ),
  'camera-height': Evidence(
    EvidenceLevel.mixed,
    'Riset iklan menemukan benda yang dipotret dari bawah atau sejajar '
    'mata dinilai lebih positif, tetapi sebagian temuannya gagal '
    'diulang.',
    ['meyerslevy1992'],
  ),
  'lens-distortion': Evidence(
    EvidenceLevel.research,
    'Diukur langsung: foto dari jarak 30 cm membuat pangkal hidung tampak '
    'sekitar 30% lebih lebar.',
    ['ward2018'],
  ),
  'vertical-lines': Evidence(EvidenceLevel.tradition, _noTest),
  'color-harmony': Evidence(
    EvidenceLevel.mixed,
    'Riset mendukung bahwa warna bertetangga terasa harmonis. Warna '
    'berseberangan memberi kontras kuat, tapi belum tentu dinilai '
    'harmonis.',
    ['schloss2011'],
  ),
  'tonal-contrast': Evidence(
    EvidenceLevel.research,
    'Bagian yang paling mencolok menarik perhatian, dan perbedaan terang '
    'antara objek dan latar membantu memilah foto bagus.',
    ['abeln2016', 'luo2008'],
  ),
  'subject-separation': Evidence(
    EvidenceLevel.research,
    'Perbedaan ketajaman, cahaya, dan warna antara objek dan latar '
    'terbukti menjadi ciri kuat foto bagus.',
    ['luo2008'],
  ),
  'silhouette': Evidence(EvidenceLevel.tradition, _noTest),
};

const Evidence _golden = Evidence(
  EvidenceLevel.mixed,
  'Riset puluhan tahun tidak menemukan bukti kuat bahwa golden ratio '
  'lebih indah daripada proporsi lain. Pakai sebagai variasi.',
  ['green1995'],
);

/// Tingkat bukti tiap garis bantu. Tanpa garis tidak punya label.
const Map<GridType, Evidence> gridEvidence = {
  GridType.thirds: Evidence(
    EvidenceLevel.mixed,
    'Studi menemukan rule of thirds jarang dipakai di foto berkualitas, '
    'dan objek tunggal di tengah juga disukai.',
    ['amirshahi2014', 'palmer2008'],
  ),
  GridType.goldenRatio: _golden,
  GridType.diagonal: Evidence(EvidenceLevel.tradition, _noTest),
  GridType.symmetry: Evidence(
    EvidenceLevel.research,
    'Simetri adalah petunjuk keindahan terkuat saat orang menilai pola.',
    ['jacobsen2002'],
  ),
  GridType.goldenSpiral: _golden,
  GridType.goldenTriangle: _golden,
};

/// Tingkat bukti tiap contoh pose, menurut id pose.
const Map<String, Evidence> poseEvidence = {
  'santai': Evidence(EvidenceLevel.tradition, _noTest),
  'pinggang-dua': Evidence(
    EvidenceLevel.mixed,
    'Riset menemukan postur terbuka dinilai lebih dominan dan menarik. '
    'Klaim "terlihat ramping" berasal dari praktik fotografer.',
    ['vacharkulksemsuk2016'],
  ),
  'pinggang-satu': Evidence(EvidenceLevel.tradition, _noTest),
  'melambai': Evidence(
    EvidenceLevel.mixed,
    'Lengan terangkat termasuk postur terbuka, yang pada kesan pertama '
    'dinilai lebih menarik. Studinya tentang kesan pertama, bukan foto.',
    ['vacharkulksemsuk2016'],
  ),
  'lipat-tangan': Evidence(
    EvidenceLevel.mixed,
    'Lipat tangan termasuk postur tertutup. Pada kesan pertama, postur '
    'terbuka lebih disukai, jadi pose ini cocok untuk kesan serius.',
    ['vacharkulksemsuk2016'],
  ),
  'jalan': Evidence(
    EvidenceLevel.mixed,
    'Senyum spontan yang sampai ke mata dinilai lebih tulus. Bahwa foto '
    'candid lebih bagus belum diuji langsung.',
    ['gunnery2016'],
  ),
  'tangan-dagu': Evidence(EvidenceLevel.tradition, _noTest),
};
