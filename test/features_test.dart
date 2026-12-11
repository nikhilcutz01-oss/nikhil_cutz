import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nikhil_cutz_portfolio/content/site_content.dart';
import 'package:nikhil_cutz_portfolio/intro/reel_logo_intro.dart';
import 'package:nikhil_cutz_portfolio/pages/home_page.dart';
import 'package:nikhil_cutz_portfolio/sections/about.dart';
import 'package:nikhil_cutz_portfolio/sections/contact.dart';
import 'package:nikhil_cutz_portfolio/sections/hero.dart';
import 'package:nikhil_cutz_portfolio/sections/pricing.dart';
import 'package:nikhil_cutz_portfolio/sections/process.dart';
import 'package:nikhil_cutz_portfolio/theme/app_theme.dart';
import 'package:nikhil_cutz_portfolio/widgets/platform_logos.dart';
import 'package:nikhil_cutz_portfolio/widgets/reel_logo.dart';

Future<void> _load(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  setUpAll(() async {
    await _load('Anton', ['assets/fonts/Anton-Regular.ttf']);
    await _load('Bangers', ['assets/fonts/Bangers-Regular.ttf']);
    await _load('Manrope', [
      'assets/fonts/Manrope-Regular.ttf',
      'assets/fonts/Manrope-SemiBold.ttf',
      'assets/fonts/Manrope-Bold.ttf',
      'assets/fonts/Manrope-ExtraBold.ttf',
    ]);
  });

  test('Portfolio and case study videos use Google Drive links with bundled local thumbnails', () {
    for (final p in projects) {
      expect(driveId(p.videoUrl), isNotNull, reason: '${p.title} should use Google Drive');
      expect(youTubeId(p.videoUrl), isNull);
      expect(localThumbnailFor(p.videoUrl), isNotNull, reason: '${p.title} should have bundled local thumbnail');
    }
    for (final c in caseStudies) {
      expect(driveId(c.videoUrl), isNotNull, reason: '${c.title} should use Google Drive');
      expect(youTubeId(c.videoUrl), isNull);
      expect(localThumbnailFor(c.videoUrl), isNotNull, reason: '${c.title} should have bundled local thumbnail');
    }
  });

  testWidgets('ReelLogoIntro renders without NIKHIL_CUTZ text and completes', (tester) async {
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: ReelLogoIntro(onFinished: () => done = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.text('NIKHIL_CUTZ'), findsNothing);
    expect(find.text('NIKHIL CUTZ'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1600));
    expect(done, isTrue);
  });

  testWidgets('Hero omits floating mobile and real-estate highlight box', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Nav(
          go: (_) {},
          child: const Scaffold(body: SingleChildScrollView(child: HeroSection(start: true))),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 3));

    expect(find.text('REAL-ESTATE VIDEO EDITING'), findsNothing);
    expect(find.text('REAL ESTATE'), findsNothing);
    expect(find.text('NIKHIL CUTZ'), findsWidgets);
  });

  testWidgets('Toolkit shows real tool logos and omits skill tags', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Nav(
          go: (_) {},
          child: const Scaffold(body: SingleChildScrollView(child: SoftwareSection())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(ToolLogo), findsNWidgets(4));
    expect(find.text('Cutting & pacing'), findsNothing);
    expect(find.text('Kinetic typography'), findsNothing);
  });

  testWidgets('About section renders Nikhil profile image', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Nav(
          go: (_) {},
          child: const Scaffold(body: SingleChildScrollView(child: AboutSection())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('PHOTO COMING SOON'), findsNothing);
  });

  testWidgets('Pricing defaults to USD Monthly first, Single second, and converts to INR', (tester) async {
    selectedCurrencyNotifier.value = currencies.first;
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Nav(
          go: (_) {},
          child: const Scaffold(body: SingleChildScrollView(child: PricingSection())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    // Monthly is first and active by default in USD
    final monthlyOffset = tester.getTopLeft(find.text('Monthly · 20 Reels')).dx;
    final singleOffset = tester.getTopLeft(find.text('Single Reel')).dx;
    expect(monthlyOffset, lessThan(singleOffset));
    expect(find.text('\$199'), findsOneWidget);
    expect(find.text('\$399'), findsOneWidget);
    expect(find.text('\$699'), findsOneWidget);
    expect(find.text('/ month'), findsNWidgets(3));

    // Switch to INR via currency dropdown
    await tester.ensureVisible(find.byType(DropdownButton<CurrencyOption>));
    await tester.tap(find.byType(DropdownButton<CurrencyOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('INR (₹)').last);
    await tester.pumpAndSettle();

    expect(find.text('₹16,915'), findsOneWidget);
    expect(find.text('(Base \$199)'), findsOneWidget);

    // Switch to Single Reel
    await tester.tap(find.text('Single Reel'));
    await tester.pumpAndSettle();
    expect(find.text('₹1,275'), findsOneWidget);
    expect(find.text('/ reel'), findsNWidgets(3));
  });

  testWidgets('Contact section shows animated social logos and updates budget per selection', (tester) async {
    selectedCurrencyNotifier.value = currencies.first;
    selectedPlanNotifier.value = null;
    tester.view.physicalSize = const Size(1280, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Nav(
          go: (_) {},
          child: const Scaffold(body: SingleChildScrollView(child: ContactSection())),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(AnimatedSocialLogo), findsNWidgets(3));
    expect(find.text('Budget range (USD)'), findsOneWidget);

    // Switch Project Type to Monthly retainer -> budget label stays USD, items update to monthly ranges
    await tester.ensureVisible(find.text('Monthly retainer'));
    await tester.tap(find.text('Monthly retainer'));
    await tester.pump();

    // Switch Country to India -> currency & budget switch to INR
    final countryBtn = find.byType(DropdownButton<String>).first;
    await tester.ensureVisible(countryBtn);
    await tester.tap(countryBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('India').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Budget range (INR)'), findsOneWidget);
  });

  testWidgets('AnimatedReelLogo renders without error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: AnimatedReelLogo(size: 48))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(AnimatedReelLogo), findsOneWidget);
  });
}
