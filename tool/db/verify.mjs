// npm run verify
// Replays every migration from zero, runs the sandbox seed twice (it must be
// safe to re-run), then calls the API as each test account, the way the app
// does through PostgREST: as the `anon` or `authenticated` role, with the
// user id in request.jwt.claim.sub. Exits 1 on the first broken migration or
// on any failed check.
import { buildDatabase, seedFile } from './database.mjs';
import fs from 'node:fs';

const db = await buildDatabase({ seed: true, log: console.log }).catch((e) => {
  console.error(`\nFAIL  ${e.message}`);
  process.exit(1);
});
await db.exec(fs.readFileSync(seedFile, 'utf8'));
console.log('ok    seed.sql (second run)\n');

const userId = async (email) =>
  (await db.query('select id from auth.users where email = $1', [email])).rows[0]?.id ?? '';

let passed = 0;
let failed = 0;

/** Runs sql as `email` (null: anonymous). refusal: the error expected, if any. */
async function as(email, label, sql, { refusal, check } = {}) {
  const sub = email ? await userId(email) : '';
  try {
    await db.exec(`reset role;
      select set_config('request.jwt.claim.sub', '${sub}', false);
      set role ${email ? 'authenticated' : 'anon'};`);
    const { rows } = await db.query(sql);
    if (refusal) throw new Error(`expected "${refusal}", got ${JSON.stringify(rows)}`);
    if (check && !check(rows)) throw new Error(`unexpected result ${JSON.stringify(rows)}`);
    passed++;
    console.log(`ok    ${label}`);
  } catch (e) {
    if (refusal && e.message.includes(refusal)) {
      passed++;
      console.log(`ok    ${label} (refused: ${refusal})`);
    } else {
      failed++;
      console.log(`FAIL  ${label}: ${e.message}`);
    }
  } finally {
    await db.exec('reset role');
  }
}

const count = (n) => (rows) => Number(Object.values(rows[0])[0]) >= n;
const none = (rows) => Number(Object.values(rows[0])[0]) === 0;

// Anyone
await as(null, 'anon reads categories', 'select count(*) from public.categories', { check: count(1) });
await as(null, 'anon reads products', 'select count(*) from public.products', { check: count(1) });
await as(null, 'anon sees no orders', 'select count(*) from public.orders', { check: none });
await as(null, 'anon cannot place an order',
  `select public.place_order('[]'::jsonb, gen_random_uuid(), 'cash', null)`, { refusal: 'permission denied' });

// Customer
await as('customer@hetta.test', 'customer role', 'select public.my_role() as r',
  { check: (r) => r[0].r === 'customer' });
await as('customer@hetta.test', 'customer sees the seeded order', 'select count(*) from public.orders', { check: count(1) });
await as('customer@hetta.test', 'customer places an order',
  `select public.place_order('[{"product_id":"sbs-classic","quantity":1}]'::jsonb,
     (select id from public.addresses limit 1), 'cash', null) as id`, { check: (r) => r[0].id > 0 });
await as('customer@hetta.test', 'customer cannot list the team', 'select * from public.admin_team()', { refusal: 'not allowed' });
await as('customer@hetta.test', 'customer cannot read other profiles',
  `select count(*) from public.profiles where id <> auth.uid()`, { check: none });

// Rider
await as('rider@hetta.test', 'rider goes online', 'select public.rider_set_online(true)');
await as('rider@hetta.test', 'rider claims the oldest order',
  'select public.rider_claim_order((select min(id) from public.orders))');

// Merchant
await as('merchant@hetta.test', 'merchant owns Smash Burger Station', 'select count(*) from public.my_stores()', { check: count(1) });

// Staff
await as('admin@hetta.test', 'admin sees all orders', 'select count(*) from public.staff_orders()', { check: count(2) });
await as('admin@hetta.test', 'admin lists the team', 'select count(*) from public.admin_team()', { check: count(1) });
await as('admin@hetta.test', 'admin is the super admin', 'select public.super_admin_id() = auth.uid() as me',
  { check: (r) => r[0].me === true });
await as('support@hetta.test', 'support lists tickets', 'select count(*) from public.list_tickets()');
await as('support@hetta.test', 'support cannot list the team', 'select * from public.admin_team()', { refusal: 'not allowed' });

// The sandbox must never call the production push function.
const { rows } = await db.query('select count(*)::int as n from net.calls');
if (rows[0].n === 0) {
  passed++;
  console.log('ok    no outbound push calls');
} else {
  failed++;
  console.log(`FAIL  ${rows[0].n} outbound push calls (app_settings.push_url must be null)`);
}

console.log(`\n${passed} passed, ${failed} failed`);
process.exit(failed ? 1 : 0);
