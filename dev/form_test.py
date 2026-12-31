import runpy
T=runpy.run_path('loot_test.py'); mk=T['mk']; strip=T['strip']
H='INVTYPE_2HWEAPON'
I={1:('Stonewood Hammer',H,2,5,10,'(9.5 damage per second)\n+3 Stamina'),2:('Harpy Skinner','INVTYPE_WEAPON',2,15,15,'(9.6 damage per second)\n+3 Agility'),
3:('Shortsword','INVTYPE_WEAPON',2,7,15,'(9.6 damage per second)'),4:('Zhovur Axe',H,2,1,15,'(12 damage per second)'),5:('Good Dagger','INVTYPE_WEAPON',2,15,15,'(14.0 damage per second)\n+3 Agility'),
6:('Cat Ring','INVTYPE_FINGER',4,0,1,'+12 Agility'),7:('Bear Ring','INVTYPE_FINGER',4,0,1,'+11 Agility\n+2 Stamina'),8:('Hammer Two',H,2,5,10,'(9.9 damage per second)\n+3 Stamina\n+1 Agility')}
lua,g,ns,fire=mk('DRUID',19,I,{16:1},('Staves','Two-Handed Maces'))
for i,p in {2:1436,3:1484,4:1789}.items(): g.ITEMS[i].price=p
r,b=ns.Rewards(lua.table(*[lua.table(link=g.LK(i),count=1) for i in(3,2,4)])); t=[x.v.text for x in r.values()]; print(t)
assert 'not worth learning daggers' in t[1] and t[2].startswith('TAKE AND SELL') and 'Zhovur' in b.link
v=ns.Judge(g.LK(5)); print(v.text); assert v.kind=='up' and 'learn daggers first' in v.text
g.SK[3]='Daggers'; v=ns.Judge(g.LK(2)); print(v.kind,v.text); assert v.kind=='up' and v.slight and 'not as a bear' in v.text
v=ns.Judge(g.LK(8)); print(v.kind,v.text); assert v.kind=='up' and 'not as a' not in v.text
print('form ok')
