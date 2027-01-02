"""The notebook: only what our data doesn't know; drops counted once a body; copied as text."""
import re
from test import *
lua,g,W,ns=start('DRUID','Tauren',24)
head=lambda f:open(f,encoding='utf8').read().split('the same\n')[0]
assert head('Pathlight/Notes.lua')==head('Lootlight/Notes.lua')
fire=lambda e,*a:g.fire(e,*a)
lua.execute('''NPC={3443,"Falla Sagewind"} function UnitGUID(u) return u=="npc" and "Creature-0-1-1-1-"..NPC[1].."-00AB12" or nil end function UnitName(u) return u=="npc" and NPC[2] or "Me" end
QQ=0 function GetQuestID() return QQ end function GetTitleText() return "Title"..QQ end function GetRewardXP() return 2000 end function GetRewardMoney() return 50 end function GetNumQuestChoices() return 2 end function GetNumQuestRewards() return 0 end
function GetQuestItemLink(k,i) return "|Hitem:"..(100+i)..":0|h" end''')
n=lambda:g.PathlightNotes
W.c,W.x,W.y=1,-602,-2260
g.QQ=6981; fire('QUEST_COMPLETE'); assert not n() or not list((n().quest or {}).keys())
g.QQ=999999; fire('QUEST_DETAIL'); q=n().quest[999999]; print(dict(q.items())); assert q.after==6981 and '3443 Falla' in q['from']
fire('QUEST_COMPLETE'); assert q.xp==2000 and q.choice=='101,102'
lua.execute('NPC={777,"Nobody Known"}'); fire('GOSSIP_SHOW'); print(n().npc[777]); assert n().npc[777].startswith('new Nobody Known 1:')
assert n().npc[3443] is None
ns.NoteFlight(22,25,100,None); ns.NoteFlight(22,23,100,98); assert n().flight['22>25']==100 and n().flight['22>23'] is None
t=g.LightNotes.Text(); print(t); assert 'Q 999999|title=Title999999' in t and 'flight 22>25 100' in t
lua.execute('function GetInstanceInfo() return "Deep Cave","party",1,"",5,0,false,43 end'); fire('PLAYER_ENTERING_WORLD'); g.flush(); print(n().game and dict(n().game.items())); assert any(str(k)=='43' for k in n().game)
ns.db.notes=False; g.QQ=999998; fire('QUEST_DETAIL'); assert n().quest[999998] is None
# Lootlight
import keep_test as K
lua,g,ns,fire=K.mk('DRUID',20,dict(K.I),{},('Staves',))
load=lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')
for f in('Drops','Source','Notes'): load(open('Lootlight/%s.lua'%f).read(),'@'+f)
ids=sorted(K.I)[:3]; lua.execute('BODY={} function GetLootSourceInfo(s) return unpack(BODY[s]) end function UnitGUID() return BODY[1][1] end function UnitName() return "Old Lizard" end function GetNumLootItems() return #LOOT end function GetLootSlotLink(i) return "|Hitem:"..LOOT[i]..":0|h" end')
def loot(things): # [(item, guid)]
    lua.execute('LOOT={%s} BODY={%s}'%(','.join(str(i) for i,_ in things),','.join('{"Creature-0-1-1-1-%d-0%s",1}'%w for _,w in things))); fire('LOOT_OPENED')
loot([(ids[0],(3131,'AA')),(ids[1],(3131,'AA'))]); loot([(ids[0],(3131,'AA'))]); loot([(ids[0],(3131,'AB'))]); loot([(ids[1],(3131,'AC'))])
d=g.LootlightNotes.drops[3131]; print(d.n,dict(d['items'].items())); assert d.n==3 and d['items'][ids[0]]==2
c=ns.Counted(ids[0]); print(c); assert c[0]==2 and c[1]==3 and c[2]=='Old Lizard'
lua.execute('L={} function TIPPER() return {AddDoubleLine=function(s,a,b) L[#L+1]=a.." "..b end,AddLine=function(s,a) L[#L+1]=a end} end'); ns.SourceTip(g.TIPPER(),ids[0]); print(list(g.L.values())); assert 'You found it: Old Lizard 2 of 3' in list(g.L.values())
fire('ENCOUNTER_END',585,'Serpentis',1,5,1); lua.execute('function GetLootRollItemLink() return "|Hitem:5:0|h" end'); fire('START_LOOT_ROLL',1); b=g.LootlightNotes.drops['boss 585']; assert b.n==1 and b['items'][5]==1
t=g.LightNotes.Text(); print(t); assert 'D 3131 Old Lizard 3 |' in t
print('notes ok')
