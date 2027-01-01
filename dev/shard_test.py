"""The Glowing Shard: once it is found, its note goes away and the way leads to Ratchet, not back to the dungeon. And a name of three letters has a face."""
import re,math
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
lua,g,W,ns=start('DRUID','Tauren',24); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.bank=False; ns.db.books=False; ns.db.prequests=True
assert lua.eval('NS.Face')('Tal')==2098 and not lua.eval('NS.Face')('')
F=lua.eval('NS.F[1456]'); W.c=1; W.x,W.y=-1197,30
for q in (1486,959,1491,1487,962,6981): W.on[q]=True; W.lines[q]=1 if q!=1487 else 4; W.prog[q]='all'
W.prog[6981]=lua.table()
for q in(865,870,877,880,1489,1490,914): W.done[q]=True
ns.Open('dungeon/wailing-caverns'); ns.Refresh(); ns.Refresh()
def see(h):
    ns.Refresh(); rows=[(r.goal.k,r.goal.q,r.state,r.goal.text) for r in ns.rows.values()]; print(h,'|',ns.cur,ns.steps[ns.cur].title); [print('  ',r) for r in rows]; return ns.steps[ns.cur].title,rows
t,rows=see('in the city'); assert t=='Hand in: Thunder Bluff' and ('T',962) in [x[:2] for x in rows]
W.on[962]=None; W.done[962]=True; g.fire('QUEST_TURNED_IN',962); g.flush()
t,rows=see('after it'); assert t=='Hand in: The Barrens' and rows[0][1]==6981 and not any('If it drops' in (r[3] or '') for r in rows)
W.on[962]=True; W.done[962]=None; W.x,W.y=-900,-3750; ns.turnedIn[962]=None; t,rows=see('in Ratchet'); assert t=='Hand in: The Barrens'
# beside him: his button, and his name in the list
W.x,W.y=-905,-3765; ns.Refresh(); lua.execute('for i=1,60 do PathlightArrow.onOnUpdate(PathlightArrow,1/30) end'); print('button:',ns.near); assert ns.near=='Sputtervalve'
x=next(r for r in ns.rows.values() if r.goal.q==6981 and r.goal.k=='O'); assert x.goal.npc=='Sputtervalve'
print('shard ok')
