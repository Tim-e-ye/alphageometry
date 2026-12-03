#!/usr/bin/env python3
"""Multi-connection HTTP Range downloader for HuggingFace over network_turbo."""
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed

def download_parallel(url: str, dest: str, num_threads: int = 16):
    req = urllib.request.Request(url, method="HEAD")
    with urllib.request.urlopen(req, timeout=30) as resp:
        final_url = resp.geturl()
        total = int(resp.headers["Content-Length"])
    print(f"Downloading {total / 1048576:.1f} MB with {num_threads} threads -> {dest}", flush=True)
    with open(dest, "wb") as f:
        f.truncate(total)

    chunk = (total + num_threads - 1) // num_threads
    ranges = [(i * chunk, min((i + 1) * chunk - 1, total - 1)) for i in range(num_threads) if i * chunk < total]

    def fetch_part(idx_rng):
        idx, (start, end) = idx_rng
        for attempt in range(5):
            try:
                r = urllib.request.Request(final_url, headers={"Range": f"bytes={start}-{end}"})
                with urllib.request.urlopen(r, timeout=120) as resp:
                    data = resp.read()
                with open(dest, "r+b") as f:
                    f.seek(start)
                    f.write(data)
                return len(data)
            except Exception as e:
                if attempt == 4:
                    raise
        return 0

    done = 0
    with ThreadPoolExecutor(max_workers=num_threads) as ex:
        futs = [ex.submit(fetch_part, (i, r)) for i, r in enumerate(ranges)]
        for fut in as_completed(futs):
            done += fut.result()
            print(f"  Progress: {done / 1048576:.1f} / {total / 1048576:.1f} MB ({done * 100.0 / total:.1f}%)", flush=True)

if __name__ == "__main__":
    download_parallel(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 16)
