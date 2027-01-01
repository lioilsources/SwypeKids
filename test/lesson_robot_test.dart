import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swype_kids/data/lessons.dart';
import 'package:swype_kids/data/models/content_pack.dart';
import 'package:swype_kids/data/swype_path.dart';
import 'package:swype_kids/screens/game_screen.dart';
import 'package:swype_kids/screens/word_sentence_screen.dart';
import 'package:swype_kids/services/entitlement_service.dart';
import 'package:swype_kids/services/progress_service.dart';
import 'package:swype_kids/services/tts_service.dart';
import 'package:swype_kids/widgets/challenge_card.dart';
import 'helpers.dart';

/// Robot that plays the whole content of the game ("jezdec").
///
/// 1. Rules: every lesson of every pack in map order, with the same swype
///    rules the keyboard and the game screen use. Each lesson must be
///    finishable, each unit must open, and no other swype may count as right.
/// 2. Screen: a real finger on the real [GameScreen]. One whole unit per
///    language, every word with a doubled letter and one lesson of each type.
///
/// Long run: `GAME_BOT_RUNS=20 flutter test test/lesson_robot_test.dart`
/// (every lesson through the screen, 20× more wrong swypes). `GAME_BOT_SEED`
/// changes the random choices; a failure prints everything to repeat it.
final _runs = max(1, _env('GAME_BOT_RUNS', 1));
final _seed = _env('GAME_BOT_SEED', 1);
final _fullScreen = _runs > 1;
const _wrongPerRun = 10;

int _env(String name, int fallback) =>
    int.tryParse(Platform.environment[name] ?? '') ?? fallback;

final _version = RegExp(r'^version:\s*(\S+)', multiLine: true)
    .firstMatch(File('pubspec.yaml').readAsStringSync())!
    .group(1);

String get _repeat => 'SwypeKids $_version, repeat with: '
    'GAME_BOT_RUNS=$_runs GAME_BOT_SEED=$_seed '
    'flutter test test/lesson_robot_test.dart';

ContentPack _load(Language lang) => ContentPack.fromJson(
    (jsonDecode(File('assets/packs/${lang.name}.json').readAsStringSync())
            as Map)
        .cast<String, dynamic>());

Future<void> _freshChild() async {
  SharedPreferences.setMockInitialValues({});
  await ProgressService.init();
}

/// Path the keyboard reports when the finger visits [letters].
List<String> _pathOver(Iterable<String> letters) {
  final path = <String>[];
  for (final l in letters) {
    if (swypeAdds(path, l)) path.add(l);
  }
  return path;
}

/// [keys] with one random slip: a key missing, added, replaced or swapped.
List<String> _slip(List<String> keys, List<String> unlocked, Random rng) {
  final out = [...keys];
  final at = rng.nextInt(out.length);
  final other = unlocked[rng.nextInt(unlocked.length)];
  switch (rng.nextInt(4)) {
    case 0:
      out.removeAt(at);
    case 1:
      out.insert(rng.nextInt(out.length + 1), other);
    case 2:
      out[at] = other;
    default:
      final to = rng.nextInt(out.length);
      final moved = out[at];
      out[at] = out[to];
      out[to] = moved;
  }
  return out;
}

bool _hasDouble(String word) => RegExp(r'(.)\1').hasMatch(word);

void main() {
  setUp(() async {
    TtsService.muted = true;
    addTearDown(() => TtsService.muted = false);
    await _freshChild();
  });

  for (final lang in Language.values) {
    final pack = _load(lang);

    test('robot ${lang.name}: každá lekce jde dokončit a jednotky se odemknou',
        () {
      final rng = Random(_seed);
      final progress = ProgressService.instance;
      final targets = {
        for (final l in pack.allLessons)
          if (l.type != LessonType.rhymePick) l.target,
      };
      final failures = <String>[];
      var swiped = 0, picked = 0, wrong = 0;
      final doubled = <String>[];

      for (final (u, unit) in pack.units.indexed) {
        if (!EntitlementService.instance.unitOpen(pack, u)) {
          failures.add('${unit.id}: the unit never opens');
        }
        for (final raw in unit.lessons) {
          final lesson = resolveReviewMix(pack, raw);
          final target = lesson.target;
          if (lesson.type == LessonType.rhymePick) {
            picked++;
            if (lesson.answer < 0 || lesson.answer >= lesson.options.length) {
              failures.add('${raw.id}: no right picture to pick');
              continue;
            }
          } else {
            swiped++;
            if (_hasDouble(raw.target)) doubled.add('${raw.id} ${raw.target}');
            final right = _pathOver(target.split(''));
            if (!lesson.unlocked.toSet().containsAll(right) ||
                !swypeMatches(right, target)) {
              failures.add('${raw.id}: $target cannot be finished, '
                  'swype ${right.join('-')}');
              continue;
            }
            // Any other path, including other words of the pack, is wrong.
            final others = [
              for (final t in targets)
                if (t != target) t.split(''),
              for (var i = 0; i < _wrongPerRun * _runs; i++)
                _slip(right, lesson.unlocked, rng),
            ];
            for (final keys in others) {
              final path = _pathOver(keys);
              final otherWord =
                  targets.contains(keys.join()) && keys.join() != target;
              if (!otherWord && path.join() == right.join()) continue;
              wrong++;
              if (swypeMatches(path, target)) {
                failures.add('${raw.id}: $target accepts a wrong swype '
                    '${keys.join('-')}');
              }
            }
          }
          // Mixed results, so that reviewMix picks different words.
          progress.recordAttempt(pack.id, target, success: rng.nextBool());
          progress.markCompleted(pack.id, raw.id, 1 + rng.nextInt(3));
        }
      }
      final left = progress.firstUncompletedIn(pack);
      if (left != null) {
        failures.add('the pack cannot be finished, first stop: '
            '${pack.units[left.unit].lessons[left.lesson].id}');
      }

      // ignore: avoid_print
      print('robot ${lang.name}: ${pack.units.length} units, $swiped swyped '
          'and $picked picked of ${pack.allLessons.length} lessons, '
          '$wrong wrong swypes, ${doubled.length} swyped lessons with '
          'a doubled letter ${doubled.isEmpty ? '' : doubled}');
      expect(failures, isEmpty, reason: _repeat);
    });

    testWidgets('robot ${lang.name}: prst na skutečné obrazovce',
        (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      final progress = ProgressService.instance;
      final failures = <String>[];

      Future<void> open(int unit, int lesson) async {
        await tester.pumpWidget(localizedApp(
          home:
              GameScreen(pack: pack, unitIndex: unit, startLessonIndex: lesson),
        ));
        await tester.pump();
      }

      Future<void> close() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2)); // trail fade timer
      }

      // Plays the round the card shows; true = 3 stars for [lesson].
      Future<bool> play(Lesson lesson) async {
        final shown =
            tester.widget<ChallengeCard>(find.byType(ChallengeCard)).lesson;
        final rhyme = shown.type == LessonType.rhymePick;
        if (rhyme) {
          await tester
              .tap(find.byKey(ValueKey('rhyme-option-${shown.answer}')));
          await tester.pump();
        } else {
          await swypeKeys(tester, shown.target.split(''));
        }
        final stars = progress.starsFor(pack.id, lesson.id);
        final error = tester.takeException();
        if (stars == 3 && error == null) return true;
        failures.add('${lesson.id}: $stars stars after '
            '${rhyme ? 'picking ${shown.answer}' : 'swype ${shown.target}'}'
            '${error == null ? '' : ', $error'}');
        return false;
      }

      // One unit from the first lesson to the sticker; the one where a
      // doubled letter comes first, otherwise the first unit.
      final u = max(
          0,
          pack.units.indexWhere((unit) => unit.lessons.any(
              (l) => l.type != LessonType.rhymePick && _hasDouble(l.target))));
      final unit = pack.units[u];
      await open(u, 0);
      var finished = true;
      for (final lesson in unit.lessons) {
        finished = await play(lesson);
        if (!finished) break;
        await tester.pump(const Duration(milliseconds: 1700));
        await tester.pump(const Duration(milliseconds: 500));
        if (find.byType(WordSentenceScreen).evaluate().isNotEmpty) {
          await tester.tap(find.byKey(const ValueKey('skip')));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
        }
      }
      if (finished) {
        if (!progress.collectibles(pack.id).contains(unit.reward.emoji)) {
          failures.add('${unit.id}: no sticker at the end');
        }
        if (u + 1 < pack.units.length &&
            !EntitlementService.instance.unitOpen(pack, u + 1)) {
          failures.add('${unit.id}: the next unit stays locked');
        }
      }
      await close();

      // Single lessons, each with a fresh child: reviewMix plays its own word.
      final types = <LessonType>{};
      var rounds = 0;
      for (final (ui, unit) in pack.units.indexed) {
        for (final (li, lesson) in unit.lessons.indexed) {
          final newType = types.add(lesson.type);
          if (!_fullScreen && !newType && !_hasDouble(lesson.target)) continue;
          await _freshChild();
          await open(ui, li);
          await play(lesson);
          await close();
          rounds++;
        }
      }

      // ignore: avoid_print
      print('robot ${lang.name}, screen: whole unit ${unit.id} '
          '(${unit.lessons.length} lessons) + $rounds of '
          '${pack.allLessons.length} lessons, types '
          '${types.map((t) => t.name).join(', ')}');
      expect(failures, isEmpty, reason: _repeat);
    });
  }
}
