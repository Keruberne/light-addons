"""The addon starts whatever is left from before, and whatever the game answers."""
from test import *
BASE='''UiMapPoint={CreateFromCoordinates=function(m,x,y) return {uiMapID=m,position={x=x,y=y}} end} C_Map.SetUserWaypoint=function(p) PIN=p end C_Map.ClearUserWaypoint=function() PIN=nil end C_Map.GetUserWaypoint=function() return PIN end C_Map.CanSetUserWaypointOnMap=function() return true end
C_SuperTrack={GetSuperTrackedQuestID=function() return 0 end,SetSuperTrackedQuestID=function() end,SetSuperTrackedUserWaypoint=function() end}
PathlightDB={beaconAt={1450,.5,.5},beacon=true} '''
for name,code,works in (('plain position','PIN={uiMapID=1450,position={x=.5,y=.5}}',1),('no position','PIN={uiMapID=1450}',1),('someone else\'s pin','PIN={uiMapID=1411,position={x=.1,y=.5}}',0),
  ('text answers','PIN={uiMapID="a",position={x="b",y={}}}',0),('refuses','C_Map.GetUserWaypoint=function() error("blocked") end',1),('set refuses','C_Map.SetUserWaypoint=function() error("blocked") end',0),
  ('can-set refuses','C_Map.CanSetUserWaypointOnMap=function() error("blocked") end',0),('no pins at all','C_Map.GetUserWaypoint=nil',0),('no point maker','UiMapPoint=nil',0),('odd point','UiMapPoint={CreateFromCoordinates=function() error("x") end}',0),('odd save','PathlightDB.beaconAt={}',0),('odd save 2','PathlightDB.beaconAt=true',0)):
    lua,g,W,ns=new('DRUID','Tauren',16); lua.execute(BASE+code)
    g.fire('PLAYER_LOGIN'); g.flush(); assert ns.steps,name
    ns.db.hearth=False; ns.Refresh(); lua.execute('for i=1,30 do if PathlightArrow.shown then PathlightArrow.onOnUpdate(PathlightArrow,.1) end end'); assert g.PathlightArrow.shown,name
    print('%-20s started, pin set: %s'%(name,bool(g.PIN)))
for bad in('NS.Lock','NS.Load'):
    lua,g,W,ns=new('DRUID','Tauren',16); lua.execute('PathlightDB={scanned=true} SAID={} local p=print print=function(...) SAID[#SAID+1]=table.concat({...}," ") end '+bad+'=function() error("some reason") end')
    g.fire('PLAYER_LOGIN'); g.flush(); g.SlashCmdList.PATHLIGHT(''); print(list(g.SAID.values())); assert len(g.SAID)==2 and all('some reason' in x for x in g.SAID.values())
print('start ok')
