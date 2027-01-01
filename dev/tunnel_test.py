"""Through a cave along its bends: in to what is wanted, and out again. And the quest beside the flight master."""
import re,math
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
lua,g,W,ns=start('DRUID','Tauren',23); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.bank=False
lua.execute('IN=false function IsIndoors() return IN end function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) local d=PathlightDigger if d and d.onOnUpdate then d.onOnUpdate(d,1/60) end end end')
n=lua.eval('(function() local n,b=0,0 for id in pairs(NS.Caves) do n=n+1 if not NS.Mouths[id] then b=b+1 end end return n*100+b end)()'); print('caves',n//100); assert n%100==0 and n>6000
def at(px,py): W.c=0; W.y=3450-4200*px/100; W.x=1666.67-2800*py/100
W.on[516]=True; W.lines[516]=2; W.prog[516]=lua.table(); ns.Open('horde/05-stonetalon-mountains')
ns.db.pos=next(i for i,s in ns.steps.items() if s.title.startswith('Silverpine Forest: Dalaran')); ns.Refresh()
def walk(h,stop,most=400): # goes where the arrow points, 4 yards at a time; -> how far it went
    went=0; bends=set()
    for i in range(most):
        g.F(40); l=ns.leg
        if stop(l): break
        bends.add(l.key); d=math.dist((W.x,W.y),(l[1],l[2]))
        if d>.1: k=min(1,4/d); W.x+=(l[1]-W.x)*k; W.y+=(l[2]-W.y)*k; went+=min(4,d)
    print('%-8s %4d yards, %d bends, at %d,%d | %s'%(h,went,len(bends),W.x,W.y,ns.leg and ns.leg.key)); return went,len(bends)
W.c=0; W.x,W.y=-350,927; g.IN=True; g.F(300); print(ns.leg and ns.leg.key); assert ns.leg.cave
a,b=walk('in',lambda l: not l or not l.cave); assert 30<a<220 and b>=4
# done: out of the cave, and then to The Sepulcher, where it is handed in beside the flight master
lua.execute('NS.db.taxi=NS.db.taxi or {} for id,n in pairs(NS.Taxi) do if n[5]=="The Sepulcher" or n[5]=="Tarren Mill" then NS.db.taxi[id]=true end end NS.noBook=setmetatable({},{__index=function() return true end})')
W.x,W.y=-287,1009; W.prog[516]='all'; ns.Open('horde/06-hillsbrad-foothills'); ns.Refresh(); ns.Refresh()
print([ (r.goal.k,r.goal.q,r.state) for r in ns.rows.values()][:3], ns.steps[ns.cur].title)
g.F(300); l=ns.leg; print(strip(l.text)); assert l.cave and 'Way out' in l.text
a,b=walk('out',lambda l: not l or not l.cave); assert 120<a<260 and math.dist((W.x,W.y),(-352,925))<14 and b>=6
g.IN=False; r=[r for r in ns.rows.values() if r.state=='open'][0]; print(r.goal.text,r.goal.q); assert r.goal.k=='T' and r.goal.q==516 and ns.Soon()['list']
lua.execute('local p=NS.Points(NS.rows[1].goal) local t=os.clock() IN=true W.x,W.y=-330,1032 for i=1,500 do NS.Leg(W.x,W.y,W.c,p,NS.leg) end US=(os.clock()-t)/500*1e6'); print('%.0f us a look'%g.US)
g.IN=True; ns.db.tunnels=False; g.F(300); assert not (ns.leg and ns.leg.cave)
# the outer cave of the Wailing Caverns: in at the mouth, to the portal, and never "the way out" on the way in
T=[tuple(map(int,p.split(','))) for p in ns.Caves[63].split(';')]
def chain(i):
    o=[]
    while i: o.append(T[i-1][:2]); i=T[i-1][2]
    return o[::-1]
way=chain(min(range(len(T)),key=lambda i:math.dist(T[i][:2],(-740,-2214)))+1); ns.db.tunnels=True; ns.db.books=False; lua.execute('NS.noBook=nil'); g.IN=False; W.c=1; W.x,W.y=-850,-2045
ns.Open('dungeon/wailing-caverns'); ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Wailing Caverns'); W.on[1486]=True; W.lines[1486]=1; W.prog[1486]=lua.table(); ns.Refresh(); g.F(60); g.IN=True; ahead=0
for k,(x,y) in enumerate(way[:-3]):
    if k==0: continue
    W.x,W.y=x+2,y+2; g.F(150); l=ns.leg; assert l and l.cave and l.key.startswith('cave63:') and l.key.endswith('i'),(k,x,y,l and l.key)
    ahead+=min(range(len(way)),key=lambda i:math.dist(way[i],(l[1],l[2])))>k
print('the tunnel of the Wailing Caverns:',ahead,'of',len(way)-4); assert ahead>=len(way)-8
print('tunnel ok')
