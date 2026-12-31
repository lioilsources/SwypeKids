import 'package:flutter/widgets.dart';
import 'package:ol1n_telemetry/ol1n_telemetry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/lessons.dart';
import '../l10n/app_localizations.dart';
import '../ui/l10n.dart';
import 'profile_service.dart';
import 'review_service.dart';

/// Id of the app in StoreMetrics `apps.yaml` (shared with ol1n_liveops).
const kTelemetryApp = ReviewService.app;

/// Tester build: `--dart-define=TESTER=true`.
const kTesterBuild = bool.fromEnvironment('TESTER');

/// Route names → screens. Every pushed page route has
/// `RouteSettings(name: …)` from this map; an unnamed route is `other`.
/// The home route (`/`) is the drawer view of HomeShell, or onboarding on
/// the first start ([SwypeTelemetryObserver]).
const kScreenRoutes = {
  'onboarding': 'onboarding',
  'game': 'game',
  'word_sentence': 'word_sentence',
  'unit_complete': 'unit_complete',
  'win': 'win',
  'pet': 'pet',
  'parent_gate': 'parent_gate',
  'parent': 'parent',
  'privacy': 'privacy',
};

/// HomeShell drawer views (`AppView`) → screens.
const kViewScreens = {
  'swype': 'map',
  'sentence': 'sentence',
  'collection': 'collection',
  'book': 'book',
};

/// Features for `feature_use` / `feature_snapshot` (docs/telemetry.md).
const kTelemetryFeatures = {
  'practice',
  'profile_add',
  'left_handed',
  'dyslexia_font',
  'time_limit',
};

/// The one event dictionary of SwypeKids, mirrored in `docs/telemetry.md`.
final swypeKidsDictionary = TelemetryDictionary(
  appVersion: kAppVersion,
  languages: {
    for (final l in AppLocalizations.supportedLocales) telemetryLocaleId(l)
  },
  screens: {...kScreenRoutes.values, ...kViewScreens.values},
  features: kTelemetryFeatures,
  common: {
    // Content pack the child reads (not the UI language).
    'pack': EnumProp({for (final l in Language.values) l.name}),
  },
  events: {
    ...TelemetryDictionary.liveOps(coreActions: {ReviewService.coreAction}),
    'word_done': {
      'type': EnumProp({for (final t in LessonType.values) t.name}),
      'stars': const IntProp(3),
    },
    ...TelemetryDictionary.flow(
      'unit',
      start: {
        'mode': const EnumProp({'unit', 'practice'}),
        'unit': const IntProp(99),
      },
      end: {
        'mode': const EnumProp({'unit', 'practice'}),
        'unit': const IntProp(99),
        'words': const IntProp(999),
        'stars': const IntProp(9999),
      },
    ),
  },
);

/// [TelemetryStore] over the SharedPreferences the app already keeps
/// (`telemetry_*` keys).
class PrefsTelemetryStore implements TelemetryStore {
  PrefsTelemetryStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  Future<String?> read(String key) async => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// `lang` of every event: the UI language (family language or pack).
String telemetryLang() => telemetryLocaleId(Locale(AppLanguage.instance.code));

/// Screen of the HomeShell view on top of the home route; null before
/// HomeShell exists (first start = onboarding).
String? homeViewScreen;

/// The screen last reported, so the first one (shown before [initTelemetry]
/// finished) is not lost.
String? _lastScreen;

/// Reports screens from route names, the home route as its current view.
class SwypeTelemetryObserver extends TelemetryNavigatorObserver {
  SwypeTelemetryObserver() : super(kScreenRoutes);

  @override
  String screenOfName(String? name) => _lastScreen = name == '/'
      ? homeViewScreen ??
          (ProfileService.instance.onboarded ? 'map' : 'onboarding')
      : super.screenOfName(name);
}

/// HomeShell switched its drawer view.
void telemetryHomeView(String view) {
  final screen = kViewScreens[view] ?? 'other';
  homeViewScreen = _lastScreen = screen;
  Telemetry.screen(screen);
}

/// Anonymous statistics (docs/telemetry.md). Not awaited by the app; a build
/// without TELEMETRY_KEY and TELEMETRY_HOST records and sends nothing.
Future<void> initTelemetry({DateTime? launchedAt}) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await Telemetry.init(
      app: kTelemetryApp,
      appVersion: kAppVersion,
      dictionary: swypeKidsDictionary,
      store: PrefsTelemetryStore(prefs),
      lang: telemetryLang,
      tester: kTesterBuild,
      common: () => {'pack': AppLanguage.instance.value.name},
      // Progress or settings saved before this build: played before
      // measuring began.
      hadDataBefore: () => prefs.getKeys().any(
          (k) => !k.startsWith('telemetry_') && !k.startsWith('liveops_')),
      launchedAt: launchedAt,
    );
    final screen = _lastScreen;
    if (screen != null) Telemetry.screen(screen);
  } catch (_) {
    // The app works without it.
  }
}

/// One correct word (lesson) in the game. The first one on this install is
/// the activation.
void telemetryWordDone(LessonType type, int stars) {
  Telemetry.track('word_done', {'type': type.name, 'stars': stars.clamp(0, 3)});
  Telemetry.activation();
}

/// One GameScreen run as the `unit` flow: `ok` when the unit (or practice)
/// is played to the end, `cancel` when the screen closes before. Measuring
/// never steers the game: nothing here is read back.
class UnitTelemetry {
  UnitTelemetry({required this.practice, required this.unit});

  final bool practice;
  final int unit;

  TelemetryFlow? _flow;
  int _words = 0;
  int _stars = 0;

  Map<String, Object> get _ids =>
      {'mode': practice ? 'practice' : 'unit', 'unit': unit.clamp(0, 99)};

  Map<String, Object> get _endProps =>
      {..._ids, 'words': _words.clamp(0, 999), 'stars': _stars.clamp(0, 9999)};

  void started() {
    if (practice) Telemetry.feature('practice');
    _flow ??= Telemetry.flow('unit', _ids, () => _endProps);
  }

  /// A word read correctly for [stars].
  void word(int stars) {
    _words++;
    _stars += stars;
  }

  void finished() => _end('ok');

  /// The screen closed; nothing when already ended.
  void left() => _end('cancel');

  void _end(String result) {
    final f = _flow;
    if (f == null || f.ended) return;
    f.end(result, _endProps);
  }
}
