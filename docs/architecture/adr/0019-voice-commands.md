# ADR 0019: Seller voice commands

- Status: accepted; the build (P4-11) stays closed until the recognition test (P4-10) passes
- Date: 2026-12-22
- Decided by: architect, under the owner's standing OK for the autonomous run
  (owner approved the feature on 22 Dec 2026, scope 18.4)
- Sources read on 22 Dec 2026. "Not verified" means nobody has checked it yet,
  on a phone or on a primary page.

## Decision in short

| Point | Choice |
|---|---|
| Engine | `sherpa_onnx` **2.0.4** (not 2.0.3: Vosk models load only from 2.0.4) |
| French model | `vosk-model-small-fr-0.22`, int8 ONNX export |
| Licence | Engine Apache 2.0, model Apache 2.0: free commercial use |
| Download | One zip of **31,227,798 bytes (31.2 MB)**, from a public GitHub release, checked by SHA-256 |
| Audio | PCM from the LiveKit microphone track, 16 kHz mono; the same track without a room on the test screen |
| Load | One background isolate, one thread; voice turns itself off before the video suffers |
| Recurring cost | None |

The 70 MB announced to the owner matches the Kroko French model (71 MB). It is
**rejected for its licence**, see point 3.

## 1. Engine

| Option | Benefits | Drawbacks | Licence, cost |
|---|---|---|---|
| **`sherpa_onnx` 2.0.4** | One official package for Android and iOS; takes PCM from any source; streaming; loads Vosk, zipformer and other models, so the model can change without changing the engine | Vosk loading is new in 2.0.4 (published about 9 Dec 2026) and has no documented grammar option | [Apache 2.0](https://github.com/k2-fsa/sherpa-onnx/blob/master/LICENSE), free |
| Vosk's own library | Mature; can limit recognition to a word list at runtime | The official `vosk_flutter` is 3 years old and has no iOS; the iOS library is ["available on request"](https://alphacephei.com/vosk/install); the community `vosk_flutter_service` downloads iOS binaries without naming their source | Apache 2.0, free |
| Android `SpeechRecognizer` / Apple Speech | Nothing to download from us | Two engines to maintain. Android's page says it is [likely to send audio to servers and is not meant for continuous recognition](https://developer.android.com/reference/android/speech/SpeechRecognizer). Reported to conflict with WebRTC over the microphone (not verified) | Free |

**Choice: `sherpa_onnx` 2.0.4.** One maintained engine on both platforms that accepts
the audio LiveKit already captures.

## 2. French model

| Option | Download | Benefits | Drawbacks |
|---|---|---|---|
| **`vosk-model-small-fr-0.22` int8** | 31.2 MB | Made for phones ("Android/iOS and RPi"); acoustic model of 3.7 MB; Apache 2.0 | Word error rate on general French is [19 to 27%](https://alphacephei.com/vosk/models); about 300 MB of memory for small models, per the same page |
| `sherpa-onnx-streaming-zipformer-fr-2023-04-14` int8 | about 129 MB for the int8 files | Apache 2.0; [9.6 to 10.9% word error rate](https://huggingface.co/shaojieli/icefall-asr-commonvoice-fr-pruned-transducer-stateless7-streaming-2023-04-02) on Common Voice, the data it was trained on | [A user reported many errors with the int8 version on a 4 GB phone](https://github.com/k2-fsa/sherpa-onnx/issues/3144), which hotwords did not fix; 4 times the download; no `bpe.vocab` in the model repository, which hotwords need |
| `sherpa-onnx-streaming-zipformer-fr-kroko-2025-08-06` | 71 MB | Small streaming model | No clear commercial licence (point 3) |
| Parakeet TDT v3, Canary 180M flash | Not checked | Parakeet was the best for the user of issue 3144 | Not streaming; the same user saw switches to English and dropped sentence ends |

The two error rates come from different tests, so they do not rank the models. Neither
one says how Tunisian speakers do on codes and prices. Only P4-10 answers that.

**Choice: `vosk-model-small-fr-0.22` int8.** It has a clean licence, the smallest
download and the lightest acoustic model, which protects the video.

### Limiting recognition to our words

| Way | Verdict |
|---|---|
| **Strict command parser in Dart** | Chosen for round 1. Works with any model |
| Hotwords in `sherpa_onnx` | Not available here: [transducer models only](https://k2-fsa.github.io/sherpa/onnx/hotwords/index.html) |
| Word list inside the model | Round 2 if the test fails (see "If the test fails") |

Parser rules (pure Dart, tested without a microphone):

- Nothing counts until "code" plus a number, or "suivant" said alone between two
  silences, or "annuler" while a card is showing. All other speech is dropped.
- Order: `code N [prix N dinars [N]] [quantité N]`. Price and quantity may swap.
- Numbers are accepted as words or digits. "15 dinars 500" is 15,500 millimes. After
  "dinars" only 100 to 999 is accepted, because "15 dinars 50" is ambiguous. A price
  without "dinar(s)" is unclear, because sellers may mean millimes.
- An unsaid value stays as it is. A price or quantity without a code is ignored.
  A value that was said but is unclear cancels the whole command: nothing is applied.
- Look-alike words (for example "vin" for "vingt", "cette" for "sept") are corrected
  only inside a command, from one table fixed **before** the counted test.
- A command ends on 0.8 s of silence, or when its text has not changed for 0.8 s while
  the seller keeps talking.

## 3. Licence

| Item | Licence | Source | Commercial use |
|---|---|---|---|
| `sherpa_onnx` | Apache 2.0 | [LICENSE](https://github.com/k2-fsa/sherpa-onnx/blob/master/LICENSE), [pub.dev](https://pub.dev/packages/sherpa_onnx) | Yes, free |
| `vosk-model-small-fr-0.22` | Apache 2.0 | [author's model page](https://alphacephei.com/vosk/models) | Yes, free |
| Its ONNX export | Apache 2.0 | [export's model card](https://huggingface.co/csukuangfj/vosk-models-onnx/blob/main/asr/fr/vosk-model-small-fr-0.22.md) | Yes, free |
| zipformer fr 2023-04-14 | Apache 2.0 | [model card](https://huggingface.co/shaojieli/sherpa-onnx-streaming-zipformer-fr-2023-04-14) | Yes, free |
| Kroko fr 2025-08-06 | Unclear | [Its card](https://huggingface.co/csukuangfj/sherpa-onnx-streaming-zipformer-fr-kroko-2025-08-06) points to [Banafo/Kroko-ASR](https://huggingface.co/Banafo/Kroko-ASR) | **No** |

Why Kroko is out: that page's licence field says "test" and its LICENSE file is empty.
Its [text of 14 Aug 2025](https://huggingface.co/Banafo/Kroko-ASR/blob/c683ee7/README.md),
days after this export, said "Free for non-commercial use" with a paid commercial
licence. Later community models are described as CC-BY-SA, but those are other files
(156 MB each) in Kroko's own format. Its on-device kit is listed
[from 150 USD a month](https://kroko.ai/).

Our duty: ship the Apache 2.0 text and credit both projects on the app's licence page.
This is a reading of the published licences, not legal advice.

## 4. Hosting and download

| Host | Benefits | Drawbacks |
|---|---|---|
| **GitHub release of sherpa-onnx** (now) | Public, no key; GitHub states [no bandwidth limit on release files](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases) | Not ours: the file could move or be removed |
| Our Cloudflare R2 (at P1-15) | Ours; fits the [free tier](https://developers.cloudflare.com/r2/pricing/) (10 GB, free egress) | Needs the owner's keys, and a custom domain because [`r2.dev` is for development only](https://developers.cloudflare.com/r2/buckets/public-buckets/) |
| Hugging Face | Public copy with the same checksum | Bandwidth terms not checked |
| Inside the APK | No download step | Every buyer would carry it; ruled out by the owner's request |

**Choice: the GitHub release now, the same file copied to R2 once P1-15 is done.** The
address is a build setting (`VOICE_MODEL_URL`), so the move needs no code change. The
test therefore needs no R2 key.

- File: `vosk-model-small-fr-0.22-onnx-int8.zip`, 31,227,798 bytes
- Address: https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/vosk-model-small-fr-0.22-onnx-int8.zip
- SHA-256: `dc3d056d9ab90e0a38e713188de7d533c27b1ff6a689d1da1b7d20870e5769e5`
  (same value on GitHub's release data and on Hugging Face)
- Unzipped: about 54 MB (sum of the listed files)

| Step | Rule |
|---|---|
| Start | Only on the seller's tap, with the size shown; warn on mobile data. Never during a live |
| Resume | Write to a `.part` file and ask for the rest with an HTTP `Range` header. If the server answers 200 instead of 206, start again. Range on these hosts is not verified |
| Check | Size and SHA-256 of the zip before unzipping. On a mismatch, delete it and offer a retry; never load it |
| Install | Unzip to a temporary folder, then rename it, so a half-installed model is never seen. Refuse zip entries that point outside the folder |
| Store | App support folder, `voice/vosk-model-small-fr-0.22-int8/`; excluded from phone backups; delete the zip afterwards |
| Space | Ask for 120 MB free before starting |
| Delete | A button in the seller settings; an old version is removed after the new one is installed |

## 5. Audio path

| Option | Benefits | Drawbacks |
|---|---|---|
| **LiveKit track renderer** (`addAudioRenderer`) | One microphone; already exported by `livekit_client` 2.15.0; no native code | Untried on a phone; frames cross the app's main thread |
| Second recorder (`record` package) | Simple | Two recorders on one microphone: the conflict we want to avoid |
| Own native plugin | Audio stays off the main thread | Kotlin and Swift code to maintain |

**Choice: the LiveKit track renderer**, with
`AudioRendererOptions(sampleRate: 16000, channels: 1, format: AudioFormat.Int16)`.

```mermaid
flowchart LR
  MIC[Phone microphone] --> LK[LiveKit microphone track]
  LK --> ROOM[Live room: buyers hear the seller]
  LK -- PCM 16 kHz --> ISO[Voice isolate: sherpa_onnx + Vosk fr]
  ISO -- text --> P[Command parser]
  P --> CARD[Card shown to the seller, 3 s to cancel]
  CARD -- not cancelled --> SRV[Existing seller actions: price, quantity, pin, next]
```

Read in the package source (`livekit_client` 2.15.0, `flutter_webrtc` 1.7.0), so true
of the code but **not verified on a phone**:

| Case | What the code does | What we must do |
|---|---|---|
| Android | Frames come from the recorder itself, before the track's mute switch | Drop frames ourselves whenever the microphone is muted |
| iOS | Frames come after LiveKit's own voice processing | Nothing special; expect slightly different sound from Android, so test both |
| Mute, then unmute | By default mute stops the track and clears its renderers; unmute creates a new track on the same object | Clear the recogniser on mute. After unmute, remove the old renderer and add a new one |
| Track replaced (new input device) | Same as unmute | Listen to `LocalTrackOptionsUpdatedEvent` and add the renderer again |
| Short reconnect | The local track is expected to stay (not verified) | Keep listening, but hold commands until back on air; if no frame for 3 s, add the renderer again |
| Full reconnect | The microphone may be published again (not verified) | On `RoomReconnectedEvent`, compare the track with the one in use and attach again if it differs |
| Failed start | The package only writes a warning | If no frame arrives within 3 s, show voice as unavailable; the live continues |

`addAudioRenderer` binds to the track that exists at that moment. Call it after the
microphone is published, and again after each case above.

**Test screen without LiveKit keys.** `LocalAudioTrack.create()`, then
`addAudioRenderer`, then `start()`, with no room. LiveKit's own pre-connect recorder
(`PreConnectAudioBuffer`) works in the same order, and `DeviceCheckServiceImpl` already
opens a track this way. It needs no key and exercises the live's code path. Whether
frames flow with no room on each phone is not verified. If they do not, the test screen
alone may use the `record` package (7.2.0, BSD-3-Clause), never while a live is on.

**Second input: WAV files.** The recogniser takes a stream of PCM, so the test screen
can also replay a saved WAV. That makes every counted result repeatable.

## 6. Load on the phone

No figure exists for this model on a low-end phone: **not verified**. The engine's
documentation gives a real-time factor of about 0.14 for the small English model on
an unnamed machine. These limits are our targets, to be measured in P4-10 on a low-end
Android while the camera is encoding 720p:

| Measure | Limit |
|---|---|
| Real-time factor (work time / audio time), one thread | 0.5 at most |
| Extra memory | 300 MB at most |
| Camera frame rate with voice on, compared with off | 10% lower at most |
| Extra battery over 30 minutes | Recorded, no limit yet |

How it runs:

- One long-lived isolate owns the recogniser. The main isolate only forwards frames, in
  blocks of 100 ms. `numThreads: 1`, `debug: false` (the package default is `true`).
- Load the model after the video is on air, and free it when the live ends.
- Voice is off by default. The seller turns it on with a button on the live screen.

Voice turns itself off, tells the seller, and leaves the video alone when:

| Signal | Threshold |
|---|---|
| Audio waiting to be recognised | More than 2 s behind |
| `VideoSenderStatsEvent`: `qualityLimitationReason == 'cpu'` | For 10 s in a row |
| `didHaveMemoryPressure` from Flutter | Once |
| Voice isolate crashes | Once |

The seller may turn it back on after 60 s. After a second automatic stop it stays off
for that live. A weak network is not a reason to stop: voice sends no data. The pin,
price and "Elli ba3dou" buttons always work, with or without voice.

## From words to buyers (for P4-11)

1. The card shows the product, price and quantity **on the seller's phone only**.
   Nothing goes to the server or the data channel yet.
2. The seller has 3 seconds to press the button or say "annuler". Then it applies.
   "Suivant" follows the same rule and calls the same action as "Elli ba3dou".
   "Annuler" is read from partial text, so it does not wait for a silence.
3. A new command heard while a card is showing waits its turn; it never replaces it.
4. Price, quantity and pin are applied **in one server transaction**, so buyers never
   see the product pinned with the old price. It reuses the checks of `pin_item`.
5. Quantity means units left now. Units already reserved are not touched.
6. An unknown code, or a product in an auction or a flash sale, changes nothing and
   tells the seller why.
7. No audio is stored or sent during a live. Logs hold no recognised text.

Voice works on Android and iOS only. The web dashboard (P4-08) must build without it,
through a conditional import.

## The recognition test (P4-10)

**Pass mark**

| Measure | Pass |
|---|---|
| Speakers and phrases | At least 5 Tunisian speakers, 20 phrases each |
| Fully correct | At least 90% |
| Wrong code, price or quantity | At most 2% |
| Delay from the end of the phrase to the card, on the low-end phone | 1.5 s or less for 9 phrases out of 10 |
| Load | The limits of point 6 |

**Method**

1. Fix the look-alike table and parser with other recordings, then freeze them. The
   counted speakers must not be used for tuning.
2. Each speaker reads the same kind of list: 12 full commands (code, price, quantity),
   3 with one value left out, 3 "suivant", 2 "annuler". Codes run from 1 to 3 digits.
   At least 4 prices have millimes. Quantities vary from 1 to 50.
3. Each speaker records the list twice: once in a quiet room, once with live noise
   (music and people talking). Phone at arm's length on a stand, as in a live.
4. The test screen saves each phrase as WAV with its expected result, then runs it
   through the recogniser and parser on the phone.
5. Score each phrase once: **correct** (every value matches and nothing extra),
   **wrong** (a command appears with a wrong code, price or quantity), or **missed**
   (nothing, or a value left out). Correct % and wrong % are shares of all phrases.
6. Quiet and noisy sets are counted apart and **both must pass**. With 100 phrases per
   set, that is at least 90 correct and at most 2 wrong. Show results per speaker too.
7. Also play 10 minutes of normal Tunisian selling talk with no command in it and count
   the false cards. The owner set no limit for this, so report the number to him.
8. Run at least 10 phrases live through the microphone on a low-end Android while the
   camera is on, to check the audio path, delay and load. The iPhone check waits for
   TestFlight (ADR 0018); until then iOS is not verified.

**Voices are personal data.** Ask each speaker first. Keep the files on the phone and
the tester's computer, never in the public repository or CI, and delete them once the
decision is made.

**Results** (filled in by P4-10)

| Set | Phrases | Correct | Wrong | Missed | Delay | Real-time factor | Memory |
|---|---|---|---|---|---|---|---|
| Quiet | | | | | | | |
| Noisy | | | | | | | |

### If the test fails

One more round only, on the **same recordings**, with a limited vocabulary:

1. On a computer, run Vosk's own Python package with the original model and a word list:
   `code`, `prix`, `quantité`, `dinar`, `dinars`, `suivant`, `annuler`, the number words
   and `[unk]` for everything else
   ([Vosk's example](https://github.com/alphacep/vosk-api/blob/master/python/example/test_words.py)).
   This needs no phone work and shows whether a limited vocabulary is enough.
2. If it reaches the pass mark, bring it to the phone by replacing the model's word
   graph (`graph/Gr.fst`) with a small one built from that list, then repeat the phone
   run. Whether `sherpa_onnx` accepts a rebuilt graph is not verified.
3. If either step fails, **stop**. Mark P4-10 `blocked`, leave P4-11 closed and show the
   owner the numbers.

The zipformer 2023-04-14 model is the other possible second round. It is not first
because of its size, its load and the reported errors.

If only the load limits fail, the result is also shown to the owner: no paid or cloud
service is added.

## For the flutter-engineer

| Package | Version | Licence | Use |
|---|---|---|---|
| `sherpa_onnx` | `^2.0.4` | Apache 2.0 | Recognition |
| `path_provider` | `^2.1.7` | BSD-3-Clause | App support folder |
| `archive` | `^4.7.1` | MIT | Unzip to disk; pass `verify: true` and `throwOnError: true` |
| `crypto` | `^3.0.8` | BSD-3-Clause | SHA-256 in chunks |

Already in the project: `livekit_client`, `dio` (download), `permission_handler`,
`share_plus` (export test results).

The recogniser takes the **folder**, not single files:
`OnlineModelConfig(kaldi: KaldiModelConfig(modelDir: <folder>), tokens: '', numThreads: 1, debug: false)`,
after `initBindingsAsync()` in the voice isolate
([official Dart example](https://github.com/k2-fsa/sherpa-onnx/blob/master/dart-api-examples/streaming-asr/bin/vosk.dart)).
Files inside:

- `am/final.int8.onnx`, `am/transition_model.mdl`, `am/model_meta.json`
- `conf/model.conf`, `conf/mfcc.conf`
- `graph/HCLr.fst`, `graph/Gr.fst`, `graph/disambig_tid.int`, `graph/phones/word_boundary.int`
- `ivector/final.ie`, `ivector/final.dubm`, `ivector/final.mat`,
  `ivector/global_cmvn.stats`, `ivector/online_cmvn.conf`, `ivector/splice.conf`
- `test_wavs/fr.wav`: use it as the first smoke test

First three checks, in this order, before building any screen: the model loads and
reads `fr.wav` on Android; the CI iOS build passes with the package; the track gives
frames with no room.

## Not verified

- Recognition of Tunisian speakers, in quiet or in noise.
- That every command word is in the model's vocabulary.
- Speed, memory, battery and heat on any phone.
- Audio frames on a real Android or iPhone, with and without a room, after mute and
  after a reconnect.
- How much the engine adds to the APK and to the iOS app.
- HTTP `Range` on the GitHub download, for resume.
- The iOS and web builds with `sherpa_onnx` 2.0.4.
- Maturity: Vosk support in the engine is about two weeks old.

## Consequences

- No recurring cost and no new account. R2 gains one 31 MB file later.
- The model can be replaced by changing the address, checksum and model settings.
- If P4-10 fails twice, the only work lost is the test screen and the parser.

## Rejected

- Kroko French: no clear free commercial licence.
- Cloud speech: recurring cost, and out of scope (18.4).
- A second microphone recorder during a live: risk to the seller's sound.
- Shipping the model inside the APK.
