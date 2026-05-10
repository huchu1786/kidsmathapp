import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService extends ChangeNotifier {
  // Production IDs provided by user
  static const String _bannerAdUnitId = 'ca-app-pub-1303178479491171/8336029860';
  static const String _rewardedAdUnitId = 'ca-app-pub-1303178479491171/7705474475';

  // Test IDs (Use these for emulator/testing)
  // static const String _bannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  // static const String _rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  BannerAd? _bannerAd;
  RewardedAd? _rewardedAd;
  bool _isBannerLoaded = false;
  bool _isRewardedLoaded = false;

  bool get isBannerLoaded => _isBannerLoaded;
  bool get isRewardedLoaded => _isRewardedLoaded;
  BannerAd? get bannerAd => _bannerAd;

  void loadBannerAd() {
    if (kIsWeb || Platform.isWindows) return;

    _bannerAd = BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          debugPrint('Banner Ad loaded.');
          _isBannerLoaded = true;
          notifyListeners();
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner Ad failed to load: $error');
          ad.dispose();
          _isBannerLoaded = false;
          // Retry after delay
          Future.delayed(const Duration(seconds: 30), () => loadBannerAd());
          notifyListeners();
        },
      ),
    )..load();
  }

  void loadRewardedAd() {
    if (kIsWeb || Platform.isWindows) return;

    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          debugPrint('Rewarded Ad loaded.');
          _rewardedAd = ad;
          _isRewardedLoaded = true;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded Ad failed to load: $error');
          _isRewardedLoaded = false;
          _rewardedAd = null;
          // Retry after delay
          Future.delayed(const Duration(seconds: 30), () => loadRewardedAd());
          notifyListeners();
        },
      ),
    );
  }

  void showRewardedAd({required Function(RewardItem) onUserEarnedReward}) {
    if (_rewardedAd != null) {
      _rewardedAd!.show(onUserEarnedReward: (ad, reward) {
        onUserEarnedReward(reward);
        // Reload for next time
        _rewardedAd = null;
        _isRewardedLoaded = false;
        loadRewardedAd();
      });
    } else {
      debugPrint('Rewarded Ad not ready yet.');
      loadRewardedAd(); // Try loading again
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }
}
