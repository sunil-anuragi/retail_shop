---
name: retail-app
description: Conventions of the retail_shop Flutter billing app. Use when adding a module or screen, calling a backend endpoint, or changing billing, tax, offline sync or tests in this project.
---

# Retail billing app

Flutter + GetX (MVVM) + Dio, against the Laravel API in `../retail-sop`.
Modules, endpoints and backend changes: `docs/IMPLEMENTATION_PLAN.md`.

## Adding a module

1. Check `../retail-sop/routes/api.php` for the endpoint and the roles it allows; show the tile to those roles only.
2. Add the path to `lib/api/api.dart`.
3. Create `screens/drawer/<name>/{bindings,model,view,viewModel}`, or `screens/bottomBar/module/<name>` for a tab.
4. Register the route in `lib/routes/pages.dart`; link it from `custom_drawer_widget.dart`.
5. Add a fixture captured from the real API, an answer in `test/helper/test_app.dart`, and the route to "every screen fits" in `test/widget/app_test.dart`.

Reuse: `PagedLoader` + `PagedListWidget` for paged lists, `ApiStatusManageWidget` for
loading/error/empty, `CustomWidget` for text, buttons and fields, `AppColors` for colour roles (a gold button only on violet or
ink; violet buttons on light screens), `BrandMark` and `BrandLogo` for the logo,
`AppFontSize` for every text size (`CustomWidget.text` picks the font: Plus Jakarta Sans from `title` up, Inter below),
`TabReload` for tabs that depend on sales, `SaveController` for anything that posts, `FormPageWidget`,
`FormSheet`, `MoneyField` and `QuantityField` for forms, `ListSearch` for searchable lists.
Close a saved form with `closeScreen()`: `Get.back()` only closes a message that is still showing.

## Rules that lose money when broken

- Money is an `int` in paise, quantity an `int` in thousandths. Never a double.
- `util/tax_engine.dart` must equal `TaxEngineService.php` to the paisa. Change both together.
- A bill keeps its `client_txn_id` on every retry. A changed bill gets a new one.
- Wait for `ready` before writing saved bills. Never drop a pending bill without asking the user.
- Only a real refusal sets `PendingSale.error`; no connection and 408/429/502/503/504 keep it waiting.

## Checks

```
flutter analyze
flutter test
```

Use `test`, not `testWidgets`, when no widget is pumped: Dio runs on timers, which never fire in
the fake time of `testWidgets`, so the test hangs.

Live API tests: see the header of `test/live/live_api_test.dart`. `LIVE_WRITE` posts real entries.

## Languages

English, Hindi and Gujarati (`lib/translations/`, `AppLanguage`). The English text is the key.

- `CustomWidget`, form fields, validators and snackbars translate the text they get. Add `.tr` yourself to tooltips and semantics.
- Never put `$values` in a shown text: write `'@count bills'.trParams({'count': '$n'})`.
- Add every new text to both `hindi.dart` and `gujarati.dart`. `translations_test.dart` fails until you do.
- Show dates with `showDate(pattern, date)`. Dates for the server use a plain `DateFormat`.
- The printed and shared bill (`receipt_service.dart`) stays in English: the pdf package cannot join Indic letters.

## Product photos

`ProductPhotos` keeps them on the device only, because the server has no field for them. Show a product with `ProductImageWidget`.

## Navigation and billing

Tabs: Home, Products, New bill, Sales, More (`BottomBarViewModel`). Add other screens to `MenuEntry`, in one of its `groups`; keep `MenuEntry.home` at six or fewer.
A bill has two steps on a phone: products, then `CartPanelWidget` with items, customer, discount and payment together. On a wide screen both are side by side. Nothing may change the bill while `isSaving` is true.
On a phone "New bill" is the raised `NewBillButton` in the notch of `BottomNavWidget`; it stands `NewBillButton.raise` above the bar, so keep buttons at the bottom of a tab clear of it.

## API log

`LoggingDioInterceptor` prints url, payload and response of every call in debug builds. Keys that name a password, PIN or token are printed as `***`; extend `_secret` when an endpoint gets a new kind of secret.

## Date filter and summary cards

Every list and report with dates uses `DateFilterWidget` (`DateRanges.presets`, or `monthPresets` for GST) with a `FigureCardWidget` on top. `GET sales` and `GET expenses` filter by one day only, so for longer ranges `PagedLoader.keep` and `isPast` pick the rows; `GET gst/summary` takes one month, so months are added up in `GstSummary.ofMonths`. The profit graph asks `GET reports/summary` once per bar (`ProfitPeriod.split`).
