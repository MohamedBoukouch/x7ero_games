import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsManager extends GetxService {
  static AdsManager get to => Get.find();

  InterstitialAd? _interstitialAd;
  final RxBool isInterstitialReady = false.obs;

  // ── Ad Unit IDs (TEST) ────────────────────────────────────────────────────

  static String get appId {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544~3347511713';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544~1458002511';
    throw UnsupportedError('Unsupported platform');
  }

  static String get bannerAdUnit {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/6300978111';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544/2934735716';
    throw UnsupportedError('Unsupported platform');
  }

  static String get interstitialAdUnit {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/1033173712';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544/4411468910';
    throw UnsupportedError('Unsupported platform');
  }

  static String get rewardedAdUnit {
    if (Platform.isAndroid) return 'ca-app-pub-3940256099942544/5224354917';
    if (Platform.isIOS) return 'ca-app-pub-3940256099942544/1712485313';
    throw UnsupportedError('Unsupported platform');
  }

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<AdsManager> init() async {
    await MobileAds.instance.initialize();
    loadInterstitial();
    return this;
  }

  // ── Interstitial ─────────────────────────────────────────────────────────

  void loadInterstitial() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnit,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          isInterstitialReady.value = true;
          debugPrint('✅ Interstitial loaded');

          _interstitialAd!.fullScreenContentCallback =
              FullScreenContentCallback(
                onAdDismissedFullScreenContent: (ad) {
                  ad.dispose();
                  _interstitialAd = null;
                  isInterstitialReady.value = false;
                  // Pre-load next one
                  loadInterstitial();
                },
                onAdFailedToShowFullScreenContent: (ad, error) {
                  ad.dispose();
                  _interstitialAd = null;
                  isInterstitialReady.value = false;
                  loadInterstitial();
                  debugPrint('❌ Interstitial failed to show: $error');
                },
              );
        },
        onAdFailedToLoad: (error) {
          isInterstitialReady.value = false;
          debugPrint('❌ Interstitial failed to load: $error');
        },
      ),
    );
  }

  /// Show interstitial then call [onDone] whether ad shows or not
  Future<void> showInterstitialThen(VoidCallback onDone) async {
    if (_interstitialAd != null && isInterstitialReady.value) {
      // Override dismiss callback to also call onDone
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          isInterstitialReady.value = false;
          loadInterstitial();
          onDone();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          isInterstitialReady.value = false;
          loadInterstitial();
          onDone();
        },
      );
      await _interstitialAd!.show();
    } else {
      // Ad not ready — go straight to destination
      onDone();
    }
  }

  // ── Rewarded ─────────────────────────────────────────────────────────────

  static Future<void> showRewardedAd({
    required VoidCallback onRewarded,
    VoidCallback? onFailed,
  }) async {
    await RewardedAd.load(
      adUnitId: rewardedAdUnit,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              onFailed?.call();
            },
          );
          ad.show(
            onUserEarnedReward: (_, reward) {
              debugPrint('🎁 Reward: ${reward.amount} ${reward.type}');
              onRewarded();
            },
          );
        },
        onAdFailedToLoad: (error) {
          debugPrint('❌ Rewarded failed: $error');
          onFailed?.call();
        },
      ),
    );
  }

  // ── Banner helper ─────────────────────────────────────────────────────────

  static BannerAd createBanner() {
    return BannerAd(
      adUnitId: bannerAdUnit,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => debugPrint('✅ Banner loaded'),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint('❌ Banner failed: $error');
        },
      ),
    );
  }

  @override
  void onClose() {
    _interstitialAd?.dispose();
    super.onClose();
  }
}
