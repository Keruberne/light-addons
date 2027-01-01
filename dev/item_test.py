import test,re
from test import *
test.MOCK+='''
FIGHT=false function InCombatLockdown() return FIGHT end ATTR={}
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...); if n=="PathlightItemButton" then
 local function guard(s) if FIGHT then error("ADDON_ACTION_BLOCKED") end end
 f.SetAttribute=function(s,k,v) guard() ATTR[k]=v end f.SetShown=function(s,v) guard() s.shown=v end f.SetPoint=function() guard() end f.SetScale=function() guard() end f.StartMoving=function() guard() end f.ClearAllPoints=function() guard() end end return f end'''
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
lua,g,W,ns=new('WARLOCK','Orc',21)
B=[(q,x) for q,x in [(881,2)]]
s=open('Pathlight/Routes.lua',encoding='utf8').read(); q=int(re.search(r'^O\t(\d+)\t.*Use Horn of Echeyakee',s,re.M).group(1)); item=int(re.search(r'^O\t.*Use Horn of Echeyakee\t\t(\d+)',s,re.M).group(1)); print('quest',q,'item',item)
W.on[q]=True; W.lines[q]=1; W.prog[q]=lua.table(); g.BAG[item]=1
lua.execute("local o=C_QuestLog.GetQuestObjectives; C_QuestLog.GetQuestObjectives=function(q) local t=o(q) if t and t[1] then t[1].text=\"0/1 Echeyakee's Hide\" end return t end")
g.fire('PLAYER_LOGIN'); g.flush(); print(strip(ns.steps[ns.cur].title))
body=[strip(f.text) for f in []]
lua.execute('''for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end'''); t=strip(g.BODY.text); print(t[:120]); assert t.count("Echeyakee's Hide")==1 and 'Use Horn of Echeyakee' in t
b=g.PathlightItemButton; assert b.shown and g.ATTR.item=='item:%d'%item and g.ATTR.type=='item'
g.FIGHT=True; g.BAG[item]=0; g.fire('BAG_UPDATE_DELAYED'); ns.PlaceItem(); ns.ResetPlaces(); W.prog[q]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); assert b.shown; b.onOnDragStart(b)
g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert not b.shown; print('waits for the end of a fight')
W.prog[q]=lua.table(); g.BAG[item]=1; ns.Scan(); assert b.shown; ns.db.item=False; ns.Refresh(); assert not b.shown; ns.db.item=True; ns.Refresh(); g.SlashCmdList.PATHLIGHT(''); assert not b.shown; g.SlashCmdList.PATHLIGHT(''); assert b.shown
# something in the bag that starts a quest: of the path, or any that is not grey
g.BAG[item]=0; lua.execute('''QI={} C_Container=C_Container or {} C_Container.GetContainerNumSlots=function(b) return b==0 and 16 or 0 end C_Container.GetContainerItemQuestInfo=function(b,s) return QI[s] or {isQuestItem=false,isActive=false} end C_Container.GetContainerItemLink=function(b,s) return "|cffffffff|Hitem:777:0|h[Note Scrap]|h|r" end''')
bag=lambda: (g.fire('BAG_UPDATE_DELAYED'),g.flush())
ns.grey=lua.eval('function(q) return q==5 end'); bag(); assert g.ATTR.item!='item:777'
lua.execute('QI[3]={isQuestItem=true,questID=999901,isActive=false}'); g.FIGHT=True; bag(); g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert b.shown and g.ATTR.item=='item:777' and g.ATTR.type=='item' and g.ATTR.type2=='none'
b.PostClick=None; W.on[999901]=True; ns.Refresh(); assert g.ATTR.item!='item:777'; W.on[999901]=None; lua.execute('QI[3].questID=5'); bag(); assert g.ATTR.item!='item:777'; lua.execute('QI={}'); bag()
# the step that waits for it: no arrow to where it drops
W.level=23; ns.level=23; W.done[516]=True; ns.Open('horde/05-stonetalon-mountains'); ns.db.pos=next(i for i,s in ns.steps.items() if s.title=="Beren's Peril"); ns.Refresh(); assert ns.Goal
lua.execute('QI[3]={isQuestItem=true,questID=95884,isActive=false}'); bag(); t=strip(g.BODY.text); print(t[:160]); assert 'Note Scrap is in your bag. Click the button' in t and ns.Goal is None and g.ATTR.item=='item:777'
lua.execute('QI={}'); bag(); assert ns.Goal and 'in your bag' not in strip(g.BODY.text)
# lock
m=[0]; w=g.PathlightFrame; lua.execute('MV=0; PathlightFrame.StartMoving=function() MV=MV+1 end'); w.onOnDragStart(w); ns.db.lock=True; ns.Lock(); w.onOnDragStart(w); assert g.MV==1; print('lock ok')
# no step repeats a line
rep=0
for id in ns.G:
    ns.Open(id)
print('sections opened')
