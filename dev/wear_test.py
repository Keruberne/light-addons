import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
def gear(n,loc,tip,c=4,s=2,m=1): return (n,loc,c,s,m,tip)
I={1:gear('Old Gloves','INVTYPE_HAND','20 Armor\n+1 Strength\n+1 Agility'),2:gear('Heat Resistant Mitts','INVTYPE_HAND','40 Armor\n+3 Strength\n+3 Agility'),
3:gear('Apothecary Gloves','INVTYPE_HAND','21 Armor\nEquip: +2 Herbalism Skill\nEquip: +4 Spell Power',s=1),4:gear('Great Gloves','INVTYPE_HAND','60 Armor\n+9 Strength\n+9 Agility'),
5:gear('High Gloves','INVTYPE_HAND','60 Armor\n+12 Strength\n+12 Agility',m=40),6:gear('Loose Gloves','INVTYPE_HAND','60 Armor\n+15 Strength\n+15 Agility'),
7:gear('Zap Ring','INVTYPE_FINGER','+1 Agility\nChance on hit: Zaps.',s=0),8:gear('Agi Ring','INVTYPE_FINGER','+4 Agility',s=0),9:gear('Sta Ring','INVTYPE_FINGER','+1 Stamina',s=0),
10:gear('Pole','INVTYPE_2HWEAPON','(2.0 damage per second)',c=2,s=20),11:gear('Good Staff','INVTYPE_2HWEAPON','(20.0 damage per second)\n+9 Strength',c=2,s=10),12:gear('Weak But Fun','INVTYPE_HAND','20 Armor\n+1 Strength\nUse: Sparks.')}
def go(worn):
    lua,g,ns,fire=mk('DRUID',22,I,worn,('Staves','Fishing'))
    lua.execute('''BAGS={[0]={}} EQ={} OK=true ERR={} function UnitIsDeadOrGhost() return false end UIErrorsFrame={AddMessage=function(s,t) ERR[#ERR+1]=t end}
    C_Container={GetContainerNumSlots=function(b) return b==0 and 16 or 0 end,GetContainerNumFreeSlots=function(b) return b==0 and 9 or 0,0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b] and BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=1,isBound=e[2],isLocked=false} end}
    C_Item.EquipItemByName=function(l,slot) EQ[#EQ+1]=slot if not OK then return end for s=1,16 do local e=BAGS[0][s] if e and LK(e[1])==l then local o=WORN[slot] WORN[slot]=e[1] BAGS[0][s]=o and {o,true} or nil return end end end
    function RUN() for i=1,14 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end end''')
    fire('PLAYER_ENTERING_WORLD',True); g.RUN(); return lua,g,ns,fire
def get(i,bound=True):
    for s in range(1,17):
        if g.BAGS[0][s] is None: g.BAGS[0][s]=lua.table(i,bound); break
    fire('BAG_UPDATE_DELAYED'); g.RUN()
lua,g,ns,fire=go({10:1,11:7,12:9})
v=ns.Judge(g.LK(3)); print('cloth:',v.kind,v.text); assert v.kind in('down',) and 'special' not in v.text
v=ns.Judge(g.LK(12)); print('fun:',v.kind,v.text)
get(3); assert g.WORN[10]==1 and len(g.EQ)==0
get(2); said=strip(g.SAY[len(g.SAY)]); print(said,'|',list(g.ERR.values())); assert g.WORN[10]==2 and 'equipped' in said and 'instead of' in said and 'Old Gloves' in said and 'Heat Resistant Mitts' in g.ERR[1]
fire('PLAYER_EQUIPMENT_CHANGED',10); g.RUN(); assert g.WORN[10]==2 and len(g.EQ)==1
get(6,False); assert g.WORN[10]==2 # could still be sold
get(5); assert g.WORN[10]==2 # level 40
g.FIGHT=True; get(4); assert g.WORN[10]==2; g.FIGHT=False; fire('PLAYER_REGEN_ENABLED'); g.RUN(); assert g.WORN[10]==4 # after the fight
# taken off by hand: stays off
lua.execute('BAGS[0][9]={4,true} WORN[10]=nil'); fire('PLAYER_EQUIPMENT_CHANGED',10); fire('BAG_UPDATE_DELAYED'); g.RUN(); assert g.WORN[10] is None
get(8); print('ring:',g.WORN[11],g.WORN[12]); assert g.WORN[12]==8 and g.WORN[11]==7
# in place of the fishing pole never; from the bank or a shop never; switched off
lua,g,ns,fire=go({16:10,10:1}); get(11); assert g.WORN[16]==10
fire('BANKFRAME_OPENED'); get(2); fire('BANKFRAME_CLOSED'); g.RUN(); fire('BAG_UPDATE_DELAYED'); g.RUN(); assert g.WORN[10]==1
ns.db.wear=False; get(4); assert g.WORN[10]==1
# what lay there at login is not new; refused by the game: said once
lua,g,ns,fire=go({10:1}); g.OK=False; get(2); s=strip(g.SAY[len(g.SAY)]); print(s,len(g.EQ)); assert 'Do it yourself' in s and len(g.EQ)<=4; n=len(g.EQ); fire('BAG_UPDATE_DELAYED'); g.RUN(); assert len(g.EQ)==n
# nothing worn there: also what binds when put on, and the game's question is answered; the slot of another is not touched
def boe(worn,ask=True,quality=2):
    global lua,g,ns,fire
    lua,g,ns,fire=go(worn)
    lua.execute("""PEND=nil HID=0 local eq=C_Item.EquipItemByName C_Item.EquipItemByName=function(l,s) PEND={l,s} ASKS=(ASKS or 0)+1 FIREB(s) end EquipPendingItem=function(s) if GRANT and PEND and PEND[2]==s then eq(PEND[1],s) end end StaticPopup_Hide=function() HID=HID+1 end
    local gi=C_Item.GetItemInfo C_Item.GetItemInfo=function(l) local r={gi(l)} if not r[1] then return end r[3]=QUAL return unpack(r,1,14) end""")
    g.FIREB=lambda s: fire('EQUIP_BIND_CONFIRM',s); g.GRANT=ask; g.QUAL=quality
boe({}); get(4,False); assert g.WORN[10]==4 and g.HID==1 and 'Great Gloves' in strip(g.SAY[len(g.SAY)])
fire('EQUIP_BIND_CONFIRM',10); assert g.WORN[10]==4 # a question of the player's own is left to him
boe({10:1}); get(4,False); assert g.WORN[10]==1 and not g.ASKS
boe({},quality=3); get(4,False); assert g.WORN[10] is None and not g.ASKS
boe({}); ns.db.bare=False; get(4,False); assert not g.ASKS
boe({}); lua.execute('Auctionator={API={v1={GetAuctionPriceByItemID=function() return 20000 end}}}'); get(4,False); assert not g.ASKS
boe({},ask=False); get(4,False); assert g.WORN[10] is None and g.ASKS==1 and g.HID==0 # refused: asked once, the game's window stays
# a reload just before or just after something better came: still put on; what lay there before the reload is not
def start(had,bag):
    global lua,g,ns,fire
    real=go.__globals__['mk']
    def mk2(*a):
        t=real(*a); lu,G,N,fi=t
        if had is not None: N.db.had=lu.table_from({k:True for k in had})
        def fi2(e,*x):
            if e=='PLAYER_ENTERING_WORLD': G.BAGS[0][3]=lu.table(bag,True)
            return fi(e,*x)
        return lu,G,N,fi2
    go.__globals__['mk']=mk2; lua,g,ns,fire=go({10:1}); go.__globals__['mk']=real
start(['1'],2); assert g.WORN[10]==2; print('after a reload: on')
start(['1','2'],2); assert g.WORN[10]==1
start(None,2); assert g.WORN[10]==1 # the first time with this version nothing is known
print('wear ok')
