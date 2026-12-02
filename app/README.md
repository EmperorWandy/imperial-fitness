# Imperial Fitness app (Flutter)

Android first, works fully offline, English and Nigerian Pidgin.

## What is here so far

- **Log measurements**: walks the user through every reading in
  `docs/assessment/measurement-protocol.md` order, shows the "how to take it"
  text on each step, asks for two readings (and a third when they are more
  than 1 cm apart), saves on the phone with SQLite, then shows the
  indicators from `docs/assessment/indicators.md`.

## Where things live

| Path | What it holds |
| --- | --- |
| `lib/measurements/indicators.dart` | Every formula and cut-off from indicators.md |
| `lib/measurements/readings.dart` | Two/three reading rule and cm/inch conversion |
| `lib/measurements/session.dart` | Which steps to ask, and the saved session |
| `lib/measurements/results.dart` | Works out the results in display order |
| `lib/measurements/log_measurements_screen.dart` | The step-by-step screen |
| `lib/measurements/results_screen.dart` | The results screen |
| `lib/measurements/store.dart` | Saving on the phone (SQLite) |
| `assets/l10n/en.json`, `assets/l10n/pcm.json` | All screen text, English and Pidgin |
| `assets/measurement/measurement_fields.json` | Copy of `docs/assessment/measurement-fields.json` |

To change wording, edit the JSON language files only. If you change
`docs/assessment/measurement-fields.json`, copy it to
`assets/measurement/measurement_fields.json` (a test checks they match).

## Run it

```
flutter pub get
flutter test          # checks formulas, field order, both languages, the full flow
flutter run           # with an Android phone or emulator connected
```
