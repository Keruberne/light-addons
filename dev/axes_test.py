s=open('/home/claude/build/mail_test.py').read().split("fire('MAIL_SHOW'); g.RUN(); assert g.LootlightBags.shown\nb=g.BTN")[0]
s=s.replace("I.update({","I.update({900090:('Twin-bladed Axe of Healing','INVTYPE_2HWEAPON',2,2,11,'(8.0 damage per second)\\n+4 Intellect\\nIncreases healing done by up to 15 and damage done by up to 5 for all magical spells and effects.'),900091:('Dwarven Hatchet of the Monkey','INVTYPE_WEAPONMAINHAND',2,2,10,'(7.5 damage per second)\\n+1 Agility\\n+1 Stamina'),900095:('Battle Slayer of Intellect','INVTYPE_2HWEAPON',2,2,17,'(14.5 damage per second)\\n+7 Intellect'),900096:('Old Stick','INVTYPE_2HWEAPON',2,1,1,'(2.0 damage per second)'),900092:('Small Ring','INVTYPE_FINGER',4,2,10,'+1 Intellect\\nClasses: Hunter'),900093:('Good Ring','INVTYPE_FINGER',4,2,10,'+3 Intellect\\nClasses: Hunter'),900094:('Fair Ring','INVTYPE_FINGER',4,2,10,'+2 Intellect\\nClasses: Hunter'),")
exec(s)
lua.execute('''ITEMS[900090].sub=1 ITEMS[900091].sub=0
BAGS={[0]={{900091,1},{900090,1}}} LOCK={}
LootlightAccount={chars={["Sakima"]={name="Sakima",last="Wildmane",class="Hunter",token="HUNTER",level=25,side="Horde",spec="ranged",skills={},gear={[16]=LK(900096),[18]=LK(900052)}}}}''')
def lists(): o,_=ns.Collect(); return {a:[strip(e.link).strip('[]') +' | '+strip(e.text) for e in o[a].values()] for a in('go','send','ask','keep')}
a=lists(); [print(k,x) for k,v in a.items() for x in v]
assert len(a['send'])==1 and len(a['go'])==1
# the tooltip says the same
lua.execute('TIP={} T={AddLine=function(s,t) TIP[#TIP+1]=t end}'); fire('BAG_UPDATE_DELAYED')
said={}
for i in(900090,900091): lua.execute('TIP={}'); ns.BagTip(g.T,g.LK(i),True,None); said[i]=[strip(x) for x in g.TIP.values()]
print(said); assert sorted(map(len,said.values()))==[0,1]
# a rogue who can't use the big one still gets the small one
lua.execute('LootlightAccount.chars.R={name="Semias",last="X",class="Rogue",token="ROGUE",level=12,side="Horde",spec="dps",skills={},gear={[16]=LK(900096)}}'); spec=[x.key for x in ns.Specs.ROGUE.values()][0]; lua.execute('LootlightAccount.chars.R.spec="%s"'%spec)
a=lists(); [print(k,x) for k,v in a.items() for x in v]
# two rings fit, the third is left
lua.execute('BAGS={[0]={{900092,1},{900093,1},{900094,1}}} LootlightAccount.chars.R=nil'); a=lists(); print(a); assert len(a['send'])==2 and 'Small Ring' in a['go'][0]
# his real weapon: neither axe is for him; not noted: no claim that he has none
lua.execute('BAGS={[0]={{900091,1},{900090,1}}} LootlightAccount.chars.Sakima.gear[16]=LK(900095)'); a=lists(); print(a); assert not a['send'] and not a['ask'] and len(a['go'])==2
lua.execute('LootlightAccount.chars.Sakima.gear[16]=nil'); a=lists(); print(a); assert not a['send'] and "haven't seen which weapon" in a['ask'][0]
# logging out: the weapon slots read as empty, the note stays
l=lua; l.execute('LootlightAccount={chars={}} GEAR={[5]=LK(900092),[16]=LK(900095),[18]=LK(900052)} GetInventoryItemLink=function(u,s) return GEAR[s] end GetInventoryItemID=function() end'); ns.NoteSelf()
note=lambda: list(g.LootlightAccount.chars.values())[0].gear
assert note()[16]; l.execute('GEAR={[5]=LK(900092)}'); fire('PLAYER_LOGOUT'); assert note()[16] and note()[18]
l.execute('GEAR={[5]=LK(900092),[16]=LK(900096)}'); ns.NoteSelf(); assert '900096' in note()[16]
# at a vendor with nothing but an uncertain piece: the list opens there, with the price and a Sell button
lua.execute('BAGS={[0]={{900090,1}}} LootlightAccount={chars={["S"]={name="Sinkima",last="W",class="Warrior",token="WARRIOR",level=14,side="Horde",spec="arms",skills={},gear={}}}} for _,s in ipairs(NS.Specs.WARRIOR) do LootlightAccount.chars.S.spec=s.key break end') if g.NS else None

if not g.NS:
    g.NSX=ns; lua.execute('BAGS={[0]={{900090,1}}} LootlightAccount={chars={["S"]={name="Sinkima",last="W",class="Warrior",token="WARRIOR",level=14,side="Horde",spec=NSX.Specs.WARRIOR[1].key,skills={},gear={}}}}')
lua.execute('for i in pairs(ITEMS) do ITEMS[i].price=1024 end'); a=lists(); print(a); assert "haven't seen which weapon" in a['ask'][0] and 'The vendor pays 10s 24c' in a['ask'][0]
g.MailFrame.s=False; g.LootlightBags.Hide(g.LootlightBags) if g.LootlightBags else None; g.MerchantFrame.s=True; fire('MERCHANT_SHOW'); g.RUN(); assert g.LootlightBags.shown and g.BTN('Sell')
lua.execute('TIP={}'); ns.BagTip(g.T,g.LK(900090),True,None); print(list(g.TIP.values())); assert len(g.TIP)==1 and 'Sinkima (warrior) may want it' in g.TIP[1]
lua.execute('for _,c in pairs(LootlightAccount.chars) do c.seen=true end'); a=lists(); print(a); assert a['send']
print('axes ok')
