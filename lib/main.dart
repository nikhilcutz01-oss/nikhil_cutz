import 'package:material_ui/material_ui.dart';

import 'intro/intro_slot.dart';
import 'intro/reel_logo_intro.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';

/// Dribbble "Reel logo animation" inspired intro (without text).
const IntroBuilder kIntroBuilder = _buildIntro;
Widget _buildIntro(BuildContext context, VoidCallback onFinished) => ReelLogoIntro(onFinished: onFinished);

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
        intro: kIntroBuilder,
        builder: (context, introDone) => HomePage(introDone: introDone),
      ),
    );
  }
}
