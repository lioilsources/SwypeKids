import 'dart:convert';
import 'dart:io';

import 'package:cute_kid_fonts/cute_kid_fonts.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swype_kids/data/lessons.dart';
import 'package:swype_kids/main.dart' show languageOfCountry;
import 'package:swype_kids/parent/parent_screen.dart';
import 'package:swype_kids/screens/onboarding_screen.dart';
import 'package:swype_kids/services/profile_service.dart';
import 'package:swype_kids/services/progress_service.dart';
import 'package:swype_kids/services/settings_service.dart';
import 'package:swype_kids/ui/app_font.dart';
import 'package:swype_kids/ui/l10n.dart';
import 'helpers.dart';

/// Jazyk rodiny: rozhraní v řeči, které doma rozumějí (uk, ru, vi…),
/// zatímco se dítě učí číst v jazyce packu.
void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await ProgressService.init();
    await ProfileService.init();
    await SettingsService.instance.load();
    AppLanguage.instance.value = Language.cs;
    await seedPack(Language.cs);
  });

  test(
      'jazyk rodiny patří celé rodině, přežije restart a řídí jazyk '
      'rozhraní u všech sourozenců', () async {
    final s = ProfileService.instance;
    s.complete(avatar: '🐼', name: 'Olena', home: 'uk');
    expect(AppLanguage.instance.locale, const Locale('uk'));

    // Sourozenec: úvod předvyplní jazyk rodiny.
    s.complete(avatar: '🐸', name: 'Kuba', home: s.home.value);
    expect(AppLanguage.instance.locale, const Locale('uk'));

    await ProfileService.init();
    expect(s.home.value, 'uk');
    s.switchTo(1);
    expect(AppLanguage.instance.locale, const Locale('uk'));

    // Rodič ho v koutku změní nebo zruší — pro všechny děti.
    s.setHome('vi');
    expect(AppLanguage.instance.locale, const Locale('vi'));
    s.switchTo(2);
    expect(AppLanguage.instance.locale, const Locale('vi'));
    s.setHome('');
    expect(AppLanguage.instance.locale, const Locale('cs'));
  });

  test(
      'převod z ≤ 2.17.1: jazyk rodiny u neaktivního sourozence platí '
      'pro celou rodinu', () async {
    // Stav ze zařízení: hraje první dítě, ukrajinštinu měl nastavenou
    // jen druhý profil → rozhraní zůstávalo česky.
    SharedPreferences.setMockInitialValues({
      'flutter.sk.profiles': jsonEncode([
        {'id': 1, 'name': 'Laurinka', 'avatar': '🐼'},
        {'id': 2, 'name': 'Ňufíková', 'avatar': '🐰', 'home': 'uk'},
      ]),
      'flutter.sk.activeProfile': 1,
    });
    await ProfileService.init();
    expect(ProfileService.instance.home.value, 'uk');
    expect(AppLanguage.instance.locale, const Locale('uk'));

    // Profily se uloží bez jazyka; po restartu zůstává rodinný.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('sk.profiles'), isNot(contains('home')));
    await ProfileService.init();
    expect(ProfileService.instance.home.value, 'uk');
  });

  test('neznámý kód v uloženém profilu rozhraní nerozbije', () {
    ProfileService.instance.complete(avatar: '🐼', name: 'X', home: 'xx');
    expect(AppLanguage.instance.locale, const Locale('cs'));
  });

  test('každý jazyk rozhraní má překlad, jméno, vlajku a všechny klíče', () {
    Map<String, dynamic> arb(String code) =>
        (jsonDecode(File('lib/l10n/app_${arbSuffix(code)}.arb').readAsStringSync()) as Map)
            .cast<String, dynamic>();
    Set<String> keys(Map<String, dynamic> m) =>
        m.keys.where((k) => !k.startsWith('@')).toSet();
    final template = keys(arb('cs'));
    expect(kHomeLanguages.length, Language.values.length + kHomeOnlyLanguages.length);
    expect(kHomeLanguages.length, 45); // the 45 UI languages (pt = pt-BR, zh = zh-Hans)
    expect(kHomeLanguages.toSet().length, kHomeLanguages.length);
    for (final code in kHomeLanguages) {
      expect(AppLocalizations.supportedLocales, contains(localeOfCode(code)),
          reason: code);
      expect(keys(arb(code)), template, reason: code);
      expect(homeLanguageName(code), isNot(code));
      expect(homeLanguageFlag(code), isNot('🏳️'));
    }
    for (final code in kHomeOnlyLanguages) {
      expect(OnboardingScreen.homePhrases[code], isNotNull, reason: code);
    }
  });

  test('vietnamské rozhraní sází písmo, které umí všechna znaménka', () {
    expect(kFont, KidFonts.dynaPuff);
    ProfileService.instance.complete(avatar: '🐼', name: 'An', home: 'vi');
    expect(kFont, KidFonts.baloo2);
  });

  test('zařízení v jazyce, ve kterém se nečte: nabídne se jazyk země', () {
    expect(languageOfCountry('CZ'), Language.cs);
    expect(languageOfCountry('AT'), Language.de);
    expect(languageOfCountry('UA'), Language.en);
    expect(languageOfCountry(null), Language.en);
  });

  testWidgets('úvod: 🗣 vlajka přepne průvodce do jazyka rodiny, čte se česky',
      (tester) async {
    Language? done;
    await tester.pumpWidget(localizedApp(
      home: OnboardingScreen(
        initialLanguage: Language.cs,
        onDone: (l) => done = l,
      ),
    ));
    await tester.pump();
    expect(find.textContaining('Já jsem Pandička'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const ValueKey('home-uk')));
    await tester.tap(find.byKey(const ValueKey('home-uk')));
    await tester.pump();
    expect(find.textContaining('Я Pandička'), findsOneWidget);

    // Druhé ťuknutí volbu zruší, třetí ji vrátí.
    await tester.tap(find.byKey(const ValueKey('home-uk')));
    await tester.pump();
    expect(find.textContaining('Já jsem Pandička'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-uk')));
    await tester.pump();

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('next')));
      await tester.pump();
    }
    expect(done, Language.cs);
    expect(ProgressService.instance.selectedLanguage, Language.cs);
    expect(ProfileService.instance.home.value, 'uk');
    expect(AppLanguage.instance.locale, const Locale('uk'));
  });

  testWidgets('koutek v ukrajinštině: rodič změní jazyk rodiny profilu',
      (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    ProfileService.instance.complete(avatar: '🐼', name: 'Olena', home: 'uk');
    ProfileService.instance.complete(avatar: '🐰', name: 'Kuba', home: 'uk');
    ProfileService.instance.switchTo(1);

    await tester.pumpWidget(localizedApp(
      locale: AppLanguage.instance.locale,
      home: ParentScreen(language: Language.cs),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    // Jeden výběr pro celou rodinu, ne u každého profilu.
    expect(find.textContaining('Українська'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-language')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.textContaining('Tiếng Việt').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(ProfileService.instance.home.value, 'vi');
    expect(AppLanguage.instance.locale, const Locale('vi'));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'úvod: jazykem rodiny může být i jazyk hry (anglická rodina, '
      'dítě čte česky)', (tester) async {
    await tester.pumpWidget(localizedApp(
      home: OnboardingScreen(initialLanguage: Language.cs, onDone: (_) {}),
    ));
    await tester.pump();
    for (final code in kHomeLanguages) {
      expect(find.byKey(ValueKey('home-$code')), findsOneWidget, reason: code);
    }
    await tester.ensureVisible(find.byKey(const ValueKey('home-en')));
    await tester.tap(find.byKey(const ValueKey('home-en')));
    await tester.pump();
    expect(find.textContaining("I'm Pandička"), findsOneWidget);
    expect(tester.takeException(), isNull);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byKey(const ValueKey('next')));
      await tester.pump();
    }
    expect(ProgressService.instance.selectedLanguage, Language.cs);
    expect(AppLanguage.instance.locale, const Locale('en'));
  });
}
