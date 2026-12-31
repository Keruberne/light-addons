"""Flight times: guessed first, then as flown; the countdown in the air; and the ping of the button."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
test.MOCK+='''
TAXI=false function UnitOnTaxi() return TAXI end NODES={} function GetTaxiMapID() return 1414 end C_TaxiMap={GetAllTaxiNodes=function() return NODES end}
function TakeTaxiNode(i) end function hooksecurefunc(n,f) local o=_G[n] _G[n]=function(...) o(...) f(...) end end
function AT(id) local n=NS.Taxi[id]; W.c,W.x,W.y=n[1],n[2],n[3] end
function LEARN(...) NODES={} for i,id in ipairs({...}) do NODES[i]={nodeID=id,slotIndex=i,state=i==1 and 0 or 1} end fire("TAXIMAP_OPENED") flush() end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
def look():
    g.F(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end')
    return strip(g.DE.text),strip(g.DI.text)
def mk():
    global lua,g,W,ns
    lua,g,W,ns=start('WARLOCK','Orc',21); ns.db.paths=False; ns.db.autoFly=False
    for q in (1507,1508,65601,1509,1510): W.done[q]=True
    W.on[1511]=True; W.prog[1511]='all'; lua.execute('AT(25)'); ns.Open('class/warlock/incubus-horde'); g.LEARN(25,23,22,77,80)
def fly(secs,slot=4,to=77,say=True):
    g.TakeTaxiNode(slot); W.now+=2; W.tick(); lua.execute('TAXI=true'); W.tick(); t0=W.now; out=[]
    for f in (.1,.5,.97,1):
        W.now=t0+secs*f; lua.execute('local a,b=NS.Taxi[25],NS.Taxi[77] W.x=a[2]+(b[2]-a[2])*%f W.y=a[3]+(b[3]-a[3])*%f'%(f,f)); W.tick and W.tick(); out.append(look())
    lua.execute('TAXI=false AT(%d)'%to); W.tick(); return out
mk(); a=look(); print('before',a); m=re.search(r'fly to Camp Taurajo, about (\d+):(\d\d)',a[0]); assert m; est=int(m[1])*60+int(m[2])
for o in fly(est+4): print('  in the air',o)
assert W.tick is None and ns.flying is None; print('stored',dict(ns.db.flown.items())); assert ns.db.flown['25>77']==est+4
lua.execute('AT(25)'); a=look(); print('next time',a); assert 'Taurajo, %d:%02d'%divmod(est+4,60) in a[0]
o=fly(est+4); print('  ',o[1]); assert re.match(r'Landing in \d',o[1][1]) and 'Flying to Camp Taurajo' in o[1][0]
# much faster now (a talent): the old times go, the guess follows
fly(est*.7); assert abs(ns.db.flown['scale']-.7)<.05 and ns.db.flown['25>77']==round(est*.7) or print(dict(ns.db.flown.items()))
lua.execute('AT(25)'); fly(20,to=23); assert ns.db.flown['25>77']==round(est*.7)  # let out elsewhere: not kept
ns.db.flyTime=False; ns.Refresh(); lua.execute('AT(25)'); ns.leg=None; a=look(); g.TakeTaxiNode(4); lua.execute('TAXI=true'); W.tick(); assert look()[1].endswith(' m'); lua.execute('TAXI=false'); W.tick(); ns.db.flyTime=True
# chosen but never taken off: stops watching
g.TakeTaxiNode(4); W.now+=11; W.tick(); assert W.tick is None
lua.execute('''for id in pairs(NS.Taxi) do NS.db.taxi[id]=true end NS.db.flown={} NO,N,MX=0,0,0 for a,p in pairs(NS.Taxi) do for b,q in pairs(NS.Taxi) do if a~=b and p[1]==q[1] then N=N+1 local s=NS.FlightTime(a,b) if not s then NO=NO+1 else MX=math.max(MX,s) end end end end local t=os.clock() for i=1,500 do NS.FlightTime(25,77) end US=(os.clock()-t)/500*1e6'''); print('pairs',g.N,'without a time',g.NO,'longest %d s'%g.MX,'%.0f us'%g.US); print('XR-Org',ns.Clock(ns.FlightTime(25,23)),'Org-TB',ns.Clock(ns.FlightTime(23,22)))
# the quest is on the other continent: the time shows all the same, and the flight master's button goes
mk(); W.on[1511]=None; W.done[1511]=True; W.on[79007]=True; W.prog[79007]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); g.LEARN(77,25,23); lua.execute('AT(77)'); a=look(); print('on the ground',a,ns.near); assert ns.near
g.TakeTaxiNode(3); W.now+=2; W.tick(); lua.execute('TAXI=true'); W.tick(); W.now+=30; lua.execute('W.x=W.x+900'); a=look(); print('in the air',a,ns.near); assert re.match('Landing in about',a[1]) and a[0]=='Flying to Orgrimmar' and ns.near is None
b1=a[1]; W.now+=7; a=look(); assert a[1]!=b1; W.now+=400; W.tick(); lua.execute('AT(23) TAXI=false'); W.tick(); a=look(); print('landed',a); assert 'Flying' not in a[0]
# the right zeppelin of the two on the tower
mk(); W.on[1511]=None; W.done[1511]=True; W.on[79007]=True; W.prog[79007]='all'; g.BAG[2459]=2; ns.Open(next(k for k in ns.G if 'cozy' in k))
lua.execute('UP={} UIErrorsFrame={AddMessage=function(_,m) UP[#UP+1]=m end}'); W.c,W.x,W.y=1,1400,-4500; a=look(); print(a,'|',ns.travel); assert 'Snurk Bucksquick' in a[0] and 'Frezza goes to Undercity' in ns.travel
for x,y in ((1360,-4600),(1356,-4640),(1352,-4644)): W.x,W.y=x,y; look()
assert len(g.UP)==0 and ns.near=='Snurk Bucksquick'
W.x,W.y=1333,-4648; look(); look(); W.x+=1; look(); [lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end') for _ in range(7)]; print('  ',list(g.UP.values())); assert len(g.UP)==1 and 'Undercity' in g.UP[1] and 'Snurk' in g.UP[1]
W.c,W.x,W.y=0,2064,286; a=look(); [lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end') for _ in range(7)]; print(a,'|',ns.travel); assert 'Hin Denburg' in a[0] and len(g.UP)==2
# the ping
lua.execute('''T={} SND={} function PlaySound(i) SND[#SND+1]=i end local uE=UnitExists function UnitExists(u) return T.name~=nil end function UnitIsDead() return T.dead or false end function UnitName() return T.name end function UnitGUID() return T.id end''')
def click(n=None,i=None,dead=False): g.T.name=n; g.T.id=i; g.T.dead=dead; b=g.PathlightFindButton; b.onPostClick(b); return len(g.SND)
rare=lua.eval('{"Sickly Gazelle",rare=true}'); ns.FindButton(rare)
assert click()==0 and click('Sickly Gazelle','a')==1 and click('Sickly Gazelle','a')==1 and click('Sickly Gazelle','b')==2 and click('Cured Gazelle','c')==2 and click('Sickly Gazelle','d',True)==2
assert click('Sickly Gazelle')==3 and click('Sickly Gazelle')==3 and click()==3 and click('Sickly Gazelle')==4
ns.db.findSound=False; assert click('Sickly Gazelle','e')==4; ns.db.findSound=True; ns.FindButton(lua.eval('{"Boar"}')); assert click('Boar','f')==4
print('air ok')
