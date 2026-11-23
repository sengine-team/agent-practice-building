import json,sys
d=json.load(open(sys.argv[1]))
print("keys",[k for k in d[0] if k!="line_complexities"])
c=[x["complexity"] for x in d]
print("funcs",len(d),">15",sum(v>15 for v in c),">25",sum(v>25 for v in c),">50",sum(v>50 for v in c),"max",max(c))
for x in sorted(d,key=lambda x:-x["complexity"])[:10]:
    print(f"  {x['complexity']:4} {x['path'].split('/',1)[1]}:{x['line_start']} {x['function_name']}")
