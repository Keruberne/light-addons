import test
from test import *
# a window that really has a place: screen 1920 x 1080, anchors RIGHT and TOPLEFT
test.MOCK+='''
local mk=CreateFrame
function CreateFrame(k,n,...) local f=mk(k,n,...) if n=="PathlightFrame" or n=="PathlightWindow" or not WIN then WIN=f
 f.h,f.w,f.sc=120,300,1
 f.SetSize=function(s,w,h) s.w,s.h=w,h end f.SetHeight=function(s,h) s.h=h end f.GetScale=function(s) return s.sc end f.SetScale=function(s,v) s.sc=v end
 f.ClearAllPoints=function(s) s.pt=nil end f.SetPoint=function(s,p,r,rp,x,y) s.pt={p,rp,x,y} end f.GetPoint=function(s) return s.pt[1],UIParent,s.pt[2],s.pt[3],s.pt[4] end
 f.GetTop=function(s) local p=s.pt if p[1]=="TOPLEFT" then return p[4] end return 540/s.sc+p[4]+s.h/2 end
 f.GetLeft=function(s) local p=s.pt if p[1]=="TOPLEFT" then return p[3] end return 1920/s.sc+p[3]-s.w end
 end
 local fs=f.CreateFontString f.CreateFontString=function(...) local t=fs(...) t.GetStringHeight=function(o) return 12*math.ceil(#(o.text or '')/45) end return t end
 return f end'''
lua,g,W,ns=start('DRUID','Tauren',10)
T=lambda:(round(g.WIN.GetLeft(g.WIN)*g.WIN.sc,2),round(g.WIN.GetTop(g.WIN)*g.WIN.sc,2),g.WIN.h)
hs=set(); a=T(); print('start',a,list(g.WIN.pt.values()))
for i in range(25): ns.Skip(); b=T(); hs.add(b[2]); assert b[:2]==a[:2],(a,b)
assert len(hs)>5; print('25 steps: heights',len(hs),'corner still',b[:2])
ns.db.winScale=1.3; ns.Rescale(); c=T(); assert abs(c[0]-a[0])<.1 and abs(c[1]-a[1])<.1; print('130%',c[:2])
ns.db.winScale=1; ns.Rescale()
# dragged: the game gives it some other anchor, and that must not stay
lua.execute('WIN.pt={"RIGHT","RIGHT",-100,30}'); d=T(); lua.execute('WIN.onOnDragStop(WIN)'); assert g.WIN.pt[1]=='TOPLEFT' and T()==d
ns.Skip(); assert T()[:2]==d[:2]; print('after a drag',d[:2])
ns.ResetPlaces(); assert g.WIN.pt[1]=='TOPLEFT'; print('hold ok, saved',list(ns.db.winAt.values()))
# a quest timer, placed as on his screen: the timer box and the game's own list below it
lua.execute('''local function at(l,r,t,b) return {s=true,IsShown=function(s) return s.s end,IsVisible=function(s) return s.s end,GetLeft=function() return l end,GetRight=function() return r end,GetTop=function() return t end,GetBottom=function() return b end,GetEffectiveScale=function() return 1 end} end
WIN.GetWidth=function(s) return s.w end WIN.GetHeight=function(s) return s.h end WIN.GetEffectiveScale=function(s) return s.sc end
QuestTimerFrame=at(1612,1760,798,735) ObjectiveTrackerFrame={Header=at(1550,1820,800,773)} NOTIMER=ObjectiveTrackerFrame.Header LATER=at(1550,1820,724,692) QuestTimerFrame.s=false''')
ns.db.winAt=lua.table('TOPLEFT','BOTTOMLEFT',1518,763); lua.execute('WIN.pt={"TOPLEFT","BOTTOMLEFT",1518,763}'); ns.Dodge(); assert T()[:2]==(1518,763)
lua.execute('QuestTimerFrame.s=true ObjectiveTrackerFrame.Header=LATER'); ns.Refresh(); print('timer runs:',T()[:2]); assert T()[1]==688 and list(ns.db.winAt.values())[3]==763
ns.Refresh(); assert T()[1]==688
lua.execute('QuestTimerFrame.s=false ObjectiveTrackerFrame.Header=NOTIMER'); ns.Refresh(); print('timer gone:',T()[:2]); assert T()[1]==763
lua.execute('QuestTimerFrame.s=true ObjectiveTrackerFrame.Header=LATER'); ns.db.winAt=lua.table('TOPLEFT','BOTTOMLEFT',200,763); lua.execute('WIN.pt={"TOPLEFT","BOTTOMLEFT",200,763}'); ns.Refresh(); assert T()[:2]==(200,763); print('elsewhere it stays')
lua.execute('QuestTimerFrame=nil GetQuestTimers=function() return 2600 end'); ns.db.winAt=lua.table('TOPLEFT','BOTTOMLEFT',1518,713); ns.Refresh(); assert T()[1]==688; print('timer ok')
