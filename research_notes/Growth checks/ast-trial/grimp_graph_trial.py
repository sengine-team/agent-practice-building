import sys, time, grimp, json
t=time.perf_counter()
g=grimp.build_graph("book_workbench", cache_dir=None)
t1=time.perf_counter()
mods=g.modules
edges=sum(len(g.find_modules_directly_imported_by(m)) for m in mods)
print("grimp", grimp.__version__ if hasattr(grimp,'__version__') else '', "modules",len(mods),"edges",edges,"build_s",round(t1-t,3))
d=g.get_import_details(importer=sorted(mods)[1], imported=next(iter(g.find_modules_directly_imported_by(sorted(mods)[1])),"x"))
print(d[:1])
