src=open('beside_test.py').read().split("for q in (844,869")[0].replace("'Tauren',13","'Tauren',19")
exec(src)
main=lambda: next((r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)
al=lambda:{r.goal.q for r in ns.rows.values() if r.along}
def show(h):
    print('==',h,'|',ns.steps[ns.cur].title); [print('   ','ALONG' if r.along else 'wait ' if r.wait else '     ',r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values() if r.state=='open']; print('    hunt',ns.hunt and (ns.hunt.q,))
for i,s in ns.steps.items():
    if s.title.startswith('Bramblescar'): B=i; break
for i in range(1,B-1):
    for r in ns.steps[i].values():
        if hasattr(r,'q') and r.q: W.done[r.q]=True
for q in(899,3261,878,882,5052,883): W.done[q]=None
on(899); lua.execute("local o=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==899 then return {{text='8/60 Bristleback Quilboar Tusk',numFulfilled=8,numRequired=60,finished=TUSK or false}} end return o(q) end")
on(3261,0); W.prog[3261]='all'
ns.db.pos=B-1
for p,n in (((45.2,52.5),'in the camps'),((46.8,53.7),'also there'),((45.2,56),'south edge'),((45.2,58.4),'at the camp')):
    at(*p); upd(); show(n); print('   hints',list(ns.hints.values())); assert main().k in 'AT' and ns.steps[ns.cur].title=='Camp Taurajo' and any('take Tribes at War in town first' in h and 'as Bristleback Quilboar Tusk, so' in h for h in ns.hints.values())

on(878,3); W.done[3261]=True; W.on[3261]=None; W.on[882]=True; W.lines[882]=1; W.prog[882]=lua.table()
at(45.2,58.4); upd(); show('taken in the camp'); assert main().k=='O' and not any('go back later' in h for h in ns.hints.values())
at(45.2,53); upd(); show('back at the quilboar'); assert {r.goal.q for r in ns.rows.values() if r.state=='open'}>={878,899}
W.prog[878]='all'; upd(); show('Mangletooth done, tusks not'); 
# without a quest to take there: the hunt first, as before
W.on[878]=None; W.done[878]=True; W.done[5052]=True; W.done[882]=True; W.on[882]=None; W.done[3261]=None; on(3261,0); W.prog[3261]='all'; ns.db.pos=B-1; at(45.2,52.5); upd(); show('nothing to take in town'); assert main().q==899
print('tusk ok')
