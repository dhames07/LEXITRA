enum AdResult { shown, unavailable, dismissed, failed }

abstract interface class AdGateway {
  bool get isConfigured;
  Future<AdResult> showRewardedHintAd();
  Future<AdResult> showBetweenLevelAd();
}

/// Safe default: ads stay disabled until a real AdMob adapter, consent flow,
/// and valid production identifiers are deliberately added.
class DisabledAdGateway implements AdGateway {
  const DisabledAdGateway();

  @override
  bool get isConfigured => false;

  @override
  Future<AdResult> showRewardedHintAd() async => AdResult.unavailable;

  @override
  Future<AdResult> showBetweenLevelAd() async => AdResult.unavailable;
}
