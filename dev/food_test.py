import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
W='Use: Restores 72 health over 18 sec. Must remain seated while eating. If you spend at least 10 sec eating, you will become well fed and gain 2 Attack Power for 15 min.'
I.update({6290:('Brilliant Smallfish','',0,5,1,W+' Additionally, experience gained from kills is increased by 5%.'),900091:('Plain Fish','',0,5,1,'Use: Restores 72 health over 18 sec.'),900092:('Feast','',0,5,35,W+' Additionally, experience gained from kills is increased by 5%.')})
for cls in('DRUID','MAGE'):
    lua,g,ns,fire=mk(cls,22,I,{},('Staves',))
    for i in I: g.ITEMS[i].price=1
    lua.execute('LootlightAccount={chars={["Zug-R"]={name="Zug",class="Rogue",token="ROGUE",level=12,side="Horde",spec="combat",skills={},gear={}}}}')
    for i in(6290,900091,900092): v=ns.Keep(g.LK(i),4,False,False); print(cls,I[i][0],v.act,strip(v.text)); assert (v.act=='keep')==(i!=900091),v.act
    assert '5% more experience' in ns.Keep(g.LK(6290),4,False,False).text and 'from level 35' in ns.Keep(g.LK(900092),1,False,False).text
g.W.level=60; assert 'experience' not in ns.Keep(g.LK(6290),4,False,False).text
print('food ok')
