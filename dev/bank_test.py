s=open('/home/claude/build/mail_test.py').read().split("fire('MAIL_SHOW'); g.RUN(); assert g.LootlightBags.shown\nb=g.BTN")[0]
s=s.replace("mk('DRUID',18,I,{},","mk('DRUID',20,I,{7:900081},").replace("I.update({","I.update({900080:('Pants','INVTYPE_LEGS',4,2,10,'61 Armor\\n+2 Stamina\\nIncreases damage and healing done by magical spells and effects by up to 3.'),900081:('My Pants','INVTYPE_LEGS',4,2,10,'66 Armor\\n+5 Agility\\n+3 Stamina'),900082:('Grey Pants','INVTYPE_LEGS',4,1,1,'10 Armor'),")
s=s.replace("lua,g,ns,fire=mk","HOOK=None\nlua,g,ns,fire=mk",1)
exec(s)
lua.execute('''LootlightAccount={chars={["Semias-R-Oathbreaker"]={name="Semias",last="Oathbreaker",class="Paladin",token="PALADIN",level=12,side="Horde",spec="holy",skills={},gear={[7]=LK(900082)}}}}
BAGS={[0]={}} for i=1,7 do BAGS[0][i]={900080,1} end LOCK={}''')

lua.execute("""BAGS={[0]={{900080,1},{118,5}},[6]={{900080,1},{900080,1},{2318,20},{2318,20},{765,10}},[7]={{765,3}}} FREE=5 USED={} LOCK={}
Enum=Enum or {} Enum.BagIndex={Backpack=0,Bag_1=1,ReagentBag=5,CharacterBankTab_1=6,CharacterBankTab_2=7,AccountBankTab_1=12}
C_Container.GetContainerNumFreeSlots=function(b) return b==0 and FREE or 0 end C_Container.UseContainerItem=function(b,s) USED[#USED+1]=b*100+s BAGS[b][s]=nil FREE=FREE-1 end
LootlightAccount.chars.D={name="Dorn",last="C",class="Warlock",token="WARLOCK",level=21,side="Horde",spec="x",skills={[171]=true},ranks={[171]=20},gear={}} SKILLS={[165]=71}
C_SkillInfo={GetSkillLineInfoByID=function(l) return SKILLS[l] and {rank=SKILLS[l],maxRank=150} or nil end}""")
def lists(): o,_=ns.Collect(); return {a:[(e.link.split('item:')[1].split(':')[0],e.n,e.bank or False) for e in o[a].values()] for a in('go','send','use','ask','keep')}
a=lists(); print(a); assert not any(x[2] for l in a.values() for x in l)            # away from the bank: only the bags
fire('BANKFRAME_OPENED'); g.RUN(); a=lists(); print(a)
assert a['send']==[('765',13,True),('900080',1,False)] and a['go']==[('900080',2,True)] and ('2318',40,True) in a['keep']   # one pair is sent, the two in the bank can go
B=g.LootlightBags; assert B.shown; b=g.BTN('Take out'); print(strip(b.e.link),strip(b.e.text)); b.onOnClick(b); g.RUN(); assert sorted(g.USED.values())==[605,701]
b=g.BTN('Take out'); assert b is None; ns.ShowBags('go'); lua.execute('USED={} FREE=1'); b=g.BTN('Take out'); b.onOnClick(b); g.RUN(); assert len(g.USED)==1   # no more than there is room for
b=g.BTN('Take out'); b.onOnClick(b); assert len(g.USED)==1 and 'full' in g.SAY[len(g.SAY)]
ns.ShowBags('keep'); assert not g.BTN('Take out')
fire('BANKFRAME_CLOSED'); g.RUN(); assert not any(x[2] for l in lists().values() for x in l)
B.Hide(B); ns.db.bank=False; fire('BANKFRAME_OPENED'); g.RUN(); assert not B.shown; fire('BANKFRAME_CLOSED')
# nothing to take out: it stays shut
ns.db.bank=True; lua.execute('BAGS={[0]={{900080,1}},[6]={{2318,20}}}'); fire('BANKFRAME_OPENED'); g.RUN(); assert not B.shown
# a quest item left in the bank: first in the list there, and named once when the bank closes
import os; lua.execute('''I0=C_Item.GetItemCount BAGS={[0]={{900080,1}},[6]={{6145,1}}}
C_QuestLog.IsOnQuest=function(q) return q==264 end C_QuestLog.GetNumQuestLogEntries=function() return 1 end C_QuestLog.GetInfo=function() return {questID=264,title="Until Death Do Us Part"} end
C_QuestLog.GetQuestObjectives=function() return {{type="item",text="1/1 Clarice's Pendant",finished=true}} end
C_Item.GetItemCount=function(i,b) if i=="Clarice's Pendant" then return b and 1 or 0 end return I0(i,b) end''')
n0=len(g.SAY); fire('BANKFRAME_OPENED'); g.RUN(); print(lists()); assert lists()['use'][0]==('6145',1,True) and B.shown; b=g.BTN('Take out'); print(strip(b.e.text)); assert b
fire('BANKFRAME_CLOSED'); fire('BANKFRAME_CLOSED'); g.RUN(); s=[strip(x) for x in list(g.SAY.values())[n0:]]; print(s); assert sum('still in the bank' in x for x in s)==1
fire('BANKFRAME_OPENED'); fire('BANKFRAME_CLOSED'); g.RUN(); assert sum('still in the bank' in strip(x) for x in list(g.SAY.values())[n0:])==1
# a quest Pathlight does not come to soon: neither said nor put under Use now
lua.execute("function PathlightSoon(q) return false end"); fire('BANKFRAME_OPENED'); g.RUN(); l=lists(); print(l); assert not l['use'] and ('6145',1,True) in l['keep']; fire('BANKFRAME_CLOSED')
print('bank ok')
