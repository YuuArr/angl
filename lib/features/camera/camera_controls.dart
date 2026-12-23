import 'package:material_ui/material_ui.dart';

import 'package:angl/features/composition/grid_type.dart';

/// Bar atas: ganti garis bantu, penjelasan, dan nyala/mati horizon.
class TopControls extends StatelessWidget {
  const TopControls({
    super.key,
    required this.grid,
    required this.showHorizon,
    required this.aimOn,
    required this.onToggleAim,
    required this.onNextGrid,
    required this.onShowTip,
    required this.onToggleHorizon,
    required this.onOpenSpots,
    required this.onOpenHistory,
    required this.onOpenLearn,
  });

  final GridType grid;
  final bool showHorizon;

  /// Titik arah untuk mata (rule of thirds) sedang tampil.
  final bool aimOn;
  final VoidCallback onToggleAim;
  final VoidCallback onNextGrid;
  final VoidCallback onShowTip;
  final VoidCallback onToggleHorizon;
  final VoidCallback onOpenSpots;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenLearn;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _Pill(
          icon: Icons.grid_on,
          label: grid.label,
          onTap: onNextGrid,
          tooltip: 'Ganti garis bantu',
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: 'Kenapa garis ini?',
          onPressed: grid == GridType.none ? null : onShowTip,
          icon: const Icon(Icons.help_outline, color: Colors.white),
        ),
        const Spacer(),
        IconButton(
          tooltip: aimOn ? 'Sembunyikan titik arah' : 'Tampilkan titik arah',
          onPressed: onToggleAim,
          icon: Icon(
            Icons.my_location,
            color: aimOn ? Colors.white : Colors.white38,
          ),
        ),
        IconButton(
          tooltip: showHorizon ? 'Sembunyikan horizon' : 'Tampilkan horizon',
          onPressed: onToggleHorizon,
          icon: Icon(
            Icons.straighten,
            color: showHorizon ? Colors.white : Colors.white38,
          ),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'Menu',
          icon: const Icon(Icons.more_vert, color: Colors.white),
          onSelected: (action) => action(),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: onOpenSpots,
              child: const ListTile(
                leading: Icon(Icons.place),
                title: Text('Spot foto Bandung'),
              ),
            ),
            PopupMenuItem(
              value: onOpenLearn,
              child: const ListTile(
                leading: Icon(Icons.school),
                title: Text('Belajar foto'),
              ),
            ),
            PopupMenuItem(
              value: onOpenHistory,
              child: const ListTile(
                leading: Icon(Icons.history),
                title: Text('Riwayat analisis'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Bar bawah: tombol jepret dan ganti kamera depan/belakang.
class BottomControls extends StatelessWidget {
  const BottomControls({
    super.key,
    required this.busy,
    required this.canSwitch,
    required this.onShutter,
    required this.onSwitchCamera,
    this.armed = false,
    this.leading,
  });

  final bool busy;

  /// True saat Mode Sendiri sedang berjalan: tombol jadi tombol batal.
  final bool armed;

  /// Tombol di kiri tombol jepret, misalnya Analisis.
  final Widget? leading;
  final bool canSwitch;
  final VoidCallback onShutter;
  final VoidCallback onSwitchCamera;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SizedBox(width: 48, child: leading),
        Semantics(
          button: true,
          label: armed ? 'Batalkan' : 'Ambil foto',
          child: GestureDetector(
            onTap: busy ? null : onShutter,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                color: busy ? Colors.white54 : Colors.white24,
              ),
              child: armed
                  ? const Icon(Icons.stop, color: Colors.white, size: 36)
                  : null,
            ),
          ),
        ),
        IconButton(
          tooltip: 'Ganti kamera',
          onPressed: canSwitch && !busy && !armed ? onSwitchCamera : null,
          icon: const Icon(Icons.cameraswitch, color: Colors.white, size: 30),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.black45,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(label, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
