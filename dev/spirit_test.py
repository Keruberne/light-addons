"""Killed by the guards of Dun Algaz: to the Spirit Healer behind them, not back to the corpse."""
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

lua.execute('GH=false function UnitIsGhost() return GH end'); g.BAG[2459]=3; g.GetBindLocation=lambda:'Hammerfall'
def die(x,y,gx,gy,m):
    W.c=0; W.x,W.y=x,y; g.GH=False; g.fire('PLAYER_DEAD'); g.flush(); g.GH=True; W.x,W.y=gx,gy; g.MAPNOW=m; g.fire('PLAYER_ALIVE'); g.flush(); ns.Refresh(); g.F(300); r=look(); print('  ',r,'|',(ns.travel or '')[:90]); return r
print('at the last tunnel, his screenshot'); r=die(-4640,-2700,-5352,-2887,1432); assert 'Spirit Healer' in r[0] and r[1]=='0 m' or r[1]=='1 m'
g.UnitIsPVP=lambda u:True; g.GetPVPTimer=lambda:200000; g.F(300); look(); print('  flagged:',strip(ns.travel)); assert 'Stay a ghost' in ns.travel and '3:20' in ns.travel
g.UnitIsPVP=lambda u:False; g.F(300); look(); assert 'PvP' not in ns.travel
g.GH=False; g.fire('PLAYER_UNGHOST'); g.flush(); g.F(300); r=look(); print('alive again:',r); assert 'West shore' in r[0]
W.done[79974]=None; ns.db.skip=lua.table(); ns.db.pos=1; W.x,W.y=-4085,-2618; g.MAPNOW=1437; ns.Refresh(); g.F(300); print('again:',look())
print('at the door in the Wetlands'); r=die(-4090,-2500,-3700,-2700,1437); assert 'Loch Modan' in r[0]
lua.execute('local o=IsPlayerSpell IsPlayerSpell=function(s) return s==5215 or o and o(s) end'); print('with Prowl'); r=die(-4640,-2700,-5352,-2887,1432); assert 'Your corpse' in r[0]
print('spirit ok')
