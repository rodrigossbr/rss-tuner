import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rss_tuner/app.dart';
import 'package:rss_tuner/core/controllers/tuner_controller.dart';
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
    await controller.initialize();

    await tester.pumpWidget(RssTunerApp(controller: controller));
    await tester.pump();

    expect(find.text('RSS Tuner'), findsOneWidget);
    expect(find.text('93.7'), findsWidgets);
    expect(find.text('MEMÓRIAS RÁPIDAS (M1–M6)'), findsOneWidget);

    // Switch Neon color theme to Synthwave (icon-only neon swatch)
    await tester.tap(find.byKey(const Key('neon_theme_synthwave')));
    await tester.pump();
    expect(controller.theme.id, 'synthwave');

    // Switch state filter to SC (NSC Comunicação) and check Atlântida Florianópolis
    await tester.tap(find.byKey(const Key('state_filter_SC')));
    await tester.pump();
    expect(controller.selectedState, 'SC');
    expect(find.text('Atlântida Florianópolis'), findsOneWidget);

    // Switch back to RS and filter by Atlântida
    await tester.tap(find.byKey(const Key('state_filter_RS')));
    await tester.pump();
    await tester.tap(find.text('Atlântida'));
    await tester.pump();
    expect(controller.selectedFilter, 'Atlântida');
    expect(find.text('Atlântida FM POA'), findsOneWidget);

    // Tap Atlântida FM POA to tune & play
    await tester.tap(find.text('Atlântida FM POA'));
    await tester.pump();
    expect(controller.snapshot.currentStation?.id, 'atlantida-poa');
    expect(controller.snapshot.isPlaying, isTrue);

    controller.dispose();
  });
}
