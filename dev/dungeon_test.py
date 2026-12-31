from test import *
import re
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
def play(id,cls,race,lvl,pre):
    lua,g,W,ns=start(cls,race,lvl); ns.db.prequests=pre; ns.Choose(id); n=collections.Counter(); last=None
    for i in range(900):
        if not ns.cur: break
        r=next(x for x in ns.rows.values() if x.state=='open'); q=r.goal.q
        if r.goal.k=='A':
            W.on[q]=True; m=max([x.num or 0 for st in ns.steps.values() for k,x in st.items() if isinstance(k,int) and x.k=='O' and x.q==q]+[0]); W.lines[q]=m; W.prog[q]='all' if not m else lua.table(); g.fire('QUEST_ACCEPTED',q)
        elif r.goal.k=='O':
            if r.goal.num: W.prog[q][r.goal.num]=True
            else: W.prog[q]='all'
            g.fire('QUEST_LOG_UPDATE')
        else: W.on[q]=None; W.done[q]=True; g.fire('QUEST_TURNED_IN',q)
        n[r.goal.k]+=1; g.flush()
        if last==(ns.cur,n.total()): raise Exception('stuck')
        last=(ns.cur,n.total())
    assert not ns.cur,(id,ns.cur); return n,len(list(W.on)),strip(g.W.said)
lua,g,W,ns=start('WARLOCK','Orc',21)
D=sorted((i for i in ns.G if ns.G[i].cat=='Dungeon'),key=lambda i:ns.G[i].a)
for i in D:
    b=min(60,max(ns.G[i].a+3,10)); a=play(i,'WARLOCK','Orc',b,False); c=play(i,'WARLOCK','Orc',b,True); print('%-34s at %d: %s left %d | with grey first quests %s'%(i,b,dict(a[0]),a[1],dict(c[0])))
bad=0
for i in D:
    ns.Open(i)
    for st in ns.steps.values():
        for k,x in st.items():
            if isinstance(k,int) and x.k in 'AT' and not ns.Points(x): bad+=1
print('pickups/hand-ins with no place:',bad)
ns.Choose('dungeon/wailing-caverns'); print(strip(g.W.said)); 
for st in ns.steps.values():
    print('  ',strip(st.title),[(x.k,x.text,x.who) for k,x in st.items() if isinstance(k,int)][:5])
ns.DoScan(); print('after Scan:',ns.db.id); ns.ToggleMenu()
