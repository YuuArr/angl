/// Mode kamera yang sedang aktif.
enum CameraMode {
  composition('Komposisi'),
  pose('Pose'),
  self('Sendiri');

  const CameraMode(this.label);

  final String label;

  /// Mode yang menjalankan deteksi pose.
  bool get usesPose => this != composition;
}
