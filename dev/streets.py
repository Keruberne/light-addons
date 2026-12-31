"""The ways out of the cities, worked out ahead with Polestar's walking router (GPL-3.0). Writes the STREETS block of Pathlight/Walk.lua."""
import re,math,json,sys,collections
from multiprocessing import Pool
A='/home/claude/build/Pathlight/'
F={int(m[1]):tuple(map(float,m[2].split(','))) for m in re.finditer(r'\[(145[3-8])\] = \{ ([^}]*) \}',open(A+'Routes.lua',encoding='utf8').read())}
# map: name, which side of a height is inside ("", ">100", "<20"), the ends: name, north, west
CITY={1454:('Orgrimmar','',[('the main gate',1375.5,-4370.4),('the west gate',1612.5,-3850.3),('the west gate',2126.8,-3581.1)]),
 1456:('Thunder Bluff','>100',[('the lifts',-1404.2,116.7),('the lifts',-1228.8,270.9),('the lifts',-926.7,45.8),('the lifts',-964.8,-116.5)]),
 1458:('the Undercity','<20',[('the lift and the ruins',1900,235)])}
SP=None
def starts(m):
    c,l,r,t,b=F[m]; cand=[]
    for line in open('/home/claude/src/polestar/forever-db/data/spawn.jsonl'):
        s=json.loads(line)
        if s['map']==c and b<s['x']<t and r<s['y']<l and s.get('z') is not None: cand.append((s['x'],s['y'],s['z']))
    side=CITY[m][1]
    if side: v=float(side[1:]); cand=[p for p in cand if (p[2]>v)==(side[0]=='>')]
    out=[]
    for p in cand:
        if all(math.dist(p,q)>14 for q in out): out.append(p)
    return int(c),out
def job(a):
    global E
    if 'E' not in globals():
        import nav; E=nav.engine()[0].eval(b'''function(m,x1,y1,z1,x2,y2) local ok,pts=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1,z=z1},{x=x2,y=y2},{profile="Horde"}) if not ok or not pts then return nil end local o={} for i,p in ipairs(pts) do o[#o+1]=("%.1f,%.1f,%.0f"):format(p.x,p.y,p.z or 0) end return table.concat(o," ") end''')
    c,p,e=a; s=E(c,p[0],p[1],p[2],e[0],e[1])
    return s and [tuple(map(float,q.split(','))) for q in s.decode().split()]
def dense(P,step=14):
    o=[P[0]]
    for p,q in zip(P,P[1:]):
        d=math.dist(p[:2],q[:2]); n=max(1,int(d//step))
        for k in range(1,n+1): o.append(tuple(p[i]+(q[i]-p[i])*k/n for i in range(3)))
    return o
def seg(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1]; L=dx*dx+dy*dy
    t=0 if L==0 else max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/L)); return math.dist(p[:2],(a[0]+dx*t,a[1]+dy*t))
def tree(paths,end):
    N={}; pos=[]; nxt=[]; left=[]
    key=lambda p:(round(p[0]/14),round(p[1]/14),round(p[2]/12))
    for P in sorted((dense(p) for p in paths),key=len,reverse=True):
        rem=[0]*len(P)
        for i in range(len(P)-2,-1,-1): rem[i]=rem[i+1]+math.dist(P[i][:2],P[i+1][:2])
        ids=[]
        for i,p in enumerate(P):
            k=key(p)
            if k in N: ids.append(N[k]); 
            else: N[k]=len(pos); ids.append(N[k]); pos.append(p); nxt.append(None); left.append(rem[i])
        for a,b in zip(ids,ids[1:]):
            if a!=b and nxt[a] is None and left[b]<left[a]: nxt[a]=b
    near=lambda i,j: math.dist(pos[i][:2],pos[j][:2])+3*abs(pos[i][2]-pos[j][2])
    for i in range(len(pos)): # merged places that lost their way on: to the closest one farther along
        if nxt[i] is None and left[i]>20:
            c=[j for j in range(len(pos)) if left[j]<left[i]-1 and near(i,j)<45]
            if c: nxt[i]=min(c,key=lambda j:near(i,j))
    aim=[]; up=[]
    for i in range(len(pos)):
        j=i; chain=[i]; best=i; lift=False
        while nxt[j] is not None and len(chain)<40:
            k=nxt[j]
            if abs(pos[k][2]-pos[j][2])>30: # a lift: up to it, then its other end
                if j==i: best=k; lift=True
                break
            chain.append(k); j=k
            if math.dist(pos[i][:2],pos[k][:2])>110: break
            if all(seg(pos[c],pos[i],pos[k])<=4.5 for c in chain): best=k
            elif len(chain)>12: break
        aim.append(best); up.append(lift)
    return pos,[-a-1 if l else a+1 for a,l in zip(aim,up)],left,nxt
if __name__=='__main__':
    out=['-- STREETS: the ways out of the cities (made by source/streets.py): map, name, inside, then for each end: name, north, west,','-- and its places: north, west, height, place to go for (less than 0: by a lift), yards left.','ns.Streets = {']
    for m,(name,side,ends) in CITY.items():
        c,S=starts(m); T=[]
        for e in ends:
            with Pool(3) as pool: R=pool.map(job,[(c,p,e[1:]) for p in S],chunksize=20)
            ok=[r for r in R if r]
            if not ok: print(m,e,'no way'); continue
            pos,aim,left,nxt=tree(ok,e); loose=sum(1 for i in range(len(pos)) if nxt[i] is None)
            print(name,e[0],'starts',len(S),'ways',len(ok),'places',len(pos),'loose',loose,'longest',round(max(left)),flush=True)
            T.append('\t\t{ "%s", %.0f, %.0f, "%s" },'%(e[0],pos[0][0] and e[1],e[2],';'.join('%d,%d,%d,%d,%d'%(round(p[0]),round(p[1]),round(p[2]),a,round(l)) for p,a,l in zip(pos,aim,left))))
        out.append('\t[%d] = { "%s", "%s", %d,\n%s\n\t},'%(m,name,side,c,'\n'.join(T)))
    out.append('}'); s=open(A+'Walk.lua',encoding='utf8').read(); i=s.find('-- STREETS:'); s=(s[:i] if i>=0 else s)+'\n'.join(out)+'\n'
    open(A+'Walk.lua','w',encoding='utf8').write(s); print('bytes',sum(map(len,out)))
