import json,sys,collections
d=json.load(open(sys.argv[1]))
lang=collections.Counter(); top=collections.Counter(); files=[]
for f in d["files"]:
    if f["state"]!="analyzed": continue
    p=f["path"].split("/",1)[1]; c=f["codeCount"]
    lang[f["language"]]+=c
    t=p.split("/")[0] if "/" in p else "(root)"
    if f["language"] not in ("Markdown","JSON","Text only","reStructuredText"): top[t]+=c
    files.append((c,f["lineCount"],p,f["language"]))
print("total code",sum(lang.values()))
print("LANG",[(k,v) for k,v in lang.most_common(14)])
print("TOPDIR(code langs)",top.most_common(14))
print("TOP15 by code lines")
for c,l,p,lg in sorted(files,reverse=True)[:15]: print(f"  {c:6} {l:6} {lg:12} {p}")
