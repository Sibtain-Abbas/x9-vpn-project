import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'constants.dart';
import 'pref.dart';

class AdHelper extends GetxController {
  static RewardedAd? rewardedAd;
  static AppOpenAd? appOpenAd;
  InterstitialAd? interstitialAd;
  BannerAd? bannerAd;
  NativeAd? nativeAd;

  final isBannerAdLoaded = false.obs;
  final isNativeAdLoaded = false.obs;
  static final isShowingAd = false.obs;
  static bool _hasShownAppOpenAd = false;
  int _numInterstitialLoadAttempts = 0;
  static const int maxFailedLoadAttempts = 3;

  static Future<void> initAds() async {
    await MobileAds.instance.initialize();
  }

  // ------------------ App Open Ad ------------------
  static void loadAppOpenAd() {
    if (Pref.isPremium == true) {
      return;
    }
    AppOpenAd.load(
      adUnitId: Platform.isAndroid
          ? Pref.settingsModel.androidOpenId.toString()
          : Pref.settingsModel.appleOpenId.toString(),
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          log('App Open Ad Loaded');
          appOpenAd = ad;
          showAppOpenAdOnce();
        },
        onAdFailedToLoad: (error) {
          log('Failed to load App Open Ad: ${error.message}');
          appOpenAd = null;
        },
      ),
    );
  }

  static void showAppOpenAdOnce() {
    if (Pref.isPremium == true) {
      return;
    }
    if (_hasShownAppOpenAd || appOpenAd == null) {
      log('App Open Ad not ready or already showing');
      return;
    }

    appOpenAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) => isShowingAd.value = true,
      onAdDismissedFullScreenContent: (ad) {
        isShowingAd.value = false;
        _hasShownAppOpenAd = true;
        ad.dispose();
        appOpenAd = null;
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        isShowingAd.value = false;
        _hasShownAppOpenAd = true;
        ad.dispose();
        appOpenAd = null;
      },
    );

    appOpenAd!.show();
  }

  // ------------------ Rewarded Ad ------------------
  static void createRewardedAd({
    required VoidCallback onComplete,
    required VoidCallback onFailed,
  }) {
    if (Pref.isPremium == true) {
      return;
    }
    RewardedAd.load(
      adUnitId: Platform.isAndroid
          ? Pref.settingsModel.androidRewardId.toString()
          : Pref.settingsModel.appleRewardId.toString(),
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          log('Rewarded Ad Loaded');

          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              log('Rewarded Ad Showing');
            },
            onAdImpression: (ad) {
              log('Rewarded Ad Impression Logged');
            },
            onAdFailedToShowFullScreenContent: (ad, err) {
              log('Rewarded Ad Failed to Show: ${err.message}');
              ad.dispose();
              rewardedAd = null;
            },
            onAdDismissedFullScreenContent: (ad) {
              log('Rewarded Ad Dismissed');
              ad.dispose();
              rewardedAd = null;
              createRewardedAd(
                onComplete: () {},
                onFailed: () {},
              ); // Auto-reload
            },
            onAdClicked: (ad) {
              log('Rewarded Ad Clicked');
            },
          );

          rewardedAd = ad;
          onComplete();
        },
        onAdFailedToLoad: (LoadAdError error) {
          log('Failed to Load Rewarded Ad: ${error.message}');
          rewardedAd = null;
          onFailed();
        },
      ),
    );
  }

  void showRewardedVideoAd({
    required VoidCallback onComplete,
    required VoidCallback onFailed,
  }) {
    if (rewardedAd == null) {
      log('Attempted to show Rewarded Ad before it was loaded');
      onFailed();
      return;
    }

    rewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
        log('User Earned Reward: ${rewardItem.amount} ${rewardItem.type}');
        onComplete();
        createRewardedAd(onComplete: () {}, onFailed: () {});
      },
    );
  }

  // ------------------ Interstitial Ad ------------------
  void loadInterstitialAd() {
    if (Pref.isPremium == true) {
      return;
    }
    InterstitialAd.load(
      adUnitId: Platform.isAndroid
    ? 'ca-app-pub-3940256099942544/1033173712' // TEST INTERSTITIAL
    : '',
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          interstitialAd = ad;
          _numInterstitialLoadAttempts = 0;
        },
        onAdFailedToLoad: (_) {
          interstitialAd = null;
          _numInterstitialLoadAttempts++;
          if (_numInterstitialLoadAttempts < maxFailedLoadAttempts)
            loadInterstitialAd();
        },
      ),
    );
  }

  void showInterstitialAd({
    required VoidCallback onComplete,
    required VoidCallback onFailed,
  }) {
    if (Pref.isPremium == true) {
      return;
    }
    if (interstitialAd == null) {
      log('Attempted to show interstitialAd Ad before it was loaded');
      onFailed();
      return;
    }
    interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        interstitialAd = null;
        loadInterstitialAd();
        onFailed();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        interstitialAd = null;
        loadInterstitialAd();
      },
    );
    interstitialAd!.show();
    onComplete();
    loadInterstitialAd();
    log('Interstitial Ad shown');
  }

  // ------------------ Banner Ad ------------------
  void loadBannerAd() {
    if (Pref.isPremium == true) {
      return;
    }
    bannerAd = BannerAd(
      adUnitId: Platform.isAndroid
          ? Pref.settingsModel.androidBannerId.toString()
          : Pref.settingsModel.appleBannerId.toString(),
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (_) => isBannerAdLoaded.value = true,
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          isBannerAdLoaded.value = false;
        },
      ),
    )..load();
  }

  Widget bannerAdWidget() {
    if (!isBannerAdLoaded.value || bannerAd == null)
      return const SizedBox.shrink();
    return Container(
      alignment: Alignment.center,
      width: bannerAd!.size.width.toDouble(),
      height: bannerAd!.size.height.toDouble(),
      child: AdWidget(ad: bannerAd!),
    );
  }

  // ------------------ Native Ad ------------------
  void loadNativeAd() {
    if (Pref.isPremium == true) {
      return;
    }
    nativeAd = NativeAd(
      adUnitId: Platform.isAndroid
          ? Pref.settingsModel.androidNativeId.toString()
          : Pref.settingsModel.appleNativeId.toString(),
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (_) => isNativeAdLoaded.value = true,
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          isNativeAdLoaded.value = false;
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        // Required: Choose a template.
        templateType: TemplateType.small,
        // Optional: Customize the ad's style.
        mainBackgroundColor: background,
        cornerRadius: 10.0,

        primaryTextStyle: NativeTemplateTextStyle(
          textColor: textPrimery,
          backgroundColor: background,
        ),
        secondaryTextStyle: NativeTemplateTextStyle(
          textColor: Colors.white,
          backgroundColor: background,
        ),
      ),
    )..load();
  }

  Widget nativeAdWidget() {
    if (!isNativeAdLoaded.value || nativeAd == null) return const SizedBox();
    return Container(
      height: 200,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.center,
      child: AdWidget(ad: nativeAd!),
    );
  }

  void clearAds() {
    bannerAd?.dispose();
    nativeAd?.dispose();
    interstitialAd?.dispose();
    rewardedAd?.dispose();
  }

  @override
  void onClose() {
    clearAds();
    super.onClose();
  }
}
