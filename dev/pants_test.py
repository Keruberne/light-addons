s=open('/home/claude/build/mail_test.py').read().split("fire('MAIL_SHOW'); g.RUN(); assert g.LootlightBags.shown\nb=g.BTN")[0]
s=s.replace("mk('DRUID',18,I,{},","mk('DRUID',20,I,{7:900081},").replace("I.update({","I.update({900080:('Pants','INVTYPE_LEGS',4,2,10,'61 Armor\\n+2 Stamina\\nIncreases damage and healing done by magical spells and effects by up to 3.'),900081:('My Pants','INVTYPE_LEGS',4,2,10,'66 Armor\\n+5 Agility\\n+3 Stamina'),900082:('Grey Pants','INVTYPE_LEGS',4,1,1,'10 Armor'),")
s=s.replace("lua,g,ns,fire=mk","HOOK=None\nlua,g,ns,fire=mk",1)
exec(s)
lua.execute('''LootlightAccount={chars={["Semias-R-Oathbreaker"]={name="Semias",last="Oathbreaker",class="Paladin",token="PALADIN",level=12,side="Horde",spec="holy",skills={},gear={[7]=LK(900082)}}}}
BAGS={[0]={}} for i=1,7 do BAGS[0][i]={900080,1} end LOCK={}''')
def lists(): o,_=ns.Collect(); return {a:[(e.link.split('item:')[1][:6],e.n,e.slot,e.free) for e in o[a].values()] for a in('go','send','ask','keep')}
a=lists(); print(a); assert a['send']==[('900080',1,1,True)] and a['go']==[('900080',6,2,True)]
o,_=ns.Collect(); print(strip(o.send[1].text),'|',strip(o.go[1].text)); assert 'Semias (paladin)' in o.send[1].text and 'Semias' not in o.go[1].text
# into the mail: no second one is offered
lua.execute('function SendMail() end function hooksecurefunc(n,f) assert(n=="SendMail") POST=f end'); fire('MAIL_SHOW'); g.RUN(); b=g.BTN('Add to mail'); b.onOnClick(b); g.RUN(); a=lists(); print(a); assert a['send']==[('900080',1,1,False)] and a['go'][0][1]==6 and a['go'][0][3] and not g.BTN('Add to mail')
# sent: he needs none any more, until he is noted anew
lua.execute('POST(SendMailNameEditBox.t) BAGS[0][1]=nil LOCK={} MAILS={}')
if True:
    fire('MAIL_SEND_SUCCESS'); a=lists(); print(a); assert a['send']==[] and a['go'][0][1]==6
    lua.execute('for _,c in pairs(LootlightAccount.chars) do c.sent=nil end'); assert lists()['send']
# at a vendor: the six, one a click, never the one to send
g.MailFrame.s=False; fire('MAIL_CLOSED'); lua.execute('LOCK={} MAILS={} SOLD={} BAGS={[0]={}} for i=1,7 do BAGS[0][i]={900080,1} end MerchantFrame.s=true'); ns.ShowBags('go'); g.RUN()
b=g.BTN('Sell all'); b.onOnClick(b); g.RUN(); assert not g.BTN('Sell all')
print(list(g.SOLD.values())); assert sorted(g.SOLD.values())==[2,3,4,5,6,7]
# two who want it: two
lua.execute('BAGS={[0]={}} for i=1,7 do BAGS[0][i]={900080,1} end LootlightAccount.chars.B={name="Bo",last="X",class="Paladin",token="PALADIN",level=14,side="Horde",spec="holy",skills={},gear={[7]=LK(900082)}}'); a=lists(); assert a['send'][0][1]==2 and a['go'][0][1]==5
print('pants ok')
