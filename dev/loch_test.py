"""The sleeping bag quest, Hammerfall -> Wetlands -> Loch Modan -> dam: which passes the arrow leads through."""
import math
src=open('pass_test.py').read().split("lua,g,W,ns=start")[0]; exec(src)
lua.execute if False else None
lua,g,W,ns=start('DRUID','Tauren',20); lua.execute('for k,v in pairs({[1417]="Arathi Highlands",[1437]="Wetlands",[1432]="Loch Modan",[1424]="Hillsbrad Foothills"}) do ZN[k]=v end')
ns.db.paths=False; ns.db.hearth=False; ns.db.sell=False
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; ns.Open(next(k for k in ns.G if 'cozy' in k)); W.c=0
import sys
def walk(x,y,m,n=2500,stop=None):
    W.x,W.y=x,y; g.MAPNOW=m; last=None; seen=[]
    for i in range(n):
        if i%4==0:
            g.F(130); a=look()
        leg=ns.leg; k=(leg.key if leg else 'goal', re.sub(r'\d+ m.*','',a[0]))
        if k!=last: seen.append((k,round(W.x),round(W.y),g.ZN[g.MAPNOW],a)); print('   ',seen[-1]); last=k
        t=leg if leg else None
        if not t:
            r=next((r.goal for r in ns.rows.values() if r.state=='open'),None)
            if r is None: print('no goal'); break
            t=ns.Points(r)
        dx,dy=t[1]-W.x,t[2]-W.y; d=math.hypot(dx,dy)
        if d<6:
            if leg: 
                g.MAPNOW=leg.via[1].map if leg.via else g.MAPNOW; g.F(130); a=look(); 
                if ns.leg and ns.leg.key==leg.key: print('stuck at',leg.key); break
                continue
            g.F(300); a=look()
            if stop and stop(): break
            if all(abs(v)<1 for v in (dx,dy)): print('at the goal'); break
        if leg and leg.jump and math.hypot(W.x+4725,W.y+3357)>60: g.MAPNOW=1437 # in the river
        s=min(6,d); W.x+=dx/max(d,.01)*s; W.y+=dy/max(d,.01)*s
    return seen
W.x,W.y=-912,-3525; g.MAPNOW=1417; g.F(); print('bind:',look()); ns.Skip(); g.F(300)
print('from Hammerfall'); a=walk(-912,-3525,1417)
print('zones',[s[0] for s in a])
print('after the dam',ns.db.guide,ns.cur,ns.steps[ns.cur].title); W.done[79974]=True; W.on[79974]=None; W.on[79975]=True; W.prog[79975]='all'; ns.Refresh(); print('scan',ns.cur,ns.steps[ns.cur].title); g.F(300); print('F',ns.cur,ns.steps[ns.cur].title)
fx,fy=W.x,W.y
print('on the ledge:',look(), ns.leg and ns.leg.key)
[print('row',r.state,r.goal.k,r.goal.q,r.goal.id,r.goal.text,r.goal.who,r.goal.mapf) for r in ns.rows.values()]; print(ns.cur,ns.steps[ns.cur].title)
b=walk(W.x,W.y,1432)
k=[x[0][0] for x in b if not x[0][0].startswith('road') and 'way' not in x[0][0]]; print(k); assert 'West bank' in b[0][0][1] and len(b)<60 and k[1]=='pass4a' and k[-1]=='goal' and not any(x.startswith('pass49') for x in k)
assert [x[0][0] for x in a if not x[0][0].startswith('road') and 'way' not in x[0][0]][:3]==['pass3b','pass50a','goal'] and len(a)<60
W.x,W.y=-4771,-3045; g.MAPNOW=1432; r=look(); print('elsewhere in Loch Modan:',r); assert 'Way into Wetlands' in r[0]
print('loch ok')
