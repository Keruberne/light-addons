from caves import *
import re,math,json,sys,collections
part,parts=int(sys.argv[1]),int(sys.argv[2])
s=open('Pathlight/Routes.lua',encoding='utf8').read()
NAME=collections.defaultdict(list)
for k,n in(('npc','npc'),('object','object')):
    for r in rd(n):
        if r.get('name'): NAME[r['name']].append((k,r['id']))
Z=collections.defaultdict(list)
SPZ=collections.defaultdict(list)
for r in rd('spawn'):
    if r.get('z') is not None and r['map'] in(0,1):
        Z[(r['map'],int(r['x']//25),int(r['y']//25))].append((r['x'],r['y'],r['z'])); SPZ[(r['kind'],r['id'])].append((r['map'],r['x'],r['y'],r['z']))
def frame(mp):
    if mp[0]=='w': return None
    m=int(mp.rstrip('e')); return (ER.get(m) if mp[-1]=='e' else LV.get(m) or ER.get(m))
def pts(f):
    P=[tuple(map(float,p)) for p in re.findall(r'([-\d.]+),([-\d.]+)',f[8])]
    if f[7][0]=='w': c=int(f[7][1:].split(':')[0]); return [(c,x,y) for x,y in P]
    b=frame(f[7]); return [w(b,x,y) for x,y in P] if b else []
def names(t):
    out=[t.split('|')[-1]]+re.findall(r'\(([^)]*)\)',t)+[re.sub(r'^(Kill|Talk to|Use|Get|Collect) ','',re.sub(r' x\d+| \(.*','',t))]
    return [i for n in out for i in NAME.get(n,[])]
MARK=lua.eval(b'''function(m,x,y,z) local b={} local n=Polestar_NavEngine.SurfacesAt(m,x,y,b) if not n or n==0 then pcall(Polestar_NavEngine.FindSync,m,{x=x,y=y,z=z or 0},{x=x+3,y=y+3,z=z or 0},{profile="Horde"}) n=Polestar_NavEngine.SurfacesAt(m,x,y,b) or 0 end local best,f=99,-1
 for i=1,n do local d=z and math.abs(b[i]-z) or 0 if d<best then best,f=d,b[-i] or 0 end end return n,best,f end''')
hubs=[]
for m in re.finditer(r'\[(\d+)\] = \{ (\d+), ([-\d.]+), ([-\d.]+), (\d+), "([^"]*)", "([^"]*)"',s[s.index('ns.Taxi = {'):s.index('ns.Ships')]):
    c,x,y=int(m[2]),float(m[3]),float(m[4]); z=min((((a-x)**2+(b-y)**2,h) for a,b,h in sum((Z[(c,int(x//25)+i,int(y//25)+j)] for i in(-1,0,1) for j in(-1,0,1)),[])),default=(0,0))[1]
    if c in(0,1) and m[6] not in('Orgrimmar','Undercity','Thunder Bluff'): hubs.append((c,x,y,z,m[6]))
places={}
for l in s.split('\n'):
    f=l.split('\t')
    if len(f)>=15 and f[0] in 'ATONCW' and len(f[0])==1 and f[7] and f[8]:
        for (p,raw) in zip(pts(f),f[8].split(';')):
            if p[0] in(0,1): places.setdefault((f[7],raw),(p,set()))[1].add(f[11])
keys=sorted(places); out={}; st=collections.Counter(); t0=time.time()
for i,k in enumerate(keys):
    if i%parts!=part: continue
    (c,x,y),T=places[k]; st['places']+=1
    if k[0].rstrip('e') in('1454','1456','1458','1453','1455','1457'): st['city']+=1; continue
    cand=[q for t in T for i_ in names(t) for q in SPZ[i_] if q[0]==c]
    q=min(cand,key=lambda q:(q[1]-x)**2+(q[2]-y)**2,default=None)
    if q and math.dist(q[1:3],(x,y))<30: X,Y,z=q[1],q[2],q[3]
    else:
        n=[a for i_ in(-1,0,1) for j in(-1,0,1) for a in Z[(c,int(x//25)+i_,int(y//25)+j)]]
        n=[a for a in n if math.dist(a[:2],(x,y))<15]
        if n: X,Y=x,y; z=min(n,key=lambda a:math.dist(a[:2],(x,y)))[2]
        else: st['no height']+=1; X,Y,z=x,y,None
    n,d,mk=MARK(c,X,Y,z)
    if z is None and n!=1: st['unsure floor']+=1; continue
    if n==0: st['no ground']+=1; continue
    if mk<2: st['open air']+=1; continue
    if z is None: z=0
    hs=sorted((h for h in hubs if h[0]==c),key=lambda h:math.dist(h[1:3],(X,Y)))[:3]
    P=None
    for h in hs:
        P=walk(c,h[1:4],(X,Y,z))
        if P: break
    if not P: st['no way']+=1; out['|'.join(k)]={'fail':1,'t':sorted(T)[:2],'p':[c,X,Y,z]}; continue
    # back from the goal to the last stretch of open air (more than 12 yd of it)
    j=len(P)-1; gap=0; last=j
    while j>=0:
        if P[j][3]>=2: gap=0; last=j
        else:
            gap+=math.dist(P[j][:2],P[j+1][:2]) if j+1<len(P) else 0
            if gap>12: break
        j-=1
    L=sum(math.dist(P[a][:2],P[a+1][:2]) for a in range(last,len(P)-1))
    out['|'.join(k)]={'m':[c]+list(P[last][:3]),'len':round(L),'all':last==0,'t':sorted(T)[:2],'p':[c,X,Y,z],'end':round(math.dist(P[-1][:2],(X,Y)))}
    st['inside']+=1
json.dump(out,open('/tmp/caves%d.json'%part,'w')); print(part,st,len(hubs),round(time.time()-t0))
