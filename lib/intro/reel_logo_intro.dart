import 'package:material_ui/material_ui.dart';

import '../widgets/reel_logo.dart';

/// Dribbble "Reel logo animation" splash intro (without text).
///
/// Choreography:
/// Single blue dot splits into five -> center grows into rounded blue square
/// (outer dots invert to white) -> four white dots spin once and draw the four
/// gradient C-arcs -> clean hold, then fades into the portfolio.
class ReelLogoIntro extends StatefulWidget {
  const ReelLogoIntro({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<ReelLogoIntro> createState() => _ReelLogoIntroState();
}

class _ReelLogoIntroState extends State<ReelLogoIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onFinished();
      });
      return;
    }
    _c.forward().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFF2F2F2),
      child: Center(
        child: RepaintBoundary(
          child: SizedBox(
            width: 180,
            height: 180,
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => CustomPaint(
                painter: ReelLogoPainter(
                  t: _c.value,
                  squareColor: const Color(0xFF1426FF),
                  dotColor: const Color(0xFF1426FF),
                  introOnly: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
