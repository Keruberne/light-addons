"""Lootlight's Recipes.lua: what every material is used for. Forever's own recipes where Polestar has them (alchemy, cooking, first aid, mining);
for the other professions the original game's, from CMaNGOS classic-db (needs /home/claude/cm/d/c.sql, as drops.py), and MORE: new ones of Forever, looked up by hand.
No skill numbers: Forever has changed them."""
import re,csv,glob,collections
src=open('skins.py').read(); exec(src[:src.index('fish=')])
def cols(t): return {n:i for i,n in enumerate(re.findall(r'^\s*`(\w+)`',re.search(r'CREATE TABLE `%s` \((.*?)\n\)'%t,s,re.S)[1],re.M))}
CRAFT=(164,165,171,185,197,202,129,186,333); text=lambda v:re.sub(r"\\'|''","'",v[1:-1])
use=collections.defaultdict(lambda:collections.defaultdict(dict)) # item -> profession -> name: the skill, for the order
new=set(); G='/home/claude/src/polestar/rust/tests/golden/*/input/sources/wago/1.60*/'
def table(n):
    for f in glob.glob(G+n+'.csv'): yield from csv.DictReader(open(f,encoding='utf8'))
line={}; name={int(r['ID']):r['Name_lang'] for r in table('SpellName')}
for r in table('SkillLineAbility'): line[int(r['Spell'])]=(int(r['SkillLine']),int(r['TrivialSkillLineRankLow'] or 0))
for r in table('SpellReagents'):
    i=int(r['SpellID'])
    if i in line and line[i][0] in(129,171,185,186) and name.get(i):
        for k in range(8):
            if int(r['Reagent_%d'%k] or 0)>0: use[int(r['Reagent_%d'%k])][line[i][0]][name[i]]=line[i][1]
J=cols('spell_template'); P={r[0]:r for r in rows('spell_template')}
def teach(sp): # the spell that is learned by it
    r=P.get(sp)
    for k in(1,2,3):
        if r and r[J['Effect%d'%k]]=='36': return r[J['EffectTriggerSpell%d'%k]]
    return sp
prof={}
for t in('npc_trainer','npc_trainer_template'):
    c=cols(t)
    for r in rows(t):
        if int(r[c['reqskill']]) in CRAFT: prof[teach(r[c['spell']])]=(int(r[c['reqskill']]),int(r[c['reqskillvalue']]))
c=cols('item_template'); known=set()
for r in rows('item_template'):
    known.add(int(r[0]))
    if r[c['class']]=='9' and int(r[c['RequiredSkill']]) in CRAFT: prof[teach(r[c['spellid_1']])]=(int(r[c['RequiredSkill']]),int(r[c['RequiredSkillRank']]))
for i,(l,n) in prof.items():
    r=P.get(i)
    if not r or l in(129,171,185,186): continue
    for k in range(1,9):
        x=int(r[J['Reagent%d'%k]])
        if x>0: use[x][l][text(r[J['SpellName']])]=n
MORE={814:{197:{'Phoenix Bindings':125}}} # wowforever.wiki.fextralife.com and others, January 2027
for i,ls in MORE.items():
    for l,d in ls.items(): use[i][l].update(d)
out=[]
for i,ls in sorted(use.items()):
    part=[]
    for l,d in sorted(ls.items()):
        if len(d)>45: continue # thread, vials: for everything
        d=sorted(d,key=lambda n:(d[n],n)); assert not any(re.search(r'[\t;|\]]',n) for n in d); part.append('%d:%d:%s'%(l,len(d),'|'.join(d[:3])))
    if part: out.append('%d\t%s'%(i,';'.join(part)))
t='\n'.join(out)
open('Lootlight/Recipes.lua','w').write('-- Made by recipes.py from the data of Polestar (GPL-3.0) and CMaNGOS classic-db (GPL): material, then for each profession how many recipes and the first three.\nlocal _, ns = ...\nns.RecipeText = [==[\n'+t+'\n]==]\n')
print(len(out),'materials',len(t)//1024,'KB'); [print(x) for x in out if x.split('\t')[0] in('814','2318','6470','6471','774','2589','783','4337','5498')]
