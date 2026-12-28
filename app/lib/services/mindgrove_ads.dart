// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class MindgroveAds {
  MindgroveAds._();
  static const _bannerProduction = 'ca-app-pub-4392349044691460/7128910195';
  static const _rewardedProduction = 'ca-app-pub-4392349044691460/9974565385';
  static const _bannerTest = 'ca-app-pub-3940256099942544/6300978111';
  static const _rewardedTest = 'ca-app-pub-3940256099942544/5224354917';

  static String get bannerId => kDebugMode ? _bannerTest : _bannerProduction;
  static String get rewardedId => kDebugMode ? _rewardedTest : _rewardedProduction;

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
  }

  static Future<void> showRewarded({
    required void Function(RewardItem reward) onReward,
  }) async {
    await RewardedAd.load(
      adUnitId: rewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, error) => ad.dispose(),
          );
          ad.show(onUserEarnedReward: (_, reward) => onReward(reward));
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }
}

class MindgroveBannerAd extends StatefulWidget {
  const MindgroveBannerAd({super.key});
  @override
  State<MindgroveBannerAd> createState() => _MindgroveBannerAdState();
}

class _MindgroveBannerAdState extends State<MindgroveBannerAd> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final ad = BannerAd(
      adUnitId: MindgroveAds.bannerId,
      request: const AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) { ad.dispose(); return; }
          setState(() { _ad = ad as BannerAd; _loaded = true; });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          // No placeholder or blocking UI when offline / no fill.
        },
      ),
    );
    ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded || _ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: _ad!.size.width.toDouble(),
      height: _ad!.size.height.toDouble(),
      child: AdWidget(ad: _ad!),
    );
  }
}
