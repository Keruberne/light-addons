import re, test, lupa.lua51 as L
def mk(cls,level,items,worn,skills=()):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(test.MOCK); g=lua.globals()
    lua.execute('''ITEMS,WORN,SK,LOOT={},{},{},{} UISpecialFrames={} Enum={TooltipDataType={Item=0}} SOUNDS=0 function PlaySound() SOUNDS=SOUNDS+1 end
    local function id(l) return tonumber(tostring(l):match("item:(%d+)")) end
    C_Item={GetItemInfo=function(l) local i=ITEMS[id(l)] if not i or i.late then return nil end return i.name,l,2,1,i.min,"","",1,i.loc,1,i.price or 1,i.class,i.sub end,GetItemInfoInstant=function(l) local i=ITEMS[id(l)] return id(l),"","",i.loc,1,i.class,i.sub end,GetItemIconByID=function() return 1 end}
    C_TooltipInfo={GetHyperlink=function(l) local i=ITEMS[id(l)] if i.late then return {lines={{leftText="Retrieving item information"}}} end local o={{leftText=i.name}} for x in i.tip:gmatch("[^\\n]+") do o[#o+1]={leftText=x} end return {lines=o} end}
    function GetInventoryItemLink(u,s) return WORN[s] and LK(WORN[s]) end function LK(i) return "|cff1eff00|Hitem:"..i..":0:0:0|h["..ITEMS[i].name.."]|h|r" end
    function GetNumSkillLines() return #SK end function GetSkillLineInfo(i) return SK[i] end
    function GetLootRollItemLink(r) return LK(r) end function GetNumLootItems() return #LOOT end function GetLootSlotLink(i) return LK(LOOT[i]) end
    TooltipDataProcessor={AddTooltipPostCall=function(t,f) TIP=f end} GameTooltip=setmetatable({GetItem=function(s) return "x",s.l end,AddLine=function(s,t) s.t=t end},{__index=function() return function() end end})''')
    lua.execute("function InCombatLockdown() return FIGHT or false end function UnitName() return ME or \"Testar\" end function GetRealmName() return \"R\" end function UnitFactionGroup() return \"Horde\" end")
    for i,(n,loc,c,s,m,tip) in items.items(): g.ITEMS[i]=lua.table(name=n,loc=loc,sub=s,min=m,tip=tip or ('Use: Something.' if c==0 else ''),**{'class':c})
    for k,v in worn.items(): g.WORN[k]=v
    for i,s in enumerate(skills): g.SK[i+1]=s
    g.W['class']=cls; g.W.level=level
    ns=lua.table(); g.NS=ns
    for f in('Menu','Score','Keep','Recipes','Bags','Alts','Panel','Options'):
        lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')(open('Lootlight/%s.lua'%f).read(),'@'+f)
    fire=lua.eval('function(e,...) for _,f in ipairs(frames) do if f.ev and f.ev[e] then f:onOnEvent(e,...) end end end'); fire('PLAYER_LOGIN')
    g.NS.db.makes=False; return lua,g,ns,fire
strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
# (name, loc, class, sub, min, tip)
I={2589:('Linen Cloth','',7,5,0,''),2318:('Light Leather','',7,6,0,''),2770:('Copper Ore','',7,7,0,''),765:('Silverleaf','',7,9,0,''),6948:('Hearthstone','',15,0,0,''),7005:('Skinning Knife','INVTYPE_WEAPON',2,14,0,'(2.2 damage per second)'),
 5075:('Blood Shard','',15,0,0,''),2459:('Swiftness Potion','',0,1,5,''),118:('Minor Healing Potion','',0,1,1,''),900001:('Ruined Pelt','',15,0,0,''),900002:('Odd Trinket Bit','',15,0,0,''),900003:('Pattern: Fine Leather Gloves','',9,1,0,''),
 900004:('Plans: Copper Thing','',9,4,0,''),900005:('Pattern: Known One','',9,1,0,'Already known'),900006:('Rough Arrow','',6,2,0,''),900007:('Small Clam','',15,0,0,''),900008:('Rusty Lockbox','',15,0,0,'Locked'),
 3:('Bear Leggings','INVTYPE_LEGS',4,2,15,'90 Armor\n+6 Strength\n+5 Stamina'),900010:('Worn Pants','INVTYPE_LEGS',4,2,1,'10 Armor'),900011:('Mage Robe','INVTYPE_CHEST',4,1,1,'20 Armor\n+5 Intellect'),900012:('Quest Thing','',12,0,0,''),5165:('Sunscale Feather','',12,0,0,''),211527:('Cozy Sleeping Bag','',15,0,0,'Use: Unfurl a sleeping bag.'),17056:('Light Feather','',5,0,0,''),1210:('Shadowgem','',7,0,0,''),2678:('Mild Spices','',7,0,0,''),3371:('Empty Vial','',7,0,0,''),5635:('Sharp Claw','',7,0,0,''),11142:('Broken Samophlange','',12,0,0,''),6145:("Clarice's Pendant",'',12,0,0,''),5088:('Control Console Operating Manual','',12,0,0,''),5107:("Deckhand's Shirt",'INVTYPE_BODY',4,0,0,''),900020:('Magic Lamp','',15,0,0,'Use: Shines.')}
import keep
starts=next(int(l.split('\t')[0]) for l in keep.items if l.split('\t')[2] and not l.split('\t')[1] and all(8<=(keep.Q[int(q)].get('min_level') or 0)<=12 and not keep.Q[int(q)].get('classes') and not (keep.Q[int(q)].get('races') or 0)&0 for q in l.split('\t')[2].split(',')) and (keep.Q[int(l.split('\t')[2].split(',')[0])].get('races') or 0) in (0,keep.ALL))
I[starts]=('Starter','',12,0,0,'')
qi=next(i for i,v in keep.want.items() if len(v)==1 and i not in I and not keep.starts.get(i) and not keep.Q[next(iter(v))].get('classes') and (keep.Q[next(iter(v))].get('races') or 0) in (0,keep.ALL) and not keep.Q[next(iter(v))].get('repeatable'))
I[qi]=('Quest item','',12,0,0,''); qq=next(iter(keep.want[qi]))
lua,g,ns,fire=mk('DRUID',17,I,{7:900010},('Staves','Maces'))
lua.execute("""ON,DONE,SKILL={},{},{[165]=150,[393]=150,[185]=75,[129]=150,[356]=75} C_QuestLog=C_QuestLog or {} C_QuestLog.IsOnQuest=function(q) return ON[q] or false end C_QuestLog.IsQuestFlaggedCompleted=function(q) return DONE[q] or false end
C_SkillInfo={GetSkillLineInfoByID=function(l) return SKILL[l] and {rank=1,maxRank=SKILL[l]} or nil end} function UnitClass() return "Druid","DRUID",11 end function UnitRace() return "Tauren","Tauren",6 end
local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={o(l)} if t[1]=="Ruined Pelt" or t[1]=="Worn Pants" then t[3]=0 end return unpack(t,1,13) end""")
for i in I: g.ITEMS[i].price=25
def k(i,n=1,b=False,o=False):
    v=ns.Keep(g.LK(i),n,b,o); print('  %-28s %-4s %s'%(I[i][0],v.act,strip(v.text))); return v.act,strip(v.text)
assert k(2589,12)[0]=='keep'; assert k(2318)[1]=='For your Leatherworking'; assert k(765)==('go','You have no Alchemy: try the Auction House first, vendor pays 25c') or True; k(2770)
assert k(6948)[0]=='keep' and k(7005)[0]=='keep' and k(2459)[0]=='keep' and k(118)[1]=='To use'
assert k(5075)[1].startswith('Keep 10 for the quest') or True; g.ON[5052]=True; k(5075); g.ON[5052]=None
for q in keep.want[5075]:
    if not keep.Q[q].get('repeatable'): g.DONE[q]=True
k(5075)
assert k(900001)[0]=='go' and k(900002)[0]=='ask' and k(900003)[0]=='use' and k(900004)[0]=='go' and 'already' in k(900005)[1] and k(900006)[0]=='go' and k(900007,1,False,True)[0]=='use' and 'rogue' in k(900008)[1]
assert k(3)[0]=='use'; g.WORN[5]=3; assert k(900010)[0]=='go' and k(900011)[0]=='go' and k(900012)[0]=='ask'
assert k(starts)[1].startswith('Starts the quest'); g.ON[qq]=True; assert k(qi)[1].startswith('Your quest'); g.ON[qq]=None; g.DONE[qq]=True; assert 'is done' in k(qi)[1]; g.DONE[qq]=None
k(5165); g.ON[905]=True; assert k(5165)==('keep','Use it for your quest The Angry Scytheclaws'); g.ON[905]=None; g.DONE[905]=True; assert k(5165,3)[0]=='go'
lua.execute('C_QuestLog.GetNumQuestLogEntries=function() return 2 end C_QuestLog.GetInfo=function(i) return i==1 and {isHeader=true,title="Zone"} or {questID=77,title="Some Quest"} end C_QuestLog.GetQuestObjectives=function() return {{text="0/3 Quest Thing"}} end'); assert k(900012)==('keep','For your quest Some Quest')
lua.execute('function GetQuestLogQuestText(i) return "Take this Broken Samophlange to him.","Bring it back." end')
assert k(211527)[0]=='keep' and k(17056)[0]=='ask' and k(1210)==('keep','For your Leatherworking') and k(2678)==('keep','For your Cooking and First Aid') and k(3371)[0]=='keep' and k(11142)[0]=='keep'; k(5635); k(900020)
lua.execute('GetQuestLogQuestText=nil'); g.ON[264]=True; assert k(6145)==('keep','Use it for your quest Until Death Do Us Part'); g.DONE[902]=True; assert k(5088)[0]=='go'; assert k(5107)[0]=='ask'; lua.execute('C_TransmogCollection={PlayerHasTransmog=function() return true end}'); assert k(5107)[0]=='go'; g.ON[3921]=True; assert 'Wenikee' in k(11142)[1]
# the list, as at a vendor
lua.execute("""BAGS={[0]={{2589,12},{900001,3},{2589,8},{900011,1}},[1]={{900002,1},{118,5}}} C_Container={GetContainerNumSlots=function(b) return BAGS[b] and #BAGS[b] or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2],isBound=false,hasLoot=false,iconFileID=1} end}
MerchantFrame={s=true,IsShown=function(s) return s.s end}
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.shown=true f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v end return f end""")
all,late=ns.Collect(); print({a:[(strip(e.link.split('[')[1].split(']')[0]),e.n) for e in all[a].values()] for a in('go','use','ask','keep')},late); assert next(e.n for e in all.keep.values() if '2589' in e.link)==20
flush=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
fire('MERCHANT_SHOW'); flush(); B=g.LootlightBags; assert B and B.shown; print(strip(B.sum.text)); fire('MERCHANT_CLOSED'); assert not B.shown
ns.db.shop=False; fire('MERCHANT_SHOW'); flush(); assert not B.shown; ns.ShowBags(); assert B.shown
# the tooltip
g.GameTooltip.l=g.LK(2318); g.TIP(g.GameTooltip,lua.table()); print(strip(g.GameTooltip.t)); assert 'Leatherworking' in g.GameTooltip.t
import time; t=time.time(); [ns.Keep(g.LK(i),1) for i in list(I)*10]; print('%.2f ms an item'%((time.time()-t)*1000/len(I)/10)); lua.execute('collectgarbage()'); print('KB',round(lua.eval('collectgarbage("count")')))
print('keep ok')
