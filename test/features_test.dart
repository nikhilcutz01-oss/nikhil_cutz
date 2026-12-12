import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nikhil_cutz_portfolio/content/site_content.dart';
import 'package:nikhil_cutz_portfolio/intro/brand_splash_intro.dart';
import 'package:nikhil_cutz_portfolio/pages/home_page.dart';
import 'package:nikhil_cutz_portfolio/sections/about.dart';
import 'package:nikhil_cutz_portfolio/sections/contact.dart';
import 'package:nikhil_cutz_portfolio/sections/hero.dart';
import 'package:nikhil_cutz_portfolio/sections/pricing.dart';
import 'package:nikhil_cutz_portfolio/sections/process.dart';
import 'package:nikhil_cutz_portfolio/theme/app_theme.dart';
import 'package:nikhil_cutz_portfolio/widgets/brand_logo.dart';
import 'package:nikhil_cutz_portfolio/widgets/platform_logos.dart';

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

  test('Portfolio categories order, Drive links, thumbnails, and WhatsApp number match specs', () {
    expect(portfolioCategories[0], 'All');
    expect(portfolioCategories[1], 'Talking-Head');
    expect(portfolioCategories[2], 'Real Estate');

    expect(Contact.whatsappDisplay, '+91 99444 06499');
    expect(Contact.whatsappNumber, '919944406499');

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

    expect(projects.any((p) => p.category == 'Talking-Head' && driveId(p.videoUrl) == '1_clA5VsTConiTLWMPT2n2SaD9DjytBcC'), isTrue);
    expect(projects.any((p) => p.category == 'UGC / Product Ads' && driveId(p.videoUrl) == '1xvI62xVaQJNHnipr2WEc9_kHHc1xBtLC'), isTrue);
    expect(projects.any((p) => p.category == 'Business Reels' && driveId(p.videoUrl) == '1O7AEqRlQTej2BktPHmGewtwuAx8N8NT2'), isTrue);
    expect(caseStudies.any((c) => c.category == 'UGC & Video Ads' && driveId(c.videoUrl) == '1xvI62xVaQJNHnipr2WEc9_kHHc1xBtLC'), isTrue);
  });

  test('Country-based pricing table values match specification', () {
    expect(priceForTier('Basic', monthly: true, currency: currencies[0]), '\$149');
    expect(priceForTier('Standard', monthly: true, currency: currencies[0]), '\$229');
    expect(priceForTier('Premium', monthly: true, currency: currencies[0]), '\$329');
    expect(priceForTier('Basic', monthly: false, currency: currencies[0]), '\$10');
    expect(priceForTier('Standard', monthly: false, currency: currencies[0]), '\$15');
    expect(priceForTier('Premium', monthly: false, currency: currencies[0]), '\$22');

    // India INR
    final inr = currencyForCountry('India');
    expect(priceForTier('Basic', monthly: true, currency: inr), '₹8,999');
    expect(priceForTier('Standard', monthly: true, currency: inr), '₹14,999');
    expect(priceForTier('Premium', monthly: true, currency: inr), '₹22,000');
    expect(priceForTier('Basic', monthly: false, currency: inr), '₹499');
    expect(priceForTier('Standard', monthly: false, currency: inr), '₹799');
    expect(priceForTier('Premium', monthly: false, currency: inr), '₹1,499');

    // UAE AED
    final aed = currencyForCountry('United Arab Emirates');
    expect(priceForTier('Basic', monthly: true, currency: aed), 'AED 549');
    expect(priceForTier('Standard', monthly: true, currency: aed), 'AED 849');
    expect(priceForTier('Premium', monthly: true, currency: aed), 'AED 1,199');
    expect(priceForTier('Basic', monthly: false, currency: aed), 'AED 37');
    expect(priceForTier('Standard', monthly: false, currency: aed), 'AED 55');
    expect(priceForTier('Premium', monthly: false, currency: aed), 'AED 81');
  });

  testWidgets('BrandSplashIntro renders NIKHIL CUTZ and completes', (tester) async {
    var done = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: BrandSplashIntro(onFinished: () => done = true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(AnimatedBrandEmblem), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 800));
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
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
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
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('Pricing defaults to USA USD Monthly first, Single second, and updates to India INR', (tester) async {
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
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final monthlyOffset = tester.getTopLeft(find.text('Monthly · 20 Reels')).dx;
    final singleOffset = tester.getTopLeft(find.text('Single Reel')).dx;
    expect(monthlyOffset, lessThan(singleOffset));
    expect(find.text('\$149'), findsOneWidget);
    expect(find.text('\$229'), findsOneWidget);
    expect(find.text('\$329'), findsOneWidget);

    // Switch to India INR via dropdown
    await tester.ensureVisible(find.byType(DropdownButton<CurrencyOption>));
    await tester.tap(find.byType(DropdownButton<CurrencyOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('India – INR (₹)').last);
    await tester.pumpAndSettle();

    expect(find.text('₹8,999'), findsOneWidget);
    expect(find.text('₹14,999'), findsOneWidget);
    expect(find.text('₹22,000'), findsOneWidget);

    // Switch to Single Reel
    await tester.tap(find.text('Single Reel'));
    await tester.pumpAndSettle();
    expect(find.text('₹499'), findsOneWidget);
    expect(find.text('₹799'), findsOneWidget);
    expect(find.text('₹1,499'), findsOneWidget);
  });

  testWidgets('Contact section shows animated social logos, new WhatsApp number, and updates budget per selection', (tester) async {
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
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(AnimatedSocialLogo), findsNWidgets(3));
    expect(find.text('+91 99444 06499'), findsOneWidget);
    expect(find.text('Budget range (USD)'), findsOneWidget);

    await tester.ensureVisible(find.text('Monthly retainer'));
    await tester.tap(find.text('Monthly retainer'));
    await tester.pump();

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
}
