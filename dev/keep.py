"""Lootlight's Keep.lua: which items quests want or start from, out of Polestar's game data (GPL-3.0)."""
import json,collections
D='/home/claude/src/polestar/forever-db/data/'
rd=lambda f:[json.loads(l) for l in open(D+f+'.jsonl')]
Q={r['id']:r for r in rd('quest') if r.get('title') and r.get('side')!=1}
want=collections.defaultdict(dict); starts=collections.defaultdict(list)
for r in rd('quest_objective'):
    if r['kind']=='item' and r['quest'] in Q: want[r['target']][r['quest']]=max(r.get('count') or 1,want[r['target']].get(r['quest'],0))
for r in rd('quest_start'):
    if r['kind']=='item' and r['quest'] in Q: starts[r['id']].append(r['quest'])
# What a quest has the player use without counting it (0): from the guides' own steps.
import re,glob
for p in glob.glob('/home/claude/src/polestar/forge/seed/guides/forever/**/*.guide',recursive=True):
    for i,q in re.findall(r'^\s*use (\d+) quest (\d+)',open(p).read(),re.M):
        if int(q) in Q: want[int(i)].setdefault(int(q),0)
for p in glob.glob('/home/claude/src/polestar/addon/Polestar_Guides*/Guides.lua'):
    for q,i in re.findall(r't = "use", quest = (\d+)[^}]*? item = (\d+)',open(p).read()):
        if int(q) in Q: want[int(i)].setdefault(int(q),0)
# Given for a quest and carried, not counted (Wowhead's item pages).
for i,q in ((5088,902),(6145,264),(11142,3921)): want[i].setdefault(q,0)
ALL=8589934770
used=sorted({q for v in want.values() for q in v}|{q for v in starts.values() for q in v})
c=lambda s:' '.join(s.replace('\t',' ').split())
items=['%d\t%s\t%s'%(i,';'.join('%d:%d'%e for e in sorted(want.get(i,{}).items())),','.join(map(str,sorted(set(starts.get(i,[])))))) for i in sorted(set(want)|set(starts))]
quests=[]
for q in used:
    v=Q[q]; r=v.get('races') or 0
    if r&ALL==ALL: r=0
    quests.append('\t'.join(map(str,[q,c(v['title']),v.get('level') or 0,v.get('min_level') or 0,v.get('classes') or '',r or '','r' if v.get('repeatable') else ''])))
# Materials and the professions that use them on the way to 300 or at a camp (Professionlight's own data).
mats=collections.defaultdict(set); P=open('/home/claude/build/Professionlight/Data.lua').read()
for m in re.finditer(r'\[(\d+)\] = \[==\[\n(.*?)\n\]==\]',P,re.S):
    for l in m[2].split('\n'):
        f=l.split('\t')
        if f[0] in 'CM':
            for i in re.findall(r'(\d+):\d+',f[6]): mats[int(i)].add(int(m[1]))
for l in re.search(r'CampText = \[==\[\n(.*?)\n\]==\]',P,re.S)[1].split('\n'):
    f=l.split('\t')
    for i in re.findall(r'(\d+):\d+',f[4]): mats[int(i)].add(int(f[0]))
for i in (2678,2692,3713): mats[i].add(185) # spices
# The game's own recipe table for Forever, as far as Polestar has it: alchemy, cooking, first aid and mining.
import csv
line={}
for f in glob.glob('/home/claude/src/polestar/rust/tests/golden/*/input/sources/wago/1.60*/SkillLineAbility.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')): line.setdefault(int(r['Spell']),int(r['SkillLine']))
for f in glob.glob('/home/claude/src/polestar/rust/tests/golden/*/input/sources/wago/1.60*/SpellReagents.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')):
        if line.get(int(r['SpellID'])) in (129,164,165,171,185,186,197,202,333):
            for k in range(8):
                if int(r['Reagent_%d'%k] or 0)>0: mats[int(r['Reagent_%d'%k])].add(line[int(r['SpellID'])])
# From which skill to which a material brings points on the way (what is made of it counts as well: linen, bolts, belts),
# and how many of it a camp wants.
import math
NAME={}
for r in rd('item'):
    if r.get('name'): NAME.setdefault(r['name'],r['id'])
use=collections.defaultdict(dict); made=[]; 
def span(i,l,a,b):
    o=use[i].get(l); n=(min(a,o[0]),max(b,o[1])) if o else (a,b); use[i][l]=n; return n!=o
for m in re.finditer(r'\[(\d+)\] = \[==\[\n(.*?)\n\]==\]',P,re.S):
    l=int(m[1])
    for x in m[2].split('\n'):
        f=x.split('\t')
        if f[0] in 'CM':
            r=[(int(i),int(n)) for i,n in re.findall(r'(\d+):(\d+)',f[6])]
            made.append((l,NAME.get(f[4]),int(f[5]),r))
            if f[0]=='C':
                for i,_ in r: span(i,l,int(f[1]),int(f[2]))
for _ in range(4):
    for l,y,_n,r in made:
        if y in use and l in use[y]:
            for i,_k in r: span(i,l,*use[y][l])
# Gems, pearls and the like, which the way up does not need but recipes do: the lowest and highest skill of those recipes
# (looked up at metabot.gg and wow.gg for Forever, December 2026). A recipe still gives points for a while after.
for i,ls in {774:{164:(30,80),202:(75,230)},818:{164:(35,155),202:(125,230)},1210:{164:(45,230),197:(60,150),165:(60,175),202:(120,205),333:(130,140)},
  1206:{164:(105,215),202:(120,175),165:(145,145)},1705:{164:(105,215),202:(145,200)},1529:{164:(150,250),165:(150,300),202:(160,265),197:(220,220)},
  3864:{164:(160,240),202:(175,260),165:(150,250),197:(165,165)},7909:{164:(175,270),202:(210,285),333:(245,245)},7910:{164:(195,300),202:(225,290),197:(260,280)},
  5498:{164:(45,175),165:(35,130),197:(60,125)},5500:{165:(150,250),197:(100,125),164:(115,135),333:(175,175)},3182:{197:(60,130),165:(135,250)},
  4461:{165:(130,140)},5785:{165:(145,165)},6470:{165:(60,125)},6471:{165:(80,115)},3577:{164:(125,290),197:(140,245),202:(150,150)},814:{202:(125,165),197:(125,125)}}.items():
    for l,(a,b) in ls.items(): mats[i].add(l); span(i,l,a,min(300,b+25))
camp=collections.defaultdict(dict)
for l in re.search(r'CampText = \[==\[\n(.*?)\n\]==\]',P,re.S)[1].split('\n'):
    f=l.split('\t')
    if int(f[1])>150 or int(f[0])==0: continue
    for i,n in re.findall(r'(\d+):(\d+)',f[4]):
        camp[int(i)][int(f[0])]=(int(n),f[2],f[7].replace(',','/'))
        for pl,y,c,r in made:
            if y==int(i):
                for x,k in r: camp[x][int(f[0])]=(math.ceil(int(n)*k/c),f[2],f[7].replace(',','/'))
useline='\n'+'\n'.join('%d\t%s\t%s'%(i,','.join('%d:%d:%d'%(l,a,b) for l,(a,b) in sorted(v.items())),','.join('%d:%d:%s:%s'%(l,n,w,z) for l,(n,w,z) in sorted(camp.get(i,{}).items()))) for i,v in sorted(use.items()))+'\n'
matline=''.join(';%d:%s'%(i,','.join(map(str,sorted(v)))) for i,v in sorted(mats.items()))+';'
assert ']==]' not in useline
s='-- Made by source/keep.py from the game data of Polestar, Copyright (C) the Polestar authors, GPL-3.0.\nlocal _, ns = ...\n-- Item, the quests that want it and how many, the quests it starts.\nns.WantText = [==[\n\n'+'\n'.join(items)+'\n]==]\n-- Quest, title, level, from level, classes, races, repeatable.\nns.QuestText = [==[\n\n'+'\n'.join(quests)+'\n]==]\n-- Material: the professions that use it (0: anybody, at a camp).\nns.MatText = "'+matline+'"\n'
import food,ally; s+=food.TEXT+ally.TEXT
s+='-- Material, from and to which skill it brings points, what a camp takes of it.\nns.UseText = [==['+useline+']==]\n'
lib={r['quest'] for r in rd('quest_end') if r['id'] in(211022,211033)}
books={}
for r in rd('quest_objective'):
    if r['quest'] in lib and r['kind']=='item' and r.get('count',1)==1: books[r['target']]=r['quest']
books.update({203754:79091,207972:79094,228132:84395,228133:84396,228134:84397,228135:84398,228136:84399,228138:84400,228140:84401,228141:84402})
for i in [i for i,q in books.items() if q in(79953,81951,82084)]: del books[i] # nobody takes these in Forever
print('library books',len(books))
s+='-- Library books: item -> its quest at the librarian.\nns.Books = {'+','.join('[%d]=%d'%b for b in sorted(books.items()))+'}\n'
assert s.count(']==]')==4; import os; t='/home/claude/build/.keep.%d'%os.getpid(); f=open(t,'w'); f.write(s); f.close(); os.replace(t,'/home/claude/build/Lootlight/Keep.lua'); print(len(s),'bytes',len(items),'items',len(quests),'quests')
