"""First steps in the Eastern Kingdoms: Undercity's flight master before the long walk."""
import math
src=open('pass_test.py').read().split("lua,g,W,ns=start")[0]; exec(src)
lua.execute if False else None
lua,g,W,ns=start('DRUID','Tauren',20); ns.db.books=False; lua.execute('for k,v in pairs({[1417]="Arathi Highlands",[1437]="Wetlands",[1432]="Loch Modan",[1424]="Hillsbrad Foothills"}) do ZN[k]=v end')
ns.db.paths=True; ns.db.hearth=False; ns.db.sell=False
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

lua.execute('ZN[1420]="Tirisfal Glades" ZN[1458]="Undercity" ZN[1421]="Silverpine Forest"')
g.BAG[2459]=3; W.c=0; W.x,W.y=bw(1420,61.6,63.4); g.MAPNOW=1420; g.F(300); r=look(); print('his screenshot:',r,'|',ns.travel); assert 'Flight master: Undercity' in r[0] and 'first' in ns.travel and 'lift' in ns.travel and 'higher' not in r[0]
W.x,W.y=2064,288; g.F(300); assert 'Undercity' in look()[0]
W.x,W.y=bw(1420,61.6,63.4); ns.db.taxi[11]=True; ns.db.taxiSeen[0]=True; g.F(300); r=look(); print('with the point:',r,'|',ns.travel); assert 'Silverpine' in r[0] and not ns.travel
ns.db.taxi[11]=None; ns.db.taxiSeen[0]=None; g.F(300); look(); ns.Skip(); g.F(300); r=look(); print('skipped:',r,'|',ns.travel); assert 'Silverpine' in r[0]
lua.execute('ZN[1424]="Hillsbrad Foothills" ZN[1417]="Arathi Highlands"')
def at(m,mx,my,seen=False):
    W.x,W.y=bw(m,mx,my); g.MAPNOW=m; ns.db.taxiSeen[0]=seen or None; ns.leg=None; g.F(300); r=look(); return r
r=at(1421,56.7,13.6); print('Silverpine, second screenshot:',r,'|',ns.travel); assert 'The Sepulcher' in r[0]
r=at(1421,66.2,7.5); print('first in Silverpine:',r); assert 'The Sepulcher' in r[0]
r=at(1421,66.2,7.5,True); print('with other flights read:',r); assert 'The Sepulcher' in r[0]
ns.db.taxi[10]=True; r=at(1421,45.6,42.4,True); print('then on:',r); assert 'Hillsbrad' in r[0] and 'Alterac' not in r[0]
r=at(1424,12,43,True); print('in Hillsbrad:',r); assert 'Tarren Mill' in r[0]
i=next(k for k,v in ns.Taxi.items() if v[5]=='Tarren Mill'); ns.db.taxi[i]=True; g.F(300); r=look(); print('with Tarren Mill:',r); assert 'Arathi' in r[0]
ns.db.taxi[i]=None; ns.db.taxiSeen[0]=True
for mx,my in ((9,44),(14,45),(22.2,46.7),(30,46),(40,46),(50,45),(55,42),(60,40),(66,42)):
    r=at(1424,mx,my,True); print('  %4.1f, %4.1f'%(mx,my),r); assert ('Tarren' in r[0])==(mx<=50 or 'Tarren' in r[0])
g.C_Map.GetBestMapForUnit=lambda *a:1424
print('Arathi, along the road'); up=[]; ns.Alert=lambda t: up.append(t)
i=next(k for k,v in ns.Taxi.items() if v[5]=='Tarren Mill'); ns.db.taxi[i]=True; g.C_Map.GetBestMapForUnit=lambda *a:1417
for mx,my,want in ((20.5,31,'Road to Ham'),(23.9,43,'Road to Ham'),(35,52,'Road to Ham'),(45,58.4,'Road to Ham'),(51,59.9,'Road to Ham'),(53.4,53.3,'Road to Ham'),(65.8,46.4,'Road to Ham'),(74.3,36.6,'Hammerfall')):
    W.x,W.y=bw(1417,mx,my); ns.Refresh(); g.F(300); r=look(); print('  %4.1f, %4.1f'%(mx,my),r); assert want in r[0] and 'Way into' not in r[0]
print('  ',up,'|',ns.Danger()); assert len(up)==1 and ns.Danger()
lua.execute('MP=C_Map.GetBestMapForUnit')
for m in (1424,1417,1424,1417): g.C_Map.GetBestMapForUnit=(lambda m:lambda *a:m)(m); ns.Danger()
assert len(up)==1, up
ns.level=40; assert ns.Danger() is None; ns.level=20
h=next(k for k,v in ns.Taxi.items() if v[5]=='Hammerfall'); ns.db.taxi[h]=True; ns.db.fly=False
g.GetBindLocation=lambda:'Hammerfall'; lua.execute('ZN[1437]="Wetlands"'); ns.Refresh()
print('and on to the Wetlands'); W.x,W.y=bw(1417,74.3,36.6); last=None; path=0
for i in range(900):
    if i%3==0: g.F(130); r=look()
    t=ns.leg
    if t.key!=last: last=t.key; mx=((-866.667-W.y)/36,(-133.333-W.x)/24); print('  %4.1f, %4.1f'%mx,r) if i%4==0 or not t.road else None
    if not t.road: break
    d=math.hypot(t[1]-W.x,t[2]-W.y); q=min(7,d); W.x+=(t[1]-W.x)/max(d,.1)*q; W.y+=(t[2]-W.y)/max(d,.1)*q; path+=q
print('ran',round(path*.9144),'m',r,ns.Danger()); assert 'Wetlands' in r[0] and W.x<-2200
print('first ok')
