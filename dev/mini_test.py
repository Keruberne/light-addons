"""The pin on the minimap: north is up, east is right; also when the minimap turns with the player."""
import math,test
from test import *
test.MOCK+='''
RAD=233 ROT="0" C_Minimap={GetViewRadius=function() return RAD end} C_CVar=C_CVar or {} C_CVar.GetCVar=function(k) if k=="rotateMinimap" then return ROT end end
FACE=0 GetPlayerFacing=function() return FACE end
C_Map.GetBestMapForUnit=function() return 1442 end
Minimap=CreateFrame("Frame","Minimap") Minimap.GetWidth=function() return 200 end Minimap.GetFrameLevel=function() return 2 end
local mk=CreateFrame function CreateFrame(t,n,p,...) local f=mk(t,n,p,...) if p==Minimap then MINI=f f.SetPoint=function(s,...) s.at={...} end end return f end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.passes=False
W.done[79007]=True; W.on[79192]=True; W.prog[79192]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=1
TX,TY=1213.65,760.2
def at(n,w,face=0):
    g.FACE=face; W.x,W.y=TX-n,TY-w; ns.MiniStale(); g.F(130); m=g.MINI; return (round(m.at[4],1),round(m.at[5],1)) if m and m.shown else None
print('where he stood, 105 m past it:',at(-110,30)); r=at(-110,30); assert r[0]<0 and r[1]<0 and abs(r[1]+110/233*100)<1
assert at(100,0)[1]>40 and at(0,-100)[0]>40 # north is up, east is right
assert at(400,0) is None
g.ROT='1'; lua.execute('for _,f in ipairs(frames) do if f.ev and f.ev.CVAR_UPDATE and f.onOnEvent then f.onOnEvent(f,"CVAR_UPDATE") end end')
r=at(0,100,math.pi/2); print('turned west, the place to the west:',r); assert abs(r[0])<1 and r[1]>40 # ahead is up
r=at(100,0,math.pi/2); assert r[0]>40 and abs(r[1])<1 # north is to the right when facing west
ns.db.miniPin=False; assert at(50,0) is None; ns.db.miniPin=True; assert at(50,0)
g.PathlightArrow.onOnHide(g.PathlightArrow); assert not g.MINI.shown
g.C_Minimap=None; print('mini ok')
