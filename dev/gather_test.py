exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
import math
W.done[3921]=True; W.done[858]=True; W.done[863]=True; W.level=18; ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Nugget Slugs')
lua.execute('local o=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==3922 and W.on[q] and not W.done[q] then return {{text=N.."/15 Nugget Slug",finished=N>=15,numFulfilled=N,numRequired=15}} end return o(q) end N=2')
W.on[3922]=True; W.lines[3922]=1; W.prog[3922]=lua.table(); W.f=0
lua.execute('function TICK(n) for i=1,n do PathlightArrow.onOnUpdate(PathlightArrow,.25) end for i=1,80 do local n,v=debug.getupvalue(PathlightArrow.onOnUpdate,i) if n=="px" then PX=v elseif n=="py" then PY=v end end end')
at(55.5,8.0); upd(); assert main().q==3922 and main().gather; g.TICK(4)
seen=[]; walked=0
for k in range(17):
    p=(g.PX,g.PY); assert p not in seen,(k,p); seen.append(p); walked+=math.dist(p,(W.x,W.y)); W.x,W.y=p; W.f=(W.f+.1); g.TICK(3)
    if k%3!=2: g.N+=1; upd()                       # picked up: at once to the next
    else: W.x+=16; g.TICK(3)                        # empty: on when leaving it
    W.now+=10; W.f+=.1; g.TICK(3)
    if g.N>=15: break
print('places in turn',len(seen),'walked %d m'%(walked*.9144),'count',g.N); assert len(set(seen))==len(seen)>=13
W.now+=300; W.f+=.1; g.N=3; upd(); g.TICK(3); assert min(math.dist((g.PX,g.PY),s) for s in seen)<1  # back again after some minutes
# failed quests, and what is said of an escort
lua.execute('function C_QuestLog.IsFailed(q) return q==853 end'); W.on[853]=True; W.lines[853]=0; n=len(g.SAY); upd(); upd(); s=[x for x in list(g.SAY.values())[n:] if 'failed' in x]; print(s); assert len(s)==1 and 'Apothecary Helbrim' in s[0]
W.done[863]=None; W.done[858]=None; ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Ignition'); W.on[858]=True; W.prog[858]='all'; W.lines[858]=1; at(56.47,7.41); upd()
rows=[]; lua.execute('RT=nil for i=1,80 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="row" then RT=v end end'); rows=[g.RT(r,ns.rows) for r in ns.rows.values()]; print(rows[-1]); assert any('accept it yourself' in r for r in rows)
W.on[858]=None; W.done[858]=True; upd(); assert lua.eval('select(2,NS.Wants(863))') is True
print('gather ok')
