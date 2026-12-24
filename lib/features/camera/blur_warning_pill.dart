import 'package:angl/features/camera/sharpness.dart';
import 'package:angl/ui/app_theme.dart';
import 'package:angl/ui/glass.dart';
import 'package:material_ui/material_ui.dart';

/// Peringatan kecil di atas pratinjau saat HP goyang atau gambar buram.
class BlurWarningPill extends StatelessWidget {
  const BlurWarningPill({super.key, required this.warning});

  final BlurWarning warning;

  @override
  Widget build(BuildContext context) {
    final text = blurWarningText(warning);
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: text == null
          ? const SizedBox.shrink(key: ValueKey('none'))
          : Glass(
              key: ValueKey(warning),
              radius: 18,
              tint: const Color(0xB3451A03),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    warning == BlurWarning.shaky
                        ? Icons.vibration
                        : Icons.blur_on,
                    color: AnglColors.amber,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      text,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
