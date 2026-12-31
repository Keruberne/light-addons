exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0])
test.MOCK+='''
ATTR={} FIGHT=false function InCombatLockdown() return FIGHT end
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.SetParent=function(s,p) s.par=p end if n=="PathlightItemButton" then f.SetAttribute=function(s,k,v) assert(not FIGHT,"BLOCKED") ATTR[k]=v end f.SetShown=function(s,v) assert(not FIGHT,"BLOCKED") s.shown=v end end return f end
SLOTS={} function NumTaxiNodes() return #NODES end function TaxiNodeGetType(i) return NODES[i] and (NODES[i].state==0 and "CURRENT" or NODES[i].state==1 and "REACHABLE" or "NONE") end
function TaxiNodeCost() return 100 end MONEY=500 function GetMoney() return MONEY end FLEW=nil function TakeTaxiNode(i) FLEW=i end
for i=1,10 do _G["TaxiButton"..i]=CreateFrame("Button") _G["TaxiButton"..i].GetFrameLevel=function() return 3 end end
function OPEN(...) NODES={} for i,id in ipairs({...}) do NODES[i]={nodeID=id,state=i==1 and 0 or 1,slotIndex=i} end fire("TAXIMAP_OPENED") F(20) flush() end
function PINAT() for _,f in ipairs(frames) do if f.par and f.shown and f.label and f.label.text then for i=1,10 do if f.par==_G["TaxiButton"..i] then return i,f.label.text end end end end end
PLATES={} C_NamePlate={GetNamePlates=function() return PLATES end,GetNamePlateForUnit=function(u) for _,p in ipairs(PLATES) do if p.namePlateUnitToken==u then return p end end end}
UN={} function UnitName(u) return UN[u] end
function PLATE(u,n) UN[u]=n; PLATES[#PLATES+1]={namePlateUnitToken=u}; for _,f in ipairs(frames) do if f.ev and f.ev.NAME_PLATE_UNIT_ADDED then f.onOnEvent(f,"NAME_PLATE_UNIT_ADDED",u) end end end
function MARKED() local t={} for _,p in ipairs(PLATES) do for _,f in ipairs(frames) do if f.par==p and f.shown then t[#t+1]=UN[p.namePlateUnitToken] end end end return table.concat(t,",") end'''
lua,g,W,ns=start('WARLOCK','Orc',21)
for q in (1507,1508,65601,1509,1510): W.done[q]=True
W.on[1511]=True; W.prog[1511]='all'; lua.execute('AT(25) W.x=W.x+30'); ns.Open('class/warlock/incubus-horde'); g.F(200); b=g.PathlightItemButton
print('at the Crossroads:',strip(ns.travel),'|',g.ATTR.type,repr(g.ATTR.macrotext)); assert 'Devrak' in g.ATTR.macrotext and b.shown
g.PLATE('nameplate1','Devrak'); g.PLATE('nameplate2','Sergra Darkthorn'); print('plates:',g.MARKED()); assert g.MARKED()=='Devrak'
g.OPEN(25,23,80,77); print('flight map pin:',g.PINAT(),'flew',g.FLEW); assert g.PINAT()[0]==4 and g.FLEW is None
ns.db.autoFly=True; W.shift=True; g.OPEN(25,23,80,77); assert g.FLEW is None; W.shift=False; g.MONEY=10; g.OPEN(25,23,80,77); assert g.FLEW is None; print(strip(W.said)); g.MONEY=500; g.OPEN(25,23,80,77); print('auto flight to slot',g.FLEW); assert g.FLEW==4
g.FLEW=None; g.OPEN(25,23,80); assert g.FLEW is None and g.PINAT() is None   # not reachable from here
g.fire('TAXIMAP_CLOSED'); assert g.PINAT() is None; ns.db.flyPin=False; ns.db.autoFly=False; g.OPEN(25,23,80,77); assert g.PINAT() is None
lua.execute('AT(77)'); g.F(300); print('Camp Taurajo:',repr(g.ATTR.macrotext)); assert 'Grunt Logmar' in g.ATTR.macrotext
g.PLATE('nameplate3','Grunt Logmar'); assert g.MARKED()=='Grunt Logmar',g.MARKED()
lua.execute('W.x=W.x+400'); g.F(300); assert not b.shown; lua.execute('W.x=W.x-400'); g.F(300); assert b.shown
g.FIGHT=True; lua.execute('W.x=W.x+400'); g.F(300); assert b.shown; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert not b.shown
lua.execute('W.x=W.x-400'); ns.db.npcButton=False; ns.db.npcPlate=False; g.F(300); ns.Refresh(); assert not b.shown and g.MARKED()==''; ns.db.npcPlate=True; ns.Refresh(); assert g.MARKED()=='Grunt Logmar'
lua.execute('for _,f in ipairs(frames) do if f.ev and f.ev.NAME_PLATE_UNIT_REMOVED then f.onOnEvent(f,"NAME_PLATE_UNIT_REMOVED","nameplate3") end end'); assert g.MARKED()==''
n=set()
for id in ns.G:
    ns.Open(id)
    for s in ns.steps.values():
        for k,x in s.items():
            if isinstance(k,int) and x.npc: n.add(x.npc)
bad=[x for x in n if re.search(r'[;/\[\]\n]',x) or len(x)>60]; print('people:',len(n),'unusable names:',bad)
