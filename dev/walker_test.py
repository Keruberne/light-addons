"""Somebody who walks a road: the arrow leads along it, and the button stays until the quest is taken."""
import re,math
src=open('cavebook_test.py').read().split('# the book: outside')[0]; exec(src)
ns.db.books=False; W.on[6981]=None; W.done[6981]=True
w=ns.WayOf('Gann Stonespire'); assert w and len([1 for k in w if isinstance(k,int)])==18
k=next(k for k in ns.G if ',843,' in ns.G[k].q and ns.G[k].a==24); ns.Open(k); i=next(i for i,s in ns.steps.items() if s.title=='Gann Stonespire')
for s in range(1,i):
    for x in ns.steps[s].values():
        if hasattr(x,'q') and x.q: W.done[x.q]=True
ns.db.pos=i; W.x,W.y=-3540,-2040; ns.Refresh(); print(ns.steps[ns.cur].title,[(r.goal.text,r.state) for r in ns.rows.values()]); seen=[]; near=0
lua.execute('function AIM() for i=1,80 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="px" then X=v elseif n=="py" then Y=v end end return X,Y end')
for n in range(90):
    g.F(40); near+=ns.near=='Gann Stonespire'; x,y=g.AIM(); d=math.dist((x,y),(W.x,W.y))
    if not seen or seen[-1]!=(round(x),round(y)): seen.append((round(x),round(y)))
    if d>1: W.x+=(x-W.x)/d*min(d,10); W.y+=(y-W.y)/d*min(d,10)
print(len(seen),seen[:12],'button',near,'of 90'); assert len(set(seen))>=7 and near>=88 and min(s[0] for s in seen)<-4000
print('walker ok')
