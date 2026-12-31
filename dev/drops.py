"""Lootlight's Drops.lua: which enemies drop an item, where they are and how often.
First what players counted in Forever (Polestar's recordings), then the original game (CMaNGOS classic-db, GPL; zones from pfQuest, MIT).
Needs /home/claude/cm/d/c.sql (Full_DB of github.com/cmangos/classic-db, unpacked) and /home/claude/cm/pfQuest (github.com/shagu/pfQuest)."""
import json,re,collections,os,sys
P='/home/claude/src/polestar/'; CM='/home/claude/cm/'
rd=lambda f:[json.loads(l) for l in open(P+'forever-db/data/'+f+'.jsonl')]
TAB=('creature_loot_template','reference_loot_template','creature_template','item_template','creature')
rows={t:[] for t in TAB}; cols={}
def split(s): # one INSERT's values -> rows
    out,row,i,n=[],[],0,len(s)
    while i<n:
        c=s[i]
        if c=='(': row=[]; i+=1
        elif c==')': out.append(row); i+=1
        elif c in ', \n': i+=1
        elif c==';': break
        elif c=="'":
            j=i+1; b=[]
            while s[j]!="'" or s[j+1:j+2]=="'":
                if s[j]=='\\': j+=1
                elif s[j]=="'": j+=1
                b.append(s[j]); j+=1
            row.append(''.join(b)); i=j+1
        else:
            j=i
            while s[j] not in ',)': j+=1
            row.append(s[i:j]); i=j
    return out
sql=open(CM+'d/c.sql',encoding='utf8',errors='replace').read()
for t in TAB:
    a=sql.index('CREATE TABLE `%s`'%t); cols[t]=re.findall(r'^  `(\w+)`',sql[a:sql.index(';\n',a)],re.M)
    for m in re.finditer(r'INSERT INTO `%s`[^(]*?VALUES\s*(.*?);\n'%t,sql,re.S): rows[t]+=split(m[1]+';')
    assert rows[t] and len(rows[t][0])==len(cols[t]),t
T={t:[dict(zip(cols[t],r)) for r in rows[t]] for t in TAB}
def loot(t):
    d=collections.defaultdict(list)
    for r in T[t]: d[int(r['entry'])].append((int(r['item']),float(r['ChanceOrQuestChance']),int(r['groupid']),int(r['mincountOrRef']),int(r['maxcount'])))
    return d
CL,RL=loot('creature_loot_template'),loot('reference_loot_template')
memo={}
def odds(tab,e,key,deep=0): # -> item: how likely at least one is
    if (key,e) in memo: return memo[key,e]
    miss=collections.defaultdict(lambda:1.0); groups=collections.defaultdict(list)
    for r in tab.get(e,()): groups[r[2]].append(r)
    for g,l in groups.items():
        same=[r for r in l if g and r[1]==0]; rest=max(0,100-sum(abs(r[1]) for r in l)) if g else 0
        for i,c,_,least,most in l:
            p=(rest/len(same) if g and c==0 else abs(c))/100
            if least<0:
                if deep<6:
                    for j,q in odds(RL,-least,'r',deep+1).items(): miss[j]*=1-p*(1-(1-q)**max(1,most))
            else: miss[i]*=1-min(1,p)
    memo[key,e]={i:1-m for i,m in miss.items() if m<1}; return memo[key,e]
ITEM={int(r['entry']):r for r in T['item_template']}; NAME={r['id']:r.get('name') for r in rd('item')}
NPC={r['id']:r for r in rd('npc')}; CT={int(r['Entry']):r for r in T['creature_template']}
OWN={29,68,104,126,120,69,855,474,1494,1215,994} # on the Horde's side
FAR={'Elwynn Forest','Dun Morogh','Teldrassil','Loch Modan','Westfall','Darkshore','Redridge Mountains'} # no land for the Horde
# Where they live: the zone with most of them; a dungeon by its map.
ZN=dict((int(a),b.replace("\\'","'")) for a,b in re.findall(r'\[(\d+)\] = "([^"]+)"',open(CM+'pfQuest/db/enUS/zones.lua',encoding='utf8').read()))
Z=collections.defaultdict(collections.Counter)
now=None
for l in open(CM+'pfQuest/db/units.lua',encoding='utf8'):
    m=re.match(r'  \[(\d+)\] = \{',l)
    if m: now=int(m[1])
    m=re.match(r'\s+\[\d+\] = \{ [\d.]+, [\d.]+, (\d+), \d+ \}',l)
    if m and int(m[1]) in ZN: Z[now][ZN[int(m[1])]]+=1
DN={249:"Onyxia's Lair",409:'Molten Core',469:'Blackwing Lair',309:"Zul'Gurub",509:"Ruins of Ahn'Qiraj",531:"Temple of Ahn'Qiraj",533:'Naxxramas',30:'Alterac Valley'}
boss={}; D=None
for l in open('Encounterlight/Data.lua',encoding='utf8'):
    f=l.rstrip('\n').split('\t')
    if f[0]=='D' and len(f)>4:
        D='Wetlands Excavation Site' if f[1].startswith('Excavation') else f[1].split(':')[0]
        for x in re.findall(r'\d+',f[2]):
            if int(x): DN.setdefault(int(x),D)
    elif f[0]=='B' and D and len(f)>4:
        for x in re.findall(r'\d+',f[4]): boss[int(x)]=D
SPAWN=collections.Counter(); IN={}
for r in T['creature']:
    n,m=int(r['id']),int(r['map']); SPAWN[n]+=1
    if m in DN: IN[n]=DN[m]
UM={int(k):v for k,v in json.load(open('zones.json')).items()}; BOX=[r for r in rd('ui_map') if r['ui_map'] in UM]
for r in rd('spawn'): # enemies new in Forever
    if r['kind']!='npc': continue
    if r['id'] not in CT or not SPAWN[r['id']]: Z[r['id']]['?new']+=1
    if r['map'] in (0,1,2991) and Z[r['id']]['?new']:
        b=[b for b in BOX if b['map']==r['map'] and b['bottom']<=r['x']<=b['top'] and b['right']<=r['y']<=b['left']]
        if b: Z[r['id']][UM[min(b,key=lambda b:(b['top']-b['bottom'])*(b['left']-b['right']))['ui_map']]]+=1
for c in Z.values(): c.pop('?new',None)
def place(n): return boss.get(n) or IN.get(n) or (Z[n].most_common(1)[0][0] if Z.get(n) else '')
REC={int(n):v for n,v in json.load(open(P+'data/codex/recorded.json'))['drops'].items()}
src=collections.defaultdict(dict) # item -> enemy -> (chance or None, counted in Forever)
for n,c in CT.items():
    if not int(c['LootId']): continue
    for i,p in odds(CL,int(c['LootId']),'c').items():
        r=REC.get(n)
        # Players opened many of them and never saw it: gone in Forever.
        if r and r['windows']>=max(60,4/max(p,1e-6)) and str(i) not in r['items']: continue
        src[i][n]=(p*100,False)
for n,v in REC.items():
    for i,x in v['items'].items():
        if not x.get('trusted'): continue
        i=int(i); old=src[i].get(n)
        if x.get('chance'): src[i][n]=(x['chance'],True)
        elif not old: src[i][n]=(None,True)
def live(n): # an enemy one can meet
    r=NPC.get(n)
    if not r or not r.get('name') or re.search(r'[\t\n]|\]==\]|DND|\bTest\b|^\[',r['name']): return False
    return r.get('faction_template') not in OWN and (n in REC or n in boss or SPAWN[n]>0 or bool(Z.get(n)))
out,used,world,forever=[],{},0,0
for i,s in sorted(src.items()):
    it=ITEM.get(i); q=int(it['Quality']) if it else 1
    if not (NAME.get(i) or it) or q==0: continue
    s={n:v for n,v in s.items() if live(n)}
    if not s: continue
    kinds={}
    for n,(p,f) in s.items(): # the same name in the same place counts once: the best known
        k=(NPC[n]['name'],place(n)); o=kinds.get(k); v=(f and p is not None,p if p is not None else -1,n)
        if not o or v>o: kinds[k]=v
    best=max(v[1] for v in kinds.values())
    if i in (6470,6471) or it and int(it['class'])==7 and best<8: continue # hides, herbs and ore come another way
    if len(kinds)>=40 and best<4 or len(kinds)>=150 and sorted(v[1] for v in kinds.values())[-20]<4:
        if it and int(it['class'])==7: continue # pearls and gems: clams and ore
        lv=sorted(NPC[n].get('level_max') or 0 for n in s if NPC[n].get('level_max')); a,b=lv[len(lv)//20],lv[-1-len(lv)//20]
        out.append('%d\tw%d-%d'%(i,a,b)); world+=1; continue
    where=collections.Counter(k[1] for k in kinds if k[1]).most_common(1)
    if len(kinds)>=5 and best<1 and where and where[0][1]>=.8*sum(1 for k in kinds if k[1]): # anybody in one dungeon
        used[-1-len(used)]=('',where[0][0]); out.append('%d\tz%s'%(i,where[0][0])); continue
    L=list(kinds.values())
    if len(L)>8: # dropped by many: ordinary ones that there are enough of
        common=[v for v in L if not NPC[v[2]].get('rank') and max(SPAWN[v[2]],sum(Z[v[2]].values()) if v[2] in Z else 0)>=8]
        if len(common)>=2: L=common
        near=[v for v in L if place(v[2]) not in FAR]
        if len(near)>=2: L=near
    counted=[v for v in L if v[0]]
    L.sort(key=lambda v:(-v[1]*(1 if v[0] or not counted else .3),v[2]))
    top=L[0][1]; pick=[v for v in L if v[1]>=top*.25 or v[1]<0][:3]
    if pick[0][1]>=0 and pick[0][1]<.05: continue
    t=[]
    for f,p,n in pick:
        used[n]=(NPC[n]['name'],place(n)); forever+=f
        t.append('%d:%s%s'%(n,'' if p<0 else '%d'%round(p) if p>=9.5 else '%.1f'%max(p,.1),'' if f or p<0 else 'c'))
    out.append('%d\t%s%s'%(i,';'.join(t),';+' if len(L)>len(pick) else ''))
Zs=sorted({z for _,z in used.values() if z}); zi={z:k+1 for k,z in enumerate(Zs)}
out=[re.sub(r'\tz(.+)',lambda m:'\tz%d'%zi[m[1]],l) for l in out]; used={n:v for n,v in used.items() if n>0}
s="""-- Made by source/drops.py from the player counts in Polestar's game data, Copyright (C) the Polestar authors, GPL-3.0,
-- CMaNGOS classic-db, GPL, and pfQuest, Copyright (c) 2017-2021 Eric Mauser (Shagu), MIT licence.
local _, ns = ...
-- Item, who drops it and how often in percent ("c": as in the original game, not counted in Forever yet), "+": others too. w: from
-- all kinds of enemies of these levels, z: from all kinds in this place. All rarely.
ns.DropText = [==[

"""+'\n'.join(out)+'\n]==]\n-- Enemy, name, place.\nns.DropWho = [==[\n\n'+'\n'.join('%d\t%s\t%s'%(n,a,zi.get(z,'')) for n,(a,z) in sorted(used.items()))+'\n]==]\nns.DropPlaces = [==[\n\n'+'\n'.join('%d\t%s'%(k,z) for z,k in zi.items())+'\n]==]\n'
assert s.count(']==]')==3
t='/home/claude/build/.drops.%d'%os.getpid(); open(t,'w').write(s); os.replace(t,'Lootlight/Drops.lua')
print(len(out),'items',world,'world drops',len(used),'enemies',forever,'counted in Forever',len(s),'bytes; without a place',sum(not z for _,z in used.values()))
if '-why' in sys.argv:
    for i in map(int,sys.argv[2:]): print(i,NAME.get(i),ITEM.get(i,{}).get('Quality'),sorted(((v,NPC.get(n,{}).get('name'),live(n),place(n)) for n,v in src[i].items()),key=lambda t:-(t[0][0] or 0))[:5],len(src[i]))
elif len(sys.argv)>1:
    for l in out:
        i=int(l.split('\t')[0])
        if str(i) in sys.argv[1:] or (NAME.get(i) or '') in sys.argv[1:]: print(NAME.get(i),l,[used.get(int(x)) for x in re.findall(r'[\t;](\d+):',l)])
