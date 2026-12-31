from test import *
lua,g,W,ns=new('DRUID','Tauren',13)
def at(x,y): F=lua.eval('NS.F[1413]'); W.c=1; W.x,W.y=F[4]+(F[5]-F[4])*y/100,F[2]+(F[3]-F[2])*x/100
at(52,23.2); g.fire('PLAYER_LOGIN'); g.flush(); ns.db.paths=False; ns.db.setHome=False; ns.db.fly=False
ns.Open('horde/02-the-barrens')
for q in (842,840,854,1358): W.done[q]=True
def on(q,n=1,p=()): W.on[q]=True; W.lines[q]=n; W.prog[q]=lua.table_from({i:True for i in p})
def fin(q): W.prog[q]='all'; upd()
def upd(): g.fire('QUEST_LOG_UPDATE'); g.flush(); ns.Refresh()
for q in (844,869,870,848,867): on(q)
on(871,3,(1,2,3)); W.prog[871]='all'; on(1492,0); W.prog[1492]='all'
def show(h):
    print('==',h,'|',ns.steps[ns.cur].title,'| pos',ns.db.pos); [print('   ','ALONG' if r.along else 'wait ' if r.wait else '     ',r.state,r.goal.k,r.goal.q,r.goal.text) for r in ns.rows.values() if r.state=='open']
main=lambda: next((r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait),None)
al=lambda:{r.goal.q for r in ns.rows.values() if r.along}
ns.db.pos=next(i for i,s in ns.steps.items() if s.title.startswith('Finish the Plainstrider')); upd()
show('your screenshot'); assert main().k=='A' and main().q==855 and {844,869}<=al()
W.done[850]=None
on(855); on(850); at(45.3,28.4); upd(); show('taken from Regthar'); assert main().q in(855,870,848,850) and 844 in al()
fin(844); show('beaks done early, still by Regthar'); assert main().q in(855,870,848)
at(45.2,22.6); upd(); show('beaks done, at the pools'); assert main().q in(855,870,848)
fin(870); fin(848); fin(855); fin(850); show('pools done')
at(45.3,28.4); upd(); show('back at Regthar')
at(51.5,31); upd(); show('in the Crossroads'); assert main().q in(844,871,848)
# beaks slow: the pools are done and the hunt goes on beside the harpies
W.prog[844]=lua.table(); W.prog[848]='all'; at(45.2,22.6); 
for q in(855,850): W.done[q]=True; W.on[q]=None
ns.db.pos=12; upd(); show('no beaks, pools done'); assert main().q==867 and 844 in al()
fin(867); at(40.6,16.8); upd(); show('harpies done too: now the birds'); assert main().q==844
ns.db.roam=False; upd(); assert main().q==844 
print('beside ok')
