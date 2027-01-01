"""Pathlight's Faces.lua: the model number of everybody Pathlight names, for the picture on its button. Needs /home/claude/cm/d/c.sql, as drops.py. Names that are new in Forever are not in it: the button keeps its sign for them."""
import re,collections
s=open('skins.py').read(); exec(s[:s.index('fish=')])
t=''.join(open(f'Pathlight/{f}.lua',encoding='utf8').read() for f in ('Routes','Travel','Stand','Walk','Engine','Roam'))
n=collections.defaultdict(list)
for r in rows('creature_template'):
    m=[int(r[I['ModelId%d'%k]]) for k in(1,2,3,4)]; m=[x for x in m if x]
    if m: n[re.sub(r"\\'|''","'",r[1][1:-1])].append((int(r[I['Entry']]),m[0]))
live=collections.Counter(r[1] for r in rows('creature'))
out=[]
for k,l in sorted(n.items()):
    if len(k)<3 or k not in t or len(k)<4 and not re.search(r'(?<![A-Za-z\'])'+re.escape(k)+r'(?![a-z\'])',t) or re.search(r'[:;\n\]]',k): continue
    out.append('%s:%d'%(k,max(l,key=lambda e:(live[str(e[0])],-e[0]))[1])) # of several with the name the one seen most
open('Pathlight/Faces.lua','w').write('-- Made by faces.py from CMaNGOS classic-db (GPL): who looks like what. Searched only when the button changes.\nlocal _, ns = ...\nlocal FACES = [[;'+';'.join(out)+''';]]
function ns.Face(name)
	local _, at = FACES:find(";" .. name .. ":", 1, true)
	return at and tonumber(FACES:match("^%d+", at + 1)) or nil
end
'''); print(len(out),'faces')
