import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Animated brand emblem matching the site's obsidian, crimson-red, and electric-blue theme.
class AnimatedBrandEmblem extends StatefulWidget {
  const AnimatedBrandEmblem({super.key, this.size = 40, this.hovered = false});
  final double size;
  final bool hovered;

  @override
  State<AnimatedBrandEmblem> createState() => _AnimatedBrandEmblemState();
}

class _AnimatedBrandEmblemState extends State<AnimatedBrandEmblem> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600));
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _running) {
      _c.stop();
      _c.value = .25;
      _running = false;
    } else if (!still && !_running) {
      _c.repeat();
      _running = true;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return RepaintBoundary(
      child: AnimatedScale(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutBack,
        scale: widget.hovered ? 1.09 : 1.0,
        child: SizedBox(
          width: s,
          height: s,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: BrandEmblemPainter(phase: _c.value, hovered: widget.hovered),
            ),
          ),
        ),
      ),
    );
  }
}

class BrandEmblemPainter extends CustomPainter {
  BrandEmblemPainter({required this.phase, required this.hovered});
  final double phase;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & size;
    final radius = Radius.circular(s * .28);
    final rrect = RRect.fromRectAndRadius(rect.deflate(s * .04), radius);
    final center = rect.center;

    // Subtle ambient dual-color glow behind the emblem (cheap radial, no blur filter)
    final glowAlpha = hovered ? .35 : .18;
    canvas.drawCircle(
      center,
      s * .52,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          s * .52,
          [AppColors.red.withValues(alpha: glowAlpha), AppColors.blue.withValues(alpha: glowAlpha * .5), Colors.transparent],
          const [0.2, 0.65, 1.0],
        ),
    );

    // Dark obsidian / indigo gradient fill matching site theme
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const [Color(0xFF171D38), Color(0xFF0B0E1B), Color(0xFF140914)],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Animated orbiting neon rim (crimson -> electric blue -> cyan -> crimson)
    final angle = phase * math.pi * 2;
    final sweepMatrix = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(angle)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.8, s * .065)
      ..shader = ui.Gradient.sweep(
        center,
        const [
          AppColors.red,
          Color(0xFFFF4D58),
          AppColors.blue,
          AppColors.blueGlow,
          Color(0xFF232842),
          AppColors.red,
        ],
        const [0.0, 0.2, 0.48, 0.68, 0.85, 1.0],
        TileMode.clamp,
        0.0,
        math.pi * 2,
        sweepMatrix.storage,
      );
    // Rotate sweep around center cleanly via canvas transform
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRRect(rrect, borderPaint);

    // Subtle diagonal glass shimmer passing across the emblem
    final shimmerX = (phase * 2.4 - 0.7) * s;
    final shimmerPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(shimmerX - s * .35, 0),
        Offset(shimmerX + s * .35, s),
        [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: hovered ? .18 : .09), Colors.white.withValues(alpha: 0)],
        const [0.0, 0.5, 1.0],
      );
    canvas.drawRect(rect, shimmerPaint);

    // Inner razor-cut play emblem:
    // Left crimson play half + right electric-blue play tip separated by a glowing diagonal cut slash.
    final padL = s * .28;
    final padR = s * .76;
    final padT = s * .23;
    final padB = s * .77;
    final midY = s * .5;
    final cutShift = hovered ? s * .025 : s * .012;

    // Full play triangle vertices: (padL, padT) -> (padR, midY) -> (padL, padB)
    // Cut line goes from (s*.52, padT - s*.04) to (s*.35, padB + s*.04)
    final cutTop = Offset(s * .56, padT - s * .03);
    final cutBot = Offset(s * .37, padB + s * .03);

    // Left crimson half (slightly shifted up-left on hover)
    final redHalf = Path()
      ..moveTo(padL - cutShift * .5, padT - cutShift * .3)
      ..lineTo(s * .52 - cutShift * .5, padT + (midY - padT) * .42 - cutShift * .3)
      ..lineTo(s * .39 - cutShift * .5, padB - cutShift * .3)
      ..lineTo(padL - cutShift * .5, padB - cutShift * .3)
      ..close();
    canvas.drawPath(
      redHalf,
      Paint()
        ..shader = ui.Gradient.linear(Offset(padL, padT), Offset(s * .5, padB), const [Color(0xFFFF4B56), AppColors.red]),
    );

    // Right electric-blue half (slightly shifted down-right on hover)
    final blueHalf = Path()
      ..moveTo(s * .56 + cutShift * .5, padT + (midY - padT) * .50 + cutShift * .3)
      ..lineTo(padR + cutShift * .5, midY + cutShift * .3)
      ..lineTo(s * .43 + cutShift * .5, padB - (padB - midY) * .12 + cutShift * .3)
      ..close();
    canvas.drawPath(
      blueHalf,
      Paint()
        ..shader = ui.Gradient.linear(Offset(s * .45, padT), Offset(padR, padB), const [AppColors.blueGlow, AppColors.blue]),
    );

    // Crisp white diagonal razor-cut beam along the seam
    final pulse = 0.72 + 0.28 * math.sin(phase * math.pi * 2);
    canvas.drawLine(
      cutBot,
      cutTop,
      Paint()
        ..color = Colors.white.withValues(alpha: hovered ? 1.0 : pulse)
        ..strokeWidth = math.max(1.5, s * .048)
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(BrandEmblemPainter old) => old.phase != phase || old.hovered != hovered;
}
