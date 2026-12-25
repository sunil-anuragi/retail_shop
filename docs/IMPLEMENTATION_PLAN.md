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
| Shop and counter | `drawer/shop` | `GET sync/reference` |

## Not built: the backend has web pages but no API

Suppliers, purchases, stock adjustments, expenses, shifts, sale returns and voids, GST return
export, audit log, editing products or settings, PIN approval for large discounts, customer
ledger balances. Add the endpoints first; each then becomes a new `screens/drawer/<module>`.

## Rules the app follows

- Money is always an `int` in paise; quantity is an `int` in thousandths.
- `util/tax_engine.dart` mirrors `TaxEngineService.php`. The server rejects a sale unless the
  tenders equal its own total exactly, so both must change together.
- Every bill has a `client_txn_id`. It stays the same on retry, so a bill cannot be posted twice.
- With no connection the bill is saved on the device and sent later. Credit bills need a connection
  because only the server knows the customer's balance.

## Backend problems found by calling the API

1. `GET sync/status` always returns 500: `SyncConflict` has no `batch()` relation.
2. `POST sync/sales` returns 500 when any sale is rejected: the `SyncConflict::create` fields do not
   match the table. Sales after the failing one are not processed.
3. `POST sync/sales` drops `discount_percentage` (missing from the validation rules), so discounted
   offline bills are rejected. The app sends those through `POST sales`.
4. `getSetting()` returns strings and the services cast with `(bool)`, so `"false"` counts as true.
   Stock goes negative and round-off stays on whatever the settings say.
5. `items.*.discount_amount` is accepted but ignored; the service reads `line_discount`.
6. `business_date` and `client_created_at` are ignored; bills get the time they reach the server.
7. `config/app.php` fixes the timezone to UTC, so bills before 05:30 IST fall on the previous day.
8. Invoice numbers always use counter A.
9. `EnsureShopContext` adds a user who has no access to the requested shop to the first shop as a
   cashier. This is an access-control hole and should be a 403.
10. `approval_token` is not accepted by `POST sales`, so discounts above the role limit cannot be
    approved through the API.

## Order of work

1. Core: API service, session, theme, shared widgets
2. Login and app shell
3. Catalogue, tax engine, billing, payment
4. Sales, receipts, print and share
5. Customers, day report, offline sync, shop
6. Unit, widget and live API tests; project skills
