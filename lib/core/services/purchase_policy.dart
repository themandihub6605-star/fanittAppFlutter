// File: lib/core/services/purchase_policy.dart
import 'package:flutter/foundation.dart';

/// Apple doesn't allow digital things (plans, paid communities, digital
/// products, live tickets, paid live sessions, FanBox) to be bought in an
/// iPhone app without Apple's own In-App Purchase. So on iPhone the app hides
/// those buy buttons — people buy on fanitt.com and it unlocks in the app.
///
/// Android and everything physical (shop products, campaigns) work the
/// same everywhere.
///
/// Paid 1:1 audio / video calls ("Talk 1:1 with experts") and FanBox tips are
/// also hidden on iPhone: App Review rejected the app under guideline 1.1.4
/// (looked like paid companionship). See [showPaidCalls] / [showTips].
///
/// Digital products (courses, ebooks, templates) are hidden on iPhone too:
/// the marketplace, the home rail and buttons, the store page section, the
/// creator's tool and the buyer's library. App Review 2.1(a) flagged the
/// empty "Digital products" screens as placeholder content. See
/// [showDigitalProducts].
///
/// For the first iPhone release all creator-store features are hidden too
/// (store, shop, lives, live sessions, communities). See [showStoreFeatures].
///
/// Important: on iPhone never show a price-to-pay, a "buy on the website"
/// message or a link to the website for these — Apple rejects that too.
abstract final class PurchasePolicy {
  /// false on iPhone / iPad.
  static bool get canBuyDigital => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;

  /// "Talk 1:1 with experts", per-minute call rates, the Call button and the
  /// creator's "Paid calls" tool. false on iPhone / iPad.
  static bool get showPaidCalls => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;

  /// FanBox tips (sending and the creator's "tips received" screen).
  /// false on iPhone / iPad.
  static bool get showTips => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;

  /// Everything creator-store related: My store, creator stores, the merch
  /// shop, Live, Live sessions, Communities, calls, FanBox, affiliate and
  /// digital products. false on iPhone / iPad for now — the first iPhone
  /// release only has brand ↔ creator campaigns, the feed and messages.
  /// These come back to iPhone one by one after the app is approved.
  static bool get showStoreFeatures => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;

  /// Digital products everywhere (marketplace, home rail and buttons, store
  /// page section, creator tool, digital sales, library). false on iPhone / iPad.
  static bool get showDigitalProducts => kIsWeb || defaultTargetPlatform != TargetPlatform.iOS;
}