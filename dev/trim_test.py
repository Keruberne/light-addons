"""The corners of the game's metal frame are cut in a low window, and whole again in a high one."""
import lupa.lua51 as L
src=open('Lootlight/Menu.lua',encoding='utf8').read(); i=src.index('local CORNERS'); j=src.index('local function wear(p)')
lua=L.LuaRuntime(unpack_returned_tuples=True); trim=lua.execute(src[i:j]+' return trim')
lua.execute('''H=62 function corner() return {h=95,c={0,0,0,1,.5,0,.5,1},GetHeight=function(s) return s.h end,SetHeight=function(s,h) s.h=h end,GetTexCoord=function(s) return unpack(s.c) end,SetTexCoord=function(s,...) s.c={...} end} end
P={f={GetHeight=function() return H end},skin={NineSlice={TopLeftCorner=corner(),TopRightCorner=corner(),BottomLeftCorner=corner(),BottomRightCorner=corner()}}}''')
g=lua.globals(); N=g.P.skin.NineSlice; near=lambda a,b: abs(a-b)<1e-6
for h in(62,58,80,62,300,62):
    g.H=h; trim(g.P); t,b=N.TopLeftCorner,N.BottomRightCorner; T=list(t.c.values()); B=list(b.c.values())
    assert t.h+b.h<=h+19+1e-9 or h==300,(h,t.h,b.h); assert near(T[3],t.h/95) and T[1]==0 and near(B[1],1-b.h/95) and B[3]==1 and B[6]==.5
    if h==300: assert t.h==95 and b.h==95
    print(h,t.h,b.h)
print('trim ok')
