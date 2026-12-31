s=open('jin_test.py').read(); exec(s[:s.index("V=[i for i,s in")])
import math,re
g.UnitOnTaxi=None; W.done[1060]=True; W.on[1060]=None; W.done[1483]=True; W.on[1483]=None; W.done[1093]=True; W.done[6461]=True
lua.execute('local o=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==1069 and W.on[q] then return {{text=N.."/15 Deepmoss Egg",finished=N>=15,numFulfilled=N,numRequired=15}} end return o(q) end N=10')
lua.execute('function TICK(n) for i=1,n do PathlightArrow.onOnUpdate(PathlightArrow,.25) end for i=1,80 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="px" then PX=v elseif n=="py" then PY=v end end end')
win=lambda: re.sub(r'\|c........|\|r|\|T[^|]*\|t','',lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then return v.text end end end)()') or '')
ns.db.pos=R; sat(61.9,61.8); upd(); assert main_q()==1069; g.TICK(4)
seen=[]; said=[]
for k in range(42): # every one of them empty
    p=(round(g.PX,1),round(g.PY,1)); assert p not in seen,('again',k,p); seen.append(p)
    l=win().split('\n')[0]
    if not said or said[-1][1]!=l: said.append((k,l))
    W.x,W.y=g.PX,g.PY; W.f+=.1; g.TICK(3); W.now+=1; W.x+=16; W.f+=.1; g.TICK(3)
print(len(seen),'places, none twice'); print(said)
assert 'close by are empty' in said[1][1] and 'Besseleth (21, elite)' in said[2][1]
p=(round(g.PX,1),round(g.PY,1)); print('all empty: the first again',p==seen[0]); assert p==seen[0]
# four minutes on, far from the first ones: no running back while there are new ones close by
W.now+=10; sat(76.5,50); 
w=ns.Points(next(r.goal for r in ns.rows.values() if r.goal.q==1069))
for i in list(w.gone): w.gone[i]=W.now-1
W.f+=.1; g.TICK(3); d=math.dist((g.PX,g.PY),(W.x,W.y)); print('from Windshear: %d yards'%d); assert d<250
print('eggs ok')
