exec(open('prof_test.py').read().split("print('a druid, 16')")[0])
lua0=None
mk(lvl=20,sk={165:(71,150),393:(144,150),185:(44,75),129:(86,150)},at=(1,-430,-2600)); g.BAG[7005]=1; g.BAG[4231]=6; g.BAG[4289]=3; g.BAG[2318]=54; g.BAG[2320]=18; g.BAG[2592]=43
def show2(l): p,o,goal=show(l); return ' / '.join(o),goal
t,goal=show2(165); assert '0/3 Light Hide  skin beasts:' in t and 'The Barrens' in t and goal and goal.name=='Lushwater Oasis'
t,goal=show2(129); assert '43/44 Wool Cloth  drops from:' in t and goal.name=='Venture Co. Enforcer'
t,goal=show2(185)
ns.Refresh(); bl=[f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"sale")~=nil end')(f)]; b=next(x for x in bl if x.name=='Leatherworking'); assert b.line==165 and b.sale.shown and b.farm.shown
b.sale.onOnClick(b.sale); t,goal=show2(165); assert '0/3 Light Hide  Auction House / ' in t+' / ' and 'Auction House, ' in t and 'skin beasts' not in t and goal.name=='Auction House'
b.onOnClick(b,'LeftButton'); print(W.said if W.said else ''); t,_=show2(129); assert 'drops from' in t # each profession has its own choice
b.farm.onOnClick(b.farm); t,goal=show2(165); assert 'skin beasts:' in t
s=next(x for x in bl if x.name=='Skinning'); assert not s.sale.shown
# no skinner: only the Auction House, no choice
mk(lvl=20,sk={165:(71,150)},at=(1,-430,-2600)); g.BAG[2318]=54; t,goal=show2(165); assert 'Light Hide  skin beasts, or Auction House' in t or 'Auction House' in t; print(goal and goal.name)
# with Auctionator: what the missing ones cost
mk(lvl=20,sk={165:(71,150),393:(144,150)},at=(1,-430,-2600)); g.BAG[2318]=54; ns.db.auction=lua.table_from({165:True})
lua.execute('Auctionator={API={v1={GetAuctionPriceByItemID=function(c,i) assert(type(c)=="string") return i==783 and 150 or nil end}}}'); t,goal=show2(165); print(t[:300]); assert '0/9 Light Hide  14s (1s 50c each)' in t and 'make them yourself' in t and 'Auction House, ' in t and 'in all' not in t
lua.execute('Auctionator.API.v1.GetAuctionPriceByItemID=function(c,i) return ({[783]=150,[4231]=300})[i] end'); t,goal=show2(165); assert '0/9 Cured Light Hide  make them yourself, or buy for 27s' in t
ns.db.auction=lua.table_from({}); t,goal=show2(165); print(t[:260]); assert '0/9 Light Hide  skin beasts, or buy for 14s:' in t
ns.Refresh(); b=next(f for f in g.frames.values() if lua.eval('function(f) return rawget(f,"sale")~=nil end')(f) and f.name=='Leatherworking'); assert b.farm.on and not b.sale.on
b.sale.onOnClick(b.sale); assert b.sale.on and not b.farm.on
lua.execute('Auctionator.API.v1.GetAuctionPriceByItemID=function() end'); t,_=show2(165); assert 'Light Hide  no price yet: scan' in t
lua.execute('Auctionator.API.v1.GetAuctionPriceByItemID=function(c,i) return 100 end'); ns.ToggleList(); l=strip(g.ProfessionlightList.text.text) if g.ProfessionlightList else ''; print(l[:500])
ns.db.cost=False; t,_=show2(165); assert ' each)' not in t and 'or buy' not in t
# what lies in the bank counts, and is said
mk(lvl=20,sk={165:(71,150)},at=(1,-430,-2600)); g.BAG[2318]=54; g.BAG[2320]=18
lua.execute('BANK={[2318]=40,[2320]=0} local o=GetItemCount GetItemCount=function(i,b) return o(i)-(b and 0 or BANK[i] or 0) end'); t,_=show2(165); print(t[:400])
assert '54/54 Light Leather  (40 in the bank)' in t and '18/18 Coarse Thread /' in t+' /' and t.count('in the bank')==1
print('farm ok')
