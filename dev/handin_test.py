exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
lua.execute('function UnitOnTaxi() return TAXI or false end')
W.level=18
for q in (844,869,870,848,867,871,1492): W.on[q]=None; W.done[q]=True
ns.db.pos=next(i for i,s in ns.steps.items() if s.title=='Wenikee Boltbucket')
W.done[877]=True; on(3921,0); W.prog[3921]='all'; on(880,1); at(51.9,30.4)
upd(); show('shells not done'); assert main().q==3921
fin(880); show('his screenshot, by Gazrog'); assert main().k=='T' and main().q==880; print(list(ns.hints.values())); assert 'Wenikee' in ns.hints[1]
ns.db.passing=False; upd(); assert main().q==3921; ns.db.passing=True; upd(); assert main().q==880
at(50.5,24); upd(); show('already on the way north'); assert main().q==3921
at(45.9,40.4); upd(); show('at the oasis, the Crossroads on the way'); assert main().q==880
g.TAXI=True; upd(); assert main().q==3921; g.TAXI=None
at(52.2,31.9); upd(); assert main().q==880; ns.Skip(); show('Skip'); assert main().q==3921 and not ns.db.skip[ns.cur]
at(52.2,31.9); W.done[880]=True; W.on[880]=None; upd(); assert main().q==3921
# what he offers next: Regthar's Counterattack after Hezrul
W.done[851]=True; on(852,1); fin(852); at(45.3,28.4); upd(); show('by Regthar'); assert main().q==852
W.done[852]=True; W.on[852]=None; W.level=20; upd(); show('handed in'); assert main().k=='A' and main().q==4021
on(4021,1); upd(); show('taken')
lua.execute('local t=os.clock() for i=1,200 do NS.Find(NS.db.pos) end TM=(os.clock()-t)/200*1000'); print('ms per look %.2f'%g.TM)
# the thing to hand in lies in the bank
lua.execute('''local o=C_QuestLog.GetQuestObjectives C_Item=C_Item or {} IN=0 C_Item.GetItemCount=function(n,b) return n=="Odd Shell" and (b and 1 or IN) or 0 end
H={} NS.Banked({{state="open",goal={k="T",q=1}},{state="open",goal={k="T",q=1}},{state="done",goal={k="T",q=2}}},H)''')
lua.execute('''local QL=C_QuestLog local o=QL.GetQuestObjectives QL.GetQuestObjectives=function() return {{type="item",text="1/1 Odd Shell",finished=true}} end
H={} R={{state="open",goal={k="T",q=1}},{state="open",goal={k="T",q=1}},{state="done",goal={k="T",q=2}}} NS.Banked(R,H) N1=#H IN=1 NS.Banked(R,H) N2=#H QL.GetQuestObjectives=o'''); print(g.H[1]); assert g.N1==1 and g.N2==1
print('handin ok')
