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
# the game knows the item, but fetches what the food does a moment later
g.W.level=22; ns.db.mine=None
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',))
full=g.ITEMS[6290].tip; g.ITEMS[6290].price=1; g.ITEMS[6290].tip='Item Level 10\nSell Price: 18'
assert ns.Keep(g.LK(6290),20,False,False) is False; assert ns.Keep(g.LK(6290),20,False,False) is False
g.ITEMS[6290].tip='|cnGREEN_FONT_COLOR:'+full+' (1 Sec Cooldown)|r'; v=ns.Keep(g.LK(6290),20,False,False); print(v.act,strip(v.text)); assert v.act=='keep' and '5% more experience' in v.text
g.ITEMS[900091].tip='Item Level 10'; r=[ns.Keep(g.LK(900091),1,False,False) for _ in range(12)]; assert r[7] is False and r[8].act=='keep'
# only a part of the text at first: read again, and what was seen once is remembered
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',)); full=g.ITEMS[6290].tip; g.ITEMS[6290].price=1; g.ITEMS[6290].tip='Use: Restores 72 health over 18 sec. Must remain seated while eating.'; lua.execute('CLOCK=100 function GetTime() return CLOCK end LootlightAccount=LootlightAccount or {}')
K=lambda: (lambda v:(v.act,strip(v.text)))(ns.Keep(g.LK(6290),19,False,False))
print(K()); g.ITEMS[6290].tip=W; assert K()[0]=='go'; g.CLOCK=106; print(K()); assert K()==('keep','Eat it before you hunt: it makes you well fed')
g.ITEMS[6290].tip=full; g.CLOCK=112; assert '5% more experience' in K()[1]; g.ITEMS[6290].tip='Use: Restores 72 health over 18 sec.'; g.CLOCK=900; ns.db.mine=None; assert g.LootlightAccount.xp[6290]==5
print('food ok')
