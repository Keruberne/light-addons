exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0])
import math
lua,g,W,ns=start('DRUID','Tauren',12); ns.db.paths=False; ns.db.hearth=False
F=ns.F
def yd(a,b): p,q=ns.Taxi[a],ns.Taxi[b]; return ns.Walked(1 if p[1] else 0,p[2],p[3],q[2],q[3])
for a,b,t in((22,25,4241),(22,77,2755),(77,25,2233),(23,44,4002),(58,48,7348),(79,40,5423),(11,13,3994)): print(ns.Taxi[a][5],ns.Taxi[b][5],round(yd(a,b)),'router',t); assert abs(yd(a,b)/t-1)<.12
g.LEARN(22,77)
lua.execute('''XR={c=1,-520,-2670} function LEG(x,y) local l,s=NS.Leg(x,y,1,XR,LL) LL=l return s end
function MUL(m,x,y) local b=NS.F[m] return b[4]+(b[5]-b[4])*y/100,b[2]+(b[3]-b[2])*x/100 end''')
x,y=lua.eval('MUL(1456,59.2,52)'); s=g.LEG(x,y); print('Thunder Bluff:',s); assert s=='Fly from Thunder Bluff to Camp Taurajo'
n=ns.Taxi[77]; s=g.LEG(n[2],n[3]); print('at the camp:',s); assert s is None
lua.execute('LL=nil'); ns.db.taxi=lua.table_from({22:True}); s=g.LEG(x,y); print('camp not known:',s); assert s is None
ns.db.taxi=lua.table_from({22:True,25:True,77:True}); print('all known:',g.LEG(x,y))
lua.execute('local t=os.clock() for i=1,3000 do LL=nil LEG(-1200+i/10,26) end TM=(os.clock()-t)/3000*1e3 collectgarbage() MB=collectgarbage("count")'); print('a look %.2f ms, memory %.0f KB'%(g.TM,g.MB))
print('walk ok')
