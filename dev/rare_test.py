"""A rare enemy close by, the map of their places, and quests shared or finished in a group."""
import test
from test import *
test.MOCK+='''
NOWT=1000 function GetTime() return NOWT end SAIDP={} function SendChatMessage(m,c) SAIDP[#SAIDP+1]=c..":"..m end FIGHT=false function InCombatLockdown() return FIGHT end
UU={} function UnitClassification(u) return UU[u] and UU[u].k or "normal" end local un=UnitName function UnitName(u) if UU[u] then return UU[u].n end return un and un(u) end function UnitIsDead(u) return UU[u] and UU[u].dead or false end function UnitPlayerControlled() return false end
function UnitCanAttack() return true end local ug=UnitGUID function UnitGUID(u) if UU[u] then return UU[u].id end return ug and ug(u) end PARTY={} local ue=UnitExists function UnitExists(u) if PARTY[u] then return true end return ue and ue(u) end
GROUP=false function IsInGroup() return GROUP end function IsInRaid() return false end function GetQuestLink(q) return "["..q.."]" end
'''
lua,g,W,ns=start('DRUID','Tauren',25)
lua.execute('local l=UnitLevel function UnitLevel(u) if UU[u] then return UU[u].l end return l(u) end')
g.UU.nameplate1=lua.table_from({'k':'rare','n':'Dishu','l':13,'id':'A'}); g.UU.nameplate2=lua.table_from({'k':'rareelite','n':"Brother Ravenoak",'l':29,'id':'B'}); g.UU.nameplate3=lua.table_from({'k':'normal','n':'Boar','l':12,'id':'C'})
g.fire('NAME_PLATE_UNIT_ADDED','nameplate3'); assert not g.PathlightRare
g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); w=g.PathlightRare; assert w.shown and w.name.text=='Dishu' and w.what.text=='level 13, rare'
w.shown=False; g.fire('UPDATE_MOUSEOVER_UNIT'); g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert not w.shown # told once
g.NOWT+=700; g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert w.shown
g.FIGHT=True; g.fire('NAME_PLATE_UNIT_ADDED','nameplate2'); assert w.name.text=='Dishu'; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); w2=g.PathlightRare2; assert w.name.text=='Dishu' and w2.shown and w2.name.text=='Brother Ravenoak' and w2.what.text=='level 29, rare elite'
# a whole group of them: one below the other, each with its own button; a cross takes one away and the rest close up; the sixth pushes the oldest out
g.UU.nameplate4=lua.table_from({'k':'rareelite','n':'Thora','l':25,'id':'D'}); g.fire('NAME_PLATE_UNIT_ADDED','nameplate4'); w3=g.PathlightRare3; assert [x.name.text for x in(w,w2,w3)]==['Dishu','Brother Ravenoak','Thora'] and w3.shown
ns.RareGone(w2.r); assert w2.name.text=='Thora' and not w3.shown
for i in range(5,9): g.UU['nameplate%d'%i]=lua.table_from({'k':'rare','n':'R%d'%i,'l':20,'id':'x%d'%i}); g.fire('NAME_PLATE_UNIT_ADDED','nameplate%d'%i)
assert w.name.text=='Thora' and g.PathlightRare5.name.text=='R8' and not g.PathlightRare6
g.FIGHT=True; g.NOWT+=70; n=w.name.text; ns.RareGone(w.r); assert w.name.text==n; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert not w.shown and not w2.shown
ns.db.rare=False; g.NOWT+=700; w.shown=False; g.fire('NAME_PLATE_UNIT_ADDED','nameplate1'); assert not w.shown; ns.db.rare=True
# the game's own mark says where
lua.execute('C_VignetteInfo={GetVignetteInfo=function(x) return {name="Rathorian",atlasName=x=="v" and "VignetteKill" or "VignetteLoot",isDead=false,objectGUID="R"} end,GetVignettePosition=function() return {x=.5,y=.25} end}')
lua.execute('function F2(a) for _,f in ipairs(frames) do if f.ev and f.ev.VIGNETTE_MINIMAP_UPDATED then f.onOnEvent(f,"VIGNETTE_MINIMAP_UPDATED",a,true) end end end'); g.F2('box'); assert not w.shown; g.F2('v'); assert w.shown and w.name.text=='Rathorian'
# a finished quest: told only to a group where somebody else has it, once
lua.execute('ONQ={} C_QuestLog.IsUnitOnQuest=function(u,q) return ONQ[q] or false end')
q,p=899,4921
for x in(q,p): W.on[x]=True; W.prog[x]=lua.table()
def tick(): g.fire('QUEST_LOG_UPDATE'); g.flush()
W.prog[q]='all'; tick(); assert len(g.SAIDP)==0; W.prog[q]=lua.table(); g.GROUP=True; lua.execute('PARTY.party1=true'); tick(); g.ONQ[q]=True; W.prog[q]='all'; W.prog[p]='all'; tick(); tick()
print(list(g.SAIDP.values())); assert list(g.SAIDP.values())==['PARTY:Done: [899]']
ns.db.announce=False; W.prog[q]=lua.table(); tick(); W.prog[q]='all'; tick(); assert len(g.SAIDP)==1
# shared: on a route of mine it is taken, whatever section is open; grey or unknown: said, and left to me
lua.execute('TOOK=0 SHQ=857 function GetQuestID() return SHQ end function GetTitleText() return "Shared one" end function AcceptQuest() TOOK=TOOK+1 end local ip=UnitIsPlayer function UnitIsPlayer(u) if u=="questnpc" then return PL end return ip and ip(u) end PL=true')
said=lambda:list(W.said.values())[-1] if hasattr(W.said,'values') else W.said
g.fire('QUEST_DETAIL'); print(said()); assert g.TOOK==1
g.SHQ=999999; g.fire('QUEST_DETAIL'); print(said()); assert g.TOOK==1
g.PL=False; g.SHQ=857; g.fire('QUEST_DETAIL'); assert g.TOOK==1 # an ordinary giver: only the open section
g.PL=True; ns.db.shared=False; g.fire('QUEST_DETAIL'); assert g.TOOK==1
print('rare ok')
