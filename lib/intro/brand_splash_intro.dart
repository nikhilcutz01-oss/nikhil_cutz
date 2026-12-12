import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/brand_logo.dart';

/// Fast, zero-flash splash intro featuring the Nikhil Cutz razor-cut emblem.
class BrandSplashIntro extends StatefulWidget {
  const BrandSplashIntro({super.key, required this.onFinished});
  final VoidCallback onFinished;

  @override
  State<BrandSplashIntro> createState() => _BrandSplashIntroState();
}

class _BrandSplashIntroState extends State<BrandSplashIntro> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1250));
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
    final scale = Tween<double>(begin: .72, end: 1.0).animate(CurvedAnimation(parent: _c, curve: const Interval(0, .45, curve: Curves.easeOutBack)));
    final fade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _c, curve: const Interval(.12, .52, curve: Curves.easeOut)));

    return ColoredBox(
      color: AppColors.bg,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: scale,
              child: const AnimatedBrandEmblem(size: 88),
            ),
            const SizedBox(height: 18),
            FadeTransition(
              opacity: fade,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('NIKHIL', style: AppText.display(32)),
                  ShaderMask(
                    shaderCallback: (r) => const LinearGradient(colors: [AppColors.red, AppColors.blueGlow]).createShader(r),
                    child: Text(' CUTZ', style: AppText.display(32)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
