"""A place asked for in another addon: the arrow leads there first, then back to the quests."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
test.MOCK+='''
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
lua,g,W,ns=start('DRUID','Tauren',22); W.c=1; W.x,W.y=-2300,-400; ns.db.fly=False
def look():
    g.F(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end'); return strip(g.DE.text),strip(g.DI.text),strip(g.BODY.text)
before=look()[0]
assert not g.PathlightTo(lua.table(name='Nowhere',map=99999,x=1,y=1)) and ns.db.wish is None
assert g.PathlightTo(lua.table(name='Somebody',map=1412,x=46,y=58,npc=True)); a=look(); print(a[:2],a[2][:90]); assert 'Somebody' in a[0] and a[2].startswith('Now to Somebody')
ns.Skip(); b=look(); print(b[0]); assert b[0]==before and ns.db.wish is None
g.PathlightTo(lua.table(name='Somebody',map=1412,x=46,y=58,npc=True)); f=ns.MapBounds(1412); W.x=f[4]+(f[5]-f[4])*.58; W.y=f[2]+(f[3]-f[2])*.46; look(); look(); assert ns.db.wish is None and 'you are there: Somebody' in str(W.said)
print('wish ok')
