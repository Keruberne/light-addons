import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({900050:('Feathered Arrow','',6,2,30,''),900052:('Bow','INVTYPE_RANGED',2,2,1,'(5.0 damage per second)'),900070:('Bow Two','INVTYPE_RANGED',2,2,1,'(4.0 damage per second)')})
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
for i in I: g.ITEMS[i].price=8
lua.execute('''function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end}
LootlightAccount={chars={["Salvia-R-Wildfern"]={name="Salvia",last="Wildfern",class="Hunter",token="HUNTER",level=26,side="Horde",spec="ranged",skills={},gear={[18]=LK(900052)}}}}
BAGS={[0]={{900050,200},{900050,200},{118,5},{900050,40}}} LOCK={} SOLD={} HAND=nil
C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 16 or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2],isBound=false,isLocked=LOCK[s] or false} end,
 PickupContainerItem=function(b,s) assert(not LOCK[s]) HAND=s end,UseContainerItem=function(b,s) SOLD[#SOLD+1]=s BAGS[b][s]=nil end}
MAILS={} function HasSendMailItem(i) return MAILS[i]~=nil end function ClickSendMailItemButton(i) assert(not MAILS[i]) MAILS[i]=HAND LOCK[HAND]=true HAND=nil end function CursorHasItem() return HAND~=nil end function ClearCursor() HAND=nil end
local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n) f.shown=true f.GetFrameLevel=function() return 1 end f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v and true or false end if t=="Button" then BT=BT or {} BT[#BT+1]=f end return f end
local function F(v) return {s=v,IsShown=function(x) return x.s end} end
MailFrame=F(true) MerchantFrame=F(false) SendMailFrame=F(false) MailFrameTab2={Click=function() SendMailFrame.s=true end} SendMailNameEditBox={t="",GetText=function(s) return s.t end,SetText=function(s,v) s.t=v end}
function BTN(x) for _,b in ipairs(BT) do if b.shown and b.text==x and b.e then return b end end end function RUN() for i=1,4 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end end W.timers={}''')

lua.execute("""for _,c in pairs(LootlightAccount.chars) do c.gear[18]=LK(900050) end LootlightAccount={chars={}}
BAGS={[0]={{900052,1},{900050,20},{900070,1}}}""")
k=lambda i,n=1,b=False: ns.Keep(g.LK(i),n,b)
t=strip(k(900052).text); print(t); assert 'or try the Auction House' in t           # without Auctionator as before
lua.execute("""AUC={[900052]=1234,[900050]=9,[900070]=12} AGE={[900052]=12} CALLS=0
local function id(l) return tonumber(tostring(l):match("item:(%d+)")) end
Auctionator={API={v1={GetAuctionPriceByItemLink=function(c,l) assert(type(c)=="string" and type(l)=="string") CALLS=CALLS+1 return AUC[id(l)] end,
GetAuctionPriceByItemID=function(c,i) assert(type(i)=="number") return AUC[i] end,GetAuctionAgeByItemLink=function(c,l) return AGE[id(l)] end}}}""")
v=k(900052); t=strip(v.text); print(t); assert t=='Auction House about 12s (seen 12 days ago). Not for you: bows: vendor pays 8c' and v.ah==1172
t=strip(k(900070).text); print(t); assert 'Auction House hardly more' in t and k(900070).ah is None
assert k(900052,1,True).ah is None and 'Auction' not in k(900052,1,True).text          # soulbound
# a random "of the ..." never takes the price of the bare number
lua.execute('AUCL=AUC AUC={} Auctionator.API.v1.GetAuctionPriceByItemID=function() return 99999 end')
assert ns.Market('|cff1eff00|Hitem:900052:0:0:0:0:0:1184:0|h[Bow of the Bear]|h|r') is None or ns.Market('|cff1eff00|Hitem:900052:0:0:0:0:0:1184:0|h[Bow of the Bear]|h|r')[0] is None
lua.execute('AUC=AUCL Auctionator.API.v1.GetAuctionPriceByItemID=function(c,i) return AUC[i] end')
# broken or odd answers do no harm
lua.execute('OK=Auctionator.API.v1.GetAuctionPriceByItemLink Auctionator.API.v1.GetAuctionPriceByItemLink=function() error("x") end'); assert k(900052).ah==1172
lua.execute('Auctionator.API.v1.GetAuctionPriceByItemLink=OK')
# in the window: dearest first, the sum, Sell asks once
g.MailFrame.s=False; g.MerchantFrame.s=True; fire('MERCHANT_SHOW'); g.RUN()
b=g.BTN('Sell'); assert '900052' in b.e.link
print(strip(g.LootlightBags.sum.text)); assert 'Auction House: about' in g.LootlightBags.sum.text and g.LootlightBags.sum.text.startswith('The rest at a vendor')
b.onOnClick(b); assert len(g.SOLD)==0 and b.text=='Sure?'; b.onOnClick(b); assert list(g.SOLD.values())==[1]
ns.db.market=False; lua.execute('BAGS={[0]={{900052,1}}}'); assert 'or try the Auction House' in k(900052).text
# for someone else
ns.db.market=True
lua.execute('LootlightAccount={chars={["S-R-W"]={name="Salvia",class="Hunter",token="HUNTER",level=26,side="Horde",spec="ranged",skills={},gear={[18]=LK(900052)}}}} AUC[900050]=50')
t=strip(k(900050,200).text); print(t); assert t.startswith('Send it: Salvia') and t.endswith('. Or the Auction House about 95s')
# worth more there: not sold by itself
lua.execute('AUC[900070]=5000'); assert ns.Market(g.LK(900070))[0]==5000
print('price ok')
