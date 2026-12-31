import itertools,sys; 0
src=open('beside_test.py').read().split("ns.db.pos=next(")[0]
def case(d,x,y,lvl,n=6,sk=(),paths=False):
    e={}; exec(src.replace("'Tauren',13","'Tauren',%d"%lvl),e); lua,W,ns,on,upd,at=(e[k] for k in('lua','W','ns','on','upd','at'))
    lua.execute('function UnitOnTaxi() return false end'); ns.db.fly=True
    for q in (844,871,845): W.on[q]=None; W.done[q]=True
    on(1492,0); W.prog[1492]='all'; on(855); on(850); on(872,3)
    e['g'].NF=n; lua.execute('local G=C_QuestLog.GetQuestObjectives C_QuestLog.GetQuestObjectives=function(q) local t=G(q) if q==855 and t then t[1].numFulfilled=NF t[1].numRequired=15 end return t end')
    for q in d: W.done[q]=True; W.on[q]=None
    ns.db.pos=17; at(x,y); upd()
    r=next((r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)
    return '%s %s%s'%(ns.steps[ns.cur].title[:22],r.k,r.q) if r else None

P=((51.7,30.2),(52.2,31),(51.5,30.8),(52.6,29.8),(51.1,29.1))
for d in ((),(848,),(870,848),(870,848,867),(850,870,848),(850,848,870,867)):
    a=[case(d,x,y,13) for x,y in P]; print('bracers 6/15, done',d,set(a)); assert all('O855' in i for i in a)
print('bracers 0/15',case((848,870),*P[0],13,n=0))
print('further on, half way to Ratchet',case((848,870),57,33,13), '| in Ratchet',case((848,870),62.5,37,13))
print('back ok')
