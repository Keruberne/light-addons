import re
s=open('/home/claude/build/level_test.py').read().split("Gt=next(")[0]; exec(s)
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
E_=next(i for i,s in ns.steps.items() if s.title=='Enraged Thunder Lizards')
for i in range(1,E_):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True
W.done[907]=None; on(907,1); ns.db.books=False; ns.db.sell=False; ns.db.fly=False
def look(h,l):
    W.level=l; ns.level=l; ns.db.pos=E_; at(44.6,59.2); upd(); lua.execute('for i=1,200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end')
    rows=[(r.goal.text,r.state,bool(r.along)) for r in ns.rows.values()]; print(h,ns.steps[ns.cur].title,rows,[strip(x) for x in ns.hints.values()] if ns.hints else None,'| arrow',strip(g.PathlightArrow.text.text) if g.PathlightArrow and hasattr(g.PathlightArrow.text,'text') else ''); return rows
W.prog[907]=lua.table(False)
r=look('21:',21); assert not any('Owatanka'==t and st=='open' for t,st,_ in r) and any('Blood' in t and st=='open' for t,st,_ in r)
q=look('23:',23); assert not any('Owatanka' in t for t,st,_ in q) # only by chance, never searched for
W.c,W.x,W.y=1,-2600,-1900; c=ns.ByChance(-2600,-1900,1); assert c and c[1]=='Owatanka'; assert ns.ByChance(-1000,-2600,1) is None; ns.db.chance=False; assert ns.ByChance(-2600,-1900,1) is None; ns.db.chance=True
# blood in hand at 21: on to the next, not waiting for him
W.prog[907]='all'; r=look('21, blood in hand:',21); assert ns.steps[ns.cur].title!='Enraged Thunder Lizards'
print('owa ok')
