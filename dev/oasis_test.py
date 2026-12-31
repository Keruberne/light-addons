"""His case: the raptor nests are done, 5 of 8 shells, close to Ratchet. And the turtles passed on the way to the nests."""
exec(open('beside_test.py').read().split("for q in (844,869")[0])
ns.level=18; W.level=18
def al(): return [(r.goal.q,r.goal.text) for r in ns.rows.values() if r.along]
main=lambda: next((r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)
for q in (870,877,848,855,850,851,844,845,869,871,872,3281,853,903,881,867,875,1492,5041): W.done[q]=True
W.done[3281]=None
for q in (880,865,905,3281,876): on(q)
fin(865); fin(3281); W.lines[880]=1; W.done[880]=None
lua.execute('local o=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) if q==880 then return {{text="5/8 Altered Snapjaw Shell",finished=false,numRequired=8,numFulfilled=5}} end return o(q) end')
j=next(i for i,s in ns.steps.items() if s.title=='Raptor nests'); ns.db.pos=j; at(54.8,43.0); upd()
m=main(); print('at the Stagnant Oasis:',m.text,m.q,al(),list(ns.hints.values())); assert m.q==880 or any(q==880 for q,_ in al())
fin(905); at(63.4,49.1); ns.db.pos=j; upd(); m=main(); print('near Ratchet:',ns.steps[ns.cur].title,m.k,m.q,m.text,list(ns.hints.values())); assert m.k in 'TA'
for x,y in((63,46),(61,46),(62.5,52)): at(x,y); ns.db.pos=j; upd(); m=main(); print((x,y),m.k,m.q); assert m.k in 'TA',(x,y)
at(57.9,53.8); ns.db.pos=j; upd(); print('at the silver:',main().text,list(ns.hints.values()))
lua.execute('C_Container={GetContainerNumSlots=function() return 10 end,GetContainerNumFreeSlots=function(b) return 0,0 end}'); at(60,43); upd(); m=main(); print('bags full:',m.k,m.text); assert m.k in 'TA'
print('oasis ok')
