"""Pathlight's Roam.lua: strong named enemies out in the world, and where they walk. From CMaNGOS classic-db (GPL): see drops.py for what it needs."""
import re,math,collections,sys
src=open('drops.py').read(); a=src.index('ITEM=')
exec(src[:a].replace("'creature_loot_template','reference_loot_template','creature_template','item_template','creature'","'creature_template','creature','creature_movement','creature_movement_template'").split("def loot(t):")[0])
N={r['id']:r for r in rd('npc')}
CT={int(r['Entry']):r for r in T['creature_template']}
sp=collections.defaultdict(list)
for r in T['creature']:
    if int(r['id']): sp[int(r['id'])].append(r)
way=collections.defaultdict(list); wayT=collections.defaultdict(list)
for r in T['creature_movement']: way[int(r['Id'])].append((int(r['Point']),float(r['PositionX']),float(r['PositionY'])))
for r in T['creature_movement_template']:
    if int(r['PathId'])==0: wayT[int(r['Entry'])].append((int(r['Point']),float(r['PositionX']),float(r['PositionY'])))
cand=[]
for n,s in sp.items():
    c=CT.get(n); r=N.get(n)
    if not c or not r or not r.get('name') or len(s)>4 or any(int(x['map']) not in(0,1) for x in s): continue
    cand.append(n)
if __name__=='__main__' and '-look' in sys.argv:
    F=collections.defaultdict(list)
    for n in cand: F[int(CT[n]['Faction'])].append(n)
    for f,l in sorted(F.items(),key=lambda t:-len(t[1])): print(f,len(l),[(N[n]['name'],CT[n]['MaxLevel'],CT[n]['Rank']) for n in l[:4]])
# What attacks a Horde player on sight: monsters, no neutral animals, nobody of the Alliance's towns.
FOE={16,14,21,91,45,90,18,22,38,37,17,74,47,40,44,59,15,103,310,778,48,26,119,514,27,1434,28,46,76,93,24,109,134,370,39,413,60,62,130,87,70,20,30,49,73,152,131,72,1097,795,89,51,63,129,66,654,19,270,230,133,111,95,834,132,34,81,1394,54,67,82,554}
def thin(p,gap=45):
    o=[]
    for q in p:
        if all(math.dist(q,k)>=gap for k in o): o.append(q)
    return o
if __name__=='__main__' and '-look' not in sys.argv:
    out=[]
    for n in cand:
        c,r,s=CT[n],N[n],sp[n]
        rank=int(c['Rank']); name=r['name']; lv=r.get('level_max') or int(c['MaxLevel'])
        if int(c['Faction']) not in FOE or r.get('faction_template') not in FOE or not lv or re.search(r'[\t\n;]|Trigger|DND|Test|Spectral|Captured|^XT:',name): continue
        if rank==0 and (len(s)>2 or not re.match(r"[A-Z\"]",name)): continue
        for m in {int(x['map']) for x in s}:
            pts=[]; wide=0
            for x in s:
                if int(x['map'])!=m: continue
                w=sorted(way.get(int(x['guid']),[])) if int(x['MovementType'])>=2 else []
                if int(x['MovementType'])>=2 and not w: w=sorted(wayT.get(n,[]))
                pts+=[(float(x['position_x']),float(x['position_y']))]+[(a,b) for _,a,b in w]
                wide=max(wide,float(x['spawndist']) if int(x['MovementType'])==1 else 0)
            pts=thin(pts); span=max(math.dist(a,b) for a in pts for b in pts)
            kind='r' if rank in(2,4) else 'w' if len(s)==1 and span>60 or wide>=20 else 's'
            out.append((m,lv,name,'%d\t%d\t%s\t%d\t%s\t%d\t%s'%(m,lv,name,rank in(1,2,3),kind,round(wide),' '.join('%d,%d'%(round(a),round(b)) for a,b in pts))))
    out.sort()
    s="-- Strong named enemies out in the world and where they walk. From CMaNGOS classic-db (GPL), made by roam.py. GPL-3.0-only.\n-- Continent, level, name, elite, r: a rare one, w: walks about, s: stays; how far it strays, places (north, west).\nlocal _, ns = ...\nns.RoamText = [==[\n"+'\n'.join(o[3] for o in out)+'\n]==]\n'
    open('Pathlight/Roam.lua','w').write(s); print(len(out),'enemies',len(s),'bytes',collections.Counter(o[3].split('\t')[4] for o in out))
    print([o[1:3] for o in out if o[0]==1 and 10<=o[1]<=32])
