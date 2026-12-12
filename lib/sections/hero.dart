import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../content/site_content.dart';
import '../pages/home_page.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';
import '../widgets/web_painters.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key, required this.start});
  final bool start;
  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  final _pointer = ValueNotifier<Offset>(Offset.zero);

  @override
  void initState() {
    super.initState();
    if (widget.start) _enter.forward();
  }

  @override
  void didUpdateWidget(HeroSection old) {
    super.didUpdateWidget(old);
    if (widget.start && !old.start) _enter.forward();
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  /// 0..1 progress of a staggered slice of the entrance.
  double _seg(double from, double to, [Curve curve = Curves.easeOutCubic]) => curve.transform(((_enter.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mobile = context.isMobile;
    final wide = context.w >= 1080;
    final h = math.max(size.height, mobile ? 640.0 : 740.0);

    return MouseRegion(
      onHover: mobile
          ? null
          : (e) {
              final next = Offset(e.position.dx / size.width - .5, e.position.dy / size.height - .5);
              if ((next - _pointer.value).distance > .008) _pointer.value = next;
            },
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: wide ? h : 0),
        child: Stack(
          alignment: Alignment.center,
          children: [
              // Background glows
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-.8, -.4),
                      radius: 1.2,
                      colors: [AppColors.red.withValues(alpha: .22), AppColors.bg.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(.9, .5),
                      radius: 1.1,
                      colors: [AppColors.blue.withValues(alpha: .25), AppColors.bg.withValues(alpha: 0)],
                    ),
                  ),
                ),
              ),
              // Animated web with pointer parallax
              Positioned.fill(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_enter, _pointer]),
                    builder: (_, _) => CustomPaint(
                      painter: WebPainter(
                        progress: _seg(0, .75, Curves.easeInOutCubic),
                        sway: 0,
                        anchor: const Offset(1.0, -.08),
                        parallax: _pointer.value * -30,
                        opacity: .16,
                        spokes: 16,
                        rings: 10,
                        radiusFactor: mobile ? 1.3 : 1.0,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                width: 380,
                height: 300,
                child: RepaintBoundary(child: CustomPaint(painter: HalftonePainter(color: AppColors.blue, fromTopLeft: false, opacity: .28))),
              ),
              // Skyline silhouette
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: mobile ? 120 : 190,
                child: AnimatedBuilder(
                  animation: Listenable.merge([_enter, _pointer]),
                  builder: (_, _) => Transform.translate(
                    offset: Offset(_pointer.value.dx * 18, 40 * (1 - _seg(.1, .7))),
                    child: RepaintBoundary(child: CustomPaint(painter: _SkylinePainter())),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.fromLTRB(context.gutter, mobile ? 110 : 136, context.gutter, mobile ? 84 : 96),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 860),
                        child: AnimatedBuilder(
                          animation: _enter,
                          builder: (context, _) => _copy(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  Widget _fade(double from, double to, Widget child, {double dy = 30, double dx = 0}) {
    final t = _seg(from, to);
    if (t >= 1.0) return child;
    return Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(dx * (1 - t), dy * (1 - t)), child: child),
    );
  }

  Widget _copy(BuildContext context) {
    final mobile = context.isMobile;
    final nameSize = mobile ? 72.0 : (context.isTablet ? 110.0 : 136.0);
    final split = 14 * (1 - _seg(.15, .55, Curves.easeOutExpo));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fade(
          .05,
          .3,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 28, height: 2, color: AppColors.red),
              const SizedBox(width: 10),
              Flexible(
                child: Text(HeroCopy.eyebrow.toUpperCase(), style: AppText.label(mobile ? 11 : 13, color: AppColors.blueGlow)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        // Name: red + blue offset layers converge into white (comic print misregistration).
        Semantics(
          header: true,
          label: 'Nikhil Cutz',
          child: ExcludeSemantics(
            child: Opacity(
              opacity: _seg(.1, .35),
              child: Transform.scale(
                scale: 1.25 - .25 * _seg(.1, .5, Curves.easeOutExpo),
                alignment: Alignment.centerLeft,
                child: Stack(
                  children: [
                    Transform.translate(
                      offset: Offset(-split - 4, 2),
                      child: Text('NIKHIL CUTZ', style: AppText.display(nameSize, color: AppColors.red.withValues(alpha: .9))),
                    ),
                    Transform.translate(
                      offset: Offset(split + 4, -2),
                      child: Text('NIKHIL CUTZ', style: AppText.display(nameSize, color: AppColors.blue.withValues(alpha: .9))),
                    ),
                    Text('NIKHIL CUTZ', style: AppText.display(nameSize)),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        _TaglineWords(t: _seg(.35, .75, Curves.linear), size: mobile ? 26 : 38),
        const SizedBox(height: 20),
        _fade(
          .5,
          .8,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(HeroCopy.body, style: AppText.body(mobile ? 15.5 : 18)),
          ),
        ),
        const SizedBox(height: 24),
        _fade(
          .58,
          .88,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < HeroCopy.services.length; i++) Tag(HeroCopy.services[i], color: i.isEven ? const Color(0xFFFF6B72) : AppColors.blueGlow),
            ],
          ),
        ),
        const SizedBox(height: 34),
        _fade(
          .65,
          .95,
          Wrap(
            spacing: 16,
            runSpacing: 14,
            children: [
              CtaButton(label: 'View My Work', icon: Icons.play_arrow_rounded, primary: false, onTap: () => Nav.to(context, Sec.work)),
              CtaButton(label: "Let's Work Together", icon: Icons.arrow_forward_rounded, onTap: () => Nav.to(context, Sec.contact)),
            ],
          ),
          dy: 20,
        ),
        const SizedBox(height: 26),
        _fade(
          .75,
          1,
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _LiveDot(),
              const SizedBox(width: 10),
              Text(
                HeroCopy.supporting,
                style: AppText.body(14, color: Colors.white, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaglineWords extends StatelessWidget {
  const _TaglineWords({required this.t, required this.size});
  final double t;
  final double size;
  @override
  Widget build(BuildContext context) {
    final words = HeroCopy.title.split(' ');
    return Semantics(
      label: HeroCopy.title,
      child: ExcludeSemantics(
        child: Wrap(
          spacing: size * .28,
          runSpacing: 4,
          children: [
            for (var i = 0; i < words.length; i++)
              Builder(
                builder: (_) {
                  final local = ((t * words.length * 1.4) - i).clamp(0.0, 1.0);
                  final accent = words[i].startsWith('Capture') || words[i].startsWith('Attention');
                  final word = accent
                      ? ShaderMask(
                          shaderCallback: (r) => const LinearGradient(colors: [Color(0xFFFF4D55), Color(0xFF5B8CFF)]).createShader(r),
                          child: Text(words[i], style: AppText.display(size)),
                        )
                      : Text(words[i], style: AppText.display(size, color: Colors.white.withValues(alpha: .92)));
                  if (local >= 1.0) return word;
                  final e = Curves.easeOutBack.transform(local);
                  return Opacity(
                    opacity: local,
                    child: Transform.translate(
                      offset: Offset(0, 22 * (1 - e)),
                      child: Transform.rotate(angle: .12 * (1 - e), child: word),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final Animation<double> _scale = Tween<double>(begin: .45, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
  late final Animation<double> _fade = Tween<double>(begin: .9, end: 0.0).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _running) {
      _c.stop();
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
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: 14,
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: _scale,
            child: FadeTransition(
              opacity: _fade,
              child: const DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFF3DDC84)),
                child: SizedBox(width: 14, height: 14),
              ),
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0xFF3DDC84)),
            child: SizedBox(width: 7, height: 7),
          ),
        ],
      ),
    ),
  );
}

/// Generic procedural city skyline (no real landmarks).
class _SkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(7);
    void layer(Color c, double minH, double maxH, double minW, double maxW, {bool windows = false}) {
      final p = Paint()..color = c;
      double x = -10;
      while (x < size.width) {
        final w = minW + rnd.nextDouble() * (maxW - minW);
        final h = size.height * (minH + rnd.nextDouble() * (maxH - minH));
        final r = Rect.fromLTWH(x, size.height - h, w - 3, h);
        canvas.drawRect(r, p);
        if (rnd.nextDouble() > .7) canvas.drawRect(Rect.fromLTWH(x + w * .4, size.height - h - 14, 2, 14), p);
        if (windows) {
          final wp = Paint();
          for (double wy = r.top + 10; wy < size.height - 8; wy += 12) {
            for (double wx = r.left + 6; wx < r.right - 6; wx += 10) {
              final v = rnd.nextDouble();
              if (v > .9) {
                wp.color = (v > .97 ? AppColors.red : const Color(0xFF8FB0FF)).withValues(alpha: .45);
                canvas.drawRect(Rect.fromLTWH(wx, wy, 3, 4), wp);
              }
            }
          }
        }
        x += w;
      }
    }

    layer(const Color(0xFF0C1433), .35, .8, 40, 90);
    layer(const Color(0xFF080B1A), .2, .6, 30, 80, windows: true);
    final fade = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x0006070C), AppColors.bg],
        stops: [.4, 1],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, fade);
  }

  @override
  bool shouldRepaint(_SkylinePainter old) => false;
}
