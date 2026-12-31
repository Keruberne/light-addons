src=open('beside_test.py').read().split("for q in (844,869")[0].replace("'Tauren',13","'Tauren',20")
exec(src)
def show(h):
    print('==',h,'|',ns.cur and ns.steps[ns.cur].title,ns.cur,'pos',ns.db.pos); [print('    ',r.state,'ALONG' if r.along else 'wait' if r.wait else '',r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values() if r.state!='done'] if ns.cur else 0; print('    hints',list(ns.hints.values()))
def sat(x,y): F=lua.eval('NS.F[1442]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100
Gt=next(i for i,s in ns.steps.items() if s.title=='The Great Cat Spirit'); R=next(i for i,s in ns.steps.items() if s.title.startswith('Northwatch'))
for i in range(1,R):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True; W.on[r.q]=None
for q,n in ((882,1),(1069,1),(891,4)): W.done[q]=None; on(q,n)
for q in (1060,1483): W.done[q]=None; W.on[q]=True; W.lines[q]=0; W.prog[q]='all'
main_q=lambda: next((r.goal.q for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)

V=[i for i,s in ns.steps.items() if s.title=='Vrang Wildgore'][0]; g.UnitOnTaxi=None
for q in (95494,95507,95495,6461): W.done[q]=None
ns.db.pos=V; sat(69.4,97.7); upd(); show('as in the picture')
assert main_q()==1060 and 6461 in {r.goal.q for r in ns.rows.values()}
W.done[1060]=True; W.on[1060]=None; upd(); show('letter handed in'); assert main_q()==6461
import re
win=lambda: re.sub(r'\|c........|\|r|\|T[^|]*\|t','',lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then return v.text end end end)()') or '')
sat(73.5,96.3); upd(); print(win()); L=win().split('\n'); assert 'Blood Feeders' in L[0] and L[1].startswith("Done: Letter to Jin'Zil") and L[2]=='After that: Webwinder Path'
on(6461,2); upd(); show('Blood Feeders taken'); assert {1069,6461}<={r.goal.q for r in ns.rows.values()}
# the letter alone, from a little further off than before
W.done[1060]=None; W.on[1060]=True; W.done[6461]=True; W.on[6461]=None; upd(); show('only the letter'); assert main_q()==1060
W.done[1060]=True; W.on[1060]=None
# Back does not leave for another part of the zone
ns.db.pos=R; ns.hold=None; at(62.2,39); upd(); assert ns.cur==R; ns.Back(); show('Back at Northwatch'); assert ns.cur>=R-25
# from there on: how often Skip has to be pressed to be back where the route was
ns.db.pos=V; ns.hold=None; ns.db.skip=lua.table(); sat(60,62); W.done[1069]=True; W.on[1069]=None; W.done[1483]=True; W.on[1483]=None; upd(); n=0
print('   ',ns.cur,ns.steps[ns.cur].title)
while ns.db.pos<R-3 and n<9: ns.Skip(); n+=1; print('   ',n,ns.cur,ns.steps[ns.cur].title,ns.db.pos)
show('after %d times Skip'%n); assert ns.db.pos==R and n<=3
# at Ziz Fizziks with work all round, the route at Northwatch 4 km away
ns.db.skip=lua.table(); ns.db.pos=R; ns.hold=None; W.done[1483]=True; W.done[6461]=None; on(6461,2); W.done[1093]=None; on(1093,1); sat(59,62.5); upd(); show('at Ziz Fizziks'); print(win())
assert main_q() in(1093,6461) and 'After that: Northwatch Hold' in win()
W.prog[1093]='all'; W.prog[6461]='all'; upd(); show('all done round here'); assert main_q()==1093
W.done[1093]=True; W.on[1093]=None; W.done[1094]=True; upd(); show('Reaper handed in'); assert main_q()==6461
W.done[1093]=None; on(1093,1)
# only the creepers left, that live along the road back; the elite one is not for alone
W.done[1093]=True; W.on[1093]=None; W.done[1094]=None; W.on[1094]=True; W.lines[1094]=0; W.prog[1094]='all'; W.prog[6461]=lua.table(False,True)
sat(59,62.4); upd(); show('nine creepers left'); assert main_q()==6461 and 'Malaka' not in ns.steps[ns.cur].title and 'After that: Northwatch Hold' in win()
sat(59.5,76); upd(); show('among them'); assert main_q()==6461
W.prog[6461]='all'; upd(); show('all ten'); assert main_q()==6461 and 'Malaka' in ns.steps[ns.cur].title
W.done[1094]=True; W.on[1094]=None; W.done[1093]=None; on(1093,1)
W.done[6461]=True; W.on[6461]=None; W.prog[1093]=lua.table(False); sat(59,62.5); upd(); ns.Skip(); show('Skip: to Northwatch after all'); assert main_q()==891
print('jin ok')
