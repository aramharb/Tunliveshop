# Souk Live (Tunliveshop)

Live-stream marketplace for Tunisia, Flutter app. UI in Tunisian Arabizi.

- Flutter 3.50.3 stable, Dart 3.14.3
- State: Riverpod 3 (codegen) · Routing: go_router · Live video: LiveKit · Models: freezed

```
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze && flutter test
flutter run
```

Claude Code agents live in `.claude/agents/`: prompt-engineer, architect, flutter-engineer (see `CLAUDE.md` for the workflow).
