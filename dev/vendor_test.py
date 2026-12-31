import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({900081:('Fang','',15,0,0,''),900082:('Talon','',15,0,0,''),3:('Rusty Sword','INVTYPE_WEAPON',2,7,1,'(1.0 damage per second)'),4:('Grey Staff','INVTYPE_2HWEAPON',2,10,1,'(9.0 damage per second)\n+5 Strength'),900090:('Rum','',0,8,18,''),900091:('Quest Hoof','',15,0,0,'')})
def go(worn={}):
    lua,g,ns,fire=mk('DRUID',22,I,worn,('Staves',))
    for i in I: g.ITEMS[i].price=10
    lua.execute('''Q={[900081]=0,[900082]=0,[3]=0,[4]=0} local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={o(l)} local i=tonumber(tostring(l):match("item:(%d+)")) if #t>0 then t[3]=Q[i] or 1 end return unpack(t,1,14) end
    BAGS={[0]={}} SOLD={} HOOK={} C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 40 or 0 end,GetContainerNumFreeSlots=function() return 9,0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b] and BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2] or 1,quality=Q[e[1]] or 1,isBound=true,isLocked=false} end}
    C_Container.UseContainerItem=function(b,s) assert(MerchantFrame.s) local e=BAGS[b][s] for _,f in ipairs(HOOK.UseContainerItem or {}) do f(b,s) end SOLD[#SOLD+1]=e[1] BB=BB or {} table.insert(BB,1,e[1]) BAGS[b][s]=nil end
    hooksecurefunc=function(t,n,f) if type(t)=="string" then f=n n=t end HOOK[n]=HOOK[n] or {} table.insert(HOOK[n],f) end
    GetBuybackItemLink=function(i) return BB and BB[i] and LK(BB[i]) end BuybackItem=function(i) local e=table.remove(BB,i) for _,f in ipairs(HOOK.BuybackItem or {}) do f(i) end BAGS[0][39]={e,1} end
    MerchantFrame={s=false,IsShown=function(s) return s.s end} CanMerchantRepair=function() return REP end GetRepairAllCost=function() return COST or 0,(COST or 0)>0 end MONEY=5000 GetMoney=function() return MONEY end RepairAllItems=function() MONEY=MONEY-COST COST=0 end
    C_AddOns={IsAddOnLoaded=function(n) return GOB==n,GOB==n end} C_Timer.After=function(d,f) W.timers[#W.timers+1]=f end NOWT=100 GetTime=function() return NOWT end
    function RUN() for i=1,8 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end end W.timers={}
    local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n) f.shown=true f.kind=t f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v and true or false end f.GetFrameLevel=function() return 1 end if t=="Button" then BT=BT or {} BT[#BT+1]=f end return f end
    function BTN(x) for _,b in ipairs(BT or {}) do if b.shown and b.text==x then return b end end end''')
    return lua,g,ns,fire
def put(*a): g.BAGS[0]=lua.table_from([lua.table(*x) for x in a])
def shop():
    lua.execute('SOLD={} SAY={}'); g.MerchantFrame.s=True; fire('MERCHANT_SHOW'); g.RUN(); return list(g.SOLD.values()),[strip(x) for x in g.SAY.values()]
def leave(): g.MerchantFrame.s=False; fire('MERCHANT_CLOSED'); g.RUN()
lua,g,ns,fire=go()
put((900081,3),(2589,5),(900082,1)); g.REP=True; g.COST=7
s,t=shop(); print(s,t); assert sorted(s)==[900081,900082] and any('repaired for 7c' in x for x in t) and any('sold 2 things' in x and '40c' in x for x in t); leave()
# many greys: all of them, a few at a time
put(*[(900081,1)]*30); s,t=shop(); print(len(s),t); assert len(s)==30; leave()
# a grey weapon that is the best one stays; a worse one goes
lua,g,ns,fire=go({16:4}); put((3,1)); s,_=shop(); assert s==[3]; leave()
lua,g,ns,fire=go({16:3}); put((4,1)); s,_=shop(); assert s==[]; leave()
# no money; the goblin is there: his job, said once
g.REP=True; g.COST=9000; _,t=shop(); assert any('costs' in x for x in t) and g.COST==9000; leave()
lua,g,ns,fire=go(); g.GOB='PocketGoblinForever'; g.REP=True; g.COST=7; put((900081,1)); s,t=shop(); assert s==[] and g.COST==7 and any('Pocket Goblin is on' in x for x in t); leave(); s,t=shop(); assert not any('Goblin' in x for x in t); leave()
# the player's word: keep and sell
lua,g,ns,fire=go(); L=g.LK(900081); ns.Mark(L,'keep'); put((900081,1)); s,_=shop(); assert s==[] and ns.Keep(L,1,True).act=='keep'; leave()
ns.Mark(L,None); s,_=shop(); assert s==[900081]; leave()
V=g.LK(900090); before=ns.Keep(V,1,True).act; ns.Mark(V,'sell'); put((900090,2)); s,_=shop(); print('rum was',before,'->',s); assert before=='keep' and s==[900090]; leave(); ns.Mark(V,None)
# the buttons on the list
put((900090,2)); ns.ShowBags('keep'); b=g.BTN('Junk'); assert b; b.onOnClick(b); assert ns.db.mine[900090]=='sell'; ns.ShowBags('go'); b=g.BTN('Undo'); assert b; b.onOnClick(b); assert ns.db.mine[900090] is None; ns.ToggleBags()
# learning: three vendors, then a question; ten piles at one vendor count once
for k in range(3):
    put((900090,1),(900090,1),(900090,1)); g.MerchantFrame.s=True; fire('MERCHANT_SHOW'); g.RUN()
    for z in (1,2,3): lua.execute('C_Container.UseContainerItem(0,%d)'%z)
    q=g.LootlightAsk; assert bool(q and q.shown)==(k==2),k; 
    if k<2: leave()
print(strip(q.text.text)); y=g.BTN('Yes, always'); y.onOnClick(y); assert ns.db.mine[900090]=='sell' and not q.shown; leave()
# sold by itself, bought back: keep it?
put((900090,1)); s,_=shop(); assert s==[900090]; fire('MERCHANT_UPDATE'); g.RUN(); lua.execute('BuybackItem(1)'); assert q.shown; print(strip(q.text.text)); n=g.BTN('No'); n.onOnClick(n); assert not q.shown and ns.db.mine[900090]=='sell'
leave(); print(len([1 for b in g.BT.values()])); ns.ToggleOptions(); print('options',g.LootlightOptions.shown)
print('vendor ok')
