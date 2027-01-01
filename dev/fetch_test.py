"""What the next quests need is fetched from the bank before leaving a town."""
import re
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
lua,g,W,ns=start('DRUID','Tauren',23); ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False; ns.db.fly=False
lua.execute('''N={} C_Item=C_Item or {} local o=C_Item.GetItemCount C_Item.GetItemCount=function(i,b) local n=N[i] if n then return b and n[1]+n[2] or n[1] end return o and o(i) or 0 end
local q0=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==264 then return {{type="item",text="1/1 Clarice's Pendant",finished=true,numFulfilled=1,numRequired=1}} elseif q==9999 then return {{type="item",text="1/1 Crate With Holes",finished=true,numFulfilled=1,numRequired=1}} end return q0(q) end
C_QuestLog.GetTitleForQuestID=function(q) return q==264 and "Until Death Do Us Part" or "Other" end SAID={} NS.Alert=function(t) SAID[#SAID+1]=t end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end''')
g.N["Clarice's Pendant"]=lua.table_from([0,1]); g.N['Crate With Holes']=lua.table_from([0,1])
W.on[264]=True; W.prog[264]='all'; W.on[9999]=True; W.prog[9999]='all'
k='horde/05-stonetalon-mountains'; ns.Open(k); W.c,W.x,W.y=0,1560,300; W.now+=60; ns.Refresh()
def look(h): W.now+=11; g.F(); print('%-22s %s | %s'%(h,strip(ns.fetching and ns.fetching.text),ns.travel)); return ns.fetching
print(sorted(x for x in ns.Soon().list.values())); assert g.PathlightSoon(264) and g.PathlightSoon('Until Death Do Us Part') and g.PathlightSoon(9999) is False
f=look('by the bank'); assert f and "fetch Clarice's Pendant" in f.text and ns.leg.key==f.key; assert len(g.SAID)==1; print(g.SAID[1]); look('again'); assert len(g.SAID)==1
g.N["Clarice's Pendant"]=lua.table_from([1,0]); assert look('fetched') is None
g.N["Clarice's Pendant"]=lua.table_from([0,1]); assert look('back in the bank'); ns.Skip(); assert look('skipped') is None
ns.away=None; ns.db.bank=False; assert look('turned off') is None; ns.db.bank=True; W.x=-900; assert look('far from the bank') is None
W.x=1560; lua.execute('local t=os.clock() for i=1,500 do NS.Soon(true) NS.InBank(264) end US=(os.clock()-t)/500*1e6'); print('%.0f us'%g.US)
print('fetch ok')
