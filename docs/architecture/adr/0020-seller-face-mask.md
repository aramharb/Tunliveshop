# ADR 0020: Seller face mask

- Status: accepted (owner's go-ahead to build, 25 Dec 2026); technical method chosen by the team, owner can change it
- Date: 2026-12-25
- Related: ADR 0002 (LiveKit), ADR 0018 (iOS)

## Context

The owner wants the seller to hide only their face in a live, with everything else
visible, built in, like the TikTok clip they sent (a cartoon face on a clothing seller).
A privacy feature that fails must hide too much, never too little.

## Decision (Android)

1. **Where.** A video processor on the local camera track: `LocalVideoTrack.addProcessor`
   (flutter_webrtc 1.7.0), attached through a `TrackProcessor` in `CameraCaptureOptions`
   (livekit_client 2.15). It is on the track before publishing and is put back before a
   restarted track reaches the sender. Viewers and the seller's preview get the same frame.
2. **Find.** MediaPipe Tasks Vision, on the phone. Pose Landmarker lite (5.8 MB) finds up
   to 2 heads; Face Landmarker (3.8 MB) runs on a crop of each head. If it finds no face,
   the mask is fitted to the pose's 11 head points.
3. **Draw.** An original cartoon face on MediaPipe's canonical face model (Apache 2.0),
   drawn by a small Kotlin software renderer into the I420 planes around the head only.
   The mesh is generic: only pose and expression (eyes, mouth) come from the seller,
   never the shape of their face.
4. **Synchronous.** A frame leaves only after its mask is drawn, so the mask is never
   late. On a slow phone the frame rate drops instead.
5. **Head lost.** Under 3 s: the mask holds its last place, enlarged. After that, the
   picture shows as it is and the seller sees a warning (owner, 29 Dec 2026: the mask
   covers only the face, never the whole picture).
6. **Errors:** one failed picture is replaced by the last masked one. After 2 s of
   errors, or if the mask cannot start, the last masked picture (or black) stays and
   sound continues; the seller sees the reason and can try again.
7. **iOS:** the button is hidden until a native part exists.

Our code neither stores nor sends face points; only the masked video leaves the phone.

## Rules the code must keep

- `TrackProcessor.restart()` must never throw. LiveKit 2.15 only logs that error, then
  sends the new track **unmasked** (`LocalTrack.restartTrack`). On failure, disable the
  track inside `restart()`. This path runs on camera switch and on unmute.
- Open every camera through `FaceMaskProcessor.openAlone`. If one is already open,
  flutter_webrtc hands out a second track on it, whose processor never sees a picture:
  the mask would be on and the face visible.
- `onFrame` catches everything and returns the last masked frame or a black one,
  never the original.
- Detection keeps running while no head is found; a head that appears is masked at once.
- **Pin `tasks-vision` to 1.2.3.** The latest, 1.5.0, needs minSdk 28 (raised from 24 in
  1.3.0); the app's is 24. The 1.3.0 notes say the native libraries target API 28, so
  offer the mask on Android 9 (API 28) and newer only, unless older phones pass a test.

## Measured (25 Dec 2026, 175 frames from the owner)

| Method | Found | Median time, desktop CPU |
|---|---|---|
| Face Landmarker alone | face in about 25–30% | 11 ms |
| Pose Landmarker lite | head in 100% | 14.5 ms |
| Face Landmarker on the pose crop | face in 70% | |

These are not phone timings, and one set of frames does not prove 100% elsewhere.

## Alternatives

| Option | Benefits | Drawbacks | Cost (read 25 Dec 2026) |
|---|---|---|---|
| **Cartoon mesh on MediaPipe (chosen)** | Close to the clip; no account; hides face shape | We maintain the renderer; simpler look than TikTok; CPU heat | $0 |
| Solid oval or blur | Simplest, lightest drawing | Not what the owner showed; needs the same detection; a light blur can leave a face recognisable | $0 |
| DeepAR | Ready effects and editor | Vendor account; not tested on our frames; free licence has a watermark | [Free to 10 monthly users, $25/month to 1,000, $100 to 5,000](https://docs.deepar.ai/deepar-sdk/pricing) |
| Banuba | Ready effects; 14-day trial | Vendor account; yearly contract by default; not tested | [Quote only, no public price](https://www.banuba.com/banuba-pricing-face-ar-sdk) |
| Tencent Effect | Ready effects, 3D stickers | Far over budget; not tested | [3D sticker plan $78,000/year](https://www.tencentcloud.com/document/product/1143/45371) |
| Neural face stylisation | Best look; probably what TikTok uses (our inference, not confirmed) | Model to train; heavy on low-end phones; output can keep the seller's likeness | No licence fee; training not estimated |
| Server-side | Light on the phone; one version for Android and iOS | The real face leaves the phone; servers must decode and re-encode every live; added delay | Extra servers, not priced |

Among the paid SDKs, DeepAR is the fallback if our mask fails the pass mark. Paying for
one is the owner's decision.

## Limits (tell the seller)

- No detection is perfect: a face can show for a moment. This is not a guarantee of anonymity.
- Voice, clothes, tattoos, the room and the account name can still identify the seller.
- Side views, hair, a phone or clothes over the face, and poor light make it less exact.
- Hands or products in front of the face are covered by the mask.
- Only 2 people are masked; a third face, a photo or a mirror may stay visible.

## Pass mark (real low-end Android phone, before release)

- [ ] At least 15 fps outgoing at 720p; otherwise the app must lower the capture size.
- [ ] No visible face in a 5-minute test: turning, bending, hands, camera switch, mute
      and unmute, network drop. Check the recording frame by frame.
- [ ] No thermal shutdown in 30 minutes.
