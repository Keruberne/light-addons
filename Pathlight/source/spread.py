"""Hunts the routes give one or a few places for, whose animals in truth live all over: spread.json."""
import re,math,json,collections
from frames import rd,SP,ER,LV,w
OB=collections.defaultdict(list)
for r in rd('quest_objective'): OB[r['quest']].append(r)
SRC=collections.defaultdict(list)
for r in rd('item_source'):
    if r['kind']=='npc': SRC[r['item']].append((r['id'],r.get('chance',0)))
QL={r['id']:r.get('level') or 99 for r in rd('quest')}
NPC={r['id']:r for r in rd('npc')}
def thin(pts,n=12):
    out=[pts[0]]
    while len(out)<n:
        p=max(pts,key=lambda p:min(math.dist(p,q) for q in out))
        if min(math.dist(p,q) for q in out)<250: break
        out.append(p)
    return out
L=open('Pathlight/Routes.lua').read().split('\n'); sec=''; res={}; rows=[]
for l in L:
    if l.startswith('G["'): sec=l[3:l.index('"]')]; lev='cat = "Leveling"' in l
    f=l.split('\t')
    if f[0]=='S': title=f[5]
    if f[0]!='O' or len(f)<15 or f[14] not in('','h') or f[13] or not f[1] or not f[2] or not f[7] or f[7][0]=='w' or not lev: continue
    m=int(f[7].rstrip('e')); b=(ER if f[7][-1]=='e' else LV).get(m)
    if not b: continue
    own=[w(b,*map(float,p.split(',')[:2])) for p in f[8].split(';')]
    ob=[o for o in OB[int(f[1])] if o['n']==int(f[2])]
    ids=set()
    for o in ob:
        if o['kind']=='npc': ids.add(o['target'])
        if o['kind']=='item':
            s=SRC[o['target']]; 
            if s: top=max(c for _,c in s); ids|={i for i,c in s if c>=top*.4}
    lv=int(QL.get(int(f[1]),99)); ids={i for i in ids if (NPC.get(i,{}).get('level_max') or NPC.get(i,{}).get('max_level') or 0)<=lv+2 and i not in (0,)}
    pts=[(q[1],q[2]) for i in ids for q in SP[('npc',i)] if q[0]==own[0][0]
         and b['bottom']<=q[1]<=b['top'] and b['right']<=q[2]<=b['left']]
    if len(pts)<12: continue
    near=sorted(min(math.dist(a,c) for j,c in enumerate(pts) if j!=i) for i,a in enumerate(pts))
    # how many of them stand far (300 yd) from every place the route gives
    out=sum(min(math.dist(p,o[1:]) for o in own)>300 for p in pts)/len(pts)
    span=max(math.dist(a,c) for a in pts for c in pts)
    rows.append((sec,title,f[11],len(pts),round(out,2),round(near[len(near)//2]),round(span),[NPC.get(i,{}).get('name') for i in ids][:4],f[1],f[2],f[7]))
    if out>=.6 and near[len(near)//2]>=45 and span>1500: res['|'.join((f[1],f[2],f[7]))]=(thin(pts),rows[-1])
NO={'5534','7721','3783'} # camps after all
if __name__=='__main__':
    for k,(p,r) in res.items(): print(k,'|',r[0][6:],'|',r[1][:30],'|',r[2][:45],'|',*r[3:8],len(p))
    print(len(res))
    for r in rows:
        if r[8]=='845': print(r)
    fr=lambda b,p:'%.4g,%.4g'%((p[1]-b['left'])/(b['right']-b['left'])*100,(p[0]-b['top'])/(b['bottom']-b['top'])*100)
    out={}
    for k,(p,r) in res.items():
        q,n,mp=k.split('|')
        if q not in NO: out[k]=[fr((ER if mp[-1]=='e' else LV)[int(mp.rstrip('e'))],a) for a in p]
    json.dump(out,open('spread.json','w'),indent=0); print(len(out),'written')
