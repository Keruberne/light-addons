"""From Crossroads to Falla Sagewind on her hill: along the plain and up the path, not over the front of the rock."""
import math
import test
test.MOCK+='''
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) local d=PathlightDigger if d and d.onOnUpdate then d.onOnUpdate(d,1/60) end end end'''
from test import *
lua,g,W,ns=start('DRUID','Tauren',24); ns.db.hearth=False; ns.db.sell=False; ns.db.bank=False; ns.db.books=False
F=list(lua.eval('NS.F[1413]').values()); 
W.c=1
W.x=F[3]-(F[3]-F[4])*.323; W.y=F[1]-(F[1]-F[2])*.509
for q in (1486,959,1491,1487): W.done[q]=True
for q in(865,870,877,880,1489,1490,914,962): W.done[q]=True
W.on[6981]=True; W.prog[6981]='all'; W.lines[6981]=1
for k,v in lua.eval('NS.Taxi').items():
    if v[5] in('Ratchet','Crossroads','Thunder Bluff','Orgrimmar'): ns.db.taxi[k]=True
ns.db.taxiSeen[1]=True
ns.Open('dungeon/wailing-caverns')
for a in((-437.5,-2590),(-570,-2535)):
    W.x,W.y=a; ns.Refresh(); ns.Refresh(); way=[a]; l=None
    for s in range(60):
        g.F(300 if s else 900); l=ns.leg
        if not l: break
        assert l.hill,l.key
        dx,dy=l[1]-W.x,l[2]-W.y; d=math.hypot(dx,dy); m=min(d,20)/max(d,.1); W.x+=dx*m; W.y+=dy*m; way.append((W.x,W.y))
    print([tuple(map(round,w)) for w in way[::4]]); assert not l and len(way)>12
    assert min(math.dist(w,(-706,-2450)) for w in way)<25 and min(math.dist(w,(-625,-2400)) for w in way)>35, 'over the rock'
print('falla ok')
