"""The ways inside caves, mines and crypts: from each mouth (caves.json) to the quest places within, worked out with Polestar's
walking router and laid together to a tree. Writes Pathlight/Caves.lua: for each mouth its points: x,y,the point before it (0: the
mouth itself),1 where the way bends. Takes some minutes: python3 tunnels.py"""
import sys,json,math,re,time,collections
sys.argv=['x','0','1']
src=open('cavescan.py').read(); exec(src[:src.index('places={}')]) # engine, heights, names
CV=json.load(open('caves.json')); MO=CV['mouths']
FIND=lua.eval(b'''function(m,x1,y1,z1,x2,y2,z2) local ok,pts=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1,z=z1},{x=x2,y=y2,z=z2},{profile="Horde"})
 if not ok or not pts then return "" end local o={} for i=1,#pts do local p=pts[i] o[i]=("%.1f,%.1f,%.1f"):format(p.x,p.y,p.z or 0) end return table.concat(o,";") end''')
SURF=lua.eval(b'''function(m,x,y) local b={} pcall(Polestar_NavEngine.FindSync,m,{x=x,y=y,z=0},{x=x+3,y=y+3,z=0},{profile="Horde"}) local n=Polestar_NavEngine.SurfacesAt(m,x,y,b) or 0 local o={} for i=1,n do o[i]=("%.1f:%d"):format(b[i],b[-i] or 0) end return table.concat(o," ") end''')
def surf(c,x,y): return [(float(a),int(b)) for a,b in (p.split(':') for p in SURF(c,x,y).decode().split())]
T=collections.defaultdict(set)
for l in s.split('\n'):
    f=l.split('\t')
    if len(f)>=15 and f[0] in 'ATONCW' and len(f[0])==1 and f[7] and f[8]:
        for p in f[8].split(';'): T[(f[7],p)].add(f[11])
def heights(k,c,x,y):
    cand=[q for t in T.get(k,()) for i in names(t) for q in SPZ[i] if q[0]==c and math.dist(q[1:3],(x,y))<30]
    if cand: q=min(cand,key=lambda q:math.dist(q[1:3],(x,y))); return q[1],q[2],[q[3]]
    n=[a for i in(-1,0,1) for j in(-1,0,1) for a in Z[(c,int(x//25)+i,int(y//25)+j)] if math.dist(a[:2],(x,y))<15]
    if n: return x,y,[min(n,key=lambda a:math.dist(a[:2],(x,y)))[2]]
    return x,y,[h for h,m in surf(c,x,y) if m>=2] or [h for h,m in surf(c,x,y)]
# The outer cave of the Wailing Caverns (63): from outside the router only knew a way over the roof and down a hole. From within it
# finds the true tunnel, so its ways are walked backwards. DOOR: the portal of a dungeon at the end of a cave.
BACK={63}; DOOR={63:(-740,-2214,18,-799.5,-2099.2)} # and the place the guides name for it: a hall on the way, a dead end
def back(c,q,m): # from a place inside out to the mouth, turned round
    best=None
    for z in q[2]:
        for z0,_ in surf(c,m[1],m[2]):
            r=FIND(c,q[0],q[1],z,m[1],m[2],z0).decode()
            P=[tuple(map(float,p.split(','))) for p in r.split(';')] if r else []
            if len(P)<2 or math.dist(P[-1][:2],m[1:])>8: continue
            d=sum(math.dist(a,b) for a,b in zip(P,P[1:]))
            if d<1200 and (not best or d<best[0]): best=(d,P[::-1])
    return best and best[1]
MORE={63:[(-620,-2375,28)]} # a library book at the far end
ways=collections.defaultdict(list); lost=[]; t0=time.time()
for m,q in DOOR.items():
    P=back(MO[m-1][0],(q[0],q[1],[q[2]]),MO[m-1])
    assert P; ways[m].append(P)
for m,l in MORE.items():
    for q in l:
        P=back(MO[m-1][0],(q[0],q[1],[q[2]]),MO[m-1]); assert P,q; ways[m].append(P)
for key,m in sorted(CV['places'].items()):
    mp,raw=key.split('|'); q=tuple(map(float,raw.split(',')[:2]))
    if mp[0]=='w': c=int(mp[1:].split(':')[0]); x,y=q
    else:
        b=frame(mp)
        if not b: continue
        c,x,y=w(b,*q)
    mc,mx,my=MO[m-1]
    if mc!=c: continue
    X,Y,zs=heights((mp,raw),c,x,y); best=None
    if m in BACK:
        P=back(c,(X,Y,zs),MO[m-1]) if math.dist((X,Y),MO[m-1][1:])>12 else None
        if P: ways[m].append(P)
        else: lost.append(key)
        continue
    for z0,_ in surf(c,mx,my):
        for z in zs:
            r=FIND(c,mx,my,z0,X,Y,z).decode()
            P=[tuple(map(float,p.split(','))) for p in r.split(';')] if r else []
            if len(P)<2 or math.dist(P[-1][:2],(X,Y))>6: continue
            d=sum(math.dist(a,b) for a,b in zip(P,P[1:]))
            if d<1200 and (not best or d<best[0]): best=(d,P)
    if best: ways[m].append(best[1])
    else: lost.append(key)
print('found',sum(map(len,ways.values())),'lost',len(lost),'seconds',round(time.time()-t0)); print(lost[:20])
STEP,NEAR=12,5
out=[]; total=0
for m in sorted(ways):
    N=[] # x,y,z,before,bend
    for P in sorted(ways[m],key=len):
        pts=[(P[0],1)]
        for a,b in zip(P,P[1:]):
            n=int(math.dist(a[:2],b[:2])//STEP)
            pts+=[(tuple(a[i]+(b[i]-a[i])*k/(n+1) for i in range(3)),0) for k in range(1,n+1)]+[(b,1)]
        at=0
        if not N: N.append([*pts[0][0],0,1])
        fresh=False
        for p,bend in pts[1:]:
            hit=None
            if not fresh: # along what is there already, as long as it lies on it
                d=[(math.dist(p[:2],q[:2]),i) for i,q in enumerate(N) if abs(q[2]-p[2])<5]; d=min(d,default=(99,0))
                if d[0]<NEAR: hit=d[1]
            if hit is not None: at=hit; continue
            if not fresh: N[at][4]=1; fresh=True
            N.append([*p,at+1,bend]); at=len(N)-1
    total+=len(N); out.append('\t[%d] = "%s",'%(m,';'.join('%d,%d,%d,%d'%(round(a),round(b),f,e) for a,b,_,f,e in N)))
open('Pathlight/Caves.lua','w').write('-- The ways inside caves (made by source/tunnels.py with Polestar\'s walking router). Copyright (C) 2026, GPL-3.0-only.\n-- For each mouth of ns.Mouths: north, west, the point before this one on the way in (0: the mouth), 1 where the way bends.\nlocal _, ns = ...\nns.Caves = {\n'+'\n'.join(out)+'\n}\n-- The portal of a dungeon at the end of such a cave, and the place on the map that stands for it.\nns.Doors = {\n'+''.join('\t[%d] = { %d, %d, %g, %g },\n'%(m,q[0],q[1],q[3],q[4]) for m,q in sorted(DOOR.items()))+'}\n')
print('caves',len(ways),'points',total,'bytes',len(open('Pathlight/Caves.lua').read()))
