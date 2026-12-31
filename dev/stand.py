"""Writes Pathlight/Stand.lua: exactly where the people of the routes stand, how high, and whether that is upstairs."""
import re,math,json,collections,sys
sys.path.insert(0,'/home/claude/build')
from frames import rd,ER,LV,w
import nav
lua,g=nav.engine()
LAY=lua.eval(b'''function(m,x,y,z) local b={} local n=Polestar_NavEngine.SurfacesAt(m,x,y,b) if not n or n==0 then pcall(Polestar_NavEngine.FindSync,m,{x=x,y=y,z=z},{x=x+3,y=y+3,z=z},{profile="Horde"}) n=Polestar_NavEngine.SurfacesAt(m,x,y,b) or 0 end
 local o={} for i=1,n do o[i]=("%.1f:%d"):format(b[i],b[-i] or 0) end return table.concat(o," ") end''')
SP=collections.defaultdict(list); names=collections.defaultdict(set)
for k in('npc','object'):
    for r in rd(k):
        if r.get('name'): names[r['name']].add((k,r['id']))
for r in rd('spawn'):
    if r['map'] in(0,1): SP[(r['kind'],r['id'])].append((r['map'],r['x'],r['y'],r.get('z')))
want=collections.defaultdict(set); prey=set()
for l in open('Pathlight/Routes.lua',encoding='utf8'):
    f=l.rstrip('\n').split('\t')
    if len(f)>=15 and f[0] in('A','T','O','C','H') and f[7] and f[8] and ';' not in f[8]:
        who=f[11].split('|')[-1]
        if f[0]=='O' and who not in names: # someone to kill, who lives in one place
            m=re.search(r'\(([^()]+)\)$',f[11]) or re.match(r'Kill (.+?)(?: x\d+)?$',f[11]); who=m[1] if m else ''
            if sum(len(SP[i]) for i in names.get(who,()))!=1: continue
            prey.add(who)
        if who not in names: continue
        x,y=map(float,f[8].split(',')[:2])
        if f[7][0]=='w': p=(int(f[7][1:].split(':')[0]),x,y)
        else:
            m=int(f[7].rstrip('e')); b=ER.get(m) if f[7][-1]=='e' else LV.get(m) or ER.get(m)
            if not b: continue
            p=w(b,x,y)
        want[who].add(p)
for m in re.finditer(r'^\t\[\d+\] = \{ (\d+), (-?[\d.]+), (-?[\d.]+), \d+, "[^"]*", "([^"]+)"',open('Pathlight/Routes.lua',encoding='utf8').read(),re.M): want[m[4]].add((int(m[1]),float(m[2]),float(m[3])))
out={}; st=collections.Counter(); off=[]; ups=[]
for who,P in sorted(want.items()):
    for p in P:
        c=[q for i in names[who] for q in SP[i] if q[0]==p[0] and math.dist(q[1:3],p[1:])<15]
        if not c: st['not found close by']+=1; continue
        q=min(c,key=lambda q:math.dist(q[1:3],p[1:])); off.append(math.dist(q[1:3],p[1:])); up=False
        if q[3] is not None:
            L=[(float(a),int(b)) for a,b in (t.split(':') for t in LAY(q[0],q[1],q[2],q[3]).decode().split())]
            low=[h for h,a in L if 4.5<=q[3]-h<=25 and a!=1 and not -1.5<h<.7] # not a dock over water
            if low and any(abs(h-q[3])<2.5 for h,_ in L): up=True; ups.append((who,q[0],round(q[1]),round(q[2]),q[3],L))
        out.setdefault(who,set()).add(q+(up,)); st['found']+=1
off.sort(); print(dict(st),'off by: half under %.1f yd, worst tenth over %.1f'%(off[len(off)//2],off[int(len(off)*.9)]))
print('hunted',len(prey),'of them upstairs',sorted({u[0] for u in ups}&prey)); print('upstairs',len(ups)); [print('  ',*u) for u in ups]
L=['-- Exactly where the people of the routes stand: continent, world x and y, height, and u for upstairs.','-- From Polestar\'s spawn data and walking map, Copyright (C) the Polestar authors, GPL-3.0. Written by stand.py.','local _, ns = ...','ns.StandText = [==[','']
for who,S in sorted(out.items()):
    L.append(who+'\t'+';'.join('%d,%g,%g,%s%s'%(a,x,y,'' if z is None else '%g'%z,',u' if u else '') for a,x,y,z,u in sorted(S,key=str)))
L.append(']==]'); open('Pathlight/Stand.lua','w',encoding='utf8').write('\n'.join(L)+'\n')
import os; print(len(out),'people',os.path.getsize('Pathlight/Stand.lua'),'bytes'); print([l for l in L if l.startswith('Dendrite')])
