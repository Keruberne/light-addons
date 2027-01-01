import test
from test import *
MAP='''
CAN={w=1002,h=668,es=0.5}
WorldMapFrame={open=1413,GetMapID=function(s) return s.open end,GetCanvas=function() return CV end}
CV=setmetatable({GetWidth=function() return CAN.w end,GetHeight=function() return CAN.h end,GetEffectiveScale=function() return CAN.es end,GetFrameLevel=function() return 100 end},{__index=function() error("wrote or read something unexpected on the map") end,__newindex=function() error("wrote on the map") end})
UIParent.GetEffectiveScale=function() return 1 end
C_Map.OpenWorldMap=function(m) OPENED=m end
local mk=CreateFrame
function CreateFrame(...) local f=mk(...); f.GetFrameLevel=function() return 5100 end
 f.SetScale=function(s,v) s.sc=v end f.SetPoint=function(s,p,r,rp,x,y) s.at={p,r,x,y} end f.SetParent=function(s,p) s.par=p end return f end
function STATE() local o={} for _,f in ipairs(frames) do if f.at and f.at[2]==CV and f.sc then if f.shown then o[#o+1]={big=f.at[1]=="BOTTOM",x=f.at[3]*f.sc/CAN.w*100,y=-f.at[4]*f.sc/CAN.h*100,sc=f.sc,label=f.label and f.label.text} end end end return o end
function MAPTICK(n) for _,f in ipairs(frames) do if f.par==CV and f.onOnUpdate then for i=1,n or 1 do f.onOnUpdate(f,0.11) end HOST=f end end end
'''
test.MOCK+=MAP
def TOG(): ns.db.map=not ns.db.map; ns.Refresh()
def pins(): return [(p.big,round(p.x,2),round(p.y,2),p.sc,p.label) for p in g.STATE().values()]
lua,g,W,ns=start('WARLOCK','Orc',21); ns.db.paths=False; ns.db.bookPins=False; ns.Refresh()
row=next(x for x in ns.rows.values() if x.state=='open'); print('step place',row.goal.mapf,row.goal.pts)
g.MAPTICK(); print(pins()); p=[p for p in pins() if p[0]][0]
want=[float(v) for v in row.goal.pts.split(';')[0].split(',')]; assert abs(p[1]-want[0])<.15 and abs(p[2]-want[1])<.15
lua.execute('CAN.es=1.5'); g.MAPTICK(); q=[p for p in pins() if p[0]][0]; assert abs(q[3]-1/1.5)<1e-6 and abs(q[1]-p[1])<.02; print('zoom ok')
lua.execute('WorldMapFrame.open=1414'); g.MAPTICK(); print('continent',pins()); assert pins()
lua.execute('WorldMapFrame.open=1420'); g.MAPTICK(); assert not pins(); print('other continent: none')
lua.execute('WorldMapFrame.open=947'); g.MAPTICK(); assert not pins()
lua.execute('WorldMapFrame.open=1413'); TOG(); g.MAPTICK(); assert not pins(); TOG(); g.MAPTICK(); assert pins()
ns.OpenMap(); assert g.OPENED==1413
g.SlashCmdList.PATHLIGHT(''); g.MAPTICK(); assert not pins(); g.SlashCmdList.PATHLIGHT('')
g.InCombatLockdown=lambda:True; g.OPENED=None; ns.OpenMap(); assert g.OPENED is None; g.InCombatLockdown=None
# kill quest with several places: the nearest gets the pin, the rest dots
W.on[899]=True; W.lines[899]=1; W.prog[899]=lua.table(); ns.Scan(); r=next(x for x in ns.rows.values() if x.state=='open'); print(r.goal.text,r.goal.pts); lua.execute('CAN.es=0.5'); g.MAPTICK(); [print('  ',x) for x in pins()]
lua.execute('local n=0; for _,f in ipairs(frames) do if f.Hide then end end; local d=NS.MapBounds; local c=0; NS.MapBounds=function(...) c=c+1 return d(...) end; MAPTICK(300); IDLE=c'); print('redraws in 30 s with the map open and nothing changing:',g.IDLE)

# the pass to the next zone: an arrow in it, turned the way to go
import math
lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
W.done[79007]=True; W.on[79192]=True; W.prog[79192]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c,W.x,W.y=1,-300,-1650
lua.execute("""C_Map.GetBestMapForUnit=function() return ZONE or 1413 end C_Map.GetMapInfo=function(m) return {name="Map"..m} end function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end
 function WAYS() local o={} for _,f in ipairs(frames) do if f.at and f.at[2]==CV and f.shown and f.label and (f.label.text or ""):find("^To ") then o[#o+1]={x=f.at[3]*f.sc/CAN.w*100,y=-f.at[4]*f.sc/CAN.h*100,rot=f.tex.rot,label=f.label.text} end end return o end""")
lua.execute('WorldMapFrame.open=1413 CAN.es=0.5'); g.F(); g.MAPTICK(3); v=[(round(a.x,1),round(a.y,1),round(math.degrees(a.rot)),a.label) for a in g.WAYS().values()]; print('pass on the Barrens map:',v); assert len(v)==1 and 'Map1442' in v[0][3] and 60<v[0][2]<90
lua.execute('WorldMapFrame.open=1414'); g.MAPTICK(3); assert len(g.WAYS())==1
lua.execute('ZONE=1441 W.x,W.y=-5000,-2000 WorldMapFrame.open=1414'); g.F(); g.MAPTICK(3); v=[a.label for a in g.WAYS().values()]; print('from Thousand Needles:',v); assert 2<=len(v)<=3
lua.execute('ZONE=1442 W.x,W.y=300,300'); g.F(); g.MAPTICK(3); assert len(g.WAYS())==0
print('pass arrow ok')

# the tunnel into Loch Modan: its door marked, and dots along the way through the rock
lua,g,W,ns=start('DRUID','Tauren',17); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; g.BAG[2459]=3; g.GetBindLocation=lambda:'Hammerfall'; ns.Open('miscellaneous/cozy-sleeping-bag'); W.c,W.x,W.y=0,-4085,-2618
lua.execute("""C_Map.GetBestMapForUnit=function() return ZONE or 1437 end C_Map.GetMapInfo=function(m) return {name="Map"..m} end function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end
 function MARKS(way) local o={} for _,f in ipairs(frames) do if f.at and f.at[2]==CV and f.shown and (way and f.label and (f.label.text or ""):find("^To ") or not way and not rawget(f,"label") and rawget(f,"tex")) then o[#o+1]={f.at[3]*f.sc/CAN.w*100,-f.at[4]*f.sc/CAN.h*100} end end return o end
 WorldMapFrame.open=1437 CAN.es=0.5""")
g.F(); g.MAPTICK(3); sh=lambda t:[(round(a[1],1),round(a[2],1)) for a in t.values()]
v,d=sh(g.MARKS(True)),sh(g.MARKS(False)); print('Wetlands map: door',v,'| dots',len(d),d); assert abs(v[0][0]-53.9)<.3 and abs(v[0][1]-70.3)<.3 and len(d)>8
print('map tunnel ok')

# in Orgrimmar: a pin at the gate to go out by, and dots along the streets to it
lua,g,W,ns=start('DRUID','Tauren',23); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.books=False; ns.db.setHome=False; W.c,W.x,W.y=1,1680,-4330
lua.execute("""function UnitOnTaxi() return false end C_Map.GetBestMapForUnit=function() return 1454 end C_Map.GetMapInfo=function(m) return {name="Map"..m} end function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end
 function FIRST() for _,f in ipairs(frames) do if f.at and f.at[1]=="BOTTOM" and f.at[2]==CV and f.shown and f.label and (f.label.text or ""):find("Way out") then return f.at[3]*f.sc/CAN.w*100,-f.at[4]*f.sc/CAN.h*100,f.label.text end end end
 function DOTS() local n=0 for _,f in ipairs(frames) do if f.at and f.at[2]==CV and f.shown and not rawget(f,"label") and rawget(f,"tex") then n=n+1 end end return n end WorldMapFrame.open=1454 CAN.es=0.5""")
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; g.BAG[2459]=3; ns.Open('miscellaneous/cozy-sleeping-bag')
g.F(); print(ns.leg and ns.leg.text); g.MAPTICK(3); f=g.FIRST(); print('gate',f,'dots',g.DOTS()); assert f and 'Orgrimmar' in f[2] and g.DOTS()>5
ns.OpenMap(); assert g.OPENED==1454
print('way out ok')

# library books still missing: a small book on the map, a click leads there, and one that is handed in goes away
lua,g,W,ns=start('DRUID','Tauren',24); lua.execute('WorldMapFrame.open=1413 function BK() local o={} for _,f in ipairs(frames) do if f.shown and f.book and f.at then o[#o+1]=f end end return o end'); W.c,W.x,W.y=1,-440,-2590
lua.execute('TIP="" GameTooltip=setmetatable({SetText=function(s,t) TIP=TIP..t end,AddLine=function(s,t) TIP=TIP.."/"..t end},{__index=function() return function() end end})')
ns.Refresh(); g.MAPTICK(3); b=list(g.BK().values()); print([(x.book.title,round(x.at[3]*x.sc/10.02,1),round(-x.at[4]*x.sc/6.68,1)) for x in b]); assert len(b)==3
x=next(x for x in b if x.book.item==209846); x.onOnEnter(x); print(g.TIP); assert 'far end of the cave' in g.TIP; x.onOnMouseUp(x); assert ns.db.wish.name=='Secrets of the Dreamers'; W.done[78143]=True; ns.Refresh(); g.MAPTICK(3); assert len(g.BK())==2
ns.db.bookPins=False; ns.Refresh(); g.MAPTICK(3); assert len(g.BK())==0
print('books on the map ok')
