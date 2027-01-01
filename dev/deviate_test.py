"""Scales that only special patterns ask for: what for, and not once the skill is past them."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
I.update({6471:('Perfect Deviate Scale','',7,6,0,''),6470:('Deviate Scale','',7,6,0,'')})
lua,g,ns,fire=mk('DRUID',23,I,{},('Staves',))
def k(i,r): lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(l) return l==165 and {rank=%d,maxRank=150} or nil end}'%r); v=ns.Keep(g.LK(i),2,False); print(r,v.act,v.text); return v
v=k(6471,82); assert v.act=='keep' and 'Gloves (2 of them, skill 80) and Belt (10, skill 90)' in v.text
assert 'a cloak (8 of them, skill 65)' in k(6470,82).text
assert 'outgrown' in k(6471,145).text
print('deviate ok')
