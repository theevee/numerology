import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// AdMob ad unit IDs. Debug builds use Google's test units so you never
/// click your own live ads (which can get the AdMob account suspended).
class AdIds {
  // Live units for app ca-app-pub-8431438589620483~9017394327 (Android).
  static const _banner = 'ca-app-pub-8431438589620483/1138904300';
  static const _appOpen = 'ca-app-pub-8431438589620483/8422818752';
  static const _interstitial = 'ca-app-pub-8431438589620483/2560117981';

  // Google's public Android test units.
  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const _testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  static String get banner => kReleaseMode ? _banner : _testBanner;
  static String get appOpen => kReleaseMode ? _appOpen : _testAppOpen;
  static String get interstitial =>
      kReleaseMode ? _interstitial : _testInterstitial;
}

/// Loads and shows the app-open and interstitial ads, with frequency caps so
/// they don't get in the way of reading.
class AdService {
  AdService._();
  static final instance = AdService._();

  /// Ads only run on Android: the AdMob app above is an Android app.
  static bool get supported => !kIsWeb && Platform.isAndroid;

  bool _ready = false;

  AppOpenAd? _appOpenAd;
  DateTime? _appOpenLoadedAt;
  bool _showingFullScreen = false;
  DateTime? _lastFullScreenAt;

  InterstitialAd? _interstitial;
  int _screenChanges = 0;

  /// Show an app-open ad at most this often (on return to the app).
  static const _appOpenGap = Duration(minutes: 4);

  /// Show an interstitial on every Nth screen change.
  static const _interstitialEvery = 5;

  /// App-open ads expire after 4 hours.
  static const _appOpenMaxAge = Duration(hours: 4);

  Future<void> init() async {
    if (!supported || _ready) return;
    await MobileAds.instance.initialize();
    _ready = true;
    _loadAppOpen();
    _loadInterstitial();
    AppStateEventNotifier.startListening();
    AppStateEventNotifier.appStateStream.listen((s) {
      if (s == AppState.foreground) showAppOpenIfReady();
    });
  }

  bool get _recentlyShowedFullScreen =>
      _lastFullScreenAt != null &&
      DateTime.now().difference(_lastFullScreenAt!) < _appOpenGap;

  // ---- App open -----------------------------------------------------------

  void _loadAppOpen() {
    AppOpenAd.load(
      adUnitId: AdIds.appOpen,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        // Never shown on launch: only when the user comes back to the app
        // from the background (see init).
        onAdLoaded: (ad) {
          _appOpenAd = ad;
          _appOpenLoadedAt = DateTime.now();
        },
        onAdFailedToLoad: (e) => debugPrint('AppOpenAd failed: $e'),
      ),
    );
  }

  /// Gate set by the app: no app-open ad during first-run onboarding.
  bool allowAppOpen = false;

  void showAppOpenIfReady() {
    if (!_ready || !allowAppOpen || _showingFullScreen) return;
    if (_recentlyShowedFullScreen) return;
    final ad = _appOpenAd;
    if (ad == null) {
      _loadAppOpen();
      return;
    }
    if (DateTime.now().difference(_appOpenLoadedAt!) > _appOpenMaxAge) {
      ad.dispose();
      _appOpenAd = null;
      _loadAppOpen();
      return;
    }
    ad.fullScreenContentCallback = _fullScreenCallback(
      onDone: () {
        _appOpenAd = null;
        _loadAppOpen();
      },
    );
    _showingFullScreen = true;
    ad.show();
  }

  // ---- Interstitial -------------------------------------------------------

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (e) => debugPrint('InterstitialAd failed: $e'),
      ),
    );
  }

  /// Call on every screen change (a new page or a bottom-tab switch). Shows an
  /// interstitial on every [_interstitialEvery]th change. If no ad has loaded
  /// by then, it shows on the next change once one has.
  void onScreenChange() {
    if (!_ready || _showingFullScreen) return;
    _screenChanges++;
    if (_screenChanges < _interstitialEvery) return;
    final ad = _interstitial;
    if (ad == null) {
      _loadInterstitial();
      return;
    }
    _screenChanges = 0;
    ad.fullScreenContentCallback = _fullScreenCallback(
      onDone: () {
        _interstitial = null;
        _loadInterstitial();
      },
    );
    _showingFullScreen = true;
    ad.show();
  }

  FullScreenContentCallback<T> _fullScreenCallback<T extends Ad>({
    required VoidCallback onDone,
  }) {
    return FullScreenContentCallback<T>(
      onAdDismissedFullScreenContent: (ad) {
        _showingFullScreen = false;
        _lastFullScreenAt = DateTime.now();
        ad.dispose();
        onDone();
      },
      onAdFailedToShowFullScreenContent: (ad, e) {
        _showingFullScreen = false;
        ad.dispose();
        onDone();
      },
    );
  }
}

/// Counts every new page pushed on the app's navigator as a screen change.
/// Dialogs and bottom sheets don't count, nor does the app's first screen.
class AdNavigatorObserver extends NavigatorObserver {
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && previousRoute != null) {
      AdService.instance.onScreenChange();
    }
  }
}

/// Puts one banner under every screen of the app. Use it in
/// `MaterialApp.builder`, so it sits below the navigator and stays put (no
/// reload) as pages are pushed and popped. Screens above it are told the
/// banner covers the bottom inset, so they don't pad for it twice.
class AdBannerFrame extends StatefulWidget {
  final Widget child;
  final Color background;
  const AdBannerFrame({
    super.key,
    required this.child,
    required this.background,
  });

  @override
  State<AdBannerFrame> createState() => _AdBannerFrameState();
}

class _AdBannerFrameState extends State<AdBannerFrame> {
  double _bannerHeight = 0;

  @override
  Widget build(BuildContext context) {
    if (!AdService.supported) return widget.child;
    final mq = MediaQuery.of(context);
    final shown = _bannerHeight > 0;
    // The banner block: the ad plus the system's bottom inset under it.
    final block = shown ? _bannerHeight + mq.padding.bottom : 0.0;
    final child = shown
        ? MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(bottom: 0),
              viewPadding: mq.viewPadding.copyWith(bottom: 0),
              // The keyboard covers the banner too, so screens above only
              // need to clear the part of the keyboard taller than it.
              viewInsets: mq.viewInsets.copyWith(
                bottom: (mq.viewInsets.bottom - block).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
            ),
            child: widget.child,
          )
        : widget.child;
    return Column(
      children: [
        Expanded(child: child),
        ColoredBox(
          color: widget.background,
          child: Padding(
            padding: EdgeInsets.only(bottom: shown ? mq.padding.bottom : 0),
            child: AdBanner(
              onHeight: (h) {
                if (mounted && h != _bannerHeight) {
                  setState(() => _bannerHeight = h);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Anchored adaptive banner sized to the screen width. Takes no space until
/// an ad has loaded, and renders nothing where ads aren't supported.
class AdBanner extends StatefulWidget {
  /// Reports the banner's height once loaded, and 0 if it fails.
  final ValueChanged<double>? onHeight;
  const AdBanner({super.key, this.onHeight});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _width;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AdService.supported) return;
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width == _width) return;
    _width = width;
    _load(width);
  }

  Future<void> _load(int width) async {
    final size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
      width,
    );
    if (!mounted || size == null) return;
    _ad?.dispose();
    _loaded = false;
    _ad = BannerAd(
      adUnitId: AdIds.banner,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (!mounted) return;
          _failures = 0;
          setState(() => _loaded = true);
          widget.onHeight?.call(size.height.toDouble());
        },
        onAdFailedToLoad: (ad, e) {
          debugPrint('BannerAd failed: $e');
          ad.dispose();
          if (!mounted) return;
          setState(() => _ad = null);
          widget.onHeight?.call(0);
          _retryLater(width);
        },
      ),
    )..load();
  }

  /// A failed banner (often "no fill" on a new or low-traffic app) used to
  /// stay gone for the whole session. Try again, waiting longer each time
  /// (30 s, 1 min, 2 min … up to 5 min).
  Timer? _retry;
  int _failures = 0;

  void _retryLater(int width) {
    _failures++;
    final wait = Duration(seconds: (30 << (_failures - 1)).clamp(30, 300));
    _retry?.cancel();
    _retry = Timer(wait, () {
      if (mounted && _width == width) _load(width);
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
