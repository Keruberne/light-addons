exec(open('prof_test.py').read().split("print('a druid, 16')")[0])
mk(lvl=20,sk={165:(71,150),393:(144,150),129:(86,150)}); g.BAG[4231]=1; g.BAG[783]=5; g.BAG[2318]=54
p,o,goal=show(165); t=' / '.join(o); assert '5/8 Light Hide' in t and '0/8 Salt  shop' in t and '1/9 Cured Light Hide  make them yourself' in t and 'Cured Light Hide  Auction' not in t
g.BAG[4289]=5; p,o,goal=show(165); assert 'Cured Light Hide  make 5 now' in ' / '.join(o)
out,mx=ns.Shopping(165); s={x.name:x.need for x in out.values()}; print(s); assert 'Cured Light Hide' not in s and 'Cured Medium Hide' not in s
mk(lvl=20,sk={202:(80,150)}); p,o,goal=show(202) # an engineer without Leatherworking
mk(lvl=20,sk={165:(71,150)}); g.RECIPE[3816]=False; g.BAG[783]=5; p,o,goal=show(165); assert 'Cured Light Hide  Auction House' in ' / '.join(o) # never learned it
# in the Crossroads: the seller who stands there, not one in Thunder Bluff
mk(lvl=20,sk={165:(71,150)},at=(1,-430,-2600)); g.BAG[4231]=1; g.BAG[783]=5; g.BAG[2318]=54; p,o,goal=show(165); assert goal.name=="Tari'qa"
_,_,more=ns.Words(ns.Plan(165)); assert not any('past 75' in x for x in more.values())
print('cured ok')
