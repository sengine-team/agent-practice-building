"""8 byte ranges split at whitespace; a multiprocessing Pool counts each range in a worker; Counters merged."""
import os, sys
from collections import Counter
from multiprocessing import Pool

def bounds(path, n):
    size = os.path.getsize(path)
    out, start = [], 0
    with open(path, "rb") as f:
        for i in range(1, n + 1):
            end = size if i == n else max(size * i // n, start)
            f.seek(end)
            while end < size and not f.read(1).isspace():
                end += 1
            out.append((path, start, end))
            start = end
    return out

def count(job):
    path, start, end = job
    with open(path, "rb") as f:
        f.seek(start)
        return Counter(f.read(end - start).decode().lower().split())

if __name__ == "__main__":
    with Pool(8) as pool:
        counts = Counter()
        for c in pool.map(count, bounds(sys.argv[1], 8)):
            counts.update(c)
    w, n = min(counts.items(), key=lambda kv: (-kv[1], kv[0]))
    print(counts.total(), len(counts), w, n)
