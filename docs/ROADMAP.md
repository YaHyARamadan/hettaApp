# Hetta roadmap

Three apps in one: customers order, admins run the shop, riders deliver.
Everything reads and writes Supabase; nothing in `lib/` is mock data
(`test/architecture` fails the build if it ever is).

## Accounts and roles

| Role | Who | Gets | Set by |
|---|---|---|---|
| customer | everyone who signs up | shop, cart, checkout, orders, tracking | default |
| admin | the shop | Profile → Admin dashboard: orders, products, offers, team | another admin (Team tab) or SQL |
| rider | delivery staff | Profile → Rider dashboard: take, pick up, deliver | an admin (Team tab) |

The role lives in `profiles.role`; users cannot change their own (no update
grant on that column). Every staff action is a `security definer` function
that checks the role on the server (`supabase/migrations/0008_roles.sql`,
`0009_staff_orders.sql`).

### Order lifecycle

```
customer places (pending)
  -> admin: preparing            (notification to customer)
  -> rider takes it              (rider name/phone/photo on the tracking screen)
  -> rider: picked up (onTheWay) (notification)
  -> rider: delivered            (notification; customer can rate)
customer may cancel while pending/preparing; admin may cancel any time.
```

The customer's tracking screen re-reads every 15 s; staff lists every 15-20 s.

## Done (this round)

- [x] Roles, admin dashboard (orders with status menu, products CRUD with
      picture upload to Storage `catalog`, offers CRUD, team by email)
- [x] Rider dashboard (available / my deliveries, take, picked up,
      delivered, call customer, Google Maps directions)
- [x] Swipe to delete: cart (with Undo), addresses, admin products and offers
- [x] Animated ambient background on every yellow screen (stops with
      reduced motion)
- [x] Map tiles from CARTO (OSM tile servers block apps), Nominatim with a
      proper User-Agent; directions open Google Maps without an API key
- [x] Forgot password by email link + deep link `com.hetta.app://reset-callback`
- [x] List order bug (Supabase `order()` defaults to descending)
- [x] Text buttons readable on yellow (Create account was invisible)

## Next

1. Pixel pass per screen against the design references, on a signed-in
   device (needs the owner to sign in once in the preview).
2. Order detail for staff (line items) and an admin sales summary.
3. Realtime channel instead of polling once traffic grows.

## Needs an account only the owner can open

| Service | What for | What to send me |
|---|---|---|
| Custom SMTP (Resend / Brevo, free tier) | reset emails beyond ~2/hour, branded templates | SMTP host, user, password |
| Firebase (free) | push notifications | add me to the project, or `google-services.json` |
| Google Cloud OAuth | "Sign in with Google" | OAuth client IDs (Android uses the SHA-1 below) |
| Paymob / Fawry / Stripe | card and wallet payment | merchant API keys (test first) |
| Google Play Console ($25) | publishing | the account; upload `release/hetta-release.aab` |

Release key SHA-1: `D6:FE:91:1B:31:64:00:3E:0E:BF:8B:D8:0F:60:FE:1C:51:AE:60:C2`.
Keystore: `C:\Users\youssif\hetta-keys\hetta-release.jks` (back it up).
