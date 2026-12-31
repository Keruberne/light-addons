from test import *
import math
def mk():
    r=start('WARLOCK','Orc',21); lua=r[0]
    lua.execute('''GH=false function UnitIsGhost() return GH end INST=false function IsInInstance() return INST end CP=nil
C_Map.GetBestMapForUnit=function() return 1413 end C_DeathInfo={GetCorpseMapPosition=function() return CP end}
A=PathlightArrow; local up=A.onOnUpdate for i=1,60 do local n,v=debug.getupvalue(up,i); if n=="tex" then T=v elseif n=="dist" then D=v elseif n=="dest" then N=v end end
function F(n) for i=1,n do A.onOnUpdate(A,1/30) end end''')
    return r
lua,g,W,ns=mk(); G=lua.eval
W.c=1;W.x=-1000;W.y=-2500; lua.execute('NS.Refresh() F(80)'); normal=G('N.text'); print('alive:',normal)
g.fire('PLAYER_DEAD'); g.flush(); lua.execute('F(80)'); assert G('N.text')==normal   # not released yet
W.x=-900; g.GH=True; g.fire('PLAYER_ALIVE'); g.flush(); lua.execute('F(80)')
print('ghost:',G('N.text'),G('D.text'),ns.travel); assert G('N.text')=='Your corpse' and G('D.text')=='91 m'
assert abs(abs((G('T.rot')+math.pi)%(2*math.pi)-math.pi)-math.pi)<.01
assert ns.near is None and ns.leg is None
ns.db.corpse=False; ns.Refresh(); lua.execute('F(80)'); assert G('N.text')!='Your corpse'
ns.db.corpse=True; ns.Refresh(); lua.execute('F(80)'); assert G('N.text')=='Your corpse'
g.GH=False; g.fire('PLAYER_UNGHOST'); g.flush(); lua.execute('F(80)'); print('back:',G('N.text'),ns.travel); assert G('N.text')==normal
# dungeon death: place from the game's map, which comes late
g.INST=True; g.fire('PLAYER_DEAD'); g.INST=False; g.GH=True; g.fire('PLAYER_ALIVE')
lua.execute('for i=1,4 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end'); assert not G('A.shown')
lua.execute('CP=CreateVector2D(.5,.3)'); g.flush(); lua.execute('F(80)'); assert G('A.shown') and G('N.text')=='Your corpse'; print('dungeon:',G('D.text'))
g.GH=False; g.fire('PLAYER_UNGHOST'); g.flush(); lua.execute('F(80)'); assert G('N.text')==normal
print('corpse ok')
