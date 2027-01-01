"""Who gives leather without being called a beast: hydras, dragonkin, worgen, felhounds. Needs /home/claude/cm/d/c.sql, as drops.py. Writes the line SKINNED in Professionlight/UI.lua."""
import re
s=open('/home/claude/cm/d/c.sql',encoding='utf8',errors='replace').read()
c=re.findall(r'^\s*`(\w+)`',re.search(r'CREATE TABLE `creature_template` \((.*?)\n\)',s,re.S)[1],re.M); I={n:i for i,n in enumerate(c)}
VAL=r"(?:'(?:[^'\\]|\\.|'')*'|[^,()']+)"
def rows(t):
    for m in re.finditer(r'INSERT INTO `%s`[^V]*VALUES\s*(.*?);\n'%t,s,re.S):
        for r in re.finditer(r"\(((?:'(?:[^'\\]|\\.|'')*'|[^()'])*)\)",m[1]): yield [v.strip() for v in re.findall(VAL,r[1])]
fish={r[0] for r in rows('skinning_loot_template') if r[1]=='17057'} # those are gutted
ids=sorted({int(r[I['Entry']]) for r in rows('creature_template') if r[I['SkinningLootId']]!='0' and r[I['SkinningLootId']] not in fish and r[I['CreatureType']] not in('1','8')})
ids=sorted(set(ids)|{12940}) # seen in Forever: Vorsha the Lasher
p='Professionlight/UI.lua'; t=open(p).read()
t,n=re.subn(r'^local SKINNED = "[^"]*"',lambda m:'local SKINNED = " %s "'%' '.join(map(str,ids)),t,flags=re.M); assert n==1
open(p,'w').write(t); print(len(ids),'without being beasts;',12940 in ids)
