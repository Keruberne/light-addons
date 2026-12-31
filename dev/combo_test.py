"""Combolight: the lights for a rogue and a cat, also with a number the game hides; nothing at all for anybody else."""
import lupa.lua51 as L
from test import MOCK
def new(cls,form=None,db=None):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); g.CLS=cls; g.FORM=form
    lua.execute('''NS={} CP=0 EN=60 TARGET=nil ATTACK=true DEAD=false SAW={} SETS={}
    function UnitClass() return CLS,CLS end function GetShapeshiftFormID() return FORM end function UnitExists(u) return TARGET~=nil end function UnitCanAttack() return ATTACK end function UnitIsDead() return DEAD end
    function GetComboPoints(a,b) if a~="player" or b~="target" then error("wrong") end return CP end function UnitPower() return EN end function UnitPowerMax() return 100 end
    SECRET=newproxy(true) getmetatable(SECRET).__index=function() error("looked into a secret") end getmetatable(SECRET).__lt=function() error("compared") end
    local ty=type function type(v) if v==SECRET then return "number" end return ty(v) end function issecretvalue(v) return rawequal(v,SECRET) end
    local mk=CreateFrame function CreateFrame(k,n,p,...) local f=mk(k,n,p,...) if k=="StatusBar" then f.SetMinMaxValues=function(s,a,b) s.lo,s.hi=a,b end f.SetValue=function(s,v) s.v=v end f.SetStatusBarTexture=function(s,t) s.tx=t end SETS[#SETS+1]=f end f.EnableMouse=function(s,v) s.mouse=v end f.GetFrameLevel=function() return 1 end return f end''')
    for f in('Menu','Svenska','UI'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Combolight",NS) end')(open('Combolight/%s.lua'%f,encoding='utf8').read(),f)
    if db: g.CombolightDB=lua.table_from(db)
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g,g.NS
def lit(g): # how many burn, and whether all are hot
    n=h=0
    for b in g.SETS.values():
        if not b.tx or 'Combolight' not in b.tx: continue
        on=b.v>=b.hi; assert on or b.v<=b.lo,(b.v,b.lo,b.hi)
        if b.tx.endswith('orb'): n+=on
        else: h+=on
    return n,h
for cls in('MAGE','HUNTER','WARLOCK'):
    lua,g,ns=new(cls); assert not g.CombolightFrame and len(list(g.LightMenu.list.values()))==0; g.Combolight_OnCompartment()
lua,g,ns=new('ROGUE'); bar=g.CombolightFrame; assert not bar.shown and not bar.mouse
g.TARGET=1; g.fire('PLAYER_TARGET_CHANGED'); assert bar.shown and lit(g)==(0,0)
for n in range(1,6): g.CP=n; g.fire('UNIT_POWER_FREQUENT','player','COMBO_POINTS'); assert lit(g)==(n,5 if n==5 else 0),(n,lit(g))
g.CP=0; g.fire('UNIT_POWER_UPDATE','player','COMBO_POINTS'); assert lit(g)==(0,0)
g.ATTACK=False; g.fire('PLAYER_TARGET_CHANGED'); assert not bar.shown # a friend
g.ATTACK=True; g.DEAD=True; g.fire('PLAYER_TARGET_CHANGED'); assert not bar.shown
g.DEAD=False; g.TARGET=None; g.fire('PLAYER_TARGET_CHANGED'); assert not bar.shown; ns.db.always=True; ns.Refresh(); assert bar.shown; ns.db.always=False
# hidden numbers go straight through, nothing looks at them
g.TARGET=1; ns.db.number=True; ns.db.energy=True; g.CP=g.SECRET; g.EN=g.SECRET; g.fire('PLAYER_TARGET_CHANGED'); g.fire('UNIT_POWER_FREQUENT','player','ENERGY')
assert lua.eval('(function() for _,b in ipairs(SETS) do if not rawequal(b.v,SECRET) then return false end end return #SETS==11 end)()'); print('secret ok'); g.CP=2; g.EN=40; g.fire('UNIT_POWER_FREQUENT','player','ENERGY'); assert lit(g)==(2,0) and [b.v for b in g.SETS.values() if 'StatusBar' in (b.tx or '')]==[40]
# the options: the lights show to be moved, and take the mouse only then
g.TARGET=None; g.fire('PLAYER_TARGET_CHANGED'); assert not bar.shown; ns.ToggleOptions(); o=g.CombolightOptions
if not bar.shown: o.onOnShow(o)
assert bar.shown and bar.mouse and lit(g)==(3,0); o.shown=False; o.onOnHide(o); assert not bar.shown and not bar.mouse
# a druid: only as a cat
lua,g,ns=new('DRUID'); g.TARGET=1; g.fire('PLAYER_TARGET_CHANGED'); assert not g.CombolightFrame.shown
g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); assert not g.CombolightFrame.shown; g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); assert g.CombolightFrame.shown
lua.execute('local t=os.clock() for i=1,20000 do fire("UNIT_POWER_FREQUENT","player","ENERGY") end US=(os.clock()-t)/20000*1e6'); print('%.1f us each time'%g.US)
g.LightMenu.Speak(True); assert ns.T('Energy bar below')=='Energimätare under'
print('combo ok')
