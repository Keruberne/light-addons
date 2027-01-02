"""Down from the mountain to the Crossroads: straight on, not along a way below the cliff. The marker over a book. Who carries the start of a quest."""
import re,math
src=open('cavebook_test.py').read().split('# the book: outside')[0]; exec(src)
ns.db.books=False; F=lua.eval('NS.F[1413]'); at=lambda px,py:(F[4]+(F[5]-F[4])*py/100,F[2]+(F[3]-F[2])*px/100)
lua.execute('function LEG(a,b) return (NS.Leg(W.x,W.y,1,{c=1,map=1413,a,b},nil)) end')
W.x,W.y=at(48.0,32.9); l=g.LEG(-437,-2596); print('down:',l and l.key); assert not (l and str(l.key).startswith('town'))
# the marker over the book, only in the last stretch
ns.db.books=True; lua.execute('B={} NS.Beacon=function(to) B.to=to end'); ns.Open('dungeon/wailing-caverns'); g.IN=True; W.x,W.y=-700,-2240; ns.Refresh(); g.F(300); assert not g.B.to
W.x,W.y=-626,-2369; g.F(300); print('book:',ns.leg and ns.leg.title); assert g.B.to and g.B.to.title=='Secrets of the Dreamers'; g.IN=False; ns.db.books=False
# after The Glowing Shard: what she offers next
W.done[6981]=True; W.on[6981]=None; ns.Open('dungeon/wailing-caverns'); ns.Refresh(); r=[r.goal.q for r in ns.rows.values() if r.state=='open']; print('next:',r); assert 3369 in r
W.on[3369]=True; W.prog[3369]='all'; ns.Refresh(); r=[(r.goal.k,r.goal.who) for r in ns.rows.values() if r.state=='open']; print(r); assert ('T','Arch Druid Hamuul Runetotem') in r
# Owatanka: the button that targets him
lua.execute('SEEK=nil NS.FindButton=function(n) SEEK=n end'); W.done[3369]=True; W.on[3369]=None
k=next(k for k in ns.G if ',884,' in ns.G[k].q and ns.G[k].a==24); ns.Open(k); i=next(i for i,s in ns.steps.items() if s.title=='Field of Giants')
for s in range(1,i+1):
    for x in ns.steps[s].values():
        if hasattr(x,'q') and x.q and x.q!=884: W.done[x.q]=True
ns.db.pos=i; W.x,W.y=at(45.4,62.7); ns.Refresh(); g.F(300); s=g.SEEK; print(ns.steps[ns.cur].title,s and list(s.values())); assert s and s[1]=='Owatanka'
print('down ok')
