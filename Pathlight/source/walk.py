"""Real walking distances between places all over both continents, from Polestar's walking router,
packed as one letter for each pair (walk / straight line). Writes Pathlight/Walk.lua."""
import re,math,sys,heapq,json,os
from multiprocessing import Pool
sys.path.insert(0,'/home/claude/build')
from frames import ER,LV,w
T=[]
for l in open('Pathlight/Routes.lua'):
    m=re.match(r'\t\[(\d+)\] = \{ (\d+), (-?[\d.]+), (-?[\d.]+), (\d+), "([^"]+)"',l)
    if m: T.append((int(m[2]),float(m[3]),float(m[4]),m[6]))
P=[]
for l in open('Pathlight/Routes.lua'):
    p=l.split('\t')
    if p[0] in('A','T','O') and len(p)>8:
        for i in range(5,9):
            m=re.fullmatch(r'(\d+)(e?)',p[i]); 
            if m and re.match(r'-?[\d.]+,-?[\d.]+',p[i+1]):
                b=(ER if m[2] else LV).get(int(m[1])) or LV.get(int(m[1])) or ER.get(int(m[1]))
                if b:
                    for q in p[i+1].split(';')[:1]:
                        x,y=map(float,q.split(',')[:2]); P.append(w(b,x,y))
                break
SPACE=620
def nodes(c):
    N=[(t[1],t[2]) for t in T if t[0]==c]
    for q in P:
        if q[0]==c and all(math.dist(q[1:],n)>SPACE for n in N): N.append(q[1:])
    return N
def job(a):
    global F
    if 'F' not in globals():
        import nav; F=(nav.engine()[0]).eval(b'''function(m,x1,y1,x2,y2) local ok,pts=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1},{x=x2,y=y2},{profile="Horde"})
 if not ok or not pts then return nil end local d=0 for i=1,#pts-1 do local p,q=pts[i],pts[i+1] d=d+math.sqrt((p.x-q.x)^2+(p.y-q.y)^2) end return d end''')
    c,i,j,p,q=a; return c,i,j,F(c,p[0],p[1],q[0],q[1])
if __name__=='__main__':
    jobs=[]; NN={}
    for c in(0,1):
        N=NN[c]=nodes(c); s=set()
        for i,p in enumerate(N):
            o=sorted(range(len(N)),key=lambda j:math.dist(p,N[j]))[1:13]
            s|={(min(i,j),max(i,j)) for j in o}
        jobs+=[(c,i,j,N[i],N[j]) for i,j in sorted(s)]
        print('continent',c,'places',len(N),'pairs',len(s),flush=True)
    with Pool(2) as pool: R=pool.map(job,jobs,chunksize=40)
    print('no way for',sum(r[3] is None for r in R),'of',len(R))
    out=['-- Walking distances, worked out ahead with Polestar\'s walking router. Copyright (C) 2026, GPL-3.0-only.',
         '-- For each continent its places (world x, y), and one letter for each pair: how much longer the walk',
         '-- is than the straight line, from "0" (as long) in steps of a twentieth. "~": no way on foot found.','local _, ns = ...','ns.Walks = {']
    for c,N in NN.items():
        G=[[] for _ in N]
        for cc,i,j,d in R:
            if cc==c and d: d=max(d,math.dist(N[i],N[j])); G[i].append((j,d)); G[j].append((i,d))
        s=[]; far=0
        for i in range(len(N)):
            D={i:0}; h=[(0,i)]
            while h:
                d,u=heapq.heappop(h)
                if d>D[u]: continue
                for v,e in G[u]:
                    if d+e<D.get(v,1e9): D[v]=d+e; heapq.heappush(h,(d+e,v))
            for j in range(i):
                if j not in D: s.append('~'); far+=1; continue
                k=min(int(round((D[j]/math.dist(N[i],N[j])-1)*20)),77)
                s.append(chr(48+k) if k!=44 else chr(93))  # no backslash
        print('continent',c,'cut off',far,'letters',len(s))
        out.append('\t[%d] = { { %s },\n\t\t"%s" },'%(c,', '.join('%d, %d'%(round(a),round(b)) for a,b in N),''.join(s)))
    out.append('}')
    open('Pathlight/Walk.lua','w').write('\n'.join(out)+'\n'); print(os.path.getsize('Pathlight/Walk.lua'))
