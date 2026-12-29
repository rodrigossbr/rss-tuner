import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/controllers/tuner_controller.dart';
import 'ui/pages/tuner_home_page.dart';

class RssTunerApp extends StatefulWidget {
  const RssTunerApp({
    this.controller,
    super.key,
  });

  final TunerController? controller;

  @override
  State<RssTunerApp> createState() => _RssTunerAppState();
}

class _RssTunerAppState extends State<RssTunerApp> {
  late final TunerController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? TunerController();
    if (_ownsController) {
      unawaited(_controller.initialize());
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final neon = _controller.theme;
        return MaterialApp(
          title: 'RSS Tuner — Rádio Digital Neon',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: neon.chassis,
            colorScheme: ColorScheme.dark(
              primary: neon.primary,
              secondary: neon.secondary,
              surface: neon.surface,
            ),
          ),
          home: TunerHomePage(controller: _controller),
        );
      },
    );
  }
}
