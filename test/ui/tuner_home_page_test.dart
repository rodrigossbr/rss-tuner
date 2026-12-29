import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rss_tuner/app.dart';
import 'package:rss_tuner/core/controllers/tuner_controller.dart';
import 'package:rss_tuner/core/i18n/app_i18n.dart';
import 'package:rss_tuner/core/services/station_catalog_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/tuner_controller_test.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('renders Neon Digital Radio head unit, switches neon themes, filters, and tunes stations', (tester) async {
    tester.view.physicalSize = const Size(980, 620);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeEngine = FakeRadioAudioEngine();
    final offlineClient = MockClient((_) async => http.Response('offline', 503));
    final controller = TunerController(
      catalogService: StationCatalogService(httpClient: offlineClient),
      audioEngine: fakeEngine,
    );
    addTearDown(controller.dispose);
    await tester.runAsync(controller.initialize);
    await tester.runAsync(() => controller.setLang(AppLang.pt));

    await tester.pumpWidget(RssTunerApp(controller: controller));
    await tester.pump();

    expect(find.text('RSS Tuner'), findsOneWidget);
    expect(find.text('93.7'), findsWidgets);
    expect(find.text('MEMÓRIAS RÁPIDAS (M1–M6)'), findsOneWidget);
    // Exactly 1 Scrollable in the entire screen: only the stations list!
    expect(find.byType(Scrollable), findsOneWidget);

    // Toggle PT -> EN and verify English strings render live
    await tester.tap(find.byKey(const Key('lang_toggle')));
    await tester.pump();
    expect(controller.lang, AppLang.en);
    expect(find.text('QUICK PRESETS (M1–M6)'), findsOneWidget);
    expect(find.text('STATIONS (40)'), findsOneWidget);

    // Toggle back EN -> PT
    await tester.tap(find.byKey(const Key('lang_toggle')));
    await tester.pump();
    expect(controller.lang, AppLang.pt);
    expect(find.text('MEMÓRIAS RÁPIDAS (M1–M6)'), findsOneWidget);

    // Switch Neon color theme to Synthwave (icon-only neon swatch)
    await tester.tap(find.byKey(const Key('neon_theme_synthwave')));
    await tester.pump();
    expect(controller.theme.id, 'synthwave');

    // Switch state filter to PR (Paraná) and verify 98 FM Curitiba
    await tester.tap(find.byKey(const Key('state_filter_PR')));
    await tester.pump();
    expect(controller.selectedState, 'PR');
    expect(find.text('98 FM Curitiba'), findsOneWidget);

    // Switch state filter to SC (Santa Catarina) and check Atlântida Florianópolis
    await tester.tap(find.byKey(const Key('state_filter_SC')));
    await tester.pump();
    expect(controller.selectedState, 'SC');
    expect(find.text('Atlântida Florianópolis'), findsOneWidget);

    // Switch back to RS and verify Favorites-only toggle
    await tester.tap(find.byKey(const Key('state_filter_RS')));
    await tester.pump();
    expect(find.text('Atlântida FM POA'), findsOneWidget);

    // Toggle Favorites-only button on and off
    await tester.tap(find.byKey(const Key('favorites_only_toggle')));
    await tester.pump();
    expect(controller.favoritesOnly, isTrue);
    await tester.tap(find.byKey(const Key('favorites_only_toggle')));
    await tester.pump();
    expect(controller.favoritesOnly, isFalse);

    // Tap Atlântida FM POA to tune & play
    await tester.tap(find.text('Atlântida FM POA'));
    await tester.pump();
    expect(controller.snapshot.currentStation?.id, 'atlantida-poa');
    expect(controller.snapshot.isPlaying, isTrue);
  });

  testWidgets('renders mobile portrait (375x667) with zero scroll on top radio panel', (tester) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final fakeEngine = FakeRadioAudioEngine();
    final offlineClient = MockClient((_) async => http.Response('offline', 503));
    final controller = TunerController(
      catalogService: StationCatalogService(httpClient: offlineClient),
      audioEngine: fakeEngine,
    );
    addTearDown(controller.dispose);
    await tester.runAsync(controller.initialize);

    await tester.pumpWidget(RssTunerApp(controller: controller));
    await tester.pump();

    // Only the stations list is scrollable — top radio panel has ZERO scroll!
    expect(find.byType(Scrollable), findsOneWidget);

    // Bottom Neon swatch on the top panel is fully visible and tappable without scrolling
    await tester.tap(find.byKey(const Key('neon_theme_synthwave')));
    await tester.pump();
    expect(controller.theme.id, 'synthwave');
  });
}
