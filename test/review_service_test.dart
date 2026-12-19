import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ol1n_liveops/ol1n_liveops.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swype_kids/data/lessons.dart';
import 'package:swype_kids/parent/parent_screen.dart';
import 'package:swype_kids/services/profile_service.dart';
import 'package:swype_kids/services/progress_service.dart';
import 'package:swype_kids/services/review_service.dart';
import 'helpers.dart';

class _FakePlatform implements ReviewPlatform {
  int requests = 0;
  int listings = 0;
  String? listingId;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<void> requestReview() async => requests++;

  @override
  Future<void> openStoreListing({String? appStoreId}) async {
    listings++;
    listingId = appStoreId;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakePlatform platform;
  late MemoryLiveOpsStore store;
  late DateTime now;

  /// LiveOps as in the app (kids mode), with a state where every review
  /// rule except the parent zone already agrees.
  Future<void> initLiveOps() async {
    final today = liveOpsDay(now);
    store = MemoryLiveOpsStore({
      LiveOpsReview.kInstallDay: '${today - 30}',
      LiveOpsReview.kActiveDays: '10',
      LiveOpsReview.kLastActiveDay: '${today - 1}',
      LiveOpsReview.kCoreActions: '40',
      LiveOpsReview.kVersion: kAppVersion,
      LiveOpsReview.kVersionDays: '3',
    });
    await Ol1nLiveOps.init(
      LiveOpsConfig(
        app: ReviewService.app,
        appVersion: kAppVersion,
        appStoreId: ReviewService.appStoreId,
        store: store,
        kids: true,
      ),
      clock: () => now,
      platform: platform,
      reviewDelay: Duration.zero,
      observeLifecycle: false,
    );
    // A session longer than the minimum.
    now = now.add(const Duration(minutes: 5));
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProfileService.init();
    await ProgressService.init();
    await seedPack(Language.cs);
    Ol1nLiveOps.resetForTest();
    platform = _FakePlatform();
    now = DateTime(2027, 3, 10, 17);
  });

  tearDown(Ol1nLiveOps.resetForTest);

  test('kAppVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*([0-9.]+)', multiLine: true)
        .firstMatch(pubspec)!
        .group(1);
    expect(kAppVersion, version);
  });

  test('a read word counts as the core action', () async {
    await initLiveOps();
    ReviewService.wordCompleted();
    ReviewService.wordCompleted();
    await Ol1nLiveOps.review.idle;
    expect(store.values[LiveOpsReview.kCoreActions], '42');
  });

  test('the child side never asks for a review (kids app)', () async {
    await initLiveOps();
    Ol1nLiveOps.review.happyMoment(ReviewService.coreAction);
    await Future<void>.delayed(Duration.zero);
    expect(platform.requests, 0);
  });

  testWidgets('opening the parent corner does not ask for a review',
      (tester) async {
    await tester.runAsync(initLiveOps);
    await tester.pumpWidget(localizedApp(
      home: const ParentScreen(language: Language.cs),
    ));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(platform.requests, 0);
  });

  testWidgets('"Rate the app" opens the store page, not the dialog',
      (tester) async {
    await tester.runAsync(initLiveOps);
    await tester.pumpWidget(localizedApp(
      home: const ParentScreen(language: Language.cs),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final row = find.byKey(const Key('rate-app'));
    await tester.scrollUntilVisible(row, 300,
        scrollable: find.byType(Scrollable).first);
    expect(findText('Ohodnotit appku'), findsOneWidget);
    await tester.tap(row);
    await tester.pump();
    expect(platform.listings, 1);
    expect(platform.listingId, ReviewService.appStoreId);
    expect(platform.requests, 0);
  });
}
