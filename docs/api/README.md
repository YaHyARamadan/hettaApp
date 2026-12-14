# Hetta API guide

Hetta has no custom backend server. The app talks straight to **Supabase**:

| Part | What it is | URL |
|---|---|---|
| **Auth** | Sign up, sign in, tokens | `{SUPABASE_URL}/auth/v1/...` |
| **REST** | Read and write tables, guarded by Row Level Security | `{SUPABASE_URL}/rest/v1/<table>` |
| **RPC** | Postgres functions holding the business rules (orders, pricing, riders, wallets) | `{SUPABASE_URL}/rest/v1/rpc/<function>` |
| **Storage** | Images: avatars, catalog, courier papers, pickup and report photos | `{SUPABASE_URL}/storage/v1/...` |
| **Realtime** | Live updates for orders, chat, notifications, tickets | WebSocket |

Every function, table, policy and bucket is listed in **[REFERENCE.md](REFERENCE.md)**,
generated from the migrations. This page shows how to call them.

> Work against **your own sandbox**, never production. Set one up first:
> [docs/sandbox](../sandbox/README.md).

## Golden rules

1. **The server computes prices.** `place_order` reads prices from the catalog;
   the client sends only product ids, options and quantities.
2. **Money is in piasters.** `31450` means 314.50 EGP.
3. **Security is in the database.** RLS policies and role checks inside the RPCs
   decide what each user can do. A wrong role gets `not allowed`; a hidden row
   simply does not come back.
4. **Use the publishable key only.** The secret key bypasses every rule and
   never goes in an app, a script you share, or a commit.

## Headers

| Header | Value | When |
|---|---|---|
| `apikey` | your publishable key `sb_publishable_...` | every request |
| `Authorization` | `Bearer <access_token>` | requests as a signed-in user |
| `Content-Type` | `application/json` | requests with a body |
| `Prefer` | `return=representation` | when you want the inserted/updated row back |

Without `Authorization` you are `anon`: you can read the public catalog and
nothing else.

## Sign in

```bash
curl -X POST "$SUPABASE_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $SUPABASE_KEY" -H "Content-Type: application/json" \
  -d '{"email":"customer@hetta.test","password":"Hetta-Test-2026"}'
```

The answer has `access_token` (valid 1 hour), `refresh_token` and `user.id`.
Keep the access token:

```bash
TOKEN="<access_token>"
```

Refresh it with `POST /auth/v1/token?grant_type=refresh_token` and
`{"refresh_token": "..."}`. Sign up with `POST /auth/v1/signup` and
`{"email", "password", "data": {"full_name": "..."}}`: a new account is a `customer`.

PowerShell users: run the same calls with `Invoke-RestMethod`, or use the
Postman collection below.

## Read tables (REST)

```bash
# The catalog: anyone
curl "$SUPABASE_URL/rest/v1/categories?select=id,name_en,name_ar&order=sort" -H "apikey: $SUPABASE_KEY"

# Products of one category, with filters
curl "$SUPABASE_URL/rest/v1/products?select=id,name_en,price_piasters&category_id=eq.food&limit=10" \
  -H "apikey: $SUPABASE_KEY"

# My orders: RLS returns only the caller's own
curl "$SUPABASE_URL/rest/v1/orders?select=id,status,total_piasters,order_items(*)&order=created_at.desc" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN"
```

Filters: `eq.`, `neq.`, `gt.`, `lt.`, `in.(a,b)`, `ilike.*text*`, `is.null`.
Paging: `limit` and `offset`, or the `Range: 0-19` header.
Full syntax: [PostgREST docs](https://postgrest.org/en/stable/references/api/tables_views.html).

## Write (REST)

```bash
# Add an address for the signed-in user (user_id defaults to auth.uid())
curl -X POST "$SUPABASE_URL/rest/v1/addresses" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" -H "Prefer: return=representation" \
  -d '{"type":"work","label":"Office","street":"Fouad St","city":"Alexandria","lat":31.199,"lng":29.902}'

# Update a row you own
curl -X PATCH "$SUPABASE_URL/rest/v1/profiles?id=eq.<your-user-id>" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" -d '{"full_name":"New Name"}'
```

Anything with rules (orders, prices, wallets, roles) goes through an **RPC**, not
a direct write; RLS blocks direct writes there.

## Call functions (RPC)

Body: a JSON object with the function's argument names. Answer: its return value.

```bash
# Who am I?
curl -X POST "$SUPABASE_URL/rest/v1/rpc/my_role" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" -d '{}'

# Place an order (customer). Returns the new order id.
curl -X POST "$SUPABASE_URL/rest/v1/rpc/place_order" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"items":[{"product_id":"sbs-classic","quantity":2}],"address_id":"<address uuid>","payment_method_id":"cash"}'

# Search the catalog: anyone
curl -X POST "$SUPABASE_URL/rest/v1/rpc/search_products" \
  -H "apikey: $SUPABASE_KEY" -H "Content-Type: application/json" -d '{"q":"burger"}'
```

`items` entries: `{"product_id", "quantity", "size_id"?, "addon_ids"?: []}`.
Payment method ids: `cash`, `card`, `instapay`, `vodafone_cash`.
Check each function's exact arguments in [REFERENCE.md](REFERENCE.md).

### A full delivery, step by step

| # | As | Call |
|---|---|---|
| 1 | customer | `place_order` → order id |
| 2 | rider | `rider_set_online` `{"online": true}` |
| 3 | rider | `rider_claim_order` `{"order_id": 123}` |
| 4 | rider | `rider_mark_step` `{"order_id": 123, "step": "at_store"}`, then `picked_up` (needs `photo_url` of a photo in the `pickup-photos` bucket), `arrived`, `delivered` |
| 5 | customer | `GET /rest/v1/orders?id=eq.123` to follow, or subscribe with Realtime |
| 6 | customer | `rate_order` once delivered |

Admin view of everything: `staff_orders` (as `admin@hetta.test`).

## Errors

| HTTP | Meaning | Typical cause |
|---|---|---|
| 400 | The function raised an error | `message` holds it: `not allowed`, `unknown address`, `order is no longer available`, `wallet below limit` |
| 401 | Bad or expired token | Sign in again or refresh |
| 403 / `42501` | Permission denied | Wrong role, or `anon` calling a signed-in function |
| 404 / `PGRST202` | No such function with these arguments | Misspelled name or argument; see REFERENCE.md |
| 409 / `23505` | Duplicate | Unique constraint |

## Storage

```bash
# Upload my avatar (path must start with my user id)
curl -X POST "$SUPABASE_URL/storage/v1/object/avatars/<user-id>/avatar.jpg" \
  -H "apikey: $SUPABASE_KEY" -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: image/jpeg" --data-binary @avatar.jpg

# Public file URL
$SUPABASE_URL/storage/v1/object/public/avatars/<user-id>/avatar.jpg
```

Buckets, size limits and rules: [REFERENCE.md → Storage buckets](REFERENCE.md#storage-buckets).

## Realtime

Live tables: `orders`, `order_messages`, `notifications`, `ticket_messages`.
With [supabase-js](https://supabase.com/docs/reference/javascript/subscribe):

```js
supabase.channel('my-order')
  .on('postgres_changes',
      { event: '*', schema: 'public', table: 'orders', filter: 'id=eq.123' },
      (change) => console.log(change.new.status))
  .subscribe();
```

RLS applies: you receive only rows you could read.

## Postman

Import [`hetta.postman_collection.json`](hetta.postman_collection.json). Set the
collection variables `baseUrl` and `publishableKey` to your sandbox, run
**Auth → Sign in** (it saves the token), then any other request. Change the
`email` variable to switch role.

## Keeping the docs current

`REFERENCE.md` and `supabase/sandbox/hetta_sandbox_setup.sql` are generated.
After adding a migration:

```powershell
cd tool/db
npm install
npm run verify   # replays every migration + seed offline and tests each role
npm run docs     # regenerates docs/api/REFERENCE.md
npm run bundle   # regenerates the sandbox setup script
```
