"""The bag window: as high as it has to be, and beside the vendor, the mail or the bank; where the player put it otherwise."""
import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; I=dict(T['I'])
lua,g,ns,fire=mk('DRUID',22,I,{},('Staves',))
lua.execute('''local mc=CreateFrame function CreateFrame(k,n,p,...) local f=mc(k,n,p,...) rawset(f,"SetPoint",function(s,...) s.at={...} end) rawset(f,"SetHeight",function(s,h) s.h=h end) rawset(f,"GetEffectiveScale",function() return 1 end) rawset(f,"GetLeft",function(s) return s.x or 100 end) rawset(f,"GetTop",function(s) return 700 end) return f end
UIParent.GetWidth=function() return 1920 end UIParent.GetEffectiveScale=function() return 1 end
function win(l,r) local f=CreateFrame("Frame") f.GetRight=function() return r end f.x=l f.shown=false return f end MerchantFrame=win(16,352) AuctionHouseFrame=win(1100,1900) MailFrame=win(16,352)''')
same=lua.eval('function(a,b) return rawequal(a,b) end')
ns.ShowBags('keep'); b=g.LootlightBags; print(list(b.at.values())[0],b.h); assert b.at[1]=='CENTER' and b.h is not None
b.x=300; b.onOnDragStop(b); assert ns.db.bagsAt[1]==300; b.shown=False; ns.ShowBags('keep'); assert b.at[1]=='TOPLEFT' and same(b.at[2],g.UIParent) and b.at[4]==300
b.shown=False; g.MerchantFrame.shown=True; ns.ShowBags('go'); assert b.at[1]=='TOPLEFT' and same(b.at[2],g.MerchantFrame) and b.at[3]=='TOPRIGHT'
b.onOnDragStop(b); assert b.moved and ns.db.bagsAt[1]==300; b.at=None; ns.Redraw(); assert b.at is None # moved by hand: stays
g.MerchantFrame.shown=False; ns.Redraw(); assert same(b.at[2],g.UIParent)
g.AuctionHouseFrame.shown=True; ns.Redraw(); assert b.at[1]=='TOPRIGHT' and same(b.at[2],g.AuctionHouseFrame) # no room on the right
ns.db.beside=False; ns.PlaceBags(); assert same(b.at[2],g.UIParent)
ns.db.beside=True
g.AuctionHouseFrame.shown=False; b.shown=False
ns.VendorButton(); lua.execute('for _,f in ipairs(frames) do if f.text=="My bags" and f.onOnClick then UB=f end end'); u=g.UB; assert u.shown
g.MerchantFrame.shown=True; u.onOnClick(u); assert b.shown and same(b.at[2],g.MerchantFrame); u.onOnClick(u); assert not b.shown
assert g.opened is None
ns.db.under=False; ns.VendorButton(); assert not u.shown
g.MerchantFrame.shown=True; ns.ShowBags('keep'); h=b.h; lua.execute('LootlightBags.sum=setmetatable({GetStringHeight=function() return 60 end},{__index=function() return function() end end})'); ns.Redraw(); print('height',h,b.h); assert b.h==h-32+80 # long words below the lines make it higher
print('window ok')
