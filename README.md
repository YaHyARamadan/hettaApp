# Hetta

A food ordering and delivery app, in Arabic (RTL) and English. Flutter,
Clean Architecture per feature, Cubit for state, `get_it` for dependency
injection and `go_router` for navigation.

## Run it

Without any setup the app runs on **built-in mock data**, so every screen
works offline:

```powershell
flutter pub get
flutter run
```

Mock logins: `test@hetta.com` / `123456`, and the verification code `7878`.

### Run it on Supabase

1. Create a project at [supabase.com](https://supabase.com).
2. Run `supabase/migrations/0001_init.sql`, then `0002_security.sql`, in the
   SQL editor (or with `supabase db push`). They create the tables, row level
   security, the `place_order`, `rate_order` and `promo_percent` functions and
   seed data.
3. In **Authentication → Providers → Email**, keep "Confirm email" on and
   make the confirmation email send a 4-digit code (the OTP screen verifies
   it right after sign-up).
4. Copy `env.example.json` to `env.json` and fill in the project URL and the
   publishable key. `env.json` is git-ignored.
5. Run with the file:

```powershell
flutter run --dart-define-from-file=env.json
```

With `env.json` the app reads from Supabase; without it, from the mocks.
Prices are computed on the server inside `place_order`, never sent by the
client.

Any other backend works too: every feature talks to its data source through
an interface, with the expected REST contract documented on it. Implement
the `*RemoteDataSourceImpl` classes against your API and register them in the
feature's `<feature>_injection.dart`.

## Structure

```
lib/
  core/            theme, routing, network, storage, shared widgets, l10n
  shared/          entities and models more than one feature uses (product,
                   category, offer), so features never import each other's data
  features/<feature>/
    domain/        entities, repository interfaces, use cases
    data/          models, data sources (mock, REST, Supabase), repositories
    presentation/<page>/
      <page>_screen.dart   the page: provider and state switch only
      cubit/               the ViewModel and its state
      widgets/             one widget per file
    <feature>_injection.dart
```

Features reach each other only through another feature's domain, its public
barrel file (`features/cart/cart.dart`) or `lib/shared`. `test/architecture`
enforces this, plus the layer rules and the one-widget-per-file rule.

Each screen file stays short: anything that is more than a few lines of
`build` becomes a widget in the page's `widgets/` folder, and anything used
by more than one feature goes to `core/widgets`.

Features: onboarding, auth, home, catalog (categories, products, product
page), cart, checkout, orders (list, details, tracking), profile, addresses,
payment methods, search, favorites, offers, notifications.

## Quality

```powershell
flutter analyze
flutter test
```

Strings live in `lib/core/l10n/app_ar.arb` (the template) and `app_en.arb`.

## Not done yet

- Google sign-in and "forgot password" show "coming soon".
- Adding an address or a card, changing the profile photo and the password.
- Calling the rider (needs `url_launcher`) and live order tracking.
- Push notifications.
