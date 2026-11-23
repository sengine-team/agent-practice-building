import json,sys
d=json.load(open(sys.argv[1]))
s=d["statistics"]
print("TOTAL",{k:s["total"][k] for k in ("lines","sources","clones","duplicatedLines","percentage")})
for f,v in sorted(s["formats"].items(),key=lambda x:-x[1]["lines"]):
    print(f"  {f:12} src {v['sources']:4} lines {v['lines']:7} dup {v['duplicatedLines']:6} {v['percentage']:.2f}% clones {v['clones']}")
for c in sorted(d["duplicates"],key=lambda c:-c["lines"])[:8]:
    a,b=c["firstFile"],c["secondFile"]
    print(f"  {c['lines']:4}L {c['format']}: {a['name']}:{a['start']} <-> {b['name']}:{b['start']}")
