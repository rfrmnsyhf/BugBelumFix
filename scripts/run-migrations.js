/**
 * Database Migration Runner
 * 
 * Reads SQL files from supabase/migrations/ in order and executes them
 * against the Supabase PostgreSQL database.
 *
 * Usage: 
 *   node scripts/run-migrations.js                          # uses DATABASE_URL from .env.local
 *   DATABASE_URL="postgresql://..." node scripts/run-migrations.js  # custom URL
 * 
 * Find your DATABASE_URL in: Supabase Dashboard → Settings → Database → Connection string
 * Use the "Direct connection" (non-pooled) format.
 */

const { Client } = require("pg");
const fs = require("fs");
const path = require("path");

function loadEnv() {
  const envPath = path.join(__dirname, "..", ".env.local");
  if (!fs.existsSync(envPath)) return {};
  const lines = fs.readFileSync(envPath, "utf-8").split("\n");
  const env = {};
  for (const line of lines) {
    const trimmed = line.trim();
    if (!trimmed || trimmed.startsWith("#")) continue;
    const eqIdx = trimmed.indexOf("=");
    if (eqIdx === -1) continue;
    const key = trimmed.slice(0, eqIdx).trim();
    let value = trimmed.slice(eqIdx + 1).trim();
    if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
      value = value.slice(1, -1);
    }
    env[key] = value;
  }
  return env;
}

async function main() {
  const env = loadEnv();
  const dbUrl = process.env.DATABASE_URL || env.DATABASE_URL;

  if (!dbUrl) {
    console.error("ERROR: DATABASE_URL not set.\n");
    console.error("Find it in: Supabase Dashboard → Settings → Database → Connection string");
    console.error("Use the 'Direct connection' tab.\n");
    console.error("Then either:");
    console.error("  1. Add DATABASE_URL to .env.local");
    console.error('  2. Or run: DATABASE_URL="postgresql://..." node scripts/run-migrations.js');
    process.exit(1);
  }

  const migrationsDir = path.join(__dirname, "..", "supabase", "migrations");
  const files = fs.readdirSync(migrationsDir)
    .filter((f) => f.endsWith(".sql"))
    .sort();

  if (files.length === 0) {
    console.log("No migration files found.");
    process.exit(0);
  }

  console.log(`Found ${files.length} migration files:`);
  files.forEach((f) => console.log(`  ${f}`));
  console.log("");

  const client = new Client({ connectionString: dbUrl });

  try {
    await client.connect();
    console.log("Connected to database.\n");

    for (const file of files) {
      const filePath = path.join(migrationsDir, file);
      const sql = fs.readFileSync(filePath, "utf-8");

      console.log(`Running ${file}...`);

      try {
        await client.query(sql);
        console.log(`  ${file} complete`);
      } catch (err) {
        console.error(`  ${file} FAILED: ${err.message}`);
        process.exit(1);
      }
    }

    console.log("\nAll migrations completed successfully.");
  } finally {
    await client.end();
  }
}

main().catch((err) => {
  console.error("Fatal:", err.message);
  process.exit(1);
});
