"""Encounterlight in a simulated client: every dungeon and page, a whole run, wings, secrets, reload."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
MOCK=test.MOCK+'''
INST=nil function IsInInstance() if INST then return true,"party" end return false,"none" end function GetInstanceInfo() if INST then return INST[1],"party",1,"Normal",5,0,false,INST[2] end return "Kalimdor","none",0,"",0,0,false,1 end
NOW=1000 function time() return NOW end TGT=nil HP={} MP={} FORM=5 ROLE={} FIGHT=false function InCombatLockdown() return FIGHT end
function UnitExists(u) if u=="target" then return TGT~=nil end return HP[u]~=nil end function UnitName(u) if u=="target" then return TGT end return ({party1="Anna",party2="Bo",party3="Cia",party4="Dan"})[u] or "Me" end
function UnitHealth(u) return HP[u] or 100 end function UnitHealthMax() return 100 end function UnitPower(u) return MP[u] or 100 end function UnitPowerMax() return 100 end function UnitPowerType(u) return MP[u] and 0 or 1 end
function UnitIsDeadOrGhost(u) return HP[u]==0 end function UnitIsConnected() return true end function UnitGroupRolesAssigned(u) return ROLE[u] or "NONE" end function GetShapeshiftFormID() return FORM end
INSTANCE_RESET_SUCCESS="%s has been reset." function strsplit(s,t) local r={} for v in (t..s):gmatch("([^"..s.."]*)"..s) do r[#r+1]=v end return unpack(r) end
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.SetChecked=function(s,v) s.chk=v and true or false end f.GetChecked=function(s) return s.chk end f.shown=true f.IsShown=function(s) return s.shown end f.SetShown=function(s,v) s.shown=v and true or false end f.kind=t f.RegisterUnitEvent=function(s,e,...) s.ev=s.ev or {} s.ev[e]=true s.units=s.units or {} for _,u in ipairs({...}) do s.units[u]=true end end f.UnregisterAllEvents=function(s) s.ev={} end return f end SND=0 function PlaySound() SND=SND+1 end'''
def mk(cls='DRUID',lvl=17,inst=None,db=None):
    global lua,g,W,ns
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); ns=lua.table(); g.NS=ns
    W=g.W; W['class']=cls; W.level=lvl
    if db: g.EncounterlightDB=lua.eval(db)
    if inst: g.INST=lua.table(*inst)
    for f in ('Menu','Data','Core','Alert','Record','Run','Faces','Journal','UI'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Encounterlight",NS) end')(open(f'Encounterlight/{f}.lua').read(),'@'+f)
    fire('PLAYER_LOGIN'); flush()
def fire(*a): lua.eval('function(e,...) for _,f in ipairs(frames) do if f.ev and f.ev[e] and (not f.units or f.units[(...)]) then f:onOnEvent(e,...) end end end')(*a)
def flush(): lua.execute('for i=1,5 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end')
def win(): return g.EncounterlightFrame
def txt():
    r=[strip(v.text) for v in lua.eval('function() local t={} for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="head" or n=="title" or n=="body" then t[#t+1]=v end end return t end')().values()]
    return ' / '.join(x.replace('\n',' / ') for x in r)
mk(); n=len(ns.All); print(n,'parts,',sum(len(list(d.keys()))-0 for d in ns.All.values()) and sum(1 for d in ns.All.values() for k in d.keys() if isinstance(k,int)),'bosses'); assert not win().shown
long=[]
for i in range(1,n+1):
    d=ns.All[i]; m=sum(1 for k in d.keys() if isinstance(k,int))
    assert d.low and d.high and len(d.before) and len(d.trash),d.name
    for p in range(0,m+2):
        t,o=ns.Page(i,p); assert t and len(o); long.append((sum(len(x) for x in o.values()),d.name,t))
        if 1<=p<=m: assert (d[p].W or d.raid) and d[p].A and d[p].Y,(d.name,d[p].name)
print('longest:',sorted(long)[-3:])
# reading at home
ns.ToggleList(); f=g.EncounterlightList; assert f.shown; b=next(x for x in g.frames.values() if lua.eval('function(f) return rawget(f,"str")~=nil end')(x) and 'Shadowfang' in strip(x.str.text)); print(strip(b.str.text)); b.onOnClick(b); print(txt()); assert win().shown and 'Shadowfang' in txt()
ns.Toggle(); assert not win().shown
# a whole run
mk(inst=('Wailing Caverns',43)); print(txt()); assert win().shown and 'Before you start' in txt()
fire('ENCOUNTER_START',585,'Lady Anacondra',1,5); print('fight:',txt()); assert 'Way:' not in txt() and 'You:' in txt()
fire('ENCOUNTER_END',585,'Lady Anacondra',1,5,0); assert 'Way:' in txt() and '1/' in txt()
fire('ENCOUNTER_END',585,'Lady Anacondra',1,5,1); print(txt()); assert 'Lord Cobrahn' in txt()
g.TGT='Kresh'; fire('PLAYER_TARGET_CHANGED'); assert 'Kresh' in txt(); fire('ENCOUNTER_END',587,'x',1,5,1); assert 'Pythas' in txt()
for e in (586,588,589,590,591): fire('ENCOUNTER_END',e,'x',1,5,1)
assert 'Mutanus' in txt(); fire('ENCOUNTER_END',592,'x',1,5,1); print(txt()); assert 'Well tanked' in txt() and 'Faerie' in txt()
# ready line
def rdy(): return ns.Ready()
g.HP=lua.table_from({'party1':100,'party2':100}); g.MP=lua.table_from({'party1':30}); g.ROLE=lua.table_from({'party1':'HEALER'}); print(rdy()); assert 'Anna (healer) 30% mana' in rdy()[0]
g.MP['party1']=90; assert rdy()==('Ready to pull',True); g.FORM=1; print(rdy()); g.HP['party2']=0; print(rdy()); assert 'Bo is dead' in rdy()[0]
# leaving, coming back, a reset
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); assert not win().shown
g.INST=lua.table('Wailing Caverns',43); fire('PLAYER_ENTERING_WORLD'); flush(); assert 'Well tanked' in txt()
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); fire('CHAT_MSG_SYSTEM','Wailing Caverns has been reset.'); g.INST=lua.table('Wailing Caverns',43); fire('PLAYER_ENTERING_WORLD'); flush(); assert 'Before you start' in txt()
# a new one without encounter ids: by name, by death, and one that needs two deaths
mk(inst=("The Shaper's Terrace",9999)); assert 'Before' in txt(); ids=lambda nm: [k for d in ns.All.values() for b in [d[i] for i in d.keys() if isinstance(i,int)] if b.name==nm for k in b.npc.keys()]
fire('UNIT_DIED','Creature-0-1-9999-1-%d-0'%ids('Cinder')[0]); assert 'Titanosaur' in txt()
a,b=ids("Tor'Rel & Izha'Rel")[:2]; g.TGT="Izha'Rel"; fire('PLAYER_TARGET_CHANGED'); assert "Tor'Rel" in txt(); fire('UNIT_DIED','Creature-0-1-9999-1-%d-0'%a); assert "Tor'Rel" in txt(); fire('UNIT_DIED','Creature-0-1-9999-1-%d-0'%b); print(txt()[:60]); assert 'Vitrix' in txt()
fire('ENCOUNTER_END',77777,'Thunderhoof',1,5,1); assert 'Venomridge' in txt()
# several parts
mk(inst=('Scarlet Monastery',189)); print(txt()); assert 'Which part' in txt(); g.TGT='Herod'; fire('PLAYER_TARGET_CHANGED'); print(txt()[:70]); assert 'Armory' in txt()
# secrets everywhere, and a class that does not tank
mk(inst=('Wailing Caverns',43)); lua.execute('issecretvalue=function(v) return v==SECRET end SECRET={} HP={party1=1} UnitHealth=function() return SECRET end UnitPower=UnitHealth UnitName=UnitHealth UnitExists=function() return SECRET end'); 
lua.execute('for i=1,40 do local n,v=debug.getupvalue(NS.Enter,i) end'); print(ns.Ready())
mk(cls='WARLOCK',inst=('Wailing Caverns',43)); assert win().shown and 'Damage:' in txt()
ns.ToggleOptions(); ns.ToggleOptions(); ns.ToggleList(); ns.StartOver()
mk(inst=('Molten Core',409)); assert not win().shown
import time; mk(inst=('Wailing Caverns',43)); g.HP=lua.table_from({'party%d'%i:90 for i in range(1,5)}); t=time.time(); [ns.Ready() for _ in range(1000)]; print('ready check %.3f ms'%(time.time()-t)); lua.execute('collectgarbage()'); print('memory KB',round(lua.eval('collectgarbage("count")')))
# warnings
mk(inst=('Wailing Caverns',43)); lua.execute('CAST={} function UnitCastingInfo(u) local c=CAST[u] if c then return c[1],c[1],1,0,0,false,"id",c[2],9 end end function UnitChannelInfo(u) local c=CAST[u] if c then return c[1],c[1],1,0,0,false,c[2],9 end end function UnitCanAttack() return true end UNITS={} local o=UnitExists UnitExists=function(u) if UNITS[u] then return true end return o(u) end')
def up(k): return lua.eval('function(k) for i=1,30 do local n,v=debug.getupvalue(NS.TestAlert,i) if n==k then return v end end end')(k)
def box(): return g.EncounterlightAlert and g.EncounterlightAlert.shown
fire('ENCOUNTER_START',585,'Lady Anacondra',1,5); g.UNITS['boss1']=True
g.CAST['boss1']=lua.table("Sleep",False); W.now=100; s0=g.SND; fire('UNIT_SPELLCAST_START','boss1'); print('box',box(),g.SND-s0); assert box() and g.SND==s0+1
fire('UNIT_SPELLCAST_START','boss1'); assert g.SND==s0+1 # no storm
fire('UNIT_SPELLCAST_STOP','boss1'); assert not box()
g.CAST['boss1']=lua.table("Lightning Bolt",False); fire('UNIT_SPELLCAST_START','boss1'); assert not box()
g.CAST['target']=lua.table("Sleep",False); fire('UNIT_SPELLCAST_START','target'); assert not box() # the boss itself is heard
g.UNITS['boss1']=None; fire('UNIT_SPELLCAST_CHANNEL_START','target'); assert box(); flush(); assert not box()
lua.execute('SECRET=setmetatable({},{__concat=function() error("read") end}) issecretvalue=function(v) return v==SECRET end CAST.boss1={SECRET,SECRET} UNITS.boss1=true'); W.now=W.now+10; s0=g.SND; fire('UNIT_SPELLCAST_START','boss1'); assert box() and g.SND==s0+1; print('secret cast shown')
fire('ENCOUNTER_END',585,'Lady Anacondra',1,5,1); flush(); fire('UNIT_SPELLCAST_START','target'); assert box(); flush(); ns.db.alertMobs=False; ns.Listen(); fire('UNIT_SPELLCAST_START','target'); assert not box(); ns.db.alertMobs=True; ns.Listen()
# ordinary enemies, by their name plates: a Druid of the Fang that is not the target
lua.execute('ON={} FIGHTS={nameplate1=true,nameplate2=true,nameplate3=false} UnitAffectingCombat=function(u) return FIGHTS[u] end local o=UnitName UnitName=function(u) return ({nameplate1="Druid of the Fang",nameplate2="Druid of the Fang",nameplate3="Deviate Shambler"})[u] or o(u) end')
def up(k): return lua.eval('function(k) local seen={} local function go(f) if seen[f] then return end seen[f]=true for i=1,60 do local n,v=debug.getupvalue(f,i) if not n then break end if n==k then return v end if type(v)=="function" and debug.getinfo(v).what~="C" then local r=go(v) if r~=nil then return r end end end end return go(NS.TestAlert) end')(k)
word=lambda: (up('sub').text,up('name').text); W.now+=10; g.CAST['boss1']=None
g.CAST['nameplate1']=lua.table("Druid's Slumber",False); s0=g.SND; fire('UNIT_SPELLCAST_START','nameplate1'); print(word()); assert box() and g.SND==s0+1 and word()==("Druid of the Fang casts","Druid's Slumber")
g.CAST['nameplate2']=lua.table("Healing Touch",False); fire('UNIT_SPELLCAST_START','nameplate2'); assert word()[0]=="Druid of the Fang casts" and up('name').text=="Healing Touch"
g.CAST['nameplate2']=None; fire('UNIT_SPELLCAST_INTERRUPTED','nameplate2'); assert box() and up('name').text=="Druid's Slumber" # the first one still casts
g.CAST['nameplate1']=None; fire('UNIT_SPELLCAST_STOP','nameplate1'); assert not box()
g.CAST['nameplate1']=lua.table("Lightning Bolt",False); fire('UNIT_SPELLCAST_START','nameplate1'); assert not box()
g.CAST['nameplate3']=lua.table("Sleep",False); fire('UNIT_SPELLCAST_START','nameplate3'); assert not box() # another pack
lua.execute('CAST.nameplate1={SECRET,SECRET}'); W.now+=10; s0=g.SND; fire('UNIT_SPELLCAST_START','nameplate1'); assert box() and g.SND==s0 and lua.eval('function(v) return v==SECRET end')(up('name').text) # seen, not heard
fire('NAME_PLATE_UNIT_REMOVED','nameplate1'); assert box()==False
lua.execute('C_NamePlate={GetNamePlateForUnit=function() return {} end}'); fire('UNIT_SPELLCAST_START','target'); assert not box(); lua.execute('C_NamePlate=nil') # its plate tells it
fire('ENCOUNTER_START',585,'Lady Anacondra',1,5); g.UNITS['boss1']=True; lua.execute('UnitIsUnit=function(a,b) return a=="nameplate1" and b=="boss1" end'); fire('UNIT_SPELLCAST_START','nameplate1'); assert not box() # the boss is told once
g.CAST['nameplate2']=lua.table("Sleep",False); fire('UNIT_SPELLCAST_START','nameplate2'); assert box(); fire('ENCOUNTER_END',585,'x',1,5,1); print('mobs ok')
flush(); ns.db.alert=False; ns.Listen(); g.CAST['boss1']=lua.table("Sleep",False); fire('UNIT_SPELLCAST_START','boss1'); assert not box(); ns.TestAlert(); assert box(); flush()
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); ns.db.alert=True; ns.Listen(); fire('UNIT_SPELLCAST_START','target'); assert not box()
print('tank ok')
# roles
allt=lambda: [(d.name,p,'\n'.join(strip(x) for x in ns.Page(i,p)[1].values())) for i,d in enumerate(ns.All.values(),1) for p in range(0,2+sum(1 for k in d.keys() if isinstance(k,int)))]
mk(cls='SHAMAN',inst=('Wailing Caverns',43)); assert ns.Role()==('S',True)
g.ROLE.player='HEALER'; fire('PLAYER_ROLES_ASSIGNED'); assert ns.Role()==('H',True) and 'Healer:' in txt()
fire('ENCOUNTER_START',585,'Lady Anacondra',1,5); print(txt()); assert 'Heal the tank up early' in txt(); fire('ENCOUNTER_END',585,'x',1,5,1)
seen={}
for r in 'YHS':
    ns.db.role=r; T=allt(); seen[r]=T
    for t in T: assert '{' not in t[2] and ('You:' in t[2] or t[1]==0 or 'done' in t[2] or 'tanked' in t[2]),t
    print(r,'longest',max(len(t[2]) for t in T),'differ from the tank',sum(a!=b for a,b in zip(T,seen['Y'])))
assert any('Poison on the tank' in t[2] for t in seen['H']) and any('Poison on you' in t[2] for t in seen['Y'])
ns.db.role=None; order=[]
for i in range(4): ns.TurnRole(); order.append(ns.Role()[0]+str(ns.Role()[1]))
print(order); assert order==['YFalse','HFalse','SFalse','HTrue']
lua.execute('KN={[8042]=true,[526]=true} C_SpellBook={IsSpellKnown=function(i) return KN[i] or false end} C_Spell={GetSpellName=function(i) return ({[8042]="Earth Shock",[526]="Cure Poison"})[i] or "x" end}')
fire('PLAYER_ENTERING_WORLD'); ns.db.run.page=0; ns.Refresh(); print(txt()[:420]); assert 'Interrupt: Earth Shock' in txt() and 'Cure poison: Cure Poison' in txt() and 'magic' not in txt()
g.MP.player=45; assert 'mana is 45%' in ns.Ready()[0]; g.ROLE.player='DAMAGER'; assert ns.Ready()[0] is None; g.MP.player=None
mk(cls='MAGE',inst=('Wailing Caverns',43),db='{auto=false}'); assert win().shown; ns.db.auto=False; mk(cls='MAGE',inst=('Wailing Caverns',43),db='{auto=false,forAll=true}'); assert not win().shown
print('roles ok')

lua=None; O=MOCK; MOCK+='\nC_AddOns={IsAddOnLoaded=function(n) return n=="Tanklight" end}'; mk(); assert any('delete the folder Tanklight' in x for x in g.SAY.values()); MOCK=O; mk(); assert not any('delete the folder' in x for x in g.SAY.values()); print('renamed ok')

# raids
mk(cls='WARRIOR',lvl=60,inst=('Barrow Deeps',3050)); lua.execute('RAID=true function IsInRaid() return RAID end MT=nil function GetPartyAssignment(a,u) return a=="MAINTANK" and u==MT end function UnitIsUnit(a,b) return a==b end')
i=next(k for k,d in enumerate(ns.All.values(),1) if d.name=='Barrow Deeps'); g.TGT='Chillhowl'; fire('PLAYER_TARGET_CHANGED'); print(txt()); assert 'mark on you' in txt() and 'Off tank:' in txt()
g.MT='raid3'; ns.Refresh(); assert ns.Role(True)==('O',True) and 'mark on the tank' in txt() and 'Main tank:' in txt() and 'Take him at about 10' in txt()
g.MT='player'; ns.Refresh(); assert ns.Role(True)==('Y',True); g.MT=None
order=[]
for k in range(5): ns.TurnRole(True); order.append(ns.Role(True)[0]+str(ns.Role(True)[1])[0])
print(order); assert order==['YF','OF','HF','SF','YT']
ns.db.role='O'; assert ns.Role(False)[0]=='Y'
g.TGT='Khalith the Dreadspinner'; fire('PLAYER_TARGET_CHANGED'); print(txt()); assert 'Your class: Hamstring' in txt()
g.TGT='Darlissa'; fire('PLAYER_TARGET_CHANGED'); assert 'Ravus and Darlissa' in txt()
fire('ENCOUNTER_START',9999,'Chillhowl',1,10); assert 'Chillhowl' in txt() and 'Main tank:' not in txt(); fire('ENCOUNTER_END',9999,'Chillhowl',1,10,1); assert ns.Dead(i,1)
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); g.NOW=1000+3*86400; g.INST=lua.table('Barrow Deeps',3050); fire('PLAYER_ENTERING_WORLD'); flush(); assert ns.Dead(i,1)
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); g.NOW=1000+10*86400; g.INST=lua.table('Barrow Deeps',3050); fire('PLAYER_ENTERING_WORLD'); flush(); assert not ns.Dead(i,1)
for nm,mp in (("Onyxia's Lair",249),('Hyjal Summit',3051),('The Barrow Deeps',7)): mk(cls='SHAMAN',lvl=60,inst=(nm,mp)); assert win().shown and 'Before' in txt(),nm
g.INST=lua.table("Onyxia's Lair",249); mk(cls='SHAMAN',lvl=60,inst=("Onyxia's Lair",249)); fire('ENCOUNTER_START',1084,'Onyxia',1,40); assert 'Tremor Totem' in txt()
for r in 'YOHS':
    ns.db.role=r
    for k,d in enumerate(ns.All.values(),1):
        if d.raid:
            for p in range(0,2+sum(1 for x in d.keys() if isinstance(x,int))):
                o=' / '.join(strip(x) for x in ns.Page(k,p)[1].values()); assert '{' not in o,o
                if p and 'Well' not in o: assert 'Nothing special' not in o,o
                M=max(globals().get('M',(0,)),(len(o),d.name,p,r))
print('longest raid page',M)
lua.execute('function IsInRaid() return true end function UnitIsUnit(a,b) return a==b end'); g.FORM=18; g.HP=lua.table_from({'raid%d'%k:(0 if k==4 else 100) for k in range(2,41)}); ns.db.role='Y'; s=ns.Ready(); print(s); assert 'is dead' in s[0]
import time; t=time.time(); [ns.Ready() for _ in range(300)]; print('ready with 40: %.2f ms'%((time.time()-t)/0.3))
ns.ToggleList(); ns.ToggleList(); print('raids ok')

# the window "On the way"
mk(inst=('Wailing Caverns',43)); w=g.EncounterlightWay; assert w.shown and 'Druid of the Fang' not in txt()
wt=lambda: next(strip(x) for x in lua.eval('function() local o={} for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="drawWay" then for j=1,20 do local m,t=debug.getupvalue(v,j) if m=="wayText" then o[1]=t.text end end end end return o end')().values())
print(wt()[:120]); assert wt().startswith('Druid of the Fang: puts')
fire('ENCOUNTER_START',585,'Lady Anacondra',1,5); assert not w.shown; fire('ENCOUNTER_END',585,'x',1,5,1); assert w.shown
ns.db.way=False; ns.Refresh(); assert not w.shown; ns.db.run.page=0; ns.Refresh(); assert 'Druid of the Fang' in txt()
ns.db.way=True; ns.db.trash=False; ns.Refresh(); assert not w.shown; ns.db.trash=True
lua.execute('EncounterlightWay.GetLeft=function() return 300 end EncounterlightWay.GetTop=function() return 700 end'); w.onOnDragStop(w); assert list(ns.db.wayAt.values())==[300,700]
print('way ok')

# rare ones, when the game keeps secret who died
lk=lambda i:'|cff0070dd|Hitem:%d::::|h[x]|h|r'%i
def end():
    mk(inst=('Wailing Caverns',43)); lua.execute('SEC={} function issecretvalue(v) return v==SEC end DEAD={} MO=nil GUID={} function UnitIsDead(u) return DEAD[u] or false end function UnitIsPlayer() return false end function UnitGUID(u) return GUID[u] end local ue,un=UnitExists,UnitName function UnitExists(u) if u=="mouseover" then return MO~=nil end return ue(u) end function UnitName(u) if u=="mouseover" then return MO end return un(u) end')
    for e in range(585,593): fire('ENCOUNTER_END',e,'x',1,5,1)
    fire('UNIT_DIED',g.SEC); assert 'did not see it die: Deviate Faerie Dragon' in txt() and 'Still standing' not in txt(); 
gone=lambda: 'Well tanked' in txt() and 'Faerie' not in txt()
end(); print(txt()); lua.execute('function GetLootRollItemLink(i) return i==3 and "%s" or SEC end'%lk(5243)); fire('START_LOOT_ROLL',4); assert not gone(); fire('START_LOOT_ROLL',3); print(txt()); assert gone()
end(); fire('CHAT_MSG_LOOT',g.SEC); fire('CHAT_MSG_LOOT','Bo receives loot: %s.'%lk(6632)); assert gone()
end(); g.MO='Deviate Faerie Dragon'; fire('UPDATE_MOUSEOVER_UNIT'); assert not gone(); g.DEAD['mouseover']=True; g.GUID['mouseover']=g.SEC; fire('UPDATE_MOUSEOVER_UNIT'); assert gone()
end(); g.TGT=g.SEC; g.DEAD['target']=True; fire('UNIT_DIED',g.SEC); assert not gone(); g.TGT='Deviate Faerie Dragon'; fire('PLAYER_REGEN_ENABLED'); assert gone()
end(); lua.execute('function GetNumLootItems() return 2 end function GetLootSourceInfo(i) return i==2 and "Creature-0-1-43-1-5912-0" or SEC,1 end'); fire('LOOT_OPENED'); assert gone()
# early in the run: the page being read stays
mk(inst=('Wailing Caverns',43)); fire('ENCOUNTER_END',585,'x',1,5,1); a=txt(); fire('CHAT_MSG_LOOT','%s'%lk(5243)); assert txt()==a and [ns.Dead(ns.db.run.part,k) for k in ns.All[ns.db.run.part].keys() if isinstance(k,int) and 'Faerie' in ns.All[ns.db.run.part][k].name]==[True],(a,txt())
fire('ENCOUNTER_END',587,'x',1,5,1); assert '/9' in txt() or 'Pythas' in txt() or 'Kresh' in txt()
print('rare ok')

# the healer's mana, secret as in the game: the curve decides what is seen
mk(inst=None); lua.execute("""SECRET={} P={party1=80} RL={party1="HEALER"} issecretvalue=function(v) return v==SECRET end function UnitExists(u) return u=="party1" or u=="party2" end function UnitClass(u) return "x",u=="player" and "DRUID" or CL and CL[u] or "MAGE" end
function UnitPower() return SECRET end function UnitPowerMax() return SECRET end function UnitGroupRolesAssigned(u) return RL[u] or "NONE" end Enum=Enum or {} Enum.LuaCurveType={Step=1} CurveConstants={ScaleTo100={sc=true}}
C_CurveUtil={CreateCurve=function() local c={p={}} function c:SetType() end function c:AddPoint(x,y) self.p[#self.p+1]={x,y} end return c end}
SC=1 function UnitPowerPercent(u,t,m,c) local v=P[u]/100*SC if c.sc then return P[u] end local r for _,q in ipairs(c.p) do if v>=q[1] then r=q[2] end end return r end DEADU={} function UnitIsDeadOrGhost(u) return DEADU[u] or false end""")
lua.execute("local mk=CreateFrame function CreateFrame(...) local f=mk(...) f.SetAlpha=function(s,a) s.alpha=a end return f end"); g.INST=lua.table('Wailing Caverns',43); fire('PLAYER_ENTERING_WORLD'); flush()
fs=lua.eval('function(s) return s.fmt end')
lua.execute('function TICK() NS.Mana() NS.DrawMana() end'); g.TICK(); m=g.EncounterlightMana; assert m.alpha==0
for sc in (1,100):
    g.SC=sc
    for p,a in ((100,0),(26,0),(25,0),(24,1),(3,1),(0,1),(60,0)): g.P['party1']=p; g.TICK(); assert m.alpha==a,(sc,p,m.alpha)
g.P['party1']=9; g.TICK(); assert m.shown; g.DEADU['party1']=True; g.TICK(); assert not m.shown; g.DEADU['party1']=False
g.RL=lua.table(); g.CL=lua.table_from({'party2':'PRIEST'}); assert ns.Healer()=='party2'; g.CL['party1']='SHAMAN'; assert ns.Healer() is None; g.TICK(); assert not m.shown
g.CL['party1']='MAGE'; g.P['party2']=10; g.TICK(); assert m.shown; ns.db.mana=False; g.TICK(); assert not m.shown
ns.db.mana=True; lua.execute('function UnitPower() return 10 end function UnitPowerMax() return 100 end UnitPowerPercent=nil'); g.TICK(); assert m.shown and m.alpha==1
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); g.TICK(); assert not m.shown
print('mana ok')

# did I interrupt it?
mk(inst=None); g.T0=100
lua.execute("""SEC={} issecretvalue=function(v) return v==SEC end function GetTime() return T0 end function UnitGUID(u) return u=="player" and "ME" or u=="pet" and "PET" or nil end function UnitCanAttack(a,u) return u~="friend" end
C_Spell=C_Spell or {} C_Spell.GetSpellName=function(i) return i==SEC and SEC or ({[1]="War Stomp",[2]="Claw",[3]="Healing Touch"})[i] end function UnitNameFromGUID(x) return x end BUSY=nil function UnitCastingInfo(u) if u=="target" and BUSY then return "x",1,1,1,1,1,1,false end end function UnitChannelInfo() end""")
def K(): k=g.EncounterlightKick; r=k and k.shown and k.text.text or None; return r
def later(s): g.T0+=s; flush()
def stomp(): fire('UNIT_SPELLCAST_SENT','player','x','y',1); fire('UNIT_SPELLCAST_SUCCEEDED','player','y',1)
fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',3,'OTHER'); assert K() is None                       # somebody else
fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',3,'ME'); assert K()=='Interrupted!'; print('mine:',K()); fire('UNIT_SPELLCAST_INTERRUPTED','target','c',3,'ME'); later(3); assert K() is None
fire('UNIT_SPELLCAST_INTERRUPTED','target','c',3,'PET'); assert K()=='Interrupted!'; later(3)
# the name is secret: by the own stun just before, or just after
fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',g.SEC,g.SEC); assert K() is None; later(3)
g.BUSY=True; stomp(); g.T0+=.2; fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',g.SEC,g.SEC); assert K()=='Interrupted!'; n=g.EncounterlightKick; later(3); assert K() is None
fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',3,None); g.T0+=.1; stomp(); assert K()=='Interrupted!'; later(3); assert K() is None
# pressed while it cast, and it went on; pressed with nobody casting; another spell
stomp(); lua.execute('local t=W.timers W.timers={} T0=T0+.6 for _,f in ipairs(t) do f() end'); assert K()=='Not interrupted'; print('missed:',K()); later(3); assert K() is None
g.BUSY=None; stomp(); lua.execute('local t=W.timers W.timers={} T0=T0+.6 for _,f in ipairs(t) do f() end'); assert K() is None
g.BUSY=True; fire('UNIT_SPELLCAST_SENT','player','x','y',2); fire('UNIT_SPELLCAST_SUCCEEDED','player','y',2); later(1); assert K() is None
fire('UNIT_SPELLCAST_CHANNEL_STOP','nameplate1','c',3,None); assert K() is None
ns.db.kick=False; ns.Listen(); fire('UNIT_SPELLCAST_INTERRUPTED','nameplate1','c',3,'ME')
assert K() is None; print('kick ok')
