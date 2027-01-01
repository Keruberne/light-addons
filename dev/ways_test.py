"""To a pass behind mountains: the arrow points where one can walk, and straight as soon as that is possible."""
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

import math
assert ns.Ways
lua.execute('TGT={c=1,map=1440,2311.7,-628.0} function LEG(now) MAPNOW=1442 return NS.Leg(W.x,W.y,1,TGT,now) end')
ns.db.fly=False; TUN=(1518.4,-573.4)
def bearing(l): return math.degrees(math.atan2(l[2]-W.y,l[1]-W.x))
def at(px,py,now=None):
    W.x,W.y=bw(1442,px,py); r=g.LEG(now); return r[0] if isinstance(r,tuple) else r
l=at(53.7,62.4); print('by Sun Rock:',l.key,[round(v) for v in (l[1],l[2])],'left',round((math.hypot(l[1]-W.x,l[2]-W.y)+(l.rest or 0))*.9144),'m'); assert 'way' in l.key and l[1]<W.x+60 and l[2]<W.y and strip(l.text).startswith('Way into Ashenvale') and not l.road
l=at(68.8,55.2); print('in Windshear Crag:',l.key); assert (round(l[1],1),round(l[2],1))==TUN and not l.line # open land: straight at the tunnel
# somebody who walks as the arrow says, with steps aside round enemies: always nearer, never sent back
W.x,W.y=bw(1442,45.1,59.8); now=None; n=turn=0; import random; random.seed(3); keys=[]; walked=0; b0=None
while n<900:
    r=g.LEG(now); now=r[0] if isinstance(r,tuple) else r
    if math.hypot(TUN[0]-W.x,TUN[1]-W.y)<46: break
    if not keys or keys[-1]!=now.key: keys.append(now.key)
    b=math.radians(bearing(now)); 
    if b0 is not None and math.cos(b-b0)<-.2: turn+=1
    b0=b; a=b+(random.choice((-1,1))*1.2 if n%9<2 else 0); W.x+=14*math.cos(a); W.y+=14*math.sin(a); walked+=14; n+=1
print('walk from Sun Rock:',walked,'yd,',len(keys),'aims, turned back',turn); assert n<900 and turn==0 and walked<2700
# every line of every pass can be read, and ends at its pass
bad=0
for row in ns.Ways.split('\n'):
    if '\t' not in row: continue
    k,v=row.split('\t'); c,x,y=map(int,k.split(',')); L=[]
    for t in v.split(';'):
        m=re.match(r'(.*?)(?:>(\d+),(\d+))?$',t); q=[tuple(map(int,z.split(','))) for z in m[1].split()]
        if m[2]: q+=L[int(m[2])-1][int(m[3])-1:]
        L.append(q); bad+=math.dist(q[-1],(x,y))>62
print('lines that miss their pass:',bad); assert not bad
# the last stretch to an outpost, round the mountain: from the lake to Zoram'gar
lua.execute('MAPNOW=1440 TGT={c=1,map=1440} function LEG2(now) MAPNOW=1440 return NS.Leg(W.x,W.y,1,TGT,now) end'); Z=bw(1440,12.2,33.8); g.TGT[1],g.TGT[2]=Z
W.x,W.y=bw(1440,17.1,36.5); r=g.LEG2(None); l=r[0] if isinstance(r,tuple) else r; print("lake:",l and l.key,strip(l.text),round((math.hypot(l[1]-W.x,l[2]-W.y)+l.rest)*.9144),'m'); assert l.key.startswith('town') and l[1]<W.x+45
now=None; n=turn=0; b0=None
while n<200 and math.hypot(Z[0]-W.x,Z[1]-W.y)>30:
    r=g.LEG2(now); now=r[0] if isinstance(r,tuple) else r; t=now or g.TGT; b=math.atan2(t[2]-W.y,t[1]-W.x); turn+=b0 is not None and math.cos(b-b0)<-.2; b0=b; W.x+=10*math.cos(b); W.y+=10*math.sin(b); n+=1
print('walked',n*10,'yd, turned back',turn); assert n<60 and turn==0
ns.db.passes=False; l=at(53.7,62.4); assert l is None or 'way' not in l.key; ns.db.passes=True
W.x,W.y=bw(1442,53.7,62.4); lua.execute('local t=os.clock() for i=1,500 do LEG() end US=(os.clock()-t)/500*1e6'); print('%.0f us a look, every 2 s'%g.US)
print('ways ok')
