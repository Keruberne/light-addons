exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0])
L=open('Pathlight/Routes.lua').read()
def sec(i): s=L[L.index('G["%s"]'%i):]; return s[:s.index(']==]')]
def here(lvl,extra=(),sid='horde/tauren/01-mulgore'):
    lua,g,W,ns=start('DRUID','Tauren',lvl)
    s=sec('horde/tauren/01-mulgore').split('Rezlak camps beside')[0]
    for m in re.findall(r'^[AT]\t(\d+)',s,re.M): W.done[int(m)]=True
    for q in extra: W.done[q]=True
    lua.execute('W.c=1 W.x,W.y=-395,-2570'); g.LEARN(25,22,77); ns.db.hearth=False; ns.Open(sid); g.flush()
    r=[(r.state,r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values()] if ns.rows else []
    print(lvl,extra,sid,ns.cur and ns.steps[ns.cur].title,r); return ns,r
ns,r=here(12); assert r[0][2]==834
ns,r=here(12,(834,)); assert any(x[2]==835 for x in r)
ns,r=here(12,(834,835)); assert any(x[2]==97281 for x in r)
ns,r=here(14); assert not any(x[2] in(834,835) for x in r)
ns,r=here(12,(),'horde/02-the-barrens'); assert ns.steps[ns.cur].title=='The Crossroads'
print('chain ok')
