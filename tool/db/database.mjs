// Builds an in-memory copy of the Hetta database: a stand-in for the
// Supabase platform schemas (supabase_shim.sql), then every migration in
// order, then optionally the sandbox seed. Runs offline, no Docker needed.
import { PGlite } from '@electric-sql/pglite';
import { pgcrypto } from '@electric-sql/pglite/contrib/pgcrypto';
import { pg_trgm } from '@electric-sql/pglite/contrib/pg_trgm';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
export const root = path.resolve(here, '..', '..');
export const migrationsDir = path.join(root, 'supabase', 'migrations');
export const seedFile = path.join(root, 'supabase', 'seed.sql');

export function migrationFiles() {
  return fs.readdirSync(migrationsDir).filter((f) => f.endsWith('.sql')).sort();
}

export async function buildDatabase({ seed = false, log = () => {} } = {}) {
  const db = new PGlite({ extensions: { pgcrypto, pg_trgm } });
  const run = async (label, sql) => {
    // pg_net is a Supabase extension; the shim provides net.http_post instead.
    sql = sql.replace(/create extension if not exists pg_net\s*;/gi, '-- pg_net: shim');
    try {
      await db.exec(sql);
      log(`ok    ${label}`);
    } catch (e) {
      const where = e.where ? `\n      where: ${e.where}` : '';
      throw new Error(`${label} failed: ${e.message}${where}`);
    }
  };
  await run('supabase_shim.sql', fs.readFileSync(path.join(here, 'supabase_shim.sql'), 'utf8'));
  for (const file of migrationFiles()) {
    await run(file, fs.readFileSync(path.join(migrationsDir, file), 'utf8'));
  }
  if (seed) await run('seed.sql', fs.readFileSync(seedFile, 'utf8'));
  return db;
}
