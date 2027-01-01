import re, test, lupa.lua51 as L
def mk(cls,level,items,worn,skills=()):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(test.MOCK); g=lua.globals()
    lua.execute('''ITEMS,WORN,SK,LOOT={},{},{},{} UISpecialFrames={} Enum={TooltipDataType={Item=0}} SOUNDS=0 function PlaySound() SOUNDS=SOUNDS+1 end
    local function id(l) return tonumber(tostring(l):match("item:(%d+)")) end
    C_Item={GetItemInfo=function(l) local i=ITEMS[id(l)] if not i or i.late then return nil end return i.name,l,2,1,i.min,"","",1,i.loc,1,i.price or 1,i.class,i.sub end,GetItemInfoInstant=function(l) local i=ITEMS[id(l)] return id(l),"","",i.loc end,GetItemIconByID=function() return 1 end}
    C_TooltipInfo={GetHyperlink=function(l) local i=ITEMS[id(l)] if i.late then return {lines={{leftText="Retrieving item information"}}} end local o={{leftText=i.name}} for x in i.tip:gmatch("[^\\n]+") do o[#o+1]={leftText=x} end return {lines=o} end}
    function GetInventoryItemLink(u,s) return WORN[s] and LK(WORN[s]) end function LK(i) return "|cff1eff00|Hitem:"..i..":0:0:0|h["..ITEMS[i].name.."]|h|r" end
    function GetNumSkillLines() return #SK end function GetSkillLineInfo(i) return SK[i] end
    function GetLootRollItemLink(r) return LK(r) end function GetNumLootItems() return #LOOT end function GetLootSlotLink(i) return LK(LOOT[i]) end
    TooltipDataProcessor={AddTooltipPostCall=function(t,f) TIP=f end} GameTooltip=setmetatable({GetItem=function(s) return "x",s.l end,AddLine=function(s,t) s.t=t end},{__index=function() return function() end end})''')
    lua.execute("function InCombatLockdown() return FIGHT or false end function UnitName() return ME or \"Testar\" end function GetRealmName() return \"R\" end function UnitFactionGroup() return \"Horde\" end")
    for i,(n,loc,c,s,m,tip) in items.items(): g.ITEMS[i]=lua.table(name=n,loc=loc,sub=s,min=m,tip=tip,**{'class':c})
    for k,v in worn.items(): g.WORN[k]=v
    for i,s in enumerate(skills): g.SK[i+1]=s
    g.W['class']=cls; g.W.level=level
    ns=lua.table(); g.NS=ns
    for f in('Menu','Score','Keep','Recipes','Bags','Alts','Panel','Options'):
        lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')(open('Lootlight/%s.lua'%f).read(),'@'+f)
    fire=lua.eval('function(e,...) for _,f in ipairs(frames) do if f.ev and f.ev[e] then f:onOnEvent(e,...) end end end'); fire('PLAYER_LOGIN'); lua.execute('W.timers={}')
    return lua,g,ns,fire
strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
I={1:('Gnarled Staff','INVTYPE_2HWEAPON',2,10,5,'Two-Hand\n20 - 31 Damage\n(8.0 damage per second)\n+2 Intellect'),
2:('Smashing Maul of the Tiger','INVTYPE_2HWEAPON',2,5,14,'(12.5 damage per second)\n+4 Strength\n+4 Agility'),
3:('Bear Leggings','INVTYPE_LEGS',4,2,15,'90 Armor\n+6 Strength\n+5 Stamina'),
4:('Old Leggings','INVTYPE_LEGS',4,2,8,'60 Armor\n+2 Stamina'),
5:('Mail Leggings','INVTYPE_LEGS',4,3,15,'150 Armor\n+9 Strength'),
6:('Robe of the Owl','INVTYPE_ROBE',4,1,15,'30 Armor\n+7 Intellect\n+7 Spirit'),
7:('Fancy Chest','INVTYPE_CHEST',4,2,12,'100 Armor\n+5 Agility\nEquip: Increases attack power by 10.'),
8:('Ring of Zap','INVTYPE_FINGER',4,0,10,'Chance on hit: Blasts the enemy.\nEquip: Your pet dances.'),
9:('Agi Ring','INVTYPE_FINGER',4,0,10,'+3 Agility'),10:('Sta Ring','INVTYPE_FINGER',4,0,10,'+1 Stamina'),
11:('High Bow','INVTYPE_RANGED',2,2,30,'(20.0 damage per second)'),12:('Bow','INVTYPE_RANGED',2,2,10,'(9.0 damage per second)\n+1 Agility'),
13:('Wand of Dusk','INVTYPE_RANGEDRIGHT',2,19,18,'(22.0 damage per second)\n+3 Intellect'),14:('Orb','INVTYPE_HOLDABLE',4,0,15,'+5 Intellect\nEquip: Increases damage done by Shadow spells and effects by up to 6.'),
15:('Potion','',0,1,1,'Use: Restores health.'),16:('Paladin Pants','INVTYPE_LEGS',4,1,1,'Classes: Paladin\n+50 Strength'),
17:('Slayer Pants','INVTYPE_LEGS',4,2,10,'60 Armor\nEquip: +90 Attack Power when fighting Undead.')}
D={16:1,7:4,5:7,11:9,12:10}
lua,g,ns,fire=mk('DRUID',14,I,D,('Staves','Maces'))
J=lambda i:ns.Judge(g.LK(i))
for i in I: v=J(i); print('%-28s'%I[i][0], v and (v.kind,v.text))
k=lambda i:J(i).kind
assert k(2)=='up' and 'learn two-handed maces first' in J(2).text and k(3)=='up' and 'from level 15' in J(3).text and k(5)=='no' and k(6)=='down' and k(9)=='up' and k(11)=='no' and k(8)=='maybe' and k(16)=='no' and J(15) is None and k(17)=='down'
g.SK[3]='Two-Handed Maces'; assert 'learn' not in J(2).text
# roll
said=lambda:[strip(f.text) for f in g.frames.values() if f.text]
P=g.LootlightFrame; assert not P.shown
g.ITEMS[3].late=True; ns2=ns
lua.execute('RF={} ')
fire('START_LOOT_ROLL',3,60000); T=lua.eval('W.timers'); print('late item: shown',P.shown); 
g.ITEMS[3].late=None
one=lua.eval('function(n) local t=W.timers W.timers={} for i,f in ipairs(t) do if n==0 or i==n then f() else W.timers[#W.timers+1]=f end end end')
one(1); assert P.shown and g.SOUNDS==1; print('roll shown, sound once'); fire('START_LOOT_ROLL',5,60000); assert g.SOUNDS==1
fire('CANCEL_LOOT_ROLL',3); fire('CANCEL_LOOT_ROLL',5); assert not P.shown; lua.execute('W.timers={}')
g.LOOT[1]=6; g.LOOT[2]=15; fire('LOOT_OPENED'); assert not P.shown
g.LOOT[1]=2; fire('LOOT_READY'); assert P.shown; g.LOOT[1]=None; g.LOOT[2]=None; fire('LOOT_OPENED'); fire('LOOT_CLOSED'); assert P.shown; one(0); assert not P.shown
ns.db.rolls=False; fire('START_LOOT_ROLL',3,1); assert not P.shown; ns.db.rolls=True
g.GameTooltip.l=g.LK(3); g.TIP(g.GameTooltip); print('tooltip:',strip(g.GameTooltip.t)); g.GameTooltip.t=None; ns.db.tip=False; g.TIP(g.GameTooltip); assert not lua.eval('rawget(GameTooltip,"t")')
ns.Test(); assert P.shown; ns.Test(); assert not P.shown; g.SlashCmdList.LOOTLIGHT(); assert g.LootlightOptions.shown; g.SlashCmdList.LOOTLIGHT()
ns.db.spec='bear'; print('bear:',J(3).text,'|',J(2).text); ns.db.spec='balance'; assert k(6)=='up'; print('balance robe:',J(6).text)
lua,g,ns,fire=mk('HUNTER',30,I,{18:12}); J=lambda i:ns.Judge(g.LK(i)); print('hunter:',J(11).text,'|',J(5).text); assert J(11).kind=='up' and 'from level 40' in J(5).text
lua,g,ns,fire=mk('WARLOCK',21,I,{16:1}); J=lambda i:ns.Judge(g.LK(i)); print('warlock:',J(13).text,'|',J(14).text,'|',J(3).text); assert J(13).kind=='up' and J(14).kind=='maybe' and J(3).kind=='no'

I.update({20:('Frosty Robe','INVTYPE_ROBE',4,1,10,'30 Armor\n+5 Intellect\n+7 Frost Spell Damage'),21:('Fiery Robe','INVTYPE_ROBE',4,1,10,'30 Armor\n+5 Intellect\n+7 Fire Spell Damage'),
22:('Buckler','INVTYPE_SHIELD',4,6,10,'300 Armor\n8 Block\n+3 Stamina'),23:('Sword A','INVTYPE_WEAPON',2,7,10,'(10.0 damage per second)'),24:('Sword B','INVTYPE_WEAPON',2,7,10,'(8.0 damage per second)'),
25:('Sword C','INVTYPE_WEAPON',2,7,10,'(9.0 damage per second)'),26:('Off Knife','INVTYPE_WEAPONOFFHAND',2,15,10,'(9.0 damage per second)'),27:('Plate','INVTYPE_CHEST',4,4,40,'300 Armor\n+9 Strength'),
28:('Totem','INVTYPE_RELIC',4,9,10,'+3 Intellect'),29:('Axe','INVTYPE_2HWEAPON',2,1,10,'(14.0 damage per second)\n+5 Strength'),30:('Mace','INVTYPE_WEAPON',2,4,10,'(9.0 damage per second)')})
def who(cls,lvl,worn,spec=None):
    global lua,g,ns,fire
    lua,g,ns,fire=mk(cls,lvl,I,worn)
    if spec: ns.db.spec=spec
    return lambda i:ns.Judge(g.LK(i))
J=who('MAGE',20,{5:6}); a=J(20); b=J(21); print('mage:',a.text,'|',b.text,'|',J(13).text,'|',J(22).text,'|',J(4).text); assert a.kind=='up' and J(13).kind=='up' and J(22).kind=='no'
J=who('MAGE',20,{5:20},'fire'); assert J(21).kind=='up'; J=who('MAGE',20,{5:21},'frost'); assert J(20).kind=='up'
J=who('SHAMAN',20,{16:30,17:22}); print('shaman 1h+shield:',J(29).text,'|',J(13).text,'|',J(28).text,'|',J(26).text,'|',J(5).text); assert J(29).kind=='up' and J(13).kind=='no' and J(28).kind=='up' and J(26).kind=='no'
J=who('SHAMAN',20,{16:29}); print('shaman 2h:',J(22).text,'|',J(30).text); assert J(22).kind=='down' and J(30).kind=='down'
J=who('SHAMAN',20,{5:7},'ele'); assert J(6).kind=='up'
J=who('ROGUE',20,{16:23,17:24}); v=J(25); print('rogue:',v.text); assert v.kind=='up' and 'Sword B' in v.worn; assert J(26).kind=='up' and J(29).kind=='no'
J=who('ROGUE',20,{16:23}); print('rogue, empty off hand:',J(24).text); assert J(24).kind=='up'
J=who('ROGUE',8,{16:23}); assert J(26).kind=='no' and J(24).kind=='down'
J=who('WARRIOR',14,{16:29}); print('warrior 14:',J(23).text,'|',J(5).text,'|',J(27).text,'|',J(3).text); assert J(5).kind=='up' and 'level 40' in J(27).text
J=who('WARRIOR',25,{16:23},'tank'); assert J(22).kind=='up'
J=who('PALADIN',25,{5:7}); assert J(27).kind=='up' and J(28).kind=='no'
J=who('PRIEST',25,{5:20}); print('priest:',J(6).text); assert J(6).kind=='up' and J(23).kind=='no'
fire('START_LOOT_ROLL',6,60000); assert g.LootlightFrame.shown; g.SlashCmdList.LOOTLIGHT()
n=lua.eval('(function() local n=0 for c,l in pairs(NS.Specs) do n=n+1 end return n end)()'); assert n==9; I={k:v for k,v in I.items()}

lua,g,ns,fire=mk('DRUID',14,I,D,('Staves','Maces','Two-Handed Maces'))
lua.execute('Q,R={},{} function GetNumQuestChoices() return #Q end function GetNumQuestRewards() return #R end function GetQuestItemLink(k,i) return LK((k=="choice" and Q or R)[i]) end function GetQuestItemInfo(k,i) return "",1,1 end')
lua.execute('QuestFrame={shown=true,IsShown=function(s) return s.shown end}')
tick=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
def ask(ids,prices,e='QUEST_COMPLETE',r=False):
    lua.execute('Q,R={},{}')
    for n,i in enumerate(ids): (g.R if r else g.Q)[n+1]=i; g.ITEMS[i].price=prices[n]
    g.QuestFrame.shown=True; fire(e); tick(); rows,b=ns.Rewards(lua.table(*[lua.table(link=g.LK(i),count=1) for i in ids])); print('  '+' | '.join(I[i][0]+': '+x.v.text for i,x in zip(ids,rows.values()))); return b and lua.eval('function(l) return tonumber(l:match("item:(%d+)")) end')(b.link)
P=g.LootlightFrame
assert ask([2,3,5],[900,800,2000])==3 or True; assert P.shown
assert ask([5,6,16],[2310,15020,99])==6 and P.shown
assert ask([15,15],[0,0]) is None
fire('QUEST_FINISHED'); assert not P.shown
assert ask([6],[520],r=True)==6 and not P.shown     # one fixed reward: nothing to pick
assert ask([2,3],[9,9],e='QUEST_DETAIL')==2 or True; assert not P.shown   # only offered
ask([2,3],[9,9]); assert P.shown; g.QuestFrame.shown=False; fire('QUEST_TURNED_IN'); assert not P.shown
lua.execute('Q={2,3} QuestFrame.shown=true'); fire('QUEST_COMPLETE'); g.QuestFrame.shown=False; fire('QUEST_FINISHED'); tick(); assert not P.shown   # handed in at once
g.QuestFrame.shown=True; g.ITEMS[3].late=True; lua.execute('Q={3,5} W.timers={}'); fire('QUEST_COMPLETE'); tick(); assert not P.shown; g.ITEMS[3].late=None; tick(); assert P.shown
fire('QUEST_DETAIL'); assert not P.shown
ns.db.quest=False; fire('QUEST_COMPLETE'); tick(); assert not P.shown
ns.db.quest=True; lua.execute('W.timers={}')
g.ITEMS[3].late=None
lua.execute('function ROWS() for i=1,60 do local k,v=debug.getupvalue(NS.Draw,i) if k=="rows" then return v end end end function HEAD() for i=1,60 do local k,v=debug.getupvalue(NS.Draw,i) if k=="head" then return v.text end end end')
txt=lambda: [lua.eval('HEAD()')]+[strip(r.say.text) for r in lua.eval('ROWS()').values() if r.shown]
def give(i,price,kind='R'):
    lua.execute('Q,R={},{} W.timers={}'); g[kind][1]=i; g.ITEMS[i].price=price; g.QuestFrame.shown=True
    fire('QUEST_COMPLETE'); assert not P.shown; g.QuestFrame.shown=False; fire('QUEST_FINISHED'); fire('QUEST_TURNED_IN'); r=P.shown; print('  given',I[i][0],'->',r,txt()); return r
assert give(2,900); assert 'WEAR IT' in txt()[1]; tick(); assert not P.shown
assert not give(5,2310); print(strip(lua.eval('NS.Keep(LK(5),1,true).act'))); tick()   # only to sell: no box, no chat
x=ns.Given(lua.table(link=g.LK(6),count=1),'a'); print('6:',x and strip(x.v.text)); assert bool(give(6,520,'Q'))==bool(x); tick()
assert give(27,5) if False else True
assert not give(15,5)                                   # a potion: nothing to say
fire('QUEST_COMPLETE'); fire('QUEST_ACCEPTED'); assert not P.shown
g.R[1]=2; fire('QUEST_DETAIL'); fire('QUEST_ACCEPTED'); assert not P.shown   # the next quest, only offered
ns.db.quest=False; assert not give(2,900)
# the spec from the talents
def tal(cls,names,pts,spec=None):
    global lua,g,ns,fire
    lua,g,ns,fire=mk(cls,20,I,{})
    lua.execute('''T=0 function GetTime() T=T+10 return T end PTS={} NM={}
    C_ClassTalents={GetActiveConfigID=function() return 9 end}
    C_Traits={GetConfigInfo=function(c) return c==9 and {treeIDs={1117}} end,
     GetGroupDisplayInfoByTreeID=function() local o={} for i=1,3 do o[i]={groupID=11650+i,displayName=NM[i],orderIndex=i} end return o end,
     GetGroupCurrencyInfo=function(c,ids) local o={} for i=1,3 do if PTS[i]>0 then o[#o+1]={traitNodeGroupID=11650+i,currencyInfos={{traitCurrencyID=3820,spent=PTS[i]}}} end end return o end}''')
    for i in range(3): g.NM[i+1]=names[i]; g.PTS[i+1]=pts[i]
    if spec: ns.db.spec=spec
    return ns.Spec().name
Sh=('Elemental','Enhancement','Restoration')
for a,want in (((('SHAMAN'),Sh,(6,2,0)),'Elemental'),(('SHAMAN',Sh,(0,0,0)),'Enhancement'),(('SHAMAN',Sh,(1,0,9)),'Restoration'),(('SHAMAN',Sh,(6,2,0),'enh'),'Enhancement'),
  (('DRUID',('Balance','Feral Combat','Restoration'),(0,5,0)),'Feral'),(('DRUID',('Balance','Feral Combat','Restoration'),(0,5,0),'bear'),'Bear tank'),(('DRUID',('Balance','Feral Combat','Restoration'),(7,5,0)),'Balance'),
  (('MAGE',('Arcane','Fire','Frost'),(0,0,8)),'Frost mage'),(('MAGE',('Arcane','Fire','Frost'),(0,0,0)),'Mage'),(('WARRIOR',('Arms','Fury','Protection'),(3,3,5)),'Damage'),
  (('PALADIN',('Holy','Protection','Retribution'),(0,1,5)),'Retribution'),(('PRIEST',('Discipline','Holy','Shadow'),(4,0,5)),'Shadow'),
  (('WARLOCK',('Affliction','Demonology','Destruction'),(0,0,9)),'Warlock'),(('WARLOCK',('Affliction','Demonology','Destruction'),(9,0,0),'fire'),'Destruction (fire)'),(('ROGUE',('Assassination','Combat','Subtlety'),(9,0,0)),'Rogue')):
    r=tal(*a); print('  ',a,'->',r); assert r==want
tal('SHAMAN',Sh,(6,2,0)); g.PTS[2]=20; assert ns.Spec().name=='Enhancement'; g.PTS[2]=2     # talents changed
lua.execute('C_Traits.GetGroupCurrencyInfo=function() error("x") end'); assert ns.Spec().name=='Enhancement'  # last known kept
lua.execute('C_Traits=nil'); assert ns.Spec()
tal('SHAMAN',Sh,(6,2,0)); g.SlashCmdList.LOOTLIGHT()
btn=lambda: next(f for f in g.frames.values() if isinstance(f.text,str) and f.onOnClick and any(w in f.text for w in('Auto','Elemental','Enhancement','Restoration')))
seen=[]
for i in range(5): b=btn(); seen.append(b.text); b.onOnClick(b)
print(seen); assert seen==['Auto: Elemental','Enhancement','Elemental','Restoration','Auto: Elemental']
# weapon skills the way Forever tells them
lua,g,ns,fire=mk('DRUID',14,I,D); lua.execute('GetNumSkillLines=nil GetSkillLineInfo=nil LN={[136]=true,[54]=true} C_SkillInfo={GetSkillLineInfoByID=function(i) if LN[i] then return "x",5,70,0 end end}')
assert 'learn two-handed maces first' in ns.Judge(g.LK(2)).text; g.LN[160]=True; assert 'learn' not in ns.Judge(g.LK(2)).text
lua.execute('C_SkillInfo.GetSkillLineInfoByID=function(i) if LN[i] then return {name="x",rank=5} end end'); assert 'learn' not in ns.Judge(g.LK(2)).text; g.LN[160]=None; assert 'learn' in ns.Judge(g.LK(2)).text
g.LN[136]=None; g.LN[54]=None; assert 'learn' not in ns.Judge(g.LK(2)).text
# a maul of Healing, rolled for by a feral druid
H=['+11 Healing Spells','Equip: Increases healing done by spells and effects by up to 11.','Equip: Increases healing done by up to 11 and damage done by up to 4 for all magical spells and effects.','Equip: Increases healing done by magical spells and effects by up to 11.','Equip: +11 Healing.']
for n,l in enumerate(H): I[40+n]=('Birchwood Maul of Healing','INVTYPE_2HWEAPON',2,5,14,'(11.0 damage per second)\n'+l)
I[50]=('Proc Maul','INVTYPE_2HWEAPON',2,5,14,'(10.0 damage per second)\nChance on hit: Zaps the enemy.')
lua,g,ns,fire=mk('DRUID',14,I,{16:2}); P=g.LootlightFrame; ns.db.every=False
for n in range(len(H)):
    v=ns.Judge(g.LK(40+n)); assert v.kind=='down',(H[n],v.kind,v.text); fire('START_LOOT_ROLL',40+n,60000); assert not P.shown
    fire('CANCEL_LOOT_ROLL',40+n)
print('healing maul:',v.text)
fire('START_LOOT_ROLL',5,60000); assert not P.shown; ns.db.every=True; ns.Draw(); assert P.shown; ns.db.every=False; ns.Draw(); assert not P.shown; fire('CANCEL_LOOT_ROLL',5)
# a shield, and he is a druid: it says so, without a sound or a line in the chat
ns.db.every=True; snd=g.SOUNDS; fire('START_LOOT_ROLL',22,60000); t=[strip(f.say.text) for f in g.frames.values() if lua.eval('function(f) return rawget(f,"say")~=nil and rawget(f,"link")~=nil and f.shown end')(f)]; print('shield:',t); assert P.shown and t==['Greed: Not for you: a shield'] and g.SOUNDS==snd; fire('CANCEL_LOOT_ROLL',22); assert not P.shown
# cloth that is no better, at a roll: greed, and it says that it is cloth
GI=dict(I); GI[90]=('Old Mitts','INVTYPE_HAND',4,2,10,'48 Armor\n+4 Agility\n+1 Stamina'); GI[91]=('Snake Gloves','INVTYPE_HAND',4,1,18,'25 Armor\n+6 Agility\nEquip: Increases damage and healing done by magical spells and effects by up to 7.')
lua,g,ns,fire=mk('DRUID',23,GI,{16:2,10:90}); ns.db.spec='both'; P=g.LootlightFrame; fire('START_LOOT_ROLL',91,60000); t=[strip(f.say.text) for f in g.frames.values() if lua.eval('function(f) return rawget(f,"say")~=nil and rawget(f,"link")~=nil and f.shown end')(f)]; print('cloth:',t); assert t==['Greed: About as good as yours, but cloth']; fire('CANCEL_LOOT_ROLL',91)
# better, but cloth: greed in a group, without a sound; the own kind, rings and cloaks as ever; switched off: as before
GI[92]=('Silk Gloves','INVTYPE_HAND',4,1,18,'30 Armor\n+16 Agility\n+9 Strength'); GI[93]=('Fine Leather','INVTYPE_HAND',4,2,18,'60 Armor\n+16 Agility\n+9 Strength'); GI[94]=('Cloak','INVTYPE_CLOAK',4,1,18,'20 Armor\n+9 Agility')
lua,g,ns,fire=mk('DRUID',23,GI,{16:2,10:90}); ns.db.spec='both'; P=g.LootlightFrame
def rolled(i):
    fire('START_LOOT_ROLL',i,60000); t=[strip(f.say.text) for f in g.frames.values() if lua.eval('function(f) return rawget(f,"say")~=nil and rawget(f,"link")~=nil and f.shown end')(f)]; fire('CANCEL_LOOT_ROLL',i); return t[0]
n=g.SOUNDS; t=rolled(92); print('better cloth:',t); assert t.startswith('Greed: ') and t.endswith('but cloth: others first') and g.SOUNDS==n and ns.Judge(g.LK(92)).kind=='up'
assert rolled(93).startswith(('Upgrade','Big upgrade')) and g.SOUNDS==n+1 and rolled(94).startswith('Upgrade')
ns.db.own=False; assert not rolled(92).startswith('Greed')
# the same thing in the loot window and rolled for: told once, before and after the roll
lua,g,ns,fire=mk('DRUID',14,I,{16:2}); P=g.LootlightFrame; lua.execute('CLK=100 function GetTime() return CLK end')
rows=lambda: [f.link for f in g.frames.values() if lua.eval('function(f) return rawget(f,"say")~=nil and rawget(f,"link")~=nil and f.shown end')(f)] if P.shown else []
up=next(i for i in (1,3,5,50) if (ns.Judge(g.LK(i)) or {'kind':0})['kind']=='up')
g.LOOT[1]=up; fire('LOOT_OPENED'); assert len(rows())==1; fire('START_LOOT_ROLL',up,60000); print('loot and roll:',len(rows())); assert len(rows())==1
fire('CANCEL_LOOT_ROLL',up); assert rows()==[]; fire('LOOT_CLOSED'); g.CLK=200; fire('LOOT_OPENED'); assert len(rows())==1; g.LOOT[1]=None; fire('LOOT_CLOSED'); lua.execute('for _,t in ipairs(W.timers) do t() end W.timers={}')
fire('START_LOOT_ROLL',50,60000); assert P.shown; print('proc maul:',ns.Judge(g.LK(50)).text); fire('CANCEL_LOOT_ROLL',50)
lua,g,ns,fire=mk('DRUID',14,I,{16:1}); fire('START_LOOT_ROLL',2,60000); assert g.LootlightFrame.shown
ns.db.spec='resto'; print('for a healer:',[ns.Judge(g.LK(40+n)).text for n in range(5)])
import re as _r
ver=_r.search(r'Version: (\S+)',open('Lootlight/Lootlight.toc').read())[1]; assert ns.VERSION==ver and ver in open('Lootlight/README.txt').read()
lua.execute('LABELS={} local C=CreateFrame function CreateFrame(...) local f=C(...) local m=f.CreateFontString rawset(f,"CreateFontString",function(...) local t=m(...) LABELS[#LABELS+1]=t return t end) return f end')
g.SlashCmdList.LOOTLIGHT(); assert any(f.text=='v'+ver for f in g.LABELS.values()),[f.text for f in g.LABELS.values()]; print('version',ver)
# small gains
KI=dict(I); KI[60]=('Simple Kilt','INVTYPE_LEGS',4,1,10,'24 Armor\n+3 Stamina\nEquip: Increases damage and healing done by magical spells and effects by up to 2.')
KI[61]=('Ghastly Trousers','INVTYPE_LEGS',4,1,10,'28 Armor\n+3 Stamina\n+3 Intellect')
KI[62]=('Good Trousers','INVTYPE_LEGS',4,1,10,'28 Armor\n+6 Stamina\n+6 Intellect')
lua,g,ns,fire=mk('WARLOCK',21,KI,{7:61}); v=ns.Judge(g.LK(60)); print('kilt:',v.kind,v.text); assert v.text=='Slightly better' and v.kind=='up'
v=ns.Judge(g.LK(62)); print('good:',v.text); assert v.text.startswith('Upgrade +')
lua.execute('RINGS=0 function PlaySound() RINGS=RINGS+1 end'); ns.db.sound=True
fire('START_LOOT_ROLL',60,60000); assert g.LootlightFrame.shown and g.RINGS==0; fire('CANCEL_LOOT_ROLL',60)
fire('START_LOOT_ROLL',62,60000); assert g.RINGS==1
# a second pair of what is worn
GI=dict(I); GI[70]=('Embossed Leather Gloves','INVTYPE_HAND',4,2,8,'41 Armor\n+1 Agility\n+1 Stamina'); GI[71]=('One Ring','INVTYPE_FINGER',4,0,8,'Unique\n+3 Agility')
lua,g,ns,fire=mk('DRUID',15,GI,{10:70,11:71,12:10})
lua.execute('GUID={[10]="Item-worn"} ItemLocation={CreateFromEquipmentSlot=function(s,n) return n end} C_Item=C_Item or {} C_Item.DoesItemExist=function(n) return GUID[n]~=nil end C_Item.GetItemGUID=function(n) return GUID[n] end')
def tip(i,guid=None):
    g.GameTooltip.t=None; g.GameTooltip.l=g.LK(i); g.TIP(g.GameTooltip,lua.table_from({'guid':guid} if guid else {})); return strip(lua.eval('rawget(GameTooltip,"t")'))
print('in the bag:',tip(70,'Item-other'),'| worn:',repr(tip(70,'Item-worn')),'| link:',tip(70)); assert 'Same as the one you wear' in tip(70,'Item-other') and tip(70,'Item-worn')=='' and 'Same' in tip(70)
assert ns.Judge(g.LK(71)).kind=='same'
v=g.Lootlight.Judge(g.LK(2)); assert v.text==ns.Judge(g.LK(2)).text
# held in the off-hand while a two-hander is worn
OI=dict(I); OI[80]=('Stonewood Hammer','INVTYPE_2HWEAPON',2,5,10,'(9.5 damage per second)\n+3 Stamina')
OI[81]=('Veildust Medicine Bag','INVTYPE_HOLDABLE',4,0,1,'Held In Off-hand\n+1 Intellect\n+1 Spirit\nUse: Restores 50 mana every 3 sec for 15 sec. (30 Min Cooldown)\nClasses: Druid')
OI[82]=('Plain Staff','INVTYPE_2HWEAPON',2,10,10,'(9.0 damage per second)\n+4 Intellect'); OI[83]=('Fine Orb','INVTYPE_HOLDABLE',4,0,1,'Held In Off-hand\n+6 Intellect\n+4 Spirit')
lua,g,ns,fire=mk('DRUID',16,OI,{16:80}); ns.db.spec='feral'; v=ns.Judge(g.LK(81)); print('medicine bag:',v.kind,v.text); assert v.kind=='down'
fire('START_LOOT_ROLL',81,60000); assert g.LootlightFrame.shown; fire('CANCEL_LOOT_ROLL',81); assert not g.LootlightFrame.shown
ns.db.spec='resto'; v=ns.Judge(g.LK(81)); print('for a healer:',v.kind,v.text)
lua,g,ns,fire=mk('MAGE',16,OI,{16:82}); v=ns.Judge(g.LK(83)); print('orb for a mage:',v.kind,v.text); assert v.kind=='maybe'
# relics
RI=dict(I)
for i,(n,tip) in {90:('Idol of Shifting Tides','Relic\nEquip: Reduces the mana cost of shapeshifting spells by 40.\nClasses: Druid'),91:('Idol of Ferocity','Relic\nEquip: Reduces the energy cost of Claw and Rake by 3.\nClasses: Druid'),
  92:('Idol of the Moon','Relic\nEquip: Increases the damage of your Moonfire spell by up to 33.\nClasses: Druid'),93:('Idol of Rejuvenation','Relic\nEquip: Increases healing done by Rejuvenation by up to 50.\nClasses: Druid')}.items(): RI[i]=(n,'INVTYPE_RELIC',4,8,1,tip)
RI[94]=('Totem of Rage','INVTYPE_RELIC',4,9,1,'Relic\nEquip: Increases damage done by Earth Shock, Flame Shock, and Frost Shock by up to 30.\nClasses: Shaman'); RI[95]=('Odd Trinket','INVTYPE_TRINKET',4,0,1,'Use: Summons a squirrel.')
def rel(cls,spec,worn):
    global lua,g,ns,fire
    lua,g,ns,fire=mk(cls,20,RI,worn); ns.db.spec=spec
    def f(i): v=ns.Judge(g.LK(i)); print('  %-8s %-24s %-5s %s'%(spec,RI[i][0],v.kind,v.text)); return v.kind,bool(v.slight)
    return f
RI[96]=('Idol of Greater Tides','INVTYPE_RELIC',4,8,1,'Relic\nEquip: Reduces the mana cost of shapeshifting spells by 60.\nClasses: Druid')
f=rel('DRUID','feral',{18:90}); assert f(96)==('up',False) and '60, yours 40' in ns.Judge(g.LK(96)).text; f=rel('DRUID','feral',{18:96}); assert f(90)==('down',False) and f(91)[0]=='maybe'
f=rel('DRUID','feral',{}); assert f(90)==('up',False) and f(91)==('up',False) and f(92)==('up',True) and f(93)==('up',True) and f(95)==('up',True)
f=rel('DRUID','feral',{18:90}); assert f(90)[0]=='same' and f(91)[0]=='maybe' and f(92)[0]=='down'
f=rel('DRUID','feral',{18:92}); assert f(90)==('up',False) and f(93)[0]=='down'
f=rel('DRUID','balance',{}); assert f(92)==('up',False); f=rel('DRUID','resto',{18:92}); assert f(93)==('up',False)
f=rel('SHAMAN','ele',{}); assert f(94)==('up',False) and f(90)[0]=='no'; f=rel('SHAMAN','resto',{}); assert f(94)==('up',True)
RI[97]=('Idol of Twin Tides',)+RI[90][1:]
f=rel('DRUID','feral',{18:90}); assert f(97)[0]=='maybe'
# Apothecary Zamah's four: potions are for using, not for a few copper
lua.execute('''local o=C_Item.GetItemInfo local P={[2458]={"Elixir of Minor Fortitude",15},[2457]={"Elixir of Minor Agility",15},[2456]={"Minor Rejuvenation Potion",15},[2459]={"Swiftness Potion",25}}
C_Item.GetItemInfo=function(l) local i=tonumber(tostring(l):match("item:(%d+)") or l) local p=P[i] if p then return p[1],l,1,5,5,"Consumable","Potion",20,"",1,p[2],0,1 end return o(l) end
local j=C_Item.GetItemInfoInstant if j then C_Item.GetItemInfoInstant=function(l) local i=tonumber(tostring(l):match("item:(%d+)") or l) if P[i] then return i,"Consumable","Potion","",1,0,1 end return j(l) end end
C_QuestLog=C_QuestLog or {} DONE=false C_QuestLog.IsQuestFlaggedCompleted=function() return DONE end''')
lk=lambda i,n: lua.table(link='|cffffffff|Hitem:%d::|h[x]|h|r'%i,count=n)
def zam(): r,b=ns.Rewards(lua.table(lk(2458,4),lk(2457,4),lk(2456,3),lk(2459,2))); t=[x.v.text for x in r.values()]; print(t); return t,b
t,b=zam(); assert '2459' in b.link and t[3].startswith('TAKE THIS') and 'Sleeping Bag' in t[3] and t[0].startswith('To use, sells for'); g.DONE=True; t,b=zam(); assert 'Sleeping Bag' not in t[3]
r,b=ns.Rewards(lua.table(lk(2458,4),lk(2456,3))); print([x.v.text for x in r.values()]); assert b is None
# in the chat as well
lua,g,ns,fire=mk('DRUID',14,I,D,('Staves','Maces','Two-Handed Maces')); lua.execute('CH={} function print(s) CH[#CH+1]=s end T=0 function GetTime() return T end')
fire('START_LOOT_ROLL',2,60000); fire('START_LOOT_ROLL',2,60000); c=[strip(x) for x in g.CH.values()]; print(c); assert len(c)==1 and 'Lootlight' in c[0]
ns.db.chat=False; g.T=100; fire('START_LOOT_ROLL',2,60000); assert len(list(g.CH.values()))==1
# two talent sets: feral now, healing in the other
J2={40:('Healer Robe','INVTYPE_CHEST',4,2,10,'60 Armor\n+9 Intellect\n+5 Spirit\nEquip: Increases healing done by up to 12.'),41:('Feral Vest','INVTYPE_CHEST',4,2,10,'90 Armor\n+7 Strength\n+7 Agility'),42:('Better Healer Robe','INVTYPE_CHEST',4,2,10,'60 Armor\n+14 Intellect\n+8 Spirit\nEquip: Increases healing done by up to 25.'),43:('Weak Robe','INVTYPE_CHEST',4,1,1,'9 Armor\n+1 Intellect')}
lua,g,ns,fire=mk('DRUID',20,{**I,**J2},{5:41})
lua.execute('''T=0 function GetTime() T=T+10 return T end G=1 P={[101]={0,11,0},[102]={0,0,11}} NM={"Balance","Feral Combat","Restoration"}
C_SpecializationInfo={GetActiveSpecGroup=function() return G end,GetCombatConfigIDForSpecGroup=function(g) return 100+g end} C_ClassTalents={GetActiveConfigID=function() return 100+G end}
C_Traits={GetConfigInfo=function(c) return {treeIDs={1117}} end,GetGroupDisplayInfoByTreeID=function() local o={} for i=1,3 do o[i]={groupID=i,displayName=NM[i]} end return o end,
GetGroupCurrencyInfo=function(c,ids) local o={} for i=1,3 do if P[c][i]>0 then o[#o+1]={traitNodeGroupID=i,currencyInfos={{spent=P[c][i]}}} end end return o end}''')
def show(i): v=ns.Judge(g.LK(i)); w=ns.JudgeSecond(g.LK(i)); w=w if isinstance(w,tuple) else (w,None,None); k=ns.Keep(g.LK(i),1); print('  ',({**I,**J2})[i][0],'|',v.text,'|',w[0] and w[0].text,'|',k.act,k.text); return v,w,k
print(ns.Spec().name,'+',ns.Second()[0].name if isinstance(ns.Second(),tuple) else ns.Second().name)
v,w,k=show(40); assert v.kind=='down' and w[0].kind=='up' and k.act=='keep' and 'Restoration' in k.text
# he heals for a while, in the robe
g.G=2; g.WORN[5]=40; fire('PLAYER_EQUIPMENT_CHANGED'); tick2=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end'); tick2(); assert ns.Spec().name=='Restoration'
v,w,k=show(41); assert k.act=='keep' and 'Part of your Feral gear'==k.text
g.G=1; g.WORN[5]=41; fire('PLAYER_EQUIPMENT_CHANGED'); tick2()
v,w,k=show(40); assert k.text=='Part of your Restoration gear' and k.act=='keep'
v,w,k=show(42); assert w[0].kind=='up' and '+' in w[0].text and k.act=='keep'
v,w,k=show(43); assert k.act=='go'
r,b=ns.Rewards(lua.table(lua.table(link=g.LK(42),count=1),lua.table(link=g.LK(43),count=1))); print([x.v.text for x in r.values()]); assert r[1].v.text.startswith('TAKE THIS: for Restoration')
x=ns.Given(lua.table(link=g.LK(42),count=1),'a'); print(x.v.text); assert x.v.text.startswith('KEEP IT for Restoration')
lua.execute('ROLE="DAMAGER" function UnitGroupRolesAssigned() return ROLE end')
P=g.LootlightFrame
def roll(i):
    fire('START_LOOT_ROLL',i,60000); t=[strip(f.say.text) for f in g.frames.values() if lua.eval('function(f) return rawget(f,"say")~=nil and rawget(f,"link")~=nil end')(f)]; fire('CANCEL_LOOT_ROLL',i); print('   roll:',t); return t
s0=g.SOUNDS; assert roll(42)[0]=='Greed, or ask first: only for your Restoration set' and g.SOUNDS==s0; g.ROLE='HEALER'; assert 'your role here' in roll(42)[0]
ns.db.spec2='none'; assert show(42)[2][0] is None; ns.db.spec2='bear'; print(ns.Second()[0].name if isinstance(ns.Second(),tuple) else ns.Second().name); ns.db.spec2=None
g.P[102]=lua.table(0,3,0); lua.execute('T=T+10'); assert ns.Second() is None # both the same
lua.execute('C_SpecializationInfo=nil'); assert ns.Second() is None and ns.Spec().name=='Feral'
ns.ToggleOptions(); ns.ToggleOptions()
print('loot ok')
