"""Professionlight in a simulated client: every profession, every skill, both the words and the clicks."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
MOCK=test.MOCK+'''
SK={} C_SkillInfo={GetSkillLineInfoByID=function(i) return SK[i] and {rank=SK[i][1],maxRank=SK[i][2]} or nil end} RECIPE={} C_TradeSkillUI={GetRecipeInfo=function(s) if RECIPE[s]==nil then return nil end return {learned=RECIPE[s]} end}
PINS={} UiMapPoint={CreateFromCoordinates=function(m,x,y) return {m,x,y} end} C_Map.SetUserWaypoint=function(p) PINS[#PINS+1]=p end C_SuperTrack={SetSuperTrackedUserWaypoint=function() end}
ZN={[1411]="Durotar",[1412]="Mulgore",[1413]="The Barrens",[1420]="Tirisfal Glades",[1421]="Silverpine Forest",[1440]="Ashenvale",[1442]="Stonetalon Mountains",[1454]="Orgrimmar",[1456]="Thunder Bluff",[1458]="Undercity"} C_Map.GetMapInfo=function(m) return {name=ZN[m] or ("Map"..m)} end
IN=false function IsInInstance() return IN end SND=0 function PlaySound() SND=SND+1 end UP={} UIErrorsFrame={AddMessage=function(_,m) UP[#UP+1]=m end}
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.SetChecked=function(s,v) s.chk=v and true or false end f.GetChecked=function(s) return s.chk end f.shown=true f.IsShown=function(s) return s.shown end f.kind=t return f end'''
def mk(cls='DRUID',race='Tauren',lvl=16,sk={},at=(1,-1200,30)):
    global lua,g,W,ns
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); ns=lua.table(); g.NS=ns
    W=g.W; W['class']=cls; W.race=race; W.level=lvl; W.c,W.x,W.y=at
    for k,v in sk.items(): g.SK[k]=lua.table(*v)
    for f in ('Menu','Data','Core','UI'): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Professionlight",NS) end')(open(f'Professionlight/{f}.lua').read(),'@'+f)
    fire('PLAYER_LOGIN'); flush()
def fire(*a): lua.eval('function(e,...) for _,f in ipairs(frames) do if f.ev and f.ev[e] then f:onOnEvent(e,...) end end end')(*a)
def flush(): lua.execute('for i=1,5 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end')
def show(line):
    p=ns.Plan(line); o,goal,more=ns.Words(p); print('  %s %d/%d'%(p.name,p.rank,p.max)); [print('     ',strip(x)) for x in o.values()]; print('      -> pin:',goal and goal.name,'| hover:',[x for x in more.values()]); return p,[strip(x) for x in o.values()],goal
print('a druid, 16'); mk(sk={393:(119,150),165:(62,75),185:(1,75),129:(40,75)}); g.BAG[2318]=20; g.BAG[2320]=40
p,o,goal=show(393); assert 'You need: Skinning Knife' in o[0] and goal; g.BAG[7005]=1; p,o,goal=show(393); assert 'Skin beasts' in o[0]
p,o,goal=show(165); assert 'Journeyman' in o[0] and any('20/30 Light Leather' in x or '/24 Light Leather' in x or '20/' in x for x in o)
show(185); show(129)
t=[strip(b) for b in [f.text.text for f in g.frames.values() if lua.eval('function(f) return type(rawget(f,"text"))=="table" end')(f)] if b]; assert len(t)==5
print(list(g.UP.values())); assert any('Journeyman' in x for x in g.UP.values()) and g.SND>=1
n=len(g.UP); fire('SKILL_LINES_CHANGED'); flush(); assert len(g.UP)==n # said once
b=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"goal")~=nil end')(f)); b.onOnClick(b); assert len(g.PINS)==1; print('  ',W.said)
ns.ToggleList(); lst=g.ProfessionlightList; print(strip(lst.text.text)); ns.ToggleOptions(); assert not lst.shown and g.ProfessionlightOptions.shown; ns.ToggleOptions()
g.IN=True; ns.Refresh(); assert not g.ProfessionlightFrame.shown; g.IN=False; ns.Refresh(); assert g.ProfessionlightFrame.shown
g.SlashCmdList.PROFESSIONLIGHT(); assert not g.ProfessionlightFrame.shown; g.Professionlight_OnCompartment(); assert g.ProfessionlightFrame.shown
print('at the limit'); mk(sk={393:(150,150),165:(75,75)},lvl=16); show(393); p,o,_=show(165)
mk(sk={165:(150,150)},lvl=16); p,o,goal=show(165); assert 'from level 20' in o[0] and goal is None
mk(sk={}); assert any('No professions' in str(f.title.text) for f in g.frames.values() if lua.eval('function(f) return type(rawget(f,"title"))=="table" end')(f))
g.RECIPE[3816]=False; g.SK[165]=lua.table(31,75); p,o,goal=show(165); assert any('Learn it first' in x for x in o)
print('tailoring with bolts to make'); mk('MAGE','Undead',35,{197:(180,225)},(0,1600,240)); show(197); g.BAG[4306]=500; show(197)
print('camping'); mk(sk={393:(119,150),165:(62,75),185:(95,150),129:(10,75)}); g.BAG[2318]=4; g.RECIPE[1229432]=False
def camp(): o,goal,more=ns.CampWords(ns.Camping()); print(*['     '+strip(x) for x in o.values()],'      hover: '+' | '.join(more.values()),sep='\n'); return ' / '.join(strip(x) for x in o.values()),goal
s,goal=camp(); assert 'Flint' in s and 'Camp Chair' in s and 'Camp Tent' in s and 'Learn it first' in s and goal and 'Lord Serpentis' in s and 'First Aid Kit' not in s
g.BAG[4471]=1; g.BAG[279981]=5; g.SK[393]=lua.table(150,150); s,_=camp(); assert 'kits in your bags: 5' in s and 'Lady Anacondra' in s and 'Flint' not in s
g.BAG[273098]=1; s,_=camp(); assert 'blueprint is in your bags' in s
fire('CHAT_MSG_SYSTEM','You have learned how to create a new item: Field Guide.'); g.BAG[273098]=0; s,_=camp(); assert '0/3 Medium Leather' in s and 'Anacondra' not in s
mk(sk={393:(119,150)}); assert ns.Camping() is None
mk(sk={i:(300,300) for i in ns.Order.values()}); s,_=camp(); assert 'Journeyman Campfire Kit' in s and 'nil' not in s
print('as on his screen'); lua=None
print('minimap button'); ORIG=MOCK; MOCK+='''
GameTooltip=CreateFrame("Frame","GameTooltip") Minimap=CreateFrame("Frame","Minimap") Minimap.GetWidth=function() return 200 end Minimap.GetCenter=function() return 500,500 end Minimap.GetEffectiveScale=function() return 2 end CX,CY=1000,1400 function GetCursorPosition() return CX,CY end'''
mk(sk={393:(119,150)}); assert g.LightMinimapButton.shown
MOCK=ORIG; mk(sk={393:(119,150),165:(61,75),185:(44,75),129:(79,150),356:(38,75)}); g.BAG[4470]=1; g.BAG[2318]=29; g.BAG[4471]=1; s,_=camp()
assert '1/1 Simple Wood' in s and '0/2 Simple Wood' in s and '0/3 Linen Bandage  make from Linen Cloth' in s
print('quests'); mk(lvl=17,sk={165:(61,75),393:(120,150),185:(44,75)}); W.on[96875]=True
def qs(l): o,goal,more=ns.QuestWords(l,lua.table(),None,lua.table()); r=[strip(x) for x in o.values()]+['hover: '+strip(x) for x in more.values()]; print('  ',l,r,goal and goal.name); return r
r=qs(165); assert 'Beasts of Thunder Ridge  in your quest log\n    Reward: recipe: Light Leather Reagent Bag' in r[0] and 'Hides for the Forsaken' in r[1] and len(r)==2
W.on[96875]=None; W.done[96875]=True; assert not any('Thunder Ridge' in x for x in qs(165))
W.level=45; r=qs(165); assert any('Wild Leather Armor' in x for x in r) and not any('Wild Leather Shoulders' in x for x in r); W.done[2854]=True; assert any('Wild Leather Shoulders' in x for x in qs(165))
ns.db.quests=False; assert not qs(165)
print('pins'); lua.execute('C_Map.SetUserWaypoint=function(p) PIN={uiMapID=p[1],position={x=p[2],y=p[3]}} end C_Map.GetUserWaypoint=function() return PIN end C_Map.ClearUserWaypoint=function() PIN=nil end')
p,o,goal=show(165); assert goal, 'the thread seller'
b=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"goal")~=nil end')(f)); b.onOnClick(b,'LeftButton'); assert g.PIN; b.onOnClick(b,'LeftButton'); assert g.PIN is None
b.onOnClick(b,'LeftButton'); b.onOnClick(b,'RightButton'); assert g.PIN is None; print('  ',W.said)
print('walk through all'); bad=[]; import time
for cls,race,lvl in (('DRUID','Tauren',16),('MAGE','Undead',30),('SHAMAN','Troll',60),('WARRIOR','Orc',5),('HUNTER','Skyborne',45)):
    mk(cls,race,lvl)
    for line in ns.Order.values():
        for cap in (75,150,225,300):
            for r in range(max(1,cap-75),cap+1):
                g.SK[line]=lua.table(r,cap); p=ns.Plan(line); o,goal,more=ns.Words(p); o=[strip(x) for x in o.values()]
                if not o: bad.append((ns.Name[line],r,cap,'nothing'))
                for x in o+list(more.values()):
                    if 'nil' in x or re.search(r'recipe \d|item \d',x): bad.append((ns.Name[line],r,cap,x))
                a,m=ns.Shopping(line)
        g.SK[line]=None
print('odd:',bad[:12],len(bad)); assert not bad
mk(sk={393:(119,150),165:(62,75),185:(1,75),129:(40,75),356:(1,75)}); lua.execute('local t=os.clock() for i=1,200 do NS.Refresh() end MS=(os.clock()-t)/200*1000 collectgarbage() KB=collectgarbage("count")'); print('a look %.2f ms, memory with the pretend game %d KB'%(g.MS,g.KB))
v=re.search(r'Version: (\S+)',open('Professionlight/Professionlight.toc').read())[1]; assert ns.VERSION==v and v in open('Professionlight/README.txt').read()
print('prof ok')

# the screenshot: only the fish is missing, and it has a place; a click without one says nothing
mk(sk={393:(147,225),165:(82,150),185:(58,150),129:(116,150),356:(38,75)}); g.BAG[4470]=2; g.BAG[2318]=3; g.BAG[4471]=1; g.BAG[3371]=1; g.BAG[279981]=1; g.BAG[279978]=1; s,goal=camp()
assert 'You can make Camp Chair' in s and 'Make Fish Bowl' in s and 'Lake' in s and goal and 'Lake' in goal.name,(s,goal and goal.name)
n=g.W.said; ns.Go(None); assert g.W.said==n
print('camp place ok')

# ten kodo meat and the recipe: cook those first, and fewer stews after
mk(sk={185:(58,150)}); g.BAG[5467]=10; g.BAG[2678]=5; g.BAG[5469]=3
pw=lambda: [strip(x) for x in ns.Words(ns.Plan(185))[0].values()]
g.RECIPE[6414]=False; a=pw(); print(a); assert not any('Kodo' in x for x in a) and any('47 Strider Stew' in x for x in a)
g.RECIPE[6414]=True; a=pw(); print(a); assert 'Cook first: 10 Roasted Kodo Meat  to about 68' in a[0] and '5/10 Mild Spices' in a[1] and any('Make about 36 Strider Stew' in x for x in a)
g.BAG[2678]=10; a=pw(); assert not any('Spices' in x for x in a)
g.BAG[5467]=0; a=pw(); assert not any('Cook first' in x for x in a)
print('larder ok')

# beside the profession window
mk(sk={185:(58,150)}); lua.execute("""
local win=ProfessionlightFrame
win.SetPoint=function(s,...) s.at={...} end win.ClearAllPoints=function(s) s.at=nil end win.GetEffectiveScale=function() return 1 end
win.GetLeft=function() return 111 end win.GetTop=function() return 222 end
win.StartMoving=function(s) s.moved=true end
UIParent.GetWidth=function() return 1920 end UIParent.GetEffectiveScale=function() return 1 end
local function put(l,r,t,b) local f=CreateFrame("Frame") f.GetLeft=function() return l end f.GetRight=function() return r end f.GetTop=function() return t end f.GetBottom=function() return b end
 f.GetEffectiveScale=function() return 1 end f.IsVisible=function(s) return s.shown end f.IsForbidden=function() return false end return f end
PF=put(420,1090,970,370) PF.shown=false
TAB=put(1092,1142,900,850) FAR=put(1092,1500,900,850) LOW=put(1092,1142,200,150)
ALL={PF,TAB,FAR,LOW} EnumerateFrames=function(f) if not f then return ALL[1] end for i,v in ipairs(ALL) do if v==f then return ALL[i+1] end end end
""")
lua.execute("""local mk=CreateFrame CreateFrame=function(t,n,...) local f=mk(t,n,...) if n=="ProfessionlightTab" then f.SetPoint=function(s,...) s.at={...} end f.SetSize=function(s,x,y) s.size=x s.tall=y end end return f end""")
def pf(on): g.PF.shown=on; (g.PF.onOnShow if on else g.PF.onOnHide)(g.PF); flush()
beside=lambda: lua.eval('ProfessionlightFrame.at[2]==PF')
win=g.ProfessionlightFrame; ns.db.at=lua.table(60,700); ns.Place(); assert win.at[4]==60 and not g.ProfessionlightTab
ns.Toggle(True); assert not win.shown
fire('TRADE_SKILL_SHOW'); g.ProfessionsFrame=g.PF; g.PF.shown=True; flush(); T=g.ProfessionlightTab
assert T.shown and T.size==50 and T.at[4]==2 and T.at[5]==-122 and not win.shown and not T.dressed and T.icon,(T.size,list(T.at.values())) # under the lowest tab; the window waits
click=lambda: T.onOnClick(T)
click(); assert win.shown and beside() and win.at[3]=='TOPRIGHT' and win.at[4]==58+2,list(win.at.values())
win.onOnDragStart(win); assert not win.moved; win.onOnDragStop(win); assert ns.db.at[1]==60
pf(False); assert not win.shown and not T.shown
pf(True); assert win.shown and beside()          # it remembers
click(); assert not win.shown; pf(False); pf(True); assert not win.shown and T.shown
click(); ns.Toggle(); assert not win.shown and not ns.db.open # Hide is the same
pf(False); ns.Toggle(True); assert win.shown and win.at[4]==60
pf(True); assert win.shown and win.at[4]==60     # out already: stays where it is until the button is pressed
click(); assert beside(); lua.execute('OLD=ProfessionlightFrame.GetLeft ProfessionlightFrame.GetLeft=function() end'); ns.Place(); assert win.at[4]==60 and win.shown; lua.execute('ProfessionlightFrame.GetLeft=OLD')
ns.db.beside=False; ns.Place(); assert win.at[4]==60 and not T.shown
ns.db.beside=True; g.TAB.shown=False; ns.Place(); assert T.shown and T.size==50 and T.at[5]==-122 and win.at[4]==58+2 # where it was the last time
lua.execute('PF.GetLeft=function() return 1200 end PF.GetRight=function() return 1870 end'); ns.Place(); assert win.at[1]=='TOPRIGHT' and win.at[3]=='TOPLEFT'
# two tabs with looks: ours takes the same step down, their frame, their cut corners and their glow
lua.execute('''local function reg(kind,l,t,w,h,atlas,file) local r={shown=true,GetObjectType=function() return kind end,GetLeft=function() return l end,GetTop=function() return t end,GetWidth=function() return w end,GetHeight=function() return h end,GetAtlas=function() return atlas end,GetTexture=function() return file end,GetTexCoord=function() return 0,1 end} return r end
MADE={} local T=ProfessionlightTab for _,k in ipairs({"CreateTexture","CreateMaskTexture"}) do T[k]=function(s,n,layer) local t={layer=k=="CreateMaskTexture" and "MASK" or layer,shown=true} for _,m in ipairs({"SetTexCoord","SetPoint","SetSize","SetAlpha","ClearAllPoints","AddMaskTexture"}) do t[m]=function(s,...) s["_"..m]={...} end end t.SetAtlas=function(s,a) s.atlas=a end t.SetTexture=function(s,a) s.file=a end t.SetShown=function(s,v) s.shown=v end MADE[#MADE+1]=t return t end end
T.GetEffectiveScale=function() return 1 end T.icon.SetSize=function(s,...) s._SetSize={...} end T.icon.SetPoint=function(s,...) s._at={...} end T.icon.AddMaskTexture=function(s,m) s.mask=m end
T.tries=0 PF.GetLeft=function() return 420 end PF.GetRight=function() return 1090 end TAB.shown=true
TAB2={shown=true} for k,v in pairs(TAB) do TAB2[k]=v end setmetatable(TAB2,getmetatable(TAB)) TAB2.GetTop=function() return 843 end TAB2.GetBottom=function() return 793 end ALL[#ALL+1]=TAB2
TAB2.Icon=reg("Texture",1096,839,42,42,nil,"cook") TAB2.GetRegions=function() return reg("Texture",1092,843,50,50,"questlog-tab-side"),TAB2.Icon,reg("MaskTexture",1096,839,42,42,"mask"),reg("Texture",1092,843,48,50,"QuestLog-Tab-side-Glow-hover"),reg("Texture",1092,843,48,50,"QuestLog-Tab-side-Glow-select") end''')
ns.db.open=False; ns.Place(); M=[(m.layer,m.atlas,m.shown) for m in g.MADE.values()]; print(M,T.at[5])
assert T.dressed and T.at[5]==-184 and M==[('BACKGROUND','questlog-tab-side',True),('MASK','mask',True),('OVERLAY','QuestLog-Tab-side-Glow-select',False),('HIGHLIGHT','QuestLog-Tab-side-Glow-select',True)] and T.icon.mask and list(T.icon._at.values())==['TOPLEFT',4,-4]
click(); assert T.glow.shown and win.shown and len(g.MADE)==4
g.PF.shown=False; g.PF.onOnHide(g.PF); g.PF.shown=True; g.PF.onOnShow(g.PF); flush(); assert win.shown and beside() # to another profession
ns.ToggleOptions()
print('beside ok')
# a frame that will not be asked, as after a fight, does not end the search; and without any tab the button stays where it was
g.PF.GetHeight=lua.eval('function() return 600 end'); g.PF.shown=True; ns.Place(); y=T.at[5]; lua.execute('BAD=setmetatable({IsForbidden=function() return false end,IsVisible=function() error("secret") end},{__index=PF}) table.insert(ALL,1,BAD)')
ns.Place(); print('with a secret frame:',T.at[5],y); assert T.at[5]==y
lua.execute('KEEP=ALL ALL={PF}'); ns.Place(); assert T.at[5]==y, T.at[5]
T.last=None; ns.Place(); print('no tab ever seen:',T.at[5]); assert T.at[5]<-300; lua.execute('ALL=KEEP'); ns.Place(); assert T.at[5]==y
print('tab ok')
# the window as the game builds it: its tabs by name. Ours hangs on the lowest one that shows
lua.execute("""GT=function(on) local f=CreateFrame("Frame") f.shown=on f.GetLeft=function() end f.IsShown=function(s) return s.shown end f.GetWidth=function() return 50 end f.GetHeight=function() return 48 end return f end
PF.ProfessionsOverviewTab=GT(true) PF.rightProfessionTabs={GT(true),GT(true),GT(false)} KEEP=ALL ALL={PF}""")
on=lambda i: lua.eval('ProfessionlightTab.at[2]==PF.rightProfessionTabs[%d]'%i)
ns.Place(); assert on(2) and T.at[3]=='BOTTOMLEFT' and T.at[5]==-2 and T.tall==48 and T.shown
g.PF.rightProfessionTabs[3].shown=True; ns.Place(); assert on(3)
# straight to the overview after a login: no word from the game but that the window is built
g.PF.shown=False; g.PF.onOnHide(g.PF); flush(); assert not T.shown; lua.execute('for i=1,90 do local n,v=debug.getupvalue(NS.Built,i) if n=="hook" then for j=1,9 do local m,h=debug.getupvalue(v,j) if m=="hooked" then for k in pairs(h) do h[k]=nil end end end end end PF.onOnShow=nil')
fire('ADDON_LOADED','Blizzard_Professions'); flush(); assert not T.shown; g.PF.shown=True; g.PF.onOnShow(g.PF); flush(); assert T.shown
print('own tabs ok')
# only the profession that is open; the overview shows them all
lua.execute('SK[165]={82,150} SK[393]={152,225} SK[185]={71,150} SK[129]={116,150} SK[356]={38,75}'); g.ProfessionsFrame=g.PF; ns.db.open=True; g.PF.BookPage=lua.table(IsShown=lua.eval('function(s) return s.on end'),on=True); ns.Place(); ns.Refresh()
HEADS=lua.eval("""function() local o,bl={} for i=1,40 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="blocks" then bl=v end end for _,b in ipairs(bl) do if b.shown then o[#o+1]=b.name end end return table.concat(o,",") end""")
heads=lambda: HEADS().split(',')
every=heads(); print('overview:',every); assert len(every)>2 and 'Camping' in every
g.PF.BookPage.on=False
for line in list(ns.Order.values()):
    if ns.Name[line] not in every: continue
    g.PF.selectedSkillLine=line; ns.Refresh(); h=heads(); print(ns.Name[line],'->',h); assert h[0]==ns.Name[line] and set(h)<={ns.Name[line],'Camping'}
ns.db.only=False; ns.Refresh(); assert heads()==every; ns.db.only=True
g.PF.selectedSkillLine=None; ns.Refresh(); assert heads()==every
g.PF.selectedSkillLine=185; g.PF.shown=False; ns.db.shown=True; ns.Place(); ns.Refresh(); assert heads()==every # not beside it: all of them, as always
print('only ok')
g.PF.shown=True; ns.db.open=True; g.PF.selectedSkillLine=165; g.PF.BookPage.on=False; ns.Place(); ns.Refresh()
LN=lua.eval("""function() local ls,u for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="lines" then ls=v elseif n=="used" then u=v end end LS=ls local o={} for i=1,u do local r=ls[i] o[i]=(r.map.shown and "[map]" or "").. (r.arrow.shown and "[arrow]" or "").." "..r.text.text..(r.side.text~="" and " <"..r.side.text..">" or "") end return table.concat(o,"\\n") end""")
lua.execute('PathlightTo=function(p) ASKED=p return true end C_Map=C_Map or {} OPENED=nil C_Map.OpenWorldMap=function(m) OPENED=m end')
def show(line): g.PF.selectedSkillLine=line; ns.Refresh(); t=strip(LN()); print('=====',ns.Name[line]); print(t); return t
t=show(165); assert t.index('Make now')<t.index('Materials')<t.index('Recipes to get') and '[map][arrow] taught by' in t
i=next(i for i,l in enumerate(t.split('\n')) if 'taught by' in l)+1; row=g.LS[i]
row.arrow.onOnClick(row.arrow); assert g.ASKED.name in t and g.ASKED.npc and g.ASKED.map; row.map.onOnClick(row.map); assert g.OPENED==g.ASKED.map
for l in (393,185,129,356): show(l)
ns.db.go=False; assert '[map]' not in show(165); ns.db.go=True
g.PF.BookPage.on=True; ns.Refresh(); assert not g.LS[1].shown # the overview: short, as before
print('parts ok')
