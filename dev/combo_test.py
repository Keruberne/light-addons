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
g.TARGET=1; ns.db.number=True; ns.db.energy=True; g.CP=g.SECRET; g.EN=g.SECRET; g.fire('PLAYER_TARGET_CHANGED'); g.fire('UNIT_POWER_FREQUENT','player','ENERGY'); g.flush()
assert lua.eval('(function() for _,b in ipairs(SETS) do if not rawequal(b.v,SECRET) then return false end end return #SETS==11 end)()'); print('secret ok'); g.CP=2; g.EN=40; g.fire('UNIT_POWER_FREQUENT','player','ENERGY'); g.fire('UNIT_POWER_FREQUENT','player','ENERGY'); g.flush(); assert lit(g)==(2,0) and [b.v for b in g.SETS.values() if 'StatusBar' in (b.tx or '')]==[40]
# the options: the lights show; they take the mouse and can be dragged only without the lock
g.TARGET=None; g.fire('PLAYER_TARGET_CHANGED'); assert not bar.shown; ns.ToggleOptions(); o=g.CombolightOptions
if not bar.shown: o.onOnShow(o)
assert bar.shown and not bar.mouse and lit(g)==(3,0); o.shown=False; o.onOnHide(o); assert not bar.shown
ns.db.lock=False; ns.Lock(); ns.Refresh(); assert bar.shown and bar.mouse and lit(g)==(3,0); g.TARGET=1; lua.execute('function UnitAffectingCombat() return true end'); g.CP=2; g.fire('PLAYER_REGEN_DISABLED'); assert bar.shown and lit(g)==(2,0) # in a fight the real ones
lua.execute('UnitAffectingCombat=nil'); g.TARGET=None; ns.db.lock=True; ns.Lock(); ns.Refresh(); assert not bar.shown and not bar.mouse
# a druid: only as a cat
lua,g,ns=new('DRUID'); g.TARGET=1; g.fire('PLAYER_TARGET_CHANGED'); assert not g.CombolightFrame.shown
g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); assert not g.CombolightFrame.shown; g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); assert g.CombolightFrame.shown
lua.execute('local t=os.clock() for i=1,20000 do fire("UNIT_POWER_FREQUENT","player","ENERGY") end US=(os.clock()-t)/20000*1e6'); print('%.1f us each time'%g.US)
g.LightMenu.Speak(True); assert ns.T('Energy bar below')=='Energimätare under'
# a druid's mana: the game says by our curve whether it is enough to change
lua,g,ns=new('DRUID',5)
lua.execute("""PCT=1 FIGHT=false REST=false KNOWN={[5487]=true,[768]=true} Enum=Enum or {} Enum.LuaCurveType={Step=1} function IsPlayerSpell(i) return KNOWN[i] or false end function UnitAffectingCombat() return FIGHT end function IsResting() return REST end function UnitIsDeadOrGhost() return false end
 C_Spell={GetSpellName=function(i) return ({[5487]="Bear Form",[768]="Cat Form",[774]="Rejuvenation",[8921]="Moonfire"})[i] end,GetSpellTexture=function() return 1 end,IsSpellUsable=function() return not SHORT,SHORT or false end,
  GetSpellPowerCost=function(s) return ({[5487]={{type=0,cost=300}},[768]={{type=0,cost=300}},Rejuvenation={{type=0,cost=80}},Moonfire={{type=0,cost=100}}})[s] end}
 C_CurveUtil={CreateCurve=function() local p={} return {SetType=function() end,AddPoint=function(_,x,y) p[#p+1]={x,y} end,At=function(_,x) local r=p[1][2] for _,q in ipairs(p) do if x>=q[1] then r=q[2] end end return r end} end}
 function UnitPowerMax() return 1000 end function UnitPowerPercent(u,k,m,c) assert(u=="player" and k==0) return c:At(PCT) end
 SIGN={} for _,f in ipairs(frames) do if rawget(f,"icon") and rawget(f,"text") then SIGN[#SIGN+1]=f f.SetAlpha=function(s,a) s.alpha=a end end end""")
red,yel=g.SIGN[1],g.SIGN[2]; M=g.CombolightMana
def at(p,e='UNIT_POWER_UPDATE'): g.PCT=p; g.fire(e,'player'); return M.shown,red.alpha,yel.alpha
g.fire('UPDATE_SHAPESHIFT_FORM'); assert at(.9)==(True,0,0) and at(.41)==(True,0,0) and at(.35)==(True,0,1) and at(.3)==(True,0,1) and at(.29)==(True,1,0),at(.29)
assert red.text.text=='No mana to change back' and not g.CombolightFrame.shown
g.FORM=None; g.fire('UPDATE_SHAPESHIFT_FORM'); assert not M.shown; g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); assert at(.35)==(True,0,1) and yel.text.text=='Last mana for Bear Form: change now' and at(.1)==(True,1,0) and red.text.text=='No mana for Bear Form'
g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); g.FORM=None; g.fire('UPDATE_SHAPESHIFT_FORM'); assert red.text.text=='No mana for Cat Form' # the last one used
g.FIGHT=False; g.FORM=5; g.REST=True; g.fire('PLAYER_UPDATE_RESTING'); assert not M.shown; g.REST=False; g.fire('PLAYER_UPDATE_RESTING'); assert M.shown
lua.execute('C_CurveUtil=nil SHORT=true'); g.fire('UPDATE_SHAPESHIFT_FORM'); assert (red.alpha,yel.alpha)==(1,0); g.SHORT=False; assert at(.1)==(True,0,0) # without curves
ns.db.forms=False; ns.Refresh(); assert not M.shown; ns.ToggleOptions(); g.CombolightOptions.onOnShow(g.CombolightOptions); assert not M.shown; ns.db.forms=True; ns.Refresh(); assert M.shown and red.alpha==1
# the warning has a place of its own, and comes back below the lights
g.CombolightOptions.shown=False; ns.db.lock=False; ns.Lock(); ns.Refresh(); assert M.shown and M.mouse
lua.execute('UIParent.GetCenter=function() return 960,540 end CombolightMana.GetCenter=function() return 700,400 end'); M.onOnDragStart(M); M.onOnDragStop(M); assert (ns.db.manaAt[1],ns.db.manaAt[2])==(-260,-140) and ns.db.at is None
ns.Place(True); ns.Refresh(); assert ns.db.manaAt is None; ns.db.lock=True; ns.Lock(); assert not M.mouse
lua.execute('KNOWN={}'); g.CombolightOptions.shown=False; g.FORM=None; g.FIGHT=True; lua2,g2,n2=new('DRUID'); assert not g2.CombolightMana.shown # too young for a form
assert not new('ROGUE')[1].CombolightMana
print('combo ok')
