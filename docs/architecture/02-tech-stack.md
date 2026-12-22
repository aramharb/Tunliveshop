# 02 · Tech stack (validated 14 Dec 2026)

Package versions are the latest on pub.dev on 14 Dec 2026. Packages marked *later* are
added by the flutter-engineer when the feature that needs them is built.

## Client (Flutter 3.50.3, Dart 3.14.3, Android and iOS, ADR 0018)

| Concern | Choice | Package | In pubspec now |
|---|---|---|---|
| Architecture | Feature-first layered MVVM | — | — |
| State / DI | Riverpod 3 + codegen | flutter_riverpod 3.5.0, riverpod_annotation, riverpod_generator | yes |
| Routing | go_router | go_router 18.2.0 | yes |
| Models | freezed + json_serializable | freezed_annotation, freezed, json_serializable | yes |
| Live video + live events | LiveKit | livekit_client 2.15.0 (official) | yes |
| Backend client | Supabase | supabase_flutter 2.18.5 (official) | *later* |
| Login | Google sign-in → Supabase `signInWithIdToken` | google_sign_in 7.2.0 | *later* |
| Photos | Pick + compress, upload to R2 presigned URL | image_picker 1.2.4, flutter_image_compress 2.5.1, dio | dio yes, others *later* |
| Image display | Cache | cached_network_image | yes |
| Push | FCM | firebase_core 5.2.0, firebase_messaging 17.1.0 | *later* |
| Crashes | Crashlytics | firebase_crashlytics 6.1.0 | *later* |
| Device care | Wakelock, permissions, network state | wakelock_plus, permission_handler, connectivity_plus | yes |
| i18n | gen-l10n, locale `aeb` (Arabizi) with French fallback | flutter_localizations, intl | yes |
| Logging | logger | logger | yes |
| Seller voice commands (ADR 0019) | On-device recognition, `vosk-model-small-fr-0.22` int8 | sherpa_onnx 2.0.4; path_provider 2.1.7, archive 4.7.1 and crypto 3.0.8 for the model download (versions read 22 Dec 2026) | *later* (P4-10) |

`dio` is kept for R2 uploads and any non-Supabase HTTP. Supabase calls go through
`supabase_flutter`, not `dio`.

## Backend

| Concern | Choice |
|---|---|
| Platform | Supabase Free (projects: `souklive-dev`, `souklive-prod`) |
| Database | Postgres with RLS, `pg_trgm`, full-text search (`simple` config) |
| Auth | Supabase Auth, Google provider |
| Server code | Edge Functions (TypeScript, Deno) |
| Files | Cloudflare R2 bucket `souklive-photos` (S3 API, presigned URLs) |
| Push | FCM HTTP v1 from an Edge Function (service account secret) |

## Live video

| Stage | Where LiveKit runs |
|---|---|
| Building + closed test | LiveKit Cloud, Build plan (free) |
| Public launch | Self-hosted LiveKit server (Docker) on one EU VPS with a domain + TLS |

## Tooling

GitHub (private repo), GitHub Actions (Linux runners), Supabase CLI (migrations and
functions as code in `supabase/`), Android Studio + Android SDK, Firebase console.
