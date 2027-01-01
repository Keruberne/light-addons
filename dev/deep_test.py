"""On the hill over a cave: the way in, not "you are there"."""
import re
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
lua,g,W,ns=start('DRUID','Tauren',23); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.fly=False; ns.db.bank=False; ns.db.passing=False
lua.execute('IN=false function IsIndoors() return IN end function F(n) for i=1,n or 400 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) local d=PathlightDigger if d and d.onOnUpdate then d.onOnUpdate(d,1/60) end end end')
W.on[516]=True; W.lines[516]=2; W.prog[516]=lua.table(); ns.Open('horde/05-stonetalon-mountains')
ns.db.pos=next(i for i,s in ns.steps.items() if s.title.startswith('Silverpine Forest: Dalaran')); ns.Refresh()
def at(px,py): W.c=0; W.y=3450-4200*px/100; W.x=1666.67-2800*py/100
T=lambda: [strip(f.text) for f in g.frames.values() if f.text and ('Ravenclaw' in str(f.text) or 'quest area' in str(f.text))]
def look(h): W.now+=6; g.F(); W.now+=6; g.F(); l=ns.leg; print('%-26s'%h,l and l.door and 'to the way in' or l and l.key,'|',ns.Above(ns.Goal,W.x,W.y)); return l
at(57.8,68.3); l=look('on the hill above'); assert l and l.hill and ns.Above(ns.Goal,W.x,W.y)
at(60.1,71.1); l=look('a little from the way in'); assert l and l.door and abs(l[1]+352.4)<1 and abs(l[2]-925.4)<1
at(60.1,72.1); look('at the mouth'); assert not ns.Above(ns.Goal,W.x,W.y); at(59,71); look('inside, the game is silent'); assert not ns.Above(ns.Goal,W.x,W.y)
g.IN=True; l=look('inside'); assert not ns.Above(ns.Goal,W.x,W.y); g.IN=False; at(57.8,68.3); l=look('out again, on the hill'); assert ns.Above(ns.Goal,W.x,W.y) and l and l.hill
print('deep ok')
