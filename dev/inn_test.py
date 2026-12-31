"""Back at the section's home inn with the Hearthstone set elsewhere: a reminder, once, and only there."""
exec(open('hearth_test.py').read().split("\nlua,g,W,ns=start")[0])
def begin(bind):
    global lua,g,W,ns
    lua,g,W,ns=start('DRUID','Tauren',17); ns.db.paths=False; ns.db.sell=False; g.BIND=bind; ns.db.taxiSeen[1]=True
    ns.Open('horde/02-the-barrens')
    n=next(i for i in range(1,len(ns.steps)+1) for k,x in ns.steps[i].items() if isinstance(k,int) and x.k=='H')
    j=next(i for i in range(n+1,len(ns.steps)+1) for k,x in ns.steps[i].items() if isinstance(k,int) and x.k in('O','C','U') and 'cheyakee' in (x.text or ''))
    W.on[881]=True; W.prog[881]=lua.table(False); ns.db.pos=j; W.c=1; i=ns.Inns['The Crossroads']; W.x,W.y=i[2]+10,i[3]+12; lua.execute('MAPNOW=1413'); ns.Refresh(); g.F(300); return look()
r=begin('Hammerfall'); print(r); print(ns.leg and ns.leg.text, '|', ns.homing and ns.homing.say); assert ns.leg and ns.leg.key.startswith('home') and 'Boorand' in ns.leg.text
W.x+=400; g.F(300); look(); assert not ns.homing; print('gone when away')
W.x-=400; g.F(300); look(); assert ns.homing; g.BIND='The Crossroads'; ns.Bound(); g.F(300); r=look(); print('bound:',r); assert not ns.homing and not (ns.leg and ns.leg.key.startswith('home'))
r=begin('Hammerfall'); assert ns.homing; ns.Skip(); g.F(300); r=look(); print('skipped:',r); assert not ns.homing and not (ns.leg and ns.leg.key.startswith('home'))
begin('Hammerfall'); g.BIND='Barrens Inn Quarter'; ns.Bound(); g.F(300); look(); assert not ns.homing # another name for the same place
begin('The Crossroads'); assert not ns.homing
begin('Hammerfall'); ns.db.setHome=False; g.F(300); W.x+=1; look(); g.F(300); look(); assert not ns.homing; print('off is off')
print('inn ok')
