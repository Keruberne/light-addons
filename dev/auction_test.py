src=open('vendor_test.py').read().split("lua,g,ns,fire=go()\nput(")[0]; exec(src)
import re
lua,g,ns,fire=go()
lua.execute('''date=function() return DAY or "2026-12-31" end AuctionHouseFrame={s=false,IsShown=function(s) return s.s end,SetPostItem=function(s,at) POSTED=at return true end} ItemLocation={CreateFromBagAndSlot=function(s,b,x) return {b,x} end}
Auctionator={API={v1={GetAuctionPriceByItemLink=function(_,l) return PR and PR[tonumber(l:match("item:(%d+)"))] end,GetAuctionPriceByItemID=function(_,i) return PR and PR[i] end}}}
GameTooltip.AddDoubleLine=function(s,a,b) DL=(DL or "")..a.." = "..b.."; " end''')
lua.execute('RK=58 C_SkillInfo={GetSkillLineInfoByID=function(l) return l==165 and {rank=RK,maxRank=150} or {rank=0,maxRank=0} end}'); g.ITEMS[2589].price=10; g.PR=lua.table_from({2589:900})
lua.execute('local o=C_Container.GetContainerItemInfo C_Container.GetContainerItemInfo=function(b,s) local r=o(b,s) if r then r.isBound=false end return r end')
put((900081,1),(2589,5)); g.AuctionHouseFrame.s=True; fire('AUCTION_HOUSE_SHOW'); g.RUN(); b=g.BTN('Auction'); assert b; print(strip(b.e.text),b.e.each); b.onOnClick(b); print(strip(g.SAY[len(g.SAY)])); assert list(g.POSTED.values())==[0,2] and 'Create Auction' in g.SAY[len(g.SAY)]
fire('AUCTION_HOUSE_CLOSED'); g.AuctionHouseFrame.s=False; g.RUN(); assert not g.LootlightBags.shown
put((900081,1)); g.AuctionHouseFrame.s=True; fire('AUCTION_HOUSE_SHOW'); g.RUN(); assert not g.LootlightBags.shown; g.AuctionHouseFrame.s=False # nothing worth it
# counted: junk, a repair, sold by hand, bought back
g.REP=True; g.COST=700; lua.execute('for n,f in pairs({RepairAllItems=1}) do local o=RepairAllItems RepairAllItems=function(x) o(x) for _,h in ipairs(HOOK.RepairAllItems or {}) do h(x) end end end GetBuybackItemInfo=function(i) return "x",1,BB and BB[i] and 10 or 0 end')
put((900081,3),(900082,2),(900090,4)); s,t=shop(); m=ns.db.money; print(s,m.sold,m.repair); assert m.sold==50 and m.repair==700
i=next(k for k in range(1,41) if g.BAGS[0][k] and g.BAGS[0][k][1]==900090); lua.execute('C_Container.UseContainerItem(0,%d)'%i); assert m.sold==90
fire('MERCHANT_UPDATE'); g.RUN(); lua.execute('BuybackItem(1)'); assert m.sold==80; leave()
g.DAY='2027-01-01'; put((900081,1)); shop(); leave(); assert m.sold==90 and m.days['2027-01-01'].sold==10 and m.days['2026-12-31'].sold==80; print(ns.Purse(m))
# a recipe for later stays in the bank; one for now is to be used
I2=900003
g.ITEMS[I2].tip='Requires Leatherworking (85)'
v=ns.Keep(g.LK(I2),1,True); print(v.act,v.text); assert v.act=='keep' and 'from skill 85' in v.text
g.RK=90; v=ns.Keep(g.LK(I2),1,True); assert v.act=='use'; g.RK=58; print(ns.Recipe(g.LK(I2),True).text)
print('auction ok')
