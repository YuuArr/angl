/// Garis bantu komposisi yang bisa ditampilkan di atas kamera.
enum GridType {
  none('Tanpa garis', 'Garis bantu dimatikan.'),
  thirds(
    'Rule of thirds',
    'Letakkan objek utama atau mata di salah satu titik potong. '
        'Horizon di garis atas atau bawah, bukan di tengah.',
  ),
  goldenRatio(
    'Golden ratio',
    'Mirip rule of thirds, tapi garisnya lebih ke tengah (0,382 dan 0,618). '
        'Riset belum membuktikan proporsi ini lebih indah, jadi pakai '
        'sebagai variasi.',
  ),
  diagonal(
    'Diagonal',
    'Susun garis jalan, pagar, atau tubuh mengikuti diagonal '
        'supaya foto terasa lebih dinamis.',
  ),
  symmetry(
    'Simetri',
    'Untuk bangunan, pantulan air, atau lorong: '
        'samakan sisi kiri dan kanan terhadap garis tengah.',
  ),
  goldenSpiral(
    'Spiral emas',
    'Letakkan objek utama di pusat lilitan spiral (kanan bawah), lalu biarkan '
        'bentuk lain di foto mengikuti lengkungnya ke arah sana.',
  ),
  goldenTriangle(
    'Segitiga emas',
    'Cocok untuk foto dengan garis miring. Susun garis utama mengikuti '
        'diagonal dan taruh objek di titik pertemuan garis.',
  );

  const GridType(this.label, this.tip);

  final String label;

  /// Penjelasan singkat kapan dan bagaimana garis ini dipakai.
  final String tip;

  /// Jenis garis berikutnya, kembali ke [none] setelah yang terakhir.
  GridType get next => values[(index + 1) % values.length];
}
