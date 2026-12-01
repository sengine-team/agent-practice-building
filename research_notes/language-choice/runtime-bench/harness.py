"""Tiny benchmark harness: round-robin runs, wall time (perf_counter_ns) and peak RSS (ru_maxrss via the static build/rssrun wrapper).

Usage: harness.py SPEC.json RUNS OUT.jsonl [cpus]
SPEC is a list of {"label", "cmd": [...], "expect": "stdout text" (optional)}.
"""
import json, os, statistics, sys, tempfile, time

spec = json.load(open(sys.argv[1]))
runs = int(sys.argv[2])
out_path = sys.argv[3]
if len(sys.argv) > 4:
    os.sched_setaffinity(0, {int(c) for c in sys.argv[4].split(",")})

env = dict(os.environ)
HERE = os.path.dirname(os.path.abspath(__file__))
RSSRUN = os.path.join(HERE, "build", "rssrun")
RSSFILE = os.path.join(HERE, f".rss.{os.getpid()}")

def once(cmd):
    with tempfile.TemporaryFile() as out:
        fa = [(os.POSIX_SPAWN_DUP2, out.fileno(), 1), (os.POSIX_SPAWN_OPEN, 2, "/dev/null", os.O_WRONLY, 0)]
        t0 = time.perf_counter_ns()
        pid = os.posix_spawn(RSSRUN, [RSSRUN, RSSFILE] + cmd, env, file_actions=fa)
        _, status, _ = os.wait4(pid, 0)
        t1 = time.perf_counter_ns()
        out.seek(0)
        text = out.read().decode().strip()
        maxrss_kib = int(open(RSSFILE).read())
    if os.waitstatus_to_exitcode(status) != 0:
        raise SystemExit(f"FAILED {cmd}: status {status}")
    return (t1 - t0) / 1e6, maxrss_kib / 1024.0, text

results = {s["label"]: {"ms": [], "rss": []} for s in spec}
for s in spec:  # warm-up + correctness check
    _, _, text = once(s["cmd"])
    if "expect" in s and text != s["expect"]:
        raise SystemExit(f"WRONG OUTPUT {s['label']}: {text!r} != {s['expect']!r}")
for _ in range(runs):
    for s in spec:
        ms, rss, _ = once(s["cmd"])
        results[s["label"]]["ms"].append(ms)
        results[s["label"]]["rss"].append(rss)
with open(out_path, "a") as f:
    for s in spec:
        r = results[s["label"]]
        row = {"label": s["label"], "n": runs, "mean_ms": statistics.fmean(r["ms"]), "min_ms": min(r["ms"]),
               "sd_ms": statistics.stdev(r["ms"]), "rss_mb": max(r["rss"]), "cmd": " ".join(s["cmd"])}
        f.write(json.dumps(row) + "\n")
        print(f'{s["label"]:<28} mean {row["mean_ms"]:9.1f} ms  min {row["min_ms"]:9.1f}  sd {row["sd_ms"]:7.1f}  rss {row["rss_mb"]:7.1f} MB')
