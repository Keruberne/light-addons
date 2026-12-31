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

for q in (79974,79975,79976): W.done[q]=True
W.on[79974]=None; W.on[881]=True; ns.level=17; ns.db.taxiSeen[0]=True; ns.db.taxiSeen[1]=True; ns.db.fly=True
def fp(n): return next(k for k,v in ns.Taxi.items() if v[5]==n)
for n in ('Hammerfall','Tarren Mill','Undercity','The Sepulcher','Orgrimmar','Thunder Bluff','Crossroads'):
    k=next((k for k,v in ns.Taxi.items() if n in v[5]),None); ns.db.taxi[k]=True
ns.Scan(); W.x,W.y=bw(1417,22.5,24.3); g.MAPNOW=1417
lua.execute('TP=false local o=IsPlayerSpell IsPlayerSpell=function(s) if s==18960 then return TP end return o and o(s) end')
def show(n): ns.Refresh(); g.F(300); r=look(); r=look(); print(n,ns.steps[ns.cur].title,r,'|',ns.travel,'|',ns.dangerNow); return r
r=show('no teleport:'); assert 'Tarren Mill' in r[0] and not ns.dangerNow
W.x,W.y=bw(1417,45,58.4); r=show('from the middle of Arathi:'); assert ('Road' in r[0] or 'Hammerfall' in r[0]) and ns.dangerNow
W.x,W.y=bw(1417,22.5,24.3); g.TP=True; r=show('his screenshot:'); assert 'Teleport: Moonglade' in ns.travel and 'arrow' not in ns.dangerNow
lua.execute('ZN[1450]="Moonglade"'); W.c=1; W.x,W.y=bw(1450,44.7,46.2); g.MAPNOW=1450; ns.db.paths=True; r=show('beside Bunthen:'); assert 'Bunthen' in r[0]
W.x,W.y=ns.Taxi[69][2]+30,ns.Taxi[69][3]; r=show('beside the other flight master:'); assert 'Bunthen' in r[0]
print('home ok')
