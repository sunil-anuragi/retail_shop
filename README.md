# Retail Billing

Counter app for shops: GST billing with or without a connection, receipts, returns, shifts, products
and stock, purchases, suppliers, customer accounts, expenses and reports. Built with Flutter, GetX and Dio on the Laravel API in `retail-sop`.

## Run

1. Start the backend: `docker compose up -d` in `retail-sop` (http://localhost:8003).
2. Set `BASE_URL` in `.env`. The file is bundled into the app, so never put a secret in it.
3. `flutter pub get`, then `flutter run`.

| Running on | `BASE_URL` |
|---|---|
| Web, desktop, iOS simulator | `http://localhost:8003` |
| Android emulator | `http://10.0.2.2:8003` |
| Phone on USB | `http://localhost:8003`, after `adb reverse tcp:8003 tcp:8003` |
| Phone on the same Wi-Fi | `http://<computer IP>:8003` |

`--dart-define=BASE_URL=https://...` overrides `.env` for one build.

## Languages

English, Hindi and Gujarati. The app starts in the language of the device, and it can be changed on
the login screen or on the More tab. Texts are in `lib/translations`.

## Test

```
flutter analyze
flutter test
```

The tests in `test/live` run against a real server and are skipped by default; the header of
`live_api_test.dart` has the command.

## Before a store release

- Android still uses the id `com.example.retail_shop` and signs releases with the debug key
  (`android/app/build.gradle.kts`).
- Use an `https` server address.

Design, rules and backend changes: [docs/IMPLEMENTATION_PLAN.md](docs/IMPLEMENTATION_PLAN.md).
