"""What materials are made from, by whom and from which skill: ns.MadeText, for Professionlight."""
import re,csv,glob
G='/home/claude/src/polestar/rust/tests/golden/*/input/sources/wago/1.60*/'
CRAFT=(129,164,165,171,185,186,197,202,333)
def made(text):
    """text: Professionlight/Data.lua. -> {item: (line, skill, spell, count, {item: n})}"""
    names={}; frm={}
    block=text[text.index('ns.Items = [==['):]
    for i,n,k in re.findall(r'^(\d+)\t([^\t\n]*)\t([a-z])\t',block,re.M): names[n]=int(i); frm[int(i)]=k
    out={}
    for m in re.finditer(r'\[(\d+)\] = \[==\[(.*?)\]==\]',text,re.S): # the routes' own crafts
        for l in m[2].split('\n'):
            f=l.split('\t')
            if f[0] in ('C','M') and len(f)>7 and f[4] in names:
                n=int(f[5]) or 1; ms={int(a):int(b) for a,b in re.findall(r'(\d+):(\d+)',f[6])}
                g={a:b/n for a,b in ms.items()}
                if names[f[4]] not in ms: out.setdefault(names[f[4]],(int(m[1]),int(f[1] or 0),int(f[3] or 0),1,g))
    line={}; skill={}; makes={}
    rd=lambda n:[r for p in glob.glob(G+n+'.csv') for r in csv.DictReader(open(p,encoding='utf8'))]
    for r in rd('SkillLineAbility'):
        if int(r['SkillLine']) in CRAFT: line[int(r['Spell'])]=int(r['SkillLine']); skill[int(r['Spell'])]=int(r['MinSkillLineRank'])
    for r in rd('SpellEffect'):
        if r['Effect']=='24' and int(r['EffectItemType']): makes[int(r['SpellID'])]=(int(r['EffectItemType']),max(1,int(float(r['EffectBasePointsF'] or 1))))
    for r in rd('SpellReagents'):
        s=int(r['SpellID'])
        if s not in line or s not in makes: continue
        it,n=makes[s]; ms={int(r['Reagent_%d'%k]):int(r['ReagentCount_%d'%k]) for k in range(8) if int(r['Reagent_%d'%k] or 0)>0}
        if it in frm and it not in out and ms and it not in ms: out[it]=(line[s],skill[s],s,n,{a:b/n for a,b in ms.items()})
    return out,names,frm
# Needed skill where the routes don't say it.
SKILL={4305:125,4339:175,14048:250,4377:125}
def text(data):
    o,names,frm=made(data); L=[]
    for i,(line,sk,spell,n,g) in sorted(o.items()):
        if frm[i]!='a' or not all(a in frm for a in g): continue # bars and leather come from gathering
        L.append('%d:%d:%d:%d:%s'%(i,line,SKILL.get(i,sk) or 1,spell,','.join('%d*%g'%(a,round(b,3)) for a,b in g.items())))
    print('can be made by oneself',len(L)); return ';'.join(L)
HIDES=(783,4232,4235,8169,8171)
def farm(d,place):
    """Where enemies that drop a material stand close together: item, then places like those of the gathering ones."""
    import math,json,collections
    from frames import rd,SP
    OWN={29,68,104,126,120,69,855,474,1494,1215,994}; N={r['id']:r for r in rd('npc')}
    REC=json.load(open('/home/claude/src/polestar/data/codex/recorded.json'))['drops']
    a=d.index('ns.Items = [=='); want=[int(x) for x in re.findall(r'^(\d+)\t[^\t\n]*\td\t',d[a:],re.M)]
    src=collections.defaultdict(dict)
    for r in rd('item_source'):
        if r['kind']=='npc': src[r['item']][r['id']]=r.get('chance') or 0
    L=[]
    for it in want:
        for n,v in REC.items():
            x=v['items'].get(str(it))
            if x and x.get('trusted') and x.get('chance'): src[it][int(n)]=x['chance']
        P=[]
        for n,ch in src[it].items():
            r=N.get(n)
            if not r or ch<8 or r.get('rank') or r.get('faction_template') in OWN or not r.get('level_max'): continue
            for q in SP[('npc',n)]:
                if q[0] in(0,1): P.append((q[0],q[1],q[2],ch/100,r))
        grid=collections.defaultdict(list)
        for p in P: grid[(p[0],int(p[1]//160),int(p[2]//160))].append(p)
        def near(p): return [q for i in(-1,0,1) for j in(-1,0,1) for q in grid.get((p[0],int(p[1]//160)+i,int(p[2]//160)+j),()) if math.dist(p[1:3],q[1:3])<150]
        best=sorted(((sum(q[3] for q in near(p)),k,p) for k,p in enumerate(P)),key=lambda x:(-x[0],x[1])); keep=[]; per=collections.Counter()
        for s,_,p in best:
            if s<2: break
            hi=p[4]['level_max']; b=(p[0],hi//4)
            if per[b]>=5 or any(k[2][0]==p[0] and math.dist(k[2][1:3],p[1:3])<450 for k in keep): continue
            keep.append((s,_,p)); per[b]+=1
        out=[]
        for s,_,p in keep:
            z=place(p[0],p[1],p[2])
            if not z: continue
            g=near(p); c=collections.Counter()
            for q in g: c[q[4]['name']]+=q[3]
            nm=c.most_common(1)[0][0]; G=[q[4] for q in g if q[4]['name']==nm]
            if re.search(r'[;|"]',nm): continue
            lo,hi=min(x.get('level_min') or x['level_max'] for x in G),max(x['level_max'] for x in G)
            out.append('%d;%.1f;%.1f;%d;%d;%d;%.1f;%s;;%d;%d;%d'%(z[0],z[1],z[2],hi,lo,hi,min(40,s*4),nm,p[0],round(p[1]),round(p[2])))
        if out: L.append('%d\t%s'%(it,'|'.join(out)))
    print('materials with places to farm',len(L),sum(map(len,L)),'bytes'); return L
def auction(place):
    from frames import rd,SP
    L=[]; seen=set()
    for r in rd('npc'):
        if (r.get('name') or '').startswith('Auctioneer') and r.get('faction_template') in(29,68,104,126,120,69,855,474,1494,1215,994) and SP[('npc',r['id'])]:
            c,x,y=SP[('npc',r['id'])][0]; z=place(c,x,y)
            if z and z[0] not in seen: seen.add(z[0]); L.append('%d;%d;%d;%d;%.1f;%.1f'%(c,round(x),round(y),*z))
    print('auction houses',L); return L
def nodes():
    """Ore, herbs and fishing pools: name, profession, skill, what they give, the gems players found in them."""
    import json,collections
    from frames import rd
    P='/home/claude/src/polestar/'
    src=open(P+'addon/Polestar/Core/NodeData.lua',encoding='utf8').read(); src=src[src.index('kindsSrc = [=[')+14:]; src=src[:src.index(']=]')]
    I={r['id']:r.get('name') for r in rd('item')}; ON=collections.defaultdict(list)
    for r in rd('object'): ON[r.get('name')].append(r['id'])
    R=json.load(open(P+'data/codex/recorded.json'))['objects']; L=[]
    for l in src.strip().split('\n'):
        name,line,need,_,_,items,_=l.split('|'); g=[int(x) for x in items.split(',') if x]; more=collections.Counter()
        for o in ON[name]:
            for i,x in R.get(str(o),{}).get('items',{}).items():
                if x.get('trusted') and int(i) not in g and int(i)!=5075 and (x.get('voters') or 0)>=3 and I.get(int(i)): more[int(i)]+=x['voters']
        more=[i for i,_ in more.most_common(4)] if line in('186','182') else []
        f=lambda L:','.join('%d:%s'%(i,I[i]) for i in L if I.get(i))
        if f(g): L.append('%s\t%s\t%s\t%s\t%s'%(name,line,need,f(g),f(more)))
    print('nodes',len(L)); [print('  ',x) for x in L if 'Vein' in x or 'Deposit' in x][:12]; return L
def dust():
    import json
    d=json.load(open('/home/claude/src/polestar/data/disenchant.json'))
    return ['%d:%d:%d:%d:%s'%(b['class'],b['quality'],*b['ilvl'],','.join('%d*%g*%d*%d'%(l['item'],l['chance'],l['min'],l['max']) for l in b['loot'])) for b in d['bands']],d['names']
def add(path,place):
    d=open(path,encoding='utf8').read()
    d=re.sub(r'\n-- What a material is made from.*?\nns\.MadeText = "[^"]*"\n','\n',d,flags=re.S)
    for h in HIDES: d=re.sub(r'^(%d\t[^\t\n]*\t)a\t'%h,r'\1s\t',d,flags=re.M)
    d=re.sub(r'\n-- Where enemies that drop.*\Z','\n',d,flags=re.S)
    d=d.rstrip('\n')+'\n-- Where enemies that drop a material stand close together: item; map, x, y, level, from, to, how good, who, -, continent, north, west.\nns.FarmText = [==[\n'+'\n'.join(farm(d,place))+'\n]==]\n-- Auction Houses: continent, north, west, map, x, y.\nns.AuctionText = "'+'|'.join(auction(place))+'"\n-- Ore, herbs and pools: name, profession, skill, what they give, what was found beside it.\nns.NodeText = [==[\n'+'\n'.join(nodes())+'\n]==]\n-- Disenchanting: weapon 2 or armor 4, quality, item level from, to, item*chance*from*to; the names.\nns.DustText = "'+';'.join(dust()[0])+'"\nns.DustNames = "'+';'.join('%s=%s'%x for x in dust()[1].items())+'"\n-- What a material is made from: item:profession:skill:recipe:material*how many of each.\nns.MadeText = "'+text(d)+'"\n'
    open(path,'w',encoding='utf8').write(d)
