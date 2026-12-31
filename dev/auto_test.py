import test
from test import *
test.MOCK+='''
NPC={gives={},takes={},choices=0,cost=0}; LOGFULL=false; STEPS=0
local cur
C_GossipInfo={GetActiveQuests=function() local t={} for _,q in ipairs(NPC.takes) do if W.on[q] then t[#t+1]={questID=q,isComplete=W.prog[q]=="all"} end end return t end,
GetAvailableQuests=function() local t={} for _,q in ipairs(NPC.gives) do if not W.on[q] and not W.done[q] then t[#t+1]={questID=q} end end return t end,
SelectAvailableQuest=function(q) cur=q; Q("QUEST_DETAIL") end, SelectActiveQuest=function(q) cur=q; Q("QUEST_PROGRESS") end}
QQ={} function Q(e) QQ[#QQ+1]=e end
function GetQuestID() return cur end
function AcceptQuest() if not LOGFULL then W.on[cur]=true; W.lines[cur]=1; W.prog[cur]={}; TOOK=(TOOK or 0)+1; Q2(cur) end Q("GOSSIP_SHOW") end
function Q2(q) fire("QUEST_ACCEPTED",q) end
function IsQuestCompletable() return W.prog[cur]=="all" end function CompleteQuest() Q("QUEST_COMPLETE") end
function GetNumQuestChoices() return NPC.choices end function GetQuestMoneyToGet() return NPC.cost end
function GetQuestReward(n) W.on[cur]=nil; W.done[cur]=true; REW=n; fire("QUEST_TURNED_IN",cur); Q("GOSSIP_SHOW") end
function TALK() W.now=W.now+60; Q("GOSSIP_SHOW"); local n=0 while #QQ>0 do local e=table.remove(QQ,1); fire(e); n=n+1; assert(n<60,"loop") end flush() end
'''
lua,g,W,ns=start('WARLOCK','Orc',21)
def npc(gives=(),takes=(),choices=0,cost=0): g.NPC.gives=lua.table_from(list(gives)); g.NPC.takes=lua.table_from(list(takes)); g.NPC.choices=choices; g.NPC.cost=cost
def log(): return sorted(W.on)
npc([4921,899,871,5041]); g.TALK(); print('Mankrik + grey 871 + group 5041 ->',log()); assert 4921 in log() and 899 in log() and 871 not in log() and 5041 not in log()
W.prog[4921]='all'; npc(takes=[4921,899]); g.TALK(); print('handed in ->',log(),'done',bool(W.done[4921])); assert log()==[899]
W.prog[899]='all'; npc(takes=[899],choices=3); g.TALK(); assert log()==[899]; print(g.W.said)
npc(takes=[899],cost=500); g.TALK(); assert log()==[899]
W.shift=True; npc(takes=[899]); g.TALK(); assert log()==[899]; W.shift=False
ns.db.hand=False; g.TALK(); assert log()==[899]; ns.db.hand=True; g.TALK(); assert log()==[]
g.LOGFULL=True; W.done=lua.table(); npc([4921]); g.TALK(); print('full log: no loop'); g.LOGFULL=False
# timed / escort never
h=[]
for id in ns.G:
    ns.Open(id)
    for st in ns.steps.values():
        for k,x in st.items():
            if isinstance(k,int) and x.k=='A' and x.hands: h.append(x.q); assert not lua.eval("function(q) local a=NS.Wants(q) return a end")(x.q)
print('left to the player (timed, escort):',len(set(h)))
