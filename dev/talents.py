"""Writes Talentlight/Builds.lua from live.py."""
from live import CH,live,builds
FIRST={'DRUID':'feral','HUNTER':'beastmastery','WARLOCK':'affliction','MAGE':'frost','SHAMAN':'enhancement','PRIEST':'shadow','PALADIN':'retribution','ROGUE':'combat','WARRIOR':'arms'}
out=['-- Levelling builds for the live game (1.60.1.71309), in the order to pick. Written by talents.py and live.py. From Polestar\'s',
 '-- talents/forever/*.json, in part after ForeverDB\'s builds (https://foreverdb.net), Copyright (C) the Polestar authors,',
 '-- GPL-3.0-only; redone in December 2026 where the game had changed.',
 '-- T: the talents of each tree. B: key, name, tree. P: spell, up to which rank, highest rank, name, why.','local _, ns = ...','local B = {}','ns.Builds = B']
for c in sorted(CH):
    t,T=live(c); L=['T\t%d\t%s'%(k,';'.join(n for n,v in T.items() if v['tree']==k)) for k in(1,2,3)]
    for key,name,num,P,_ in sorted(builds(c),key=lambda b:(b[0]!=FIRST[c],b[0]!='bear',b[0]!='both')):
        L.append('B\t%s\t%s\t%d'%(key,name,num))
        L+=['P\t%d\t%d\t%d\t%s\t%s'%(T[n]['spell'],to,T[n]['max'],n,w) for n,to,w in P]
    out.append('B.%s = { %d, [==[\n%s\n]==] }'%(c,t,'\n'.join(L)))
open('Talentlight/Builds.lua','w',encoding='utf8').write('\n'.join(out)+'\n')
