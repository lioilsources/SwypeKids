import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'audio/audio_service.dart';
import 'data/lessons.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'services/entitlement_service.dart';
import 'services/profile_service.dart';
import 'services/progress_service.dart';
import 'services/review_service.dart';
import 'services/session_service.dart';
import 'services/settings_service.dart';
import 'services/telemetry_service.dart';
import 'services/tts_service.dart';
import 'ui/app_font.dart';
import 'ui/l10n.dart';
import 'world/world_clock.dart';

Future<void> main() async {
  final launchedAt = DateTime.now();
  WidgetsFlutterBinding.ensureInitialized();
  await ProfileService.init();
  await ProgressService.init(profile: ProfileService.instance.activeId);
  await EntitlementService.instance.load(
    deviceLanguage:
        WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    onboardedLanguage: ProgressService.instance.selectedLanguage,
  );
  await AudioService.instance.loadSettings();
  await WorldClockService.instance.loadSettings();
  await SettingsService.instance.load();
  await SessionService.instance.load();
  SessionService.instance.start();
  // Anonymous statistics (docs/telemetry.md): the app never waits on them.
  initTelemetry(launchedAt: launchedAt).ignore();
  // "Rate the app" in the parent corner (no automatic prompt).
  await ReviewService.init();
  WorldClockService.instance.start();
  // Zvuková relace iOS musí být nastavená dřív, než naběhne audio engine.
  await TtsService.configureAudioSession();
  // Audio engine startuje na pozadí; do té doby je hra tichá.
  AudioService.instance.init();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  // Jazyk UI se nastaví jednou před startem — nikdy ne během buildu
  // (notifikace během buildu přestaví MaterialApp a ta zas HomeShell → smyčka).
  AppLanguage.instance.value = _detectLanguage();
  runApp(const SwyperKidsApp());
}

Language _detectLanguage() {
  // Uložená volba má přednost; autodetekce jen při prvním startu.
  final saved = ProgressService.instance.selectedLanguage;
  final code = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  // Se zapnutým obchodem jen jazyk, který má dítě odemčený.
  return EntitlementService.instance.allowed(saved ??
      Language.values.firstWhere(
        (l) => l.name == code,
        orElse: () => languageOfCountry(
            WidgetsBinding.instance.platformDispatcher.locale.countryCode),
      ));
}

/// Zařízení v jazyce, ve kterém se v appce nečte (ukrajinština…): nabídne
/// se jazyk země, kde rodina žije (region zařízení) — ukrajinské dítě
/// v Česku začne češtinou. Neznámá země → angličtina.
Language languageOfCountry(String? country) => switch (country) {
      'CZ' => Language.cs,
      'DE' || 'AT' || 'CH' => Language.de,
      'ES' || 'MX' || 'AR' || 'CO' || 'CL' || 'PE' => Language.es,
      'IT' => Language.it,
      'FR' || 'BE' => Language.fr,
      'BR' || 'PT' => Language.pt,
      'CN' => Language.zh,
      'JP' => Language.ja,
      _ => Language.en,
    };

final _telemetryObserver = SwypeTelemetryObserver();

class SwyperKidsApp extends StatelessWidget {
  const SwyperKidsApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Změna písma (rodičovský koutek) překreslí celou appku.
    return ListenableBuilder(
      listenable:
          Listenable.merge([
        SettingsService.instance,
        AppLanguage.instance,
        ProfileService.instance.home,
      ]),
      builder: (context, _) => MaterialApp(
      title: 'SwypeKids',
      // Screens for anonymous statistics from route names (kScreenRoutes).
      navigatorObservers: [_telemetryObserver],
      locale: AppLanguage.instance.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Výchozí písmo pro všechen text bez vlastního stylu (tlačítka,
        // dialogy, popisky, pole) — jinak by zůstalo systémové.
        fontFamily: kFont,
        fontFamilyFallback: kFontFallback,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF54A0FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: ProfileService.instance.onboarded
          ? HomeShell(initialLanguage: _detectLanguage())
          : const _FirstStart(),
      ),
    );
  }
}

/// První start: onboarding, po něm rovnou mapa (bez návratu zpět).
class _FirstStart extends StatelessWidget {
  const _FirstStart();

  @override
  Widget build(BuildContext context) {
    return OnboardingScreen(
      initialLanguage: _detectLanguage(),
      onDone: (lang) => Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          settings: const RouteSettings(name: '/'),
          builder: (_) => HomeShell(initialLanguage: lang),
        ),
      ),
    );
  }
}
