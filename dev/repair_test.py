"""The sleeping bag quest, Hammerfall -> Wetlands -> Loch Modan -> dam: which passes the arrow leads through."""
import math
src=open('pass_test.py').read().split("lua,g,W,ns=start")[0]; exec(src)
lua.execute if False else None
lua,g,W,ns=start('DRUID','Tauren',20); lua.execute('for k,v in pairs({[1417]="Arathi Highlands",[1437]="Wetlands",[1432]="Loch Modan",[1424]="Hillsbrad Foothills"}) do ZN[k]=v end')
ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=0
import sys
def walk(x,y,m,n=2500,stop=None):
    W.x,W.y=x,y; g.MAPNOW=m; last=None; seen=[]
    for i in range(n):
        if i%4==0:
            g.F(130); a=look()
        leg=ns.leg; k=(leg.key if leg else 'goal', re.sub(r'\d+ m.*','',a[0]))
        if k!=last: seen.append((k,round(W.x),round(W.y),g.ZN[g.MAPNOW],a)); print('   ',seen[-1]); last=k
        t=leg if leg else None
        if not t:
            r=next((r.goal for r in ns.rows.values() if r.state=='open'),None)
            if r is None: print('no goal'); break
            t=ns.Points(r)
        dx,dy=t[1]-W.x,t[2]-W.y; d=math.hypot(dx,dy)
        if d<6:
            if leg: 
                g.MAPNOW=leg.via[1].map if leg.via else g.MAPNOW; g.F(130); a=look(); 
                if ns.leg and ns.leg.key==leg.key: print('stuck at',leg.key); break
                continue
            g.F(300); a=look()
            if stop and stop(): break
            if all(abs(v)<1 for v in (dx,dy)): print('at the goal'); break
        if leg and leg.jump and math.hypot(W.x+4725,W.y+3357)>60: g.MAPNOW=1437 # in the river
        s=min(6,d); W.x+=dx/max(d,.01)*s; W.y+=dy/max(d,.01)*s
    return seen
W.x,W.y=-912,-3525; g.MAPNOW=1417; g.F(); print('bind:',look()); ns.Skip(); g.F(300)

W.done[79974]=True; W.on[79974]=None; W.on[79975]=True; W.prog[79975]='all'; ns.db.sell=True; ns.db.taxi=lua.table_from({}); ns.db.fly=False
lua.execute('DUR=45 function GetInventoryItemDurability(s) return DUR,100 end'); W.x,W.y=-912,-3525; g.MAPNOW=1417; ns.Refresh(); g.F(300); r=look(); print('hearthed back, worn:',r,'|',ns.travel); assert "Mu'uta" in r[0]
g.DUR=90; g.F(300); r=look(); print('repaired:',r); assert "Mu'uta" not in r[0]; 
def fp(n): return next(k for k,v in ns.Taxi.items() if v[5]==n)
ns.db.fly=True; ns.db.taxiSeen[0]=True; ns.db.taxi[fp('Hammerfall')]=True; ns.db.taxi[fp('Tarren Mill')]=True; W.x,W.y=bw(1417,73.4,34.9); g.F(300); r=look(); print('with Tarren Mill:',r,'|',ns.travel); assert 'fly to Tarren Mill' in r[0]
g.UnitOnTaxi=lambda u:True; W.x,W.y=-617.6,-1733.3; g.MAPNOW=1424; g.F(300); look(); g.UnitOnTaxi=lambda u:False; v=ns.Taxi[fp('Tarren Mill')]; W.x,W.y=v[2],v[3]; g.MAPNOW=1424; g.F(300); r=look(); print('landed:',r); assert 'Fallen cart' in r[0]
W.x,W.y=bw(1417,30,48); g.MAPNOW=1417; g.F(300); r=look(); print('most of the way there on foot:',r); assert 'Road to Thoradin' in r[0]
W.x,W.y=-617.6,-1733.3; g.MAPNOW=1424; g.F(300); r=look(); r=look(); print('at the cart:',r); assert 'Messenger Bag' in r[0]
W.x,W.y=bw(1424,71.6,47.8); ns.Refresh(); g.F(300); r=look(); print('his screenshot:',r); assert 'Messenger Bag' in r[0]
ns.db.skip=lua.table(); W.x,W.y=bw(1417,21.0,29.7); g.MAPNOW=1417; ns.level=17; ns.Refresh(); ns.Back(); g.F(300); r=look(); print('on the Arathi side, his screenshot:',r,'|',ns.dangerNow); assert 'Fallen cart' in r[0] and 'off the road' in ns.dangerNow
print('repair ok')
