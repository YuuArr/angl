import 'package:angl/features/camera/camera_mode.dart';
import 'package:angl/features/composition/grid_type.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

/// Ukuran tombol bulat dan jarak antartombol di bar atas.
const double _button = 40;
const double _gap = 6;

/// Bar atas: garis bantu, belajar, titik arah, horizon, dan menu.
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
    required this.onOpenAbout,
  });

  final GridType grid;
  final bool showHorizon;

  /// Titik arah (rule of thirds) sedang tampil.
  final bool aimOn;
  final VoidCallback onToggleAim;
  final VoidCallback onNextGrid;
  final VoidCallback onShowTip;
  final VoidCallback onToggleHorizon;
  final VoidCallback onOpenSpots;
  final VoidCallback onOpenHistory;
  final VoidCallback onOpenLearn;
  final VoidCallback onOpenAbout;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Pill mengisi sisa ruang supaya nama garis tidak terpotong.
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: _GridPill(
              label: grid.label,
              onTap: onNextGrid,
              onLongPress: grid == GridType.none ? null : onShowTip,
            ),
          ),
        ),
        const SizedBox(width: _gap),
        GlassIconButton(
          icon: Icons.school,
          tooltip: 'Belajar foto',
          onPressed: onOpenLearn,
          size: _button,
          iconColor: AnglColors.orange,
        ),
        const SizedBox(width: _gap),
        GlassIconButton(
          icon: Icons.my_location,
          tooltip: aimOn ? 'Sembunyikan titik arah' : 'Tampilkan titik arah',
          onPressed: onToggleAim,
          active: aimOn,
          size: _button,
        ),
        const SizedBox(width: _gap),
        GlassIconButton(
          icon: Icons.straighten,
          tooltip: showHorizon ? 'Sembunyikan horizon' : 'Tampilkan horizon',
          onPressed: onToggleHorizon,
          active: showHorizon,
          size: _button,
        ),
        const SizedBox(width: _gap),
        Glass(
          radius: _button / 2,
          child: SizedBox.square(
            dimension: _button,
            child: PopupMenuButton<VoidCallback>(
              tooltip: 'Menu',
              icon: const Icon(Icons.more_vert, color: Colors.white, size: 21),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                _item(onOpenLearn, Icons.school, 'Belajar foto'),
                _item(onOpenSpots, Icons.place, 'Spot foto Bandung'),
                _item(onOpenHistory, Icons.history, 'Riwayat analisis'),
                if (grid != GridType.none)
                  _item(onShowTip, Icons.help_outline, 'Tentang garis ini'),
                _item(onOpenAbout, Icons.info_outline, 'Tentang Angl'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<VoidCallback> _item(
    VoidCallback action,
    IconData icon,
    String label,
  ) => PopupMenuItem(
    value: action,
    child: Row(
      children: [
        Icon(icon, color: AnglColors.orange, size: 20),
        const SizedBox(width: 12),
        Text(label),
      ],
    ),
  );
}

class _GridPill extends StatelessWidget {
  const _GridPill({required this.label, required this.onTap, this.onLongPress});

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Ganti garis bantu (tekan lama: penjelasan)',
      child: Glass(
        radius: 21,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.grid_on, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  // Mengecil bila ruang sempit atau font HP besar,
                  // supaya nama garis tidak pernah terpotong.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pilihan mode berupa teks seperti kamera bawaan HP: mode aktif oranye
/// dengan titik kecil di bawahnya.
class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key, required this.mode, required this.onChanged});

  final CameraMode mode;
  final ValueChanged<CameraMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final m in CameraMode.values)
          Semantics(
            button: true,
            selected: m == mode,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(m),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 13,
                        letterSpacing: 1.2,
                        fontWeight: m == mode
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: m == mode ? AnglColors.orange : Colors.white60,
                      ),
                      child: Text(m.label.toUpperCase()),
                    ),
                    const SizedBox(height: 4),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: m == mode ? 5 : 0,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: AnglColors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Bar bawah: analisis AI, tombol jepret, dan ganti kamera.
class BottomControls extends StatelessWidget {
  const BottomControls({
    super.key,
    required this.busy,
    required this.canSwitch,
    required this.onShutter,
    required this.onSwitchCamera,
    this.onAnalyze,
    this.armed = false,
    this.highlight = false,
  });

  final bool busy;

  /// True saat Mode Sendiri sedang berjalan: tombol jadi tombol batal.
  final bool armed;

  /// Tombol jepret menyala, misalnya di langkah terakhir tutorial.
  final bool highlight;
  final bool canSwitch;
  final VoidCallback onShutter;
  final VoidCallback onSwitchCamera;
  final VoidCallback? onAnalyze;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _AiButton(onPressed: busy || armed ? null : onAnalyze),
        _Shutter(
          busy: busy,
          armed: armed,
          highlight: highlight,
          onTap: onShutter,
        ),
        GlassIconButton(
          icon: Icons.cameraswitch,
          tooltip: 'Ganti kamera',
          onPressed: canSwitch && !busy && !armed ? onSwitchCamera : null,
          size: 52,
        ),
      ],
    );
  }
}

class _AiButton extends StatelessWidget {
  const _AiButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Tooltip(
      message: 'Analisis dengan AI',
      child: Semantics(
        button: true,
        label: 'Analisis dengan AI',
        child: GestureDetector(
          onTap: onPressed,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: enabled ? 1 : 0.4,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: AnglColors.sunset,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AnglColors.orange.withValues(alpha: 0.45),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.black,
                size: 26,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Shutter extends StatefulWidget {
  const _Shutter({
    required this.busy,
    required this.armed,
    required this.highlight,
    required this.onTap,
  });

  final bool busy;
  final bool armed;
  final bool highlight;
  final VoidCallback onTap;

  @override
  State<_Shutter> createState() => _ShutterState();
}

class _ShutterState extends State<_Shutter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _syncGlow();
  }

  @override
  void didUpdateWidget(_Shutter old) {
    super.didUpdateWidget(old);
    _syncGlow();
  }

  void _syncGlow() {
    if (widget.highlight && !_glow.isAnimating) {
      _glow.repeat(reverse: true);
    } else if (!widget.highlight && _glow.isAnimating) {
      _glow
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ring = widget.armed || widget.highlight
        ? AnglColors.orange
        : Colors.white;
    return Semantics(
      button: true,
      label: widget.armed ? 'Batalkan' : 'Ambil foto',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        onTap: widget.busy ? null : widget.onTap,
        child: AnimatedBuilder(
          animation: _glow,
          builder: (context, child) => Container(
            width: 82,
            height: 82,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ring, width: 4),
              boxShadow: [
                if (widget.highlight)
                  BoxShadow(
                    color: AnglColors.orange.withValues(
                      alpha: 0.25 + 0.45 * _glow.value,
                    ),
                    blurRadius: 12 + 18 * _glow.value,
                    spreadRadius: 2 * _glow.value,
                  ),
              ],
            ),
            child: child,
          ),
          child: AnimatedScale(
            duration: const Duration(milliseconds: 100),
            scale: _pressed ? 0.88 : 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: widget.busy
                    ? Colors.white38
                    : widget.armed
                    ? AnglColors.orange
                    : Colors.white,
              ),
              child: widget.armed
                  ? const Icon(Icons.stop, color: Colors.black, size: 34)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
