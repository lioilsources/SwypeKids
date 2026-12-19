import 'package:flutter/foundation.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App version for LiveOps (the review rules count days per version).
/// `test/review_service_test.dart` keeps it equal to `pubspec.yaml`.
const kAppVersion = '2.18.1';

/// Store review through `ol1n_liveops`, set up as a kids app (`kids: true`
/// in StoreMetrics `apps.yaml`):
/// - no automatic review prompt anywhere: the package shows it after a delay,
///   when the parent may already have handed the device back to the child,
/// - "Rate the app" in the parent corner (behind the gate) opens the store
///   page,
/// - nothing is measured (no `meter`), state stays on the device.
///
/// Only iOS, Android and macOS have a store page; elsewhere every call is a
/// no-op and the row is hidden.
abstract final class ReviewService {
  static const app = 'swypekids';
  static const appStoreId = '6785485866';
  static const coreAction = 'word_completed';

  /// Platforms with a store page.
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static Future<void> init() async {
    if (!supported) return;
    try {
      await Ol1nLiveOps.init(const LiveOpsConfig(
        app: app,
        appVersion: kAppVersion,
        appStoreId: appStoreId,
        store: PrefsLiveOpsStore(),
        kids: true,
      ));
    } catch (_) {
      // Review is optional; the game runs without it.
    }
  }

  /// The child read a word correctly (the app's core action).
  static void wordCompleted() => Ol1nLiveOps.coreAction(coreAction);

  /// "Rate the app" row: always the store page, never the native dialog.
  static Future<void> openStorePage() => Ol1nLiveOps.review.openStorePage();
}

/// [LiveOpsStore] over SharedPreferences (keys start with `liveops_`).
class PrefsLiveOpsStore implements LiveOpsStore {
  const PrefsLiveOpsStore();

  @override
  Future<String?> read(String k) async =>
      (await SharedPreferences.getInstance()).getString(k);

  @override
  Future<void> write(String k, String v) async =>
      (await SharedPreferences.getInstance()).setString(k, v);

  @override
  Future<void> remove(String k) async =>
      (await SharedPreferences.getInstance()).remove(k);
}
