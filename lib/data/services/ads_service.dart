import 'dart:io';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsService {
  // Test Ad Unit IDs
  static String get _bannerAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/6300978111'
      : 'ca-app-pub-3940256099942544/2934735716';

  static String get _interstitialAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-3940256099942544/1033173712'
      : 'ca-app-pub-3940256099942544/4411468910';

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;
  bool _isBannerLoaded = false;
  int _adActionCount = 0;

  // ─── Inizializzazione ────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  // ─── Banner ──────────────────────────────────────────────────────────────────

  BannerAd? get bannerAd => _isBannerLoaded ? _bannerAd : null;

  void loadBanner({required Function onLoaded}) {
    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          _isBannerLoaded = true;
          onLoaded();
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          _bannerAd = null;
          _isBannerLoaded = false;
        },
      ),
    )..load();
  }

  void disposeBanner() {
    _bannerAd?.dispose();
    _bannerAd = null;
    _isBannerLoaded = false;
  }

  // ─── Interstitial ────────────────────────────────────────────────────────────

  void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  /// Chiama dopo ogni generazione AI. Mostra l'interstitial ogni 3 generazioni.
  void trackAiGeneration() {
    _adActionCount++;
    if (_adActionCount % 3 == 0 && _interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
      loadInterstitial(); // pre-carica il prossimo
    }
  }

  void dispose() {
    disposeBanner();
    _interstitialAd?.dispose();
    _interstitialAd = null;
  }
}

// Singleton globale per la sessione
final adsService = AdsService();
