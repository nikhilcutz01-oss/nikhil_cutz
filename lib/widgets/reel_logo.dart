import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Exact procedural replication of Vadim Carazan's "Reel logo animation":
/// - Single dot splits into 5
/// - Center dot grows into the rounded square (outer dots invert to white)
/// - 4 white dots spin and sweep out the white-to-blue gradient C-arcs
/// - Holds, retracts arcs, collapses square back to 1 dot, and loops.
class AnimatedReelLogo extends StatefulWidget {
  const AnimatedReelLogo({
    super.key,
    this.size = 40,
    this.squareColor = const Color(0xFF1426FF),
    this.dotColor = const Color(0xFF2563FF),
    this.duration = const Duration(milliseconds: 5600),
    this.hovered = false,
  });

  final double size;
  final Color squareColor;
  final Color dotColor;
  final Duration duration;
  final bool hovered;

  @override
  State<AnimatedReelLogo> createState() => _AnimatedReelLogoState();
}

class _AnimatedReelLogoState extends State<AnimatedReelLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration);
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _running) {
      _c.stop();
      _c.value = 0.0; // resting full mark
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
    return RepaintBoundary(
      child: AnimatedScale(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        scale: widget.hovered ? 1.08 : 1.0,
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, _) => CustomPaint(
              painter: ReelLogoPainter(
                t: _c.value,
                squareColor: widget.squareColor,
                dotColor: widget.dotColor,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ReelLogoPainter extends CustomPainter {
  const ReelLogoPainter({
    required this.t,
    this.squareColor = const Color(0xFF1426FF),
    this.dotColor = const Color(0xFF1426FF),
    this.introOnly = false,
  });

  /// Loop progress in `0..1`.
  /// When [introOnly] is false (default full loop):
  /// - 0.00..0.08: resting hold
  /// - 0.08..0.16: arcs retract into 4 white dots
  /// - 0.16..0.25: square collapses into center dot (dots invert to blue)
  /// - 0.25..0.32: 4 blue dots fold into 1 center dot
  /// - 0.32..0.42: 1 center dot splits into 5 blue dots
  /// - 0.42..0.50: center dot expands into rounded square (dots invert to white)
  /// - 0.50..0.76: 4 white dots spin once and sweep out the 4 gradient arcs
  /// - 0.76..1.00: resting hold
  ///
  /// When [introOnly] is true (for splash intro starting from 1 dot):
  /// - 0.00..0.16: 1 center dot splits into 5 blue dots
  /// - 0.16..0.32: center dot expands into blue rounded square (dots invert to white)
  /// - 0.32..0.78: 4 white dots spin once and draw the 4 gradient arcs
  /// - 0.78..1.00: resting hold
  final double t;
  final Color squareColor;
  final Color dotColor;
  final bool introOnly;

  static double _seg(double x, double a, double b, [Curve curve = Curves.easeInOutCubic]) =>
      curve.transform(((x - a) / (b - a)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);

    // Geometry constants matching the Dribbble Reel mark
    final strokeW = s * .115;
    final dotR = strokeW * .5;
    final arcR = s * .25 - dotR; // outer edge of arcs sits flush/concentric with square rounded corners
    final quadCenters = [
      center + Offset(-s * .25, -s * .25), // Top-Left
      center + Offset(s * .25, -s * .25), // Top-Right
      center + Offset(s * .25, s * .25), // Bottom-Right
      center + Offset(-s * .25, s * .25), // Bottom-Left
    ];
    const baseHeadAngles = [0.28, 0.28 + math.pi / 2, 0.28 + math.pi, 0.28 + 3 * math.pi / 2];

    // Compute normalized state parameters from t
    late final double squareExtent; // 0 = center dot, 1 = full square
    late final double outerDist; // 0 = merged at center, 1 = on quadrant arc
    late final double outerDotScale; // slight scale of outer dots
    late final double spinAngle; // spin offset around quadrant center
    late final double arcSweep; // 0..3.85 rad arc length
    late final double outerTwist; // slight cross tilt during split/merge

    if (introOnly) {
      final split = _seg(t, 0.02, 0.18, Curves.easeOutBack);
      final expand = _seg(t, 0.18, 0.34, Curves.easeInOutCubic);
      final spin = _seg(t, 0.34, 0.78, Curves.easeOutCubic);
      final arcGrow = _seg(t, 0.34, 0.68, Curves.easeInOutCubic);

      outerDist = split;
      outerDotScale = 0.78 + 0.22 * expand;
      outerTwist = (1 - expand) * 0.22;
      squareExtent = expand;
      spinAngle = spin * math.pi * 2;
      arcSweep = arcGrow * 3.85;
    } else {
      if (t < 0.08) {
        // Resting hold
        squareExtent = 1;
        outerDist = 1;
        outerDotScale = 1;
        spinAngle = 0;
        arcSweep = 3.85;
        outerTwist = 0;
      } else if (t < 0.16) {
        // Arcs retract smoothly into 4 white dots
        final r = _seg(t, 0.08, 0.16, Curves.easeInCubic);
        squareExtent = 1;
        outerDist = 1;
        outerDotScale = 1;
        spinAngle = -r * 0.45;
        arcSweep = (1 - r) * 3.85;
        outerTwist = 0;
      } else if (t < 0.25) {
        // Blue square collapses into center dot, inverting dots to blue
        final c = _seg(t, 0.16, 0.25, Curves.easeInCubic);
        squareExtent = 1 - c;
        outerDist = 1;
        outerDotScale = 1 - 0.18 * c;
        spinAngle = -0.45;
        arcSweep = 0;
        outerTwist = c * 0.22;
      } else if (t < 0.33) {
        // 4 outer blue dots fold into 1 center dot
        final f = _seg(t, 0.25, 0.33, Curves.easeInBack);
        squareExtent = 0;
        outerDist = 1 - f;
        outerDotScale = 0.82;
        spinAngle = -0.45;
        arcSweep = 0;
        outerTwist = 0.22;
      } else if (t < 0.42) {
        // 1 center dot splits into 5 blue dots
        final sp = _seg(t, 0.33, 0.42, Curves.easeOutBack);
        squareExtent = 0;
        outerDist = sp;
        outerDotScale = 0.82;
        spinAngle = 0;
        arcSweep = 0;
        outerTwist = 0.22;
      } else if (t < 0.50) {
        // Center dot grows into blue rounded square, inverting dots to white
        final ex = _seg(t, 0.42, 0.50, Curves.easeInOutCubic);
        squareExtent = ex;
        outerDist = 1;
        outerDotScale = 0.82 + 0.18 * ex;
        spinAngle = 0;
        arcSweep = 0;
        outerTwist = (1 - ex) * 0.22;
      } else if (t < 0.76) {
        // 4 white dots spin once and sweep out the 4 gradient C-arcs
        final sp = _seg(t, 0.50, 0.76, Curves.easeOutCubic);
        final arcGrow = _seg(t, 0.50, 0.68, Curves.easeInOutCubic);
        squareExtent = 1;
        outerDist = 1;
        outerDotScale = 1;
        spinAngle = sp * math.pi * 2;
        arcSweep = arcGrow * 3.85;
        outerTwist = 0;
      } else {
        // End hold
        squareExtent = 1;
        outerDist = 1;
        outerDotScale = 1;
        spinAngle = 0;
        arcSweep = 3.85;
        outerTwist = 0;
      }
    }

    // Compute the 4 outer dot positions (interpolated between center dot and quadrant arc position)
    final outerPositions = <Offset>[];
    for (var i = 0; i < 4; i++) {
      final qc = quadCenters[i];
      final headAngle = baseHeadAngles[i] - spinAngle;
      final targetPos = qc + Offset(math.cos(headAngle), math.sin(headAngle)) * arcR;
      final rel = targetPos - center;
      // Apply slight cross twist while outside the square (matching the rotated cross in Dribbble)
      final cosT = math.cos(outerTwist);
      final sinT = math.sin(outerTwist);
      final twisted = Offset(rel.dx * cosT - rel.dy * sinT, rel.dx * sinT + rel.dy * cosT);
      outerPositions.add(center + twisted * outerDist);
    }

    // 1. Draw the 4 outer dots in dotColor (visible when outside the expanding/collapsing square)
    final outerPaint = Paint()..color = dotColor;
    final rOut = dotR * outerDotScale;
    for (final pos in outerPositions) {
      canvas.drawCircle(pos, rOut, outerPaint);
    }

    // 2. Center dot / morphing rounded square
    final centerMinSize = dotR * 2.25;
    final sqSize = ui.lerpDouble(centerMinSize, s, squareExtent)!;
    // Morph cleanly from a true circle (radius = sqSize/2) to rounded squircle (radius = sqSize * 0.25)
    final cornerFrac = ui.lerpDouble(0.5, 0.25, Curves.easeInOut.transform(squareExtent))!;
    final sqRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: sqSize, height: sqSize),
      Radius.circular(sqSize * cornerFrac),
    );
    canvas.drawRRect(sqRRect, Paint()..color = squareColor);

    // 3. Clip to the expanding/collapsing blue square and draw white dots + gradient C-arcs inside
    if (squareExtent > 0.02) {
      canvas.save();
      canvas.clipRRect(sqRRect);

      if (arcSweep > 0.03) {
        for (var i = 0; i < 4; i++) {
          final qc = quadCenters[i];
          final headAngle = baseHeadAngles[i] - spinAngle;

          final m = Matrix4.identity()
            ..translateByDouble(qc.dx, qc.dy, 0, 1)
            ..rotateZ(headAngle)
            ..translateByDouble(-qc.dx, -qc.dy, 0, 1);

          final arcPaint = Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeW
            ..strokeCap = StrokeCap.butt
            ..shader = ui.Gradient.sweep(
              qc,
              [Colors.white, Colors.white, Colors.white.withValues(alpha: .42), squareColor.withValues(alpha: 0), squareColor.withValues(alpha: 0)],
              const [0.0, 0.08, 0.48, 0.94, 1.0],
              TileMode.clamp,
              0.0,
              arcSweep,
              m.storage,
            );

          canvas.drawArc(
            Rect.fromCircle(center: qc, radius: arcR),
            headAngle,
            arcSweep,
            false,
            arcPaint,
          );
        }
      }

      // Draw solid white heads on top of the gradient arc tips (or plain white dots before/after spin)
      final whitePaint = Paint()..color = Colors.white;
      for (final pos in outerPositions) {
        canvas.drawCircle(pos, rOut, whitePaint);
      }

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ReelLogoPainter old) =>
      old.t != t || old.squareColor != squareColor || old.dotColor != dotColor || old.introOnly != introOnly;
}
