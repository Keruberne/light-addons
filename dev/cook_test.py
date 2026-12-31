import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({5467:('Kodo Meat','',7,8,0,''),5469:('Strider Meat','',7,8,0,''),12204:('Heavy Kodo Meat','',7,8,0,''),5470:('Thunder Lizard Tail','',7,8,0,''),2678:('Mild Spices','',7,8,0,''),769:('Chunk of Boar Meat','',7,8,0,'')})
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',))
for i in I: g.ITEMS[i].price=7
lua.execute('RANK=58 C_SkillInfo={GetSkillLineInfoByID=function(l) return l==185 and {rank=RANK,maxRank=150} or nil end} LootlightAccount={chars={}} function UnitFactionGroup() return SIDE or "Horde" end')
def t(i): v=ns.Keep(g.LK(i),10,False,False); s=strip(v.text); print(I[i][0],'|',v.act,s); assert v.act=='keep'; return s
s=t(5467); assert 'Roasted Kodo Meat. You can learn it now: Wunna Darkmane, Bloodhoof Village. It gives points until skill 115 (you have 58)' in s
assert 'from skill 200 (you have 58)' in t(12204) or 'Feast' in t(12204); assert 'from skill 100' in t(5470); assert t(2678)=='For your Cooking'; assert 'You can cook it now' in t(769)
ns.db.uses=lua.eval('{Cooking={[5467]={"Roasted Kodo Meat"}}}'); s=t(5467); assert 'You can cook it now' in s and 'Wunna' not in s and 'until skill 115' in s
g.RANK=120; s=t(5467); assert 'Roasted Kodo Meat' in s or 'no more points' in s
ns.db.uses=None; s=t(5467); assert 'no more points' in s
g.RANK=58; g.SIDE='Alliance'; assert 'Wunna' not in t(5467)
print('cook ok')
