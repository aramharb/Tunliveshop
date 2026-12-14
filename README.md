# Souk Live (Tunliveshop)

Live-stream marketplace for Tunisia, Flutter app. UI in Tunisian Arabizi.

- Flutter 3.50.3 stable, Dart 3.14.3
- State: Riverpod 3 (codegen) · Routing: go_router · Live video: LiveKit · Models: freezed
- Backend (Milestone 4): Supabase, code in `supabase/`

```
flutter pub get
dart run build_runner build
flutter gen-l10n
flutter analyze && flutter test
flutter run            # mock mode, no keys needed
```

## Modes

| `APP_MODE` | Data | Login |
|---|---|---|
| `mock` (default) | In-memory fake data: 5 sellers, 20 articles, 3 lives | Test buttons: buyer or seller |
| `dev` | Supabase dev + LiveKit (from Milestone 4) | Google + test buttons |
| `prod` | Supabase prod + LiveKit (from Milestone 4) | Google only |

Keys are passed with `--dart-define` and never committed. Until Milestone 4
only `mock` runs.

In mock mode the seller "Boutique Lina" has articles but no live: open Studio,
tap "Live jdid", check an item, then "Ebda el live". Fake buyers send requests
every few seconds, sometimes resending the same one; the queue shows it once.

Claude Code agents live in `.claude/agents/`: prompt-engineer, architect,
flutter-engineer (see `CLAUDE.md` for the workflow).
