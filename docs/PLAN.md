# Hetta: plan to a real, shippable app

Goal: every screen matches the design, every button does a real thing against
a real backend, no mock or placeholder data anywhere, and the app is ready for
the Play Store.

## 1. What "real" means here

- **One data path.** Every feature talks to Supabase (Postgres, Auth, Storage,
  Realtime, Edge Functions). The mock data sources are deleted. Tests use
  small fakes that live in `test/`, never in `lib/`.
- **No dead buttons.** Every "coming soon" is either built or removed.
- **No invented numbers.** Delivery fee, free-delivery threshold, delivery
  time, rider, membership and prices come from the database.
- **Server decides.** Prices, discounts, totals and order status are computed or
  changed on the server (`place_order`, triggers, Edge Functions), never trusted
  from the client.

## 2. Architecture rules (already enforced by `test/architecture`)

Clean Architecture per feature, Cubit as the ViewModel, widgets as the View.

```
lib/
  core/      theme, routing, network, storage, shared widgets, l10n
  shared/    entities and models more than one feature uses
  features/<feature>/
    domain/        entities, repository interfaces, use cases (pure Dart)
    data/          models, one data source per backend, repository impls
    presentation/<page>/
      <page>_screen.dart   provider and nothing else
      cubit/               the ViewModel and its state
      widgets/             one widget per file; the page's custom widgets
    <feature>.dart         the feature's public barrel
```

- Model: domain entities and the data models that map to the database.
- View: `*_screen.dart` and its `widgets/`. A `build` method that grows past a
  screenful is split into widgets in the page's own `widgets/` folder.
- ViewModel/controller: the page's Cubit. It owns state, calls use cases, and
  never touches Flutter widgets or Supabase.
- Features reach each other only through domain, a barrel file or `shared`.

## 3. Phases

### Phase 0: foundations (done)
Clean layers, architecture test, Supabase schema + RLS + `place_order`,
splash, press/hover feedback, responsive shell, location picker (OpenStreetMap
map, GPS, search, reverse geocoding, saved with coordinates).

### Phase 1: remove every mock (backend becomes the only source)
Inventory (from the code):

| Feature | Mock today | Real source to build |
|---|---|---|
| auth | `auth_mock_datasource` | Supabase Auth (email, Google, reset password) |
| home | `home_mock_datasource` | `categories`, `offers`, popular products query |
| catalog | `catalog_mock_datasource`, `mock_product_details` | `products`, `product_options` |
| search | `search_mock_datasource` | `ilike` search + `search_terms` |
| favorites | inline fake | `favorites` table (exists) |
| cart | promo fake | `promo_percent` RPC (exists) |
| checkout | inline fake | `place_order` RPC (exists) |
| orders / tracking | `orders_*`, `order_tracking_mock` | `orders`, `order_items` + Realtime |
| payment | `payment_mock_datasource` | `payment_methods` + provider (see 4) |
| addresses | `address_mock_datasource` | `addresses` (exists, with lat/lng) |
| profile | hard-coded Yahya Ramadan | `profiles` + Storage avatar |
| notifications | inline fake | `notifications` + push (see 4) |
| offers | inline fake | `offers` table (exists) |

Steps: add the missing Supabase data sources, wire DI to Supabase only, move
test doubles to `test/`, delete `*_mock_*`, delete `mock_catalog`, make
`env.json` mandatory.

### Phase 2: real behavior for every button
Found in the code today (`comingSoon`):

- Login: forgot password, Google sign-in.
- Profile: change photo, change password, edit email/phone/address,
  Notifications, Help & Support, About.
- Payment: add new card.
- Order tracking: call the rider.
- Search: a placeholder action.
- Addresses: tapping an address (set default, edit, delete).
- Hard-coded: ETA 25/15 min, delivery time "ASAP", HETTA Plus card, city chip.

Each gets a use case, a data source call, a Cubit and a test.

### Phase 3: pixel fidelity, screen by screen
Source of truth: the 15 design screens. For each screen: capture the app at
390x844, compare, fix tokens (spacing, radius, color, type), then lock with a
golden test. Known big gaps:

- Home: logo header, hero text with underline, 4 category cards with real
  product images, offer banner with the % tag, popular cards with red prices,
  floating bottom bar.
- Categories: hero with basket, filter chips, 3x3 grid with nine categories
  (Food, Groceries, Drinks, Essentials, Pizza, Chicken, Sweets, Fruits,
  Snacks), offer banner.
- Orders: clear-history icon, status chips, colored status badges, image per
  order, "Order Details" buttons.
- Profile: member card, menu rows, rider banner, settings icon.
- Food list: hero mascot, filter chips, "+" per row, cart bar.
- Product, cart, checkout, order placed, addresses, payment, tracking,
  edit profile, order details: match layout, imagery and copy.

New assets are needed for most of these (categories, products, mascots).
They are generated and stored in Supabase Storage, not bundled as mock data.

### Phase 4: release
Own application id (not `com.example.hetta`), launcher icon, name, release
keystore, signed AAB, privacy policy URL, store listing, crash reporting.

## 4. Things that need an account only the owner can create

These cannot be built or verified from code alone:

- **Online card and wallet payment** (Visa/Mastercard, Vodafone Cash, InstaPay):
  needs a merchant account with a provider (Paymob, Fawry or Stripe). Plan:
  an Edge Function creates the payment intent with the provider's secret key,
  the app opens the provider's hosted checkout, a webhook marks the order paid.
  Card numbers never touch the app or the database. Until then the checkout
  offers Cash on Delivery only (it is real) and hides the others.
- **Push notifications:** needs a Firebase project (FCM) and the Android
  `google-services.json`. In-app notifications from the database work without.
- **Google sign-in:** needs a Google Cloud OAuth client and the SHA-1 of the
  release key.
- **Google Maps instead of OpenStreetMap:** needs a Maps API key with billing.
  The map is isolated in `address_map.dart` so it can be swapped.
- **Play Store:** a Play Console developer account and the release keystore.
- **Order operations:** someone must move orders through
  preparing -> on the way -> delivered. Plan: a small admin view, or the
  Supabase dashboard, backed by a status-transition function and Realtime so
  the tracking screen updates live.

## 5. Status (checklist)

Done
- [x] Every mock and the REST fake backend removed from `lib/`; Supabase only
- [x] Test fakes in `test/fakes`, one seam in `test/helpers/test_dependencies.dart`
- [x] Architecture test: layers, one widget per file, no mock in `lib/`
- [x] Cash only (card/wallet inactive in the database)
- [x] Delivery fee, free-delivery threshold, ETA, support contacts from `app_settings`
- [x] No invented rider; "assigning a rider" until the shop assigns one
- [x] Admin-only `set_order_status`, customer `cancel_order`, `set_default_address`
- [x] HETTA Plus from `profiles.is_plus` (free delivery in `place_order`)
- [x] Change password, profile photo (Storage), About, Help and support, call rider
- [x] Addresses: map picker, set default, delete
- [x] Search adds to cart; fake filter and "add card" removed
- [x] Release config: `com.hetta.app`, key.properties signing, shrink, icon

Next
- [x] Migration 0006 applied (9 categories, 20 products, pictures)
- [x] Order tracking refreshes every 15 s while active
- [x] Orders: clear history (migration 0007), picture per order, status badges
- [ ] Pixel pass on each of the 15 screens against the designs
- [x] Order cancel button (pending or preparing)
- [ ] Notifications read state
- [x] Forgot password by emailed link (deep link `com.hetta.app://reset-callback`)
- [ ] Google sign-in (needs an OAuth client), push (Firebase), card and wallet
      payment (provider), custom SMTP (the built-in sender allows ~2 emails/hour)

