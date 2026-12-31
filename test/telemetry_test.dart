// The checks every measured ol1n app runs (Ol1nTelemetry README, "Testovací
// sada"): dictionary ↔ docs/telemetry.md, no free text, version, literal
// event names, no key → no network, off → nothing. Plus the app's own hooks.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';
import 'package:ol1n_telemetry/testing.dart';
import 'package:swype_kids/data/lessons.dart';
import 'package:swype_kids/services/review_service.dart';
import 'package:swype_kids/services/telemetry_service.dart';

Future<void> _init(FakeSink sink) => Telemetry.init(
      app: kTelemetryApp,
      appVersion: kAppVersion,
      dictionary: swypeKidsDictionary,
      store: MemoryTelemetryStore(),
      lang: () => 'cs',
      common: () => {'pack': 'cs'},
      sink: sink,
      startTimer: false,
      observeLifecycle: false,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('docs/telemetry.md lists exactly the dictionary', () {
    expect(
        telemetryDocProblems(
            swypeKidsDictionary, File('docs/telemetry.md').readAsStringSync()),
        isEmpty);
  });

  test('no property is free text', () {
    expect(telemetryDictionaryProblems(swypeKidsDictionary), isEmpty);
  });

  test('app version matches pubspec.yaml', () {
    expect(
        telemetryVersionProblems(
            kAppVersion, File('pubspec.yaml').readAsStringSync()),
        isEmpty);
  });

  test('the code sends only dictionary events, and every one of them', () {
    expect(telemetryTrackCallProblems(swypeKidsDictionary), isEmpty);
  });

  test('no key, no network', () async {
    expect(
        await telemetryNoKeyProblems(swypeKidsDictionary,
            common: () => {'pack': 'cs'}),
        isEmpty);
  }, skip: const bool.fromEnvironment('TELEMETRY_DEBUG'));

  test('off means nothing', () async {
    expect(
        await telemetryOffProblems(swypeKidsDictionary,
            common: () => {'pack': 'cs'}),
        isEmpty);
  });

  test('every named route maps to a screen of the dictionary', () {
    final names = <String>{};
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      for (final m in RegExp(r"RouteSettings\(name: '([a-z_/]+)'\)")
          .allMatches(f.readAsStringSync())) {
        names.add(m.group(1)!);
      }
    }
    expect(names, isNotEmpty);
    for (final n in names) {
      if (n == '/') continue;
      expect(kScreenRoutes.keys, contains(n), reason: 'route $n');
    }
    expect(swypeKidsDictionary.screens,
        containsAll({...kScreenRoutes.values, ...kViewScreens.values}));
  });

  test('the core action is the one StoreMetrics knows', () {
    expect(ReviewService.coreAction, 'word_completed');
    expect(kTelemetryApp, 'swypekids');
  });

  group('hooks', () {
    late FakeSink sink;
    setUp(() async {
      Telemetry.resetForTest();
      sink = FakeSink();
      await _init(sink);
    });
    tearDown(Telemetry.resetForTest);

    List<TelemetryEvent> appEvents() => [
          for (final e in Telemetry.debugQueue)
            if (e.name != 'app_open') e,
        ];

    test('a unit played to the end is ok with words and stars', () {
      final t = UnitTelemetry(practice: false, unit: 3)..started();
      t.word(3);
      telemetryWordDone(LessonType.listen, 3);
      t.word(2);
      t.finished();
      t.left(); // the screen closes afterwards: nothing more
      final events = appEvents();
      expect([for (final e in events) e.name],
          ['unit_start', 'word_done', 'activation', 'unit_end']);
      expect(events[0].props, containsPair('mode', 'unit'));
      expect(events[0].props, containsPair('unit', 3));
      expect(events[1].props, containsPair('type', 'listen'));
      expect(events.last.props, containsPair('result', 'ok'));
      expect(events.last.props, containsPair('words', 2));
      expect(events.last.props, containsPair('stars', 5));
    });

    test('practice left midway is cancel and counts as a feature', () {
      final t = UnitTelemetry(practice: true, unit: 0)..started();
      t.word(1);
      t.left();
      final events = appEvents();
      expect(events.map((e) => e.name), contains('feature_use'));
      final end = events.last;
      expect(end.name, 'unit_end');
      expect(end.props, containsPair('mode', 'practice'));
      expect(end.props, containsPair('result', 'cancel'));
      expect(end.props, containsPair('words', 1));
    });

    test('HomeShell views are screens', () {
      telemetryHomeView('collection');
      expect(Telemetry.debugScreen, 'collection');
      telemetryHomeView('swype');
      expect(Telemetry.debugScreen, 'map');
    });
  });
}
