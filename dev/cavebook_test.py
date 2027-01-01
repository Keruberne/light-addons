"""The library book in the outer cave of the Wailing Caverns: in at the mouth, along the cave to its far end; Skip and Back; the sign on the map.
And somebody on the hill above that cave isn't looked for inside it."""
import re,math
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
lua,g,W,ns=start('DRUID','Tauren',24)
for k in('paths','hearth','sell','bank','fly'): ns.db[k]=False
lua.execute('IN=false function IsIndoors() return IN end function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) local d=PathlightDigger if d and d.onOnUpdate then d.onOnUpdate(d,1/60) end end end')
for q in (1486,959,1491,1487,865,870,877,880,1489,1490,914,962): W.done[q]=True
W.on[6981]=True; W.prog[6981]='all'; W.lines[6981]=1; W.c=1
def turn(): return lua.eval('(function() for i=1,80 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="bearing" then return v end end end)()')
def walk(stop,most=500):
    went=0; jump=0; b0=None
    for i in range(most):
        g.F(25); l=ns.leg
        if stop(l): break
        b=turn()
        if b is not None and b0 is not None: jump=max(jump,abs((b-b0+math.pi)%(2*math.pi)-math.pi))
        b0=b; d=math.dist((W.x,W.y),(l[1],l[2]))
        if d>.1: k=min(1,3/d); W.x+=(l[1]-W.x)*k; W.y+=(l[2]-W.y)*k; went+=min(3,d)
    return went,round(math.degrees(jump))
# the book: outside to the mouth, also when standing above it for long
ns.db.books=True; W.x,W.y=-850,-2038; ns.Open('dungeon/wailing-caverns'); ns.Refresh(); g.F(300); l=ns.leg; print(strip(l.text),l.key); assert l.key=='down63' and 'Secrets of the Dreamers' in l.text and 'go in here' in l.text
W.t=(W.t or 0) if hasattr(W,'t') else 0
t=ns.travel; print(t); assert 'far end of the cave' in t
g.IN=True; W.x,W.y=-838,-2044; g.F(200); l=ns.leg; print(l and (l.key,strip(l.text))); assert l.cave and l.key.startswith('cave63') and l.key.endswith('i')
a=walk(lambda l: not (l and l.cave)); print('to the book: %d yards, largest turn in 0.4 s %d degrees'%a, round(W.x),round(W.y)); assert math.dist((W.x,W.y),(-620,-2375))<25 and 500<a[0]<900
# Skip, and Back again
assert ns.SkipPath(); ns.Refresh(); g.F(300); assert ns.leg and 'Way out' in ns.leg.text,ns.leg and ns.leg.text
ns.Back(); g.F(300); assert not(ns.leg and 'Way out' in (ns.leg.text or '')) and ns.book; print('back:',ns.book.title)
# without it: out of the cave, although she stands right above
ns.SkipPath(); ns.Refresh(); g.F(300); a=walk(lambda l: not (l and l.cave)); print('out: %d yards, largest turn %d degrees'%a,round(W.x),round(W.y)); assert math.dist((W.x,W.y),(-840,-2042))<14
# the words for her
g.IN=False; ns.Refresh(); txt=' '.join(strip(str(v)) for v in [lua.eval('(function() local o="" for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if type(v)=="table" and v.text then o=o..tostring(v.text).."\\n" end end return o end)()')]); assert 'on top of the mountain' in txt
# on the map: only those still missing
n=lambda:{b.title for b in ns.BooksOn(1413).values()}; print(n()); assert 'Secrets of the Dreamers' in n(); W.done[78143]=True; assert 'Secrets of the Dreamers' not in n(); W.done[78143]=None
b=next(b for b in ns.BooksOn(1413).values() if b.item==209846); ns.noBook=lua.table(); ns.noBook[209846]=True; assert ns.BookTo(b) and ns.db.wish.name=='Secrets of the Dreamers' and not ns.noBook[209846]
ns.db.bookPins=False; assert not n()
print('cavebook ok')
