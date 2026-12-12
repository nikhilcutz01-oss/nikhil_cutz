import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Authentic brand logos for the Toolkit editing software cards.
class ToolLogo extends StatelessWidget {
  const ToolLogo({super.key, required this.short, this.size = 54});
  final String short;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (short == 'DR') {
      return RepaintBoundary(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * .22),
          child: Image.asset(
            'assets/images/davinci_logo.png',
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: 128,
            cacheHeight: 128,
          ),
        ),
      );
    }
    if (short == 'Cc') {
      return RepaintBoundary(
        child: Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(size * .18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * .22),
          ),
          child: Image.asset(
            'assets/images/capcut_logo.png',
            fit: BoxFit.contain,
            cacheWidth: 128,
            cacheHeight: 128,
          ),
        ),
      );
    }
    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _ToolLogoPainter(short)),
      ),
    );
  }
}

class _ToolLogoPainter extends CustomPainter {
  _ToolLogoPainter(this.short);
  final String short;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect.deflate(1), Radius.circular(s * .22));

    switch (short) {
      case 'Pr':
        _paintAdobeBadge(canvas, rect, rrect, s, 'Pr', const Color(0xFF00005B), const Color(0xFF9999FF));
      case 'Ae':
        _paintAdobeBadge(canvas, rect, rrect, s, 'Ae', const Color(0xFF00005B), const Color(0xFF9999FF));
      case 'DR':
        _paintDaVinci(canvas, rect, rrect, s);
      case 'Cc':
        _paintCapCut(canvas, rect, rrect, s);
      default:
        _paintAdobeBadge(canvas, rect, rrect, s, short, const Color(0xFF10131F), Colors.white);
    }
  }

  void _paintAdobeBadge(Canvas canvas, Rect rect, RRect rrect, double s, String code, Color bg, Color fg) {
    canvas.drawRRect(rrect, Paint()..color = bg);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = fg.withValues(alpha: .45),
    );
    final tp = TextPainter(
      text: TextSpan(
        text: code,
        style: TextStyle(fontFamily: 'Manrope', fontSize: s * .44, fontWeight: FontWeight.w800, color: fg, letterSpacing: -.8, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
  }

  void _paintDaVinci(Canvas canvas, Rect rect, RRect rrect, double s) {
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [Color(0xFF181C2E), Color(0xFF0B0E1A)]),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white24,
    );
    final c = rect.center;
    final orbit = s * .175;
    final dotR = s * .145;
    final wheels = [
      (-math.pi / 2, const Color(0xFFFF4D4D), const Color(0xFFD92626)), // top red
      (math.pi / 6, const Color(0xFF34D399), const Color(0xFF059669)), // bottom-right green
      (5 * math.pi / 6, const Color(0xFF60A5FA), const Color(0xFF2563EB)), // bottom-left blue
    ];
    for (final (ang, c1, c2) in wheels) {
      final dc = c + Offset(math.cos(ang), math.sin(ang)) * orbit;
      canvas.drawCircle(
        dc,
        dotR,
        Paint()..shader = ui.Gradient.radial(dc - Offset(dotR * .25, dotR * .25), dotR * 1.3, [c1, c2]),
      );
      canvas.drawCircle(dc, dotR * .42, Paint()..color = const Color(0xFF0E1220));
    }
    canvas.drawCircle(c, s * .07, Paint()..color = Colors.white.withValues(alpha: .9));
  }

  void _paintCapCut(Canvas canvas, Rect rect, RRect rrect, double s) {
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [Color(0xFF1E2028), Color(0xFF0B0C10)]),
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Colors.white30,
    );
    // Authentic CapCut interlocking chevron / ribbon cutout mark in crisp white
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(2.6, s * .072)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final l = s * .24;
    final r = s * .76;
    final t = s * .28;
    final b = s * .72;
    final midX = s * .5;
    final midY = s * .5;

    final upper = Path()
      ..moveTo(l, midY - s * .04)
      ..lineTo(l, t + s * .05)
      ..quadraticBezierTo(l, t, l + s * .06, t)
      ..lineTo(midX + s * .05, t)
      ..lineTo(r, b - s * .04)
      ..lineTo(r, midY + s * .05);

    final lower = Path()
      ..moveTo(l, midY + s * .04)
      ..lineTo(l, b - s * .05)
      ..quadraticBezierTo(l, b, l + s * .06, b)
      ..lineTo(midX + s * .05, b)
      ..lineTo(r, t + s * .04)
      ..lineTo(r, midY - s * .05);

    canvas.drawPath(upper, p);
    canvas.drawPath(lower, p);
  }

  @override
  bool shouldRepaint(_ToolLogoPainter old) => old.short != short;
}

enum SocialPlatform { whatsapp, email, instagram }

/// Jitter-style animated official logos for WhatsApp, Gmail/Email, and Instagram.
class AnimatedSocialLogo extends StatefulWidget {
  const AnimatedSocialLogo({super.key, required this.platform, this.size = 46, this.hovered = false});
  final SocialPlatform platform;
  final double size;
  final bool hovered;

  @override
  State<AnimatedSocialLogo> createState() => _AnimatedSocialLogoState();
}

class _AnimatedSocialLogoState extends State<AnimatedSocialLogo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (!MediaQuery.disableAnimationsOf(context)) {
        _c.forward();
      } else {
        _c.value = 1.0;
      }
    }
  }

  @override
  void didUpdateWidget(AnimatedSocialLogo old) {
    super.didUpdateWidget(old);
    if (widget.hovered && !old.hovered && !MediaQuery.disableAnimationsOf(context)) {
      _c.forward(from: 0);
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
        scale: widget.hovered ? 1.12 : 1.0,
        child: AnimatedRotation(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          turns: widget.hovered ? -.03 : 0,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => CustomPaint(
                painter: _SocialLogoPainter(platform: widget.platform, phase: _c.value, hovered: widget.hovered),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialLogoPainter extends CustomPainter {
  _SocialLogoPainter({required this.platform, required this.phase, required this.hovered});
  final SocialPlatform platform;
  final double phase;
  final bool hovered;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & size;
    final bob = math.sin(phase * math.pi * 2) * s * .025;
    canvas.save();
    canvas.translate(0, bob);

    switch (platform) {
      case SocialPlatform.whatsapp:
        _paintWhatsApp(canvas, rect, s);
      case SocialPlatform.email:
        _paintGmail(canvas, rect, s);
      case SocialPlatform.instagram:
        _paintInstagram(canvas, rect, s);
    }

    // Subtle Jitter-style diagonal gloss sweep
    final shimmerX = (phase * 2.6 - 0.8) * s;
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(rect, Radius.circular(s * .26)));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(shimmerX - s * .25, 0),
          Offset(shimmerX + s * .25, s),
          [Colors.white.withValues(alpha: 0), Colors.white.withValues(alpha: hovered ? .28 : .14), Colors.white.withValues(alpha: 0)],
          const [0, .5, 1],
        ),
    );
    canvas.restore();

    canvas.restore();
  }

  void _paintWhatsApp(Canvas canvas, Rect rect, double s) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * .26));
    canvas.drawRRect(
      rrect,
      Paint()..shader = ui.Gradient.linear(rect.topLeft, rect.bottomRight, const [Color(0xFF32E875), Color(0xFF16A34A)]),
    );

    final c = rect.center;
    final br = s * .28;
    // White speech bubble outline + bottom-left tail
    final bubble = Path()
      ..addArc(Rect.fromCircle(center: c, radius: br), 2.55, math.pi * 1.82)
      ..lineTo(c.dx - br * .95, c.dy + br * .95)
      ..close();
    canvas.drawPath(
      bubble,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.0, s * .06)
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    // Classic WhatsApp white handset curve inside the bubble
    final phone = Path()
      ..moveTo(c.dx - br * .38, c.dy - br * .42)
      ..quadraticBezierTo(c.dx - br * .52, c.dy + br * .05, c.dx - br * .05, c.dy + br * .38)
      ..quadraticBezierTo(c.dx + br * .38, c.dy + br * .52, c.dx + br * .46, c.dy + br * .22);
    canvas.drawPath(
      phone,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2.6, s * .085)
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintGmail(Canvas canvas, Rect rect, double s) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * .26));
    canvas.drawRRect(rrect, Paint()..color = Colors.white);

    // Official 4-color Gmail "M" ribbon inside
    final l = s * .20;
    final r = s * .80;
    final t = s * .28;
    final b = s * .72;
    final midX = s * .50;
    final midY = s * .55;
    final stroke = math.max(3.6, s * .115);

    // Left blue pillar
    canvas.drawLine(
      Offset(l, b),
      Offset(l, t + stroke * .3),
      Paint()
        ..color = const Color(0xFF4285F4)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    // Right green pillar
    canvas.drawLine(
      Offset(r, b),
      Offset(r, t + stroke * .3),
      Paint()
        ..color = const Color(0xFF34A853)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    // Right yellow shoulder
    canvas.drawLine(
      Offset(r, t + stroke * .3),
      Offset(midX, midY),
      Paint()
        ..color = const Color(0xFFFBBC05)
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
    // Left crimson-red shoulder + center V
    final redV = Path()
      ..moveTo(l, t + stroke * .3)
      ..lineTo(midX, midY)
      ..lineTo(r - stroke * .25, t + stroke * .48);
    canvas.drawPath(
      redV,
      Paint()
        ..color = const Color(0xFFEA4335)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    // Dark-red left corner accent
    canvas.drawCircle(Offset(l, t + stroke * .3), stroke * .46, Paint()..color = const Color(0xFFC5221F));
  }

  void _paintInstagram(Canvas canvas, Rect rect, double s) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * .26));
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.bottomLeft,
          rect.topRight,
          const [Color(0xFFFEDA75), Color(0xFFFA7E1E), Color(0xFFD62976), Color(0xFF962FBF), Color(0xFF4F5BD5)],
          const [0.0, 0.25, 0.55, 0.80, 1.0],
        ),
    );

    final camRect = RRect.fromRectAndRadius(Rect.fromCenter(center: rect.center, width: s * .56, height: s * .56), Radius.circular(s * .16));
    final stroke = math.max(2.0, s * .06);
    canvas.drawRRect(
      camRect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    // Lens pulse subtly in sync with phase
    final pulse = 1.0 + math.sin(phase * math.pi * 2) * (hovered ? .08 : .04);
    canvas.drawCircle(
      rect.center,
      s * .135 * pulse,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawCircle(Offset(s * .66, s * .34), s * .038, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_SocialLogoPainter old) => old.platform != platform || old.phase != phase || old.hovered != hovered;
}
