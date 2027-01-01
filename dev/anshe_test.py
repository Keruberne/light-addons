"""An'she UI: the colour of the threat on the plates, faces and marks, the signs for stunned and hidden; also with what the game hides."""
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
    for f in('Menu','Svenska','UI','Plates','Bars'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("AnsheUI",NS) end')(open('AnsheUI/%s.lua'%f,encoding='utf8').read(),f)
    if db: g.AnsheUIDB=lua.table_from(db)
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g,g.NS
lua,g,ns=new('DRUID',5,group=True); assert ns.db.faces==False; ns.db.faces=True; ns.Refresh()
lua.execute('function dof(u) for _,f in ipairs(frames) do if rawget(f,"paint") and rawget(f,"class")==PL[u].UnitFrame.ClassificationFrame then return f end end end')
def see(u):
    d=g.dof(u); 
    if not d: return None
    return (tuple(round(x/0.85,2) for x in d.paint.col.values()) if d.paint.on else None, d.word.str or '')
G,O,R,C=(.31,.77,.42),(.96,.62,.16),(1,.2,.16),(.5,.17,.14)
def add(u): g.plate(u); g.fire('NAME_PLATE_UNIT_ADDED',u)
# a bear in a group
add('nameplate1'); assert see('nameplate1')==(C,'')
def sit(u,s,lead=None,who='player'): g.THREAT[who+'/'+u]=s; g.LEAD[u]=lead; g.fire('UNIT_THREAT_LIST_UPDATE',u); g.flush(); return see(u)
assert sit('nameplate1',3,0)==(G,'') and sit('nameplate1',3,1)==(O,'slipping away') and sit('nameplate1',2)==(O,'slipping away') and sit('nameplate1',0)==(R,'on a friend')
# never touched by the bear, but already on a friend
add('nameplate2'); g.FIGHT['nameplate2']=True; assert sit('nameplate2',3,None,'party2')==(R,'on a friend'); g.FIGHT['nameplate2']=False; assert sit('nameplate2',None)==(C,'')
# neutral beasts are sand, friends get nothing, players keep the colour of their class
g.REACT['nameplate3']=4; add('nameplate3'); assert see('nameplate3')==((.66,.6,.44),''); g.REACT['nameplate4']=8; add('nameplate4'); assert see('nameplate4') is None
g.PLAYER['nameplate5']=True; add('nameplate5'); assert sit('nameplate5',3)==(None,'')
# the form changes: a cat does not want it
g.FORM=1; g.fire('UPDATE_SHAPESHIFT_FORM'); g.flush(); g.THREAT['player/nameplate1']=3; g.fire('UNIT_THREAT_LIST_UPDATE','nameplate1'); g.flush(); assert see('nameplate1')==(R,'on you'); assert sit('nameplate1',1)==(O,'careful') and sit('nameplate1',0)==(G,'')
# alone: what is on me is green; with a pet it is the pet's
g.GROUP=False; g.fire('GROUP_ROSTER_UPDATE'); g.flush(); assert sit('nameplate1',3)==(G,''); g.PET=True; g.fire('UNIT_PET','player'); g.flush(); assert see('nameplate1')==(R,'on you')
# a cat or a healer: on the tank, on somebody else, and what is not known
g.PET=False; g.GROUP=True; g.fire('GROUP_ROSTER_UPDATE'); g.flush(); P,B=(.75,.38,1),(.3,.6,.95)
lua.execute('ROLE={} KLASS={} POWER={} CALLS=0 local uc=UnitClass function UnitClass(u) if KLASS[u] then return KLASS[u],KLASS[u] end return uc(u) end function UnitGroupRolesAssigned(u) return ROLE[u] or "NONE" end function UnitPowerType(u) return POWER[u] or 0 end local t=UnitThreatSituation function UnitThreatSituation(a,b) CALLS=CALLS+1 return t(a,b) end')
g.THREAT['player/nameplate1']=0; g.KLASS['party1']='PRIEST'; g.KLASS['party2']='WARRIOR'; g.KLASS['party3']='DRUID'
assert sit('nameplate1',3,None,'party1')==(P,'on a friend'); g.CALLS=0; g.fire('UNIT_THREAT_LIST_UPDATE','nameplate1'); g.flush(); assert g.CALLS==2
g.THREAT['party1/nameplate1']=1; assert sit('nameplate1',3,None,'party2')==(G,''); g.ROLE['party2']='DAMAGER'; g.fire('PLAYER_ROLES_ASSIGNED'); g.flush(); assert see('nameplate1')==(P,'on a friend')
g.THREAT['party2/nameplate1']=0; g.POWER['party3']=1; assert sit('nameplate1',3,None,'party3')==(G,''); g.POWER['party3']=3; assert sit('nameplate1',3,None,'party3')==(P,'on a friend')
g.THREAT['player/nameplate1']=None; assert sit('nameplate1',3,None,'party3')==(C,''); g.FIGHT['nameplate1']=True; assert sit('nameplate1',3,None,'party3')==(P,'on a friend') # a healer who has done nothing yet
# the choice: always the tank
ns.db.tank='always'; ns.Refresh(); assert see('nameplate1')==(R,'on a friend'); g.ROLE['party3']='TANK'; ns.Refresh(); assert see('nameplate1')==(B,'on another tank'); ns.db.tank='never'; g.FORM=5; ns.Refresh(); assert see('nameplate1')==(G,'')
ns.db.tank='form'; ns.Refresh(); assert see('nameplate1')==(B,'on another tank'); g.FORM=1; g.FIGHT['nameplate1']=False; g.THREAT['party3/nameplate1']=None; g.THREAT['player/nameplate1']=3; g.GROUP=False; g.fire('GROUP_ROSTER_UPDATE'); g.flush()
# hidden by the game: nothing looks at it, the calm colour stays
g.HIDE=True; g.fire('UNIT_THREAT_LIST_UPDATE','nameplate1'); g.flush(); assert see('nameplate1')==(C,''); g.HIDE=False
# faces and marks
d=g.dof('nameplate1'); assert d.shown and d.face.portrait=='nameplate1' and not d.crown.on and not d.star.on
for k,crown,star in(('elite',1,0),('worldboss',1,0),('rareelite',1,1),('rare',0,1),('normal',0,0),('trivial',0,0)): g.KIND['nameplate1']=k; g.fire('UNIT_CLASSIFICATION_CHANGED','nameplate1'); assert (bool(d.crown.on),bool(d.star.on))==(bool(crown),bool(star)),k
ns.db.faceTarget=True; g.TARGET='nameplate2'; ns.Refresh(); assert not d.shown and g.dof('nameplate2').shown and d['class'].alpha==1 and g.dof('nameplate2')['class'].alpha==0
g.HIDE=True; g.TARGET='nameplate1'; g.fire('PLAYER_TARGET_CHANGED'); assert d.shown and not g.dof('nameplate2').shown; g.HIDE=False; ns.db.faceTarget=False; ns.Refresh(); assert g.dof('nameplate2').shown
# plain plates: no face, but the word and the edge for an elite are there, and the quest sign beside it
ns.db.faces=False; g.KIND['nameplate1']='elite'; ns.Refresh(); assert not d.shown and d['class'].alpha==0 and d.quest.at[4]==-7 and d.rank.str=='ELITE' and all(t.on for t in d.edge.values()) and d.metal is not None; g.KIND['nameplate1']=None; ns.Refresh(); assert d.quest.at[4]==-3 and d.rank.str=='' and all(t.on for t in d.edge.values()) and d.metal is None and d['class'].alpha==1; g.KIND['nameplate1']='worldboss'; ns.Refresh(); assert d.rank.str=='BOSS'; ns.db.marks=False; ns.Refresh(); assert d.rank.str=='' and d.metal is None; ns.db.marks=True; g.KIND['nameplate1']=None; ns.db.faces=True; ns.Refresh(); assert d.shown
# a sign for what a quest asks for, until it is done
lua.execute('QU={nameplate1=true} C_QuestLog={UnitIsRelatedToActiveQuest=function(u) return QU[u] or false end}'); g.fire('QUEST_LOG_UPDATE'); g.fire('QUEST_LOG_UPDATE'); g.flush(); assert see('nameplate1')==((1,.82,.08),'enemy') or see('nameplate1')==(G,''),see('nameplate1'); g.REACT['nameplate1']=4; sv=g.THREAT['player/nameplate1']; g.THREAT['player/nameplate1']=None; ns.Refresh(); assert see('nameplate1')==((1,.82,.08),'neutral'); g.REACT['nameplate1']=2; ns.Refresh(); assert see('nameplate1')==((1,.82,.08),'enemy') and round(d.ring.col[1],2)==.95; g.THREAT['player/nameplate1']=sv; ns.Refresh(); assert d.quest.on and not g.dof('nameplate2').quest.on; ns.db.quest=False; ns.Refresh(); assert not d.quest.on; ns.db.quest=True; ns.Refresh(); assert d.quest.on; lua.execute('QU={}'); g.fire('QUEST_LOG_UPDATE'); g.flush(); assert not d.quest.on
# the health, hidden or not; not when the game writes it
H=lua.eval('function(d) return rawequal(d.value.str,SECRET) and rawequal(d.part.fmt,SECRET) end'); d.part.fmt=None; d.value.str=None; g.fire('UNIT_HEALTH','nameplate1'); assert H(d); d.part.fmt=None
lua.execute('Enum=Enum or {} Enum.NamePlateInfoDisplay={CurrentHealthPercent=1,CurrentHealthValue=2} BIT=true C_CVar.GetCVarBitfield=function(n,i) return BIT end'); g.fire('CVAR_UPDATE','nameplateInfoDisplay'); assert d.value.str=='' and d.part.str=='' and not d.part.fmt; g.BIT=False; g.fire('CVAR_UPDATE','nameplateInfoDisplay'); assert H(d)
# gone, and everything of ours with it
g.fire('NAME_PLATE_UNIT_REMOVED','nameplate2'); x=g.dof('nameplate2'); assert not x.shown and not x.paint.on and x['class'].alpha==1
# turned off: no event, no colour; and on again with what is there
ns.db.plates=False; ns.db.faces=False; ns.db.quest=False; ns.db.health=False; ns.Refresh(); assert not d.shown and not d.paint.on; n=len(g.LooksAt); add('nameplate7'); assert g.dof('nameplate7') is None and len(g.LooksAt)==n
ns.db.plates=True; ns.db.faces=True; ns.db.quest=True; ns.db.health=True; ns.Refresh(); assert d.shown and g.dof('nameplate7').shown
ns.db.words=False; ns.Refresh(); assert see('nameplate1')[1]==''; ns.db.words=True
# time
lua.execute('''local t=os.clock() for i=1,20000 do fire("UNIT_THREAT_LIST_UPDATE","nameplate1") end A=(os.clock()-t)/20000*1e6 t=os.clock() for i=1,5000 do fire("UNIT_THREAT_LIST_UPDATE","nameplate1") flush() end B=(os.clock()-t)/5000*1e6''')
print('%.1f us an event, %.1f us with the colour'%(g.A,g.B)); assert g.B<200
# the signs
S=[f for f in g.frames.values() if f.edge]; stun,hid=S[0],S[1]; assert not stun.shown and not hid.shown
g.LOC=1; g.fire('LOSS_OF_CONTROL_ADDED','player'); assert stun.shown and lua.eval('function(t) return rawequal(t.icon.tex,SECRET) and rawequal(t.name.str,SECRET) end')(stun) and stun.onOnUpdate
stun.onOnUpdate(stun,.2); g.LOC=0; g.fire('LOSS_OF_CONTROL_UPDATE','player'); assert not stun.shown and not stun.onOnUpdate
assert not g.LossOfControlFrame.ev['LOSS_OF_CONTROL_ADDED']
g.STEALTH=True; g.fire('UPDATE_STEALTH'); assert hid.shown and hid.name.str=='Prowl' and 'prowl' in hid.icon.tex; g.STEALTH=False; g.fire('UPDATE_STEALTH'); assert not hid.shown
ns.db.lost=True; g.STEALTH=True; g.fire('UPDATE_STEALTH'); g.STEALTH=False; g.fire('UPDATE_STEALTH'); assert hid.shown and hid.name.str=='Seen!'; g.flush(); assert not hid.shown
ns.ToggleOptions(); o=g.AnsheUIOptions; w=o.who; [w.onOnClick(w) for _ in range(3)]; assert ns.db.tank=='form'; w.onOnClick(w); assert ns.db.tank=='always' and w.text=='I am the tank: always'; ns.db.tank='form'; o.onOnShow(o); assert stun.shown and hid.shown and g.AnsheUISigns.mouse; o.shown=False; o.onOnHide(o); assert not stun.shown and not hid.shown and not g.AnsheUISigns.mouse
g.LightMenu.Speak(True); assert ns.T('on a friend')=='på en vän'
lua,g,ns=new('ROGUE'); g.STEALTH=True; g.fire('UPDATE_STEALTH'); assert [f.name.str for f in g.frames.values() if f.edge and f.shown]==['Stealth']
# the bars
lua,g,ns=new('DRUID',1); ex=lua.eval('function(u) PL[u]=PL[u] or {} end'); me,it=g.AnsheUIPlayer,g.AnsheUITarget; isS=lua.eval('function(v) return rawequal(v,SECRET) end'); same=lua.eval('function(a,b) return rawequal(a,b) end')
assert me.shown and g.PlayerFrame.alpha==0 and not g.PlayerFrame.mouse and g.TargetFrame.par is not None and not same(g.TargetFrame.par,g.UIParent) and same(g.WATCH,it)
assert isS(me.value.str) and me.mana.shown and isS(me.part.fmt) and not it.cast.shown; g.KINDP=0; g.fire('UNIT_DISPLAYPOWER','player'); assert not me.mana.shown
g.NAME=lua.table_from({'target':g.SECRET,'targettarget':'Friend'}); ex('target'); ex('targettarget'); g.KIND['target']='rareelite'; g.CAST=g.SECRET; g.RMARK=g.SECRET
g.fire('PLAYER_TARGET_CHANGED'); assert it.cast.shown and isS(it.cast.name.str) and it.crown.on and it.star.on and it.bad.filter=='HARMFUL|PLAYER' and it.good.filter=='HELPFUL' and it.bad.unit=='target' and it.bad.looked>0 and it.amount.str=='' and it.face.portrait=='target'
g.REACT['target']=8; g.fire('PLAYER_TARGET_CHANGED'); assert it.bad.filter=='HARMFUL' and it.good.filter=='HELPFUL|PLAYER'; g.REACT['target']=None; g.fire('PLAYER_TARGET_CHANGED'); g.CAST=None; g.fire('UNIT_SPELLCAST_STOP','target'); assert not it.cast.shown
g.THREAT['player/target']=3; g.fire('UNIT_THREAT_LIST_UPDATE','target'); assert it.word.str=='on you' # alone
lua.execute('C_QuestLog={UnitIsRelatedToActiveQuest=function(u) return true end}'); g.fire('QUEST_LOG_UPDATE'); assert it.quest.on and not me.quest.on
# in a fight nothing of the game's is moved: it waits until after it
g.COMBAT=True; ns.db.bars=False; ns.Refresh(); assert me.shown and g.PlayerFrame.alpha==0; g.COMBAT=False; g.fire('PLAYER_REGEN_ENABLED'); assert not me.shown and g.PlayerFrame.alpha==1 and g.PlayerFrame.mouse and same(g.TargetFrame.par,g.UIParent) and not g.WATCH
ns.db.bars=True; ns.Refresh(); assert me.shown
# handles while the options are open, and none in a fight
ns.ToggleOptions(); o=g.AnsheUIOptions; o.onOnShow(o); H=[f for f in g.frames.values() if f.onOnDragStop and not same(f,o) and not same(f,g.AnsheUISigns)]; assert len(H)==2 and all(h.shown for h in H); g.COMBAT=True; g.fire('PLAYER_REGEN_DISABLED'); assert not any(h.shown for h in H); g.COMBAT=False
# the distance of the plates
assert g.CV==41 and ns.db.farOld==20 and ns.Distance()==37; ns.db.far=False; ns.Refresh(); assert g.CV==20; g.CAP=20; ns.db.far=True; ns.Refresh(); assert g.CV==20 and ns.Distance()==18
lua.execute('local t=os.clock() for i=1,5000 do fire("UNIT_HEALTH","player") end A=(os.clock()-t)/5000*1e6'); print('health %.1f us'%g.A)
print('anshe ok')
