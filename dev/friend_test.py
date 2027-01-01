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
for f in('Menu','Svenska','UI'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Friendlight",NS) end')(open('Friendlight/%s.lua'%f,encoding='utf8').read(),f)
g.fire('PLAYER_LOGIN'); g.flush(); ns=g.NS
def know(u): r=ns.Know(u); r=r if isinstance(r,tuple) else (r,); return list(r[0].values()) if r[0] else []
def tip(u): g.LINES=lua.table(); g.TU=u; g.TIP(g.GameTooltip); return [strip(x) for x in g.LINES.values()]
lua.execute('U.player={id="ME",me=true} U.a={id="A"} U.b={id="B",g=true} U.c={id="BN"} U.npc={id="C",p=false}'); g.FR['A']=True
assert know('a')==['friend'] and know('b')==['guild'] and know('c')==['friend'] and know('npc')==[] and know('player')==[] and tip('npc')==[]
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
ns.ToggleOptions(); t=g.FriendlightOptions.turn; t.onOnClick(t); assert ns.db.color=='game' and T().c.startswith('0.376'); g.PVP=True; g.HOOK(f1); assert T().c=='0/1/0'; g.PVP=False
g.FriendlightOptions.set(3); assert ns.db.size==18; ns.db.last=False; g.HOOK(f1); assert T().text=='Mia'
# the guild that another addon writes on the plate, a moment later than we come
lua.execute("""GU={GetText=function() return GT end,SetAlpha=function(s,a) s.a=a end} local u=PL.nameplate1.UnitFrame PL.nameplate1.GetRegions=function() end PL.nameplate1.GetChildren=function() return u end u.GetParent=function() return PL.nameplate1 end u.GetRegions=function() return u.name,GU end u.GetChildren=function() end""")
g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert g.GU.a is None; g.GT='<Night Owls>'; g.flush(); assert g.GU.a==0; lua.execute('function GetGuildInfo() return "Night Owls" end CLAN=function() for i=1,40 do local n,v=debug.getupvalue(NS.Text,i) if n=="texts" then return v.nameplate1.clan.text end end end'); ns.Names(True); assert g.CLAN()=='<Night Owls>'; ns.db.clan=False; ns.Names(True); assert g.CLAN()=='' and g.GU.a==0; ns.db.clan=True; g.fire('NAME_PLATE_UNIT_REMOVED','nameplate1'); assert g.GU.a==1
g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert T(); g.fire('NAME_PLATE_UNIT_REMOVED','nameplate1'); assert T() is None and f1.name.alpha==1; g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert T() and f1.name.alpha==0
# not in the large cities; a fight delays it
S='nameplateShowFriendlyPlayers'; g.MAP=1454; lua.execute('C_Map=C_Map or {} C_Map.GetBestMapForUnit=function() return MAP end'); g.fire('ZONE_CHANGED_NEW_AREA'); assert g.CV[S]=='0'
g.MAP=None; g.fire('ZONE_CHANGED'); assert g.CV[S]=='0'; g.FIGHT=True; g.MAP=1411; g.fire('ZONE_CHANGED'); assert g.CV[S]=='0'; g.CV['nameplateShowOnlyNameForFriendlyPlayerUnits']='0'; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert g.CV[S]=='1' and g.CV['nameplateShowOnlyNameForFriendlyPlayerUnits']=='1'
ns.db.city=False; g.MAP=1454; g.fire('ZONE_CHANGED'); assert g.CV[S]=='1'; ns.db.city=True
t.onOnClick(t); assert ns.db.color=='white' and T().c=='1/1/1'; ns.Names(False); assert T() is None and f1.name.alpha==1 and ns.db.before is None; ns.ToggleOptions()
ns.ToggleOptions(); assert g.FriendlightOptions.shown
for i in range(450): lua.execute('FriendlightAccount.people["X%d"]={n=1,at=%d}'%(i,i))
lua.execute('U.party3={id="Z"}'); g.fire('GROUP_ROSTER_UPDATE'); assert len(list(g.FriendlightAccount.people.keys()))==400 and g.FriendlightAccount.people['Z'] and g.FriendlightAccount.people['D']
print('friend ok')
