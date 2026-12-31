# Anonymous usage statistics

SwypeKids sends a small set of anonymous usage events through
[`ol1n_telemetry`](https://github.com/lioilsources/Ol1nTelemetry) so the
owner can see whether new players read their first word, which units and
lesson types are abandoned, how long sessions last and where players stop.
Decided 27. 12. 2026 (Olin: "nechci dětskou apku, doplň telemetrii"); since
then the app is not a kids app (Play 13+, no App Store Kids category).

This file is the **event dictionary**: the constant `swypeKidsDictionary`
(`lib/services/telemetry_service.dart`) and this document list exactly the
same events and properties, and `test/telemetry_test.dart` fails when they
drift apart.

Adding an event or a property is a change to the privacy policy
(`docs/privacy.html`, `docs/PRIVACY.md`) and to the store privacy answers
(`docs/STORE.md`). Ask the owner first, and change the dictionary at most
once per release.

## Rules

The rules of `ol1n_telemetry` apply unchanged (see its README):

- **No persistent identifier.** No install, device or advertising id. Each
  session gets a random 128-bit id that lives in memory; unsent events in the
  offline queue carry it and are deleted once sent.
- **Cohorts are computed on the device.** Only bands leave it.
- **Only enums, bands and numbers.** No free text, no child names, no words
  or sentences, no profile data, no device model.
- **No key, no network.** Without `TELEMETRY_KEY` and an `https`
  `TELEMETRY_HOST` nothing is recorded or sent, and the switch in the parent
  corner is hidden. Local builds, forks, tests and the desktop builds are
  silent.
- **The app never waits**, **off wipes the queue at once** (parent corner →
  Settings → Anonymous statistics), and **measuring never steers the app**:
  nothing reads anything back.
- The queue lives in the app's own `shared_preferences` under `telemetry_*`
  keys (`PrefsTelemetryStore`).
- `ol1n_liveops` reports through `meter: Telemetry.track` (`core_action`,
  `store_review_link`); it has no own network for statistics.

## Screens

Pushed page routes carry `RouteSettings(name: …)` from `kScreenRoutes`:
`onboarding` (new profile), `game`, `word_sentence`, `unit_complete`, `win`,
`pet`, `parent_gate`, `parent`, `privacy`. The home route is the HomeShell
drawer view (`kViewScreens`): `map`, `sentence` (builder), `collection`
(Zvěřinec), `book` (Má knížka); `onboarding` on the very first start. An
unnamed route is `other`.

## Activation

The first word read correctly on this install (`word_done`).

## Features

| Feature | When |
|---|---|
| `practice` | a practice round started (map "Procvičování" or a pet's wish) |
| `profile_add` | a sibling profile created |
| `left_handed` | left-handed keyboard switched on in the parent corner |
| `dyslexia_font` | OpenDyslexic switched on in the parent corner |
| `time_limit` | a daily time limit chosen in the parent corner |

## No purchases

The store ships switched off (`StoreConfig.enabled = false`), so there is no
`purchase_*` flow and no `locked_tap`; `paywall_view` comes with the shared
LiveOps dictionary and is never sent.

## Common properties

Sent with every event.

| Property | Type | Values |
|---|---|---|
| `app_version` | enum | the app version (`kAppVersion`, equal to `version:` in `pubspec.yaml`) |
| `platform` | enum | `ios`, `android`, `macos`, `windows`, `linux`, `other` |
| `lang` | enum | `cs`, `de`, `en`, `es`, `fr`, `it`, `ja`, `pt`, `ru`, `uk`, `vi`, `zh` |
| `session_band` | enum | `1`, `2`, `3-5`, `6-10`, `11+` |
| `days_band` | enum | `0`, `1`, `2-6`, `7-29`, `30+`, `pre` |
| `first_session` | bool | yes/no |
| `tester` | bool | yes/no |
| `pack` | enum | content pack the child reads (the UI may be in the family language): `cs`, `en`, `de`, `es`, `it`, `fr`, `zh`, `ja`, `pt` |

## Events

### `app_open`

Cold start, or a new session after more than 30 minutes in the background. `day_first` / `week_first` / `month_first` give DAU, WAU and MAU without any id; `install_week` and `day_index` (only with `day_first`) give retention cohorts. `campaign` is not sent by SwypeKids.

| Property | Type | Values |
|---|---|---|
| `start` | enum | `cold`, `resume` |
| `session_band_first` | bool | yes/no |
| `days_band_first` | bool | yes/no |
| `day_first` | bool | yes/no |
| `week_first` | bool | yes/no |
| `month_first` | bool | yes/no |
| `install_week` | int | optional, 0–10000 |
| `day_index` | int | optional, 0–400 |
| `campaign` | campaign | optional, `^[a-z0-9-]{1,24}$` |

### `screen_view`

A screen appeared (see Screens).

| Property | Type | Values |
|---|---|---|
| `screen` | enum | `onboarding`, `game`, `word_sentence`, `unit_complete`, `win`, `pet`, `parent_gate`, `parent`, `privacy`, `map`, `sentence`, `collection`, `book`, `other` |
| `prev` | enum | `onboarding`, `game`, `word_sentence`, `unit_complete`, `win`, `pet`, `parent_gate`, `parent`, `privacy`, `map`, `sentence`, `collection`, `book`, `other`, `none` |

### `screen_leave`

A screen was left: foreground seconds and app events during the stay.

| Property | Type | Values |
|---|---|---|
| `screen` | enum | `onboarding`, `game`, `word_sentence`, `unit_complete`, `win`, `pet`, `parent_gate`, `parent`, `privacy`, `map`, `sentence`, `collection`, `book`, `other` |
| `secs` | int | 0–86400 |
| `actions` | int | 0–100000 |

### `session_pause`

The app went to the background or is closing. Sent at once.

| Property | Type | Values |
|---|---|---|
| `active_secs` | int | 0–86400 |
| `screen` | enum | `onboarding`, `game`, `word_sentence`, `unit_complete`, `win`, `pet`, `parent_gate`, `parent`, `privacy`, `map`, `sentence`, `collection`, `book`, `other`, `none` |
| `screen_secs` | int | 0–86400 |

### `activation`

The first word read correctly on this install. Once per install; `secs` since this session's `app_open`.

| Property | Type | Values |
|---|---|---|
| `secs` | int | 0–86400 |

### `feature_use`

The first use of a feature in a session (see Features).

| Property | Type | Values |
|---|---|---|
| `feature` | enum | `practice`, `profile_add`, `left_handed`, `dyslexia_font`, `time_limit` |

### `feature_snapshot`

After `app_open` of the 3rd, 6th and 11th session: which features this install has ever used.

| Property | Type | Values |
|---|---|---|
| `f_practice` | bool | yes/no |
| `f_profile_add` | bool | yes/no |
| `f_left_handed` | bool | yes/no |
| `f_dyslexia_font` | bool | yes/no |
| `f_time_limit` | bool | yes/no |
| `features_used` | int | 0–5 |

### `core_action`

A word read correctly (sent by `ol1n_liveops` with `Ol1nLiveOps.coreAction`, `ReviewService.wordCompleted`). Counts towards the review rules.

| Property | Type | Values |
|---|---|---|
| `action` | enum | `word_completed` |

### `paywall_view`

Part of the shared LiveOps dictionary. SwypeKids ships with the store switched off (`StoreConfig.enabled = false`), so it is never sent.

| Property | Type | Values |
|---|---|---|

### `store_review_link`

"Rate the app" in the parent corner (behind the parent gate) opened the store page. Sent by `ol1n_liveops`.

| Property | Type | Values |
|---|---|---|

### `word_done`

A word (one lesson round) read correctly in the game. `type` is the lesson type, `stars` 3 on the first attempt, 2 on the second, then 1.

| Property | Type | Values |
|---|---|---|
| `type` | enum | `swype`, `listen`, `missingLetter`, `pictureOnly`, `reviewMix`, `letterHunt`, `syllableJoin`, `rhymePick` |
| `stars` | int | 0–3 |

### `unit_start`

GameScreen started: a unit of the lesson map (`mode: unit`, `unit` = its number in the pack, 1 = first) or a practice round (`mode: practice`, from the map or a pet's wish; `unit` 0).

| Property | Type | Values |
|---|---|---|
| `mode` | enum | `unit`, `practice` |
| `unit` | int | 0–99 |

### `unit_end`

GameScreen ended: `ok` when every lesson of the run was played (sticker or end of practice), `cancel` when the screen closed before (back button, time limit), `background` when the app went away mid-run and never came back (parked by the package). `error` exists in every flow and is unused. `words` = words read correctly in this run, `stars` = their stars.

| Property | Type | Values |
|---|---|---|
| `result` | enum | `ok`, `cancel`, `error`, `background` |
| `secs` | int | 0–86400 |
| `mode` | enum | `unit`, `practice` |
| `unit` | int | 0–99 |
| `words` | int | 0–999 |
| `stars` | int | 0–9999 |

## Reading the data

`store-metrics report swypekids` (tester builds excluded).

1. First-session funnel: `app_open` → `unit_start` → `activation` → second
   session (`session_band_first` with band `2`).
2. Hard units: `unit_end` by `unit` and `result` (`cancel` rate, `words`,
   `secs`); lesson types by `word_done.stars`.
3. Where sessions end: the last `session_pause` per session by `screen`.
4. Feature adoption: `feature_snapshot` at the 6th and 11th session.

## Build and checking by hand

| `--dart-define` | Meaning |
|---|---|
| `TELEMETRY_KEY` | the app key at the receiver; empty → nothing is sent |
| `TELEMETRY_HOST` | the receiver, `https`; empty → nothing is sent |
| `TELEMETRY_DEBUG` | `true` prints events to the console instead of sending them |
| `TESTER` | `true` marks the build as a tester build |

The release workflows (`release-ios`, `release-android`) pass the key and
host from the GitHub secrets of the same names; an absent secret makes a
silent build. The key and the receiver address never go into this public
repository.

```bash
flutter run --dart-define=TELEMETRY_DEBUG=true
```
