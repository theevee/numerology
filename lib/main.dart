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

  @override
  void initState() {
    super.initState();
    MainShell.resetTab();
    _state.addListener(_syncAds);
    AdService.instance.init();
  }

  /// App-open ads only after loading and onboarding are done.
  void _syncAds() {
    AdService.instance.allowAppOpen = !_state.loading && _state.onboarded;
  }

  @override
  void dispose() {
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
      child = const Scaffold(
        key: ValueKey('loading'),
        body: Center(child: NimitLogo(height: 200)),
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
