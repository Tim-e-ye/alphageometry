#!/usr/bin/env python3
"""Resumable, deadline-guarded parallel Range downloader for HuggingFace over network_turbo."""
import os
import sys
import time
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed

BLOCK_SIZE = 8 * 1024 * 1024  # 8 MB per task

def get_signed_url_and_size(url: str):
    req = urllib.request.Request(url, headers={"Range": "bytes=0-0"})
    with urllib.request.urlopen(req, timeout=20) as resp:
        cr = resp.headers.get("Content-Range", "")
        total = int(cr.split("/")[-1]) if "/" in cr else int(resp.headers["Content-Length"])
        resp.read()
        return resp.geturl(), total

def download_parallel(url: str, dest: str, num_threads: int = 16):
    final_url, total = get_signed_url_and_size(url)
    if not os.path.exists(dest) or os.path.getsize(dest) != total:
        with open(dest, "wb") as f:
            f.truncate(total)

    todo = []
    already_done = 0
    with open(dest, "rb") as f:
        offset = 0
        idx = 0
        while offset < total:
            end = min(offset + BLOCK_SIZE - 1, total - 1)
            length = end - offset + 1
            f.seek(offset)
            block = f.read(length)
            head_n = min(4096, length)
            if any(block[:head_n]) and any(block[-head_n:]):
                already_done += length
            else:
                todo.append((idx, offset, end))
            offset += BLOCK_SIZE
            idx += 1

    print(
        f"Total: {total/1048576:.1f} MB | Resumed: {already_done/1048576:.1f} MB | "
        f"Remaining blocks: {len(todo)} ({(total - already_done)/1048576:.1f} MB)",
        flush=True,
    )
    if not todo:
        print("All blocks already downloaded!", flush=True)
        return

    def fetch_block(item):
        _, start, end = item
        expected = end - start + 1
        for attempt in range(12):
            t0 = time.monotonic()
            try:
                cur_url = final_url if attempt % 3 != 2 else get_signed_url_and_size(url)[0]
                r = urllib.request.Request(cur_url, headers={"Range": f"bytes={start}-{end}"})
                buf = bytearray()
                with urllib.request.urlopen(r, timeout=20) as resp:
                    while len(buf) < expected:
                        if time.monotonic() - t0 > 75:
                            raise TimeoutError("Block wall-clock timeout, recycling socket")
                        chunk = resp.read(262144)
                        if not chunk:
                            break
                        buf.extend(chunk)
                if len(buf) != expected:
                    raise IOError(f"Short read {len(buf)} != {expected}")
                with open(dest, "r+b") as wf:
                    wf.seek(start)
                    wf.write(buf)
                return expected
            except Exception:
                time.sleep(0.5 * (attempt % 4 + 1))
        raise RuntimeError(f"Failed block {start}-{end} after 12 attempts")

    done = already_done
    with ThreadPoolExecutor(max_workers=num_threads) as ex:
        futs = [ex.submit(fetch_block, item) for item in todo]
        for i, fut in enumerate(as_completed(futs), 1):
            done += fut.result()
            if i % 4 == 0 or done == total:
                print(f"  Progress: {done/1048576:.1f} / {total/1048576:.1f} MB ({done*100.0/total:.1f}%)", flush=True)

if __name__ == "__main__":
    download_parallel(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 16)
