"""Cooking ingredients that no recipe a Horde player can get asks for: ns.AllyFood for Lootlight. Recipes and materials from the game's own
tables (food.py); who sells, gives or drops the recipe from CMaNGOS classic-db (see drops.py for what it needs)."""
import csv,glob,re,collections,json
import food
src=open('drops.py').read(); a=src.index('ITEM=')
exec(src[:a].replace("TAB=('creature_loot_template','reference_loot_template',","TAB=('npc_vendor','npc_vendor_template','quest_template','npc_trainer','npc_trainer_template','creature_loot_template','reference_loot_template',"))
got={l.split('|')[0].lower() for l in food.SRC.split('\n')}
every=collections.defaultdict(set) # item -> recipes of any profession that ask for it
for f in glob.glob(food.B+'SkillLineAbility.csv'):
    for r in csv.DictReader(open(f,encoding='utf8')):
        for i in food.rea.get(int(r['Spell']),[]): every[i].add((int(r['SkillLine']),food.nm.get(int(r['Spell']))))
CT={int(r['Entry']):r for r in T['creature_template']}
IT=collections.defaultdict(list)
for r in T['item_template']: IT[r['name'].lower()].append(int(r['entry']))
ALLY={11,12,55,57,64,79,80,84,122,123,124,875,1078,1076,1077,53,56,148,150,1600,1575,371,149,151}
vend=collections.defaultdict(set)
for r in T['npc_vendor']: vend[int(r['item'])].add(int(r['entry']))
tv=collections.defaultdict(set)
for r in T['npc_vendor_template']: tv[int(r['entry'])].add(int(r['item']))
for n,c in CT.items():
    for i in tv.get(int(c['VendorTemplateId']),()): vend[i].add(n)
drop=collections.defaultdict(set)
for n,c in CT.items():
    if int(c['LootId']):
        for i,p in odds(CL,int(c['LootId']),'c').items():
            if p>.0005: drop[i].add(n)
teach={int(r['spell']) for t in('npc_trainer','npc_trainer_template') for r in T[t]}
only={}
for s in food.sla:
    n=food.nm.get(s)
    if not n or s not in food.rea or n.lower() in got: continue
    ids=IT.get('recipe: '+n.lower(),[])
    if not ids: continue # new in Forever, or taught: not known, so nothing is claimed
    sellers=[(CT[v]['Name'],int(CT[v]['Faction'])) for i in ids for v in vend[i] if v in CT]
    quests=[(q['Title'],int(q['RequiredRaces'])) for q in T['quest_template'] for i in ids if str(i) in [q['RewItemId%d'%k] for k in range(1,5)]+[q['RewChoiceItemId%d'%k] for k in range(1,7)]]
    d={CT[v]['Name'] for i in ids for v in drop[i]}
    ally=(sellers or quests) and all(f in ALLY for _,f in sellers) and all(r and not r&178 for _,r in quests) and not d
    print('%-28s %s'%(n,'ALLIANCE' if ally else 'open'),sellers[:4],quests,sorted(d)[:3])
    if ally: only[n]=s
out={}
for n,s in only.items():
    for i in food.rea[s]:
        if all(l==185 and m in only for l,m in every[i]): out.setdefault(i,[]).append(n)
NAME={r['id']:r.get('name') for r in rd('item')}
print({NAME.get(i):v for i,v in out.items()})
TEXT='-- Cooking ingredients whose every recipe is sold and given to the Alliance alone: item, the recipe. Made by ally.py.\nns.AllyFood = {\n'+''.join('\t[%d] = "%s",\n'%(i,v[0]) for i,v in sorted(out.items()))+'}\n'
if __name__=='__main__': print(TEXT)
