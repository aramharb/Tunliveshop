# 05 · Infrastructure

## Environments

| Environment | Supabase | LiveKit | R2 bucket | Firebase |
|---|---|---|---|---|
| **dev** (building, closed test) | `souklive-dev` (Free) | LiveKit Cloud Build (free) | `souklive-photos-dev` | `souklive` project, Android app `…dev` flavour (optional) |
| **prod** (public launch) | `souklive-prod` (Free → Pro at the limits) | Self-hosted on one EU VPS | `souklive-photos` | same project, prod Android app |

Supabase Free allows 2 active projects, which covers dev and prod. Free projects pause
after 1 week with no activity; the dev project may pause between work sessions and is
resumed from the dashboard.

No separate staging at launch, to keep cost at zero.

## Regions

- Supabase: the EU region closest to Tunisia offered at project creation.
- LiveKit VPS: an EU location (Hetzner Germany/Finland or another EU provider).
- R2: automatic location.
- Open point: INPDP rule on storing personal data in the EU (see `09-open-decisions.md`).

## CI/CD (GitHub Actions, Linux runners)

| Workflow | Trigger | Steps |
|---|---|---|
| `ci.yml` | every push / PR | `flutter pub get` → `build_runner` → `gen-l10n` → `flutter analyze` → `flutter test` |
| `android-build.yml` | tag `v*` | build signed AAB with the upload key from GitHub secrets; attach to the release |
| `supabase-deploy.yml` (later) | push to `main` touching `supabase/` | `supabase db push` + `supabase functions deploy` to prod |

The private repo's included credit is $12/month (about 2,000 Linux minutes). Play Store
upload stays manual at launch.

## Secrets (names only, values never in the repo)

| Secret | Where it lives |
|---|---|
| Supabase URL + anon key | App build config (`--dart-define`), public by design |
| Supabase service-role key | Edge Function secrets only |
| LiveKit API key + secret | Edge Function secrets; LiveKit server config on the VPS |
| R2 access key + secret | Edge Function secrets |
| FCM service account JSON | Edge Function secrets |
| `google-services.json` | Local + GitHub secret (gitignored) |
| Android upload keystore + passwords | Owner's safe storage + GitHub secrets |

## Backups

- Weekly `pg_dump` of prod through a GitHub Action to a private R2 bucket (cost stays in
  the R2 free tier at launch size). Whether Supabase Free includes its own backups was
  not checked, so this job is the safety net.
- Photos in R2 are not duplicated at launch.

## Monitoring

- Crashes: Firebase Crashlytics.
- Backend: Supabase logs and usage page (watch the free-tier limits monthly).
- Live video: LiveKit Cloud dashboard (dev); on the VPS, LiveKit Prometheus metrics
  (port 6789) and a free uptime check on the LiveKit URL.

## Scaling steps (in order, each only when needed)

1. Supabase Free → **Pro** ($25/mo) at 500 MB DB, 5 GB egress, or 200 realtime connections.
2. LiveKit VPS → larger VPS, then a second node + Redis.
3. R2 above 10 GB → pay per GB ($0.0185/GB-month).
4. Search slow → Typesense.
5. iOS → Apple Developer account + macOS builds.
6. Payments → Konnect.

## Voice model file (ADR 0019)

- `vosk-model-small-fr-0.22-onnx-int8.zip`, 31.2 MB, downloaded once by sellers who
  turn voice on. The app checks its SHA-256, which is written in ADR 0019.
- Address set by the build setting `VOICE_MODEL_URL` (public, not a secret). Now: the
  sherpa-onnx GitHub release. From P1-15: our own copy in R2 behind a custom domain,
  because `r2.dev` addresses are for development only.

## Seller web dashboard (P4-08)

- Built from the same Flutter code with `flutter build web --release` and the
  same `--dart-define` values as the phone apps. The output (`build/web`) is
  static files, so any static host can serve it.
- Not hosted yet: the owner picks the host and the address. That address is then
  added to the Google OAuth web client's allowed origins and redirect URLs and to
  Supabase Auth's redirect URLs.
- Browser routes use the default hash addresses (`/#/stock`), so the host needs
  no rewrite rules.
