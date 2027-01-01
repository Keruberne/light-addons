"""The real way to every pass between zones, from the places round it, by Polestar's walking router. Writes Pathlight/Ways.lua.
Lines run into each other like a river: "x,y x,y>2,5" goes on at the 5th point of the 2nd line."""
import re,math,os,sys
from multiprocessing import Pool
import walk
S=open('Pathlight/Routes.lua').read()
P=[[float(v) for v in p.split(',')] for p in re.search(r'ns.PassText = "([^"]*)"',S)[1].split(';') if p]
SIDES=[]
for c,m,x,y,n,u,v,one in P:
    SIDES.append((int(c),int(m),x,y,u,v))
    if not one: SIDES.append((int(c),int(n),u,v,x,y))
from frames import ER,LV
def box(m): return ER.get(m) or LV.get(m)
F=None
def job(a):
    global F
    if not F:
        import nav; F=nav.engine()[0].eval(b'''function(m,x1,y1,x2,y2) local ok,p=pcall(Polestar_NavEngine.FindSync,m,{x=x1,y=y1},{x=x2,y=y2},{profile="Horde"})
 if not ok or not p then return nil end local o={} for i=1,#p do o[i]=("%.0f,%.0f"):format(p[i].x,p[i].y) end return table.concat(o," ") end''')
    i,c,x,y,u,v=a; r=F(c,x,y,u,v)
    return i,r and [tuple(map(float,q.split(','))) for q in r.decode().split()]
def seg(p,a,b):
    dx,dy=b[0]-a[0],b[1]-a[1]; l=dx*dx+dy*dy; t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dy)/l)) if l else 0
    return math.hypot(p[0]-a[0]-dx*t,p[1]-a[1]-dy*t),t
def thin(p,tol):
    if len(p)<3: return p
    d,k=max((seg(p[i],p[0],p[-1])[0],i) for i in range(1,len(p)-1))
    return [p[0],p[-1]] if d<=tol else thin(p[:k+1],tol)[:-1]+thin(p[k:],tol)
length=lambda p:sum(math.dist(a,b) for a,b in zip(p,p[1:]))
def dense(p,gap=10):
    o=[]
    for a,b in zip(p,p[1:]):
        n=max(1,int(math.dist(a,b)/gap)); o+=[(a[0]+(b[0]-a[0])*k/n,a[1]+(b[1]-a[1])*k/n) for k in range(n)]
    return o+[p[-1]]
if __name__=='__main__': # "python3 ways.py towns" works out the towns alone
    only='towns' in sys.argv; old=[l for l in open('Pathlight/Ways.lua').read().split('\n') if re.match(r'\d,-?\d+,-?\d+\t',l)] if only else []
    N={c:walk.nodes(c) for c in(0,1)}; jobs=[]; passes=len(SIDES); key=lambda c,x,y:'%d,%d,%d\t'%(c,math.floor(x+.5),math.floor(y+.5))
    for t in walk.T: SIDES.append((t[0],0,t[1],t[2],1e9,1e9)) # the outposts and towns with a flight master
    for i,(c,m,x,y,u,v) in enumerate(SIDES):
        if i>=passes: # from all round, near by
            Q=[q for q in N[c] if 60<math.dist(q,(x,y))<1700]+[(x+r*math.cos(a*math.pi/8),y+r*math.sin(a*math.pi/8)) for r in(220,420,750) for a in range(16)]
            jobs+=[(i,c,q[0],q[1],x,y) for q in Q]; continue
        if only: continue
        b=box(m)
        for q in N[c]:
            if b and not(b['bottom']<=q[0]<=b['top'] and b['right']<=q[1]<=b['left']): continue
            if 60<math.dist(q,(x,y))<4500: jobs.append((i,c,q[0],q[1],x,y))
    print(len(SIDES),'sides',len(jobs),'ways',flush=True)
    with Pool(2) as pool: R=pool.map(job,jobs,chunksize=20)
    out=[]; lines=pts=none=0
    towns={key(t[0],t[1],t[2]) for t in walk.T}; out=[l for l in old if l.split('\t')[0]+'\t' not in towns]
    for i,(c,m,x,y,u,v) in enumerate(SIDES):
        W=[]
        for k,r in R:
            if k!=i: continue
            if not r or len(r)<2 or math.dist(r[-1],(x,y))>60: none+=1; continue
            if any(math.dist(q,(u,v))<40 for q in r) and math.dist((x,y),(u,v))>90: continue # from the other side
            W.append(r)
        # Only where the straight line misleads.
        if not any(max(seg(q,r[0],r[-1])[0] for q in r)>60 for r in W): continue
        W.sort(key=length,reverse=True); kept=[]; full=[]
        for r in W:
            D=dense(r); cut=None
            for n,(fp,fd) in enumerate(full): # where it runs into one that is there
                near=[min(range(len(fp)-1),key=lambda k:seg(q,fp[k],fp[k+1])[0]) for q in D]
                off=[seg(q,fp[k],fp[k+1])[0] for q,k in zip(D,near)]
                j=len(D)
                while j and off[j-1]<=16: j-=1
                if j<len(D) and (cut is None or j<cut[0]): cut=(j,n,near[j]+1)
            if cut and cut[0]*10<60: continue
            own=thin(D[:cut[0]+1],9) if cut else thin(D,9)
            whole=own+(full[cut[1]][0][cut[2]:] if cut else [])
            kept.append(' '.join('%d,%d'%(round(a),round(b)) for a,b in own)+('>%d,%d'%(cut[1]+1,cut[2]+1) if cut else ''))
            full.append((whole,None)); pts+=len(own); lines+=1
        out.append('%d,%d,%d\t%s'%(c,math.floor(x+.5),math.floor(y+.5),';'.join(kept)))
    s="-- The way to each pass between zones, worked out ahead with Polestar's walking router. Copyright (C) 2026, GPL-3.0-only.\n-- Continent and pass, then lines of world places (north, west); \">2,5\": goes on at the 5th point of the 2nd line.\nlocal _, ns = ...\nns.Ways = [==[\n\n"+'\n'.join(out)+'\n]==]\n'
    open('Pathlight/Ways.lua','w').write(s); print('no way',none,'| passes with ways',len(out),'lines',lines,'points',pts,'bytes',len(s))
