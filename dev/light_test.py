"""The one button and menu of all five addons."""
import re, lupa.lua51 as L, test
strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
ALL=('Pathlight','Professionlight','Lootlight','Talentlight','Encounterlight')
def go(addons=ALL,dbs='',pad=False):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(test.MOCK); g=lua.globals()
    lua.execute('''UISpecialFrames={} C_ClassTalents={} C_Traits={} C_Item={GetItemInfo=function() end,GetItemCount=function() return 0 end} GetInventoryItemLink=function() end function InCombatLockdown() return false end TooltipDataProcessor={AddTooltipPostCall=function() end} C_Container={GetContainerNumSlots=function() return 0 end}
    local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n,p,k) f.par=p f.GetName=function() return n end f.IsMouseOver=function(s) return s.over or false end f.UnregisterAllEvents=function(s) s.ev={} end return f end
    Minimap=CreateFrame("Frame","Minimap") Minimap.GetWidth=function() return 200 end Minimap.GetCenter=function() return 500,500 end Minimap.GetEffectiveScale=function() return 1 end Minimap.GetFrameLevel=function() return 1 end
    GameTooltip=CreateFrame("Frame","GameTooltip") CUR={500,600} function GetCursorPosition() return CUR[1],CUR[2] end function UnitName() return "S" end function GetRealmName() return "R" end function IsInInstance() return false end function GetInstanceInfo() return "x","none",0,"",0,0,false,0 end NSS={}''')
    lua.execute(dbs); g.W['class']='DRUID'; g.W.race='Tauren'; g.W.level=18
    for a in addons:
        lua.execute('NS={} NSS["%s"]=NS'%a)
        for f in re.findall(r'^(\w+)\.lua',open(f'{a}/{a}.toc').read(),re.M): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("%s",NS) end'%a)(open(f'{a}/{f}.lua',encoding='utf8').read(),'@'+a+f)
    if 'Pathlight' in addons: lua.execute('NS=NSS.Pathlight')
    else: lua.execute('C_Map.GetWorldPosFromMapPos=nil')
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g
def rows(lua): # name -> { label: button }
    lua.execute('''MENU={} for i=1,80 do local n,fill=debug.getupvalue(LightMenu.Toggle,i) if n=="fill" then for j=1,20 do local m,r=debug.getupvalue(fill,j) if m=="rows" then ROWS=r end end end end''')
    return {r.name.text:{r[i].text:r[i] for i in(1,2,3) if r[i].shown} for r in lua.globals().ROWS.values()}
lua,g=go(); b=g.LightMinimapButton; assert b and b.shown and g.ProfessionlightMinimapButton is None and g.EncounterlightMinimapButton is None
assert lua.eval('(function() local n=0 for _,f in ipairs(frames) do if rawget(f,"par")==Minimap and rawget(f,"onOnClick") then n=n+1 end end return n end)()')==1
b.onOnEnter(b); b.onOnClick(b); m=g.LightMenuFrame; assert m.shown; R=rows(lua); print({k:list(v) for k,v in R.items()}); assert list(R)==list(ALL)
def click(a,l):
    if not g.LightMenuFrame.shown: b.onOnClick(b)
    x=rows(lua)[a][l]; x.onOnClick(x); assert not g.LightMenuFrame.shown
click('Pathlight','Hide'); assert g.NSS.Pathlight.db.shown is False; click('Pathlight','Sections'); assert g.NSS.Pathlight.db.shown; click('Pathlight','Options')
click('Professionlight','Hide'); assert not g.NSS.Professionlight.db.shown; click('Professionlight','Options'); assert g.NSS.Professionlight.db.shown and g.ProfessionlightOptions.shown; click('Professionlight','Shopping'); assert g.ProfessionlightList.shown
click('Lootlight','My bags'); assert g.LootlightBags.shown; click('Lootlight','Options'); assert g.LootlightOptions.shown
click('Talentlight','Plan'); assert g.TalentlightWindow.shown; click('Encounterlight','Journal'); assert g.EncounterlightJournal.shown; click('Encounterlight','Options'); assert g.EncounterlightOptions.shown
# the button that loads the interface again
b.onOnClick(b); lua.execute('RELOADED=0 function ReloadUI() RELOADED=RELOADED+1 end C_UI=nil for _,f in ipairs(frames) do if rawget(f,"par")==LightMenuFrame and f.text=="Reload" then AGAIN=f end end'); g.AGAIN.onOnClick(g.AGAIN); assert g.RELOADED==1
g.AGAIN.onOnEnter(g.AGAIN); g.AGAIN.onOnLeave(g.AGAIN)
lua.execute('C_UI={Reload=function() RELOADED=RELOADED+10 end}'); g.AGAIN.onOnClick(g.AGAIN); assert g.RELOADED==11; b.onOnClick(b)
# what all of ours cost
lua.execute("""SAVE={C_AddOnProfiler,Enum and Enum.AddOnProfilerMetric,GetAddOnMemoryUsage,UpdateAddOnMemoryUsage} ASKED=0
Enum=Enum or {} Enum.AddOnProfilerMetric={RecentAverageTime=1} C_AddOnProfiler={IsEnabled=function() return ON end,GetAddOnMetric=function(n) assert(NSS[n],n) return 0.01 end,GetOverallMetric=function() return 0.5 end,GetApplicationMetric=function() return 10 end}
GetAddOnMemoryUsage=function(n) return 1024 end UpdateAddOnMemoryUsage=function() ASKED=ASKED+1 end ON=true""")
lua.execute("CLOCK=1000 function GetTime() return CLOCK end")
if g.LightMenuFrame.shown: b.onOnClick(b)
b.onOnClick(b); assert 'measuring' in m.cost.text and g.ASKED==0; m.onOnUpdate(m,1.1); assert 'measuring' in m.cost.text; g.CLOCK=1003; m.onOnUpdate(m,1.1); print(m.cost.text); assert m.cost.text=='All of ours: 0.5% CPU' and g.ASKED==0
lua.execute('LightMenu.Speak(true)'); print(m.cost.text); assert m.cost.text.startswith('Alla våra: 0.5% CPU'); lua.execute('LightMenu.Speak(false) for _,f in ipairs(frames) do if rawget(f,"par")==LightMenuFrame and f.onOnEnter and f.text~="Reload" then LINE=f f.onOnEnter(f) f.onOnLeave(f) f.onOnEnter(f) end end')
assert g.ASKED==1; g.ON=False; g.CLOCK=1010; m.onOnUpdate(m,1.1); assert m.cost.text==''; g.ON=True
# the window that stays
lua.execute('''for _,f in ipairs(frames) do if rawget(f,"par")==LightMenuFrame and f.text=="Debug" then DEB=f end end C_AddOns={GetNumAddOns=function() return 2 end,GetAddOnInfo=function(i) return i==1 and "Pathlight" or "Questie" end,IsAddOnLoaded=function() return true end} local p=C_AddOnProfiler.GetAddOnMetric C_AddOnProfiler.GetAddOnMetric=function(n) return n=="Questie" and 0.3 or p(n) end C_Map={GetBestMapForUnit=function() return 1421 end,GetPlayerMapPosition=function() return {GetXY=function() return .595,.774 end} end} function GetRealZoneText() return "Silverpine" end FPS=144 function GetFramerate() return FPS end'''); g.DEB.onOnClick(g.DEB); w=g.LightWatch; assert w.shown and not m.shown; g.CLOCK=1013; tk=lambda w:[w.onOnUpdate(w,.1) for _ in range(6)]; tk(w); print(w.lines[1][1].text,w.lines[1][2].text,w.lines[1][3].text,w.sum[3].text); print([[w.tail[i][k].text for k in(1,2,3)] for i in(1,2,3)]); assert w.tail[1][2].text=='3.0%' and w.tail[3][2].text=='144' and g.NSS.Pathlight.db.watch; exec('''
def fps(n,sec=1):
    g.FPS=n
    for _ in range(int(sec*2)): g.CLOCK+=.5; tk(w)
fps(144,5); assert 'Questie' in w.tail[2][1].text and w.tail[1][3].text=='3.0%'; fps(100); fps(144,4); print(w.tail[3][3].text,w.tail[4][1].text); assert w.tail[3][3].text=='lowest 100' and 'Silverpine 59.5, 77.4' in w.tail[4][1].text and len(list(w.drops.values()))==0
g.CV={'useMaxFPSBk':'1','maxFPSBk':'30'}; lua.execute('C_CVar=C_CVar or {} C_CVar.GetCVar=function(k) return CV[k] end'); g.CV=lua.table_from({'useMaxFPSBk':'1','maxFPSBk':'30'})
fps(70,.5); fps(45,.5); fps(32.4,20); fps(144,8); fps(70,.5); fps(45,.5); fps(30,20); fps(60,.5); fps(144,8); assert w.tail[3][3].text=='lowest 100' and len(list(w.drops.values()))==0   # tabbed out and back
fps(50); fps(144,5); g.CLOCK+=10; w.onOnUpdate(w,.3); fps(144,5); D=[[d[1],d[2]] for d in w.drops.values()]; print(D); assert w.tail[3][3].text=='lowest 50' and D[0][0].startswith('stood still 0.30') and D[1][0]=='50 FPS'
w.onOnEnter(w); w.onOnLeave(w)
''',globals()); assert w.lines[1][3].text=='0.1%' and w.sum[2].text=='0.5%' and len(list(w.lines.values()))==len(ALL)
lua.execute('C_AddOnProfiler.GetAddOnMetric=function(n) return n=="Lootlight" and 2 or 0 end'); fps(144); lua.execute('C_AddOnProfiler.GetAddOnMetric=function(n) return 0 end'); fps(144,5); assert w.sum[3].text=='17%',w.sum[3].text; lua.execute('C_AddOnProfiler.GetAddOnMetric=function(n) return n=="Lootlight" and 50 or 0 end'); fps(144,.5); fps(30,5); fps(144,5); lua.execute('C_AddOnProfiler.GetAddOnMetric=function(n) return 0 end'); tk(w); assert w.sum[2].text=='0%' and w.sum[3].text=='17%',w.sum[3].text
g.fire('GLOBAL_MOUSE_DOWN'); assert w.shown; g.LightMenu.Watch(); assert not w.shown and not g.NSS.Pathlight.db.watch
lua.execute('C_AddOnProfiler=nil'); b.onOnClick(b); g.CLOCK+=20; m.onOnUpdate(m,1.1); assert m.cost.text==''; b.onOnClick(b)
# a click elsewhere closes it, one on it does not
b.onOnClick(b); m.onOnShow(m); m.over=True; g.fire('GLOBAL_MOUSE_DOWN'); assert m.shown; m.over=False; g.fire('GLOBAL_MOUSE_DOWN'); assert not m.shown
# moving it is kept by all of them, and hiding it from any
b.onOnDragStart(b); b.onOnUpdate(b); b.onOnDragStop(b); assert all(g.NSS[a].db.miniAt==90 for a in ALL)
for a in ALL:
    n=g.NSS[a]; n.db.mini=False; n.ShareButton(); assert not b.shown and all(g.NSS[x].db.mini is False for x in ALL); n.db.mini=True; n.ShareButton(); assert b.shown
# one of them alone; the old place is kept; hidden stays hidden
for a in ALL: lua,g=go((a,)); assert g.LightMinimapButton.shown; g.LightMenu.Toggle(); assert list(rows(lua))==[a]
lua,g=go(dbs='ProfessionlightDB={angle=45,button=true}'); lua.execute('local p for i=1,9 do local n,v=debug.getupvalue(LightMenu.Place,i) if n=="put" then for j=1,9 do local m,k=debug.getupvalue(v,j) if m=="kept" then ANG=k("miniAt") or k("angle") end end end end'); assert g.ANG==45
lua,g=go(dbs='LootlightDB={mini=false}'); assert g.LightMinimapButton is None or not g.LightMinimapButton.shown
src=[open(a+'/Menu.lua').read() for a in ALL]; assert len(set(src))==1
print('light ok')
