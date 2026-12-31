import json,re,math
R='../src/polestar/forever-db/data/'
npc={}
for l in open(R+'npc.jsonl'):
    if l.strip(): x=json.loads(l);npc[x['id']]=x.get('name')
by={}
for l in open(R+'spawn.jsonl'):
    if l.strip():
        r=json.loads(l)
        if r['kind']=='npc': by.setdefault((npc.get(r['id']),r['map']),[]).append((r['x'],r['y']))
s=open('Pathlight/Routes.lua').read()
t=s[s.index('ns.Taxi = {'):s.index('ns.Ships')]
D=[]
for m in re.finditer(r'\[(\d+)\] = \{ (\d+), ([-\d.]+), ([-\d.]+), (\d+), "([^"]*)", "([^"]*)"',t):
    p=by.get((m[7],int(m[2]))); D.append((min(math.dist((float(m[3]),float(m[4])),q) for q in p) if p else None,m[6],m[7]))
print('taxi',len(D),sorted(D,key=lambda a:-(a[0] or 1e9))[:10])
F={int(a):tuple(map(float,b.split(','))) for a,b in re.findall(r'\n\t\[(\d+)\] = \{ ([^}]*) \}',s[s.index('ns.F = {'):s.index('-- Flight points')])}
e=[];nod=[]
for l in s.split('\n'):
    g=l.split('\t')
    if len(g)>=12 and g[0] in('A','T','O','H') and g[8] and '|' in g[11]:
        who=g[11].split('|')[1]; mp=g[7]
        P=[tuple(map(float,p)) for p in re.findall(r'([-\d.]+),([-\d.]+)',g[8])]
        if mp[0]=='w': c=int(mp[1:].split(':')[0]);k='w'
        else:
            b=F.get(int(mp.rstrip('e')))
            if not b: nod.append(who);continue
            c=int(b[0]);k='e' if mp[-1]=='e' else 'l';P=[(b[3]+(b[4]-b[3])*y/100,b[1]+(b[2]-b[1])*x/100) for x,y in P]
        q=by.get((who,c))
        if not q: nod.append(who);continue
        e.append((round(min(math.dist(a,z) for a in P for z in q),1),k,who,mp,g[8][:30],len(q)))
print(len(e),'no data',len(nod),len(set(nod)))
for k in 'ewl':
    v=[a[0] for a in e if a[1]==k]; print(k,len(v),{t:sum(a>t for a in v) for t in(1,2,3,5,8,15,50)})
u=sorted(set(e),reverse=True); print([a for a in u if a[0]>15][:14]); print([a for a in u if 2<a[0]<=15][:25])
