# a spare bag: for oneself, for another character, or not needed
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({900201:('White Bag','',1,0,0,'8 Slot Bag'),900202:('Small Bag','',1,0,0,'6 Slot Bag'),900203:('Big Bag','',1,0,0,'10 Slot Bag'),900204:('Herb Bag','',1,2,0,'12 Slot Herb Bag')})
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',))
for i in I: g.ITEMS[i].price=875
lua.execute("""function UnitClass() return "Druid","DRUID",11 end SLOTS={[0]=16,10,10,10,8} C_Container={GetContainerNumSlots=function(b) return SLOTS[b] or 0 end,ContainerIDToInventoryID=function(b) return 19+b end,GetContainerItemInfo=function() end}""")
def wear(*l):
    for b,i in enumerate(l): g.WORN[20+b]=i; g.SLOTS[b+1]=0 if i is None else {900201:8,900202:6,900203:10,900204:12}[i]
def k(i): v=ns.Keep(g.LK(i),1,False,False); t=strip(v.text); print('  ',I[i][0],v.act,'|',t); return v.act,t
wear(900203,900203,900203,900201); assert k(900201)[0]=='ask' and 'No bigger' in k(900201)[1]; assert k(900203)==('use','Put it on: 10 slots, your smallest bag has 8')
wear(900203,900203,900204,None); assert k(900202)==('use','Put it on: you have room for one more bag')
wear(900203,900203,900203,900201); assert 'bigger than one you wear?' in k(900204)[1]
c='{name="%s",class="%s",token="%s",level=%d,side="Horde",spec="%s",skills={},gear={},bags=%s}'
def chars(**l): lua.execute('LootlightAccount={chars={'+','.join('%s=%s'%(n,c%(n,k.title(),k,v,s,b)) for n,(k,v,s,b) in l.items())+'}}')
chars(Zug=('MAGE',12,'fire','nil')); a=k(900201); assert a[0]=='ask' and 'Zug (mage) may want it' in a[1]
chars(Zug=('MAGE',12,'fire','nil'),Dorn=('WARLOCK',21,'destro','{8,6,8,8}'),Salvia=('HUNTER',26,'ranged','{10,10,8,false}')); a=k(900201); assert a==('send','Send it: Dorn (warlock) wears a smaller one, with 6 slots. Or the Auction House')
chars(Dorn=('WARLOCK',21,'destro','{8,6,8,8}'),Salvia=('HUNTER',26,'ranged','{10,10,0,false}')); a=k(900201); assert a[1].startswith('Send it: Salvia (hunter) has room for one more bag. Also for Dorn')
g.LootlightAccount.chars.Salvia.sent=lua.table_from({'900201':True}); assert 'Dorn (warlock) wears' in k(900201)[1]
chars(Dorn=('WARLOCK',21,'destro','{8,8,8,8}')); assert k(900201)[0]=='ask' # nobody needs it
# the bank takes bags as well: an empty place, a smaller one, one to buy; and what is bound is for nobody else
def kb(i,b): v=ns.Keep(g.LK(i),1,b,False); print('  ',v.act,'|',strip(v.text)); return v.act,strip(v.text)
wear(900203,900203,900203,900203); lua.execute('LootlightAccount={chars={}}')
assert kb(900202,True)[1].startswith('Bound to you, so nobody else can use it. No bigger than the bags you wear. The bank may')
def bank(s,c=None): ns.db.bankBags=lua.table_from({'sizes':lua.table_from(s),'cost':c})
bank([10,0]); assert kb(900202,True)==('use','Put it into the empty bag place in your bank: 6 more slots'); bank([10,6]); assert kb(900201,True)==('use','Put it into your bank: 8 slots, the smallest bag there has 6')
bank([10],10000); a=kb(900202,True); assert a[0]=='ask' and 'bag place in your bank costs 1g' in a[1]; bank([10]); assert kb(900202,True)[0]=='go' and kb(900202,False)[0]=='ask'
# noted while it is open
lua.execute('''Enum=Enum or {} Enum.BankType={Character=0} C_Bank={ShouldUsePlayerBagsInBank=function() return true end,FetchPurchasedBankTabData=function() return {{ID=6},{ID=7},{ID=8}} end,FetchNextPurchasableBankTabData=function() return {tabCost=100000} end} SLOTS[6]=28 SLOTS[7]=10''')
ns.db.bankBags=None; ns.Collect(); assert ns.db.bankBags is None; fire('BANKFRAME_OPENED'); ns.Collect(); b=ns.db.bankBags; assert list(b.sizes.values())==[10,0] and b.cost==100000; fire('BANKFRAME_CLOSED'); ns.db.bankBags=None
wear(900203,900203,900203,900201)
# the tooltip of a bag in use gives no advice, one like it in the bags does
lua.execute('''ItemLocation={CreateFromEquipmentSlot=function(s,i) return i end} C_Item.DoesItemExist=function(i) return i>=20 and i<=23 end C_Item.GetItemGUID=function(i) return "worn"..i end''')
def tip(guid): g.GameTooltip.l=g.LK(900201); g.GameTooltip.t=''; g.TIP(g.GameTooltip,lua.table_from({'id':900201,'guid':guid})); return strip(g.GameTooltip.t)
a,b=tip('worn21'),tip('other'); print([a,b]); assert 'bag' not in a and 'bag' in b
# what is noted: at a login and when bags change, not from an empty reading on the way out
ns.NoteSelf(); me=[x for x in g.LootlightAccount.chars.values() if x.token=='DRUID'][0]; assert list(me.bags.values())==[10,10,10,8]
wear(900203,900203,900203,900203); ns.NoteBags(); assert list(me.bags.values())==[10]*4
lua.execute('SLOTS={}'); ns.NoteSelf(True); me=[x for x in g.LootlightAccount.chars.values() if x.token=='DRUID'][0]; assert list(me.bags.values())==[10]*4
ns.OnlySv=None; lua.eval('function(s,n) assert(loadstring(s,n))("Lootlight",NS) end')(open('Lootlight/Svenska.lua').read(),'@sv'); g.LightMenu.Speak(True)
for e in ('Send it: Dorn (warlock) wears a smaller one, with 6 slots','Send it: Salvia (hunter) has room for one more bag. Also for Dorn (warlock)','Put it on: 10 slots, your smallest bag has 8','No bigger than the bags you wear. The bank may have room for a bag. Vendor pays 8s 75c'): s=ns.T(e); print(s); assert s!=e and 'bag' not in s
print('spare ok')
