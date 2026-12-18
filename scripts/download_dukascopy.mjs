#!/usr/bin/env node
// Download annual M1 candles through the dukascopy-node package and write normalized CSV.GZ.
import { mkdir, readFile, writeFile, rm } from "node:fs/promises";
import path from "node:path";
import { spawn } from "node:child_process";
import { gzipSync } from "node:zlib";

const args = Object.fromEntries(process.argv.slice(2).map((v, i, a) =>
  v.startsWith("--") ? [v.slice(2), a[i + 1]] : null
).filter(Boolean));
const symbol = args.symbol;
const year = Number(args.year);
const out = args.out || "out";
const instruments = {
  EURUSD: "eurusd",
  XAUUSD: "xauusd",
  DJ30: "usa30idxusd",
  WTI: "lightcmdusd",
  USDINDEX: "dollaridxusd",
};
if (!instruments[symbol] || !Number.isInteger(year) || year < 2017 || year > 2026) {
  console.error("Usage: node scripts/download_dukascopy.mjs --symbol EURUSD|XAUUSD|DJ30|WTI|USDINDEX --year YEAR [--out out]");
  process.exit(2);
}

const from = `${year}-01-01`;
const to = `${year + 1}-01-01`;
const rawDir = path.join(out, ".raw");
const cacheDir = path.join(out, ".dukascopy-cache", symbol, String(year));
const rawName = `${symbol}_M1_${year}`;
await mkdir(rawDir, { recursive: true });
await mkdir(cacheDir, { recursive: true });
const rawFile = path.join(rawDir, rawName + ".csv");

const cliArgs = [
  "-i", instruments[symbol],
  "-from", from,
  "-to", to,
  "-t", "m1",
  "-f", "csv",
  "-v",
  "-vu", "units",
  "-dir", rawDir,
  "-fn", rawName,
  "--cache",
  "--cache-path", cacheDir,
  "--retries", "5",
  "--retry-pause", "2000",
  "--batch-size", "10",
  "--batch-pause", "1000",
];

console.log(`Running dukascopy-node v1.52.0: ${symbol} ${from} to ${to} (M1)`);
const child = spawn("dukascopy-node", cliArgs, { stdio: "inherit" });
const exitCode = await new Promise((resolve, reject) => {
  child.once("error", reject);
  child.once("close", resolve);
});
if (exitCode !== 0) {
  throw new Error(`dukascopy-node exited with code ${exitCode} for ${symbol} ${year}`);
}

let csv;
try {
  csv = await readFile(rawFile, "utf8");
} catch {
  console.log(`No output file for ${symbol} ${year}; no M1 candles published for this period.`);
  process.exit(0);
}
const lines = csv.trim().split(/\r?\n/);
if (lines.length < 2) {
  console.log(`No M1 candles for ${symbol} ${year}; skipping empty annual chunk.`);
  await rm(rawFile, { force: true });
  process.exit(0);
}

const header = lines[0].split(",").map(x => x.trim().toLowerCase());
const col = Object.fromEntries(header.map((name, i) => [name, i]));
for (const required of ["timestamp", "open", "high", "low", "close", "volume"]) {
  if (col[required] === undefined) throw new Error(`Missing ${required} column in dukascopy-node CSV`);
}

const output = ["timestamp_utc,open,high,low,close,volume"];
let previous = -Infinity;
for (const line of lines.slice(1)) {
  if (!line.trim()) continue;
  const cells = line.split(",");
  const rawTs = cells[col.timestamp];
  const ms = /^\d+(?:\.\d+)?$/.test(rawTs) ? Number(rawTs) : Date.parse(rawTs);
  const values = ["open", "high", "low", "close", "volume"].map(k => Number(cells[col[k]]));
  if (!Number.isFinite(ms) || !values.every(Number.isFinite)) continue;
  const [open, high, low, close, volume] = values;
  if (low > Math.min(open, close) || high < Math.max(open, close) || volume < 0 || ms <= previous) continue;
  previous = ms;
  output.push([
    new Date(ms).toISOString().replace(".000Z", "Z"),
    open.toFixed(8), high.toFixed(8), low.toFixed(8), close.toFixed(8), volume.toFixed(8)
  ].join(","));
}
if (output.length === 1) {
  console.log(`No valid M1 candles for ${symbol} ${year}; skipping.`);
  await rm(rawFile, { force: true });
  process.exit(0);
}
const target = path.join(out, `${symbol}_M1_${year}.csv.gz`);
await writeFile(target, gzipSync(Buffer.from(output.join("\n") + "\n")));
console.log(`Created ${target}; candles=${output.length - 1}; bytes=(compressed)`);
