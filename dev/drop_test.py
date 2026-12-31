src=open('scrap_test.py').read().split("ns.ShowBags('go'); b=")[0]
exec(src.replace("I[ID]=('Nugget Slug','',12,0,0,'')","I[ID]=('Nugget Slug','',12,0,0,''); I[900081]=('Fang','',15,0,0,''); I[900082]=('Talon','',15,0,0,'')"))
for i in I: g.ITEMS[i].price=8
g.ITEMS[900082].price=2; g.ITEMS[ID].price=0
lua.execute('''BAGS={[0]={{900081,3},{900082,20},{2589,5},{900082,2}}} INST=nil function IsInInstance() return INST~=nil,INST and "party" or "none" end function GetInstanceInfo() return INST end
local I0=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local r={I0(l)} if l:match("item:90008") then r[3]=0 end return unpack(r,1,14) end
FREE=5 C_Container.GetContainerNumFreeSlots=function(b) return b==0 and FREE or 0,0 end FIGHT=false
LOG={{isHeader=true,title="The Barrens"},{questID=1,title="A"},{isHeader=true,title="Wailing Caverns"},{questID=914,title="Leaders of the Fang"}}
C_QuestLog.GetNumQuestLogEntries=function() return #LOG end C_QuestLog.GetInfo=function(i) return LOG[i] end
C_QuestLog.GetQuestObjectives=function(q) return q==914 and {{text="1/1 Gem of Cobrahn",type="item",finished=true},{text="0/1 Gem of Pythas",type="item",finished=false}} or {{text="0/5 Hoof",type="item",finished=false}} end''')
def ev(e,*a): fire(e,*a); g.RUN()
def on(): return bool(g.LootlightRoom and g.LootlightRoom.shown)
box=lambda: g.LootlightRoom
def show(): return strip(box().head.text)+' | '+strip(box().row.name.text)+' | '+strip(box().row.say.text)
B='BAG_UPDATE_DELAYED'
g.FREE=2; ev(B); assert not on() # outside a dungeon two are enough
g.FREE=0; ev(B); assert on(); print(show()); assert 'full' in show() and 'Gem' not in show()
g.INST='Wailing Caverns'; g.FREE=3; ev(B); assert not on(); g.FREE=2; ev(B); print(show()); assert on() and 'still need Gem of Pythas.' in show() and 'Cobrahn' not in show() and 'Talon' in show() and 'x2 ' in show() and 'Hoof' not in show()
# another one, round and back
o=box().other; o.onOnClick(o); print(show()); assert 'Fang' in show(); o.onOnClick(o); assert 'Linen' in show(); o.onOnClick(o); assert 'Talon' in show()
# thrown away with two clicks: the small pile, not the big one
d=box().drop; d.onOnClick(d); assert d.text=='Sure?' and len(g.DEL)==0; d.onOnClick(d); assert list(g.DEL.values())==[4],list(g.DEL.values())
g.FREE=3; ev(B); assert not on()
# in a fight never; after it, and after a boss even when it was closed
g.FREE=1; g.FIGHT=True; lua.execute('function InCombatLockdown() return FIGHT end'); ev(B); assert not on(); g.FIGHT=False; ev('PLAYER_REGEN_ENABLED'); assert on(); ev('PLAYER_REGEN_DISABLED'); assert not on(); ev('PLAYER_REGEN_ENABLED'); assert on()
n=next(b for b in g.BT.values() if b.text=='Not now'); n.onOnClick(n); assert not on(); ev(B); assert not on(); g.FREE=0; ev(B); assert on(); n.onOnClick(n); ev(B); assert not on(); ev('ENCOUNTER_END',588,'x',1,5,0); assert not on(); ev('ENCOUNTER_END',588,'x',1,5,1); assert on()
# nothing to spare; switched off
lua.execute('BAGS={[0]={{2459,5}}}'); ev(B); print(show()); assert 'nothing you can spare' in show() and not box().drop.shown
ns.db.drop=False; ev(B); assert not on()
print('drop ok')
