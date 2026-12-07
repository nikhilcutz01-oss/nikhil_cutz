import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nikhil_cutz_portfolio/content/site_content.dart';
import 'package:nikhil_cutz_portfolio/pages/home_page.dart';
import 'package:nikhil_cutz_portfolio/sections/hero.dart';
import 'package:nikhil_cutz_portfolio/sections/pricing.dart';
import 'package:nikhil_cutz_portfolio/theme/app_theme.dart';
import 'package:nikhil_cutz_portfolio/widgets/brand_logo.dart';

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

  testWidgets('Pricing defaults to Monthly first, Single second, and converts INR to USD', (tester) async {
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

    // Monthly is first and active by default
    final monthlyOffset = tester.getTopLeft(find.text('Monthly · 20 Reels')).dx;
    final singleOffset = tester.getTopLeft(find.text('Single Reel')).dx;
    expect(monthlyOffset, lessThan(singleOffset));
    expect(find.text('₹8,999'), findsOneWidget);
    expect(find.text('/ month'), findsNWidgets(3));

    // Switch to USD via currency dropdown
    await tester.ensureVisible(find.byType(DropdownButton<CurrencyOption>));
    await tester.tap(find.byType(DropdownButton<CurrencyOption>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD (\$)').last);
    await tester.pumpAndSettle();

    expect(find.text('\$106'), findsOneWidget);
    expect(find.text('(Base ₹8,999)'), findsOneWidget);

    // Switch to Single Reel
    await tester.tap(find.text('Single Reel'));
    await tester.pumpAndSettle();
    expect(find.text('\$6'), findsOneWidget);
    expect(find.text('/ reel'), findsNWidgets(3));
  });

  testWidgets('AnimatedBrandEmblem renders without error', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: Center(child: AnimatedBrandEmblem(size: 48))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(AnimatedBrandEmblem), findsOneWidget);
  });
}
