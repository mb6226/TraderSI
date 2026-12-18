#!/usr/bin/env node
// Parallel Dukascopy M1 hourly downloader. Python handles BI5 decoding/CSV output.
import { mkdir, readFile, writeFile, rename, stat } from "node:fs/promises";
import path from "node:path";

const args = Object.fromEntries(process.argv.slice(2).map((v, i, a) =>
  v.startsWith("--") ? [v.slice(2), a[i + 1]] : null
).filter(Boolean));
const symbol = args.symbol;
const year = Number(args.year);
const out = args.out || "out";
const concurrency = Math.max(1, Math.min(16, Number(args.concurrency || 8)));
const symbols = {
  EURUSD: "EURUSD",
  XAUUSD: "XAUUSD",
  BTCUSD: "BTCUSD",
  DJ30: "USA30.IDX/USD",
  WTI: "LIGHT.CMD/USD",
};
if (!symbols[symbol] || !Number.isInteger(year) || year < 2003 || year > 2026) {
  console.error("Usage: node scripts/download_dukascopy.mjs --symbol SYMBOL --year YEAR [--out out] [--concurrency 8]");
  process.exit(2);
}

const cacheDir = path.join(out, ".hour-cache", symbol, String(year));
await mkdir(cacheDir, { recursive: true });
const hours = [];
const start = Date.UTC(year, 0, 1);
const end = Date.UTC(year + 1, 0, 1);
for (let t = start; t < end; t += 3600000) hours.push(t);

let next = 0, done = 0, downloaded = 0, cached = 0;
async function fetchHour(t) {
  const d = new Date(t);
  const stamp = [
    d.getUTCFullYear(),
    String(d.getUTCMonth() + 1).padStart(2, "0"),
    String(d.getUTCDate()).padStart(2, "0"),
    String(d.getUTCHours()).padStart(2, "0"),
  ].join("");
  const file = path.join(cacheDir, stamp + ".bi5");
  try { await stat(file); cached++; return; } catch {}
  const url = `https://datafeed.dukascopy.com/datafeed/${symbols[symbol]}/${year}/${String(d.getUTCMonth()).padStart(2, "0")}/${String(d.getUTCDate()).padStart(2, "0")}/${String(d.getUTCHours()).padStart(2, "0")}h_candles_min_1.bi5`;
  for (let attempt = 1; attempt <= 12; attempt++) {
    try {
      const response = await fetch(url, {
        headers: { "User-Agent": "TraderSI-historical-data/2.0" },
        signal: AbortSignal.timeout(45000),
      });
      if (response.status === 404) {
        await writeFile(file, Buffer.alloc(0));
        downloaded++;
        return;
      }
      if (!response.ok) {
        if (![408, 425, 429].includes(response.status) && response.status < 500) {
          throw new Error(`HTTP ${response.status} for ${url}`);
        }
        throw new Error(`HTTP ${response.status}`);
      }
      const bytes = Buffer.from(await response.arrayBuffer());
      const temp = file + ".tmp";
      await writeFile(temp, bytes);
      await rename(temp, file);
      downloaded++;
      return;
    } catch (error) {
      if (attempt === 12) throw new Error(`${url}: ${error.message}`);
      const delay = Math.min(1000 * (2 ** Math.min(attempt - 1, 6)), 60000);
      console.error(`Retry ${attempt}/12 after ${error.message}; waiting ${delay / 1000}s`);
      await new Promise(resolve => setTimeout(resolve, delay));
    }
  }
}

async function worker() {
  while (true) {
    const i = next++;
    if (i >= hours.length) return;
    await fetchHour(hours[i]);
    done++;
    if (done % 250 === 0 || done === hours.length) {
      console.log(`[${symbol} ${year}] ${done}/${hours.length} hours; new=${downloaded}, cached=${cached}`);
    }
  }
}
await Promise.all(Array.from({ length: concurrency }, worker));
console.log(`Prefetch complete: ${symbol} ${year}; new=${downloaded}; cached=${cached}; concurrency=${concurrency}`);
