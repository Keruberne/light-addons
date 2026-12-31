exec(open('beside_test.py').read().split("ns.db.pos=next(")[0])
lua.execute('function UnitOnTaxi() return false end')
W.level=22; ns.level=22
for q in (844,869,870,848,867,871,1492): W.on[q]=None; W.done[q]=True
on(5722,0); W.prog[5722]='all'; m=1454
F=ns.F[m]; p=lambda x,y:(F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100)
lua.execute('function IsInInstance() return IN or false,IN and "party" or "none" end')
W.x,W.y=p(51.5,49.9); W.c=1; upd(); q=lambda: ns.rows[1].goal.q if ns.rows and ns.rows[1] else None
print(q(),ns.handin); assert q()!=5722 and ns.handin!=5722
ns.db.dungeons=True; upd(); print('dungeons on the path:',q()); assert q()==5722; ns.db.dungeons=False; upd(); assert q()!=5722
print('inside ok')
