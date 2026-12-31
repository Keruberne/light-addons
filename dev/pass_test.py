"""On foot to another zone: the arrow leads to the pass first."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
test.MOCK+='''
MAPNOW=1413 C_Map.GetBestMapForUnit=function() return MAPNOW end ZN={[1442]="Stonetalon Mountains",[1413]="The Barrens",[1440]="Ashenvale",[1412]="Mulgore"} C_Map.GetMapInfo=function(m) return {name=ZN[m] or "Map"..m} end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
def look():
    g.F(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end'); return strip(g.DE.text),strip(g.DI.text)
def bw(m,px,py):
    F=lua.eval('NS.F[%d]'%m); return F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
W.done[79007]=True; W.on[79192]=True; W.prog[79192]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=1
W.x,W.y=bw(1413,42.2,27.9); r=look(); print('his screenshot:',r); assert 'Way into Stonetalon Mountains' in r[0] and int(r[1].split()[0])<400
W.x,W.y=bw(1413,52,30.4); r=look(); print('from the Crossroads:',r); assert 'Stonetalon' in r[0]
# walk it: to the pass, through it, on to the camp
import math
W.x,W.y=bw(1413,42.2,27.9); seen=[]; last=None
for i in range(900):
    leg=ns.leg; t=leg if leg else ns.Points(next(r.goal for r in ns.rows.values() if r.state=='open')); dx,dy=t[1]-W.x,t[2]-W.y; d=math.hypot(dx,dy)
    if d<6: break
    W.x+=dx/d*6; W.y+=dy/d*6; g.MAPNOW=1442 if W.y>-1000 else 1413; g.F(130); k=leg.key if leg else 'camp'
    if k!=last: seen.append(k); last=k
print('the way:',seen); seen=[k for k in seen if 'way' not in k]; assert len(seen)==3 and seen[-1]=='camp'
g.MAPNOW=1411; W.x,W.y=300,-4700; r=look(); print('from Durotar:',r); assert 'Stonetalon' in r[0]
g.MAPNOW=1412; W.x,W.y=-2300,-400; r=look(); print('from Mulgore:',r)
g.MAPNOW=9999; r=look(); assert 'Way into' not in r[0]; ns.db.passes=False; g.MAPNOW=1413; r=look(); assert 'Way into' not in r[0]; ns.db.passes=True
lua.execute('local p=NS.Points(NS.rows[1].goal) for _,r in ipairs(NS.rows) do if r.state=="open" then p=NS.Points(r.goal) break end end W.x,W.y=-400,-2600 local t=os.clock() for i=1,500 do NS.Leg(W.x,W.y,1,p) end US=(os.clock()-t)/500*1e6'); print('%.0f us a look, every 2 s'%g.US)
print('pass ok')
