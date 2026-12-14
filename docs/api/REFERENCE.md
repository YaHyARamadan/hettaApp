# Hetta API reference

> **Generated** by `tool/db/api_reference.mjs` from the migrations. Do not edit by hand:
> run `npm run docs` in `tool/db` after changing `supabase/migrations`.

101 RPC functions, 32 tables, 5 storage buckets, 4 realtime tables. Read [README.md](README.md) first: base URL, keys, sign-in and examples.

**How to read it**

- **Call**: `POST {SUPABASE_URL}/rest/v1/rpc/<name>` with a JSON body of the named arguments.
- **Who**: `anon` means the publishable key alone is enough; `signed in` needs a user access token.
- **Checks**: role checks found inside the function. A call by the wrong role fails with `not allowed`.
- **App**: ✓ when the Flutter app calls it.

## Contents

- [RPC: Customer and shared](#rpc-customer-and-shared)
- [RPC: Rider](#rpc-rider)
- [RPC: Merchant (store)](#rpc-merchant-store)
- [RPC: Support](#rpc-support)
- [RPC: Admin](#rpc-admin)
- [Tables](#tables)
- [Realtime](#realtime)
- [Storage buckets](#storage-buckets)

## RPC: Customer and shared

| Function | Who | Checks | App |
|---|---|---|---|
| [`accept_request_offer`](#fn-accept-request-offer) | signed in | caller's own data | ✓ |
| [`base_distance_fee`](#fn-base-distance-fee) | anon | - |  |
| [`can_chat`](#fn-can-chat) | anon | caller's own data |  |
| [`cancel_order`](#fn-cancel-order) | signed in | caller's own data | ✓ |
| [`clear_order_history`](#fn-clear-order-history) | signed in | caller's own data | ✓ |
| [`customer_answer_payment`](#fn-customer-answer-payment) | signed in | caller's own data | ✓ |
| [`customer_fee`](#fn-customer-fee) | anon | - |  |
| [`customer_respond_fee`](#fn-customer-respond-fee) | signed in | caller's own data | ✓ |
| [`customer_respond_price`](#fn-customer-respond-price) | signed in | caller's own data | ✓ |
| [`delete_my_account`](#fn-delete-my-account) | signed in | signed in | ✓ |
| [`delivery_parts`](#fn-delivery-parts) | signed in | - |  |
| [`distance_fee`](#fn-distance-fee) | anon | - |  |
| [`egp`](#fn-egp) | anon | - |  |
| [`fee_between`](#fn-fee-between) | anon | - |  |
| [`home_vouchers`](#fn-home-vouchers) | anon | - | ✓ |
| [`is_admin`](#fn-is-admin) | anon | admin / manager |  |
| [`my_account_status`](#fn-my-account-status) | signed in | caller's own data |  |
| [`my_credit`](#fn-my-credit) | signed in | caller's own data | ✓ |
| [`my_role`](#fn-my-role) | anon | caller's own data | ✓ |
| [`open_order_report`](#fn-open-order-report) | signed in | signed in | ✓ |
| [`open_requests`](#fn-open-requests) | signed in | rider | ✓ |
| [`open_support_ticket`](#fn-open-support-ticket) | signed in | support or admin | ✓ |
| [`order_live_map`](#fn-order-live-map) | signed in | admin / manager | ✓ |
| [`place_custom_order`](#fn-place-custom-order) | signed in | signed in | ✓ |
| [`place_order`](#fn-place-order) | signed in | - | ✓ |
| [`place_order_v2`](#fn-place-order-v2) | signed in | - | ✓ |
| [`place_order_v3`](#fn-place-order-v3) | signed in | signed in | ✓ |
| [`place_order_v4`](#fn-place-order-v4) | signed in | caller's own data | ✓ |
| [`promo_info`](#fn-promo-info) | signed in | - | ✓ |
| [`promo_percent`](#fn-promo-percent) | signed in | - |  |
| [`quote_delivery`](#fn-quote-delivery) | signed in | caller's own data | ✓ |
| [`quote_private_delivery`](#fn-quote-private-delivery) | signed in | caller's own data | ✓ |
| [`rate_order`](#fn-rate-order) | signed in | caller's own data | ✓ |
| [`register_device_token`](#fn-register-device-token) | signed in | signed in | ✓ |
| [`road_km`](#fn-road-km) | anon | - |  |
| [`search_fold`](#fn-search-fold) | anon | - |  |
| [`search_products`](#fn-search-products) | anon | - | ✓ |
| [`set_default_address`](#fn-set-default-address) | signed in | caller's own data | ✓ |
| [`set_order_pickup`](#fn-set-order-pickup) | signed in | caller's own data | ✓ |
| [`set_order_status`](#fn-set-order-status) | signed in | caller's own data |  |
| [`staff_orders`](#fn-staff-orders) | signed in | admin / manager, rider | ✓ |
| [`submit_courier_application`](#fn-submit-courier-application) | signed in | customer only, signed in | ✓ |
| [`unregister_device_token`](#fn-unregister-device-token) | signed in | caller's own data | ✓ |

<a id="fn-accept-request-offer"></a>
### `accept_request_offer`

Accepting a price: the request's method wins As in 0025, except that the method comes from the request. The argument stays for older apps, which always sent cash.

```
POST /rest/v1/rpc/accept_request_offer
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `offer_id` | bigint | yes |
| `payment_method_id` | text | no (default 'cash'::text) |
| `payment_reference` | text | no (default NULL::text) |

```json
{"offer_id":0}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0029_order_anything.sql`

<a id="fn-base-distance-fee"></a>
### `base_distance_fee`

The delivery's real value, before any offer.

```
POST /rest/v1/rpc/base_distance_fee
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `km` | double precision | yes |

```json
{"km":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-can-chat"></a>
### `can_chat`

```
POST /rest/v1/rpc/can_chat
returns boolean
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **anon** · Checks: caller's own data · Defined in `supabase/migrations/0012_rider_offers_chat_activity.sql`

<a id="fn-cancel-order"></a>
### `cancel_order`

A customer may cancel their own order until it is on the way.

```
POST /rest/v1/rpc/cancel_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0004_real_operations.sql`

<a id="fn-clear-order-history"></a>
### `clear_order_history`

Lets a customer clear their finished orders (delivered or cancelled). Orders still in progress are never touched. Items go with them (cascade).

```
POST /rest/v1/rpc/clear_order_history
returns integer
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0007_clear_order_history.sql`

<a id="fn-customer-answer-payment"></a>
### `customer_answer_payment`

The customer confirms a payment or says it was not them. "Not me" opens a report that reaches every customer-service account.

```
POST /rest/v1/rpc/customer_answer_payment
returns void
```

| Argument | Type | Required |
|---|---|---|
| `entry_id` | bigint | yes |
| `ok` | boolean | yes |

```json
{"entry_id":0,"ok":false}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0021_rider_wallet.sql`

<a id="fn-customer-fee"></a>
### `customer_fee`

What the customer pays for a base fee, after the admin's offer or surcharge.

```
POST /rest/v1/rpc/customer_fee
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `base_fee` | integer | yes |

```json
{"base_fee":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-customer-respond-fee"></a>
### `customer_respond_fee`

The old fee answer (older app versions) goes through the same path.

```
POST /rest/v1/rpc/customer_respond_fee
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `accept` | boolean | yes |

```json
{"order_id":0,"accept":false}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0020_price_changes.sql`

<a id="fn-customer-respond-price"></a>
### `customer_respond_price`

As in 0020, refusing a price that closed or ran out, and writing the taken step into the chat when the customer accepts a rider's price.

```
POST /rest/v1/rpc/customer_respond_price
returns void
```

| Argument | Type | Required |
|---|---|---|
| `change_id` | bigint | yes |
| `accept` | boolean | yes |

```json
{"change_id":0,"accept":false}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-delete-my-account"></a>
### `delete_my_account`

Same as 0026, plus the line that forgets the application.

```
POST /rest/v1/rpc/delete_my_account
returns void
```

| Argument | Type | Required |
|---|---|---|
| `reason` | text | no (default ''::text) |

```json
{}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0030_courier_applications.sql`

<a id="fn-delivery-parts"></a>
### `delivery_parts`

One place decides the price of a delivery: from the chosen pickup, else the store, else the company's hub, to the address. Without both points the flat fee applies.

```
POST /rest/v1/rpc/delivery_parts
returns TABLE(km double precision, base_fee integer, fee integer)
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |
| `p_lat` | double precision | yes |
| `p_lng` | double precision | yes |
| `address` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000","p_lat":0,"p_lng":0,"address":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-distance-fee"></a>
### `distance_fee`

```
POST /rest/v1/rpc/distance_fee
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `km` | double precision | yes |

```json
{"km":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-egp"></a>
### `egp`

Money as people read it: 2500 piasters -> "25", 1250 -> "12.5".

```
POST /rest/v1/rpc/egp
returns text
```

| Argument | Type | Required |
|---|---|---|
| `piasters` | integer | yes |

```json
{"piasters":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-fee-between"></a>
### `fee_between`

Kept for the request offers trigger of 0023.

```
POST /rest/v1/rpc/fee_between
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `from_lat` | double precision | yes |
| `from_lng` | double precision | yes |
| `to_lat` | double precision | yes |
| `to_lng` | double precision | yes |

```json
{"from_lat":0,"from_lng":0,"to_lat":0,"to_lng":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-home-vouchers"></a>
### `home_vouchers`

```
POST /rest/v1/rpc/home_vouchers
returns TABLE(code text, percent_off integer, kind text, expires_at timestamp with time zone)
```

No arguments: send `{}`.

Who: **anon** · Checks: - · Used by the app · Defined in `supabase/migrations/0027_home_and_places.sql`

<a id="fn-is-admin"></a>
### `is_admin`

Shop management: the main admin and the company's managers.

```
POST /rest/v1/rpc/is_admin
returns boolean
```

No arguments: send `{}`.

Who: **anon** · Checks: admin / manager · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-my-account-status"></a>
### `my_account_status`

```
POST /rest/v1/rpc/my_account_status
returns TABLE(status text, reason text)
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-my-credit"></a>
### `my_credit`

```
POST /rest/v1/rpc/my_credit
returns integer
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-my-role"></a>
### `my_role`

```
POST /rest/v1/rpc/my_role
returns text
```

No arguments: send `{}`.

Who: **anon** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0008_roles.sql`

<a id="fn-open-order-report"></a>
### `open_order_report`

The report

```
POST /rest/v1/rpc/open_order_report
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `body` | text | yes |
| `photo_path` | text | no (default NULL::text) |

```json
{"order_id":0,"body":""}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0036_order_problem_reports.sql`

<a id="fn-open-requests"></a>
### `open_requests`

```
POST /rest/v1/rpc/open_requests
returns TABLE(id bigint, description text, pickup_label text, pickup_lat double precision, pickup_lng double precision, drop_label text, drop_lat double precision, drop_lng double precision, created_at timestamp with time zone, my_offer_piasters integer, offers integer, distance_km double precision, delivery_piasters integer, my_extra_piasters integer, kind text, payment_method text, customer_name text, customer_rating numeric, customer_ratings integer)
```

No arguments: send `{}`.

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-open-support-ticket"></a>
### `open_support_ticket`

A general report names only the customer's own orders

```
POST /rest/v1/rpc/open_support_ticket
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `subject` | text | yes |
| `body` | text | yes |
| `order_id` | bigint | no (default NULL::bigint) |

```json
{"subject":"","body":""}
```

Who: **signed in** · Checks: support or admin · Used by the app · Defined in `supabase/migrations/0036_order_problem_reports.sql`

<a id="fn-order-live-map"></a>
### `order_live_map`

The map of one order: drop-off, optional pickup and the rider's last position (only while they carry it, and only if fresh). For the customer who ordered, the rider carrying it and admins.

```
POST /rest/v1/rpc/order_live_map
returns TABLE(dest_lat double precision, dest_lng double precision, pickup_lat double precision, pickup_lng double precision, pickup_label text, rider_lat double precision, rider_lng double precision, rider_seen_at timestamp with time zone)
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0011_live_maps.sql`

<a id="fn-place-custom-order"></a>
### `place_custom_order`

Placing a private order: as in 0039, with the extra.

```
POST /rest/v1/rpc/place_custom_order
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `description` | text | yes |
| `kind` | text | yes |
| `address_id` | uuid | yes |
| `payment_method_id` | text | yes |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |
| `pickup_label` | text | no (default NULL::text) |

```json
{"description":"","kind":"","address_id":"00000000-0000-0000-0000-000000000000","payment_method_id":""}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0041_private_order_fee.sql`

<a id="fn-place-order"></a>
### `place_order`

```
POST /rest/v1/rpc/place_order
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `items` | jsonb | yes |
| `address_id` | uuid | yes |
| `payment_method_id` | text | yes |
| `promo_code` | text | no (default NULL::text) |

```json
{"items":[],"address_id":"00000000-0000-0000-0000-000000000000","payment_method_id":""}
```

Who: **signed in** · Checks: - · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-place-order-v2"></a>
### `place_order_v2`

The older entry points go through the same pricing.

```
POST /rest/v1/rpc/place_order_v2
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `items` | jsonb | yes |
| `address_id` | uuid | yes |
| `payment_method_id` | text | yes |
| `promo_code` | text | no (default NULL::text) |
| `payment_reference` | text | no (default NULL::text) |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |
| `pickup_label` | text | no (default NULL::text) |

```json
{"items":[],"address_id":"00000000-0000-0000-0000-000000000000","payment_method_id":""}
```

Who: **signed in** · Checks: - · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-place-order-v3"></a>
### `place_order_v3`

Placing an order: the fee comes from the distance

```
POST /rest/v1/rpc/place_order_v3
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `items` | jsonb | yes |
| `address_id` | uuid | yes |
| `payment_method_id` | text | yes |
| `promo_code` | text | no (default NULL::text) |
| `payment_reference` | text | no (default NULL::text) |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |
| `pickup_label` | text | no (default NULL::text) |

```json
{"items":[],"address_id":"00000000-0000-0000-0000-000000000000","payment_method_id":""}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-place-order-v4"></a>
### `place_order_v4`

Placing an order: as in 0026, then each item's note is saved.

```
POST /rest/v1/rpc/place_order_v4
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `items` | jsonb | yes |
| `address_id` | uuid | yes |
| `payment_method_id` | text | yes |
| `promo_code` | text | no (default NULL::text) |
| `payment_reference` | text | no (default NULL::text) |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |
| `pickup_label` | text | no (default NULL::text) |
| `use_credit` | boolean | no (default false) |

```json
{"items":[],"address_id":"00000000-0000-0000-0000-000000000000","payment_method_id":""}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0028_item_notes.sql`

<a id="fn-promo-info"></a>
### `promo_info`

What the cart needs to preview a code: its percent and where it applies.

```
POST /rest/v1/rpc/promo_info
returns jsonb
```

| Argument | Type | Required |
|---|---|---|
| `code` | text | yes |

```json
{"code":""}
```

Who: **signed in** · Checks: - · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-promo-percent"></a>
### `promo_percent`

```
POST /rest/v1/rpc/promo_percent
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `code` | text | yes |

```json
{"code":""}
```

Who: **signed in** · Checks: - · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-quote-delivery"></a>
### `quote_delivery`

The quote checkout shows

```
POST /rest/v1/rpc/quote_delivery
returns TABLE(km double precision, fee_piasters integer, full_fee_piasters integer, is_free boolean, adjust_percent integer)
```

| Argument | Type | Required |
|---|---|---|
| `address_id` | uuid | yes |
| `store_id` | uuid | no (default NULL::uuid) |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |
| `subtotal_piasters` | integer | no (default 0) |

```json
{"address_id":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-quote-private-delivery"></a>
### `quote_private_delivery`

What a private order's delivery costs, before placing it: the same shape as quote_delivery.

```
POST /rest/v1/rpc/quote_private_delivery
returns TABLE(km double precision, fee_piasters integer, full_fee_piasters integer, is_free boolean, adjust_percent integer)
```

| Argument | Type | Required |
|---|---|---|
| `address_id` | uuid | yes |
| `pickup_lat` | double precision | no (default NULL::double precision) |
| `pickup_lng` | double precision | no (default NULL::double precision) |

```json
{"address_id":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0041_private_order_fee.sql`

<a id="fn-rate-order"></a>
### `rate_order`

Lets the owner rate a delivered order, and nothing else.

```
POST /rest/v1/rpc/rate_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `stars` | integer | yes |

```json
{"order_id":0,"stars":0}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0001_init.sql`

<a id="fn-register-device-token"></a>
### `register_device_token`

Registers (or moves) this device's token to the signed-in user.

```
POST /rest/v1/rpc/register_device_token
returns void
```

| Argument | Type | Required |
|---|---|---|
| `token` | text | yes |
| `platform` | text | no (default 'android'::text) |
| `lang` | text | no (default 'ar'::text) |

```json
{"token":""}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0034_push_tokens.sql`

<a id="fn-road-km"></a>
### `road_km`

Distance and fees

```
POST /rest/v1/rpc/road_km
returns double precision
```

| Argument | Type | Required |
|---|---|---|
| `lat1` | double precision | yes |
| `lng1` | double precision | yes |
| `lat2` | double precision | yes |
| `lng2` | double precision | yes |

```json
{"lat1":0,"lng1":0,"lat2":0,"lng2":0}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-search-fold"></a>
### `search_fold`

```
POST /rest/v1/rpc/search_fold
returns text
```

| Argument | Type | Required |
|---|---|---|
| `t` | text | yes |

```json
{"t":""}
```

Who: **anon** · Checks: - · Defined in `supabase/migrations/0024_smart_search.sql`

<a id="fn-search-products"></a>
### `search_products`

```
POST /rest/v1/rpc/search_products
returns TABLE(id text, name text, description text, price_piasters integer, original_price_piasters integer, image_url text, category_id text, rating numeric, store_id uuid, score real)
```

| Argument | Type | Required |
|---|---|---|
| `q` | text | yes |
| `lang` | text | no (default 'ar'::text) |
| `category` | text | no (default NULL::text) |
| `sort_by` | text | no (default 'relevance'::text) |
| `max_rows` | integer | no (default 40) |

```json
{"q":""}
```

Who: **anon** · Checks: - · Used by the app · Defined in `supabase/migrations/0024_smart_search.sql`

<a id="fn-set-default-address"></a>
### `set_default_address`

Addresses: set default and delete ─────────────────

```
POST /rest/v1/rpc/set_default_address
returns void
```

| Argument | Type | Required |
|---|---|---|
| `address_id` | uuid | yes |

```json
{"address_id":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0004_real_operations.sql`

<a id="fn-set-order-pickup"></a>
### `set_order_pickup`

The customer chooses where the order should be bought, before it leaves.

```
POST /rest/v1/rpc/set_order_pickup
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `lat` | double precision | yes |
| `lng` | double precision | yes |
| `label` | text | yes |

```json
{"order_id":0,"lat":0,"lng":0,"label":""}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0011_live_maps.sql`

<a id="fn-set-order-status"></a>
### `set_order_status`

Moving an order along (admin only) ─────────────────

```
POST /rest/v1/rpc/set_order_status
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `new_status` | text | yes |
| `rider_name` | text | no (default NULL::text) |
| `rider_phone` | text | no (default NULL::text) |
| `rider_rating` | numeric | no (default NULL::numeric) |

```json
{"order_id":0,"new_status":""}
```

Who: **signed in** · Checks: caller's own data · Defined in `supabase/migrations/0004_real_operations.sql`

<a id="fn-staff-orders"></a>
### `staff_orders`

```
POST /rest/v1/rpc/staff_orders
returns TABLE(id bigint, status text, created_at timestamp with time zone, total_piasters integer, payment_method text, address_text text, lat double precision, lng double precision, customer_name text, customer_phone text, item_count integer, rider_id uuid, rider_name text, pickup_lat double precision, pickup_lng double precision, pickup_label text, extra_fee_piasters integer, extra_fee_status text, rider_step text, price_pending boolean, items jsonb, subtotal_piasters integer, delivery_fee_piasters integer, distance_km double precision, rider_net_piasters integer, store_name text, store_name_en text, store_image text, kind text, request_text text, customer_rating numeric, customer_ratings integer, price_expires_at timestamp with time zone, is_custom boolean, purchase_piasters integer, receipt_url text)
```

No arguments: send `{}`.

Who: **signed in** · Checks: admin / manager, rider · Used by the app · Defined in `supabase/migrations/0037_private_order_as_order.sql`

<a id="fn-submit-courier-application"></a>
### `submit_courier_application`

Applying

```
POST /rest/v1/rpc/submit_courier_application
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `vehicle` | text | yes |
| `full_name` | text | yes |
| `phone` | text | yes |
| `address` | text | yes |
| `city` | text | yes |
| `age` | integer | yes |
| `is_student` | boolean | yes |
| `id_front` | text | yes |
| `id_back` | text | yes |
| `driving_license` | text | no (default ''::text) |
| `vehicle_license` | text | no (default ''::text) |

```json
{"vehicle":"","full_name":"","phone":"","address":"","city":"","age":0,"is_student":false,"id_front":"","id_back":""}
```

Who: **signed in** · Checks: customer only, signed in · Used by the app · Defined in `supabase/migrations/0030_courier_applications.sql`

<a id="fn-unregister-device-token"></a>
### `unregister_device_token`

Signing out: this device gets no more pushes for the account.

```
POST /rest/v1/rpc/unregister_device_token
returns void
```

| Argument | Type | Required |
|---|---|---|
| `token` | text | yes |

```json
{"token":""}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0034_push_tokens.sql`

## RPC: Rider

| Function | Who | Checks | App |
|---|---|---|---|
| [`rider_cancel_withdrawal`](#fn-rider-cancel-withdrawal) | signed in | caller's own data | ✓ |
| [`rider_claim_order`](#fn-rider-claim-order) | signed in | rider | ✓ |
| [`rider_is_online`](#fn-rider-is-online) | signed in | rider | ✓ |
| [`rider_mark_step`](#fn-rider-mark-step) | signed in | caller's own data | ✓ |
| [`rider_offer_price`](#fn-rider-offer-price) | signed in | rider | ✓ |
| [`rider_rate_customer`](#fn-rider-rate-customer) | signed in | caller's own data | ✓ |
| [`rider_ratings`](#fn-rider-ratings) | signed in | rider | ✓ |
| [`rider_record_payment`](#fn-rider-record-payment) | signed in | - |  |
| [`rider_reject_order`](#fn-rider-reject-order) | signed in | rider | ✓ |
| [`rider_request_reprice`](#fn-rider-request-reprice) | signed in | - |  |
| [`rider_request_withdrawal`](#fn-rider-request-withdrawal) | signed in | admin / manager, rider | ✓ |
| [`rider_set_online`](#fn-rider-set-online) | signed in | rider | ✓ |
| [`rider_set_purchase`](#fn-rider-set-purchase) | signed in | caller's own data | ✓ |
| [`rider_stats`](#fn-rider-stats) | signed in | caller's own data | ✓ |
| [`rider_update_location`](#fn-rider-update-location) | signed in | rider | ✓ |
| [`rider_update_order`](#fn-rider-update-order) | signed in | - | ✓ |
| [`rider_wallet`](#fn-rider-wallet) | signed in | caller's own data | ✓ |
| [`rider_wallet_stats`](#fn-rider-wallet-stats) | signed in | signed in | ✓ |
| [`rider_withdraw_price`](#fn-rider-withdraw-price) | signed in | caller's own data | ✓ |

<a id="fn-rider-cancel-withdrawal"></a>
### `rider_cancel_withdrawal`

```
POST /rest/v1/rpc/rider_cancel_withdrawal
returns void
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0033_rider_wallet_balance.sql`

<a id="fn-rider-claim-order"></a>
### `rider_claim_order`

As in 0025, for online riders only and never their own order.

```
POST /rest/v1/rpc/rider_claim_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `extra_fee_piasters` | integer | no (default 0) |

```json
{"order_id":0}
```

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-is-online"></a>
### `rider_is_online`

```
POST /rest/v1/rpc/rider_is_online
returns boolean
```

No arguments: send `{}`.

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-mark-step"></a>
### `rider_mark_step`

Picked up only with the purchase (as in 0032 otherwise)

```
POST /rest/v1/rpc/rider_mark_step
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `step` | text | yes |
| `photo_url` | text | no (default NULL::text) |

```json
{"order_id":0,"step":""}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0037_private_order_as_order.sql`

<a id="fn-rider-offer-price"></a>
### `rider_offer_price`

The rider takes an open order for its price plus [extra_piasters]. The order is held for them until the customer answers (10 minutes at most).

```
POST /rest/v1/rpc/rider_offer_price
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `extra_piasters` | integer | yes |

```json
{"order_id":0,"extra_piasters":0}
```

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-rate-customer"></a>
### `rider_rate_customer`

```
POST /rest/v1/rpc/rider_rate_customer
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `stars` | integer | yes |

```json
{"order_id":0,"stars":0}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-ratings"></a>
### `rider_ratings`

Every rating the rider got (from customers, on orders) and gave.

```
POST /rest/v1/rpc/rider_ratings
returns TABLE(direction text, order_id bigint, stars integer, other_name text, rated_at timestamp with time zone)
```

No arguments: send `{}`.

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-record-payment"></a>
### `rider_record_payment`

```
POST /rest/v1/rpc/rider_record_payment
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `method` | text | yes |
| `amount_piasters` | integer | yes |
| `reference` | text | no (default ''::text) |

```json
{"order_id":0,"method":"","amount_piasters":0}
```

Who: **signed in** · Checks: - · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-reject-order"></a>
### `rider_reject_order`

```
POST /rest/v1/rpc/rider_reject_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0012_rider_offers_chat_activity.sql`

<a id="fn-rider-request-reprice"></a>
### `rider_request_reprice`

3. The price stays once the order is taken

```
POST /rest/v1/rpc/rider_request_reprice
returns integer
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `lat` | double precision | yes |
| `lng` | double precision | yes |

```json
{"order_id":0,"lat":0,"lng":0}
```

Who: **signed in** · Checks: - · Defined in `supabase/migrations/0032_rider_app.sql`

<a id="fn-rider-request-withdrawal"></a>
### `rider_request_withdrawal`

```
POST /rest/v1/rpc/rider_request_withdrawal
returns bigint
```

| Argument | Type | Required |
|---|---|---|
| `amount_piasters` | integer | yes |

```json
{"amount_piasters":0}
```

Who: **signed in** · Checks: admin / manager, rider · Used by the app · Defined in `supabase/migrations/0033_rider_wallet_balance.sql`

<a id="fn-rider-set-online"></a>
### `rider_set_online`

Going online needs a wallet above the limit.

```
POST /rest/v1/rpc/rider_set_online
returns boolean
```

| Argument | Type | Required |
|---|---|---|
| `online` | boolean | yes |

```json
{"online":false}
```

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0033_rider_wallet_balance.sql`

<a id="fn-rider-set-purchase"></a>
### `rider_set_purchase`

What the items cost, with the receipt

```
POST /rest/v1/rpc/rider_set_purchase
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `amount_piasters` | integer | yes |
| `receipt_url` | text | yes |

```json
{"order_id":0,"amount_piasters":0,"receipt_url":""}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0037_private_order_as_order.sql`

<a id="fn-rider-stats"></a>
### `rider_stats`

The rider's own record: their rating and deliveries.

```
POST /rest/v1/rpc/rider_stats
returns TABLE(average_rating numeric, ratings integer, delivered integer, delivered_today integer)
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-rider-update-location"></a>
### `rider_update_location`

The rider's phone reports where it is while delivering.

```
POST /rest/v1/rpc/rider_update_location
returns void
```

| Argument | Type | Required |
|---|---|---|
| `lat` | double precision | yes |
| `lng` | double precision | yes |

```json
{"lat":0,"lng":0}
```

Who: **signed in** · Checks: rider · Used by the app · Defined in `supabase/migrations/0011_live_maps.sql`

<a id="fn-rider-update-order"></a>
### `rider_update_order`

The old two-step call keeps working for older app versions.

```
POST /rest/v1/rpc/rider_update_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `new_status` | text | yes |

```json
{"order_id":0,"new_status":""}
```

Who: **signed in** · Checks: - · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-rider-wallet"></a>
### `rider_wallet`

As in 0033, with "today" starting at midnight in Cairo.

```
POST /rest/v1/rpc/rider_wallet
returns TABLE(today_collected integer, today_transfers integer, today_earnings integer, today_orders integer, balance_due integer, settled_total integer, balance integer, min_balance integer, blocked boolean, withdrawal_days integer, pending_withdrawal integer, next_withdrawal_at timestamp with time zone)
```

No arguments: send `{}`.

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0042_rider_wallet_stats.sql`

<a id="fn-rider-wallet-stats"></a>
### `rider_wallet_stats`

```
POST /rest/v1/rpc/rider_wallet_stats
returns jsonb
```

| Argument | Type | Required |
|---|---|---|
| `days` | integer | no (default 7) |

```json
{}
```

Who: **signed in** · Checks: signed in · Used by the app · Defined in `supabase/migrations/0042_rider_wallet_stats.sql`

<a id="fn-rider-withdraw-price"></a>
### `rider_withdraw_price`

```
POST /rest/v1/rpc/rider_withdraw_price
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **signed in** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0032_rider_app.sql`

## RPC: Merchant (store)

| Function | Who | Checks | App |
|---|---|---|---|
| [`is_store_member`](#fn-is-store-member) | anon | caller's own data |  |
| [`is_store_owner`](#fn-is-store-owner) | anon | caller's own data |  |
| [`my_stores`](#fn-my-stores) | anon | caller's own data | ✓ |
| [`owner_add_staff`](#fn-owner-add-staff) | signed in | merchant (store member) | ✓ |
| [`owner_remove_staff`](#fn-owner-remove-staff) | signed in | merchant (store member) | ✓ |
| [`store_answer_order`](#fn-store-answer-order) | signed in | merchant (store member) | ✓ |
| [`store_orders`](#fn-store-orders) | signed in | admin / manager, merchant (store member) | ✓ |
| [`store_team`](#fn-store-team) | signed in | admin / manager, merchant (store member) | ✓ |

<a id="fn-is-store-member"></a>
### `is_store_member`

```
POST /rest/v1/rpc/is_store_member
returns boolean
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000"}
```

Who: **anon** · Checks: caller's own data · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-is-store-owner"></a>
### `is_store_owner`

```
POST /rest/v1/rpc/is_store_owner
returns boolean
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000"}
```

Who: **anon** · Checks: caller's own data · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-my-stores"></a>
### `my_stores`

The stores I work at.

```
POST /rest/v1/rpc/my_stores
returns TABLE(id uuid, name_en text, name_ar text, member_role text)
```

No arguments: send `{}`.

Who: **anon** · Checks: caller's own data · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-owner-add-staff"></a>
### `owner_add_staff`

A store owner adds staff to their store.

```
POST /rest/v1/rpc/owner_add_staff
returns uuid
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |
| `email` | text | yes |
| `password` | text | yes |
| `full_name` | text | yes |
| `phone` | text | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000","email":"","password":"","full_name":"","phone":""}
```

Who: **signed in** · Checks: merchant (store member) · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-owner-remove-staff"></a>
### `owner_remove_staff`

```
POST /rest/v1/rpc/owner_remove_staff
returns void
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |
| `member` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000","member":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: merchant (store member) · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-store-answer-order"></a>
### `store_answer_order`

The store accepts (preparing) or rejects (cancelled) a new order.

```
POST /rest/v1/rpc/store_answer_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `accept` | boolean | yes |

```json
{"order_id":0,"accept":false}
```

Who: **signed in** · Checks: merchant (store member) · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-store-orders"></a>
### `store_orders`

Incoming orders of a store, with what to prepare.

```
POST /rest/v1/rpc/store_orders
returns TABLE(id bigint, status text, created_at timestamp with time zone, total_piasters integer, customer_name text, items text, rider_name text)
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: admin / manager, merchant (store member) · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

<a id="fn-store-team"></a>
### `store_team`

```
POST /rest/v1/rpc/store_team
returns TABLE(user_id uuid, email text, full_name text, phone text, member_role text)
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000"}
```

Who: **signed in** · Checks: admin / manager, merchant (store member) · Used by the app · Defined in `supabase/migrations/0014_merchants.sql`

## RPC: Support

| Function | Who | Checks | App |
|---|---|---|---|
| [`is_staff_support`](#fn-is-staff-support) | anon | support or admin |  |
| [`list_tickets`](#fn-list-tickets) | signed in | support or admin | ✓ |
| [`support_give_credit`](#fn-support-give-credit) | signed in | support or admin | ✓ |
| [`support_send_code`](#fn-support-send-code) | signed in | support or admin | ✓ |

<a id="fn-is-staff-support"></a>
### `is_staff_support`

Customer service sees and answers reports; managers too.

```
POST /rest/v1/rpc/is_staff_support
returns boolean
```

No arguments: send `{}`.

Who: **anon** · Checks: support or admin · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-list-tickets"></a>
### `list_tickets`

```
POST /rest/v1/rpc/list_tickets
returns TABLE(id bigint, order_id bigint, subject text, status text, created_at timestamp with time zone, updated_at timestamp with time zone, customer_name text, customer_email text, kind text, rider_id uuid, rider_name text, rider_phone text, claimed_piasters integer, refund_piasters integer, decided boolean, customer_phone text, credit_given integer, code_given text)
```

No arguments: send `{}`.

Who: **signed in** · Checks: support or admin · Used by the app · Defined in `supabase/migrations/0036_order_problem_reports.sql`

<a id="fn-support-give-credit"></a>
### `support_give_credit`

Making it right: Hetta credit

```
POST /rest/v1/rpc/support_give_credit
returns void
```

| Argument | Type | Required |
|---|---|---|
| `ticket_id` | bigint | yes |
| `amount_piasters` | integer | yes |
| `note` | text | no (default ''::text) |

```json
{"ticket_id":0,"amount_piasters":0}
```

Who: **signed in** · Checks: support or admin · Used by the app · Defined in `supabase/migrations/0036_order_problem_reports.sql`

<a id="fn-support-send-code"></a>
### `support_send_code`

```
POST /rest/v1/rpc/support_send_code
returns text
```

| Argument | Type | Required |
|---|---|---|
| `ticket_id` | bigint | yes |
| `percent_off` | integer | yes |

```json
{"ticket_id":0,"percent_off":0}
```

Who: **signed in** · Checks: support or admin · Used by the app · Defined in `supabase/migrations/0036_order_problem_reports.sql`

## RPC: Admin

| Function | Who | Checks | App |
|---|---|---|---|
| [`admin_accounts`](#fn-admin-accounts) | signed in | admin / manager | ✓ |
| [`admin_activity`](#fn-admin-activity) | signed in | super admin (owner) | ✓ |
| [`admin_cancel_order`](#fn-admin-cancel-order) | signed in | admin / manager | ✓ |
| [`admin_courier_applications`](#fn-admin-courier-applications) | signed in | super admin (owner) | ✓ |
| [`admin_create_staff`](#fn-admin-create-staff) | signed in | super admin (owner), support or admin, rider | ✓ |
| [`admin_create_store_owner`](#fn-admin-create-store-owner) | signed in | super admin (owner), merchant (store member) | ✓ |
| [`admin_decide_withdrawal`](#fn-admin-decide-withdrawal) | signed in | admin / manager | ✓ |
| [`admin_delete_account`](#fn-admin-delete-account) | signed in | admin / manager | ✓ |
| [`admin_delivery_stats`](#fn-admin-delivery-stats) | signed in | admin / manager | ✓ |
| [`admin_evidence_report`](#fn-admin-evidence-report) | signed in | support or admin | ✓ |
| [`admin_grant_credit`](#fn-admin-grant-credit) | signed in | admin / manager | ✓ |
| [`admin_ledger`](#fn-admin-ledger) | signed in | admin / manager | ✓ |
| [`admin_order_details`](#fn-admin-order-details) | signed in | super admin (owner), admin / manager, rider | ✓ |
| [`admin_record_settlement`](#fn-admin-record-settlement) | signed in | admin / manager, rider | ✓ |
| [`admin_resolve_report`](#fn-admin-resolve-report) | signed in | admin / manager | ✓ |
| [`admin_review_courier_application`](#fn-admin-review-courier-application) | signed in | super admin (owner), rider | ✓ |
| [`admin_set_account_status`](#fn-admin-set-account-status) | signed in | admin / manager | ✓ |
| [`admin_set_order_status`](#fn-admin-set-order-status) | signed in | admin / manager | ✓ |
| [`admin_set_rider_share`](#fn-admin-set-rider-share) | signed in | admin / manager, rider |  |
| [`admin_set_role`](#fn-admin-set-role) | signed in | super admin (owner), admin / manager, support or admin, rider | ✓ |
| [`admin_team`](#fn-admin-team) | signed in | super admin (owner) | ✓ |
| [`admin_update_pricing`](#fn-admin-update-pricing) | signed in | admin / manager |  |
| [`admin_update_pricing_v2`](#fn-admin-update-pricing-v2) | signed in | admin / manager | ✓ |
| [`admin_update_wallet_settings`](#fn-admin-update-wallet-settings) | signed in | admin / manager | ✓ |
| [`admin_withdrawals`](#fn-admin-withdrawals) | signed in | admin / manager | ✓ |
| [`is_owner_admin`](#fn-is-owner-admin) | anon | - |  |
| [`super_admin_id`](#fn-super-admin-id) | signed in | admin / manager | ✓ |

<a id="fn-admin-accounts"></a>
### `admin_accounts`

Accounts Every account, searched by email, name or phone (accents and case ignored, Arabic letters folded like the product search).

```
POST /rest/v1/rpc/admin_accounts
returns TABLE(id uuid, email text, full_name text, phone text, role text, account_status text, status_reason text, created_at timestamp with time zone, orders integer, credit_piasters integer, reports integer)
```

| Argument | Type | Required |
|---|---|---|
| `q` | text | no (default ''::text) |
| `max_rows` | integer | no (default 100) |

```json
{}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-admin-activity"></a>
### `admin_activity`

```
POST /rest/v1/rpc/admin_activity
returns TABLE(id bigint, order_id bigint, actor_name text, actor_role text, kind text, detail text, created_at timestamp with time zone)
```

No arguments: send `{}`.

Who: **signed in** · Checks: super admin (owner) · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-admin-cancel-order"></a>
### `admin_cancel_order`

4. Cancelling with a reason

```
POST /rest/v1/rpc/admin_cancel_order
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `reason` | text | yes |

```json
{"order_id":0,"reason":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0031_admin_controls.sql`

<a id="fn-admin-courier-applications"></a>
### `admin_courier_applications`

Reviewing: the main admin

```
POST /rest/v1/rpc/admin_courier_applications
returns TABLE(id bigint, user_id uuid, email text, vehicle text, full_name text, phone text, address text, city text, age integer, is_student boolean, id_front text, id_back text, driving_license text, vehicle_license text, status text, reject_reason text, created_at timestamp with time zone, reviewed_at timestamp with time zone)
```

| Argument | Type | Required |
|---|---|---|
| `status_filter` | text | no (default 'pending'::text) |
| `max_rows` | integer | no (default 100) |

```json
{}
```

Who: **signed in** · Checks: super admin (owner) · Used by the app · Defined in `supabase/migrations/0030_courier_applications.sql`

<a id="fn-admin-create-staff"></a>
### `admin_create_staff`

```
POST /rest/v1/rpc/admin_create_staff
returns uuid
```

| Argument | Type | Required |
|---|---|---|
| `email` | text | yes |
| `password` | text | yes |
| `full_name` | text | yes |
| `phone` | text | yes |
| `new_role` | text | no (default 'rider'::text) |

```json
{"email":"","password":"","full_name":"","phone":""}
```

Who: **signed in** · Checks: super admin (owner), support or admin, rider · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-admin-create-store-owner"></a>
### `admin_create_store_owner`

```
POST /rest/v1/rpc/admin_create_store_owner
returns uuid
```

| Argument | Type | Required |
|---|---|---|
| `store` | uuid | yes |
| `email` | text | yes |
| `password` | text | yes |
| `full_name` | text | yes |
| `phone` | text | yes |

```json
{"store":"00000000-0000-0000-0000-000000000000","email":"","password":"","full_name":"","phone":""}
```

Who: **signed in** · Checks: super admin (owner), merchant (store member) · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-admin-decide-withdrawal"></a>
### `admin_decide_withdrawal`

The admin pays the rider, then approves: the money leaves the wallet. Or refuses, with a reason the rider reads.

```
POST /rest/v1/rpc/admin_decide_withdrawal
returns void
```

| Argument | Type | Required |
|---|---|---|
| `request_id` | bigint | yes |
| `approve` | boolean | yes |
| `note` | text | no (default ''::text) |

```json
{"request_id":0,"approve":false}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0033_rider_wallet_balance.sql`

<a id="fn-admin-delete-account"></a>
### `admin_delete_account`

Same as 0026, plus the line that forgets the application.

```
POST /rest/v1/rpc/admin_delete_account
returns void
```

| Argument | Type | Required |
|---|---|---|
| `target` | uuid | yes |
| `reason` | text | yes |

```json
{"target":"00000000-0000-0000-0000-000000000000","reason":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0030_courier_applications.sql`

<a id="fn-admin-delivery-stats"></a>
### `admin_delivery_stats`

Statistics: delivered orders in [from_at, to_at)

```
POST /rest/v1/rpc/admin_delivery_stats
returns TABLE(rider_id uuid, rider_name text, orders integer, items integer, km numeric, goods_piasters bigint, delivery_piasters bigint, discount_piasters bigint, rider_earnings_piasters bigint, app_fees_piasters bigint, company_margin_piasters bigint)
```

| Argument | Type | Required |
|---|---|---|
| `from_at` | timestamp with time zone | yes |
| `to_at` | timestamp with time zone | yes |

```json
{"from_at":"","to_at":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-admin-evidence-report"></a>
### `admin_evidence_report`

Evidence for a police report One plain-text record of a money report for customer service and the admin: who, which order, every payment with its reference, the pickup photo and the order chat with times (Cairo time).

```
POST /rest/v1/rpc/admin_evidence_report
returns text
```

| Argument | Type | Required |
|---|---|---|
| `ticket_id` | bigint | yes |

```json
{"ticket_id":0}
```

Who: **signed in** · Checks: support or admin · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-admin-grant-credit"></a>
### `admin_grant_credit`

Cashback or a correction to a customer's credit, outside a report.

```
POST /rest/v1/rpc/admin_grant_credit
returns void
```

| Argument | Type | Required |
|---|---|---|
| `target` | uuid | yes |
| `amount_piasters` | integer | yes |
| `note` | text | yes |

```json
{"target":"00000000-0000-0000-0000-000000000000","amount_piasters":0,"note":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-admin-ledger"></a>
### `admin_ledger`

The admin's review: every record with what to look at.

```
POST /rest/v1/rpc/admin_ledger
returns TABLE(id bigint, created_at timestamp with time zone, rider_id uuid, rider_name text, order_id bigint, customer_name text, kind text, method text, amount_piasters integer, reference text, status text, order_total_piasters integer, flagged boolean)
```

| Argument | Type | Required |
|---|---|---|
| `flagged_only` | boolean | no (default false) |

```json
{}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0021_rider_wallet.sql`

<a id="fn-admin-order-details"></a>
### `admin_order_details`

3. The order file Managers see everything but the timeline, which names the staff who acted: like the activity log, it is the main admin's (0018).

```
POST /rest/v1/rpc/admin_order_details
returns jsonb
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |

```json
{"order_id":0}
```

Who: **signed in** · Checks: super admin (owner), admin / manager, rider · Used by the app · Defined in `supabase/migrations/0031_admin_controls.sql`

<a id="fn-admin-record-settlement"></a>
### `admin_record_settlement`

The admin records money a rider handed in.

```
POST /rest/v1/rpc/admin_record_settlement
returns void
```

| Argument | Type | Required |
|---|---|---|
| `rider` | uuid | yes |
| `amount_piasters` | integer | yes |
| `note` | text | no (default ''::text) |

```json
{"rider":"00000000-0000-0000-0000-000000000000","amount_piasters":0}
```

Who: **signed in** · Checks: admin / manager, rider · Used by the app · Defined in `supabase/migrations/0021_rider_wallet.sql`

<a id="fn-admin-resolve-report"></a>
### `admin_resolve_report`

The admin's decision on a report. refund_piasters  credit given to the customer (0 for none) charge_rider     the refund becomes a penalty the rider owes rider_action     'none', 'suspend' or 'ban'

```
POST /rest/v1/rpc/admin_resolve_report
returns void
```

| Argument | Type | Required |
|---|---|---|
| `ticket_id` | bigint | yes |
| `refund_piasters` | integer | yes |
| `charge_rider` | boolean | yes |
| `rider_action` | text | yes |
| `note` | text | yes |

```json
{"ticket_id":0,"refund_piasters":0,"charge_rider":false,"rider_action":"","note":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-admin-review-courier-application"></a>
### `admin_review_courier_application`

Approving makes the account a rider (and fills an empty name, phone or city on the profile from the application). It never touches an account that is no longer a customer, so it cannot demote staff.

```
POST /rest/v1/rpc/admin_review_courier_application
returns void
```

| Argument | Type | Required |
|---|---|---|
| `application_id` | bigint | yes |
| `approve` | boolean | yes |
| `reason` | text | no (default ''::text) |

```json
{"application_id":0,"approve":false}
```

Who: **signed in** · Checks: super admin (owner), rider · Used by the app · Defined in `supabase/migrations/0030_courier_applications.sql`

<a id="fn-admin-set-account-status"></a>
### `admin_set_account_status`

```
POST /rest/v1/rpc/admin_set_account_status
returns void
```

| Argument | Type | Required |
|---|---|---|
| `target` | uuid | yes |
| `new_status` | text | yes |
| `reason` | text | yes |

```json
{"target":"00000000-0000-0000-0000-000000000000","new_status":"","reason":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0026_trust_safety.sql`

<a id="fn-admin-set-order-status"></a>
### `admin_set_order_status`

Admin moves an order along (or cancels it).

```
POST /rest/v1/rpc/admin_set_order_status
returns void
```

| Argument | Type | Required |
|---|---|---|
| `order_id` | bigint | yes |
| `new_status` | text | yes |

```json
{"order_id":0,"new_status":""}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0008_roles.sql`

<a id="fn-admin-set-rider-share"></a>
### `admin_set_rider_share`

A rider's own share; null goes back to the default.

```
POST /rest/v1/rpc/admin_set_rider_share
returns void
```

| Argument | Type | Required |
|---|---|---|
| `rider` | uuid | yes |
| `percent` | integer | yes |

```json
{"rider":"00000000-0000-0000-0000-000000000000","percent":0}
```

Who: **signed in** · Checks: admin / manager, rider · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-admin-set-role"></a>
### `admin_set_role`

As in 0018, refusing the super admin up front (with a clear message) and keeping each change in the audit log.

```
POST /rest/v1/rpc/admin_set_role
returns void
```

| Argument | Type | Required |
|---|---|---|
| `email` | text | yes |
| `new_role` | text | yes |

```json
{"email":"","new_role":""}
```

Who: **signed in** · Checks: super admin (owner), admin / manager, support or admin, rider · Used by the app · Defined in `supabase/migrations/0031_admin_controls.sql`

<a id="fn-admin-team"></a>
### `admin_team`

```
POST /rest/v1/rpc/admin_team
returns TABLE(id uuid, email text, full_name text, phone text, role text, active_orders integer, delivered_today integer, delivered_total integer, extra_fees_piasters integer)
```

No arguments: send `{}`.

Who: **signed in** · Checks: super admin (owner) · Used by the app · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-admin-update-pricing"></a>
### `admin_update_pricing`

The admin sets the pricing

```
POST /rest/v1/rpc/admin_update_pricing
returns void
```

| Argument | Type | Required |
|---|---|---|
| `base_piasters` | integer | yes |
| `per_km` | integer | yes |
| `min_fee` | integer | yes |
| `max_fee` | integer | yes |

```json
{"base_piasters":0,"per_km":0,"min_fee":0,"max_fee":0}
```

Who: **signed in** · Checks: admin / manager · Defined in `supabase/migrations/0023_distance_pricing_pickup_photo.sql`

<a id="fn-admin-update-pricing-v2"></a>
### `admin_update_pricing_v2`

The admin's controls

```
POST /rest/v1/rpc/admin_update_pricing_v2
returns void
```

| Argument | Type | Required |
|---|---|---|
| `base_piasters` | integer | yes |
| `per_km` | integer | yes |
| `min_fee` | integer | yes |
| `max_fee` | integer | yes |
| `road_factor` | numeric | yes |
| `adjust_percent` | integer | yes |
| `rider_share` | integer | yes |
| `app_fee` | numeric | yes |

```json
{"base_piasters":0,"per_km":0,"min_fee":0,"max_fee":0,"road_factor":0,"adjust_percent":0,"rider_share":0,"app_fee":0}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0025_commission_quotes_rider_preview.sql`

<a id="fn-admin-update-wallet-settings"></a>
### `admin_update_wallet_settings`

```
POST /rest/v1/rpc/admin_update_wallet_settings
returns void
```

| Argument | Type | Required |
|---|---|---|
| `min_balance_piasters` | integer | yes |
| `withdrawal_days` | integer | yes |

```json
{"min_balance_piasters":0,"withdrawal_days":0}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0031_admin_controls.sql`

<a id="fn-admin-withdrawals"></a>
### `admin_withdrawals`

```
POST /rest/v1/rpc/admin_withdrawals
returns TABLE(id bigint, rider_id uuid, rider_name text, rider_phone text, amount_piasters integer, status text, note text, created_at timestamp with time zone, decided_at timestamp with time zone, balance integer)
```

| Argument | Type | Required |
|---|---|---|
| `pending_only` | boolean | no (default true) |

```json
{}
```

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0033_rider_wallet_balance.sql`

<a id="fn-is-owner-admin"></a>
### `is_owner_admin`

The main admin only.

```
POST /rest/v1/rpc/is_owner_admin
returns boolean
```

No arguments: send `{}`.

Who: **anon** · Checks: - · Defined in `supabase/migrations/0018_rider_steps_roles_support.sql`

<a id="fn-super-admin-id"></a>
### `super_admin_id`

Who the super admin is, for the admin screens.

```
POST /rest/v1/rpc/super_admin_id
returns uuid
```

No arguments: send `{}`.

Who: **signed in** · Checks: admin / manager · Used by the app · Defined in `supabase/migrations/0031_admin_controls.sql`

## Tables

Read with `GET /rest/v1/<table>?select=*`, write with `POST`/`PATCH`/`DELETE`. 
Row Level Security (RLS) decides which rows each caller sees: the policies are listed per table. 
Prices are in **piasters** (100 piasters = 1 EGP).

### `addresses`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | uuid |  | gen_random_uuid() |
| `user_id` | uuid |  | auth.uid() |
| `type` | text |  | 'other'::text |
| `label` | text |  |  |
| `street` | text |  |  |
| `city` | text |  |  |
| `is_default` | boolean |  | false |
| `created_at` | timestamp with time zone |  | now() |
| `lat` | double precision | yes |  |
| `lng` | double precision | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| own addresses | ALL | {authenticated} | `(user_id = auth.uid())` |

### `admin_audit`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `actor_id` | uuid | yes | auth.uid() |
| `action` | text |  |  |
| `target_user` | uuid | yes |  |
| `details` | jsonb |  | '{}'::jsonb |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin reads audit | SELECT | {authenticated} | `is_admin()` |

### `app_settings`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | boolean |  | true |
| `delivery_fee_piasters` | integer |  | 2000 |
| `free_delivery_from_piasters` | integer |  | 30000 |
| `eta_minutes` | integer |  | 30 |
| `support_phone` | text |  | ''::text |
| `support_email` | text |  | ''::text |
| `support_whatsapp` | text |  | ''::text |
| `base_delivery_fee_piasters` | integer |  | 1000 |
| `per_km_piasters` | integer |  | 500 |
| `min_delivery_fee_piasters` | integer |  | 1500 |
| `max_delivery_fee_piasters` | integer |  | 6000 |
| `road_factor` | numeric |  | 1.30 |
| `delivery_adjust_percent` | integer |  | 0 |
| `rider_share_percent` | integer |  | 80 |
| `app_fee_percent` | numeric |  | 1 |
| `hub_lat` | double precision | yes |  |
| `hub_lng` | double precision | yes |  |
| `rider_min_balance_piasters` | integer |  | '-10000'::integer |
| `withdrawal_days` | integer |  | 7 |
| `push_url` | text | yes |  |
| `private_extra_percent` | integer |  | 30 |
| `private_extra_min_piasters` | integer |  | 1000 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| settings are public | SELECT | {public} | `true` |

### `categories`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | text |  |  |
| `name_en` | text |  |  |
| `name_ar` | text |  |  |
| `image_url` | text |  | ''::text |
| `sort` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin writes categories | ALL | {authenticated} | `is_admin()` |
| catalog is public | SELECT | {public} | `true` |

### `courier_applications`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid |  | auth.uid() |
| `vehicle` | text |  |  |
| `full_name` | text |  |  |
| `phone` | text |  |  |
| `address` | text |  |  |
| `city` | text |  |  |
| `age` | integer |  |  |
| `is_student` | boolean |  | false |
| `id_front` | text |  |  |
| `id_back` | text |  |  |
| `driving_license` | text |  | ''::text |
| `vehicle_license` | text |  | ''::text |
| `status` | text |  | 'pending'::text |
| `reject_reason` | text |  | ''::text |
| `reviewed_by` | uuid | yes |  |
| `reviewed_at` | timestamp with time zone | yes |  |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| own application or the main admin | SELECT | {authenticated} | `((user_id = auth.uid()) OR is_owner_admin())` |

### `custom_requests`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid |  | auth.uid() |
| `description` | text |  |  |
| `place_id` | uuid | yes |  |
| `pickup_label` | text |  | ''::text |
| `pickup_lat` | double precision |  |  |
| `pickup_lng` | double precision |  |  |
| `address_id` | uuid | yes |  |
| `status` | text |  | 'open'::text |
| `order_id` | bigint | yes |  |
| `created_at` | timestamp with time zone |  | now() |
| `kind` | text |  | 'other'::text |
| `payment_method` | text |  | 'cash'::text |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| customers cancel requests | UPDATE | {authenticated} | `((user_id = auth.uid()) AND (status = 'open'::text))` |
| customers post requests | INSERT | {authenticated} | `(user_id = auth.uid())` |
| own requests | SELECT | {authenticated} | `((user_id = auth.uid()) OR is_admin() OR ((my_role() = 'rider'::text) AND (status = 'open'::text)))` |

### `customer_credits`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid |  |  |
| `amount_piasters` | integer |  |  |
| `kind` | text |  |  |
| `ticket_id` | bigint | yes |  |
| `order_id` | bigint | yes |  |
| `note` | text |  | ''::text |
| `created_by` | uuid | yes | auth.uid() |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| own credit or staff | SELECT | {authenticated} | `((user_id = auth.uid()) OR is_staff_support())` |

### `customer_ratings`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `order_id` | bigint |  |  |
| `customer_id` | uuid |  |  |
| `rider_id` | uuid |  |  |
| `stars` | integer |  |  |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| ratings seen by their rider | SELECT | {authenticated} | `((rider_id = auth.uid()) OR is_admin())` |

### `device_tokens`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `token` | text |  |  |
| `user_id` | uuid |  |  |
| `platform` | text |  | 'android'::text |
| `lang` | text |  | 'ar'::text |
| `updated_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| device_tokens own | SELECT | {authenticated} | `(user_id = auth.uid())` |

### `favorites`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `user_id` | uuid |  | auth.uid() |
| `product_id` | text |  |  |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| own favorites | ALL | {authenticated} | `(user_id = auth.uid())` |

### `notifications`

RLS: on · Realtime: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid | yes |  |
| `type` | text |  |  |
| `title_en` | text |  |  |
| `title_ar` | text |  |  |
| `body_en` | text |  | ''::text |
| `body_ar` | text |  | ''::text |
| `created_at` | timestamp with time zone |  | now() |
| `order_id` | bigint | yes |  |
| `pushed_at` | timestamp with time zone | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| read own and broadcast notifications | SELECT | {authenticated} | `((user_id IS NULL) OR (user_id = auth.uid()))` |

### `offers`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | text |  |  |
| `title_en` | text |  |  |
| `title_ar` | text |  |  |
| `subtitle_en` | text |  | ''::text |
| `subtitle_ar` | text |  | ''::text |
| `image_url` | text |  | ''::text |
| `active` | boolean |  | true |
| `sort` | integer |  | 0 |
| `store_id` | uuid | yes |  |
| `featured` | boolean |  | false |
| `theme` | text |  | 'yellow'::text |
| `priority` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| active offers are public | SELECT | {public} | `active` |
| admin reads all offers | SELECT | {authenticated} | `is_admin()` |
| admin writes offers | ALL | {authenticated} | `is_admin()` |
| store members read their offers | SELECT | {authenticated} | `((store_id IS NOT NULL) AND is_store_member(store_id))` |
| store members write offers | ALL | {authenticated} | `((store_id IS NOT NULL) AND is_store_member(store_id))` |

### `order_events`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `order_id` | bigint |  |  |
| `actor_id` | uuid | yes |  |
| `kind` | text |  |  |
| `detail` | text |  | ''::text |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin reads events | SELECT | {authenticated} | `is_owner_admin()` |

### `order_items`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `order_id` | bigint |  |  |
| `product_id` | text | yes |  |
| `name` | text |  |  |
| `image_url` | text |  | ''::text |
| `size_name` | text |  | ''::text |
| `add_on_names` | text |  | ''::text |
| `quantity` | integer |  |  |
| `unit_price_piasters` | integer |  |  |
| `note` | text |  | ''::text |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| read own order items | SELECT | {authenticated} | `(EXISTS ( SELECT 1    FROM orders o   WHERE ((o.id = order_items.order_id) AND (o.user_id = auth.uid()))))` |
| staff read order items | SELECT | {authenticated} | `(EXISTS ( SELECT 1    FROM orders o   WHERE (o.id = order_items.order_id)))` |

### `order_messages`

RLS: on · Realtime: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `order_id` | bigint |  |  |
| `sender_id` | uuid |  | auth.uid() |
| `body` | text |  |  |
| `created_at` | timestamp with time zone |  | now() |
| `kind` | text |  | 'text'::text |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| chat members read | SELECT | {authenticated} | `(can_chat(order_id) OR is_admin())` |
| chat members write | INSERT | {authenticated} | `((sender_id = auth.uid()) AND (kind = 'text'::text) AND can_chat(order_id))` |
| support reads order chats | SELECT | {authenticated} | `is_staff_support()` |

### `order_rejections`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `order_id` | bigint |  |  |
| `rider_id` | uuid |  |  |
| `created_at` | timestamp with time zone |  | now() |

### `orders`

RLS: on · Realtime: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid |  | auth.uid() |
| `status` | text |  | 'preparing'::text |
| `address_id` | uuid | yes |  |
| `address_text` | text |  | ''::text |
| `payment_method` | text |  |  |
| `subtotal_piasters` | integer |  |  |
| `delivery_fee_piasters` | integer |  |  |
| `discount_piasters` | integer |  | 0 |
| `total_piasters` | integer |  |  |
| `eta_minutes` | integer |  | 25 |
| `rider_name` | text | yes |  |
| `rider_phone` | text | yes |  |
| `rider_rating` | numeric | yes |  |
| `rider_image_url` | text | yes |  |
| `rating` | integer | yes |  |
| `created_at` | timestamp with time zone |  | now() |
| `rider_id` | uuid | yes |  |
| `picked_up_at` | timestamp with time zone | yes |  |
| `delivered_at` | timestamp with time zone | yes |  |
| `pickup_lat` | double precision | yes |  |
| `pickup_lng` | double precision | yes |  |
| `pickup_label` | text |  | ''::text |
| `extra_fee_piasters` | integer |  | 0 |
| `extra_fee_status` | text |  | 'none'::text |
| `store_id` | uuid | yes |  |
| `payment_reference` | text | yes |  |
| `payment_status` | text |  | 'unpaid'::text |
| `rider_step` | text | yes |  |
| `pickup_photo_url` | text | yes |  |
| `distance_km` | numeric | yes |  |
| `rider_fee_piasters` | integer | yes |  |
| `credit_piasters` | integer |  | 0 |
| `delivery_photo_url` | text | yes |  |
| `request_kind` | text | yes |  |
| `request_text` | text |  | ''::text |
| `purchase_piasters` | integer | yes |  |
| `receipt_url` | text | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin reads all orders | SELECT | {authenticated} | `is_admin()` |
| read own orders | SELECT | {authenticated} | `(user_id = auth.uid())` |
| rider reads open and own orders | SELECT | {authenticated} | `((my_role() = 'rider'::text) AND ((rider_id = auth.uid()) OR ((rider_id IS NULL) AND (status = ANY (ARRAY['pending'::text, 'preparing'::text])))))` |

### `partner_places`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | uuid |  | gen_random_uuid() |
| `category_id` | text | yes |  |
| `name_en` | text |  |  |
| `name_ar` | text |  |  |
| `address` | text |  | ''::text |
| `lat` | double precision |  |  |
| `lng` | double precision |  |  |
| `phone` | text |  | ''::text |
| `email` | text |  | ''::text |
| `active` | boolean |  | true |
| `created_at` | timestamp with time zone |  | now() |
| `description_en` | text |  | ''::text |
| `description_ar` | text |  | ''::text |
| `logo_url` | text |  | ''::text |
| `opens_at` | time without time zone | yes |  |
| `closes_at` | time without time zone | yes |  |
| `accepts_orders` | boolean |  | true |
| `cover_url` | text |  | ''::text |
| `rating` | numeric | yes |  |
| `price_for_two_piasters` | integer | yes |  |
| `discount_percent` | integer | yes |  |
| `menu_images` | ARRAY |  | '{}'::text[] |
| `gallery_images` | ARRAY |  | '{}'::text[] |
| `amenities` | ARRAY |  | '{}'::text[] |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| active places are public | SELECT | {public} | `(active OR is_admin())` |
| admin writes places | ALL | {authenticated} | `is_admin()` |
| members see their store | SELECT | {authenticated} | `is_store_member(id)` |
| owners edit their store | UPDATE | {authenticated} | `is_store_owner(id)` |

### `payment_methods`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | text |  |  |
| `type` | text |  |  |
| `active` | boolean |  | true |
| `sort` | integer |  | 0 |
| `account` | text |  | ''::text |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| active payment methods are public | SELECT | {public} | `active` |

### `price_changes`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `order_id` | bigint |  |  |
| `rider_id` | uuid |  |  |
| `kind` | text |  | 'change'::text |
| `old_total_piasters` | integer |  |  |
| `new_total_piasters` | integer |  |  |
| `reason` | text |  | ''::text |
| `status` | text |  | 'pending'::text |
| `message_id` | bigint | yes |  |
| `created_at` | timestamp with time zone |  | now() |
| `decided_at` | timestamp with time zone | yes |  |
| `new_fee_piasters` | integer | yes |  |
| `new_rider_fee_piasters` | integer | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| price changes visible to the order | SELECT | {authenticated} | `((rider_id = auth.uid()) OR is_admin() OR (EXISTS ( SELECT 1    FROM orders o   WHERE ((o.id = price_changes.order_id) AND (o.user_id = auth.uid())))))` |

### `product_options`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | text |  |  |
| `product_id` | text |  |  |
| `kind` | text |  |  |
| `name_en` | text |  |  |
| `name_ar` | text |  |  |
| `price_delta_piasters` | integer |  | 0 |
| `sort` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin writes options | ALL | {authenticated} | `is_admin()` |
| options are public | SELECT | {public} | `true` |

### `products`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | text |  |  |
| `category_id` | text |  |  |
| `name_en` | text |  |  |
| `name_ar` | text |  |  |
| `description_en` | text |  | ''::text |
| `description_ar` | text |  | ''::text |
| `price_piasters` | integer |  |  |
| `original_price_piasters` | integer | yes |  |
| `image_url` | text |  | ''::text |
| `rating` | numeric | yes |  |
| `is_popular` | boolean |  | false |
| `sort` | integer |  | 0 |
| `store_id` | uuid | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin writes products | ALL | {authenticated} | `is_admin()` |
| products are public | SELECT | {public} | `true` |
| store members write products | ALL | {authenticated} | `((store_id IS NOT NULL) AND is_store_member(store_id))` |

### `profiles`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | uuid |  |  |
| `full_name` | text |  | ''::text |
| `phone` | text |  | ''::text |
| `city` | text |  | ''::text |
| `avatar_url` | text |  | ''::text |
| `created_at` | timestamp with time zone |  | now() |
| `is_plus` | boolean |  | false |
| `is_admin` | boolean |  | false |
| `role` | text |  | 'customer'::text |
| `rider_share_percent` | integer | yes |  |
| `account_status` | text |  | 'active'::text |
| `status_reason` | text |  | ''::text |
| `status_changed_at` | timestamp with time zone | yes |  |
| `is_super_admin` | boolean |  | false |
| `is_online` | boolean |  | false |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin reads profiles | SELECT | {authenticated} | `is_admin()` |
| own profile | ALL | {authenticated} | `(id = auth.uid())` |

### `promo_codes`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `code` | text |  |  |
| `percent_off` | integer |  |  |
| `active` | boolean |  | true |
| `kind` | text |  | 'order'::text |
| `store_id` | uuid | yes |  |
| `expires_at` | timestamp with time zone | yes |  |
| `max_uses` | integer | yes |  |
| `used` | integer |  | 0 |
| `show_on_home` | boolean |  | false |
| `user_id` | uuid | yes |  |
| `ticket_id` | bigint | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| admin manages promo codes | ALL | {authenticated} | `is_admin()` |
| owners manage store promo codes | ALL | {authenticated} | `((store_id IS NOT NULL) AND is_store_owner(store_id))` |

### `request_offers`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `request_id` | bigint |  |  |
| `rider_id` | uuid |  | auth.uid() |
| `items_piasters` | integer |  |  |
| `delivery_piasters` | integer |  |  |
| `note` | text |  | ''::text |
| `status` | text |  | 'pending'::text |
| `created_at` | timestamp with time zone |  | now() |
| `extra_piasters` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| offers visible to both sides | SELECT | {authenticated} | `((rider_id = auth.uid()) OR is_admin() OR (EXISTS ( SELECT 1    FROM custom_requests r   WHERE ((r.id = request_offers.request_id) AND (r.user_id = auth.uid())))))` |
| riders change their offer | UPDATE | {authenticated} | `((rider_id = auth.uid()) AND (status = 'pending'::text))` |
| riders make offers | INSERT | {authenticated} | `((rider_id = auth.uid()) AND (my_role() = 'rider'::text) AND (EXISTS ( SELECT 1    FROM custom_requests r   WHERE ((r.id = request_offers.request_id) AND (r.status = 'open'::text)))))` |

### `rider_ledger`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `rider_id` | uuid |  |  |
| `order_id` | bigint | yes |  |
| `kind` | text |  |  |
| `method` | text |  | 'cash'::text |
| `amount_piasters` | integer |  |  |
| `reference` | text |  | ''::text |
| `note` | text |  | ''::text |
| `status` | text |  | 'confirmed'::text |
| `message_id` | bigint | yes |  |
| `created_by` | uuid | yes | auth.uid() |
| `created_at` | timestamp with time zone |  | now() |
| `gross_piasters` | integer | yes |  |
| `share_percent` | integer | yes |  |
| `app_fee_piasters` | integer | yes |  |
| `wallet_piasters` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| ledger visible to its people | SELECT | {authenticated} | `((rider_id = auth.uid()) OR is_admin() OR (EXISTS ( SELECT 1    FROM orders o   WHERE ((o.id = rider_ledger.order_id) AND (o.user_id = auth.uid())))))` |

### `rider_locations`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `rider_id` | uuid |  |  |
| `lat` | double precision |  |  |
| `lng` | double precision |  |  |
| `updated_at` | timestamp with time zone |  | now() |

### `search_terms`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | integer |  | nextval('search_terms_id_seq'::regclass) |
| `term_en` | text |  |  |
| `term_ar` | text |  |  |
| `sort` | integer |  | 0 |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| search terms are public | SELECT | {public} | `true` |

### `store_members`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `store_id` | uuid |  |  |
| `user_id` | uuid |  |  |
| `role` | text |  | 'staff'::text |
| `created_at` | timestamp with time zone |  | now() |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| members see their store team | SELECT | {authenticated} | `(is_store_member(store_id) OR is_admin())` |

### `support_tickets`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `user_id` | uuid |  | auth.uid() |
| `order_id` | bigint | yes |  |
| `subject` | text |  |  |
| `status` | text |  | 'open'::text |
| `created_at` | timestamp with time zone |  | now() |
| `updated_at` | timestamp with time zone |  | now() |
| `kind` | text |  | 'general'::text |
| `rider_id` | uuid | yes |  |
| `claimed_piasters` | integer | yes |  |
| `refund_piasters` | integer | yes |  |
| `resolution` | text | yes |  |
| `resolved_by` | uuid | yes |  |
| `resolved_at` | timestamp with time zone | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| customers open tickets | INSERT | {authenticated} | `(user_id = auth.uid())` |
| own or staff tickets | SELECT | {authenticated} | `((user_id = auth.uid()) OR is_staff_support())` |
| staff update tickets | UPDATE | {authenticated} | `is_staff_support()` |

### `ticket_messages`

RLS: on · Realtime: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `ticket_id` | bigint |  |  |
| `sender_id` | uuid |  | auth.uid() |
| `from_staff` | boolean |  | false |
| `body` | text |  |  |
| `created_at` | timestamp with time zone |  | now() |
| `attachment_path` | text | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| ticket members read | SELECT | {authenticated} | `(is_staff_support() OR (EXISTS ( SELECT 1    FROM support_tickets t   WHERE ((t.id = ticket_messages.ticket_id) AND (t.user_id = auth.uid())))))` |
| ticket members write | INSERT | {authenticated} | `((sender_id = auth.uid()) AND (from_staff = is_staff_support()) AND (is_staff_support() OR (EXISTS ( SELECT 1    FROM support_tickets t   WHERE ((t.id = ticket_messages.ticket_id) AND (t.user_id = auth.uid()))))))` |

### `withdrawal_requests`

RLS: on

| Column | Type | Null | Default |
|---|---|---|---|
| `id` | bigint |  |  |
| `rider_id` | uuid |  |  |
| `amount_piasters` | integer |  |  |
| `status` | text |  | 'pending'::text |
| `note` | text |  | ''::text |
| `created_at` | timestamp with time zone |  | now() |
| `decided_at` | timestamp with time zone | yes |  |
| `decided_by` | uuid | yes |  |
| `ledger_id` | bigint | yes |  |

| Policy | Command | Roles | Rule |
|---|---|---|---|
| withdrawals visible to the rider and admins | SELECT | {authenticated} | `((rider_id = auth.uid()) OR is_admin())` |

## Realtime

Subscribe with `supabase.channel(...).on("postgres_changes", { table, filter })`. RLS still applies.

- `notifications`
- `order_messages`
- `orders`
- `ticket_messages`

## Storage buckets

| Bucket | Public | Size limit | Types |
|---|---|---|---|
| `avatars` | yes | 2 MB | image/jpeg, image/png |
| `catalog` | yes | 3 MB | image/png, image/jpeg, image/webp |
| `courier-docs` | no | 5 MB | image/jpeg, image/png, image/webp |
| `pickup-photos` | yes | - | - |
| `report-photos` | no | 5 MB | image/jpeg, image/png, image/webp |

| Policy | Command | Rule |
|---|---|---|
| admin deletes catalog pictures | DELETE | `((bucket_id = 'catalog'::text) AND is_admin())` |
| admin replaces catalog pictures | UPDATE | `((bucket_id = 'catalog'::text) AND is_admin())` |
| admin uploads catalog pictures | INSERT | `((bucket_id = 'catalog'::text) AND is_admin())` |
| avatars are public | SELECT | `(bucket_id = 'avatars'::text)` |
| catalog pictures are public | SELECT | `(bucket_id = 'catalog'::text)` |
| own courier papers or the main admin | SELECT | `((bucket_id = 'courier-docs'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR is_owner_admin()))` |
| own report photos or customer service | SELECT | `((bucket_id = 'report-photos'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR is_staff_support()))` |
| riders upload pickup photos | INSERT | `((bucket_id = 'pickup-photos'::text) AND (EXISTS ( SELECT 1    FROM orders o   WHERE (((o.id)::text = (storage.foldername(objects.name))[1]) AND (o.rider_id = auth.uid())))))` |
| store members replace catalog pictures | UPDATE | `((bucket_id = 'catalog'::text) AND ((storage.foldername(name))[1] = 'stores'::text) AND is_store_member(((storage.foldername(name))[2])::uuid))` |
| store members upload catalog pictures | INSERT | `((bucket_id = 'catalog'::text) AND ((storage.foldername(name))[1] = 'stores'::text) AND is_store_member(((storage.foldername(name))[2])::uuid))` |
| users add their own avatar | INSERT | `((bucket_id = 'avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))` |
| users add their own courier papers | INSERT | `((bucket_id = 'courier-docs'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))` |
| users add their own report photos | INSERT | `((bucket_id = 'report-photos'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))` |
| users delete their own avatar | DELETE | `((bucket_id = 'avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))` |
| users replace their own avatar | UPDATE | `((bucket_id = 'avatars'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text))` |
