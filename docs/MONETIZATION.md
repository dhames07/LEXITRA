# Monetization status

There is no AdMob SDK and no ad unit ID in this source build. `DisabledAdGateway` always returns `AdResult.unavailable`; it cannot show or simulate an advertisement. This is intentional until an owner supplies valid account IDs and completes consent/privacy review.

Planned compliant placements, if a later release adds AdMob:

- **Rewarded:** user explicitly chooses to watch an ad for a hint or coin reward. Grant the reward only after the SDK reports a completed reward.
- **Interstitial:** at most occasional transitions between completed levels, never during active puzzle play. Use a conservative remote frequency cap.
- **No forced clicks:** never ask a player to click an ad, never make accidental clicks likely, and never reward a click.
- **Development:** use only Google's official test ad unit IDs and test devices.
- **Consent:** integrate the current consent SDK / UMP flow for relevant jurisdictions before requesting ads.
- **Privacy:** update the public privacy policy and Data Safety declaration to match actual SDK behavior.

Official references: https://developers.google.com/admob/flutter/quick-start and https://support.google.com/admob/answer/6128543.
