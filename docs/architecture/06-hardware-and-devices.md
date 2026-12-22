# 06 · Hardware and devices

## Development machine

- Any Windows, Linux or Mac computer that runs Android Studio and the Android emulator:
  8 GB RAM minimum, 16 GB recommended; about 30 GB free disk for SDKs.
- **No Mac at launch** (ADR 0017). A Mac, or cloud macOS builds, is needed only when
  iOS is added.

## Test phones

| Phone | Why |
|---|---|
| Your own Android phone | Daily testing, seller side |
| One cheap low-end Android (2–3 GB RAM, Android 10 or newer) | Most buyers' reality: weak CPU, mobile data |
| Emulator | Second participant (buyer) while your phone streams as seller |

Test every live change with one phone as seller and another device as buyer, and once
with mobile data instead of Wi-Fi.

The voice command test (P4-10, ADR 0019) uses the low-end Android as the **seller**
phone, with the camera on, and needs at least 5 Tunisian speakers.

## Seller streaming kit (recommended to sellers, not bought by you)

- Their own phone, charged or on a charger.
- A phone tripod or stand.
- Good light (daylight or a cheap ring light).
- Optional clip-on mic for noisy places.
- Stable Wi-Fi or a strong 4G signal; the app warns on weak networks.

## Servers

None to buy. At public launch, one rented EU VPS runs LiveKit (`05-infrastructure.md`).
