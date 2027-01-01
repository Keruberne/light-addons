"""The button on the Use now list: opens or puts on by the item's number, never by its place in the bag, which a vendor would buy."""
src=open('sell_test.py').read(); exec(src[:src.index("lua,g,ns,fire=go()\n")])
I.update({5523:('Small Barnacled Clam','',15,0,0,''),8:('Red Bag','INVTYPE_BAG',1,0,0,'')})
lua,g,ns,fire=go()
lua.execute('''local gi=C_Container.GetContainerItemInfo C_Container.GetContainerItemInfo=function(b,s) local i=gi(b,s) if i and i.hyperlink:find(":5523:") then i.hasLoot=true i.stackCount=2 end return i end
BIND[5523]=0 PUT({5523,false},{7,true},{3,true})''')
run=lambda: lua.execute('for _=1,6 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end')
g.MerchantFrame.s=True; ns.db.sell=False; ns.db.wear=False; ns.ShowBags('use'); run()
B=[b for b in (g.DUST or {}).values() if b.at.type=='item' and b.shown]; print([(b.text,b.at.item) for b in B])
assert sorted((b.text,b.at.item) for b in B)==[('Open','item:5523'),('Put on','item:7')]; assert all(b.at.bag is None and b.at.slot is None for b in B) and not g.SOLD[1]
ns.ShowBags('keep'); run(); assert not [b for b in g.DUST.values() if b.at.type=='item' and b.shown]
ns.ShowBags('go'); run(); assert not [b for b in g.DUST.values() if b.at.type=='item' and b.shown]
g.FIGHT=True; ns.Redraw(); fire('PLAYER_REGEN_DISABLED'); assert not g.LootlightBags.shown # the game locks such buttons in a fight
print('use ok')
