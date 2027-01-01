# ROADMAP — SwypeKids

Flutter hra na čtení (swype po klávesnici s emoji, mapa lekcí, Zvěřinec), 9 jazyků obsahu, v2.18.1; od 27. 12. 2026 už ne dětská appka (Play 13+)

Rozdíl mezi plánem a skutečným stavem k **31. 12. 2026**, ověřeno proti hlavní větvi repa. Co z repa ověřit nejde, je označené „neověřeno“.

## Stav

- Stav: aktivní
- Poslední commit 2026-12-27
- Sdílené balíčky: telemetrie, žádost o hodnocení; chybí Ol1n Pass

## Zbývá

- [ ] Vydání do obchodů: Apple dotazníky a odeslání k recenzi, Google tag `com.ab.SwypeKids` + produkce (`docs/STORE.md` §4)
- [ ] Rodilí mluvčí zkontrolují texty a titulky (de/es/fr/it/pt/uk/ru/vi) a věty všech jazyků: `human` je všude `pending` (`docs/STORE.md` §4, `docs/PLAN_VETY_KVALITA.md` fáze 4, `review/STATUS.md`)
- [ ] Playtest 5 dětí × 15 min na verzi pro obchod; japonský listing až po něm (`docs/PLAYTEST.md`, `docs/STORE.md`)
- [ ] Po 14 dnech od vydání analytika podle storefrontů (`docs/STORE.md`; neověřeno, zda už proběhla)
- [ ] Monetizace: fáze 1 (entitlementy) hotová a vypnutá, placený obsah od konce Ostrova písmenek zatím nezapnut (`docs/MONETIZATION.md` §7–8, `StoreConfig.enabled = false`)
- [ ] Roadmapa v2.2 → v4.0 (`docs/ROADMAP.md`) je psaná k v2.1.2 a je zastaralá; hotové jsou zvuk, postavičky, svět zvířátka a profily, zbytek je třeba přeměřit (neověřeno). Další typy kol (`missingLetter`, `pictureOnly`, `reviewMix`), diakritika, statistiky pro rodiče jsou v README TODO (`README.md` „Rozšíření“)

## Hotovo

- [x] 1. 1. 2027: robot „jezdec“ projede při každém `flutter test` všechny lekce všech jazyků (`test/lesson_robot_test.dart`); slova se zdvojeným písmenem (MAPPA, BALL) jdou dokončit jedním přejetím; dlouhá slova se vejdou na kartu

## Údržba

Po milníku odškrtni hotové, doplň nové a oprav datum. Podrobnosti patří do plánů, tady je jen výtah.
