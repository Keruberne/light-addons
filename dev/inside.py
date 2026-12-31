"""Quests handed in inside a dungeon (only there), for Pathlight's Engine.lua. From Polestar's game data (GPL-3.0)."""
import json,collections,re
P='/home/claude/src/polestar/forever-db/data/'
rd=lambda f:[json.loads(l) for l in open(P+f+'.jsonl')]
sp={(r['kind'],r['id']) for r in rd('spawn')} # the data knows the places outside only: who has none there stands inside
end=collections.defaultdict(set)
for r in rd('quest_end'): end[r['quest']].add((r['kind'],r['id']))
s=open('/home/claude/build/Pathlight/Routes.lua',encoding='utf8').read()
used=set()
for sec in re.split(r'^(?=G\[")',s,flags=re.M):
    if 'cat = "Dungeon"' in sec.split('\n')[0]: used|=set(map(int,re.findall(r'^T\t(\d+)\t',sec,re.M)))
k=sorted(q for q in used if end[q] and not end[q]&sp)
T={r['id']:r.get('title') for r in rd('quest')}
line='local INSIDE = ",%s,"'%','.join(map(str,k))
f='/home/claude/build/Pathlight/Engine.lua'; e=open(f,encoding='utf8').read()
if re.search(r'^local INSIDE = .*$',e,re.M): e=re.sub(r'^local INSIDE = .*$',lambda m:line,e,flags=re.M)
else:
    a='local others = {} -- quest -> a step with the hand-in alone, or false\n'; assert e.count(a)==1
    e=e.replace(a,'-- Handed in inside a dungeon (inside.py): no way leads there without a group.\n'+line+'\nlocal function within() return IsInInstance and readable((IsInInstance())) and true or false end\n'+a)
    a='		if q and ready(q) then\n			local mine = false\n'; assert e.count(a)==1
    e=e.replace(a,'		if q and ready(q) and (ns.db.dungeons or within() or not INSIDE:find("," .. q .. ",", 1, true)) then\n			local mine = false\n')
open(f,'w',encoding='utf8').write(e)
if __name__=='__main__': print(len(k),[T[q] for q in k])
