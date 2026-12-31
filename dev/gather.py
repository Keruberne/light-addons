"""Things to collect from the ground: every place they lie in, near where the route goes. "g": the arrow goes on from one to the next."""
import re,math,collections
# Places the data lacks (map percent), from https://outof.games/realms/forever/quest/1069-deepmoss-spider-eggs/
EXTRA={'Deepmoss Eggs':(1442,'52.4,74.2 52.7,73.7 52.9,71.1 53.2,74.7 53.4,72.6 53.6,75.7 53.8,74.3 54.3,72.9 54.6,73.5 61.0,64.1 61.4,48.7 62.2,63.1 63.1,59.2 70.5,45.8 75.9,45.9 76.3,53.7 76.4,43.7 77.5,52.5 77.8,45.2')}
def gather(out):
    from frames import rd,SP,ER,LV,w
    names=collections.defaultdict(list); npc=set()
    for r in rd('object'): names[r.get('name')].append(r['id'])
    for r in rd('npc'): npc.add(r.get('name'))
    L=out.split('\n'); n=0; more=0; seen={}; wide=0
    elite=[(q,r['name'],r.get('level_max') or 0) for r in rd('npc') if r.get('rank') in(1,2,4) and r.get('faction_template') and r.get('name') for q in SP[('npc',r['id'])]]
    for i,l in enumerate(L):
        if not l.startswith('O\t'): continue
        end=l[l.index(']==]'):] if ']==]' in l else ''
        f=l[:len(l)-len(end)].split('\t')
        if len(f)<15 or f[14] or f[13] or not f[7] or not f[8]: continue
        m=re.search(r'\(([^()]+)\)$',f[11]); who=m[1] if m else None
        if who not in names or who in npc: continue
        P=[tuple(map(float,p.split(',')[:2])) for p in f[8].split(';')]
        if f[7][0]=='w': c,mp=f[7][1:].split(':'); W=[(int(c),)+p for p in P]
        else:
            mp=f[7].rstrip('e'); b=(ER if f[7][-1]=='e' else LV).get(int(mp)) or ER.get(int(mp))
            if not b: continue
            W=[w(b,*p) for p in P]
        X=[w(ER[EXTRA[who][0]],*map(float,a.split(','))) for a in EXTRA[who][1].split()] if who in EXTRA else []
        A={p for k in names[who] for p in SP[('object',k)] if p[0]==W[0][0]}; A|={p for p in X if p[0]==W[0][0] and all(math.dist(p[1:3],q[1:3])>12 for q in A)}
        S={p for p in A if min(math.dist(p[1:3],q[1:]) for q in W)<400}
        if len(S)<4: continue
        S=sorted(S,key=lambda p:min(math.dist(p[1:3],q[1:]) for q in W))[:40]
        S+=[q for q in dict.fromkeys(W) if min(math.dist(p[1:3],q[1:]) for p in S)>25]
        # Further off, for when the near ones are empty: first the quiet ones, then those with an elite about.
        far=sorted((p for p in A if p not in S and min(math.dist(p[1:3],q[1:3]) for q in S)<1000),key=lambda p:min(math.dist(p[1:3],q[1:3]) for q in S))[:30]
        risk={}
        for p in far:
            for q,nm,lv in elite:
                if q[0]==p[0] and lv<63 and math.dist(p[1:3],q[1:3])<60: risk[p]='%s (%d, elite)'%(nm,lv); break
        f[7]='w%d:%s'%(W[0][0],mp); f[8]=';'.join('%g,%g'%(round(p[1],1),round(p[2],1)) for p in S); f[14]='g'
        pt=lambda l:';'.join('%g,%g'%(round(p[1],1),round(p[2],1)) for p in l)
        if far: f[8]+='!'+pt([p for p in far if p not in risk])+'!'+pt([p for p in far if p in risk])+('!'+collections.Counter(risk.values()).most_common(1)[0][0] if risk else ''); wide+=1
        L[i]='\t'.join(f)+end; n+=1; more+=len(S)-len(set(P)); seen[who]=(len(set(P)),len(S))
    print('further off for',wide); print('collected from the ground',n,'places more',more,dict(list(seen.items())[:12])); return '\n'.join(L)
