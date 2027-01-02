"""Encounterlight's Faces.lua: what each boss looks like, for the journal. Needs /home/claude/cm/d/c.sql, as drops.py. Bosses that are new in Forever have no picture there."""
import re
s=open('skins.py').read(); exec(s[:s.index('fish=')])
ids=[int(x) for l in open('Encounterlight/Data.lua',encoding='utf8') if l.startswith('B\t') for x in re.findall(r'\d+',(l.rstrip('\n').split('\t')+['']*5)[4])]
M={int(r[I['Entry']]):next((int(r[I['ModelId%d'%k]]) for k in(1,2,3,4) if int(r[I['ModelId%d'%k]])),0) for r in rows('creature_template')}
o=['[%d]=%d'%(i,M[i]) for i in sorted(set(ids)) if M.get(i)]
open('Encounterlight/Faces.lua','w').write('-- Made by bossfaces.py from CMaNGOS classic-db (GPL): boss -> the number of its picture.\nlocal _, ns = ...\nns.Faces = {'+','.join(o)+'}\n'); print(len(o),'of',len(set(ids)))
