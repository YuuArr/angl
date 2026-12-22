/// Mode kamera yang sedang aktif.
enum CameraMode {
  composition('Komposisi'),
  pose('Pose');

  const CameraMode(this.label);

  final String label;
}
