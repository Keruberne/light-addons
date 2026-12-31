from test import *
for c,r,l in [('WARLOCK','Orc',21),('HUNTER','Tauren',23),('DRUID','Tauren',1)]:
    lua,g,W,ns=start(c,r,l); print('##',c)
    for id in sorted((i for i in ns.G if ns.G[i].cat!='Dungeon' and (not ns.G[i].c or c in ns.G[i].c) and (not ns.G[i].r or r in ns.G[i].r)),key=lambda i:(ns.G[i].cat,ns.G[i].a)):
        ns.Open(id); q=[]
        for st in ns.steps.values():
            for k,x in st.items():
                if isinstance(k,int) and x.k=='A' and (x['class'] or ns.G[id].cat=='Class'): q.append((x.min,x.text))
        if q: print('  ',ns.G[id].cat,ns.G[id].t,ns.G[id].a,ns.G[id].b,sorted(set(q),key=str))
