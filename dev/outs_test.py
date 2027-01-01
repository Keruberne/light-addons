"""Out of every cave, from each of its ends: the arrow never goes back and forth."""
import re,math,sys
src=open('cavebook_test.py').read().split('# the book: outside')[0]
exec(src)
ns.db.books=False; g.IN=True
lua.execute('G0={} function LEG(now) return (NS.Leg(W.x,W.y,W.c,G0,now)) end')
bad=0;n=0
for cid,t in ns.Caves.items():
    T=[tuple(map(int,p.split(','))) for p in t.split(';')]; up={p[2] for p in T}; m=ns.Mouths[cid]
    for i,p in enumerate(T,1):
        if i in up or len(T)<6: continue
        n+=1; W.c=m[1]; W.x,W.y=p[0],p[1]; lua.execute('G0={c=%d,outside=true,map=1,%f,%f}'%(m[1],m[2]+3000,m[3]+3000)); now=None; w=0
        ok=False
        for _ in range(900):
            now=g.LEG(now)
            if not now or not now.cave: ok=True; break
            d=math.dist((W.x,W.y),(now[1],now[2])); k=min(1,3/max(d,.1)); W.x+=(now[1]-W.x)*k; W.y+=(now[2]-W.y)*k
        if not ok: bad+=1; print('stuck in',cid,'from',p[:2],'at',round(W.x),round(W.y),now.key)
print('ways',n,'stuck',bad)
assert n>150 and not bad; print('outs ok')
