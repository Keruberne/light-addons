"""Threatlight: the same plates as An'she UI, alone; the colour of the threat on the plates, faces and marks, the signs for stunned and hidden; also with what the game hides."""
import lupa.lua51 as L
from test import MOCK
def new(cls,form=None,db=None,group=False,pet=False):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); g.CLS=cls; g.FORM=form; g.GROUP=group; g.PET=pet
    lua.execute('''NS={} THREAT={} LEAD={} FIGHT={} KIND={} REACT={} PLAYER={} HIDE=false STEALTH=false LOC=0 TARGET=nil LooksAt={}
    SECRET=newproxy(true) local m=getmetatable(SECRET) m.__index=function() error("looked into a secret") end m.__lt=function() error("compared") end m.__le=m.__lt m.__concat=m.__lt
    local ty=type function type(v) if rawequal(v,SECRET) then return "number" end return ty(v) end function issecretvalue(v) return rawequal(v,SECRET) end
    function UnitClass() return CLS,CLS end function GetShapeshiftFormID() return FORM end function IsInGroup() return GROUP end function UnitExists(u) if u=="pet" then return PET end return PL and PL[u]~=nil end
    function UnitThreatSituation(a,u) if HIDE then return SECRET end return THREAT[a.."/"..u] end function UnitThreatLeadSituation(a,u) return LEAD[u] end function UnitAffectingCombat(u) return FIGHT[u] or false end
    function UnitClassification(u) return KIND[u] or "normal" end function UnitReaction(u) return REACT[u] or 2 end function UnitCanAttack(a,u) return REACT[u]~=8 end function UnitIsPlayer(u) return PLAYER[u] or false end function UnitIsTapDenied() return false end
    function UnitIsUnit(a,b) if HIDE then return SECRET end return a==TARGET end function SetPortraitTexture(t,u) t.portrait=u LooksAt[#LooksAt+1]=u end function IsStealthed() return STEALTH end
    local mk=CreateFrame local function dec(f) if not f.decked then f.decked=true f.GetFrameLevel=function() return 1 end f.EnableMouse=function(s,v) s.mouse=v end f.UnregisterEvent=function(s,e) if s.ev then s.ev[e]=nil end end
      for _,k in ipairs{"CreateTexture","CreateFontString"} do local o=f[k] f[k]=function(...) local t=o(...) t.SetVertexColor=function(s,a,b,c) s.col={a,b,c} end t.SetTexture=function(s,x) s.tex=x end t.SetFormattedText=function(s,x,y) s.fmt=y end
        t.SetText=function(s,x) s.str=x end t.Show=function(s) s.on=true end t.Hide=function(s) s.on=false end t.SetShown=function(s,v) s.on=v end t.GetParent=function() return f end t.SetPoint=function(s,...) s.at={...} end t.SetColorTexture=function(s,r,gg,b) s.flat=r end return t end end end return f end
    function CreateFrame(...) local f=dec(mk(...)) f.SetCooldownFromDurationObject=function(s,d) s.clock=d end f.Clear=function(s) s.clock=nil end return f end
    PL={} function plate(u) local bar=CreateFrame("StatusBar") local fill={a=1,SetAlpha=function(s,a) s.a=a end} bar.GetStatusBarTexture=function() return fill end local c=CreateFrame("Frame") c.SetAlpha=function(s,a) s.alpha=a end
      local uf={HealthBarsContainer={healthBar=bar},ClassificationFrame=c} PL[u]={UnitFrame=uf,GetChildren=function(s) return uf,s.quest end} return PL[u] end
    C_NamePlate={GetNamePlateForUnit=function(u) if u=="target" then u=TARGET end return PL[u] end}
    C_LossOfControl={GetActiveLossOfControlDataCount=function() return LOC end,GetActiveLossOfControlData=function() return {iconTexture=SECRET,displayText=SECRET} end,GetActiveLossOfControlDuration=function() return CLOCK end}
    CLOCK={GetRemainingDuration=function() return SECRET end}
    LossOfControlFrame=CreateFrame("Frame") LossOfControlFrame:RegisterEvent("LOSS_OF_CONTROL_ADDED")''')
    lua.execute('''COMBAT=false CV=20 CAP=41 WATCH=nil function InCombatLockdown() return COMBAT end function RegisterUnitWatch(f) WATCH=f end function UnregisterUnitWatch(f) WATCH=nil end
    C_CVar={GetCVar=function() return tostring(CV) end,SetCVar=function(n,v) assert(n=="nameplateMaxDistance" and not COMBAT) if v<=CAP then CV=v end end}
    UIParent.GetHeight=function() return 1080 end UIParent.GetWidth=function() return 1920 end
    HP=SECRET function UnitHealth() return HP end function UnitHealthMax() return HP end function UnitHealthPercent(u,p,c) return c and c.col and {GetRGB=function() return SECRET,SECRET,SECRET end} or SECRET end
    KINDP=3 UP=100 function UnitPower(u,k) return k==0 and 55 or UP end function UnitPowerMax(u,k) return u=="target" and 0 or 100 end function UnitPowerType(u) return u=="target" and 0 or KINDP end function UnitName(u) return NAME and NAME[u] or u end function UnitLevel(u) return u=="target" and -1 or 22 end
    C_CurveUtil={CreateColorCurve=function() return {col=true,AddPoint=function() end} end} function CreateColor() return {} end CurveConstants={ScaleTo100={}} RMARK=nil function GetRaidTargetIndex() return RMARK end
    AUR={} C_UnitAuras={GetUnitAuras=function(u,f) return AUR[f] or {} end,GetAuraDuration=function() return CLOCK end} CAST=nil function UnitCastingInfo() return CAST end function UnitCastingDuration() return CLOCK end function UnitChannelInfo() end function UnitChannelDuration() end
    PlayerFrame=CreateFrame("Button") PlayerFrame.SetAlpha=function(s,a) s.alpha=a end PlayerFrame.GetChildren=function() end TargetFrame=CreateFrame("Button") TargetFrame.SetParent=function(s,p) s.par=p end''')
    lua.execute('''AnchorUtil={FlowDirection={Left=-1,Right=1,Up=1,Down=-1}} local mk=CreateFrame function CreateFrame(k,...) local f=mk(k,...) if k=="AuraContainer" then f.looked=0 f.SetUnit=function(s,u) s.unit=u end
      f.AddAuraGroup=function(s,n,x,o) assert(n=="all" and o.maxFrameCount==8) s.filter=x local b=mk("AuraButton") local got={} b.SetIcon=function(_,t) got.i=t end b.SetDurationCooldown=function(_,t) got.c=t end b.SetDurationText=function(_,t) got.t=t end b.GetDurationText=function() return got.t end o.initializeFrame(b) assert(got.i and got.c and got.t) end
      f.SetAuraGroupFilterString=function(s,n,x) s.filter=x end f.UpdateAllAuras=function(s) s.looked=s.looked+1 end end return f end''')
    for f in('Menu','Svenska','UI','Plates'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Threatlight",NS) end')(open('Threatlight/%s.lua'%f,encoding='utf8').read(),f)
    if db: g.ThreatlightDB=lua.table_from(db)
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g,g.NS
assert open('Threatlight/Plates.lua').read()==open('AnsheUI/Plates.lua').read()
lua,g,ns=new('DRUID',5,group=True); lua.execute('function dof(u) for _,f in ipairs(frames) do if rawget(f,"paint") and rawget(f,"class")==PL[u].UnitFrame.ClassificationFrame then return f end end end TT={} function UnitDetailedThreatSituation(a,u) return true,3,TT[u] end')
def add(u): g.plate(u); g.fire('NAME_PLATE_UNIT_ADDED',u)
# off: not a thing is touched, not even the distance
add('nameplate1'); assert not ns.db.on and g.dof('nameplate1') is None and g.CV==20
ns.Switch(True); d=g.dof('nameplate1'); assert d and d.paint.on and d.fill.a==0 and g.CV==41   # the game's own red is hidden under ours
def sit(s,p=None): g.THREAT['player/nameplate1']=s; g.TT['nameplate1']=p; d.word.str=None; d.word.fmt=None; g.fire('UNIT_THREAT_LIST_UPDATE','nameplate1'); g.flush(); return d.word.str,d.word.fmt
lua.execute('local o=1'); print(sit(3)); assert sit(3)==('',None) and sit(None)[0]==''   # green and no words where all is well
g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); g.GROUP=True; g.fire('GROUP_ROSTER_UPDATE'); g.flush(); print(sit(3,110)); assert sit(3,110)[0] is None and sit(3,g.SECRET)[0] is None and sit(3,0)==('on you',None); ns.db.percent=False; assert sit(3,110)==('on you',None); g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); g.flush(); ns.db.percent=True; assert sit(3,110)==('',None)
# whom it looks at: not the player, nobody alone
g.FIGHT['nameplate1']=True; g.NAME=lua.table_from({'nameplate1target':'Mia'}); g.fire('UNIT_TARGET','nameplate1'); assert d.aim.str=='Mia'; g.TARGET='nameplate1target'; lua.execute('local u=UnitIsUnit function UnitIsUnit(a,b) if b=="player" then return a==ME end if b=="nameplate1" then return ITSELF==true end return u(a,b) end ME="nameplate1target"'); g.fire('UNIT_TARGET','nameplate1'); assert d.aim.str==''
g.ME=None
# a healer who looks at itself, and one that is on the tank: no name; on a friend who is no tank: the name
g.ITSELF=True; g.fire('UNIT_TARGET','nameplate1'); assert d.aim.str==''; g.ITSELF=False; g.fire('UNIT_TARGET','nameplate1'); assert d.aim.str=='Mia'
g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); lua.execute('ROLE="TANK" function UnitGroupRolesAssigned(u) return u=="party1" and ROLE or "DAMAGER" end'); g.THREAT['party1/nameplate1']=3
sit(None); assert d.aim.str=='' ; g.ROLE='HEALER'; x=sit(None); assert d.aim.str=='Mia' and x[0]=='on a friend'
g.THREAT['party1/nameplate1']=None; g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); sit(3)
# the whole frame is ours: nothing of the game's looks out from behind; off, everything of its own is back
lua.execute('''function T_() return {alpha=1,SetAlpha=function(s,a) s.alpha=a end} end plate("nameplate4") local u=PL.nameplate4.UnitFrame local b=u.HealthBarsContainer.healthBar BG,SB,LB=T_(),T_(),T_() b.bgTexture,b.selectedBorder=BG,SB
 local l=CreateFrame("Frame") l.IsShown=function() return true end l.selectedBorder=LB u.PlayerLevelDiffFrame=l KIND.nameplate4="elite"''')
old=g.TARGET; g.TARGET=None; g.fire('NAME_PLATE_UNIT_ADDED','nameplate4'); e=g.dof('nameplate4'); hue=lambda: tuple(e.edge[1].col.values())
assert (g.BG.alpha,g.SB.alpha,g.LB.alpha)==(0,0,0) and e.ground.on and all(t.on for t in e.edge.values()) and hue()==(1,.8,.3)
g.TARGET='nameplate4'; g.fire('PLAYER_TARGET_CHANGED'); assert hue()==(1,1,1); g.TARGET=None; g.fire('PLAYER_TARGET_CHANGED'); assert hue()==(1,.8,.3)
g.fire('NAME_PLATE_UNIT_REMOVED','nameplate4'); assert (g.BG.alpha,g.SB.alpha,g.LB.alpha)==(1,1,1) and not e.ground.on and not e.edge[1].on
g.KIND['nameplate4']=None; g.fire('NAME_PLATE_UNIT_ADDED','nameplate4'); assert e.edge[1].on and hue()[0]<.1; g.fire('NAME_PLATE_UNIT_REMOVED','nameplate4'); g.TARGET=old; print('frame ours')
# a cast: our words make room for the name of the spell, and come back
lua.execute("""function castplate(u) plate(u) CB={on=false,h={},IsShown=function(s) return s.on end,HookScript=function(s,k,f) s.h[k]=f end} PL[u].UnitFrame.CastBarsContainer={castBar=CB} end
 local o=type(0)""")
g.castplate('nameplate3'); lua.execute('for _,f in ipairs(frames) do end'); g.fire('NAME_PLATE_UNIT_ADDED','nameplate3'); c=g.dof('nameplate3')
lua.execute('function alph(t) t.SetAlpha=function(s,a) s.al=a end end'); g.alph(c.word); g.alph(c.aim)
g.CB.h.OnShow(g.CB); assert c.word.al==0 and c.aim.al==0; g.CB.h.OnHide(g.CB); assert c.word.al==1 and c.aim.al==1
g.CB.on=True; g.fire('NAME_PLATE_UNIT_REMOVED','nameplate3'); g.fire('NAME_PLATE_UNIT_ADDED','nameplate3'); assert c.aim.al==0; g.fire('NAME_PLATE_UNIT_REMOVED','nameplate3'); print('room for the cast')
g.NAME['nameplate1target']=g.SECRET; g.fire('UNIT_TARGET','nameplate1'); assert lua.eval('function(x) return rawequal(x,SECRET) end')(d.aim.str); g.GROUP=False; g.fire('GROUP_ROSTER_UPDATE'); g.flush(); assert d.aim.str==''
ns.Switch(True); assert not d.paint.on and d.fill.a==1 and not d.shown and g.CV==20
ns.ToggleOptions(); o=g.ThreatlightOptions; w=o.who; w.onOnClick(w); assert ns.db.tank=='always' and w.text=='I am the tank: always'
# An'she UI steps back when this one is there
s=open('AnsheUI/UI.lua').read(); assert 'IsAddOnLoaded, "Threatlight"' in s
print('threat ok')
