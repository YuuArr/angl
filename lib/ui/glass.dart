import 'dart:ui';

import 'package:angl/ui/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Panel kaca buram di atas preview kamera.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint = const Color(0x66000000),
    this.border = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color tint;
  final bool border;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    return ClipRRect(
      borderRadius: shape,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tint,
            borderRadius: shape,
            border: border ? Border.all(color: const Color(0x26FFFFFF)) : null,
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Tombol bulat kaca untuk ikon di kamera.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.active = true,
    this.size = 44,
    this.iconColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool active;
  final double size;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final color = onPressed == null
        ? Colors.white24
        : iconColor ?? (active ? Colors.white : Colors.white38);
    return Tooltip(
      message: tooltip,
      child: Glass(
        radius: size / 2,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, color: color, size: size * 0.5),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ikon di dalam lingkaran gradasi senja.
class SunsetBadge extends StatelessWidget {
  const SunsetBadge({super.key, required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AnglColors.sunset,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AnglColors.orange.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Icon(icon, color: Colors.black, size: size * 0.5),
    );
  }
}

/// Teks dengan isi gradasi senja, untuk judul besar.
class SunsetText extends StatelessWidget {
  const SunsetText(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: AnglColors.sunset.createShader,
      blendMode: BlendMode.srcIn,
      child: Text(text, style: style),
    );
  }
}
