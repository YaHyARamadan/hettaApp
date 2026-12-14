// npm run docs
// Generates docs/api/REFERENCE.md from the database itself: it builds the
// schema from the migrations, then reads the catalog (functions, grants,
// tables, RLS policies, realtime, storage). The description of each function
// is the `--` comment right above its last definition in the migrations.
// Re-run after adding a migration, and commit the result.
import fs from 'node:fs';
import path from 'node:path';
import { buildDatabase, migrationFiles, migrationsDir, root } from './database.mjs';

const db = await buildDatabase();
const q = async (sql) => (await db.query(sql)).rows;

// ───────────── Source comments: the last definition of each function wins
const comments = new Map();
for (const file of migrationFiles()) {
  const lines = fs.readFileSync(path.join(migrationsDir, file), 'utf8').split(/\r?\n/);
  lines.forEach((line, i) => {
    const m = line.match(/create\s+(?:or\s+replace\s+)?function\s+public\.([a-z0-9_]+)\s*\(/i);
    if (!m) return;
    const doc = [];
    for (let j = i - 1; j >= 0 && /^\s*--/.test(lines[j]); j--) {
      const text = lines[j].replace(/^\s*--\s?/, '').replace(/^[─━-]{3,}\s*/, '').trim();
      if (text) doc.unshift(text);
    }
    comments.set(m[1], { doc: doc.join(' '), file });
  });
}

// Names the Flutter app calls (quoted string literals in lib/).
const appSource = [];
(function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.name.endsWith('.dart')) appSource.push(fs.readFileSync(full, 'utf8'));
  }
})(path.join(root, 'lib'));
const app = appSource.join('\n');
const usedByApp = (name) => app.includes(`'${name}'`) || app.includes(`"${name}"`);

// ───────────── Catalog
const functions = await q(`
  select p.proname as name,
         pg_get_function_arguments(p.oid) as args,
         pg_get_function_result(p.oid) as result,
         p.prosrc as src,
         has_function_privilege('anon', p.oid, 'execute') as anon,
         has_function_privilege('authenticated', p.oid, 'execute') as authed
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public' and p.prokind = 'f'
    and pg_get_function_result(p.oid) <> 'trigger'
  order by p.proname, pg_get_function_arguments(p.oid)`);
const callable = functions.filter((f) => f.anon || f.authed);

const tables = await q(`
  select c.relname as name, c.relrowsecurity as rls,
         has_table_privilege('anon', c.oid, 'select') as anon_select
  from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname = 'public' and c.relkind = 'r' order by c.relname`);
const columns = await q(`
  select table_name, column_name, data_type, is_nullable, column_default
  from information_schema.columns where table_schema = 'public'
  order by table_name, ordinal_position`);
const policies = await q(`
  select schemaname, tablename, policyname, cmd, roles::text as roles, qual, with_check
  from pg_policies order by schemaname, tablename, policyname`);
const realtime = (await q(`select tablename from pg_publication_tables
  where pubname = 'supabase_realtime' order by tablename`)).map((r) => r.tablename);
const buckets = await q(`select id, public, file_size_limit, allowed_mime_types
  from storage.buckets order by id`);

// ───────────── Helpers
const guards = [
  [/is_owner_admin\(\)/, 'super admin (owner)'],
  [/is_admin\(\)|role\s*(?:<>|is distinct from)\s*'admin'|in \('admin', 'manager'\)/, 'admin / manager'],
  [/is_staff_support\(\)|'support'/, 'support or admin'],
  [/'rider'/, 'rider'],
  [/is_store_member\(|is_store_owner\(|'merchant'/, 'merchant (store member)'],
  [/my_role\(\)\s*<>\s*'customer'/, 'customer only'],
  [/auth\.uid\(\)\s+is\s+null|not signed in/, 'signed in'],
];
const checksFor = (src) => {
  const found = guards.filter(([re]) => re.test(src)).map(([, label]) => label);
  if (found.length) return found.join(', ');
  return /auth\.uid\(\)/.test(src) ? "caller's own data" : '-';
};
const group = (name) => {
  if (/^(admin_|is_owner_admin|super_admin_id)/.test(name)) return 'Admin';
  if (/^rider_/.test(name)) return 'Rider';
  if (/^(store_|owner_|my_stores|is_store_)/.test(name)) return 'Merchant (store)';
  if (/^(support_|list_tickets|touch_ticket|is_staff_support)/.test(name)) return 'Support';
  return 'Customer and shared';
};
const sample = (type) => {
  if (/^(integer|bigint|smallint|numeric|double precision|real)/.test(type)) return 0;
  if (/^boolean/.test(type)) return false;
  if (/^jsonb?/.test(type)) return [];
  if (/^uuid/.test(type)) return '00000000-0000-0000-0000-000000000000';
  if (/\[\]$/.test(type)) return [];
  return '';
};
const parseArgs = (args) =>
  args ? args.split(/,\s*(?![^()]*\))/).map((a) => {
    const def = a.match(/^(.*?)\s+DEFAULT\s+(.*)$/i);
    const head = def ? def[1] : a;
    const [name, ...type] = head.trim().split(/\s+/);
    return { name, type: type.join(' '), optional: !!def, default: def?.[2] };
  }) : [];
const anchor = (name) => name.replace(/_/g, '-');
const esc = (s) => String(s ?? '').replace(/\|/g, '\\|').replace(/\n/g, ' ');

// ───────────── Markdown
const out = [];
const groups = ['Customer and shared', 'Rider', 'Merchant (store)', 'Support', 'Admin'];
out.push('# Hetta API reference',
  '',
  '> **Generated** by `tool/db/api_reference.mjs` from the migrations. Do not edit by hand:',
  '> run `npm run docs` in `tool/db` after changing `supabase/migrations`.',
  '',
  `${callable.length} RPC functions, ${tables.length} tables, ${buckets.length} storage buckets, ` +
  `${realtime.length} realtime tables. Read [README.md](README.md) first: base URL, keys, sign-in and examples.`,
  '',
  '**How to read it**',
  '',
  '- **Call**: `POST {SUPABASE_URL}/rest/v1/rpc/<name>` with a JSON body of the named arguments.',
  '- **Who**: `anon` means the publishable key alone is enough; `signed in` needs a user access token.',
  '- **Checks**: role checks found inside the function. A call by the wrong role fails with `not allowed`.',
  '- **App**: ✓ when the Flutter app calls it.',
  '',
  '## Contents',
  '',
  ...groups.map((g) => `- [RPC: ${g}](#rpc-${anchor(g.toLowerCase().replace(/[()]/g, '').replace(/ /g, '-'))})`),
  '- [Tables](#tables)',
  '- [Realtime](#realtime)',
  '- [Storage buckets](#storage-buckets)',
  '');

for (const g of groups) {
  const list = callable.filter((f) => group(f.name) === g);
  out.push(`## RPC: ${g}`, '', '| Function | Who | Checks | App |', '|---|---|---|---|');
  for (const f of list) {
    out.push(`| [\`${f.name}\`](#fn-${anchor(f.name)}) | ${f.anon ? 'anon' : 'signed in'} | ${checksFor(f.src)} | ${usedByApp(f.name) ? '✓' : ''} |`);
  }
  out.push('');
  for (const f of list) {
    const args = parseArgs(f.args);
    const body = Object.fromEntries(args.filter((a) => !a.optional).map((a) => [a.name, sample(a.type)]));
    const info = comments.get(f.name);
    out.push(`<a id="fn-${anchor(f.name)}"></a>`, `### \`${f.name}\``, '');
    if (info?.doc) out.push(info.doc, '');
    out.push('```', `POST /rest/v1/rpc/${f.name}`, `returns ${f.result}`, '```', '');
    if (args.length) {
      out.push('| Argument | Type | Required |', '|---|---|---|');
      for (const a of args) out.push(`| \`${a.name}\` | ${esc(a.type)} | ${a.optional ? `no (default ${esc(a.default)})` : 'yes'} |`);
      out.push('');
    } else {
      out.push('No arguments: send `{}`.', '');
    }
    if (args.length) out.push('```json', JSON.stringify(body), '```', '');
    out.push(`Who: **${f.anon ? 'anon' : 'signed in'}** · Checks: ${checksFor(f.src)}` +
      `${usedByApp(f.name) ? ' · Used by the app' : ''}` +
      `${info ? ` · Defined in \`supabase/migrations/${info.file}\`` : ''}`, '');
  }
}

out.push('## Tables', '',
  'Read with `GET /rest/v1/<table>?select=*`, write with `POST`/`PATCH`/`DELETE`. ',
  'Row Level Security (RLS) decides which rows each caller sees: the policies are listed per table. ',
  'Prices are in **piasters** (100 piasters = 1 EGP).', '');
for (const t of tables) {
  out.push(`### \`${t.name}\``, '',
    `RLS: ${t.rls ? 'on' : '**off**'}${realtime.includes(t.name) ? ' · Realtime: on' : ''}`, '',
    '| Column | Type | Null | Default |', '|---|---|---|---|');
  for (const c of columns.filter((c) => c.table_name === t.name)) {
    out.push(`| \`${c.column_name}\` | ${c.data_type} | ${c.is_nullable === 'YES' ? 'yes' : ''} | ${esc(c.column_default)} |`);
  }
  const ps = policies.filter((p) => p.schemaname === 'public' && p.tablename === t.name);
  if (ps.length) {
    out.push('', '| Policy | Command | Roles | Rule |', '|---|---|---|---|');
    for (const p of ps) out.push(`| ${esc(p.policyname)} | ${p.cmd} | ${esc(p.roles)} | \`${esc(p.qual ?? p.with_check)}\` |`);
  }
  out.push('');
}

out.push('## Realtime', '',
  'Subscribe with `supabase.channel(...).on("postgres_changes", { table, filter })`. RLS still applies.', '',
  ...realtime.map((t) => `- \`${t}\``), '');

out.push('## Storage buckets', '', '| Bucket | Public | Size limit | Types |', '|---|---|---|---|',
  ...buckets.map((b) => `| \`${b.id}\` | ${b.public ? 'yes' : 'no'} | ${b.file_size_limit ? `${Math.round(b.file_size_limit / 1048576)} MB` : '-'} | ${esc((b.allowed_mime_types ?? []).join(', ')) || '-'} |`),
  '', '| Policy | Command | Rule |', '|---|---|---|',
  ...policies.filter((p) => p.schemaname === 'storage').map((p) => `| ${esc(p.policyname)} | ${p.cmd} | \`${esc(p.qual ?? p.with_check)}\` |`),
  '');

const file = path.join(root, 'docs', 'api', 'REFERENCE.md');
fs.mkdirSync(path.dirname(file), { recursive: true });
fs.writeFileSync(file, out.join('\n'));
console.log(`wrote ${path.relative(root, file)}: ${callable.length} functions, ${tables.length} tables`);
