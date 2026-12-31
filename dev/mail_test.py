import runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I.update({900050:('Feathered Arrow','',6,2,30,''),900052:('Bow','INVTYPE_RANGED',2,2,1,'(5.0 damage per second)'),900070:('Old Pants','INVTYPE_LEGS',4,2,1,'1 Armor')})
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
for i in I: g.ITEMS[i].price=8
lua.execute('''function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end}
LootlightAccount={chars={["Sakima-R-Wildmane"]={name="Sakima",last="Wildmane",class="Hunter",token="HUNTER",level=26,side="Horde",spec="ranged",skills={},gear={[18]=LK(900052)}}}}
BAGS={[0]={{900050,200},{900050,200},{118,5},{900050,40}}} LOCK={} SOLD={} HAND=nil
C_Container={GetContainerNumSlots=function(b) return BAGS[b] and 16 or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2],isBound=false,isLocked=LOCK[s] or false} end,
 PickupContainerItem=function(b,s) assert(not LOCK[s]) HAND=s end,UseContainerItem=function(b,s) SOLD[#SOLD+1]=s BAGS[b][s]=nil end}
MAILS={} function HasSendMailItem(i) return MAILS[i]~=nil end function ClickSendMailItemButton(i) assert(not MAILS[i]) MAILS[i]=HAND LOCK[HAND]=true HAND=nil end function CursorHasItem() return HAND~=nil end function ClearCursor() HAND=nil end
local mk=CreateFrame function CreateFrame(t,n,p,k) local f=mk(t,n) f.shown=true f.GetFrameLevel=function() return 1 end f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v and true or false end if t=="Button" then BT=BT or {} BT[#BT+1]=f end return f end
local function F(v) return {s=v,IsShown=function(x) return x.s end} end
MailFrame=F(true) MerchantFrame=F(false) SendMailFrame=F(false) MailFrameTab2={Click=function() SendMailFrame.s=true end} SendMailNameEditBox={t="",GetText=function(s) return s.t end,SetText=function(s,v) s.t=v end}
function BTN(x) for _,b in ipairs(BT) do if b.shown and b.text==x and b.e then return b end end end function RUN() for i=1,4 do local t=W.timers W.timers={} for _,f in ipairs(t) do f() end end end W.timers={}''')
fire('MAIL_SHOW'); g.RUN(); assert g.LootlightBags.shown
b=g.BTN('Add to mail'); assert b; b.onOnClick(b); g.RUN()
assert list(g.MAILS.values())==[1,2,4] and g.SendMailFrame.s and g.SendMailNameEditBox.t=='Sakima Wildmane'
print('in the mail:',list(g.MAILS.values()),g.SendMailNameEditBox.t); assert list(g.MAILS.values())==[1,2,4] and not g.BTN('Add to mail')
# a name typed by the player stays; an unknown last name is said, never guessed; a full mail
lua.execute('LOCK={} MAILS={} SendMailNameEditBox.t="Drak Cindermaw"'); fire('MAIL_SEND_INFO_UPDATE'); g.RUN(); b=g.BTN('Add to mail'); b.onOnClick(b); g.RUN(); assert g.SendMailNameEditBox.t=='Drak Cindermaw'
lua.execute('LOCK={} MAILS={} SendMailNameEditBox.t="" for _,c in pairs(LootlightAccount.chars) do c.last=nil end'); fire('MAIL_SEND_INFO_UPDATE'); g.RUN(); b=g.BTN('Add to mail'); b.onOnClick(b); g.RUN(); print(strip(g.SAY[len(g.SAY)])); assert g.SendMailNameEditBox.t=='' and 'last name' in g.SAY[len(g.SAY)]
lua.execute('LOCK={} for i=1,12 do MAILS[i]=99 end'); fire('MAIL_SEND_INFO_UPDATE'); g.RUN(); b=g.BTN('Add to mail'); b.onOnClick(b); assert 'full' in g.SAY[len(g.SAY)]
# room for one of the three piles: that one goes, the rest is said
lua.execute('LOCK={} MAILS={} for i=1,(ATTACHMENTS_MAX_SEND or 7)-1 do MAILS[i]=99 end'); fire('MAIL_SEND_INFO_UPDATE'); g.RUN(); b=g.BTN('Add to mail'); b.onOnClick(b); g.RUN(); assert any('full' in x for x in list(g.SAY.values())[-2:]) and [x for x in g.MAILS.values() if x!=99]==[1] and g.BTN('Add to mail')
g.MailFrame.s=False; fire('MAIL_CLOSED'); g.RUN(); assert not g.LootlightBags.shown
# at a vendor
lua.execute('LootlightAccount={chars={}} LOCK={} MerchantFrame.s=true'); fire('MERCHANT_SHOW'); g.RUN(); assert g.LootlightBags.shown
b=g.BTN('Sell all'); print('sell',strip(b.e.link),b.e.n); g.MerchantFrame.s=False; b.onOnClick(b); assert len(g.SOLD)==0; g.MerchantFrame.s=True; b.onOnClick(b); g.RUN(); assert list(g.SOLD.values())==[1,2,4]
g.MerchantFrame.s=False
# noting itself with the last name, the old note goes
lua.execute('LootlightAccount={chars={["Testar-R"]={name="Testar",token="DRUID",level=17}}} local o=UnitName function UnitName() return "Testar","Longhorn" end'); ns.NoteSelf(); c=dict(g.LootlightAccount.chars.items()); print({k:v.last for k,v in c.items()}); assert list(c)==['Testar-R-Longhorn'] and ns.NoOthers()
print('mail ok')
