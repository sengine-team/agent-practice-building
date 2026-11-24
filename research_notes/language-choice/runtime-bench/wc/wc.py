import sys
from collections import Counter
with open(sys.argv[1], encoding="utf-8") as f:
    words = f.read().lower().split()
counts = Counter(words)
w, n = min(counts.items(), key=lambda kv: (-kv[1], kv[0]))
print(len(words), len(counts), w, n)
