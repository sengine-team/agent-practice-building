"""Write a deterministic ~50 MB ASCII text: words from a fixed list, mixed case, seeded RNG."""
import random, sys
rng = random.Random(20261124)
syll = ["ka","lo","mi","ne","su","ta","ri","po","de","an","el","or","um","is","be","gu"]
words = sorted({"".join(rng.choice(syll) for _ in range(rng.randint(1, 4))) for _ in range(6000)})
weights = [1.0 / (i + 1) for i in range(len(words))]  # Zipf-like
target = int(sys.argv[2]) if len(sys.argv) > 2 else 50_000_000
out, size, line = [], 0, []
while size < target:
    batch = rng.choices(words, weights, k=10000)
    for w in batch:
        r = rng.random()
        w = w.upper() if r < 0.05 else (w.capitalize() if r < 0.2 else w)
        line.append(w)
        if len(line) == 12:
            s = " ".join(line) + "\n"; out.append(s); size += len(s); line = []
with open(sys.argv[1], "w", encoding="ascii") as f:
    f.write("".join(out))
print(len(words), size)
