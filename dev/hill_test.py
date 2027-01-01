"""Round a hill to a quest place: from the road by Maestra's Post to the furbolgs, where the straight line runs into the hill."""
import math,re,random
import test
test.MOCK+='''
MAPNOW=1440 C_Map.GetBestMapForUnit=function() return MAPNOW end
function F(n) for i=1,n or 200 do PathlightArrow.onOnUpdate(PathlightArrow,1/60) local d=PathlightDigger if d and d.onOnUpdate then d.onOnUpdate(d,1/60) end end end'''
lua,g,W,ns=test.start('DRUID','Tauren',22)
for k in('paths','hearth','sell','books','fly'): ns.db[k]=False
strip=lambda t: re.sub(r'\|c........|\|r','',t or '').replace('\n',' / ')
def text(): g.F(); lua.execute('for i=1,60 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="dest" then DE=v elseif n=="dist" then DI=v end end'); return strip(g.DE.text),strip(g.DI.text)
Fm=lua.eval('NS.F[1440]'); wx=lambda px,py:(Fm[4]+(Fm[5]-Fm[4])*py/100,Fm[2]+(Fm[3]-Fm[2])*px/100); back=lambda x,y:(round((y-Fm[2])/(Fm[3]-Fm[2])*100,1),round((x-Fm[4])/(Fm[5]-Fm[4])*100,1))
W.c=1; ns.Open('horde/05-stonetalon-mountains')
for q in(216,6462): W.on[q]=True; W.lines[q]=2 if q==216 else 1; W.prog[q]=lua.table()
i=next(i for i,s in ns.steps.items() if s.title=='Thistlefur Village'); ns.db.pos=i
W.x,W.y=wx(25.5,38.4); ns.Refresh(); t=text(); l=ns.leg; print(t,ns.steps[ns.cur].title,l and (l.key,back(l[1],l[2]))); assert l and l.hill and back(l[1],l[2])[1]>38.6 and 'round the mountain' in t[0] and 'Thistlefur' in t[0]
# walking as it says: always on, never back, and in the village without a climb
x,y=W.x,W.y; walked=0; turns=0; b0=None; way=[]
goal=ns.Goal; near=lambda: min(math.dist((W.x,W.y),(goal[i],goal[i+1])) for i in range(1,len(list(goal.values()))-1,2) if isinstance(goal[i+1],(int,float)) and goal[i])
while walked<2500 and near()>60:
    g.F(130); l=ns.leg
    if l: a=(l[1],l[2])
    else: a=min(((goal[i],goal[i+1]) for i in range(1,40,2) if goal[i] and goal[i+1]),key=lambda p:math.dist(p,(W.x,W.y)))
    if not way or way[-1]!=back(*a): way.append(back(*a))
    b=math.atan2(a[1]-W.y,a[0]-W.x); turns+=b0 is not None and math.cos(b-b0)<-.3; b0=b; W.x+=15*math.cos(b); W.y+=15*math.sin(b); walked+=15
print('walked',walked,'yd by',way,'turned back',turns); assert near()<=60 and turns==0 and 600<walked<1200
ns.db.hills=False; W.x,W.y=wx(25.5,38.4); ns.Refresh(); g.F(); assert not ns.leg; ns.db.hills=True
# its work is spread: a little each frame
import time; random.seed(2)
lua.execute('function DIG() local d,m=PathlightDigger,0 local n=0 repeat local t=os.clock() d.onOnUpdate(d,0.01) m=math.max(m,os.clock()-t) n=n+1 until not d.onOnUpdate or n>500 return m*1000,n end')
W.x,W.y=wx(25.5,38.4); ns.Goal=None; lua.execute('NS.Goal={c=1,map=1440,3212,-130} NS.Leg(W.x,W.y,1,NS.Goal,nil)'); print('ms a frame %.1f, frames %d'%g.DIG())
# off the known way: worked out anew, and nothing breaks where nobody can walk
for _ in range(60):
    W.x,W.y=wx(random.uniform(0,100),random.uniform(0,100)); g.NS.Leg(W.x,W.y,1,ns.Goal,None)
    if g.PathlightDigger.onOnUpdate: g.DIG()
W.x,W.y=wx(25.5,38.4)

lua.execute('function LEG(now) return NS.Leg(W.x,W.y,1,NS.Goal,now) end'); W.x,W.y=wx(25.5,38.4); t=time.time(); [g.LEG(None) for _ in range(300)]; ms=(time.time()-t)/300*1000
print('ms a look (every other second): %.2f'%ms); assert ms<6
# in a cave: the way in first, and inside no talk of mountains
for q in(216,): W.on[q]=None; W.done[q]=True
W.prog[6462]=lua.table(); lua.execute('function IsIndoors() return IN or false end'); ns.db.pos=i+1
W.x,W.y=wx(33,38); ns.Refresh(); t=text(); l=ns.leg; d=ns.Goal.door; print(ns.steps[ns.cur].title,t,l and l.key,d and back(d[1],d[2])); assert ns.steps[ns.cur].title=='Thistlefur Hold' and d and l and l.hill and 'Troll Charm' in t[0]
W.x,W.y=d[1]-40,d[2]; ns.Refresh(); t=text(); print(t); assert ns.leg.door and 'to the way in' in t[0]
g.IN=True; W.x,W.y=d[1]+30,d[2]; ns.Refresh(); t=text(); print(t); assert not ns.leg and 'mountain' not in t[0]; g.IN=False
# on the way with somebody who was met right here: no arrow back to that place
W.on[6462]=None; W.done[6462]=True; W.on[6482]=True; W.lines[6482]=1; W.prog[6482]=lua.table(); ns.db.pos=i+2; ns.Refresh(); g.F(); print(ns.steps[ns.cur].title,ns.Escort(ns.cur),g.PathlightArrow.shown); assert ns.Escort(ns.cur)=='Ruul Snowhoof' and ns.Goal is None and not g.PathlightArrow.shown
print('hill ok')
