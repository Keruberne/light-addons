from test import *
import re
def mk(db=None):
    lua,g,W,ns=start('WARLOCK','Orc',21,db)
    lua.execute('function CLICK(t) for _,f in ipairs(frames) do local h=f.onOnClick if h and (f.text==t or f.lab==t) then h(f) return true end end error("no "..t) end')
    return lua,g,W,ns
import test
# let a check's label be found through its font string
test.MOCK=test.MOCK.replace('if m=="CreateTexture" or m=="CreateFontString" then return function() return obj() end end','if m=="CreateTexture" then return function() return obj() end end if m=="CreateFontString" then return function(p) local o=obj() local st=o.SetText o.SetText=function(s,v) s.text=v; if p.onOnClick==nil then p.lab=v end end return o end end')
lua,g,W,ns=mk(); db=ns.db
g.SlashCmdList.PATHLIGHT('options'); assert g.PathlightOptions.shown
for lab,key in [('Accept quests on my path','take'),('Hand in finished quests','hand'),('Include group quests','groups'),('Put dungeon quests on the levelling path','dungeons'),('Grey quests that open dungeon quests','prequests'),('Arrow','arrow'),("Remind me to make the route's inns my home",'setHome'),('Entrances to caves and mines on the main map','caves'),('Hunt spread-out animals on the way to other work','roam'),('Point the arrow to my corpse when I die','corpse'),('Use flights, zeppelins and boats when they are quicker','fly'),('Pins on the main map','map'),('Pin on the flight map where to fly','flyPin'),('Take that flight for me','autoFly'),('Button that targets them','npcButton'),('Symbol over their nameplate','npcPlate'),('Suggest the Hearthstone when it saves a long way','hearth'),('Pick up new flight paths I pass close by','paths'),('Tips under each step','tips'),('Lock the window, arrow and item button in place','lock'),('Button for quest items to use','item')]:
    a=db[key]; g.CLICK(lab); assert db[key]!=a,lab; g.CLICK(lab); assert db[key]==a
lua.execute('B={} for _,f in ipairs(frames) do if f.text=="+" or f.text=="-" then B[#B+1]=f end end'); B=list(g.B.values()); assert len(B)==8
for i,k,hi,lo in [(0,'low',9,0),(2,'winScale',1.6,.6),(4,'arrowScale',2,.5),(6,'itemScale',2,.5)]:
    for _ in range(30): B[i+1].onOnClick()
    assert abs(db[k]-hi)<1e-9,(k,db[k])
    for _ in range(30): B[i].onOnClick()
    assert abs(db[k]-lo)<1e-9,(k,db[k])
g.CLICK('Reset positions'); g.CLICK('List my quests in chat'); g.PathlightOptions.Hide(g.PathlightOptions); assert not g.PathlightOptions.shown
g.CLICK('Options'); assert g.PathlightOptions.shown; g.CLICK('Sections'); assert not g.PathlightOptions.shown; g.CLICK('Options'); assert not g.PathlightMenu.shown
g.Pathlight_OnCompartment(); assert not db.shown; g.SlashCmdList.PATHLIGHT(''); assert db.shown
_,_,_,ns=mk({'auto':False,'id':'horde/02-the-barrens','pos':5}); assert ns.db.take==False and ns.db.hand==False and ns.db.winScale==1
# the game's frame round the window and the sections: off by itself, on by its tick, the upper edge stays
lua,g,W,ns=mk(); w=g.PathlightFrame; assert w.trim is None
lua.execute('for _,f in ipairs(frames) do f.GetPoint=function() return "TOPLEFT",UIParent,"BOTTOMLEFT",500,600 end f.SetPoint=function(s,...) s.pt={...} end end')
ns.db.winAt=lua.table('TOPLEFT','BOTTOMLEFT',500,600); g.SlashCmdList.PATHLIGHT('options'); g.CLICK("The same frame round Pathlight's window")
assert ns.db.winFrame and w.trim.shown and ns.db.winAt[4]==578 and w.pt[5]==578
g.CLICK('Sections'); assert g.PathlightMenu.trim.shown
g.SlashCmdList.PATHLIGHT('options'); g.CLICK("The same frame round Pathlight's window"); assert not w.trim.shown and not g.PathlightMenu.trim.shown and ns.db.winAt[4]==600
print('options ok')
