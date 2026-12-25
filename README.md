# Missiora

## Overview

Missiora is a Flutter app for people who carry out missions in the field: delivery drivers, warehouse order pickers and hotel teams. Dispatcher AI assigns the missions. The worker receives them, accepts, starts, scans, proves the work and completes it, with or without a network.

Every action is saved in an encrypted database on the phone first, then sent to the server. The screens never wait for the network.

> **Current state.** No Dispatcher AI contract was available when this version was built. The app speaks a [proposed contract](docs/api/contract.ts) and, when no server address is configured, runs on a built-in mock with invented missions. Everything mocked is labelled as such in the app and in the code.

| Area | State |
| --- | --- |
| Android | Release build runs; checked on an Android 15 emulator |
| iOS | Project configured, not compiled yet (needs macOS and Xcode) |
| REST and WebSocket client | Tested against the mock HTTP server over real sockets, not against the real backend |
| Push notifications | Code in place, not tested: needs a Firebase project |

## Project Objectives

- Lose no action, whatever happens to the network, the app or the phone's memory.
- Send each action once from the worker's point of view, even when an answer gets lost.
- Never overwrite silently: when the dispatcher and the worker disagree, the worker sees both versions and decides.
- Stay readable in full sun and usable with one thumb.
- Record a position only during a mission, and only with consent.
- Work equally well in French, English and Arabic.

## Features

| Feature | What it does |
| --- | --- |
| **Sign-in** | JWT access and refresh tokens, automatic renewal, secure storage |
| **Roles** | Drivers get a map, order pickers a picking list, hotel teams a room board |
| **Missions** | List, history and details; four priorities; accept, start, complete, report a problem |
| **Real time** | New, changed, reassigned and cancelled missions over WebSocket, with a notice in the app; duplicates are discarded by version |
| **Offline work** | Encrypted queue, automatic retries, idempotent requests, visible count of unsent actions |
| **Conflicts** | Side-by-side choice between the worker's action and the dispatcher's version |
| **Map** | Missions and current position on OpenStreetMap; directions open in the phone's map app |
| **Tracking** | Only during active missions, after an explicit choice that can be changed at any time |
| **Scanning** | QR codes checked on the phone, even offline, with manual entry as a fallback |
| **Proof** | Photo, signature, name, time and GPS position, queued and sent later if needed |
| **Colours** | Six palettes, custom colours, light, dark or system mode, applied to every screen |
| **Languages** | French, English and Arabic, with a full right-to-left layout |

## Technologies Used

| Purpose | Technology |
| --- | --- |
| App | Flutter 3.27, Dart 3.6 |
| State and navigation | Riverpod, go_router |
| Local database | SQLite with Drift, encrypted with SQLCipher |
| Secure storage | flutter_secure_storage (Android Keystore, iOS Keychain) |
| Network | Dio (REST), web_socket_channel (real time), connectivity_plus |
| Push | Firebase Cloud Messaging, flutter_local_notifications |
| Map and position | flutter_map with OpenStreetMap, geolocator |
| Camera | mobile_scanner (QR), image_picker (photo) |
| Tests | flutter_test, integration_test |

## UI/UX Design

The visual identity comes from the luggage label: a tag with cut corners and an eyelet. Missions, buttons, map markers and the scanner window all take its shape, and it gets stamped when a mission is done.

<img src="docs/design/app-icon.png" width="700" alt="The app icon at several sizes: an M cut out of a label with an eyelet">

- **App icon.** An M cut out of a label. The eyelet above it makes a person with raised arms.
- **Icons.** 73 icons drawn for the app on one 24 × 24 grid, with one stroke width and 45° corners, delivered as a font. An outline means work left; a solid shape means finished or needing attention.

- **Type.** Readex Pro covers Latin and Arabic in one family. B612 Mono, drawn for aircraft cockpits, is used for codes.
- **Colour.** Solid surfaces, no gradients. Any colour the worker picks is adjusted until its text reaches a contrast of 7:1. Priorities and states always pair the colour with a shape or a label.
- **One main action.** Each mission screen shows one large button at the bottom: the next step. Touch targets are sized for thumbs and gloves.
- **States.** Loading, empty, error and offline states are designed screens, not leftovers.
- **Motion.** Short, and removed when the phone asks for reduced motion.

<img src="docs/design/icons.png" width="700" alt="The icon family of the app, with names">

| Palette | Main | Accent |
| --- | --- | --- |
| Petrol (default) | Deep teal | Yellow |
| Cobalt | Blue | Orange |
| Plum | Purple | Pink |
| Brick | Red-brown | Sand |
| Forest | Green | Lime |
| Graphite | Dark grey | Cyan |

## Project Architecture

Code is grouped by feature. Inside a feature, `domain` holds the rules, `data` the storage and network, `presentation` the screens. Small features only have the layers they need.

```mermaid
flowchart LR
  UI[Screens] -->|act| Store[Mission store]
  Store -->|one transaction| DB[(Encrypted database<br/>missions + outbox)]
  DB -->|watch| UI
  Engine[Sync engine] -->|read the outbox| DB
  Engine -->|idempotent requests| API[Dispatcher API]
  API -->|changes since cursor| Engine
  WS[WebSocket] --> Engine
  Push[FCM push] --> Engine
```

**How an action travels**

1. The action and the visible change are written in the same transaction. If one is saved, both are.
2. The sync engine sends the actions of a mission in order. The action's id is its idempotency key, so a repeated request changes nothing.
3. If there is no network, or the server is busy or unreadable, the action stays queued. Retries start after 2 seconds, slow down to one every 5 minutes, and never stop.
4. What the worker sees is always the server's copy plus the actions still waiting.

**When the versions disagree**

A conflict pauses that mission only. The worker chooses to keep their work, when the server allows it, or to use the dispatcher's version. A dropped action stays in the mission's history.

## Installation

Requirements:

- Flutter 3.27.3 (Dart 3.6.1)
- Android: JDK 17, Android SDK 35; runs on Android 7.0 (API 24) and later
- iOS: macOS with Xcode and CocoaPods; targets iOS 15.5 and later

```bash
cd missiora
flutter pub get
```

The generated database code and translations are included. After changing a table or a translation, run:

```bash
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
```

## Getting Started

### Run with the built-in mock

```bash
flutter run
```

The sign-in screen offers one account per role. The password is `missiora`.

| User name | Role |
| --- | --- |
| `driver` | Delivery driver |
| `picker` | Order picker |
| `hotel` | Hotel team |

The codes to scan are listed in [docs/mock/codes.md](docs/mock/codes.md). The **More** tab has a mock panel to send a new mission, reassign one or cut the network. Airplane mode works too.

### Run against the mock HTTP server

This uses the real REST and WebSocket client.

```bash
dart run tool/mock_server.dart
```

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8787
```

`10.0.2.2` is the computer as seen from the Android emulator. Use `localhost` on the iOS simulator. Commands typed in the server window (`new driver`, `reassign <id>`, `cancel <id>`, `urgent <id>`, `list`) reach the app at once.

### Build

```bash
flutter build apk --release --split-per-abi
```

```bash
flutter build ipa --release
```

### Test

```bash
flutter analyze
```

```bash
flutter test
```

```bash
flutter test integration_test/device_test.dart
```

| Suite | Tests | Covers |
| --- | --- | --- |
| `test/unit/sync_engine_test.dart` | 23 | Offline queue, retries, lost answers, reassignment, conflicts, random bad networks |
| `test/unit/rules_test.dart` | 24 | QR validation, tracking rules, colour contrast, map tiles, configuration |
| `test/unit/network_test.dart` | 14 | REST and WebSocket client against the mock server |
| `test/widget/flows_test.dart` | 20 | Sign-in, reception, reassignment, offline delivery, scan, proof, reduced motion, Arabic, screen sizes |
| `integration_test/device_test.dart` | 1 | On a device: encryption, reopening with unsent work, sync |

## Project Structure

```text
missiora/
├── android/                  Android project
├── ios/                      iOS project
├── assets/fonts/             Readex Pro, B612 Mono (with licences) and the icon font
├── docs/
│   ├── api/contract.ts       Proposed backend contract
│   ├── design/               App icon and icon family
│   ├── mock/codes.md         Codes of the mock missions
│   └── screenshots/
├── lib/
│   ├── app/                  Start-up, routes, providers, signed-in workspace
│   ├── core/                 Database, network, security, theme, shared widgets
│   ├── features/
│   │   ├── auth/             Sign-in and session
│   │   ├── missions/         List, details, role boards, problems
│   │   ├── sync/             Outbox, sync engine, conflicts
│   │   ├── realtime/         WebSocket channel
│   │   ├── notifications/    Push and local notifications
│   │   ├── tracking/         Position and consent
│   │   ├── map/              Map and tile store
│   │   ├── scan/             QR scanning and validation
│   │   ├── proof/            Photo, signature, completion
│   │   └── settings/         Settings and colours
│   ├── l10n/                 English, French and Arabic texts
│   └── mock/                 Mock backend and mock HTTP server
├── test/                     Unit and widget tests
├── integration_test/         On-device test
└── tool/                     Mock server, screen renderer, icon generators
```

## Configuration

Settings are passed at build time with `--dart-define`. All are optional.

| Name | Purpose | When empty |
| --- | --- | --- |
| `API_BASE_URL` | Dispatcher AI address; must use `https` except for local hosts | Built-in mock |
| `TILE_URL` | Map tiles, with `{z}`, `{x}` and `{y}` | OpenStreetMap server |
| `TILE_ATTRIBUTION` | Credit shown on the map | OpenStreetMap credit |
| `TILE_OFFLINE` | `true` only if the provider's terms allow offline storage | Offline map download hidden |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID` | Push notifications; all four are needed | Push off, stated under **More** |

They can be kept in a JSON file outside version control:

```bash
flutter build apk --release --dart-define-from-file=config.json
```

**Backend.** If the real API differs from the proposal, adapt [rest_dispatcher_api.dart](lib/core/network/rest_dispatcher_api.dart). The rest of the app does not know the wire format.

**Offline maps.** The public OpenStreetMap server does not allow downloading areas for offline use, so the app only keeps tiles already viewed, for up to 7 days. Downloading an area needs a provider that permits it.

**Android signing.** Copy `android/key.properties.example` to `android/key.properties` and fill it in. Without that file, release builds are signed with the debug key and cannot be published.

**iOS push.** Add the Push Notifications capability in Xcode and an APNs key in Firebase.

## Screenshots & Preview

Captured from the release build on an Android 15 emulator, with mock data.

| Sign-in | Missions | Offline |
| :---: | :---: | :---: |
| <img src="docs/screenshots/sign-in.png" width="230" alt="Sign-in screen with the three mock roles"> | <img src="docs/screenshots/missions.png" width="230" alt="Mission list with the next mission on a large label"> | <img src="docs/screenshots/offline.png" width="230" alt="Mission list offline with one action to send"> |
| **Mission** | **Map** | **Scan** |
| <img src="docs/screenshots/mission.png" width="230" alt="Mission details with one action to send"> | <img src="docs/screenshots/map.png" width="230" alt="Four missions on a map of Tunis"> | <img src="docs/screenshots/scan.png" width="230" alt="QR scanner showing the emulator's virtual camera"> |
| **Proof** | **Colours** | **Arabic** |
| <img src="docs/screenshots/proof.png" width="230" alt="Proof with a photo taken and a signature"> | <img src="docs/screenshots/colours.png" width="230" alt="Palette and custom colour choices"> | <img src="docs/screenshots/arabic.png" width="230" alt="Mission list in Arabic, right to left"> |

Rendered from the app's own widgets by `flutter test tool/screens_test.dart`:

| Conflict | Hotel team, Arabic, dark |
| :---: | :---: |
| <img src="docs/screenshots/conflict.png" width="230" alt="Choice between the worker's action and the dispatcher's version"> | <img src="docs/screenshots/hotel-arabic-dark.png" width="230" alt="Hotel missions in Arabic with the dark theme"> |

<img src="docs/screenshots/tablet.png" width="700" alt="Missiora on a tablet with a side navigation rail">

## Video Presentation

No video has been recorded for this version.

## Performance & Optimization

- Screens read from the local database and update when it changes, so they never wait for a request.
- Synchronization asks only for what changed since the last cursor.
- Photos are limited to 1600 pixels and compressed before they are stored.
- Positions are recorded by distance and sent in batches, to spare the battery.
- The WebSocket closes in the background, where push takes over.
- Stored map tiles are capped at 95 MB.
- The arm64 release APK is about 31 MB.

## Responsive Design

- Bottom navigation on phones, side rail from 720 logical pixels.
- On tablets, missions and their details use two columns, with a limited width so that lines stay readable.
- Automated tests check the main screens in French and Arabic on a small phone with text at 160 %, on a phone on its side and on a tablet.
- The whole layout mirrors in Arabic, while codes, times and coordinates keep their direction.

## Security

- **Database.** One SQLCipher database per worker, with a random 256-bit key held in secure storage. The app refuses to open a database if SQLCipher is missing.
- **Tokens.** Kept in secure storage, never in preferences or URLs. The WebSocket authenticates in its first message.
- **Transport.** `https` is required; `http` is accepted for local development hosts only. Release builds block cleartext traffic on Android.
- **QR codes.** Expected codes are stored as salted SHA-256 hashes, so the phone can check a code without holding it.
- **Backups.** Android backups are disabled for the app.
- **Position.** Asked once, recorded only during a mission, stopped as soon as it ends.

The mock accounts and their password exist only to try the app. They play no part once `API_BASE_URL` is set.

## Future Improvements

- Connect the real Dispatcher AI API and adjust the contract.
- Compile, sign and test on iOS.
- Configure Firebase and test push on real phones.
- Test the camera, tracking and battery use on real devices in the field.
- Choose a map provider that allows offline areas.
- Have French and Arabic texts reviewed by native-speaking field teams.

## Author

Dhia Eddine Saied - Full Stack Developer and UI/UX Designer

- GitHub: [@dhiasaied](https://github.com/dhiasaied)
- LinkedIn: [saied-dhia](https://www.linkedin.com/in/saied-dhia)
- TikTok: [@devdhia](https://www.tiktok.com/@devdhia)

---

## License

© Dhia Eddine Saied — All Rights Reserved.
