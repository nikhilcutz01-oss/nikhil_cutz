import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'intro/brand_splash_intro.dart';
import 'intro/intro_slot.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';

/// Fast razor-cut emblem splash intro.
const IntroBuilder kIntroBuilder = _buildIntro;
Widget _buildIntro(BuildContext context, VoidCallback onFinished) => BrandSplashIntro(onFinished: onFinished);

void main() => runApp(const NikhilCutzApp());

class NikhilCutzApp extends StatelessWidget {
  const NikhilCutzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nikhil Cutz | Professional Video Editor for Creators & Businesses',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: IntroSlot(
        // On web, web/index.html #splash serves the single loading screen so it never plays twice.
        intro: kIsWeb ? null : kIntroBuilder,
        builder: (context, introDone) => HomePage(introDone: introDone),
      ),
    );
  }
}
