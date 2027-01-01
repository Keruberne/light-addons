"""Item levels and arrows on gear: in the character and inspect windows, the game's bags and Bagnon's."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
I[900001]=('Ruined Pelt','',15,0,0,''); I[910001]=('Good Pants','INVTYPE_LEGS',4,2,15,'90 Armor\n+12 Agility\n+12 Strength\n+12 Stamina'); I[910002]=('Later Pants','INVTYPE_LEGS',4,2,23,'95 Armor\n+14 Agility\n+14 Strength\n+14 Stamina'); I[910003]=('Plate','INVTYPE_LEGS',4,4,15,'200 Armor\n+30 Strength'); I[910004]=('Bag','INVTYPE_BAG',1,0,0,'')
lua,g,ns,fire=mk('DRUID',22,I,{7:900010},('Staves',))
lua.execute('''local mc=CreateFrame function CreateFrame(k,n,p,...) local f=mc(k,n,p,...) 
 return f end
C_Item.GetDetailedItemLevelInfo=function(l) return 20+tonumber(l:match("item:(%d+)"))%10 end ITEM_QUALITY_COLORS={[1]={r=1,g=1,b=1},[2]={r=0,g=1,b=0}}
C_AddOns={IsAddOnLoaded=function(n) return n==OTHER,n==OTHER end}
function region() local r={shown=false,text=""} return setmetatable(r,{__index=function(s,k) if k=="SetText" then return function(_,t) r.text=tostring(t) end elseif k=="SetShown" then return function(_,v) r.shown=v end elseif k=="Hide" then return function() r.shown=false end elseif k=="SetRotation" then return function(_,a) r.rot=a end elseif k=="SetVertexColor" then return function(_,a) r.red=a end elseif k=="SetAlpha" then return function(_,a) r.alpha=a end end return function() end end}) end
MADE=0
function button(id) local b={id=id} b.GetID=function() return b.id end b.CreateFontString=function() MADE=MADE+1 local r=region() if b.t then b.e=r else b.t=r end return r end b.CreateTexture=function() b.u=region() return b.u end return b end
function hooksecurefunc(t,f,h) if type(t)=="string" then h=f f=t t=_G end local o=t[f] t[f]=function(...) o(...) h(...) end end
function PaperDollItemSlotButton_Update() end LEGS=button(7) AMMO=button(0) CharacterLegsSlot=LEGS
Bagnon={Item={Update=function() end}} BIN={}
function bitem(l,away) local b=button(1) b.info={hyperlink=l} b.IsCached=function() return away end b.Update=function(...) return Bagnon.Item.Update(...) end return b end
ITM={button(1),button(2),button(3)} BAGIN={} for i,b in ipairs(ITM) do b.GetBagID=function() return 0 end end
ContainerFrameCombinedBags={IsShown=function() return true end,UpdateItems=function() end,EnumerateValidItems=function() return ipairs(ITM) end}
C_Container=C_Container or {} C_Container.GetContainerItemInfo=function(b,s) return BAGIN[s] and {hyperlink=LK(BAGIN[s])} end TIMERS={} C_Timer={After=function(t,f) TIMERS[#TIMERS+1]=f end} function RUN() local t=TIMERS TIMERS={} for _,f in ipairs(t) do f() end end''')
lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Lootlight",NS) end')(open('Lootlight/Marks.lua').read(),'@Marks'); g.NS.db.spec='feral'
g.PaperDollItemSlotButton_Update(g.LEGS); print('worn:',g.LEGS.t.text,g.LEGS.u.shown); assert g.LEGS.t.text=='20' and not g.LEGS.u.shown
g.PaperDollItemSlotButton_Update(g.AMMO); assert g.AMMO.t is None
def put(i,away=False): b=g.bitem(lua.eval('LK')(i),away); b.Update(b); return b
b=put(910001); print('better:',b.t.text,b.u.shown,b.u.red); assert b.t.text=='21' and b.u.shown and b.u.red==0.25
l=put(910002); assert l.u.shown and l.u.red==1 and l.u.rot==0 # yellow: a level too early
g.W.level=15; fire('PLAYER_LEVEL_UP'); g.RUN(); l=put(910002); assert l.u.shown and l.u.red==1 and l.u.rot==0; g.W.level=22; fire('PLAYER_LEVEL_UP'); g.RUN()
p=put(910003); assert p.t.text=='23' and p.u.shown and p.u.rot==0 and p.u.red==1 # bound and not for a druid: the red cross
q=g.bitem(lua.eval('LK')(910003),False); q.info.isBound=False; q.Update(q); assert q.u.shown and abs(q.u.rot-3.14)<.01 and b.u.rot==0 # somebody else could use it: red, down
assert not put(7005).u.shown # a skinning knife is a tool
assert put(900001).t is None and put(910004).t is None and not put(910001,True).u.shown and put(910001,True).t.text=='21'
# the button gets another item, then nothing
b.info.hyperlink=lua.eval('LK')(900001); b.Update(b); assert b.t.text=='' and not b.u.shown; b.info.hyperlink=None; b.Update(b); b.info.hyperlink=lua.eval('LK')(910001); b.Update(b); assert b.u.shown
# put on: the arrow goes by itself
g.WORN[7]=910001; w=put(900010); fire('PLAYER_EQUIPMENT_CHANGED',7); g.RUN(); assert not b.u.shown and w.u.shown and w.u.rot>3; g.WORN[7]=900010; fire('PLAYER_EQUIPMENT_CHANGED',7); g.RUN(); assert b.u.shown
# still loading: drawn when it is there
g.ITEMS[910001].late=True; fire('PLAYER_EQUIPMENT_CHANGED',7); g.RUN(); assert not b.u.shown; g.ITEMS[910001].late=None; g.RUN(); g.RUN(); assert b.u.shown
# the game's bags
g.BAGIN[1]=910001; g.BAGIN[2]=900001; f=g.ContainerFrameCombinedBags; f.UpdateItems(f); assert g.ITM[1].u.shown and g.ITM[2].t is None
# the inspect window is loaded later
lua.execute('InspectFrame={unit="target"} function InspectPaperDollItemSlotButton_Update() end'); fire('ADDON_LOADED','Blizzard_InspectUI'); c=g.button(7); g.InspectPaperDollItemSlotButton_Update(c); assert c.t.text=='20'
# off and on; and out of the way of the other addon
ns.db.marks=False; ns.Marks(); assert not b.u.shown and b.t.text=='' and g.LEGS.t.text=='20'; ns.db.marks=True; ns.Marks(); assert b.u.shown
g.OTHER='SimpleItemLevel'; ns.Marks(); assert not b.u.shown and g.LEGS.t.text==''; g.OTHER=None; ns.Marks(); assert b.u.shown
# BoE: only on what binds when put on, and is not bound
lua.execute('BIND=2 local gi=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local r={gi(l)} if not r[1] then return end r[14]=BIND return unpack(r,1,14) end')
def boe(bound,bind=2,i=910003): g.BIND=bind; x=g.bitem(lua.eval('LK')(i),False); x.info.isBound=bound; x.Update(x); return x
x=boe(False); assert x.e.shown and x.e.text=='BoE'; assert boe(True).e is None and boe(None).e is None and boe(False,1).e is None and boe(False,2,900001).e is None
g.BIND=2; x.info.isBound=True; x.Update(x); assert not x.e.shown; x.info.isBound=False; x.Update(x); assert x.e.shown; ns.db.boe=False; ns.Marks(); assert not x.e.shown and x.t.text=='23'; ns.db.boe=True; ns.Marks(); assert x.e.shown
x.info.hyperlink=None; x.Update(x); assert not x.e.shown
# for another character: purple, only while it can be sent
lua.execute('KEEP0=NS.Keep NS.Keep=function(l,...) if l:find("910003") then return {act="send",text="For X"} end return KEEP0(l,...) end'); ns.NewVerdicts()
x=boe(False); assert x.u.shown and x.u.red==0.85 and x.u.rot==0; x=boe(True); assert x.u.shown and x.u.rot==0 and x.u.red==1
lua.execute('NS.Keep=KEEP0'); ns.NewVerdicts()
# a secret or a fault never reaches the game's code
b.info=None; b.Update(b); n=g.MADE
lua.execute('B1=bitem(LK(910001)) local t=os.clock() for i=1,20000 do B1:Update() end MS=(os.clock()-t)/20000*1000'); print('ms a button: %.4f'%g.MS); assert g.MADE==n+1
print('marks ok')
