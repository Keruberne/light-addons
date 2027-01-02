"""Baglight: follows the game's own bags, the items in their place or in groups, signs from Lootlight, other characters, nothing moves below the mouse."""
import re, lupa.lua51 as L
from test import MOCK
strip=lambda t:re.sub(r'\|c........|\|r','',str(t or ''))
def new(db=None,bagnon=False,loot=True):
    lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(MOCK); g=lua.globals(); g.BAGNON=bagnon
    lua.execute('''NS={} UISpecialFrames={} FIGHT=false function InCombatLockdown() return FIGHT end RELOADED=0 C_UI={Reload=function() RELOADED=RELOADED+1 end} OFF={} C_AddOns={IsAddOnLoaded=function(n) return n=="Bagnon" and BAGNON end,DisableAddOn=function(n,c) OFF[#OFF+1]=n end}
    SECRET=newproxy(true) function issecretvalue(v) return rawequal(v,SECRET) end
    Enum=Enum or {} Enum.BagIndex={Keyring=-1,Backpack=0,CharacterBankTab_1=6,CharacterBankTab_2=7,AccountBankTab_1=15} ME={"Ann","Longfield"} function UnitName(u) return ME[1],ME[2] end function GetRealmName() return "R" end function UnitClass() return "Druid","DRUID" end function UnitFactionGroup() return "Horde" end function GetMoney() return 35571 end
    SIZE={[0]=16,[1]=8,[6]=0} BAG={} IT={} local function l(id) return "|cff1eff00|Hitem:"..id..":0:0|h["..IT[id].n.."]|h|r" end LK=l
    C_Container={GetContainerNumSlots=function(b) return SIZE[b] or 0 end,GetContainerItemInfo=function(b,s) local i=BAG[b.."/"..s] if i then return {hyperlink=l(i[1]),stackCount=i[2] or 1,iconFileID=i[1],quality=IT[i[1]].q,isBound=false,isLocked=i.locked or false} end end,GetContainerItemQuestInfo=function(b,s) local i=BAG[b.."/"..s] return {isQuestItem=i and IT[i[1]].c==12 or false} end,GetContainerItemCooldown=function() return 0,0,1 end,SortBags=function() SORTED=(SORTED or 0)+1 end}
    local function id(x) return tonumber(tostring(x):match("item:(%d+)")) or tonumber(x) end C_Item={GetItemInfo=function(x) local i=IT[id(x)] if i then return i.n,l(id(x)),i.q,1,1,i.k or "",i.s or "",1,"",id(x),1,i.c,0 end end,GetItemInfoInstant=function(x) local i=IT[id(x)] return id(x),"","","",1,i.c,0 end,GetItemIconByID=function(x) return x end}
    ITEM_QUALITY_COLORS={} for i=0,5 do ITEM_QUALITY_COLORS[i]={r=1,g=1,b=1} end
    local mk=CreateFrame function CreateFrame(k,n,p,...) local f=mk(k,n,p,...) f.kind=k f.par=p f.SetParent=function(s,q) s.par=q end f.GetParent=function(s) return s.par end f.SetID=function(s,i) s.id=i end f.GetID=function(s) return s.id end f.GetName=function() return n end f.SetPoint=function(s,...) s.at={...} end f.SetAlpha=function(s,a) s.alpha=a end f.IsShown=function(s) return s.shown~=false end f.IsMouseOver=function(s) return OVER or false end
      local sh,hd=f.Show,f.Hide f.Show=function(s) s.shown=true end f.Hide=function(s) local was=s.shown~=false s.shown=false if was and rawget(s,"onOnHide") then s.onOnHide(s) end end f.SetShown=function(s,v) if v then s:Show() else s:Hide() end end
      if k=="ItemButton" then WRITES=0 for _,n in ipairs({"icon","IconBorder","IconQuestTexture","NewItemTexture","JunkIcon","BattlepayItemTexture"}) do f[n]=f:CreateTexture() end f.newitemglowAnim=mk("Anim") f.Count=f:CreateFontString() f.Cooldown=mk("Cooldown") f.Cooldown.SetCooldown=function() end local raw=f f=setmetatable({},{__index=raw,__newindex=function(t,key,v) if key=="id" or key=="at" or key=="alpha" or key=="shown" or key=="par" then raw[key]=v else WRITES=WRITES+1 error("wrote "..key.." on an item button") end end}) end return f end
    -- the game's own bags
    ContainerFrameCombinedBags=CreateFrame("Frame","ContainerFrameCombinedBags",UIParent) ContainerFrameCombinedBags.shown=false ContainerFrameContainer=CreateFrame("Frame") local c1=CreateFrame("Frame","ContainerFrame1",ContainerFrameContainer) c1.shown=false ContainerFrameContainer.ContainerFrames={c1}
    function IsAnyStandardHeldBagOpen() return ContainerFrameCombinedBags.shown end function OpenAllBags() ContainerFrameCombinedBags.shown=true end function CloseAllBags() ContainerFrameCombinedBags.shown=false end function ToggleAllBags() if ContainerFrameCombinedBags.shown then CloseAllBags() else OpenAllBags() end end
    function hooksecurefunc(n,f) local o=_G[n] _G[n]=function(...) o(...) f(...) end end ACT={} MARKED=0''')
    if loot: lua.execute('Lootlight={Signs=function() ASKED=(ASKED or 0)+1 return ACT,false end,Mark=function(b,l,j,f) MARKED=MARKED+1 end,List=function() LISTED=true end}')
    items={1:('Linen Cloth',1,7,'Trade Goods','Cloth'),2:('Sharp Axe',2,2,'Weapon','Axes'),3:('Big Roast',1,0,'Consumable','Food'),4:('Broken Tooth',0,15,'Junk',''),5:('Sealed Letter',1,12,'Quest',''),6:('Iron Key',1,13,'Key','')}
    for i,(n,q,c,k,s) in items.items(): g.IT[i]=lua.table_from({'n':n,'q':q,'c':c,'k':k,'s':s})
    run=lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Baglight",NS) end')
    for f in('Menu','Svenska','UI','Count','Bags'): run(open(f'Baglight/{f}.lua',encoding='utf8').read(),'@'+f)
    if db: g.BaglightDB=lua.table_from(db)
    g.fire('PLAYER_LOGIN'); g.flush(); return lua,g,g.NS
def put(g,lua,k,*v): g.BAG[k]=lua.table(*v) if v else None
def fill(lua,g):
    for k,v in {'0/1':(1,20),'0/3':(2,),'0/5':(3,5),'1/2':(4,),'1/4':(5,),'0/7':(1,7)}.items(): put(g,lua,k,*v)
def shown(g,lua): return {(b.par.id,b.id):(b.at[4],b.at[5]) for b in g.BUT() if b.shown}
def grab(lua): lua.execute('''function up(fn,n) for i=1,60 do local k,v=debug.getupvalue(fn,i) if k==n then return v end end end function BUT() local o={} for _,l in pairs(up(up(NS.Layout,"draw"),"buttons")) do for _,b in pairs(l) do o[#o+1]=b end end return unpack(o) end''')
lua,g,ns=new(); grab(lua); fill(lua,g); own=g.ContainerFrameCombinedBags; HOME=lua.eval('function() return rawequal(ContainerFrameCombinedBags.par,UIParent) end')
g.ToggleAllBags(); g.flush(); assert not g.BaglightFrame and HOME() # off: the game's own
g.ToggleAllBags(); ns.Switch(); assert ns.db.on and not HOME() and not own.par.shown
g.ToggleAllBags(); g.flush(); w=g.BaglightFrame; assert w.shown; S=shown(g,lua); assert len(S)==24 and g.WRITES==0
assert S[(0,1)]==(12,-58) and S[(0,2)]==(53,-58) and S[(0,11)]==(12,-99) and S[(1,1)][1]==-99
B={(b.par.id,b.id):b for b in g.BUT()}; assert B[(0,1)].Count.text==20 and B[(0,3)].icon.shown is not False and g.MARKED>=24
g.ToggleAllBags(); g.flush(); assert not w.shown; g.OpenAllBags(); g.flush(); assert w.shown; w.Hide(w); assert not own.shown; g.flush(); assert not w.shown # Escape closes the game's too
# a fight: opens as well
g.FIGHT=True; g.ToggleAllBags(); g.flush(); assert w.shown; g.FIGHT=False
# groups, with what Lootlight says
g.ACT[1002]='go'; g.ACT[3]='use'; g.ACT[1]='keep'; ns.db.groups=True; ns.Layout(); S=shown(g,lua); print(S); assert len(S)==7
heads=[h.text for h in lua.eval('function() local o={} for _,h in ipairs(up(up(up(NS.Layout,"draw"),"lay"),"heads")) do if h.shown~=false then o[#o+1]=h end end return unpack(o) end')()]; print(heads); assert heads==['Use now','Can go','Quests','Food and potions','Materials','Free']
# nothing moves below the mouse; once it is gone, all is in order again
g.OVER=True; put(g,lua,'0/3'); g.ACT[3]=None; 
lua.execute('AFTER={} C_Timer.After=function(t,f) AFTER[#AFTER+1]=f end function LATER() local l=AFTER AFTER={} for _,f in ipairs(l) do f() end end'); g.fire('BAG_UPDATE_DELAYED'); g.LATER(); assert shown(g,lua)==S; g.LATER(); assert shown(g,lua)==S
g.OVER=False; g.LATER(); S2=shown(g,lua); assert S2!=S and (0,3) not in {k for k in S2 if k!=(0,2)}; 
# searching dims the others and moves nothing
e=g.BaglightSearch; lua.execute('BaglightSearch.GetText=function() return TXT end'); g.TXT=' CLOTH '; e.onOnTextChanged(e); al={(b.par.id,b.id):b.alpha for b in g.BUT() if b.shown}; print(al); assert al[(0,1)]==1 and al[(0,5)]==.2 and shown(g,lua)==S2; g.TXT=''; e.onOnTextChanged(e)
# notes: this character and its bank; another one looks at them
g.SIZE[6]=4; put(g,lua,'6/2',2); g.fire('BANKFRAME_OPENED'); g.LATER(); c=g.BaglightAccount.chars['Ann Longfield-R']; assert len(c.bags)==5 and c.bags[1][1]=='item:1:0:0' and len(c.bank)==1 and c.money==35571; g.fire('BANKFRAME_CLOSED')
g.SIZE[6]=0; g.fire('PLAYER_LOGOUT'); assert len(g.BaglightAccount.chars['Ann Longfield-R'].bank)==1
lua.execute('ME={"Bo","Short"}'); w.who.onOnClick(w.who); p=lua.eval('up(up(NS.Layout,"draw") and BaglightFrame.who.onOnClick,"picker")'); R=[r.text.text for r in p.rows.values() if r.shown]; print(R); assert R==['My bags','Ann Longfield']
p.rows[2].onOnClick(p.rows[2]); assert w.who.text=='Ann Longfield' and not [k for k in shown(g,lua) if k[0]<6]; gh=lua.eval('up(up(up(NS.Layout,"draw"),"ghost"),"ghosts")'); assert sum(1 for x in gh.values() if x.shown)==6 and gh[1].link=='item:1:0:0'
w.Hide(w); g.OpenAllBags(); g.LATER(); assert len(shown(g,lua))>0 and w.who.text=='Characters' # the next time the own bags
w.tidy.onOnClick(w.tidy); assert g.SORTED==1; ns.Switch(); assert HOME() and not w.shown # off: all is the game's again
# without Lootlight: grey things go, the rest by kind
lua,g,ns=new({'on':True,'groups':True},loot=False); grab(lua); fill(lua,g); g.OpenAllBags(); g.flush(); assert g.BaglightFrame.shown and len(shown(g,lua))==7
# Bagnon: asks first
lua,g,ns=new(bagnon=True); ns.Switch(); assert not ns.db.on and g.BaglightAsk.shown; y=next(f for f in g.frames.values() if f.text=='Yes'); y.onOnClick(y); assert ns.db.on and g.RELOADED==1 and 'Bagnon' in list(g.OFF.values())
lua,g,ns=new({'on':True},bagnon=True); assert not ns.db.on
ns.ToggleOptions(); ns.ShowHelp(); assert g.BaglightHelpWindow.shown
# the bank: our window, the game's one unseen but open; "Bag places" brings it back; closing it takes both away
lua,g,ns=new({'on':True}); grab(lua); fill(lua,g)
lua.execute('BankFrame=CreateFrame("Frame","BankFrame",UIParent) BankFrame.sc=1 BankFrame.SetScale=function(s,v) s.sc=v end BankFrame.GetScale=function(s) return s.sc end CLOSED=0 C_Bank={CloseBankFrame=function() CLOSED=CLOSED+1 end} Enum.BankType={Character=0} C_Container.SortBank=function(t) SB=t end AFTER={} C_Timer.After=function(t,f) AFTER[#AFTER+1]=f end function LATER() local l=AFTER AFTER={} for _,f in ipairs(l) do f() end end')
g.OpenAllBags(); g.LATER(); n=len(shown(g,lua)); assert n==24
g.SIZE[6]=24; g.SIZE[7]=6; put(g,lua,'6/2',1,20); put(g,lua,'7/1',2); g.fire('BANKFRAME_OPENED'); g.LATER(); v=g.BaglightBank; S=shown(g,lua); assert v.shown and g.BankFrame.sc==.01 and g.BankFrame.alpha==0 and len(S)==54 and S[(6,1)]==(12,-58) and (7,6) in S and v.room.text=='2/30'
g.LATER(); put(g,lua,'6/5',3,2); g.fire('BAG_UPDATE_DELAYED'); g.LATER(); assert v.room.text=='3/30' and len(shown(g,lua))==54
ns.BankSwitch('theirs'); assert not v.shown and g.BankFrame.sc==1 and g.BankFrame.alpha==1; ns.Layout(); assert not v.shown
g.fire('BANKFRAME_CLOSED'); g.fire('BANKFRAME_OPENED'); g.LATER(); assert v.shown and g.BankFrame.sc==.01; g.fire('BANKFRAME_CLOSED'); assert not v.shown and g.BankFrame.sc==1
ns.db.bank=False; g.fire('BANKFRAME_OPENED'); g.LATER(); assert not v.shown and g.BankFrame.sc==1; g.fire('BANKFRAME_CLOSED'); ns.db.bank=True; g.SIZE[6]=0; g.SIZE[7]=0
# the counts: who has how many; the own bags alone say nothing
C=lambda i:[(re.sub(r'\|c.{8}|\|r|\|A.*?\|a ?','',l[1]),re.sub(r'\|c.{8}|\|r','',l[2])) for l in ns.Counts(i)[0].values()]
print(C(1)); assert C(1)==[('Ann Longfield','Bags 27  Bank 20  47')] and C(4)==[]
lua.execute('ME={"Bo","Short"}'); g.BAG=lua.table(); put(g,lua,'0/1',1,3); g.fire('BAG_UPDATE_DELAYED'); print(C(1)); assert C(1)==[('Bo Short','Bags 3  3'),('Ann Longfield','Bags 27  Bank 20  47')] and ns.Counts(1)[1]==50 and C(4)==[('Ann Longfield','Bags 1  1')]
# the guild's bank: each tab asked for, then noted; to look at from afar; forgotten again
lua.execute('QU={} Enum.PlayerInteractionType={GuildBanker=10} function GetGuildInfo() return "The Herd" end function GetNumGuildBankTabs() return 2 end function GetGuildBankTabInfo(i) return "Tab"..i,1,i==1 end function QueryGuildBankTab(i) QU[#QU+1]=i end function GetGuildBankItemLink(t,s) if t==1 and s==3 then return LK(1) end end function GetGuildBankItemInfo() return 1,12 end')
g.fire('PLAYER_INTERACTION_MANAGER_FRAME_SHOW',10); g.LATER(); g.LATER(); assert list(g.QU.values())==[1]; assert C(1)[-1]==('Guild bank: The Herd','12'); g.fire('GUILDBANKFRAME_CLOSED')
k='guild:The Herd-R'; assert ns.GuildOf(k).name=='The Herd' and len(ns.GuildTabs(ns.GuildOf(k)))==1
w=g.BaglightFrame; w.who.onOnClick(w.who); p=lua.eval('up(BaglightFrame.who.onOnClick,"picker")'); print([r.text.text for r in p.rows.values() if r.shown]); r=p.rows[3]; assert r.key==k; r.onOnClick(r,'LeftButton'); assert w.who.text=='The Herd'
lua.execute('function IsShiftKeyDown() return true end'); w.who.onOnClick(w.who); r=p.rows[3]; r.onOnClick(r,'RightButton'); assert ns.GuildOf(k) is None and w.who.text=='Characters'
print('baglight ok')
