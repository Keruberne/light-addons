exec(open('hearth_test.py').read().split("\nlua,g,W,ns=start")[0])
def go(c,r):
    lua,g,W,ns=start(c,r,23); ns.db.paths=False; ns.db.fly=False; g.BIND='Hammerfall'; ns.Choose('miscellaneous/cozy-sleeping-bag')
    for q in (79007,79192,79980): W.done[q]=True
    W.on[79974]=True; W.prog[79974]='all'; ns.db.pos=1; W.c=0; i=ns.Inns['Hammerfall']; W.x,W.y=i[2],i[3]; ns.Refresh(); out=[]
    for k in range(5000):
        t=strip(ns.steps[ns.cur].title)
        if not out or out[-1]!=t: out.append(t)
        rr=next(x for x in ns.rows.values() if x.state=='open'); p=ns.Points(rr.goal)
        if rr.goal.k=='T': break
        d=math.hypot(p[1]-W.x,p[2]-W.y); s=min(20,d)/max(d,1e-9); W.x+=(p[1]-W.x)*s; W.y+=(p[2]-W.y)*s; g.F(15)
    print(c,out,'|',ns.steps[ns.cur].note[:75]); assert len(out)==4
    ns.Back(); assert ns.steps[ns.cur].title=='Across the water',ns.steps[ns.cur].title
import math
go('HUNTER','Tauren'); go('DRUID','Tauren')
