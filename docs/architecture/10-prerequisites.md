# 10 · Prerequisites before development

Tick in order. "You" = the owner; "Dev" = whoever writes the code (or the
flutter-engineer agent). No agent creates accounts or accepts terms.

## A. Decisions (you)

- [ ] O-2 Final app name and Android package id | owner: you | needs: nothing | est.: 15 min
- [ ] O-3 Play Console account type (personal or organisation) | owner: you | needs: company papers if organisation | est.: 15 min
- [ ] O-1 Ask about the INPDP rule for EU data storage | owner: you | needs: a lawyer or INPDP contact | est.: days (before public launch only)

## B. Accounts (you)

- [ ] Create a project email you control for all accounts | owner: you | est.: 10 min
- [ ] Supabase account + 2 Free projects `souklive-dev` and `souklive-prod` in the closest EU region | owner: you | est.: 15 min
- [ ] LiveKit Cloud account + project (Build plan) | owner: you | est.: 10 min
- [ ] Firebase project `souklive` (Spark plan) + Android app with the final package id; download `google-services.json` | owner: you | needs: O-2 | est.: 20 min
- [ ] Google sign-in: in the same Google Cloud project create the OAuth web client and the Android client (with the debug and release SHA-1), then enable the Google provider in both Supabase projects | owner: you (Dev can guide) | needs: O-2, upload key | est.: 30 min
- [ ] Cloudflare account + R2 buckets `souklive-photos-dev` and `souklive-photos` + an R2 API token | owner: you | est.: 20 min
- [ ] Google Play Console account (US$25) | owner: you | needs: O-3 | est.: 30 min + Google's verification time

## C. Keys and secrets (you, then hand over safely)

- [ ] Create the Android upload keystore and store it and its passwords in a safe place | owner: you or Dev | est.: 15 min
- [ ] Add GitHub repository secrets: keystore (base64) + passwords, `google-services.json` | owner: you | est.: 15 min
- [ ] Put LiveKit, R2 and FCM keys into Supabase Edge Function secrets (dev project first) | owner: you or Dev | est.: 20 min

## D. Developer machine (Dev)

- [ ] Flutter 3.50.3 stable, Android Studio + Android SDK, an emulator | est.: 1 h
- [ ] Supabase CLI, linked to `souklive-dev` | est.: 15 min
- [ ] Clone the repo; `flutter pub get`, `build_runner`, `flutter gen-l10n`, `flutter analyze`, `flutter test` all pass | est.: 15 min

## E. Repo setup (Dev, first development tasks)

- [ ] Add `supabase/` folder: first migration (tables, RLS) and Edge Function stubs
- [ ] Add CI workflow `ci.yml`
- [ ] Add packages marked *later* in `02-tech-stack.md` as each feature needs them

## F. Devices (you)

- [ ] One cheap low-end Android test phone (Android 10+) | est.: purchase

## G. Voice command test (P4-10, ADR 0019)

- [ ] Find at least 5 Tunisian speakers who agree to be recorded reading 20 French phrases twice | owner: you | needs: the test screen | est.: about 15 min per speaker
- [ ] Run the counted test on a low-end Android and fill in the results table in ADR 0019 | owner: you with Dev | needs: the recordings, the low-end phone (section F) | est.: half a day

## Later, before public launch

- [ ] Copy the voice model file to R2 behind a custom domain and set `VOICE_MODEL_URL` | owner: Dev | needs: P1-15, domain, P4-10 passed | est.: 30 min

- [ ] Domain name + EU VPS, self-host LiveKit (see `03-streaming.md`)
- [ ] Closed test on Google Play with real testers
- [ ] Load test one live with the planned number of viewers
