"""Barrens -> Stonetalon for the sleeping bag: is Sun Rock's flight path picked up on the way?"""
import math
src=open('pass_test.py').read().split("lua,g,W,ns=start")[0]; exec(src)
lua,g,W,ns=start('DRUID','Tauren',16); ns.db.hearth=False; ns.db.sell=False
SR=next((k,v[2],v[3]) for k,v in ns.Taxi.items() if 'Sun Rock' in v[5]); print(SR)
for k,v in ns.Taxi.items():
    if any(n in v[5] for n in ('Crossroads','Orgrimmar','Thunder Bluff','Taurajo','Ratchet')): ns.db.taxi[k]=True
ns.db.taxiSeen[1]=True
W.done[79007]=True; W.on[79192]=True; W.prog[79192]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=1
W.x,W.y=bw(1413,42.2,27.9); last=None; seen=[]; near=1e9
for i in range(1500):
    if i%4==0: g.F(130)
    leg=ns.leg; r=next(r.goal for r in ns.rows.values() if r.state=='open'); t=leg if leg else ns.Points(r)
    k=leg.key if leg else r.text
    if k!=last: seen.append(k); print(k,round(W.x),round(W.y),look()); last=k
    dx,dy=t[1]-W.x,t[2]-W.y; d=math.hypot(dx,dy); near=min(near,math.hypot(W.x-SR[1],W.y-SR[2]))
    if d<6:
        if leg and leg.pick: ns.db.taxi[leg.pick]=True; g.F(130); continue
        if not leg and r.k=='T': break
    W.x+=dx/max(d,.1)*min(6,d); W.y+=dy/max(d,.1)*min(6,d); g.MAPNOW=1442 if W.y>-1000 else 1413
print(seen,'nearest to Sun Rock %d yd'%near)
assert seen==["pass67a","pass67b","pick29","Path into the hills","Stepping Stones"] and near<10, seen
def pick(): r=look(); return ns.leg and ns.leg.pick
ns.db.taxi[29]=None; W.x,W.y=bw(1442,60,75); g.MAPNOW=1442; print('halfway up:',look()); assert pick()==29
ns.Skip(); assert pick() is None; print('skipped:',look())
def at(known,seen):
    global lua,g,W,ns
    lua,g,W,ns=start('DRUID','Tauren',16); ns.db.hearth=False; ns.db.sell=False; ns.db.taxiSeen[1]=seen or None
    if known: ns.db.taxi[29]=True
    W.done[79007]=True; W.on[79192]=True; W.prog[79192]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=1; W.x,W.y=bw(1442,60,75); g.MAPNOW=1442; r=look(); print('has it' if known else 'has it not','| flight map read' if seen else '| not read',r); return ns.leg and ns.leg.pick
assert at(False,True)==29 and at(True,True) is None and at(False,False) is None
def goal(): return next(r.goal for r in ns.rows.values() if r.state=='open').text
at(True,True); W.x,W.y=969,1029; r=look(); print('his screenshot:',r); assert 'Path into the hills' in r[0]
W.x,W.y=1324,731; r=look(); print('past it on the road:',r); assert 'Path into' in r[0]
for i in range(30): W.x=1324-8*i; W.y=728; g.F(20)
r=look(); print('back along the road, 32 yards beside it:',r); assert 'Pocket Litter' in r[0]
at(True,True); W.x,W.y=1207,1230; look(); print('already at the camp:',look()); assert 'Pocket Litter' in look()[0]
W.done[79192]=True; W.on[79192]=None; W.on[79980]=True; W.prog[79980]='all'; W.x,W.y=1206,1259; ns.Refresh(); r=look(); print('the drop:',r); assert 'The drop' in r[0]
W.x,W.y=1216,1296; look(); r=look(); print('on the edge:',r); assert 'Mound of Dirt' in r[0]
at(False,True); ns.Skip(); r=look(); ns.Skip(); print('both skipped:',look()); assert 'Pocket Litter' in look()[0]
print('stone ok')
