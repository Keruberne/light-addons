from test import *
def show(ns,h):
    print('==',h,'| step',ns.cur,ns.steps[ns.cur].title,'| pos',ns.db.pos)
    for r in ns.rows.values(): print('  ',r.state,'ALONG' if r.along else 'wait' if r.wait else '',r.goal.k,r.goal.text)
def main(ns): return next(r.goal for r in ns.rows.values() if r.state=='open' and not r.along and not r.wait)
def mk(logq,**o):
    lua,g,W,ns=start('DRUID','Tauren',8)
    for q,n,d in logq:
        W.on[q]=True; W.lines[q]=n; W.prog[q]=lua.table_from({i:True for i in d})
    g.fire('QUEST_LOG_UPDATE'); g.flush()
    W.x=-2100; W.y=-900
    ns.db.roam=o.get('roam',True); ns.db.passing=o.get('passing',False)
    ns.Scan()
    k=next(i for i,s in ns.steps.items() if s.title.startswith('Mulgore: Chakuyak')); ns.db.pos=k; ns.hold=None; ns.Refresh()
    return lua,g,W,ns,k
A=[(756,2,[1]),(96130,1,[]),(766,4,[1,2,3,4]),(746,1,[]),(745,3,[])]
lua,g,W,ns,k=mk(A,passing=True); show(ns,'a hand-in right on the way'); assert main(ns).k=='T' and main(ns).q==766
lua,g,W,ns,k=mk(A); show(ns,'your screenshot'); assert 'Chakuyak' in main(ns).text
print(g.PathlightArrow and [f.text for f in g.frames.values() if f.text][:0]); 
W.prog[96130][1]=True; g.fire('QUEST_LOG_UPDATE'); g.flush(); show(ns,'pelt done'); assert main(ns).q==746 and ns.db.pos==k
W.prog[746]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); show(ns,'dwarves done'); assert main(ns).q==745
W.prog[745]='all'; g.fire('QUEST_LOG_UPDATE'); g.flush(); show(ns,'all else done'); assert main(ns).q==756 and ns.cur==k
W.prog[756][2]=True; g.fire('QUEST_LOG_UPDATE'); g.flush(); show(ns,'claws done'); assert main(ns).k=='T'
lua,g,W,ns,k=mk(A); ns.Skip(); show(ns,'Skip: hunt leads'); assert main(ns).q==756; ns.Skip(); show(ns,'Skip again'); assert ns.cur!=k
lua,g,W,ns,k=mk(A); W.prog[96130][1]=True; ns.Refresh(); ns.Back(); assert ns.cur==k and main(ns).q==756
lua,g,W,ns,k=mk(A,roam=False); assert main(ns).q==756 and not any(r.along for r in ns.rows.values())
lua,g,W,ns,k=mk(A); lua.execute('local t=os.clock() for i=1,200 do NS.Find(NS.db.pos) end TM=(os.clock()-t)/200*1000'); print('ms per look %.2f'%g.TM)
print('roam ok')
