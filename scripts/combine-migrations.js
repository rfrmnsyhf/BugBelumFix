/**
 * Combine all migration files into a single SQL file.
 * Run: node scripts/combine-migrations.js
 * Output: supabase/combined-migrations.sql
 * 
 * Paste this file into Supabase Dashboard → SQL Editor → Run
 */

const fs = require("fs");
const path = require("path");

const migrationsDir = path.join(__dirname, "..", "supabase", "migrations");
const outputFile = path.join(__dirname, "..", "supabase", "combined-migrations.sql");

const files = fs.readdirSync(migrationsDir)
  .filter((f) => f.endsWith(".sql"))
  .sort();

if (files.length === 0) {
  console.log("No migration files found.");
  process.exit(0);
}

let combined = "-- ============================================================\n";
combined += "-- COMBINED MIGRATIONS\n";
combined += "-- Generated: " + new Date().toISOString() + "\n";
combined += "-- Paste this into Supabase Dashboard → SQL Editor → Run\n";
combined += "-- ============================================================\n\n";

for (const file of files) {
  const filePath = path.join(migrationsDir, file);
  const sql = fs.readFileSync(filePath, "utf-8");
  
  combined += `\n-- ============================================================\n`;
  combined += `-- MIGRATION: ${file}\n`;
  combined += `-- ============================================================\n\n`;
  combined += sql;
  combined += `\n\n`;
}

fs.writeFileSync(outputFile, combined, "utf-8");

console.log(`Combined ${files.length} migration files into:`);
console.log(`  ${outputFile}`);
console.log(`\nTotal: ${combined.split("\n").length} lines`);
console.log(`\nTo run: Open Supabase Dashboard → SQL Editor → Paste → Run`);
