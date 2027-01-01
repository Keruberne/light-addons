from test import *
lua,g,W,ns=new('DRUID','Tauren',13)
lua.execute('''PIN=nil TRACK=false SETS=0 SQ=99 ALPHA=0
 UiMapPoint={CreateFromCoordinates=function(m,x,y,z) ZZ=z return {uiMapID=m,position={x=x,y=y,GetXY=function(s) return s.x,s.y end}} end}
 C_Map.SetUserWaypoint=function(p) PIN=p SETS=SETS+1 TRACK=false end C_Map.GetUserWaypoint=function() return PIN end C_Map.ClearUserWaypoint=function() PIN=nil TRACK=false end C_Map.CanSetUserWaypointOnMap=function() return true end
 C_SuperTrack={GetSuperTrackedQuestID=function() return SQ end,SetSuperTrackedQuestID=function(q) SQ=q end,SetSuperTrackedUserWaypoint=function(b) TRACK=b SQ=0 end}
 Enum=Enum or {} Enum.NavigationState={Invalid=1} SuperTrackedFrame={SetTargetAlphaForState=function(s,st,a) ALPHA=a end,DistanceText={SetText=function(s,t) s.t=t end},UpdateDistanceText=function(s) if s.distance~=DIST then s.DistanceText:SetText(DIST.." yds") end s.distance=DIST end}
 function hooksecurefunc(t,k,f) if type(t)~="table" then return end local o=t[k] t[k]=function(...) o(...) f(...) end end
 INST=false function IsInInstance() return INST end C_QuestLog.IsOnQuest=function(q) return q==99 or W.on[q] or false end''')
def at(x,y): F=lua.eval('NS.F[1413]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100
def step(): ns.Refresh(); lua.execute('for i=1,30 do if PathlightArrow.shown then PathlightArrow.onOnUpdate(PathlightArrow,0.1) end end')
p=lambda:g.PIN and (g.PIN.uiMapID,round(g.PIN.position.x*100,1),round(g.PIN.position.y*100,1))
at(52,31); g.fire('PLAYER_LOGIN'); g.flush(); ns.db.hearth=False; ns.db.fly=False; ns.db.paths=False
ns.Open('horde/02-the-barrens'); g.flush(); step(); print('off:',p()); assert p() is None
ns.db.beacon=True; step(); r=ns.rows[1].goal; print('on:',p(),'for',[x.goal.who for x in ns.rows.values()][:1],'tracked',g.TRACK,'alpha',g.ALPHA); assert p() and g.TRACK and g.ALPHA==1
n=g.SETS; step(); step(); assert g.SETS==n                     # not set over and over
lua.execute('PIN=nil'); step(); assert p() is None             # the player took it away
ns.db.beacon=False; step(); g.SQ=99; ns.db.beacon=True; step(); assert p()
ns.db.beacon=False; step(); assert p() is None and g.ALPHA==0 and g.SQ==99; ns.db.beacon=True; step()
g.INST=True; ns.Refresh(); assert p() is None; g.INST=False; step(); assert p()
lua.execute('PIN=UiMapPoint.CreateFromCoordinates(1411,.5,.5)'); mine=p(); ns.db.beacon=False; step(); assert p()==mine; ns.db.beacon=True; step(); assert p()==mine; print('own pin left alone:',mine)
lua.execute('PIN=nil'); step(); assert p()
# after a reload it is still known as ours
ns.BeaconStart(); ns.db.beacon=False; step(); assert p() is None
ns.db.beacon=True; w=ns.Points(ns.rows[1].goal)
def away(m): W.x=w[1]+m/.9144; W.y=w[2]; step(); return p() is not None
r=[(m,away(m)) for m in (300,100,55,48,55,59,65,55,45,2)]; print(r); assert [b for _,b in r]==[False,False,False,True,True,True,False,False,True,True]
assert g.ZZ; print("height",g.ZZ)
def says(d): g.DIST=d; lua.execute('SuperTrackedFrame:UpdateDistanceText()'); return g.SuperTrackedFrame.DistanceText.t
assert p(); x=[says(50),says(50),says(5)]; ns.db.beacon=False; step(); x.append(says(20)); print(x); assert x==['45 m','45 m','4 m','20 yds']
# a reload right beside him: everything of ours starts anew, the game's pin is still there but dark and not followed
ns.db.beacon=True; away(300); away(20); saved=g.PIN; here=(W.x,W.y); assert saved and ns.db.beaconAt
lua2,g2,W2,ns2=lua,g,W,ns
src=open('Pathlight/Beacon.lua',encoding='utf8').read(); g.ALPHA=0; g.TRACK=False
lua.execute('function AGAIN(src) assert(loadstring(src,"Beacon"))("Pathlight",NS) end'); g.AGAIN(src); ns.BeaconStart(); step()
print('after a reload: lit',g.ALPHA,'followed',g.TRACK); assert p() and g.ALPHA==1 and g.TRACK
g.TRACK=False; step(); step(); assert not g.TRACK # only once: what the player follows afterwards is his choice
print("beacon ok")
