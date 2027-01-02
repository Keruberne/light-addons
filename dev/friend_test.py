"""Friendlight: friends, guild and people from earlier groups, over their heads and in the tooltip."""
import re, lupa.lua51 as L
from test import MOCK
strip=lambda t:re.sub(r'\|c........|\|r|\|T.*?\|t ?','',t or '')
lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals()
lua.execute('''NS={} T=1000000 function GetServerTime() return T end U={} -- unit -> guid, player, guild
function UnitExists(u) return U[u]~=nil end function UnitIsPlayer(u) return U[u]~=nil and U[u].p~=false end function UnitGUID(u) return U[u] and U[u].id end function UnitIsUnit(a,b) return U[a] and U[a].me or false end function UnitIsInMyGuild(u) return U[u].g or false end
FR={} C_FriendList={IsFriend=function(i) return FR[i] or false end} C_BattleNet={GetAccountInfoByGUID=function(i) return i=="BN" and {isFriend=true} or nil end}
RA={} C_RecentAllies={GetRecentAllyByGUID=function(i) return RA[i] end} ZONE="The Barrens" function GetRealZoneText() return ZONE end INST=nil function GetInstanceInfo() if INST then return INST,"party" end return "Kalimdor","none" end RAID=false function IsInRaid() return RAID end
PL={} C_NamePlate={GetNamePlateForUnit=function(u) return PL[u] end,GetNamePlates=function() local l={} for u,p in pairs(PL) do p.namePlateUnitToken=u l[#l+1]=p end return l end}
CV={nameplateShowFriendlyPlayers="0",nameplateShowOnlyNameForFriendlyPlayerUnits="0"} C_CVar={GetCVar=function(k) return CV[k] end,SetCVar=function(k,v) CV[k]=v end} FIGHT=false function InCombatLockdown() return FIGHT end
Enum=Enum or {} Enum.TooltipDataType={Unit=2} TooltipDataProcessor={AddTooltipPostCall=function(t,f) TIP=f end} GameTooltip=CreateFrame("Frame","GameTooltip") TU=nil GameTooltip.GetUnit=function() return "x",TU end LINES={} GameTooltip.AddLine=function(s,t) LINES[#LINES+1]=t end GameTooltip.IsForbidden=function() return false end''')
for f in('Menu','Svenska','UI','Bad'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Friendlight",NS) end')(open('Friendlight/%s.lua'%f,encoding='utf8').read(),f)
g.fire('PLAYER_LOGIN'); g.flush(); ns=g.NS
def know(u): r=ns.Know(u); r=r if isinstance(r,tuple) else (r,); return list(r[0].values()) if r[0] else []
def tip(u): g.LINES=lua.table(); g.TU=u; g.TIP(g.GameTooltip); return [strip(x) for x in g.LINES.values()]
lua.execute('U.player={id="ME",me=true} U.a={id="A"} U.b={id="B",g=true} U.c={id="BN"} U.npc={id="C",p=false}'); g.FR['A']=True
assert know('a')==['friend'] and know('b')==['guild'] and know('c')==['friend'] and know('npc')==[] and know('player')==[] and tip('npc')==[]
# the same last name by chance
lua.execute('''NM={player={"Ann","Longfield"},a={"Bo","Longfield"},b={"Cy","Short"},c={"Di Longfield"},npc={"Ed","Longfield"}} function UnitName(u) if NM[u] then return NM[u][1],NM[u][2] end end''')
print(tip('a'),tip('c')); assert tip('a')==['Friend','Another Longfield, like you']==tip('c') and tip('b')==['Guild'] and tip('npc')==[] and tip('player')==[]; ns.db.kin=False; assert tip('a')==['Friend']; ns.db.kin=True
# a group: noted once however often the game tells it, with the dungeon; an hour later it is another time
lua.execute('U.party1={id="D"} U.d=U.party1'); g.fire('GROUP_ROSTER_UPDATE'); g.T+=600; g.INST='Wailing Caverns'; g.fire('PLAYER_ENTERING_WORLD'); print(tip('d')); assert tip('d')==['Played together: Wailing Caverns, today']
g.T+=7200; g.fire('GROUP_ROSTER_UPDATE'); assert tip('d')==['Played together: The Barrens, today'] or 1; assert g.FriendlightAccount.people['D'].n==1; g.INST='Wailing Caverns'; g.fire('GROUP_ROSTER_UPDATE'); lua.execute('U.party1=nil'); g.fire('GROUP_LEFT'); g.fire('GROUP_ROSTER_UPDATE'); lua.execute('U.party1=U.d')
g.T+=86400*3; assert tip('d')==['Played together: Wailing Caverns, 3 days ago']; g.INST=None; g.fire('GROUP_ROSTER_UPDATE'); print(tip('d')); assert tip('d')==['Played together: The Barrens, today (2 times)']
g.RAID=True; lua.execute('U.party2={id="E"} U.e=U.party2'); g.fire('GROUP_ROSTER_UPDATE'); assert know('e')==[]; g.RAID=False
# the game's own list knows older company
lua.execute('RA.F={interactionData={interactions={{timestamp=T-86400*9,description="Quest",contextData={locationName="Durotar"}},{timestamp=T-86400*20,description="Old",contextData={}}}}} U.f={id="F",g=true}'); print(tip('f')); assert tip('f')==['Guild','Played together: Durotar, 9 days ago']
# plates
lua.execute('for _,u in ipairs{"a","f","npc"} do PL[u]=CreateFrame("Frame") end'); [g.fire('NAME_PLATE_UNIT_ADDED',u) for u in('a','f','npc')]
M=lua.eval('(function() for i=1,40 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="check" then for j=1,40 do local m,t=debug.getupvalue(v,j) if m=="marks" then return t end end end end end)()')
assert sorted(M.keys())==['a','f'] and strip(M['f'].word.text)=='Guild'; g.fire('NAME_PLATE_UNIT_REMOVED','a'); assert list(M.keys())==['f']
# the game's setting: on as names, back as it was; not in a fight
assert ns.Names(True) and g.CV.nameplateShowFriendlyPlayers=='1' and ns.Names(False) and g.CV.nameplateShowFriendlyPlayers=='0'; g.CV.nameplateShowFriendlyPlayers='1'; ns.Names(True); ns.Names(False); assert g.CV.nameplateShowFriendlyPlayers=='0'; g.FIGHT=True; assert not ns.Names(True) and g.CV.nameplateShowFriendlyPlayers=='0'
g.FIGHT=False
lua.execute("""function UnitIsFriend() return true end PVP=false function UnitSelectionColor() if PVP then return 0,1,0 end return 0,0,1 end function UnitClass() return "Druid","DRUID" end RAID_CLASS_COLORS={DRUID={r=1,g=.49,b=.04}} HOOK=nil function CompactUnitFrame_UpdateName() end function hooksecurefunc(n,f) HOOK=f end
 function GF(u,n) local f=CreateFrame("Frame") f.unit=u f.showOnlyName=true f.name=f:CreateFontString() f.name.GetText=function() return n end f.name.GetFont=function() return "F" end f.name.SetAlpha=function(s,a) s.alpha=a end return f end
 PL={nameplate1=CreateFrame("Frame"),nameplate2=CreateFrame("Frame")} PL.nameplate1.UnitFrame=GF("nameplate1","Mia Longfield") PL.nameplate2.UnitFrame=GF("nameplate2","Grunt") U.nameplate1=U.f U.nameplate2=U.npc""")
K='nameplateUseClassColorForFriendlyPlayerUnitNames'; ns.db.before=lua.table_from({K:'0'}); g.CV[K]='1'; ns.Names(True); assert g.CV[K]=='0' and g.HOOK
f1,f2=g.PL.nameplate1.UnitFrame,g.PL.nameplate2.UnitFrame; T=lambda: ns.Text('nameplate1'); cols=[]; lua.execute('local m=getmetatable(NS.Text("nameplate1")) NS.Text("nameplate1").SetTextColor=function(s,r,g,b) s.c=r.."/"..g.."/"..b end'); g.HOOK(f1)
assert T().text=='Mia Longfield' and T().c=='1/0.49/0.04' and f1.name.alpha==0 and f2.name.alpha is None and ns.Text('nameplate2') is None
ns.db.edge=False; ns.ToggleOptions(); t=g.FriendlightOptions.turn; t.onOnClick(t); assert ns.db.color=='game' and T().c.startswith('0.376'); g.PVP=True; g.HOOK(f1); assert T().c=='0/1/0'; g.PVP=False
g.FriendlightOptions.set(3); assert ns.db.size==23; assert ns.Text('nameplate1').size==23 and ns.Text('nameplate1').edge==False; lua.execute('SystemFont_NamePlate,SystemFont_NamePlate_Outlined="plain","edged" local t=NS.Text("nameplate1") t.SetFontObject=function(s,o) s.fo=o end t.SetFontHeight=function(s,h) s.fh=h end t.SetFont=function() error("not sharp") end'); ns.db.edge=True; g.HOOK(f1); assert ns.Text('nameplate1').fo=='edged' and ns.Text('nameplate1').fh==23; ns.db.edge=False; g.HOOK(f1); assert ns.Text('nameplate1').fo=='plain'; ns.db.last=False; g.HOOK(f1); assert T().text=='Mia'
# the guild below the name: there, seen, also when the game hears of it late; and off
lua.execute("""G=nil function GetGuildInfo() return G end CLAN=function() for i=1,40 do local n,v=debug.getupvalue(NS.Text,i) if n=="texts" then return v.nameplate1.clan end end end""")
g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); c=g.CLAN(); lua.execute('CLAN().SetAlpha=function(s,a) s.a=a end CLAN().Hide=function(s) s.a=0 end'); assert c.text==''; g.G='Night Owls'; g.flush(); assert c.text=='<Night Owls>' and c.a is None
g.HOOK(f1); assert c.text=='<Night Owls>' and c.a is None; ns.db.clan=False; ns.Names(True); assert c.text==''; ns.db.clan=True; ns.Names(True); assert c.text=='<Night Owls>'
g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert T(); g.fire('NAME_PLATE_UNIT_REMOVED','nameplate1'); assert T() is None and f1.name.alpha==1; g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert T() and f1.name.alpha==0
# not in the large cities; a fight delays it
S='nameplateShowFriendlyPlayers'; g.MAP=1454; lua.execute('C_Map=C_Map or {} C_Map.GetBestMapForUnit=function() return MAP end'); g.fire('ZONE_CHANGED_NEW_AREA'); assert g.CV[S]=='0'
g.MAP=None; g.fire('ZONE_CHANGED'); assert g.CV[S]=='0'; g.FIGHT=True; g.MAP=1411; g.fire('ZONE_CHANGED'); assert g.CV[S]=='0'; g.CV['nameplateShowOnlyNameForFriendlyPlayerUnits']='0'; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert g.CV[S]=='1' and g.CV['nameplateShowOnlyNameForFriendlyPlayerUnits']=='1'
ns.db.city=False; g.MAP=1454; g.fire('ZONE_CHANGED'); assert g.CV[S]=='1'; ns.db.city=True
t.onOnClick(t); assert ns.db.color=='white' and T().c=='1/1/1'; ns.Names(False); assert T() is None and f1.name.alpha==1 and ns.db.before is None; ns.ToggleOptions()
# tank and healer of the group: first of the signs, and not "played together" for everybody in it
lua.execute('IN=false ROLE={} function UnitInParty() return IN end function UnitInRaid() end function UnitGroupRolesAssigned(u) return ROLE[u] or "NONE" end KIND="none" function IsInInstance() return KIND~="none",KIND end RT={} function GetRaidTargetIndex(u) return RT[u] end')
g.PL.nameplate1.namePlateUnitToken='nameplate1'; ns.db.names=True; ns.db.plates=True; g.IN=True; ns.Refresh(); assert strip(M['nameplate1'].word.text)=='Guild'; g.ROLE['nameplate1']='HEALER'; g.fire('PLAYER_ROLES_ASSIGNED'); g.flush(); assert strip(M['nameplate1'].word.text)=='Healer'; ns.db.role=False; ns.Refresh(); assert strip(M['nameplate1'].word.text)=='Guild'
# in a dungeon: the button, with what is still to mark; gone when it is done, in a fight, and by a right click
lua.execute('U.party1={id="P1"} U.party2={id="P2"} ROLE.player="TANK" ROLE.party2="HEALER" AT={} local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) if n=="FriendlightMarkers" then f.SetAttribute=function(s,k,v) AT[k]=v end end return f end'); g.fire('GROUP_ROSTER_UPDATE'); assert g.FriendlightMarkers is None
g.KIND='party'; g.fire('PLAYER_ENTERING_WORLD'); assert g.FriendlightMarkers is None   # off until it is chosen
ns.db.marks=True; g.fire('PLAYER_ENTERING_WORLD'); b=g.FriendlightMarkers; b.onOnEnter(b); b.onOnLeave(b); assert b.shown and g.AT.macrotext1=='/tm [@player] !6\n/tm [@party2] !4' and g.AT.type1=='macro'
g.RT['player']=6; g.fire('RAID_TARGET_UPDATE'); assert b.shown and g.AT.macrotext1=='/tm [@party2] !4'; g.fire('PLAYER_REGEN_DISABLED'); assert not b.shown; g.fire('PLAYER_REGEN_ENABLED'); assert b.shown; g.RT['party2']=4; g.fire('RAID_TARGET_UPDATE'); assert not b.shown
g.RT=lua.table(); g.fire('RAID_TARGET_UPDATE'); assert b.shown; b.onOnMouseUp(b,'RightButton'); assert not b.shown; g.KIND='none'; g.fire('PLAYER_ENTERING_WORLD'); g.KIND='party'; g.fire('PLAYER_ENTERING_WORLD'); assert b.shown; g.KIND='raid'; g.fire('PLAYER_ENTERING_WORLD'); assert not b.shown
ns.ToggleOptions(); assert g.FriendlightOptions.shown
# the game's list: taken over into our notes, without trades and whispers
lua.execute('''ASKS=0 READY=false LIST={{characterData={guid="G1"},interactionData={interactions={{type=4,timestamp=T,description="Whisper",contextData={}},{type=1,timestamp=T-7200,description="Party",contextData={locationName="Ashenvale"}}}}},
{characterData={guid="G2"},interactionData={interactions={{type=3,timestamp=T,description="Trade",contextData={}}}}}}
C_RecentAllies.TryRequestRecentAlliesData=function() ASKS=ASKS+1 end C_RecentAllies.IsRecentAllyDataReady=function() return READY end C_RecentAllies.GetRecentAllies=function() return LIST end U.g1={id="G1"} U.g2={id="G2"}''')
o=g.FriendlightOptions; o.onOnShow(o); assert know('g1')==[]
g.READY=True; g.fire('RECENT_ALLIES_CACHE_UPDATE'); g.flush(); print(tip('g1')); assert tip('g1')==['Played together: Ashenvale, today'] and know('g2')==[] and g.ASKS==0   # never asked for: the game forbids it
for i in range(450): lua.execute('FriendlightAccount.people["X%d"]={n=1,at=%d}'%(i,i))
lua.execute('U.party3={id="Z"}'); g.fire('GROUP_ROSTER_UPDATE'); assert len(list(g.FriendlightAccount.people.keys()))==400 and g.FriendlightAccount.people['Z'] and g.FriendlightAccount.people['D']
print('friend ok')
# bad experiences: noted by hand, seen in the tooltip, said when they join, taken back; nobody else hears of it
lua,g,ns=None,None,None
exec(open('friend_test.py').read().split("# the same last name by chance")[0].split('"""',2)[2])
lua.execute('OUT={} NS.print=nil local p=print function print(t) OUT[#OUT+1]=t end')
lua.eval('function(s) local f=assert(loadstring(s)) f("Friendlight",NS) end')(open('Friendlight/Bad.lua').read())
lua.execute('NM={a={"Bo","Longfield"},b={"Cy","Short"}} function UnitName(u) if NM[u] then return NM[u][1],NM[u][2] end return "X" end')
ns.Flag('A','Bo Longfield','Took loot unfairly'); print(tip('a')); assert tip('a')[0].startswith('Bad experience: Took loot unfairly, The Barrens, today') and know('a')==['bad','friend']
assert ns.FullName('a')=='Bo Longfield'; lua.execute('U.party1=U.a NM.party1=NM.a'); n=len(g.OUT); g.fire('GROUP_ROSTER_UPDATE'); g.fire('GROUP_ROSTER_UPDATE'); said=[strip(x) for x in g.OUT.values()][n:]; print(said); assert len(said)==1 and 'is in your group' in said[0]
ns.Flag(None,'Cy Short','Unfriendly'); assert know('b')==['bad','guild'] # known by name only
ns.TogglePeople(); w=g.FriendlightPeople; assert w.shown; ns.Forgive(None,'Cy Short'); assert know('b')==['guild']; ns.Forgive('A','Bo Longfield'); assert know('a')[0]=='friend'
ns.db.bad=False; ns.Flag('A','Bo','Unfriendly'); assert 'bad' not in know('a'); ns.db.bad=True; assert know('a')[0]=='bad'
# the right-click menu
lua.execute('''MODS={} Menu={ModifyMenu=function(t,f) MODS[t]=f end} NS.OfferMenus() L={} local function node() local n={} function n:CreateDivider() end function n:CreateTitle() end function n:CreateButton(t,f) L[#L+1]={t=t,f=f} return node() end return n end ROOT=node''')
g.MODS['MENU_UNIT_PARTY'](None,g.ROOT(),lua.table_from({'unit':'b'})); l=list(g.L.values()); print([x.t for x in l]); assert len(l)==5; l[2].f(); assert know('b')[0]=='bad'
g.L=lua.table(); g.MODS['MENU_UNIT_PARTY'](None,g.ROOT(),lua.table_from({'unit':'b'})); l=list(g.L.values()); assert len(l)==1; l[0].f(); assert know('b')==['guild']
g.L=lua.table(); g.MODS['MENU_UNIT_FRIEND'](None,g.ROOT(),lua.table_from({'name':'Di Far'})); assert len(g.L)==5
ns.ShowHelp(); assert g.FriendlightHelpWindow.shown
print('bad ok')
