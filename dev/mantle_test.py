"""Cloth that is only a little better is not advised to a druid who is hit; a healer still gets it."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; GI=dict(T['I'])
GI[95]=('Cloth Mantle','INVTYPE_SHOULDER',4,1,18,'30 Armor\n+2 Stamina\n+4 Intellect\nEquip: Restores 1 mana per 5 sec.'); GI[96]=('Shoulder Pads','INVTYPE_SHOULDER',4,2,19,'60 Armor')
GI[97]=('Leather Mantle','INVTYPE_SHOULDER',4,2,18,'58 Armor\n+1 Stamina\n+1 Agility')
lua,g,ns,fire=mk('DRUID',24,GI,{3:96}); J=lambda i:ns.Judge(g.LK(i))
ns.db.spec='both'; v=J(95); print(v.kind,v.text); assert v.kind=='same' and v.text=='About as good as yours, but cloth'
ns.db.spec='resto'; assert J(95).kind=='up'; ns.db.spec='both'; assert J(97).kind=='up'
print('mantle ok')
