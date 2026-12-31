import test
from test import *
exec(open('map_test.py').read().split("def TOG")[0].split("test.MOCK+=MAP")[0].split("from test import *")[1]); test.MOCK+=MAP
LIVE='''local o=C_Map.GetWorldPosFromMapPos local L={1,2479.167,-3675,266.666,-3835.416}
C_Map.GetWorldPosFromMapPos=function(m,v) if m==1412 then return 1,CreateVector2D(L[4]+(L[5]-L[4])*v.y,L[2]+(L[3]-L[2])*v.x) end return o(m,v) end'''
lua,g,W,ns=new('DRUID','Tauren',8); lua.execute(LIVE); g.fire('PLAYER_LOGIN'); g.flush(); ns.db.paths=False
W.x=-2000; W.y=300
def go(title,qs):
    for q,n in qs: W.on[q]=True; W.lines[q]=n; W.prog[q]=lua.table()
    ns.db.pos=next(i for i,s in ns.steps.items() if s.title==title and any(k for k in s.values() if not isinstance(k,(str,bool)) )); ns.Refresh()
    lua.execute('WorldMapFrame.open=1412'); g.MAPTICK(2)
    return [(f.at[3]*f.sc/1002*100,-f.at[4]*f.sc/668*100) for f in g.frames.values() if f.at and f.sc and f.shown and lua.eval('function(f) local a,b=f:GetFrameLevel(),f.cave return f.isCave end')(f)]
lua.execute('''local s=CreateFrame function CreateFrame(...) local f=s(...) local z=f.SetSize f.SetSize=function(o,w,h) if w==14 and h==14 then o.isCave=true end end return f end''')
c=go('Sharing the Land',[(745,3)]); print('Palemane Rock entrance at',c); assert len(c)==1 and 32<c[0][0]<38 and 60<c[0][1]<68
ns.db.caves=False; ns.Refresh(); g.MAPTICK(2); assert not go('Sharing the Land',[]); ns.db.caves=True
for q in(745,): W.on[q]=None
c=go('Dwarven Digging',[(746,1)]); assert not c; print('dig site: none')
n=lua.eval('#NS.Mouths'); print(n); 
bad=lua.eval('''(function() local b=0 for id in pairs(NS.G) do for _,s in ipairs(NS.Parse(id)) do for j=1,#s do for _,m in ipairs(s[j].mouths or {}) do if not NS.Mouths[m] then b=b+1 end end end end end return b end)()'''); assert bad==0
print('cave ok')
