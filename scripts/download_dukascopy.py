#!/usr/bin/env python3
"""Download one full Dukascopy M1 calendar year and publish a validated CSV.GZ file."""
import argparse, csv, gzip, io, lzma, math, os, struct, sys, time
from datetime import datetime, timezone, timedelta
from pathlib import Path
from urllib.request import Request, urlopen
from urllib.error import HTTPError, URLError

SYMBOLS = {
    "EURUSD": ("EURUSD", 100000),
    "XAUUSD": ("XAUUSD", 1000),
    "BTCUSD": ("BTCUSD", 1000),
    "DJ30": ("USA30.IDX/USD", 1000),
    "WTI": ("LIGHT.CMD/USD", 1000),
}
BASE = "https://datafeed.dukascopy.com/datafeed"

def fetch(url, attempts=12):
    for n in range(attempts):
        try:
            req = Request(url, headers={"User-Agent":"TraderSI-historical-data/1.0"})
            with urlopen(req, timeout=45) as r:
                return r.read()
        except (HTTPError, URLError, TimeoutError, OSError) as e:
            if isinstance(e, HTTPError) and e.code == 404:
                return b""
            retryable = not isinstance(e, HTTPError) or e.code in (408, 425, 429) or 500 <= e.code < 600
            if not retryable or n == attempts - 1:
                raise
            delay = min(2 ** min(n, 7), 120)
            print(f"Temporary Dukascopy error ({e}); retry {n + 1}/{attempts} in {delay}s", file=sys.stderr, flush=True)
            time.sleep(delay)
    return b""

def decode_hour(blob, scale, hour_start):
    if not blob:
        return []
    raw = lzma.decompress(blob)
    if len(raw) % 24:
        raise ValueError(f"Unexpected candle payload length: {len(raw)}")
    rows = []
    for off in range(0, len(raw), 24):
        ms, op, close, low, high, volume = struct.unpack_from(">5if", raw, off)
        vals = [op/scale, high/scale, low/scale, close/scale]
        if not all(math.isfinite(x) for x in vals) or not math.isfinite(volume):
            continue
        ts = hour_start + timedelta(milliseconds=ms)
        rows.append((ts, vals[0], vals[1], vals[2], vals[3], volume))
    return rows

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--symbol", required=True, choices=SYMBOLS)
    p.add_argument("--year", required=True, type=int)
    p.add_argument("--out", default="out")
    p.add_argument("--allow-empty", action="store_true", help="Skip months with no Dukascopy candles.")
    a = p.parse_args()
    feed_symbol, scale = SYMBOLS[a.symbol]
    start = datetime(a.year, 1, 1, tzinfo=timezone.utc)
    end = datetime(a.year + 1, 1, 1, tzinfo=timezone.utc)
    rows = []
    cache_dir = Path(a.out) / ".hour-cache" / a.symbol / str(a.year)
    cache_dir.mkdir(parents=True, exist_ok=True)
    hour = start
    while hour < end:
        cache_file = cache_dir / (hour.strftime("%Y%m%d%H") + ".bi5")
        if cache_file.exists():
            payload = cache_file.read_bytes()
        else:
            url = f"{BASE}/{feed_symbol}/{hour.year}/{hour.month-1:02d}/{hour.day:02d}/{hour.hour:02d}h_candles_min_1.bi5"
            payload = fetch(url)
            cache_file.write_bytes(payload)
        rows.extend(decode_hour(payload, scale, hour))
        hour += timedelta(hours=1)
    rows.sort(key=lambda x: x[0])
    # Deduplicate defensively and validate OHLC relationships.
    unique = {}
    for r in rows:
        ts, op, hi, lo, cl, vol = r
        if lo <= min(op, cl) <= max(op, cl) <= hi and vol >= 0:
            unique[ts] = r
    rows = [unique[k] for k in sorted(unique)]
    if not rows:
        message = f"No candles returned for {a.symbol} {a.year}."
        if a.allow_empty:
            print(f"SKIP: {message}")
            return 0
        raise SystemExit(message + " Refusing to publish an empty chunk.")
    outdir = Path(a.out); outdir.mkdir(parents=True, exist_ok=True)
    path = outdir / f"{a.symbol}_M1_{a.year}.csv.gz"
    with path.open("wb") as raw:
        with gzip.GzipFile(fileobj=raw, mode="wb", mtime=0) as gz:
            text = io.TextIOWrapper(gz, encoding="utf-8", newline="")
            w = csv.writer(text)
            w.writerow(["timestamp_utc","open","high","low","close","volume"])
            for ts, op, hi, lo, cl, vol in rows:
                w.writerow([ts.strftime("%Y-%m-%dT%H:%M:%SZ"), f"{op:.8f}", f"{hi:.8f}", f"{lo:.8f}", f"{cl:.8f}", f"{vol:.8f}"])
            text.flush()
    # Read-back integrity check.
    with gzip.open(path, "rt", newline="", encoding="utf-8") as f:
        count = sum(1 for _ in csv.reader(f)) - 1
    if count != len(rows) or path.stat().st_size == 0:
        raise SystemExit("CSV.GZ validation failed.")
    print(f"Created {path} rows={count} bytes={path.stat().st_size}")

if __name__ == "__main__":
    main()
