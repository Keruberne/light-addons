exec(open('prof_test.py').read().split("print('a druid, 16')")[0])
def shop(win=False):
    mk(lvl=20,sk={165:(71,150)},at=(1,-430,-2600)); g.BAG[4231]=1; g.BAG[783]=5; g.BAG[2318]=54
    lua.execute('''MONEY=26819 function GetMoney() return MONEY end SAID={} local p=print print=function(...) SAID[#SAID+1]=table.concat({...}," ") end
    MerchantFrame={s=true,IsShown=function(x) return x.s end} BOUGHT={}
    WARES={{2320,10,1,-1},{4289,45,1,-1},{4470,38,1,-1},{159,25,5,-1}} function GetMerchantNumItems() return #WARES end function GetMerchantItemID(i) return WARES[i][1] end
    C_MerchantFrame={GetItemInfo=function(i) local w=WARES[i] return {price=w[2],stackCount=w[3],numAvailable=w[4],hasExtendedCost=false} end} function GetMerchantItemMaxStack(i) return 20 end
    function BuyMerchantItem(i,n) local w=WARES[i] assert(n%w[3]==0 and n<=20) MONEY=MONEY-w[2]*n/w[3] BAG[w[1]]=(BAG[w[1]] or 0)+n BOUGHT[#BOUGHT+1]=w[1]..":"..n end''')
    if not win: ns.Toggle(True)
    fire('MERCHANT_SHOW'); flush()
B=lambda: {f.name:f.buy for f in g.frames.values() if lua.eval('function(f) return rawget(f,"buy")~=nil end')(f) and f.shown and f.buy.shown}
W_=lambda n: [strip(x) for x in ns.DealWords(B()[n].deal).values()]
def press(n): b=B()[n]; b.onOnClick(b)
shop(True); print(W_('Leatherworking')); assert W_('Leatherworking')==['8 Salt  3s 60c','18 Coarse Thread  1s 80c','Together: 5s 40c'] and not len(g.BOUGHT)
press('Leatherworking'); flush(); fire('BAG_UPDATE_DELAYED'); flush()
assert sorted(g.BOUGHT.values())==['2320:18','4289:8'] and 'bought 8 Salt and 18 Coarse Thread for 5s 40c' in g.SAID[len(g.SAID)] and 'Leatherworking' not in B()
shop(True); g.MONEY=100; ns.Offer(); assert 'Not enough money' in W_('Leatherworking')
shop(True); lua.execute('WARES[2][4]=3'); ns.Offer(); assert '3 Salt' in W_('Leatherworking')[0]
shop(); assert not g.ProfessionlightShop and not g.ProfessionlightFrame.shown and not len(g.BOUGHT) # hidden: nothing pops up
shop(True); g.SK[185]=lua.table(44,75); g.SK[165]=lua.table(71,150); ns.Offer(); assert 'Simple Wood' in W_('Camping')[0]; press('Camping'); assert all(x.startswith('4470') for x in g.BOUGHT.values())
# in the window itself: a button at the profession
shop(True); lua.execute('WARES[5]={2678,9,5,-1} WARES[6]={4536,25,5,-1}'); g.SK[185]=lua.table(58,150); g.BAG[5467]=3; g.BAG[5469]=3; g.RECIPE[6414]=True; ns.Offer()
b=B(); print({k:[strip(x) for x in ns.DealWords(v.deal).values()] for k,v in b.items()})
c=b['Cooking']; assert c.deal.title=='Roasted Kodo Meat' and strip(ns.DealWords(c.deal)[1])=='5 Mild Spices  9c'
c.onOnClick(c); assert list(g.BOUGHT.values())==['2678:5']; flush()
c=B()['Cooking']; assert c.deal.title=='Cooking' and 'Shiny Red Apple' in ns.DealWords(c.deal)[1]
b=B()['Leatherworking']; b.onOnClick(b); flush(); assert 'Leatherworking' not in B() and '4289:8' in g.BOUGHT.values()
g.MerchantFrame.s=False; fire('MERCHANT_CLOSED'); flush(); assert not B()
g.MerchantFrame.s=True; ns.db.buy=False; ns.Offer(); assert not B()
print('till ok')
