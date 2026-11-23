import csv,sys,collections,os
rows=list(csv.reader(open(sys.argv[1])))
by=collections.defaultdict(list)
for r in rows:
    nloc,ccn,tok,par,ln=map(int,r[:5]); f=r[6]; ext=os.path.splitext(f)[1]
    lang={'.py':'py','.cpp':'cpp','.hpp':'cpp','.h':'cpp','.c':'c','.ts':'ts','.tsx':'tsx','.js':'js','.mjs':'js','.qml':'qml'}.get(ext,ext)
    by[lang].append((ccn,nloc,ln,f.split('/',1)[1],int(r[9]),r[7]))
allf=[x for v in by.values() for x in v]
print("ALL funcs",len(allf),">10",sum(c>10 for c,*_ in allf),">20",sum(c>20 for c,*_ in allf))
for l,v in sorted(by.items()):
    print(f" {l:4} funcs {len(v):5} >10 {sum(c>10 for c,*_ in v):4} >20 {sum(c>20 for c,*_ in v):4} max {max(c for c,*_ in v)}")
print("TOP10 CCN")
for c,n,ln,f,s,name in sorted(allf,reverse=True)[:10]: print(f"  CCN {c:4} nloc {n:5} len {ln:5} {f}:{s} {name}")
print("suspicious: length>400 lines")
for c,n,ln,f,s,name in sorted(allf,key=lambda x:-x[2])[:8]: print(f"  len {ln:5} CCN {c} {f}:{s} {name}")
