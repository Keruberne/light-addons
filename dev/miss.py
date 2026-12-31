from test import *
import collections
lua,g,W,ns=start('DRUID','Tauren',1); c=collections.Counter(); e=[]
for id in ns.G:
    ns.Open(id)
    for st in ns.steps.values():
        for k,x in st.items():
            if isinstance(k,int) and x.k!='N' and not ns.Points(x):
                c[x.mapf or 'none']+=1
                if not x.mapf or x.mapf.endswith('e'): e.append((id,x.k,x.text,x.mapf))
print(c); print(len(e),e[:25])
