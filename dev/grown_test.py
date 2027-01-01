"""More to do at Zoram'gar on the first visit, and the place in the path is kept when stops are put between others."""
src=open('escort_test.py').read(); exec(src[:src.index('for q in(216,6462,6482)')])
T=lambda: ns.steps[ns.cur].title
def go(): ns.errand=None; ns.Refresh(); return T()
first=next(i for i,s in ns.steps.items() if any(hasattr(r,'q') and r.k=='A' and r.q==216 for r in s.values())); last=next(i for i,s in ns.steps.items() if i>first and s.title=='Fly to Orgrimmar'); n=last-first; print(first,last,[ns.steps[i].title for i in range(first,last+1)]); assert n==6
W.done[6641]=True; W.done[6442]=True
# as he stands: both done, sent to The Sepulcher by the old version
def old(pos,skip=()):
    ns.db.grown=None; ns.db.pos=pos; ns.db.skip=lua.table(); ns.db.away=None
    for k in skip: ns.db.skip[k]=True
    ns.errand=None; ns.Load(); ns.errand=None; ns.Refresh()
az(12.2,34.1); old(first+9,(3,first+2)); print(ns.cur,T()); assert ns.cur==first and ns.db.skip[3] and ns.db.skip[first+2+n] and not ns.db.skip[first+2]
p=ns.db.pos; ns.Load(); assert ns.db.pos==p # once only
W.on[216]=True; W.on[6462]=True
for q in(216,6462): W.lines[q]=2 if q==216 else 1; W.prog[q]=lua.table()
az(33,38); print(go()); assert T()=='Thistlefur Village'
W.prog[216]='all'; print(go()); assert T()=='Thistlefur Hold'
W.prog[6462]='all'; print(go()); assert T()=='Ruul Snowhoof'
W.on[6482]=True; W.lines[6482]=1; W.prog[6482]='all'; print(go()); assert T()=="Zoram'gar Outpost"
for q in(216,6462): W.on[q]=None; W.done[q]=True
print(go()); assert T()=='Splintertree Post'
W.on[6482]=None; W.done[6482]=True; print(go()); assert T()=='The Sepulcher'
# gone on long ago: not called back
for q in(216,6462,6482): W.done[q]=None
W.c=0; W.x,W.y=500,1500; old(last+7-n); print(ns.cur,T()); assert ns.db.pos>last
print('grown ok')
