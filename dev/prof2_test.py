import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I']); I[5635]=('Sharp Claw','',7,0,0,''); I[10940]=('Strange Dust','',7,12,0,'')
lua,g,ns,fire=mk('WARRIOR',18,I,{},())
lua.execute('''ME="Drak" function UnitName() return ME,"X" end function UnitClass() return ME=="Drak" and "Warrior" or "Druid", ME=="Drak" and "WARRIOR" or "DRUID" end LootlightAccount=nil
KN={[333]=75,[186]=75} C_SkillInfo={GetSkillLineInfoByID=function(l) if KN and KN[l] then return {rank=1,maxRank=KN[l]} end end}''')
ns.NoteSelf(); lua.execute('KN=nil'); ns.NoteSelf() # logging out: the game says nothing any more
c=dict(g.LootlightAccount.chars.items()); assert c['Drak-R-X'].skills[333]
ns['class']='DRUID'; lua.execute('ME="Testar" KN={[165]=150}')
v=ns.Keep(g.LK(10940),1); print(v.act,v.text); assert v.act=='send' and 'Drak' in v.text and 'Enchanting' in v.text and v.to.last=='X'
v=ns.Keep(g.LK(5635),1); assert v.act=='go' and 'Alchemy' in v.text
print(ns.OthersText()); assert 'Drak 18 (Enchanting, Mining)' in ns.OthersText()
print('prof2 ok')
