import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'nimit/app_state.dart';
import 'nimit/screens/main_shell.dart';
import 'nimit/screens/splash_screen.dart';
import 'nimit/services/ad_service.dart';
import 'nimit/theme.dart';
import 'nimit/widgets/art.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const NumerologyApp());
}

class NumerologyApp extends StatefulWidget {
  const NumerologyApp({super.key});

  @override
  State<NumerologyApp> createState() => _NumerologyAppState();
}

class _NumerologyAppState extends State<NumerologyApp> {
  final AppState _state = AppState()..load();
  bool _firstFrameHeld = false;
  Timer? _splashTimeout;

  @override
  void initState() {
    super.initState();
    MainShell.resetTab();
    _state.addListener(_syncAds);
    // Keep the native launch splash up until profiles and settings have
    // loaded, so there is one splash instead of a second loading screen.
    // A timeout makes sure a slow or failed load never leaves it stuck.
    if (_state.loading) {
      WidgetsBinding.instance.deferFirstFrame();
      _firstFrameHeld = true;
      _state.addListener(_releaseFirstFrame);
      _splashTimeout = Timer(const Duration(seconds: 4), _allowFirstFrame);
    }
    AdService.instance.init();
  }

  void _releaseFirstFrame() {
    if (!_state.loading) _allowFirstFrame();
  }

  void _allowFirstFrame() {
    if (!_firstFrameHeld) return;
    _firstFrameHeld = false;
    _splashTimeout?.cancel();
    _state.removeListener(_releaseFirstFrame);
    WidgetsBinding.instance.allowFirstFrame();
  }

  /// App-open ads only after loading and onboarding are done.
  void _syncAds() {
    AdService.instance.allowAppOpen = !_state.loading && _state.onboarded;
  }

  @override
  void dispose() {
    _allowFirstFrame();
    _state.removeListener(_syncAds);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp(
          // Rebuild everything when the language changes.
          key: ValueKey(_state.language),
          title: 'Nimit',
          debugShowCheckedModeBanner: false,
          theme: NimitTheme.light,
          locale: Locale(_state.language),
          supportedLocales: const [Locale('en'), Locale('km')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const _Root(),
          // Every new page counts toward the interstitial (every 3rd change).
          navigatorObservers: [AdNavigatorObserver()],
          // One banner under every screen.
          builder: (context, child) => AdBannerFrame(
            background: NimitColors.card,
            child: child!,
          ),
        ),
      ),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final Widget child;
    if (state.loading) {
      // Normally hidden behind the native splash (see _NumerologyAppState).
      // It matches that splash (same cream, logo 150 tall and centred) in
      // case it does show, e.g. during the fade to the first screen.
      child = const Scaffold(
        key: ValueKey('loading'),
        backgroundColor: Color(0xFFF8F2EA),
        body: Center(child: NimitLogo(height: 150)),
      );
    } else if (!state.onboarded) {
      child = const SplashScreen(key: ValueKey('splash'));
    } else {
      child = const MainShell(key: ValueKey('shell'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: child,
    );
  }
}
