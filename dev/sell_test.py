import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
S='INVTYPE_CLOAK'
I.update({1:('Barkeeper Cloak',S,4,1,1,'16 Armor\n+3 Stamina'),3:('Fine Leather Cloak',S,4,1,10,'14 Armor\n+2 Stamina'),4:('Quest Cloak',S,4,1,1,'10 Armor\n+1 Stamina'),5:('Blue Cloak',S,4,1,1,'9 Armor'),6:('Odd Cloak',S,4,1,1,'9 Armor\nUse: Makes you fly.'),7:('Best Cloak',S,4,1,1,'40 Armor\n+9 Agility'),900006:I[900006],8:('Odd Wand','INVTYPE_RANGEDRIGHT',2,19,1,'16 - 31 Shadow Damage\n+2 Intellect')})
def go(ench=False,level=18):
    lua,g,ns,fire=mk('DRUID',level,I,{15:1},('Staves',))
    lua.execute('''function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function(l) return l==333 and %s and {rank=1,maxRank=75} or nil end}
    BIND={[1]=2,[3]=2,[4]=1,[5]=2,[6]=2,[7]=2,[8]=1} Q={[5]=3} local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={o(l)} local i=tonumber(tostring(l):match("item:(%%d+)")) if #t>0 then t[3]=Q[i] or 2 t[11]=267 t[14]=BIND[i] end return unpack(t,1,14) end
    BAGS={} SOLD={} function PUT(...) BAGS={[0]={...}} end
    C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 16 or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=1,isBound=e[2]} end,UseContainerItem=function(b,s) assert(MerchantFrame.s) SOLD[#SOLD+1]=BAGS[b][s][1] BAGS[b][s]=nil end}
    MerchantFrame={s=true,IsShown=function(s) return s.s end} C_Spell={GetSpellName=function(i) return "Disenchant" end}
    local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n) f.shown=true f.kind=k f.at={} f.SetAttribute=function(s,a,v) assert(not FIGHT) s.at[a]=v end f.GetFrameLevel=function() return 1 end if k and k:find("Secure") then DUST=DUST or {} DUST[#DUST+1]=f end return f end'''%('true' if ench else 'false'))
    fire('PLAYER_ENTERING_WORLD'); return lua,g,ns,fire
def shop(lua,g,fire):
    lua.execute('SOLD={} SAY={}'); g.MerchantFrame.s=True; fire('MERCHANT_SHOW'); lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end'); return list(g.SOLD.values())
lua,g,ns,fire=go()
# his Fine Leather Cloak: crafted, binds when worn, bound -> sold; the same unbound, a quest cloak never seen worn, blue, special -> not
lua.execute('PUT({3,true},{3,false},{4,true},{4,false},{5,true},{6,true},{900006,false})'); assert shop(lua,g,fire)==[3,4]
# the same quest cloak when the second set wants it: kept
lua.execute('PUT({4,true}) JS=NS.JudgeSecond NS.JudgeSecond=function() return {kind="up",text="Upgrade"},"Balance" end'); assert shop(lua,g,fire)==[]; lua.execute('NS.JudgeSecond=JS')
lua.execute('PUT({3,true},{3,false})'); assert shop(lua,g,fire)==[3]; print(strip(list(g.SAY.values())[0]))
# the red cross: bound and not for the class; not when it isn't bound, nor only later, nor blue, nor turned off
ns.db.never=True; lua.execute('PUT({8,true},{8,false})'); assert shop(lua,g,fire)==[8]; t=strip(list(g.SAY.values())[0]); print(t); assert 'nobody can use it. The vendor' in t
lua.execute('PUT({8,true}) NJ=NS.Judge NS.Judge=function(l) local v=NJ(l) if v then v.later=true end return v end'); assert shop(lua,g,fire)==[]; lua.execute('NS.Judge=NJ'); ns.db.never=False; assert shop(lua,g,fire)==[]; ns.db.never=True; lua.execute('Q[8]=3'); assert shop(lua,g,fire)==[]; lua.execute('Q[8]=nil')
# seen coming off, and not even bound: the quest cloak
lua.execute('PUT({4,false})')
def wear(i): g.WORN[15]=i; fire('PLAYER_EQUIPMENT_CHANGED',15)
wear(4); wear(1); assert shop(lua,g,fire)==[4]
# not bound and worth more at the Auction House: kept
wear(4); wear(1); lua.execute('Auctionator={API={v1={GetAuctionPriceByItemLink=function() return 90000 end}}} PUT({4,false})'); assert shop(lua,g,fire)==[]
lua.execute('PUT({3,true})'); assert shop(lua,g,fire)==[3]; lua.execute('Auctionator=nil PUT({4,false})'); assert shop(lua,g,fire)==[4]
# on and off again: left alone; better than worn: left alone
lua.execute('PUT({4,true})'); wear(4); wear(1); wear(4); wear(1); assert shop(lua,g,fire)==[]
lua.execute('PUT({7,true})'); assert shop(lua,g,fire)==[]
# an equipment set, the option off, the vendor closed at once
lua.execute('PUT({3,true}) C_EquipmentSet={GetEquipmentSetIDs=function() return {0} end,GetItemIDs=function() return {[15]=3} end}'); assert shop(lua,g,fire)==[]; lua.execute('C_EquipmentSet=nil')
ns.db.sell=False; assert shop(lua,g,fire)==[]; ns.db.sell=True
lua.execute('SOLD={}'); fire('MERCHANT_SHOW'); g.MerchantFrame.s=False; lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end'); assert len(g.SOLD)==0
# twelve of them: ten
lua.execute('PUT({3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true},{3,true})'); assert len(shop(lua,g,fire))==10
# an enchanter: nothing sold, a button once the vendor is closed
lua,g,ns,fire=go(True); lua.execute('PUT({3,true},{4,true})'); assert shop(lua,g,fire)==[]; B=g.LootlightBags; assert B.shown and g.DUST is None
g.MerchantFrame.s=False; fire('MERCHANT_CLOSED'); lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end'); assert B.shown
d=[x for x in g.DUST.values() if x.shown]; assert len(d)==2 and d[0].at.type=='spell' and d[0].at.spell=='Disenchant' and d[0].at['target-bag']==0 and sorted(x.at['target-slot'] for x in d)==[1,2]
v=ns.Keep(g.LK(3),1,True); print(strip(v.text)); assert 'disenchant it' in v.text
fire('PLAYER_REGEN_DISABLED'); g.FIGHT=True; assert not B.shown; ns.ShowBags(); assert not B.shown; g.FIGHT=False; ns.ShowBags(); assert B.shown
# whom it knows
ns.ShowBags('send'); print(strip(B.sum.text)); assert 'none of your other characters' in B.sum.text
print(strip(ns.Keep(g.LK(900006),200,False).text)); assert 'Log in with it once' in ns.Keep(g.LK(900006),200,False).text
# a bear is a cat as well: a ring that is worse for the one and better for the other stays
F='INVTYPE_FINGER'; J=dict(I); J.update({21:('Agile Ring',F,4,0,1,'+3 Agility\n+1 Stamina'),22:('Hardy Ring',F,4,0,1,'+1 Strength\n+3 Stamina'),23:('Odd Loop',F,4,0,1,'+3 Strength\n+5 Intellect'),24:('Dull Loop',F,4,0,1,'+1 Strength')})
lua,g,ns,fire=mk('DRUID',23,J,{11:21,12:22},('Staves',)); ns.db.spec='bear'; lua.execute('local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={o(l)} if #t>0 then t[3]=2 t[11]=267 t[14]=1 end return unpack(t,1,14) end')
k=ns.Keep(g.LK(23),1,True); print(k.act,k.text); assert ns.Judge(g.LK(23)).kind=='down' and k.act=='keep' and 'Cat form' in k.text and not ns.Replaced(g.LK(23),True) and ns.Replaced(g.LK(24),True)
ns.db.spec2='none'; assert ns.Replaced(g.LK(23),True)
# with two rings on, the tooltip says which one should go
lua,g,ns,fire=mk('DRUID',23,J,{11:21,12:23},('Staves',)); ns.db.spec='bear'; ns.db.tip=True
lua.execute('SAID={} GameTooltip.AddLine=function(s,t) SAID[#SAID+1]=t end GameTooltip.l=LK(22) if TIP then TIP(GameTooltip,{id=22}) end'); said=[strip(x) for x in g.SAID.values()]; print(said)
assert any('Bear tank:' in x and x.endswith('better (instead of Odd Loop)') for x in said)
# bear and cat: what is better for the bear alone is not sold
lua,g,ns,fire=mk('DRUID',23,J,{11:21,12:23},('Staves',)); ns.db.spec='both'; lua.execute('local o=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local t={o(l)} if #t>0 then t[3]=2 t[11]=837 t[14]=1 end return unpack(t,1,14) end')
k=ns.Keep(g.LK(22),1,True); print(ns.Judge(g.LK(22)).kind,k.act,k.text); assert ns.Judge(g.LK(22)).kind!='up' and k.act=='keep' and 'Bear form' in k.text and not ns.Replaced(g.LK(22),True) and ns.Replaced(g.LK(24),True)
g.UnitLevel=lua.eval('function() return 23 end'); ns.db.tip=True
def tip(i): lua.execute('SAID={} GameTooltip.AddLine=function(s,t) SAID[#SAID+1]=t end GameTooltip.l=LK(%d) TIP(GameTooltip,{id=%d})'%(i,i)); return [strip(x) for x in g.SAID.values()]
x=tip(22); print(x); assert any(l.startswith('Bear and cat: Worse') for l in x) and any(l.startswith('Bear form: Slightly better (instead of Odd Loop)') for l in x)
print('sell ok')
