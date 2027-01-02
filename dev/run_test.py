"""The story of a run, the loot of a boss with Lootlight's judgement, who rolled what, and the question to the group."""
import re
src=open('tank_test.py').read().split("mk(); n=len(ns.All)")[0]; exec(src)
mk(inst=('Wailing Caverns',43)); lua.execute('''XP,MAXXP,CASH=100,1000,500 function UnitXP() return XP end function UnitXPMax() return MAXXP end function GetMoney() return CASH end LOOT_ITEM_SELF="You receive loot: %s."
C_Item={GetItemInfo=function() return "x","l",2,1,1,"","",1,"",1,250 end}''')
NOW=lambda s: lua.execute('NOW=NOW+%d'%s)
g.EncounterlightDB=None; mk(inst=('Wailing Caverns',43)); lua.execute('''XP,MAXXP,CASH=100,1000,500 function UnitXP() return XP end function UnitXPMax() return MAXXP end function GetMoney() return CASH end LOOT_ITEM_SELF="You receive loot: %s."
C_Item={GetItemInfo=function() return "x","l",2,1,1,"","",1,"",1,250 end} SAID={} print=function(...) SAID[#SAID+1]=table.concat({...}," ") end''')
fire('PLAYER_XP_UPDATE','player'); g.XP=400; fire('PLAYER_XP_UPDATE','player'); g.XP,g.MAXXP=50,1200; fire('PLAYER_XP_UPDATE','player')
fire('PLAYER_MONEY'); g.CASH=12500; fire('PLAYER_MONEY'); g.CASH=12000; fire('PLAYER_MONEY')
fire('CHAT_MSG_LOOT','You receive loot: |cff|Hitem:5:0|h[A]|h|rx3.'); fire('CHAT_MSG_LOOT','Anna receives loot: |cff|Hitem:5:0|h[A]|h|r.')
NOW(2520); s=ns.RunLine(); print(s); assert s.startswith('42 min') and '950 XP' in s and '1g 20s found' in s and 'loot worth 7s 50c' in s
ns.RunOut(True); NOW(600); ns.RunIn(); NOW(60); assert ns.RunLine().startswith('43 min')
ns.Refresh(); 
g.INST=None; fire('PLAYER_ENTERING_WORLD'); flush(); o=[strip(x) for x in g.SAID.values()]; print(o); assert any('this run: 43 min' in x for x in o)
# the journal: dungeons, bosses, what they drop, the quests
mk(inst=('Wailing Caverns',43)); lua.execute("""GameTooltip=setmetatable({},{__index=function() return function() end end})
Lootlight={Boss=function(npc,enc) local o={} for id in pairs(npc) do o[#o+1]={id=id,link="[Thing"..id.."]",icon=1,text="Upgrade +9%",kind=id%2==1 and "up" or "down",pct=id%7,color="ff00ff00",odds="20%"} end return o,false end}
function PathlightDungeon(n,go) if go then WENT=n return true end return {{title="Deviate Hides",level=17,state="ready",who="Nalpak",zone="The Barrens"},{title="Later one",level=30,from=28,state="later",who="X"}} end""")
U=lambda fn,name:lua.eval('function(f,n) for i=1,60 do local k,v=debug.getupvalue(f,i) if k==n then return v end end end')(fn,name)
ns.ToggleJournal(); j=g.EncounterlightJournal; assert j.shown and strip(j.head.text)=='Wailing Caverns'; draw=U(ns.DrawJournal,'draw'); left=U(draw,'left'); item=U(draw,'item'); left=U(item,'left'); things=U(U(draw,'thing'),'things')
L_=[strip(r.name.text) for r in left.values() if r.shown]; print(L_); assert L_[0]=='The whole dungeon' and 'Lord Serpentis' in L_ and len(L_)==10
t=[x for x in things.values() if x.shown]; print([(x.link,x.boss) for x in t]); assert t and all(x.boss for x in t); t[0].onOnClick(t[0]); assert strip(j.title.text)!='Before you start' and not any(x.boss for x in things.values() if x.shown)
b=next(r for r in left.values() if strip(r.name.text)=='Lord Serpentis'); b.onOnClick(b); print(strip(j.title.text),'|',strip(j.body.text)[:120]); assert strip(j.title.text)=='Lord Serpentis' and 'Interrupt' in j.body.text
j.quests.onOnClick(j.quests); q=strip(j.body.text); print(q); assert 'Ready to hand in' in q and 'Hand in: Nalpak, The Barrens' in q and 'From level 28' in q; j.follow.onOnClick(j.follow); assert g.WENT=='Wailing Caverns' and not j.shown
ns.ToggleJournal(); j.back.onOnClick(j.back); n=len([1 for r in left.values() if r.shown]); print('dungeons',n); assert n==len(ns.All) and strip(j.head.text)=='Choose a dungeon'
for i in range(1,len(ns.All)+1):
    ns.OpenJournal(i,0)
    for k in range(1,sum(1 for k in ns.All[i].keys() if isinstance(k,int))+1): ns.OpenJournal(i,k); assert j.title.text
ns.ToggleJournal(); assert not j.shown
# Lootlight
import keep_test as K
lua,g,ns,fire2=K.mk('DRUID',20,dict(K.I),{},('Staves',))
load=lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')
lua.execute('function time() return 5000 end function date() return "02 Jan 00:10" end UnitGUID=UnitGUID or function() end')
for f in('Drops','Source','Notes','Rolls'): load(open('Lootlight/%s.lua'%f,encoding='utf8').read(),'@'+f)
ml=5; lua.execute('ITEMS[9001]={name="Mail Legs",loc="INVTYPE_LEGS",class=4,sub=3,min=15,tip="150 Armor"} ITEMS[9002]={name="Robe",loc="INVTYPE_ROBE",class=4,sub=1,min=15,tip="30 Armor"}')
assert ns.Odd('MAGE',g.LK(9001))=="can't wear it" and ns.Odd('DRUID',g.LK(9002))=='not its own kind of armor' and ns.Odd('MAGE',g.LK(9002)) is None
lua.execute('''DROP={lootListKey=1,itemHyperlink=LK(9001),rollInfos={{playerName="Anna",playerClass="MAGE",state=0,roll=87,isWinner=true},{playerName="Bo",playerClass="SHAMAN",state=0,roll=12},{playerName="Cia",playerClass="DRUID",state=3,roll=55},{playerName="Dan",playerClass="ROGUE",state=5}}}
C_LootHistory={GetSortedInfoForDrop=function() return DROP end,GetInfoForEncounter=function() return {encounterName="Lord Serpentis"} end,GetSortedDropsForEncounter=function() return {DROP} end}''')
fire2('LOOT_HISTORY_UPDATE_DROP',585,1); fire2('LOOT_HISTORY_UPDATE_ENCOUNTER',585); r=ns.db.rolled; assert len(r)==1
L=[re.sub(r'\|c........|\|r','',x) for x in ns.RollLines(r[1]).values()]; print(L); assert L[0]=='Won by Anna (87)' and L[1]=="Need: Anna 87 (can't wear it), Bo 12" or "can't wear" in L[1]; assert L[2]=='Greed: Cia 55' and L[3]=='Pass: Dan'
ns.ToggleRolls(); assert g.LootlightRolls.shown; print(re.sub(r'\|c........|\|r','',g.LootlightRolls.text.text)); ns.ToggleRolls()
lua.execute('SENT={} function SendChatMessage(t,w) SENT={t,w} end function IsInGroup(x) return not x end'); ns.Ask(g.LK(9001)); print(list(g.SENT.values())); assert g.SENT[2]=='PARTY' and 'may I need it' in g.SENT[1]
# the button at a roll
lua.execute('function GetLootRollItemLink() return LK(9002) end'); fire2('START_LOOT_ROLL',7,60000); R=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Draw,i) if n=="row" then for j=1,20 do local m,w=debug.getupvalue(v,j) if m=="rows" then return w end end end end end)()'); a=R[1].ask; assert a.shown; lua.execute('SENT={}'); a.onOnClick(a); assert g.SENT[1]
# what a boss drops
lua.execute('NEED={} local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) if type(l)=="number" then if not ITEMS[l] then NEED[#NEED+1]=l return nil end l=LK(l) end return o(l) end'); x,late=g.Lootlight.Boss(lua.table_from({3673:True}),lua.table_from({585:True})); print('asked the game for',list(g.NEED.values())); assert late and len(list(g.NEED.values()))>=3
i=list(g.NEED.values())[0]; lua.execute('ITEMS[%d]={name="Serpent Thing",loc="INVTYPE_LEGS",class=4,sub=2,min=15,tip="90 Armor\\n+9 Strength\\n+9 Agility"}'%i); x,late=g.Lootlight.Boss(lua.table_from({3673:True}),lua.table_from({585:True})); print([(e.link,e.text,e.odds) for e in x.values()]); assert len(x)==1 and '%' in x[1].odds
print('run ok')
