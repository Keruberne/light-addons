from test import *
import math
lua,g,W,ns=start('WARLOCK','Scourge',21); ns.db.paths=False
lua.execute('''A=PathlightArrow; T=nil; local up=A.onOnUpdate; assert(up)
for i=1,40 do local n,v=debug.getupvalue(up,i); if n=="tex" then T=v elseif n=="dist" then D=v end end
for _,r in pairs(NS.rows) do if r.state=="open" then P=NS.Points(r.goal) break end end
W.c=P.c; W.x=P[1]-100; W.y=P[2]; W.f=0; function F(n,dt) for i=1,n do A.onOnUpdate(A,dt or 1/60) end end''')
G=lua.eval
def ang(): return (G('T.rot')+math.pi)%(2*math.pi)-math.pi
lua.execute('F(1)'); assert abs(ang())<1e-6; print('ahead', G('D.text'))
lua.execute('W.f=1; F(1)'); assert abs(ang()+1)<1e-6           # camera turn: same frame
lua.execute('W.f=0; W.x=P[1]; W.y=P[2]-50; F(1)'); a=ang(); lua.execute('F(90)'); print('eased',round(a,3),'->',round(ang(),3)); assert 0<a<1.5 and abs(ang()-math.pi/2)<0.01
assert G('D.text')=='45 m',G('D.text')
lua.execute('F(60); C=0; local s=T.SetRotation; T.SetRotation=function(...) C=C+1 return s(...) end; F(100)'); print('redraws while still',G('C'))
lua.execute('local o=NS.Refresh; NS.Refresh(); F(1)'); assert abs(ang()-math.pi/2)<0.01   # quest update does not make it jump
prev=None; m=0
for i in range(200):
    lua.execute('W.y=W.y+0.12; W.x=W.x-0.05; F(1)'); a=ang()
    if prev is not None: m=max(m,abs((a-prev+math.pi)%(2*math.pi)-math.pi))
    prev=a
print('largest jump per frame while running %.3f rad'%m)
lua.execute('W.c=9; F(1)'); assert G('D.text')=='Other continent'; lua.execute('W.c=P.c; F(40)'); assert ' m' in G('D.text')
lua.execute('W.f=nil; F(2); W.f=0; F(40)'); assert ' m' in G('D.text')
lua.execute('local t=os.clock(); for i=1,50000 do W.x=W.x+0.1; W.f=W.f+0.01; A.onOnUpdate(A,1/60) end TM=(os.clock()-t)/50000*1e6'); print('per frame %.1f us'%G('TM'))
lua.execute('NS.db.arrow=not NS.db.arrow; NS.Refresh()'); assert not G('A.shown'); lua.execute('NS.db.arrow=not NS.db.arrow; NS.Refresh()'); assert G('A.shown')
