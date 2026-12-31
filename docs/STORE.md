# SwypeKids — podklady pro odeslání do obchodů (App Store / Google Play)

Verze 3 (31. 10. 2026) pro **2.17.3**. Záznam App Store má 13 lokalizací
(§5); texty prošly kontrolou délek (název 30, podtitul 30, krátký popis 80,
klíčová slova 100, promo 170). Překlady de/es/pt/fr/it/uk/ru/vi jsou
strojové — před větší propagací na daném trhu dát přečíst rodilému mluvčímu.

Tento soubor je zdroj textů: `python3 tool/store_metadata.py` z něj složí
metadata pro fastlane a `fastlane metadata` je nahraje (§2, §3).

## 1. Společné údaje

| Pole | Hodnota |
|---|---|
| Bundle ID (iOS) | `com.ol1n.SwypeKids` |
| applicationId (Android) | `com.ab.SwypeKids` |
| Primární jazyk | čeština |
| Kategorie | Vzdělávání (Education); sekundární Apple: Hry › Vzdělávací nebo žádná |
| Apple „Made for Kids“ | **ne** od 27. 12. 2026 (Olin: „nechci dětskou apku“); dřív 6–8. Pokud už ho App Store Connect drží, změna jde jen přes podporu Applu / novou verzi (dělá koordinační session) |
| Apple věkové hodnocení | 4+ (všechny otázky „None“; bez neomezeného webu, bez hazardu, bez soutěží) |
| Google cílové publikum | **13–15, 16–17, 18+** od 27. 12. 2026, mimo Families (pro rodiče s dětmi); dřív 5 a méně + 6–8 |
| Google účet | organizace **Ol1n** (ID 6905472302263288009, ne osobní účet) — bez povinného uzavřeného testu, rovnou do produkce |
| Cena | zdarma; bez nákupů v aplikaci (obchod je v kódu vypnutý, `StoreConfig.enabled = false`) |
| Země | všechny kromě **Číny (pevninské)** a zatím **Japonska** (`docs/MONETIZATION.md` §9) |
| Zásady soukromí (URL) | `https://github.com/lioilsources/SwypeKids/blob/main/docs/PRIVACY.md` (cs + en) |
| Podpora (URL) | `https://olin.now/swypekids.html` — App Store Connect ji chce vyplnit u **každé** lokalizace zvlášť |
| Marketing (URL, volitelné) | `https://olin.now/swypekids.html` |
| Copyright | © 2026 Oldřich Vořechovský |
| Kontakt (recenze, podpora) | business@olin.now |
| Šifrování | `ITSAppUsesNonExemptEncryption = false` je v Info.plist; žádný dotaz při odeslání |

### Apple — App Privacy („nutriční štítek“)

Od prvního vydání s anonymními statistikami (`ol1n_telemetry`,
`docs/telemetry.md`; buildy se secrets `TELEMETRY_KEY` a `TELEMETRY_HOST`)
se štítek mění **ve stejném vydání**; starší vydání měla „Data Not Collected“.

- **Usage Data** › Product Interaction a **Diagnostics** › Other Diagnostic
  Data; účel **Analytics**.
- **Not linked to the user** (bez účtu, bez ID zařízení, relace má náhodné
  ID jen v paměti), **Tracking: No**.
- Šifrováno při přenosu (HTTPS); smazat na žádost nejde (anonymní).
- SDK třetích stran žádné; příjemce je vlastní server provozovatele v EU.

### Google — App content (odpovědi ověřené proti kódu, 15. 10. 2026)

Release AAB má jen oprávnění `VIBRATE` (+ `DUMP` a
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` z androidx, systémová/interní);
od 27. 12. 2026 i **`INTERNET`** (jen anonymní statistiky na vlastní server,
`docs/telemetry.md`). Pluginy:
`flutter_tts` (systémový TTS), `flutter_soloud`, `shared_preferences`,
`path_provider`, `ol1n_telemetry` (bez závislostí, vlastní) — žádné
Firebase/Play Services, analytická SDK třetích stran, reklamy ani
`in_app_purchase` (`StoreConfig.enabled = false`, `FakeStore`).

**Data safety** (od vydání s anonymními statistikami; štítek se mění ve
stejném vydání, starší vydání měla „No data collected“)

- Shromažďuje nebo sdílí aplikace některý z požadovaných typů dat? **Ano.**
- Typy: **App activity › App interactions** a **App info and performance ›
  Diagnostics**. Nic jiného (žádná poloha, kontakty, identifikátory, jméno
  dítěte, osobní údaje). Jméno dítěte a postup zůstávají v
  `shared_preferences` v zařízení.
- Sdílení s třetími stranami: **ne**. Zpracování jen dočasné: ne (12 měsíců).
- Povinné / volitelné: **volitelné** (vypínač „Anonymní statistiky“ v
  rodičovském koutku). Účel: **Analytics**.
- Šifrováno při přenosu: **ano**. Žádost o smazání: **ne** (anonymní, nejde
  dohledat).
- URL pro smazání účtu: není potřeba (žádné účty).

**Obsahové hodnocení (IARC)** — kategorie *Reference, News, or Educational*
(příp. *Game*, odpovědi jsou stejné). Vše **Ne**: násilí, strach, sex,
vulgarity, drogy, hazard / simulovaný hazard, interakce mezi uživateli,
sdílení polohy, nákup digitálního zboží, neomezený přístup k webu. Očekávat
PEGI 3 / ESRB Everyone / USK 0.

**Cílové publikum a obsah**

- Od 27. 12. 2026 appka není dětská (Olin: „nechci dětskou apku, doplň
  telemetrii“). Věkové skupiny: **13–15**, **16–17**, **18+**, nikdy skupina
  pod 13 let → appka nespadá pod zásady Families ani „Designed for Families“.
  Appku používá rodič s dítětem; listing a texty to tak mají říkat.
- „Může aplikace neúmyslně oslovit děti?“ — odpovědět pravdivě podle
  listingu; když ho Play vrátí s tím, že láká děti, upravit listing, ne
  cílovou skupinu.
- Do 27. 12. 2026 byly zaškrtnuté skupiny 5 a méně + 6–8 (Families). Změnu
  v Play Console dělá koordinační session, ne tohle repo.

**Ostatní deklarace**: reklamy **ne** · přístup k aplikaci: vše bez omezení
(rodičovská brána není přihlášení; do poznámky lze vložit text níže) ·
vládní aplikace ne · zprávy ne · finanční funkce žádné · zdravotní ne ·
COVID ne · oprávnění k poloze/fotkám/kontaktům žádná · Advertising ID: ne.

### Poznámka pro recenzenta (Apple „App Review Information › Notes“)

```
SwypeKids is a reading game that parents play with their children. It
works offline and has no accounts, no ads and no in-app purchases. The
only network traffic is anonymous usage statistics sent to the developer's
own server (no identifiers; can be turned off in the parent corner). There
are no external links anywhere in the child-facing UI.

Parent corner: open the drawer (top-left menu) and tap "Pro rodiče" /
"For parents". It is protected by a parental gate: a multiplication
question (e.g. 7 × 8) with three answers. Inside are only settings (sound,
time limit, sibling profiles, dyslexia font, anonymous statistics) and
learning statistics; no
links, no purchases.

To change the language: the flag in the top bar of the map. All nine
languages are free. No login is needed to review the app.

Family language (optional, off by default): a parent can set the language
spoken at home per child profile, e.g. Ukrainian for a child who learns to
read Czech at school. Menus, hints and the parent corner then appear in
the family language, while the words the child reads stay in the language
being learned. This is the intended design, not a missing translation.
```

## 2. Snímky obrazovek

`tool/store_screenshots.sh build/store/screenshots` (skutečná appka na
macOS, čeština, rozehraný profil). Pro obchody vzniknou:

| Soubory | Rozměr | Kam |
|---|---|---|
| `appstore-iphone-NN-*.png` (10 ks) | 1320×2868 | App Store iPhone 6,9" (**ne Google Play** — 2,17:1, Play bere max. 2:1) |
| `appstore-iphone63-NN-*.png` (10 ks) | 1206×2622 | App Store iPhone 6,3" („iPhone with Dynamic Island, medium display“) |
| `appstore-ipad-NN-*.png` (10 ks) | 2064×2752 | App Store iPad 13" |
| `build/store/header-3840x1646.png` | 3840×1646 | App Store „Header and Search Results“ › hlavička stránky (`tool/store_header.py`) |
| `build/store/search-3840x2560.png` | 3840×2560 | App Store „Header and Search Results“ › výsledky hledání |
| `build/store/play/phone/*.png` (8 ks) | 1080×1920 | Google Play telefon (`tool/play_screenshots.py`) |
| `build/store/play/tablet/*.png` (5 ks) | 1920×1200 | Google Play tablet 7" i 10" (stejná sada) |
| `assets/icon/playstore_512.png` | 512×512, RGB bez alfy | Google Play ikona |
| `build/store/feature-graphic.png` | 1024×500 | Google Play hlavní obrázek, čeština |
| `build/store/feature-graphic-en.png` | 1024×500 | totéž pro anglický (a další) záznam |

Play sady (git-ignored, kdykoli znovu):

```bash
python3 tool/play_screenshots.py      # z ../ol1n.now/apps/swypekids/screenshots/raw
F=$(ls -d ~/.pub-cache/git/CuteKidFonts-*/fonts | head -1)/DynaPuff-Variable.ttf
python3 tool/store_feature_graphic.py "$F"
python3 tool/store_feature_graphic.py "$F" build/store/feature-graphic-en.png 'World of Letters'
```

- **iPhone 6,3":** slot bere jen 1206×2622 nebo 1179×2556, sada 6,9" do něj
  nejde. Když zůstane prázdný, App Store Connect v něm ukáže vybledlé
  převzaté snímky („Using Existing Assets, 0 of 10“), které nejdou smazat.
- **Hlavička a hledání:** oba obrázky jsou bez textu (průvodci + stěna
  nálepek), jeden kus pro všechny jazyky, PNG bez alfa kanálu. Apple
  nezveřejňuje ořez; průvodci stojí v prostředním pásu 1646×661 (bezpečná
  zóna podle šablony, neoficiální údaj) — před odesláním zkontrolovat přes
  Preview. Záložku „iPhone Duo“ zatím neplníme (rozměry neověřené).
- Snímky jsou holé, bez rámečku a titulků (titulky přidává až
  `tool/store_captions.py`, níže). Rozhraní na jednom snímku má být v jednom
  jazyce — po každém běhu projít očima. Výjimka je záměrná: uk/ru/vi ukazují
  rozhraní v jazyce rodiny a české čtení, poznámka pro recenzenta to vysvětluje.

Telefonní snímky Google Play se neořezávají (9:16 by uřízlo horní lištu nebo
klávesnici) — celý snímek stojí na žluté barvě ikony. Tabletové jsou
desktopové snímky 2560×1600 (16:10), jen zmenšené.

### Lokalizované snímky s titulky (App Store, 13 lokalizací)

```bash
SHOT_DEVICE=<id simulátoru> tool/store_screenshots.sh build/store/raw cs en de es fr it pt uk ru vi   # ~50 min
python3 tool/store_captions.py      # → build/store/fastlane/screenshots/<lokalizace>/
fastlane screenshots                # nahraje jen snímky (fastlane/Fastfile + Deliverfile)
python3 tool/store_metadata.py      # §5 + §6 → build/store/fastlane/metadata/<lokalizace>/
fastlane metadata                   # nahraje popis, klíčová slova, promo a „Co je nového“
```

- Generovat na iOS simulátoru (`xcrun simctl list devices`, např. iPhone 17
  Pro Max): macOS okno přestane kreslit, když usne displej nebo je zamčeno,
  a test pak stojí až do timeoutu. Simulátor kreslí i bez displeje.
- Test snímků jde pustit v jazyce rozhraní (`--dart-define=SHOT_LANG=en`);
  slova, rýmy, věty a zvířátka si vybírá z packu daného jazyka, ne z
  češtiny. Hry v cs/en/de/es/fr/it/pt jsou opravdu lokalizované.
- **uk, ru, vi** nemají pack: rozhraní je v jazyce rodiny a čte se česky
  (ukrajinské dítě v české škole) — titulky to říkají („Читання чеською…“).
- Každá lokalizace dostane 10 scén × iPhone 6,9" (1320×2868), iPhone 6,3"
  (1206×2622) a iPad 13" (2064×2752). en-GB/es-MX/fr-CA sdílí snímky s
  en-US/es-ES/fr-FR. Titulky jsou v `tool/store_captions.py`; de/es/fr/it/pt
  strojové, uk/ru/vi dát přečíst rodilému mluvčímu.
- Snímky vyžadují novou verzi v App Store Connect (stačí stejný build).
  Pokud deliver odmítne rozměr 1206×2622, soubory `*_iphone63_*` smazat —
  App Store menší iPhony dopočítá z 6,9".
- Klíč: `APP_STORE_CONNECT_API_KEY_KEY_ID`, `…_ISSUER_ID` a
  `…_KEY_FILEPATH` (cesta k `.p8`, role App Manager). Lane neexistující
  verzi (`app_version` v Deliverfile) založí, k recenzi nic neodešle.
- Snímky se nahrávají ~45 min (13 × 30). Hláška „Too many screenshots …
  has already 10“ uprostřed běhu je opakovaný pokus fastlane, ne chyba;
  počty na konci zkontrolovat v App Store Connect.
- `fastlane metadata` nahrává jen pole, pro která `store_metadata.py`
  vytvořil soubor (popis, klíčová slova, promo, „Co je nového“, URL podpory
  a marketingu). Název a podtitul nemění — ty patří k App Information a
  mění se ručně jen spolu s novou verzí.

Pořadí snímků: mapa, hra, rýmy, nálepka, Zvěřinec, svět zvířátka,
skládej větu, Má knížka, průvodci, rodiče. Od 2.17.3 má každá ze 13
lokalizací vlastní sadu (iPhone 6,9", 6,3" a iPad 13").

## 3. Co udělat ručně (účet vývojáře)

**App Store Connect**

1. Aplikace `com.ol1n.SwypeKids` → nová verze 2.17.x (založí ji i
   `fastlane screenshots`), vybrat poslední build z TestFlightu.
2. App Information: kategorie, věkové hodnocení (dotazník), **bez** „Made
   for Kids“ (od 27. 12. 2026), Content Rights (vlastní obsah; nálepky a průvodci jsou
   generované a vlastněné autorem).
3. Pricing and Availability: zdarma; odškrtnout China mainland a Japan.
4. App Privacy: URL zásad + štítek podle §1 (Usage Data + Diagnostics,
   nepropojené, bez sledování) ve vydání, které statistiky poprvé posílá.
5. Snímky: `fastlane screenshots`; texty: `fastlane metadata` (§2). Ručně
   jen název a podtitul (App Information), když se mění.
6. Header and Search Results: nahrát hlavičku a obrázek pro hledání,
   zkontrolovat ořez přes Preview.
7. App Review Information: kontakt, poznámka výše; přihlášení není potřeba.
8. Submit for Review (ruční uvolnění po schválení doporučeno).

**Google Play Console**

Účet organizace **Ol1n** — pravidlo „12 testerů / 14 dní uzavřeného testu“
platí jen pro *osobní* účty založené po 13. 11. 2023, tady neplatí: první
vydání jde rovnou do **produkce**.

0. **Build.** Balíček v Play je napořád; aplikace se zakládá pod
   `com.ab.SwypeKids`. AAB od `v2.17.2` výš ho mají (ověřeno na `v2.17.3`:
   versionCode 58, target 36, min 24, 16KB OK). Pro první vydání vzít
   `app-release.aab` z GitHub Release tagu, který už má `<queries>` pro
   `TTS_SERVICE`. versionCode = `github.run_number` workflow
   `release-android.yml`; každé další nahrání musí mít vyšší.
1. Vytvořit aplikaci: název `SwypeKids: Objevuj svět písmen`, výchozí jazyk
   čeština (cs-CZ), **aplikace** (ne hra), zdarma; kategorie Vzdělávání,
   štítky např. Vzdělávání pro děti / Čtení.
2. App content: zásady soukromí (URL výše), reklamy ne, přístup k aplikaci,
   obsahové hodnocení, cílové publikum, Data safety, vládní/zprávy/finance
   — vše podle odpovědí v §1.
3. Store listing pro cs-CZ a en-US (ostatní jazyky lze přidat později);
   ikona, hlavní obrázek, snímky z §2. Kontakt: e-mail výše, web
   `https://olin.now/swypekids.html`.
4. Země: všechny kromě Číny (Play ji stejně nenabízí) a Japonska.
5. Test and release → **Production** → Create new release → podepisování
   „Google Play App Signing“ (výchozí; nahrávací klíč = keystore ze secretu
   `ANDROID_KEYSTORE_BASE64`, kterým CI podepisuje) → nahrát AAB → poznámky
   k vydání (max. 500 znaků) → odeslat ke kontrole. První kontrola aplikace pro děti trvá
   obvykle dny, ne hodiny. Poznámky k vydání:

   ```
   <cs-CZ>
   První vydání: celý Ostrov písmenek v devíti jazycích, Zvěřinec se světem zvířátek, čtyři průvodci a rodičovský koutek.
   </cs-CZ>
   <en-US>
   First release: the whole Letter Island in nine languages, the Zoo with animal worlds, four guides and a parent corner.
   </en-US>
   ```
6. Pozor na Firebase App Distribution v `release-android.yml`: Firebase
   Android app (`FIREBASE_ANDROID_APP_ID`) byla registrovaná pod starým
   balíčkem; pokud krok s novým APK selže na nesouladu balíčku, zaregistrovat
   ve Firebase `com.ab.SwypeKids` a aktualizovat secret. Na Play to vliv
   nemá (GitHub Release se nahrává dřív).

## 4. Kontrolní seznam

- [x] Veřejná URL se zásadami soukromí (GitHub; hezčí stránka na olin.now
      je volitelná)
- [x] Texty ve 13 lokalizacích záznamu (§5), klíčová slova (§6)
- [x] Snímky s titulky iPhone 6,9", iPhone 6,3" a iPad 13" ve 13 lokalizacích (2.17.3)
- [ ] Titulky a texty de/es/fr/it/pt/uk/ru/vi přečte rodilý mluvčí
- [ ] Po 14 dnech od vydání 2.17.3 analytika podle storefrontů (bez ČR)
- [x] Hlavička a obrázek pro hledání (App Store)
- [x] Parental gate před rodičovským koutkem; žádné odkazy ani nákupy
- [x] Kontakt v zásadách soukromí (e-mail správce v `docs/PRIVACY.md`)
- [ ] Apple: dotazníky, země, odeslání k recenzi
- [x] Google: Play snímky 1080×1920 + 1920×1200, hlavní obrázek cs/en
- [ ] Google: tag s `com.ab.SwypeKids`, založení aplikace, dotazníky, produkce
- [ ] Playtest podle `docs/PLAYTEST.md` na verzi, která jde do obchodu
- [ ] ja: listing a vydání v Japonsku až po playtestu (§9 plánu)

---

## 5. Texty záznamu

### Česky (cs — primární jazyk záznamu)

**Název (30/30):** SwypeKids: Objevuj svět písmen

**Podtitul (29/30):** Čtení, slabiky a slova prstem

**Krátký popis, Google (71/80):** Hra, ve které se děti 5–9 let učí číst přejížděním prstem po obrázcích.

**Promo text, Apple (101/170):** Písmenka, slabiky a první věty prstem po obrázkové klávesnici. Bez reklam, bez nákupů, úplně offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Dítě přejíždí prstem po klávesnici s obrázky a skládá slabiky a slova — tak, jak je slyší. Žádné časomíry, žádné tresty: chyba se jen zatřese a napoví. Za každou jednotku dostane zvířátko do Zvěřince.

• Celý Ostrov písmenek zdarma: všechna písmena, slabiky, první slova a věty
• Metoda podle školy: čeština analyticko-synteticky, angličtina foneticky (SATPIN)
• Slabiky → slova → poslech bez textu → doplňovačky → rýmy → opakování toho, co jde nejhůř
• Naučená slova hned do věty (Skládej větu) a do Mé knížky
• Zvěřinec: každé zvířátko má svůj svět — nakrm ho a napoj slovy, která už umíš, pohlaď ho a přečti si, co dělá
• Čtyři průvodci na výběr: Pandička, Kapybárka, Žirafka a Gepardíček
• Stovky ilustrovaných nálepek, tajné nálepky, odznaky — bez streaků a tlaku
• Svět, který žije: roční období podle kalendáře, den a noc, zvuky lesa a rybníka
• Pro rodiče (za bránou): které písmeno dítěti nejde, tipy pro doma, časový limit, profily sourozenců, režim pro leváky, písmo pro dyslektiky
• 9 jazyků v jedné aplikaci: čeština, angličtina, němčina, španělština, italština, francouzština, portugalština, čínština (pinyin), japonština (hiragana)
• Jazyk rodiny: menu, nápověda a rodičovský koutek i ukrajinsky, rusky a vietnamsky — pro děti, které se učí číst česky a doma mluví jinak
• Funguje úplně offline, bez reklam a nákupů; jen anonymní statistiky používání, které jde vypnout

Pro děti od 5 let, které se chystají do první třídy, i pro prvňáky, kteří potřebují číst v klidu a vlastním tempem.
```

**Co je nového (2.17.3):** Aktualizace pro nejnovější iOS (aplikace teď vyžaduje iOS 15 nebo novější) a drobná vylepšení.

### English (en-US, en-GB)

**Název (27/30):** SwypeKids: World of Letters

**Podtitul (24/30):** Learn to read by swiping

**Krátký popis, Google (68/80):** A game where kids aged 5–9 learn to read by swiping across pictures.

**Promo text, Apple (106/170):** Letters, syllables and first sentences by swiping a picture keyboard. No ads, no purchases, fully offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Your child swipes across a picture keyboard to build syllables and words — in the order they hear them. No timers, no penalties: a mistake just shakes and hints. Every unit earns an animal for the Zoo.

• The whole Letter Island for free: every letter, syllables, first words and sentences
• Method matched to school: synthetic phonics (SATPIN) for English
• Syllables → words → listening without text → fill the gap → rhymes → review of the weakest words
• New words go straight into a sentence (sentence builder) and into My Book
• The Zoo: every animal has its own little world — feed it with words you already know, stroke it and read what it does
• Four guides to choose from: Pandy, Cappy, Raffie and Cheetie
• Hundreds of illustrated stickers, secret stickers and badges — no streaks, no pressure
• A living world: seasons by the calendar, day and night, sounds of the forest and the pond
• For parents (behind a gate): which letter needs work, tips for home, daily time limit, sibling profiles, left-handed mode, dyslexia-friendly font
• 9 languages in one app: English, Czech, German, Spanish, Italian, French, Portuguese, Chinese (pinyin), Japanese (hiragana)
• Family language: menus, hints and the parent corner also in Ukrainian, Russian and Vietnamese — for children who learn to read in a language other than the one spoken at home
• Works fully offline, no ads, no purchases; only anonymous usage statistics, which can be turned off

For children from age 5 getting ready for school, and for first-graders who need calm reading practice at their own pace.
```

**Co je nového (2.17.3):** Updated for the latest iOS (now requires iOS 15 or later) and small improvements.

### Deutsch (de-DE)

**Název (30/30):** SwypeKids: Welt der Buchstaben

**Podtitul (26/30):** Lesen lernen durch Wischen

**Krátký popis, Google (79/80):** Ein Spiel, in dem Kinder von 5–9 Jahren durch Wischen über Bilder lesen lernen.

**Promo text, Apple (114/170):** Buchstaben, Silben und erste Sätze per Wisch über eine Bildertastatur. Ohne Werbung, ohne Käufe, komplett offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Dein Kind wischt mit dem Finger über eine Tastatur mit Bildern und setzt Silben und Wörter zusammen — so, wie es sie hört. Keine Zeitmessung, keine Strafen: Ein Fehler wackelt nur und gibt einen Tipp. Für jede Einheit gibt es ein Tier für den Zoo.

• Die ganze Buchstabeninsel kostenlos: alle Buchstaben, Silben, erste Wörter und Sätze
• Silben → Wörter → Hören ohne Text → Lückenwörter → Reime → Wiederholung der schwächsten Wörter
• Neue Wörter kommen sofort in einen Satz (Satzbaukasten) und in „Mein Buch“
• Der Zoo: Jedes Tier hat seine eigene kleine Welt — füttere es mit Wörtern, die du schon kannst, streichle es und lies, was es tut
• Vier Begleiter zur Auswahl: Pandi, Capy, Giraffchen und Gepardchen
• Hunderte illustrierte Sticker, geheime Sticker und Abzeichen — ohne Streaks und ohne Druck
• Eine lebendige Welt: Jahreszeiten nach dem Kalender, Tag und Nacht, Geräusche von Wald und Teich
• Für Eltern (hinter einer Sperre): welcher Buchstabe noch schwerfällt, Tipps für zu Hause, tägliches Zeitlimit, Geschwisterprofile, Linkshändermodus, Schrift für Legastheniker
• 9 Sprachen in einer App: Deutsch, Englisch, Tschechisch, Spanisch, Italienisch, Französisch, Portugiesisch, Chinesisch (Pinyin), Japanisch (Hiragana)
• Familiensprache: Menüs, Hinweise und Elternecke auch auf Ukrainisch, Russisch und Vietnamesisch — für Kinder, die in einer anderen Sprache lesen lernen, als zu Hause gesprochen wird
• Funktioniert komplett offline, keine Werbung, keine Käufe; nur anonyme Nutzungsstatistiken, abschaltbar

Für Kinder ab 5 Jahren vor dem Schulstart und für Erstklässler, die in Ruhe und im eigenen Tempo lesen üben möchten.
```

**Co je nového (2.17.3):** Aktualisiert für das neueste iOS (benötigt jetzt iOS 15 oder neuer) und kleine Verbesserungen.

### Español (es-ES, es-MX)

**Název (26/30):** SwypeKids: Mundo de letras

**Podtitul (26/30):** Aprende a leer con el dedo

**Krátký popis, Google (78/80):** Un juego en el que los niños de 5 a 9 años aprenden a leer deslizando el dedo.

**Promo text, Apple (120/170):** Letras, sílabas y primeras frases deslizando el dedo por un teclado de dibujos. Sin anuncios, sin compras, sin conexión.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Tu hijo desliza el dedo por un teclado con dibujos y forma sílabas y palabras, tal como las oye. Sin cronómetros ni castigos: un error solo tiembla y da una pista. Por cada unidad gana un animal para el Zoo.

• Toda la Isla de las letras gratis: todas las letras, sílabas, primeras palabras y frases
• Sílabas → palabras → escuchar sin texto → letra que falta → rimas → repaso de las palabras más difíciles
• Las palabras nuevas pasan enseguida a una frase (Construye la frase) y a «Mi libro»
• El Zoo: cada animal tiene su pequeño mundo — dale de comer con palabras que ya sabes, acarícialo y lee lo que hace
• Cuatro guías para elegir: Pandita, Capibarita, Jirafita y Guepardito
• Cientos de pegatinas ilustradas, pegatinas secretas e insignias — sin rachas ni presión
• Un mundo vivo: estaciones según el calendario, día y noche, sonidos del bosque y del estanque
• Para madres y padres (tras una puerta): qué letra cuesta más, consejos para casa, límite de tiempo diario, perfiles de hermanos, modo para zurdos, letra para dislexia
• 9 idiomas en una sola app: español, inglés, checo, alemán, italiano, francés, portugués, chino (pinyin), japonés (hiragana)
• Idioma de la familia: menús, ayudas y rincón para padres también en ucraniano, ruso y vietnamita — para niños que aprenden a leer en un idioma distinto del que se habla en casa
• Funciona totalmente sin conexión, sin anuncios ni compras; solo estadísticas de uso anónimas, que se pueden desactivar

Para niños a partir de 5 años que se preparan para el colegio y para los de primero que necesitan practicar la lectura con calma y a su ritmo.
```

**Co je nového (2.17.3):** Actualizada para el iOS más reciente (ahora requiere iOS 15 o posterior) y pequeñas mejoras.

### Português (pt-BR)

**Název (27/30):** SwypeKids: Mundo das letras

**Podtitul (25/30):** Aprender a ler com o dedo

**Krátký popis, Google (71/80):** Um jogo em que crianças de 5 a 9 anos aprendem a ler deslizando o dedo.

**Promo text, Apple (123/170):** Letras, sílabas e primeiras frases deslizando o dedo num teclado de figuras. Sem anúncios, sem compras, totalmente offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
A criança desliza o dedo por um teclado com figuras e monta sílabas e palavras, do jeito que ouve. Sem cronômetro, sem punição: um erro só treme e dá uma dica. A cada unidade ela ganha um bichinho para o Zoológico.

• Toda a Ilha das letras grátis: todas as letras, sílabas, primeiras palavras e frases
• Sílabas → palavras → ouvir sem texto → letra que falta → rimas → revisão das palavras mais difíceis
• As palavras novas vão direto para uma frase (Monte a frase) e para «Meu livro»
• O Zoológico: cada bichinho tem o seu mundinho — dê comida com palavras que você já sabe, faça carinho e leia o que ele faz
• Quatro guias para escolher: Pandinha, Capivarinha, Girafinha e Guepardinho
• Centenas de figurinhas ilustradas, figurinhas secretas e medalhas — sem sequências, sem pressão
• Um mundo vivo: estações pelo calendário, dia e noite, sons da floresta e do lago
• Para os pais (atrás de um portão): qual letra está difícil, dicas para casa, limite de tempo diário, perfis de irmãos, modo para canhotos, fonte para dislexia
• 9 idiomas em um só app: português, inglês, tcheco, alemão, espanhol, italiano, francês, chinês (pinyin), japonês (hiragana)
• Idioma da família: menus, dicas e cantinho dos pais também em ucraniano, russo e vietnamita — para crianças que aprendem a ler em um idioma diferente do falado em casa
• Funciona totalmente offline, sem anúncios nem compras; só estatísticas de uso anônimas, que podem ser desativadas

Para crianças a partir de 5 anos que se preparam para a escola e para as do primeiro ano que precisam praticar a leitura com calma e no próprio ritmo.
```

**Co je nového (2.17.3):** Atualizado para o iOS mais recente (agora requer iOS 15 ou posterior) e pequenas melhorias.

### Français (fr-FR, fr-CA)

**Název (29/30):** SwypeKids : Monde des lettres

**Podtitul (25/30):** Apprendre à lire au doigt

**Krátký popis, Google (74/80):** Un jeu où les enfants de 5 à 9 ans apprennent à lire en glissant le doigt.

**Promo text, Apple (119/170):** Lettres, syllabes et premières phrases en glissant le doigt sur un clavier d’images. Sans pub, sans achats, hors ligne.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Votre enfant glisse le doigt sur un clavier d’images et assemble des syllabes et des mots, comme il les entend. Pas de chrono, pas de punition : une erreur tremble simplement et donne un indice. Chaque unité offre un animal pour le Zoo.

• Toute l’Île des lettres gratuite : toutes les lettres, les syllabes, les premiers mots et phrases
• Syllabes → mots → écoute sans texte → lettre manquante → rimes → révision des mots les plus difficiles
• Les mots appris passent aussitôt dans une phrase (Construis la phrase) et dans « Mon livre »
• Le Zoo : chaque animal a son petit monde — nourris-le avec les mots que tu connais, caresse-le et lis ce qu’il fait
• Quatre guides au choix : Pandou, Capybarette, Girafon et Guépardeau
• Des centaines d’autocollants illustrés, des autocollants secrets et des badges — sans séries ni pression
• Un monde vivant : saisons selon le calendrier, jour et nuit, bruits de la forêt et de l’étang
• Pour les parents (derrière un portail) : quelle lettre pose problème, conseils pour la maison, limite de temps quotidienne, profils des frères et sœurs, mode gaucher, police pour la dyslexie
• 9 langues dans une seule appli : français, anglais, tchèque, allemand, espagnol, italien, portugais, chinois (pinyin), japonais (hiragana)
• Langue de la famille : menus, aides et coin parents aussi en ukrainien, russe et vietnamien — pour les enfants qui apprennent à lire dans une autre langue que celle de la maison
• Fonctionne entièrement hors ligne, sans publicité ni achats ; seulement des statistiques d’utilisation anonymes, désactivables

Pour les enfants dès 5 ans qui se préparent à l’école et pour les élèves de CP qui ont besoin de s’exercer à lire au calme, à leur rythme.
```

**Co je nového (2.17.3):** Mise à jour pour le dernier iOS (nécessite désormais iOS 15 ou ultérieur) et petites améliorations.

### Italiano (it)

**Název (30/30):** SwypeKids: Mondo delle lettere

**Podtitul (25/30):** Impara a leggere col dito

**Krátký popis, Google (79/80):** Un gioco in cui i bambini dai 5 ai 9 anni imparano a leggere scorrendo il dito.

**Promo text, Apple (118/170):** Lettere, sillabe e prime frasi scorrendo il dito su una tastiera di figure. Senza pubblicità, senza acquisti, offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
Il bambino scorre il dito su una tastiera di figure e compone sillabe e parole, così come le sente. Niente cronometri, niente punizioni: un errore trema soltanto e dà un aiuto. Per ogni unità riceve un animale per lo Zoo.

• Tutta l’Isola delle lettere gratis: tutte le lettere, le sillabe, le prime parole e frasi
• Sillabe → parole → ascolto senza testo → lettera mancante → rime → ripasso delle parole più difficili
• Le parole nuove finiscono subito in una frase (Componi la frase) e in «Il mio libro»
• Lo Zoo: ogni animale ha il suo piccolo mondo — dagli da mangiare con le parole che sai già, accarezzalo e leggi che cosa fa
• Quattro guide tra cui scegliere: Pandina, Capibarina, Giraffina e Ghepardino
• Centinaia di adesivi illustrati, adesivi segreti e distintivi — senza serie, senza pressione
• Un mondo vivo: stagioni secondo il calendario, giorno e notte, suoni del bosco e dello stagno
• Per i genitori (dietro un cancello): quale lettera è ancora difficile, consigli per casa, limite di tempo giornaliero, profili dei fratelli, modalità per mancini, carattere per la dislessia
• 9 lingue in una sola app: italiano, inglese, ceco, tedesco, spagnolo, francese, portoghese, cinese (pinyin), giapponese (hiragana)
• Lingua di famiglia: menu, aiuti e angolo dei genitori anche in ucraino, russo e vietnamita — per i bambini che imparano a leggere in una lingua diversa da quella parlata a casa
• Funziona completamente offline, niente pubblicità né acquisti; solo statistiche d’uso anonime, disattivabili

Per i bambini dai 5 anni che si preparano alla scuola e per quelli di prima che hanno bisogno di esercitarsi a leggere con calma, al proprio ritmo.
```

**Co je nového (2.17.3):** Aggiornata per l’iOS più recente (ora richiede iOS 15 o successivo) e piccoli miglioramenti.

### Українська (uk)

Záznam cílí na rodiny, které doma mluví ukrajinsky a dítě se učí číst česky
(nebo v jiném jazyce školy) — popis začíná odstavcem pro ně. Texty jsou
převzaté z App Store Connect (31. 10. 2026).

**Název (25/30):** SwypeKids: Вчимося читати

**Podtitul (24/30):** Букви й склади пальчиком

**Promo text, Apple (142/170):** Читання чеською (та ще 8 мовами) пальчиком по клавіатурі з малюнками. Меню й поради для батьків українською. Без реклами, без покупок, офлайн.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
SwypeKids — гра, у якій діти 5–9 років вчаться читати, проводячи пальчиком по клавіатурі з малюнками. Дитина складає склади й слова так, як їх чує. Жодних таймерів і покарань: помилка лише похитується й підказує. За кожен розділ дитина отримує тваринку до Звіринця.

ДЛЯ УКРАЇНСЬКИХ РОДИН ЗА КОРДОНОМ
Дитина ходить до чеської (чи англійської, німецької…) школи, а вдома говорить українською? У SwypeKids вона вчиться читати мовою школи, а меню, підказки, вступ і батьківський куточок можуть бути українською. Мову родини обираєте прапорцем на початку або в профілі дитини.

• Читання 9 мовами: чеська, англійська, німецька, іспанська, італійська, французька, португальська, китайська (піньїнь), японська (хірагана)
• Метод, як у школі: склади → слова → слухання без тексту → пропущені літери → рими → повторення найважчого
• Нові слова одразу в речення та до «Моєї книжечки»
• Звіринець: у кожної тваринки свій світ — нагодуй її словами, які вже знаєш
• Чотири провідники: Панда, Капібара, Жирафа і Гепард
• Сотні ілюстрованих наліпок і значків — без тиску і без «серій»
• Для батьків (за захисними дверцятами): яка літера не вдається, поради для дому, ліміт часу, профілі братів і сестер, режим для шульг, шрифт для дітей із дислексією
• Працює повністю офлайн, без реклами й покупок; лише анонімна статистика використання, яку можна вимкнути

Для дітей від 5 років, які готуються до школи, і для першокласників, що хочуть читати спокійно й у власному темпі.
```

**Co je nového (2.17.3):** Оновлення для найновішої iOS (тепер потрібна iOS 15 або новіша) та дрібні покращення.

### Русский (ru)

Záznam cílí na rodiny, které doma mluví rusky a dítě se učí číst česky
(nebo v jiném jazyce školy) — popis začíná odstavcem pro ně. Texty jsou
převzaté z App Store Connect (31. 10. 2026).

**Název (24/30):** SwypeKids: Учимся читать

**Podtitul (23/30):** Буквы и слоги пальчиком

**Promo text, Apple (145/170):** Чтение на чешском (и ещё 8 языках) пальчиком по клавиатуре с картинками. Меню и советы для родителей по-русски. Без рекламы, без покупок, офлайн.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
SwypeKids — игра, в которой дети 5–9 лет учатся читать, проводя пальчиком по клавиатуре с картинками и складывая слоги и слова так, как их слышат. Никаких таймеров и наказаний: ошибка лишь покачивается и подсказывает. За каждый раздел ребёнок получает зверька в Зверинец.

ДЛЯ СЕМЕЙ, ГДЕ ДОМА ГОВОРЯТ ИНАЧЕ
Ребёнок ходит в чешскую (английскую, немецкую…) школу, а дома говорит по-русски? В SwypeKids он учится читать на языке школы, а меню, подсказки, вступление и уголок для родителей могут быть на русском. Язык семьи выбирается флажком в начале или в профиле ребёнка.

• Чтение на 9 языках: чешский, английский, немецкий, испанский, итальянский, французский, португальский, китайский (пиньинь), японский (хирагана)
• Метод как в школе: слоги → слова → слушание без текста → пропущенные буквы → рифмы → повторение самого трудного
• Новые слова сразу в предложение и в «Мою книжку»
• Зверинец: у каждого зверька свой мир — покорми его словами, которые уже знаешь
• Четыре проводника: Панда, Капибара, Жираф и Гепард
• Сотни иллюстрированных наклеек и значков — без давления
• Для родителей (за защитой): какая буква не получается, советы, лимит времени, профили братьев и сестёр, режим для левшей, шрифт для детей с дислексией
• Работает полностью офлайн, без рекламы и покупок; только анонимная статистика использования, которую можно отключить
```

**Co je nového (2.17.3):** Обновление для новейшей iOS (теперь нужна iOS 15 или новее) и небольшие улучшения.

### Tiếng Việt (vi)

Záznam cílí na rodiny, které doma mluví vietnamsky a dítě se učí číst česky
(nebo v jiném jazyce školy) — popis začíná odstavcem pro ně. Texty jsou
převzaté z App Store Connect (31. 10. 2026).

**Název (21/30):** SwypeKids: Bé học đọc

**Podtitul (28/30):** Chữ cái và vần bằng ngón tay

**Promo text, Apple (152/170):** Học đọc tiếng Séc (và 8 ngôn ngữ khác) bằng ngón tay trên bàn phím hình ảnh. Menu và lời khuyên cho phụ huynh bằng tiếng Việt. Không quảng cáo, offline.

**Klíčová slova, Apple:** viz §6 (podle lokalizace).

**Popis:**

```
SwypeKids là trò chơi giúp trẻ 5–9 tuổi học đọc bằng cách vuốt ngón tay trên bàn phím hình ảnh, ghép vần và từ theo đúng âm bé nghe được. Không đồng hồ đếm giờ, không phạt: khi sai, phím chỉ rung nhẹ và gợi ý. Mỗi bài học xong, bé nhận một con vật cho Vườn thú.

DÀNH CHO GIA ĐÌNH VIỆT Ở NƯỚC NGOÀI
Con học trường Séc (hoặc Anh, Đức…) nhưng ở nhà nói tiếng Việt? Trong SwypeKids, bé học đọc bằng ngôn ngữ của trường, còn menu, hướng dẫn, phần giới thiệu và góc phụ huynh có thể bằng tiếng Việt. Chọn ngôn ngữ gia đình bằng lá cờ lúc bắt đầu hoặc trong hồ sơ của bé.

• Học đọc 9 ngôn ngữ: tiếng Séc, Anh, Đức, Tây Ban Nha, Ý, Pháp, Bồ Đào Nha, tiếng Trung (pinyin), tiếng Nhật (hiragana)
• Phương pháp như ở trường: vần → từ → nghe không nhìn chữ → điền chữ còn thiếu → vần điệu → ôn lại phần khó nhất
• Từ mới được đưa ngay vào câu và vào “Sách của em”
• Vườn thú: mỗi con vật có thế giới riêng — cho chúng ăn bằng những từ bé đã biết
• Bốn bạn đồng hành: Gấu trúc, Chuột lang nước, Hươu cao cổ và Báo
• Hàng trăm nhãn dán minh họa và huy hiệu — không áp lực, không chuỗi ngày
• Dành cho phụ huynh (có khóa): chữ nào bé còn yếu, mẹo học ở nhà, giới hạn thời gian, hồ sơ cho anh chị em, chế độ thuận tay trái, phông chữ cho trẻ khó đọc
• Hoạt động hoàn toàn offline, không quảng cáo, không mua hàng; chỉ có thống kê sử dụng ẩn danh, có thể tắt

Dành cho trẻ từ 5 tuổi chuẩn bị vào lớp 1 và các bé lớp 1 muốn tập đọc thong thả theo nhịp của mình.
```

**Co je nového (2.17.3):** Cập nhật cho iOS mới nhất (nay cần iOS 15 trở lên) và một số cải tiến nhỏ.

### Další lokalizace (rozhraní ve 45 jazycích, 10. 11. 2026)

Zbylých 35 jazyků (ar bn ca da el fi gu he hi hr hu id ja kn ko ml mr ms nb nl or pa pl pt-PT ro sk sl sv ta te th tr ur zh-Hans zh-Hant) má texty ve
`store/fastlane/metadata/ios/<lokalizace>/` (název, podtitul, klíčová slova ≤ 100 B, promo text, popis, release notes) a
`store/fastlane/metadata/android/<lokalizace>/` (název, krátký a dlouhý popis; Play nemá odiju). `python3 tool/store_metadata.py`
je přidá k výstupu `fastlane metadata` (bez názvu a podtitulu, jako výše). Popisy říkají, že se číst učí v 9 jazycích a že menu
a nápověda mluví 45 jazyky. **Japonština (`ja`) se nenahrává před playtestem (§9 plánu).** Překlady jsou strojové; indická písma,
ar/he/ur a th by měli projít rodilí mluvčí.

---

## 6. Klíčová slova (ASO, 31. 10. 2026)

Pravidla Applu: nejvýš 100 znaků, čárky bez mezer. Slova z názvu a
podtitulu se indexují sama, proto se v klíčových slovech neopakují (dřív
se opakovalo „čtení“, „leer“, „ler“, „lire“, „leggere“). Jednotlivá slova
Apple sám kombinuje („first“ + „grade“), takže víceslovné fráze nejsou
potřeba. Míří na rodiče: phonics, abc, slabikář, škola.

Varianty en-GB, es-MX a fr-CA mají záměrně jiná slova než en-US, es-ES a
fr-FR: podle běžné praxe ASO se doplňkové lokalizace indexují i v dalších
obchodech (např. es-MX v USA), takže jiná slova rozšíří dosah. Je to
neoficiální pozorování, ne dokumentace Applu.

uk, ru a vi: záznam cílí na rodiny, jejichž dítě se učí číst česky. Slova
z jejich názvu a podtitulu (§5: „читати“, „букви“, „склади“ / „читать“,
„буквы“, „слоги“ / „học đọc“, „chữ cái“, „vần“) v klíčových slovech nejsou.
Dát přečíst rodilému mluvčímu.

| Lokalizace | Znaků | Klíčová slova |
|---|---|---|
| cs | 97 | `číst,písmenka,abeceda,slabikář,děti,předškolák,prvňák,třída,škola,učení,logopedie,dyslexie,hlásky` |
| en-US | 99 | `phonics,abc,alphabet,reading,kids,kindergarten,preschool,syllables,spelling,sight,words,games,grade` |
| en-GB | 99 | `reception,phonic,blending,synthetic,satpin,literacy,early,children,school,sounds,reader,primary,abc` |
| de-DE | 99 | `kinder,silben,abc,alphabet,schule,erste,klasse,vorschule,grundschule,wörter,fibel,lesespiel,anlaute` |
| es-ES | 96 | `niños,sílabas,abecedario,lectura,lectoescritura,colegio,infantil,primaria,palabras,silabario,abc` |
| es-MX | 98 | `lectura,niños,sílabas,abc,abecedario,kínder,preescolar,primaria,palabras,silabario,fonética,juegos` |
| pt-BR | 96 | `alfabetização,crianças,sílabas,alfabeto,abc,leitura,escola,infantil,pré-escola,palavras,cartilha` |
| fr-FR | 95 | `lecture,enfants,syllabes,alphabet,abc,cp,maternelle,école,mots,méthode,syllabique,phonique,jeux` |
| fr-CA | 97 | `lecture,enfants,syllabes,alphabet,abc,maternelle,prématernelle,1re,année,école,mots,phonique,jeux` |
| it | 92 | `bambini,sillabe,alfabeto,lettura,abc,scuola,primaria,infanzia,prima,elementare,parole,giochi` |
| uk | 94 | `чеська,мова,читання,діти,абетка,буквар,школа,перший,клас,чехія,дошкільнята,слова,звуки,гра,abc` |
| ru | 96 | `чешский,язык,чтение,дети,алфавит,азбука,букварь,школа,первый,класс,чехия,дошкольники,слова,звуки` |
| vi | 96 | `tiếng séc,trẻ em,lớp 1,mẫu giáo,đánh vần,trường,từ vựng,trò chơi,tiểu học,tiếng việt,abc,phonics` |

