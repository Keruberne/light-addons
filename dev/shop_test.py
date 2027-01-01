"""A shop close by before a long way, when the bags or the gear need it."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
def mk(junk=0,free=20,dur=1.0,quest=79192):
    global lua,g,W,ns
    lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False
    lua.execute('''JUNK,FREE,DUR=%d,%d,%g C_Container={GetContainerNumSlots=function(b) return b==0 and 48 or 0 end,GetContainerItemInfo=function(b,s) if s<=JUNK then return {quality=0} elseif s<=48-FREE then return {quality=1} end end}
    function GetInventoryItemDurability(s) if s==5 then return DUR*100,100 end end
    function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''%(junk,free,dur))
    for q in (79007,): W.done[q]=True
    W.on[quest]=True; W.prog[quest]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c,W.x,W.y=1,-407,-2645
def look(h):
    g.F(); print('%-26s %s'%(h,ns.travel)); return ns.travel or ''
mk(); assert 'stop at' not in look('bags fine')
mk(6,15); assert 'stop at' in look('6 junk'); n=ns.errand.npc; assert n=='Nargal Deatheye' and 'sell and repair' in ns.errand.text, n; assert ns.leg.npc==n
g.F(); W.x+=3; assert ns.errand.npc==n or look('moved')
g.JUNK=0; assert 'stop at' not in look('sold')
mk(1,7); assert '1 junk' in look('1 junk, 7 free'); mk(1,20); assert 'stop at' not in look('1 junk, lots of room'); mk(0,2); assert 'only 2 free' in look('no junk, full')
mk(0,20,.2); assert 'worn' in look('worn gear')
mk(6,15); look('before Skip'); ns.Skip(); assert 'stop at' not in look('skipped'); W.now+=700; assert 'stop at' in look('ten minutes later')
g.fire('MERCHANT_SHOW'); g.flush(); assert 'stop at' not in look('been to a shop')
mk(6,15); W.x-=900; assert 'stop at' not in look('no shop near')
mk(6,15); ns.db.sell=False; assert 'stop at' not in look('turned off')
mk(6,15); W.on[79192]=None; W.done[79192]=True; ns.Open('horde/02-the-barrens'); W.x,W.y=-407,-2645; t=look('work in the same town')
r=next(r.goal for r in ns.rows.values() if r.state=='open'); print('   next:',r.text)
mk(6,15); lua.execute('F(5) local p=NS.Points(NS.rows[1].goal) for _,r in ipairs(NS.rows) do if r.state=="open" then p=NS.Points(r.goal) break end end local t=os.clock() for i=1,500 do NS.Leg(W.x,W.y,W.c,p) end US=(os.clock()-t)/500*1e6'); print('%.0f us a look near a shop, every 2 s'%g.US)
mk(6,15); W.x,W.y=-448,-2600; seen=set()
for i in range(60): W.x+=2; W.y-=2; g.F(130); seen.add(ns.errand and ns.errand.npc)
print('walking through the Crossroads:',seen); assert len(seen-{None})<=1
mk(6,15); lua.execute('UP={} UIErrorsFrame={AddMessage=function(_,m) UP[#UP+1]=m end}'); ns.reminded=None; ns.errand=None
for i in range(5): W.now+=20; look('still here')
print(list(g.UP.values())); assert len(g.UP)==1
mk(6,15); lua.execute('C_Container.GetContainerNumSlots=function() return 0 end'); assert 'stop at' not in look('bags not read yet')
print('shop ok')
# in the canyon with nothing free at all: the innkeeper of Sun Rock Retreat, 440 m away
def canyon(free,x=54,y=73):
    mk(4,free); W.done[6461]=None; W.on[79192]=None; ns.Open('horde/02-the-barrens'); W.on[6461]=True; W.lines[6461]=2; W.prog[6461]='all'
    ns.db.pos=next(i for i,s in ns.steps.items() for r in s.values() if hasattr(r,'q') and r.q==6461 and r.k=='T')
    F=lua.eval('NS.F[1442]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100; ns.Refresh()
canyon(0); t=look('bags full in the canyon'); assert 'Jayka' not in t # one is where the way leads
canyon(2); assert 'Jayka' not in look('two slots free')
canyon(0); ns.Skip(); assert 'Jayka' not in look('rather not')
canyon(0,73.4,95.6); t=look('in Malaka\'jin'); assert "Denni'ka" in t and 'bags are full' in t; canyon(6,73.4,95.6); assert 'Denni' not in look('room enough: the hand-in')
canyon(0,56,66); W.on[6461]=None; W.done[6461]=True; W.done[1069]=None; W.on[1069]=True; W.lines[1069]=1; W.prog[1069]=lua.table(False); ns.db.pos=next(i for i,s in ns.steps.items() for r in s.values() if hasattr(r,'q') and r.q==1069 and r.k=='O'); ns.Refresh(); t=look('eggs, bags full'); print(ns.errand and ns.errand.npc)
# a shop in a crypt: to the way in, not to the spot above it; and nobody is "not here" as long as one stands above
mk(6,15); ns.db.sell=True; ns.db.bank=False; lua.execute('IN=false function IsIndoors() return IN end SAID={} NS.Alert=function(t) SAID[#SAID+1]=t end NS.noBook=setmetatable({},{__index=function() return true end})')
W.level=23; ns.level=23; ns.Open('horde/06-hillsbrad-foothills'); W.c,W.x,W.y=0,490,1690; W.now+=700; t=look('above the crypt'); print(strip(ns.leg.text),list(g.SAID.values())); assert ns.errand.npc=='Sebastian Meloche' and 'Sebastian Meloche (in the crypt)' in t and 'go in here' in ns.leg.text and abs(ns.leg[1]-508)<2 and 'in the crypt' in g.SAID[1]
W.x,W.y=509,1630; W.now+=5; g.F(); W.now+=15; g.F(); W.now+=15; g.F(); assert not any('not here' in s for s in g.SAID.values()) and ns.errand
g.IN=True; W.x,W.y=515,1634; g.F(); print(strip(ns.leg and ns.leg.text)); assert ns.leg and abs(ns.leg[1]-509)<15 and 'Way out' not in ns.leg.text
print('canyon ok')
