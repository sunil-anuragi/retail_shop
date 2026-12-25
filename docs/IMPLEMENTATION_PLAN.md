# Retail billing app: implementation plan

Backend: `retail-sop` (Laravel 12, Passport). Structure reference: `twings-app` (GetX MVVM + Dio).

## Modules and the API behind each

| Module | Folder | API |
|---|---|---|
| Splash, login, session | `screens/splash`, `screens/authentications` | `POST auth/login`, `GET auth/me`, `POST auth/logout` |
| Home | `bottomBar/module/dashboard` | `GET sales?business_date=` |
| Products | `bottomBar/module/product` | `GET products` (search, category, paging) |
| Billing | `bottomBar/module/billing` | `GET products/lookup`, `POST sales` with `Idempotency-Key` |
| Sales and receipts | `bottomBar/module/sales` | `GET sales`, `GET sales/{id}` |
| Customers | `bottomBar/module/customer` | `GET customers`, `POST customers` |
| Day report | `drawer/report` | Totals worked out from `GET sales?business_date=` |
| Offline sync | `drawer/sync` | `POST sync/sales`, `GET sync/status`, `GET health` |
| This counter | `drawer/shop` | `GET sync/reference` |
| Manager PIN | `billing/widget/discount_widget.dart` | `POST approvals/discount` |
| Shifts | `drawer/shift` | `GET, POST shifts`, `POST shifts/{id}/close` |
| Returns and voids (manager) | `bottomBar/module/sales` | `GET, POST sales/{id}/returns`, `POST sales/{id}/void` |
| Expenses (manager) | `drawer/expense` | `GET, POST expenses`, `POST expenses/{id}/cancel` |
| Suppliers (manager) | `drawer/supplier` | `GET, POST suppliers`, `PUT suppliers/{id}` |
| Purchases (manager) | `drawer/purchase` | `GET, POST purchases`, `GET purchases/{id}` |
| Customer and supplier accounts | `drawer/ledger` | `GET {customers, suppliers}/{id}/ledger`, `POST .../payments` |
| Products and stock (manager) | `bottomBar/module/product`, `drawer/stock` | `POST products`, `PUT products/{id}`, `GET products?inactive=1`, `POST stock/adjustments`, `GET stock/movements` |
| Sales and profit (manager) | `drawer/summary` | `GET reports/summary` |
| GST report (manager; files: owner) | `drawer/gst` | `GET gst/summary`, `GET gst/export` |
| Shop settings (owner; manager reads) | `drawer/setting` | `GET, PUT settings` |
| Audit log (owner) | `drawer/audit` | `GET audit`, `GET audit/verify` |

## Known limits

- Sales reports, profit and GST do not take returned items off. Refunds are shown beside them.
- Expenses paid in cash are not taken out of the cash a shift should have.
- No screen lists `sync_conflicts` (offline bills that took stock below zero).
- Purchases cannot be edited or cancelled after saving; the backend has no way to do it.
- The management screens need a connection. Only billing works without one.

## Rules the app follows

- Money is always an `int` in paise; quantity is an `int` in thousandths.
- `util/tax_engine.dart` mirrors `TaxEngineService.php`. The server rejects a sale unless the
  tenders equal its own total exactly, so both must change together.
- Every bill has a `client_txn_id`. It stays the same on retry, so a bill cannot be posted twice.
- With no connection the bill is saved on the device and sent later. Credit bills need a connection
  because only the server knows the customer's balance.

- A temporary server failure (408, 429, 502, 503, 504) keeps an offline bill waiting; only a real
  refusal needs the cashier. Waiting bills are tried every minute and when the app is reopened.
- Everything the management screens save goes through `util/save_controller.dart`. With no answer from
  the server, the same entry sent again carries the same `Idempotency-Key` and is saved once.
- A cashier may bill only at the list price. A bill refused for an old price gets the new prices, and
  the cashier takes payment again.
- Tabs reload after a sale only once they are on screen.

## Backend problems, all fixed on 2026-12-25

Covered by `retail-sop/tests/Feature/BackendFixesTest.php`. Run `php artisan migrate`, and release
the backend and the app together: both changed how the round-off setting is read.

1. `GET sync/status` answered 500.
2. `POST sync/sales` answered 500 when it refused a bill and skipped the rest. Each bill now has its
   own result with an `error`.
3. `POST sync/sales` dropped discounts. The app now sends every saved bill there.
4. The setting text `"false"` counted as true. Saved bills are still accepted when stock is short,
   because the goods are gone; they are listed in `sync_conflicts` as `negative_stock`.
5. `items.*.discount_amount` was ignored. It now also counts towards the discount limit.
6. `client_created_at` was ignored. It is used if at most 30 days old and not in the future.
7. Business days follow `BUSINESS_TIMEZONE` (Asia/Kolkata). Timestamps are still stored in UTC.
8. Every invoice used counter A. Each counter now has its own numbers.
9. A user without access to a shop was added to the first one as a cashier. Now a 403.
10. `POST approvals/discount` exchanges a manager PIN for an `approval_token` for `POST sales`.
11. An exact 5% discount could count as 5.002% and be refused.

## Order of work

1. Core: API service, session, theme, shared widgets
2. Login and app shell
3. Catalogue, tax engine, billing, payment
4. Sales, receipts, print and share
5. Customers, day report, offline sync, shop
6. Unit, widget and live API tests; project skills
7. Manager PIN; shifts, returns and voids; expenses, suppliers, purchases; stock and products;
   accounts, reports, GST, settings, audit log
