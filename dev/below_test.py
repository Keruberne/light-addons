"""Apothecary Zamah in the cave under Spirit Rise: the way down first, and said under the arrow."""
exec(open('hearth_test.py').read().split("\nlua,g,W,ns=start")[0])
lua,g,W,ns=start('DRUID','Tauren',17); ns.db.paths=False; ns.db.sell=False; ns.db.setHome=False; ns.db.taxiSeen[1]=True
lua.execute('ROOM="High Rise" function GetMinimapZoneText() return ROOM end')
ns.Open('horde/02-the-barrens'); W.on[853]=True; W.prog[853]='all'
j=next(i for i in range(1,len(ns.steps)+1) for k,x in ns.steps[i].items() if isinstance(k,int) and x.k=='T' and x.q==853); ns.db.pos=j; W.c=1
fly=lambda: [r.state for r in ns.rows.values() if r.goal.text=='Fly to Thunder Bluff']
W.x,W.y=-407,-2645; g.MAPNOW=1413; ns.Refresh(); g.F(300); print('from the Crossroads:',look(),fly()); assert fly()==['info']
W.x,W.y=-1190,30; g.MAPNOW=1456; ns.Refresh(); g.F(300); r=look(); print('landed:',r,fly()); assert fly()!=['info'] and 'Way down' in r[0] and 'Zamah is in the cave' in r[2]
W.x,W.y=-1040,212; g.F(300); r=look(); assert 'Way down' in r[0]
g.ROOM='The Pools of Vision'; W.x,W.y=-1049,221; g.F(300); r=look(); print('inside:',r); assert 'Apothecary Zamah' in r[0] and 'under Spirit Rise' in r[0]
print('below ok')
