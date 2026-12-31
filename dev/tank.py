"""Encounterlight's Data.lua from tips.txt, with the bosses' npc ids from Polestar's game data (GPL-3.0)."""
import json,collections
P='/home/claude/src/polestar/'; T='/home/claude/build/Encounterlight/'
N=collections.defaultdict(list)
for l in open(P+'forever-db/data/npc.jsonl'):
    r=json.loads(l); N[r.get('name')].append(r['id'])
SP=collections.defaultdict(set)
for l in open(P+'forever-db/data/spawn.jsonl'):
    r=json.loads(l)
    if r['kind']=='npc': SP[r['id']].add(r['map'])
R={}
for l in open(T+'source/roles.txt'):
    if l[0]!='#': n,start,h,s=l.rstrip('\n').split('|'); R[int(n)]=(start,h,s)
def roles(n): return [k+'\t'+v for k,v in zip('HS',R[n][1:]) if v] if n else []
nb=0; out=[]; miss=[]; maps={}; cur=None
for l in open(T+'source/tips.txt'):
    l=l.rstrip('\n')
    if not l or l[0]=='#': continue
    k,v=l[0],l[2:].strip()
    if k in 'BD': out+=roles(nb if out and out[-1][0] not in 'DIT' else 0)
    if k=='B': nb+=1; assert v.lstrip('*&').lower().startswith(R[nb][0].lstrip('*').lower()),(nb,v)
    if k=='B':
        name,enc,kind=(v.split('|')+['',''])[:3]; ids=[]
        for n in name.replace('&','').split(';'):
            star='*' if n[0]=='*' else ''; n=n.lstrip('*')
            i=N.get(n,[]); ids+= [star+str(x) for x in i]
            if not i and not enc: miss.append((cur,n))
            for x in i: maps.setdefault(cur,collections.Counter()).update(SP[x])
        v='\t'.join([name.replace('*',''),enc,kind,','.join(ids)])
    elif k=='D': cur=v.split('|')[0]; v='\t'.join((v.split('|')+[''])[:5])
    assert '\t' not in v or k in 'BD'; out.append(k+'\t'+v)
out+=roles(nb); assert nb==len(R); 
for l in open(T+'source/raids.txt'):
    l=l.rstrip('\n')
    if not l or l[0]=='#': continue
    k,v=l[0],l[2:]
    if k=='B':
        name,enc,kind,more=(v.split('|')+['','',''])[:4]; more,kind=(kind,'') if kind[:1]==';' else (more,kind); assert kind in('','opt'); ids=N.get(name,[]); v='\t'.join([name+more,enc,kind,','.join(map(str,ids))])
    elif k=='D': v='\t'.join((v.split('|')+[''])[:5])
    elif k=='K': c,t=v.split('|'); assert all(x in 'WARRIOR PALADIN HUNTER ROGUE PRIEST SHAMAN MAGE WARLOCK DRUID'.split() for x in c.split(',')); v=c+'\t'+t
    assert k in 'DITBWCAYOHSK' and ('\t' not in v or k in 'BDK'),l
    out.append(k+'\t'+v)
s='\n'.join(out); assert ']==]' not in s
open(T+'Data.lua','w').write('-- Made by source/tank.py from source/tips.txt.\nlocal _, ns = ...\n-- D name, map ids, levels, F checked against a Forever guide or O from the original game, other names. I before you start,\n-- T trash. B names, encounter ids, kind, npc ids; then W the way, C be careful, A what it does, Y what the tank does,\n-- H a healer, S who does damage. {you} is the tank. In raids Y is the main tank,\n-- O the off tank, K a line for some classes. D with R: a raid.\nns.Text = [==[\n'+s+'\n]==]\n')
if __name__=='__main__':
    print(len(s),'bytes; no id:',miss); print({k:dict(v) for k,v in maps.items()})
