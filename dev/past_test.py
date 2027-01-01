import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I']); I[2592]=('Wool Cloth','',7,5,0,''); I[2840]=('Copper Bar','',7,7,0,''); I[4306]=('Silk Cloth','',7,5,0,'')
lua,g,ns,fire=mk('DRUID',20,I,{},('Staves',))
for i in I: g.ITEMS[i].price=13
lua.execute('''function UnitClass() return "Druid","DRUID",11 end function UnitName() return ME,"X" end ME="Testar"
KN={[165]={71,150},[393]={144,150},[129]={86,150}} C_SkillInfo={GetSkillLineInfoByID=function(l) return KN[l] and {rank=KN[l][1],maxRank=KN[l][2]} or nil end} LootlightAccount={chars={}}''')
def k(i,n=20,b=False): v=ns.Keep(g.LK(i),n,b); t=strip(v.text); print('  %-14s %-5s %s'%(I[i][0],v.act,t)); return v.act,t
a=k(2589); assert a[0]=='ask' and 'Your First Aid (86) has outgrown it' in a[1] and 'Keep 3 for a First Aid Kit' in a[1]
assert k(2589,3)==('keep','For a First Aid Kit')
assert k(2592)==('keep','For your First Aid'); assert k(2318)[0]=='keep'
# own recipes know linen: no reason to keep it once past it
lua.execute('NS.db.uses={["First Aid"]={[2589]={"Linen Bandage","Heavy Linen Bandage"},[2592]={"Wool Bandage"}}}'); assert k(2589)[0]=='ask'; assert 'Wool Bandage' in k(2592)[1]
def alt(name,lvl,cls,sk):
    lua.execute('LootlightAccount.chars["%s"]={name="%s",class="%s",token="%s",level=%d,side="Horde",spec="x",gear={},skills={%s},ranks={%s}}'%(name,name,cls,cls.upper(),lvl,','.join('[%d]=true'%l for l in sk),','.join('[%d]=%s'%(l,r) for l,r in sk.items() if r)))
alt('Dorn',21,'Warlock',{197:45,333:60}); a=k(2589); assert a[0]=='send' and a[1].startswith('Send it: Dorn (warlock) gets Tailoring points from it (now 45). Keep 3 for a First Aid Kit')
alt('Semias',12,'Priest',{197:5}); a=k(2589); assert 'Also for Semias' in a[1] or 'Semias' in a[1]
alt('Dorn',21,'Warlock',{197:90}); lua.execute('LootlightAccount.chars.Semias=nil'); assert k(2589)[0]=='ask'     # he is past it as well
alt('Dorn',21,'Warlock',{197:None}); a=k(2589); assert a[0]=='ask' and 'Dorn (warlock) has Tailoring, but I don' in a[1]                       # noted before ranks were
alt('Dorn',21,'Warlock',{197:60}); lua.execute('KN[129]={230,300}'); a=k(4306); assert 'can use it for Tailoring (Bolt of Silk Cloth) from 100 (now 60)' in a[1]
# his case: Salvia's First Aid not known, Dorn's Tailoring is: Dorn; both known: the tailor before First Aid, and nobody who is past it
lua.execute('KN[129]={116,150}'); alt('Salvia',25,'Hunter',{129:None,165:120}); alt('Dorn',21,'Warlock',{197:45}); a=k(2589); assert a[0]=='send' and a[1].startswith('Send it: Dorn')
alt('Salvia',25,'Hunter',{129:60}); a=k(2589); assert a[1].startswith('Send it: Dorn') and 'Also for Salvia' in a[1]
alt('Salvia',25,'Hunter',{129:120}); a=k(2589); assert 'Salvia' not in a[1]
# whoever it is sent to keeps it: no going round in circles, whatever the skill
for line,p in ((129,'First Aid'),(197,'Tailoring')):
    for item in (2589,2592,4306):
        for r in (1,29,30,54,55,79,80,99,100,115,149,150,184,185,209,210,250):
            lua.execute('KN={[129]={300,300}} LootlightAccount.chars={}'); alt('B',30,'Mage',{line:r}); there=ns.Keep(g.LK(item),20).act=='send'
            lua.execute('KN={[%d]={%d,300}} LootlightAccount.chars={}'%(line,r)); here=ns.Keep(g.LK(item),20).act
            assert not there or here=='keep',(line,item,r,here)
lua.execute('KN={[165]={71,150},[129]={86,150}} LootlightAccount.chars={}')
# noted with the skill
lua.execute('KN[129]={86,150} LootlightAccount={chars={}}'); ns.NoteSelf(); c=list(g.LootlightAccount.chars.values())[0]; assert c.ranks[129]==86 and c.ranks[165]==71
lua.execute('KN={}'); ns.NoteSelf(); c=list(g.LootlightAccount.chars.values())[0]; assert c.ranks[129]==86
lua.execute('KN={[165]={71,150},[129]={86,150}} NS.db.uses=nil')
# what it brings
lua.execute('Auctionator={API={v1={GetAuctionPriceByItemLink=function(c,l) return 100 end}}}')
a=k(2592); assert a==('keep','For your First Aid. Auction House about 19s')
a=k(2589); assert a[0]=='ask' and a[1].startswith('Auction House about 19s. Your First Aid')
assert 'Auction' not in k(2592,20,True)[1]
lua.execute('BAGS={[0]={{2592,20},{2589,20}}} C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 16 or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2]} end}')
ns.ShowBags('keep'); print(strip(g.LootlightBags.sum.text)); assert g.LootlightBags.sum.text=='The materials here: about 19s at the Auction House'
lua.execute('TIP={} T={AddLine=function(s,t) TIP[#TIP+1]=t end}'); ns.BagTip(g.T,g.LK(2592),False); assert strip(g.TIP[1])=='For your First Aid'
# the tooltip knows how many there are, and that a kit is ready
lua.execute('TIP={} CNT={[2589]=20} C_Item.GetItemCount=function(i) return CNT[tonumber(i) or tonumber(tostring(i):match("item:(%d+)"))] or 0 end'); ns.BagTip(g.T,g.LK(2589),False); assert 'has outgrown it' in strip(g.TIP[1])
lua.execute('CNT[279968]=1'); a=k(2589); assert 'Keep' not in a[1]; assert k(2589,3)[0]=='ask'
# gems: Dorn the tailor and enchanter, Sirrel the blacksmith
I2=[(818,'Tigerseye'),(774,'Malachite'),(3182,'Silk')]
lua.execute('Auctionator=nil CNT={} KN={[197]={45,75},[333]={60,75}} LootlightAccount.chars={} ITEMS[818]={} for k,v in pairs(ITEMS[2589]) do ITEMS[818][k]=v end ITEMS[818].name="Tigerseye"')
o=lua.eval('function(i,c,s) local f=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={f(l)} if tostring(l):match("item:(%d+)")==tostring(i) or l==i then t[12]=c t[13]=s end return unpack(t,1,14) end end'); o(818,3,7)
def g1(): v=ns.Keep(g.LK(818),3); t=strip(v.text); print('  Tigerseye',v.act,t); return v.act,t
a=g1(); assert a[0]=='go' and 'Blacksmithing or Engineering' in a[1]
alt('Sirrel',14,'Warrior',{164:52}); a=g1(); assert a[0]=='send' and 'Sirrel (warrior) gets Blacksmithing points from it (now 52)' in a[1]
lua.execute('KN={[164]={52,75}}'); assert g1()==('keep','For your Blacksmithing')
# to the others, or for the money
lua.execute('KN={[165]={71,150},[129]={116,150}} LootlightAccount.chars={} P=100 Auctionator={API={v1={GetAuctionPriceByItemLink=function(c,l) return P end}}}')
alt('Dorn',21,'Warlock',{197:45}); a=k(2589); assert a[0]=='send' and a[1].endswith('Or the Auction House about 19s')     # as before
A=g.LootlightAccount; A.profit=500; a=k(2589); assert a[0]=='go' and a[1].startswith('Auction House about 19s. Or send it: Dorn (warlock) gets Tailoring points')
assert ns.Keep(g.LK(2589),20).ah==1900
A.profit=2000; assert k(2589)[0]=='send'; assert k(2589,40)[0]=='go'          # by what all of it brings
A.profit=500; lua.execute('P=nil'); assert k(2589)[0]=='send'                 # no price: sent
lua.execute('P=14'); assert k(2589,100)[0]=='send'                            # no better than the vendor
lua.execute('P=100'); assert k(2592)[0]=='keep'                               # needed here: kept all the same
ns.db.market=False; assert k(2589)[0]=='send'; ns.db.market=True
# the button in the options goes round, and holds for all characters
A.profit=None; ns.ToggleOptions(); p=[f for f in g.frames.values() if f.text=='Send them'] if g.frames else []
assert p,'no button'; p=p[0]; seen=[]
for _ in range(4): p.onOnClick(p); seen.append((p.text,g.LootlightAccount.profit))
print(seen); assert seen==[('Sell if over 5s',500),('Sell if over 20s',2000),('Sell if over 1g',10000),('Send them',None)]
print('past ok')
