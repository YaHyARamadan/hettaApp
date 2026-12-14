# Your own Hetta sandbox (Supabase)

You never work on the production database. Each developer or tester builds a
**private copy** of it in their own free Supabase project: the same tables,
functions, security rules and storage buckets, filled with test data instead of
real customers.

It takes about 10 minutes.

## What you get

- The full schema: every migration in `supabase/migrations`, applied in order.
- The real catalog: categories, products, offers, the two partner restaurants.
- Six test accounts, one per role (below), and one pending order to play with.
- No push notifications and no connection to production of any kind.

## 1. Create a Supabase project

1. Sign in at [supabase.com](https://supabase.com) (free plan is enough).
2. **New project** → name it `hetta-sandbox`, pick a region close to you
   (e.g. *Central EU (Frankfurt)*), set a database password and keep it.
3. Wait until the project is ready.

## 2. Build the database

1. Open **SQL Editor** → **New query**.
2. Open [`supabase/sandbox/hetta_sandbox_setup.sql`](../../supabase/sandbox/hetta_sandbox_setup.sql),
   copy **all** of it, paste it in the editor and press **Run**.
3. It should finish with `Success. No rows returned`.

The file is every migration plus [`supabase/seed.sql`](../../supabase/seed.sql)
in one script. Run it on an **empty** project only. The seed refuses to run on a
database that already has non-test accounts, so it can never touch production.

> **Alternative (command line):** with `psql` installed and the *Session pooler*
> connection string from **Project Settings → Database → Connect**:
>
> ```powershell
> psql "postgresql://postgres.<ref>:<password>@aws-0-<region>.pooler.supabase.com:5432/postgres" -f supabase/sandbox/hetta_sandbox_setup.sql
> ```

## 3. Copy your keys

**Project Settings → API Keys**: copy the **Publishable key** (`sb_publishable_...`)
and, from **Project Settings → General / Data API**, the **Project URL**. The app
and your API calls need them.

Never share or commit the **secret** key (`sb_secret_...`): it skips every
security rule.

## 4. Point the app at your sandbox

```powershell
copy env.example.json env.json
```

Put your sandbox values in `env.json` (it is git-ignored):

```json
{
  "SUPABASE_URL": "https://<your-ref>.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

Then:

```powershell
flutter pub get
flutter run --dart-define-from-file=env.json
```

Without `android/app/google-services.json` the app builds and runs normally; it
only skips push notifications. In-app notifications still work.

## Test accounts

All six sign in with the password **`Hetta-Test-2026`**.

| Email | Role | What to try |
|---|---|---|
| `customer@hetta.test` | customer | Browse, cart, checkout, track an order, chat with the rider. Has a saved address in Alexandria. |
| `rider@hetta.test` | rider | Go online, claim the pending order, move it through the delivery steps. |
| `merchant@hetta.test` | merchant | Owner of *Smash Burger Station*: accept or reject store orders, edit products. |
| `support@hetta.test` | support | Support tickets, customer reports, credits. |
| `manager@hetta.test` | manager | Staff screens without owner rights. |
| `admin@hetta.test` | admin (**super admin**) | Everything: team, roles, pricing, wallets, settlements. |

### More accounts

Use the seeded accounts for everyday testing. Sign-up in the app asks for the
6-digit code sent by email, and a new project's built-in mailer sends only a
few emails per hour, so keep real sign-ups for testing the sign-up screen itself.

To add accounts instantly, run this in the SQL editor (any role: `customer`,
`rider`, `merchant`, `support`, `manager`, `admin`):

```sql
select public.create_account('tester2@hetta.test', 'Hetta-Test-2026', 'Tester Two', '', 'customer');
```

Staff accounts can also be created in the app: sign in as `admin@hetta.test` →
**Team**.

## Reset

To start over, delete the project and create a new one: it is faster and
cleaner than dropping tables. (**Project Settings → General → Delete project**.)

## Troubleshooting

| Symptom | Fix |
|---|---|
| `seed.sql is for an empty sandbox` | You ran the script on a project that already has real users. Use a new project. |
| `relation ... already exists` | The script ran before on this project. Use a new project. |
| `permission denied for table ...` from the API | Your project does not expose new tables to the API by default. Run the grants below once in the SQL editor. |
| No code arrives after sign-up | The built-in mailer hit its hourly limit. Use a seeded account or `create_account` (above). |
| App stops at start with a config error | `env.json` is missing or has the wrong keys. |

```sql
grant usage on schema public to anon, authenticated;
grant all on all tables in schema public to anon, authenticated;
grant all on all sequences in schema public to anon, authenticated;
```

Row Level Security still decides what each user can see after these grants.

Next: [how to call the API](../api/README.md).
