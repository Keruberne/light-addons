import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
test.MOCK+='''
TAXI=false function UnitOnTaxi() return TAXI end NODES={} function GetTaxiMapID() return 1414 end C_TaxiMap={GetAllTaxiNodes=function() return NODES end}
function AT(id) local n=NS.Taxi[id]; W.c,W.x,W.y=n[1],n[2],n[3] end
function LEARN(...) NODES={} for i,id in ipairs({...}) do NODES[i]={nodeID=id,state=i==1 and 0 or 1} end NODES[#NODES+1]={nodeID=44,state=2} fire("TAXIMAP_OPENED") flush() end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) end end'''
def look(): 
    g.F(); lua.execute('for i=1,40 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end')
    return strip(g.DE.text),strip(g.DI.text),ns.travel
lua,g,W,ns=start('WARLOCK','Orc',21); ns.db.books=False; ns.db.paths=False
for q in (1507,1508,65601,1509,1510): W.done[q]=True
W.on[1511]=True; W.prog[1511]='all'
lua.execute('AT(25)'); ns.Open('class/warlock/incubus-horde')
r=look(); print('not learned:',r); assert 'Grunt Logmar' in r[0] and 'flight master once' in r[2]
g.LEARN(25,23,22,77,80); r=look(); print('learned:',r); assert 'Crossroads' in r[0] and 'Camp Taurajo' in r[0] and ns.db.taxi[44] is None; assert 'Fly from Crossroads to Camp Taurajo' in strip(g.BODY.text)
lua.execute('W.x=W.x+150'); r=look(); print('150 yd off:',r)
lua.execute('TAXI=true'); r=look(); print('in the air:',r); lua.execute('TAXI=false AT(77)'); r=look(); print('landed:',r); assert 'Grunt Logmar' in r[0] and r[2] is None
lua.execute('AT(23)'); print('Orgrimmar:',look()); ns.db.fly=False; r=look(); print('off:',r); assert r[2] is None; ns.db.fly=True
# another continent: from the Undercity
lua.execute('AT(11)'); r=look(); print('Undercity:',r); assert 'zeppelin' in r[2]
lua.execute('AT(20)'); print("Grom'gol:",look())
# walking to the flight master or past it: the choice must not flicker
lua.execute('AT(25)'); W.x+=400; n=0; last=None
for i in range(300):
    W.x-=3; g.F(20); t=ns.travel
    if last is not None and t!=last: n+=1
    last=t or ''
print('changes of mind on a 900 yd walk:',n)
# without the flight to the target: walks
ns.db.taxi=lua.table_from({25:True}); lua.execute('AT(25)'); r=look(); print('only one point known:',r); assert r[2] is None
lua.execute('AT(11) local t=os.clock() local p=NS.Points(NS.rows[1].goal) for i=1,3000 do NS.Leg(W.x,W.y,W.c,p) end TM=(os.clock()-t)/3000*1e6'); print('a look costs %.0f us, every 2 s'%g.TM)
