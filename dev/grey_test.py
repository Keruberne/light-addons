"""The list of grey quests: what may go, what is locked, and that nothing else is ever dropped."""
import re,random
import test
from test import *
test.MOCK+='''
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.SetChecked=function(s,v) s.chk=v and true or false end f.GetChecked=function(s) return s.chk end f.IsShown=function(s) return s.shown~=false end f.kind=t return f end'''
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
def mk(cls='DRUID',race='Tauren',lvl=16):
    global lua,g,W,ns
    lua,g,W,ns=start(cls,race,lvl)
    lua.execute('''SEL=0 AB=0 GONE={} SAID={} NS.Say=function(s) SAID[#SAID+1]=s end TAG={} CAMP={} LEG={}
    C_QuestLog.SetSelectedQuest=function(q) SEL=q end C_QuestLog.GetSelectedQuest=function() return SEL end C_QuestLog.SetAbandonQuest=function() AB=WRONG or SEL end C_QuestLog.GetAbandonQuest=function() return AB end
    C_QuestLog.AbandonQuest=function() GONE[#GONE+1]=AB W.on[AB]=nil end C_QuestLog.GetQuestDifficultyLevel=function(q) return LV and LV[q] or 0 end
    C_QuestLog.GetQuestTagInfo=function(q) return TAG[q] and {tagID=TAG[q]} end C_CampaignInfo={IsCampaignQuest=function(q) return CAMP[q] or false end} C_QuestLog.IsLegendaryQuest=function(q) return LEG[q] or false end''')
def log(*qs,done=()):
    for q in list(W.on.keys()): W.on[q]=None
    for q in qs: W.on[q]=True; W.lines[q]=1; W.prog[q]=lua.table(False)
    for q in done: W.prog[q]='all'
    return {e.q:(e.why,bool(e.lock)) for e in ns.GreyQuests().values()}
mk(); lua.execute('LV={[96875]=10,[70001]=9,[70002]=9,[70003]=9,[70004]=9}')
# every levelling quest that is grey at 16, sorted by the verdict
Q=[q for q in ns.Q if ns.grey(q)]
v=log(*Q); from collections import Counter; print(len(Q),'grey at 16:',Counter((x[0] or 'free').split(':')[0] for x in v.values()))
free=[q for q,x in v.items() if x[0] is None]; lock=[q for q,x in v.items() if (x[0] or '').startswith('needed')]; cl=[q for q,x in v.items() if (x[0] or '').startswith('class quest')]
print('class',cl[:5],'needed',lock[:5])
f=free[:3]
lua.execute('TAG[70001]=81 CAMP[70002]=true LEG[70003]=true'); v=log(96875,70001,70002,70003,70004,6129,f[0],done=(f[0],)); print(v); assert 6129 not in v or v[6129][1]
assert v[96875]==('gives a recipe: 6-slot reagent bag',True) and v[70001]==('dungeon quest',True) and v[70002]==('campaign quest',True) and v[70003]==('legendary quest',True) and v[f[0]]==('finished: hand it in',True)
# the window
log(*f,cl[0],96875,70002); g.SEL=6129; ns.ToggleOptions(); ns.AskAbandon()
lua.execute('''BOX={} for _,f in ipairs(frames) do if rawget(f,"e") then BOX[#BOX+1]=f end end for _,f in ipairs(frames) do if (rawget(f,"text") or ""):find("^Abandon %d") then GO=f end end''')
print(g.GO.text); assert g.GO.text=='Abandon 3'
g.GO.onOnClick(g.GO); 
for _ in range(9): g.flush()
gone=list(g.GONE.values()); print('gone',gone,list(g.SAID.values())); assert sorted(gone)==sorted(f) and W.on[96875] and W.on[cl[0]] and W.on[70002]
# finished in the meantime, or the game names another quest: left alone
log(*f); L=ns.GreyQuests(); W.prog[f[0]]='all'; g.GONE=lua.table(); ns.Abandon(L,lua.eval('function(n) N=n end'))
for _ in range(9): g.flush()
assert f[0] not in list(g.GONE.values()) and g.N==2
log(*f); g.WRONG=cl[0]; g.GONE=lua.table(); ns.Abandon(ns.GreyQuests(),lua.eval('function(n) N=n end'))
for _ in range(9): g.flush()
assert len(g.GONE)==0 and g.N==0
log(6129); g.SAID=lua.table(); ns.AskAbandon(); print(list(g.SAID.values()))
# all classes: a class or dungeon section's own quests are never loose
for cls,race in (('WARLOCK','Orc'),('SHAMAN','Troll'),('HUNTER','Tauren'),('MAGE','Undead'),('WARRIOR','Orc')):
  for lvl in (15,30,50):
    mk(cls,race,lvl); v=log(*[q for q in ns.Q if ns.grey(q)])
    own=[q for s,x in ns.G.items() if x.cat!='Leveling' and (not x.c or x.c==cls) and (not x.r or race in x.r) for q in map(int,filter(None,x.q.split(',')))]
    bad=[q for q in own if q in v and not v[q][1]]; print(cls,lvl,Counter((x[0] or 'free').split(':')[0] for x in v.values()).most_common(5),'loose:',bad[:6]); assert not bad
import time; t=time.time(); ns.GreyQuests(); print('the list takes %.0f ms, once per click'%((time.time()-t)*1000))
# a chain with something good at its end
import json
NM={r['id']:r['name'] for r in map(json.loads,open('/home/claude/src/polestar/forever-db/data/item.jsonl'))}
def items(): 
    g.NM=lua.table_from(NM); lua.execute('''COLD={} UPS={} C_Item={GetItemInfo=function(i) i=tonumber(i) or tonumber(i:match("item:(%d+)")) if COLD[i] then COLD[i]=COLD[i]-1 if COLD[i]<=0 then COLD[i]=nil end return nil end return NM[i],"|cff1eff00|Hitem:"..i.."|h["..NM[i].."]|h|r",2,1,1,"","",1,"INVTYPE_WEAPON" end,RequestLoadItemDataByID=function() end}
    Lootlight={Judge=function(l) local i=tonumber(l:match("item:(%d+)")) return UPS[i] and {kind="up",pct=UPS[i],text="Upgrade +"..UPS[i].."%"} or {kind="down",text="x"} end}''')
mk(); items(); v=log(*free,*lock); L=[e for e in ns.GreyQuests().values()]
far=[(e.q,len(e.line)) for e in L if len(e.line)>2]; print('quests with a chain behind them:',len(far),'longest',max(n for _,n in far))
def gives(q):
    m=re.search(';%d:([0-9,]+)'%q,ns.GainText); return [int(x) for x in m[1].split(',')] if m else []
e=next(e for e in L if len(e.line)>2 and gives(e.line[len(e.line)]) and not gives(e.q)); last=e.line[len(e.line)]; it=gives(last)[0]
g.UPS[it]=44; g.COLD[it]=2; b=ns.Gain(e); assert b[0] is None and b[1]; ns.Gain(e); b=ns.Gain(e)[0]; print('  ',e.q,'->',strip(b.link),'|',b.text,'| from',b.quest); assert b.pct is None and b.worth==44 and b.quest
lua.execute('GameTooltip={SetOwner=function() end,SetText=function(_,t) TIP={t} end,AddLine=function(_,t) TIP[#TIP+1]=t end,Show=function() end,Hide=function() end} TIP={}')
# on the list: ticked at first, unticked once the item is known
one=next(q for q in free if gives(q)); g.UPS=lua.table_from({gives(one)[0]:12}); g.COLD=lua.table_from({gives(one)[0]:1}); log(one,free[0] if free[0]!=one else free[1]); ns.ToggleOptions(); ns.AskAbandon()
box=lambda q: next(f for f in g.frames.values() if lua.eval('function(f,q) return rawget(f,"e")~=nil and f.e.q==q end')(f,q))
assert box(one).chk; g.flush(); f=box(one); print('  ',strip(f.str.text)); assert not f.chk and '[' in f.str.text; f.onOnEnter(f); print('   tip:',[strip(x) for x in g.TIP.values()])
# the player ticks it after all: a later look leaves that alone
f.chk=True; g.flush(); assert f.chk
g.Lootlight=None; assert ns.Gain(f.e)[0] is None
# the hint when a quest is taken: from the quest itself, and from later in its chain
mk(lvl=20); items(); ns.Open('horde/02-the-barrens')
def worth(q): r=ns.Worth(q); return strip(r) if r else None
A=[(q,[int(x) for x in m.split(',')]) for q,m in re.findall(r';(\d+):([\d,]+)',ns.NextText)]
q,n=next((int(q),n[0]) for q,n in A if gives(n[0]) and not gives(int(q))); it=gives(n)[0]
assert worth(q) is None; W.now+=200; g.UPS[it]=30; g.COLD[it]=2; assert worth(q) is None; 
for _ in range(4): W.now+=1; g.flush(); r=worth(q)
print('  ',r); assert 'later in this chain' in r
W.now+=200; r=worth(n); print('  ',r); assert 'later' not in r
W.now+=200; W.done[n]=True; assert worth(q) is None; W.done[n]=None
ns.db.gain=False; assert worth(n) is None; ns.db.gain=True; g.Lootlight=None; assert worth(n) is None; items()
# in the window, under the quest to take
a=next(r.goal for r in ns.rows.values() if r.state=='open' and r.goal.k=='A' and gives(r.goal.q)) if any(r.state=='open' and r.goal.k=='A' and gives(r.goal.q) for r in ns.rows.values()) else None
if not a:
    for i in range(1,len(ns.steps)+1):
        ns.db.pos=i; ns.Refresh(); c=[r.goal for r in ns.rows.values() if r.state=='open' and r.goal.k=='A' and gives(r.goal.q)]
        if c: a=c[0]; break
g.UPS=lua.table_from({gives(a.q)[0]:21}); W.now+=200; ns.DrawText(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end'); print('   window:',strip(g.BODY.text)[:260].replace('\n',' / ')); assert 'Good for you' in g.BODY.text
import time; W.now+=200; t=time.time(); [ns.Worth(int(q)) for q,_ in A[:200]]; print('   %.2f ms a quest'%((time.time()-t)*5))
# what it is for
mk(); v=log(*lock[:6],*cl[:5]); [print('  ',q,x[0]) for q,x in v.items()]; assert all(': ' in x[0] or x[0]=='class quest' for x in v.values()) and not any('Mulgore' in x[0] for x in v.values())
lua.execute('TIP={} GameTooltip={SetOwner=function() end,SetText=function(_,t) TIP={t} end,AddLine=function(_,t) TIP[#TIP+1]=t end,Show=function() end,Hide=function() end}')
log(lock[0],96875,free[1]); ns.ToggleOptions(); ns.AskAbandon()
for f in g.frames.values():
    if lua.eval('function(f) return rawget(f,"e")~=nil end')(f): f.onOnEnter(f); print('  tip:',list(g.TIP.values()))
W=None
long=0
lua,g,W,ns=start('DRUID','Tauren',50); lua.execute('C_QuestLog.GetQuestDifficultyLevel=function() return 0 end')
v=log(*[q for q in ns.Q if ns.grey(q)]); m=sorted(((len(x[0] or ''),x[0]) for x in v.values()),reverse=True)[:3]; print(m)
# a grey quest that gives a bag: said at the scan, and not dropped with the rest
mk(); lua.execute('''LV={[70005]=10,[70004]=9} READY=false HaveQuestRewardData=function() return READY end C_TaskQuest={RequestPreloadRewardData=function() READY=true end}
GetNumQuestLogRewards=function(q) return READY and q==70005 and 1 or 0 end GetQuestLogRewardInfo=function(i,q) return "Small Reagent Bag",1,1,1,true,555 end
C_Item=C_Item or {} local o=C_Item.GetItemInfoInstant C_Item.GetItemInfoInstant=function(id) if id==555 then return 555,"Container","Reagent Bag","INVTYPE_BAG",1,1,11 end return o and o(id) end''')
log(70005,70004); lua.execute('SAID={}'); ns.DoScan(); g.flush(); s=list(g.SAID.values()); print(s); assert any('gives a bag' in x and 'Small Reagent Bag' in x for x in s) and any('so skipped' in x and 'Small' not in x for x in s)
v=log(70005,70004); print(v); assert v[70005]==('gives a bag: Small Reagent Bag',True) and not v[70004][1]
# known by name even when the game says nothing; the trainers' quests by their trade
mk(); lua.execute('LV={[96875]=10,[6608]=9}'); v=log(96875,6608); print(v); assert v[96875]==('gives a recipe: 6-slot reagent bag',True) and v[6608]==('fishing quest: your call',False)
# a bag among the choices, known only by its link; and one the game fetches while the list is open
lua.execute("""LV[70006]=9 LV[70007]=9 READY=false HaveQuestRewardData=function(q) return q~=70007 or READY end C_TaskQuest={RequestPreloadRewardData=function() end}
GetNumQuestLogRewards=function(q) return READY and q==70007 and 1 or 0 end GetQuestLogRewardInfo=function() return "Late Bag",1,1,1,true,555 end
GetNumQuestLogChoices=function(q) return q==70006 and 1 or 0 end GetQuestLogChoiceInfo=function() return "Choice Bag",1,1,1,true end GetQuestLogItemLink=function(k) return "|Hitem:555:0|h[x]|h" end
C_Item=C_Item or {} C_Item.GetItemInfoInstant=function(id) return id,"x","x",id==555 and "INVTYPE_BAG" or "",1,id==555 and 1 or 7,0 end""")
v=log(70006,70007); print(v); assert v[70006]==('gives a bag: Choice Bag',True) and not v[70007][1]
ns.ToggleOptions(); ns.AskAbandon(); lua.execute('READY=true'); g.flush()
f=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"e")~=nil and f.e.q==70007 end')(f)); print(strip(f.str.text)); assert f.e.lock and 'Late Bag' in f.str.text and not f.chk
lua.execute('LV[70008]=9 local o=C_Item.GetItemInfoInstant C_Item.GetItemInfoInstant=function(id) if id==777 then return id,"Recipe","x","",1,9,1 end return o(id) end GetNumQuestLogRewards=function(q) return q==70008 and 1 or 0 end GetQuestLogRewardInfo=function() return "Pattern: Thing",1,1,1,true,777 end')
v=log(70008); print(v); assert v[70008]==('gives a recipe: Pattern: Thing',True)
# a recipe only counts with its profession
lua.execute('SK={[164]=75} C_SkillInfo={GetSkillLineInfoByID=function(l) return SK[l] and {rank=1,maxRank=SK[l]} or nil end} LV[96875]=9 LV[6608]=9')
v=log(70008,96875,6608); print(v); assert v[70008]==('not in Pathlight: your call',False) and v[96875]==('leatherworking quest, not your profession',False) and v[6608][0]=='fishing quest, not your profession'
g.SK[165]=75; v=log(70008,96875); print(v); assert v[70008][1] and v[96875][1]
print('grey ok')
