exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
g.UnitOnTaxi=None
lua.execute('function UnitOnTaxi() return false end BAG[6948]=1 function GetBindLocation() return "The Crossroads" end C_Container={GetItemCooldown=function() return 0,0 end}')
W.prog[844]='all'
ns.db.pos=next(i for i,s in ns.steps.items() if s.title.startswith('Finish the Plainstrider')); at(51.7,19.2); upd()
show('your new screenshot'); assert main().q in(855,850) and 869 in al(); print(list(ns.hints.values()))
k=ns.db.pos
ns.Skip(); show('Skip: to town'); assert main().q==844
ns.hold=None; ns.db.first=False; upd(); assert main().q==844; ns.db.first=True; upd(); assert main().q in(855,850)
# the choice holds on the whole way there
for i in range(20): at(51.7-i*.32,19.2+i*.46); upd(); assert main().q in(855,850),i
on(855); W.done[850]=True; upd(); show('taken'); 
at(45.2,22.6); upd(); fin(870); fin(848); fin(855); upd(); show('pools done'); assert main().q==855
W.done[855]=True; W.on[855]=None; W.done[851]=True; at(45.3,28.4); upd(); show('handed in to Regthar')
fin(867); at(40.6,16.8); upd(); show('harpies done'); assert main().q in(844,848)
at(52.2,30.5); upd(); assert main().q in(844,871,848)
# standing in town with work near by: hand in first
W.prog[867]=lua.table(); W.prog[870]=lua.table(); upd(); assert main().q in(844,871,848)
# hearth
lua.execute('TP=NS.Points(NS.rows[1].goal)')
for x,y,w in((51.7,19.2,False),(45.2,22.6,False),(40,15,True),(44.5,59,True)):
    at(x,y); W.prog[844]='all'; lua.execute('NS.homeward=nil l,s=NS.Leg(W.x,W.y,1,TP)'); print(x,y,g.s); assert bool(g.s and 'Hearthstone' in g.s)==w
lua.execute('local t=os.clock() for i=1,200 do NS.Find(NS.db.pos) end TM=(os.clock()-t)/200*1000'); print('ms per look %.2f'%g.TM)
print('before ok')
