# CircuLoop — Flutter UI

A premium mobile UI for the CircuLoop / AgriChain offline-first supply chain app
(batches, QR verification, transport box, market, barter, signed prices, multi-radio relay).

All data is mock (`lib/data.dart`). Nothing here talks to the ledger yet.

## Run it

Requires Flutter 3.27+ (Dart 3.5+).

```bash
# inside your repo, e.g. circuloop/flutter_app/
cp -r <this folder>/lib <this folder>/pubspec.yaml .
flutter create --org com.agrichain --project-name circuloop_ui .   # generates android/ios
flutter pub get
flutter run
```

If you drop this into an existing Flutter project instead, merge the two dependencies
(`google_fonts`, `qr_flutter`) into your `pubspec.yaml` and copy `lib/`.

## Screens

| Screen | File | Highlights |
| --- | --- | --- |
| Shell | `screens/shell.dart` | Floating dark nav bar, centre scan button |
| Home | `screens/home.dart` | Token balance hero + sparkline, quick actions, batch carousel, live activity |
| Market | `screens/market.dart` | Listings / Orders / Prices, crop filters, order progress, signed median price chart |
| Batch detail | `screens/batch_detail.dart` | Animated route, tamper status, chain-of-custody timeline, QR sheet |
| Scan & verify | `screens/scan.dart` | Scanner frame, animated scan line, verification results |
| Transport box | `screens/box.dart` | Pulsing GPS logger, sensor toggles, simulate tamper |
| Barter | `screens/barter.dart` | Swap cards, kg sliders, open offers |
| Relay | `screens/relay.dart` | Live mesh radar, Wi-Fi/BLE/SMS/LoRa toggles, outbox, ledger gateway |
| Profile | `screens/settings.dart` | Actor identity, network, device, about |

Design tokens live in `lib/theme.dart` (forest / lime / cream), shared components in `lib/widgets.dart`.

## Wiring to the real app

- Replace `lib/data.dart` with repositories that read `/v3` feeds and `RelayRuntime`.
- `screens/scan.dart` uses a stand-in camera view. Add `mobile_scanner` and call it from there.
- The Kotlin app in `android/` stays the source of truth for signing, relay and radios until you bridge them
  (platform channels or a Dart port of the v3 codec).
- Fonts are fetched by `google_fonts` at runtime. For a truly offline-first app, bundle Plus Jakarta Sans
  and JetBrains Mono in `assets/` and register them in `pubspec.yaml`.

## Status

Written without a Flutter SDK available, so it has **not** been compiled or run yet.
Run `flutter analyze` first and fix anything it flags.
