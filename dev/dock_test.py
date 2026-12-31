"""The wrong zeppelin: said to who waits at the wrong dock, not to who runs up the ramp below it."""
import test
from test import *
test.MOCK+='''
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end
function SEC() local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end'''
lua,g,W,ns=start('DRUID','Tauren',17); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; g.BAG[2459]=3; ns.Open('miscellaneous/cozy-sleeping-bag'); W.c=1
f=next(v for v in ns.Ships.values() if any(v[e][6]=='Frezza' for e in (2,3))); a=next(f[e] for e in (2,3) if f[e][6]=='Frezza'); W.x,W.y=a[2]-150,a[3]
said=[]; ns.Alert=lambda t: said.append(t)
g.F(300); w=ns.leg.wrong; print(ns.leg.key,'| wrong dock',w[1],w[2])
def sec(n):
    for _ in range(n): g.F(10); g.SEC()
for k in range(3): # up the ramp: past it, on the move, three times round
    for i in range(-3,4): W.x,W.y=w[1]+i*3,w[2]+1; sec(1)
    W.x=w[1]+20; sec(2)
print('running up:',said); assert not said
W.x,W.y=w[1]+2,w[2]; sec(2); assert not said; sec(5); print('waiting there:',said); assert len(said)==1
sec(10); assert len(said)==1
W.x=w[1]+60; g.F(60); sec(2); W.x=w[1]+1; sec(8); assert len(said)==2; print('dock ok')
