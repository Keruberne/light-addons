"""Gathering the Cure: buy the Earthroot, or pick it with Herbalism."""
from test import *
def bw(px,py):
    F=lua.eval('NS.F[1413]'); return F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
def rows(h):
    ns.Refresh(); s=ns.steps[ns.cur]; print('%-26s [%s]'%(h,s.title),*['%s %s %s%s'%(r.state,r.goal.k,r.goal.text,' (along)' if r.along else '') for r in ns.rows.values()],sep=' | ')
    return [r for r in ns.rows.values() if r.state=="open"][0].goal
def root(n):
    g.BAG[2449]=n
    W.prog[6128]=lua.table(n>=5,horn[0]>=5)
for herb in (False,True):
  for sec in ('class/druid/cure-poison','horde/02-the-barrens'):
    print('---',sec,'herbalist' if herb else 'no herbalism'); horn=[0]
    lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False
    lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(i) if i==182 and %s then return {rank=40} end return nil end}'%('true' if herb else 'false'))
    ns.Open(sec); W.c=1; W.x,W.y=bw(52.0,30.4)
    for q in (6126,6127): W.done[q]=True
    W.on[6128]=True; W.lines[6128]=2; root(0)
    # as for the player: the guide already stands at the horns
    i=next(i for i,s in ns.steps.items() if any(o.q==6128 and o.k in 'OC' and o.who not in ('Auction House','Mailbox') for o in [s[j] for j in range(1,30)] if o)); ns.db.pos=i; ns.db.skip=lua.table()
    a=rows('none yet')
    if not herb:
        assert a.k=='C' and a.who=="Hula'mahi"
        root(3); a=rows('three bought'); assert a.k=='O' and 'Horn' in a.text
        horn[0]=5; root(3); a=rows('horns done'); assert a.k=='C' and a.min==5
        root(5); W.prog[6128]='all'; a=rows('all'); assert a.k=='T' or sec!='class/druid/cure-poison'
    else:
        assert a.k=='O'; horn[0]=5; root(0); a=rows('horns done'); assert 'Earthroot' in a.text

# sold out: on with the horns, and back later
for left,name in (('gone',"Hula'mahi"),(0,"Hula'mahi"),(3,"Hula'mahi"),(-1,"Hula'mahi"),(0,"Someone")):
  horn=[0]; lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False
  ns.Open('class/druid/cure-poison'); W.c=1; W.x,W.y=bw(52.0,30.4)
  for q in (6126,6127): W.done[q]=True
  W.on[6128]=True; W.lines[6128]=2; root(0); ns.db.pos=1; rows('sold out?')
  lua.execute('SAID={} NS.Say=function(s) SAID[#SAID+1]=s end NPC=UnitName UnitName=function(u) if u=="npc" then return "%s" end return NPC(u) end function GetMerchantNumItems() return 2 end function GetMerchantItemID(i) return i==2 and not GONE and 2449 or 1 end C_MerchantFrame={GetItemInfo=function(i) return {numAvailable=i==2 and %d or -1} end}'%(name,0 if left=='gone' else left)); g.GONE=left=='gone'
  g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush(); a=rows('  left %s, %s'%(left,name)); print('   ',list(g.SAID.values()))
  if left in(0,'gone') and name!='Someone':
    assert a.k=='O'; horn[0]=5; root(0); a=rows('  horns done'); assert a.k=='C'
    g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush(); a=rows('  still sold out'); print('   ',list(g.SAID.values())); assert a.who=='Auction House' and len(g.SAID)==2
    # the way there, from the shop: a flight, and no wavering between the two cities
    F=lua.eval('NS.Taxi'); 
    for i,n in F.items():
      if n[5] in ('Crossroads','The Crossroads','Orgrimmar','Thunder Bluff'): ns.db.taxi[i]=True
    ns.db.fly=True; W.x,W.y=bw(51.35,30.2); ns.Refresh(); first=[r.goal.mapf for r in ns.rows.values()][0]; print('    city',first)
    for px in (50.5,51,52,53): W.x,W.y=bw(px,30.4); ns.Refresh(); assert [r.goal.mapf for r in ns.rows.values()][0]==first
    P=ns.Points([r.goal for r in ns.rows.values()][0]); l=ns.Leg(W.x,W.y,1,P,None); l=l[0] if isinstance(l,tuple) else l; print('    way:',l and l.text.replace('\n',' / '))
    assert l and 'light master' in l.text
    # she has some again
    lua.execute('C_MerchantFrame.GetItemInfo=function(i) return {numAvailable=2} end GONEWAS=GONE GONE=false'); g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush(); a=rows('  she has some'); assert a.who=="Hula'mahi"
    lua.execute('C_MerchantFrame.GetItemInfo=function(i) return {numAvailable=0} end GONE=GONEWAS'); g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush(); a=rows('  gone again'); assert a.who=='Auction House'
    root(5); W.prog[6128]='all'; a=rows('  bought'); assert a.k=='T'
  else: assert a.k=='C' and len(g.SAID)==0
# the list not in yet says nothing
lua.execute('UnitName=function(u) return "Hula\'mahi" end GetMerchantNumItems=function() return 0 end'); n=len(g.SAID); g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush(); assert len(g.SAID)==n
# a sound and a line on the screen, unless turned off
for on in (True,False):
  horn=[0]; lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.Open('class/druid/cure-poison'); W.c=1; W.x,W.y=bw(52.0,30.4)
  for q in (6126,6127): W.done[q]=True
  W.on[6128]=True; W.lines[6128]=2; root(0); ns.Refresh(); ns.db.alert=on
  lua.execute('SAID={} UP={} SND={} NS.Say=function(s) SAID[#SAID+1]=s end UIErrorsFrame={AddMessage=function(_,m) UP[#UP+1]=m end} PlaySound=function(i,c) SND[#SND+1]=i end UnitName=function(u) return "Hula\'mahi" end GetMerchantNumItems=function() return 1 end GetMerchantItemID=function() return 1 end')
  for _ in range(3): g.fire('MERCHANT_SHOW'); W.now=W.now+1; g.flush()
  print('alert',on,len(g.SAID),list(g.UP.values()),list(g.SND.values())); assert len(g.SAID)==1 and len(g.UP)==len(g.SND)==(1 if on else 0)
# in Thunder Bluff, as soon as the quest line is begun
def tb(px,py):
    F=lua.eval('NS.F[1456]') ; return F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
for herb in (False,True):
  horn=[0]; lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False
  lua.execute('C_SkillInfo={GetSkillLineInfoByID=function(i) if i==182 and %s then return {rank=40} end return nil end}'%('true' if herb else 'false'))
  ns.Open('class/druid/cure-poison'); W.c=1; W.x,W.y=tb(76,27); g.BAG[2449]=0; ns.db.pos=1
  a=rows('at Turak'); assert a.k=='A' and a.q==6126
  W.on[6126]=True; W.lines[6126]=0; W.prog[6126]='all'; p=ns.db.pos; a=rows('taken')
  if herb: assert a.k=='T'; continue
  assert a.who=='Auction House'
  ns.Skip(); a=rows('too dear: Skip'); assert a.k=='T' and a.q==6126
  ns.db.skip=lua.table(); ns.db.pos=p; g.BAG[2449]=5; assert rows('bought').k=='T'
  g.BAG[2449]=0; ns.db.pos=p; W.x,W.y=bw(52,30); assert rows('left the city').k=='T'
# won at the Auction House: to a mailbox, then on
def win(m): g.fire('CHAT_MSG_SYSTEM',m); g.flush()
horn=[5]; lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.Open('class/druid/cure-poison'); W.c=1; W.x,W.y=tb(42.4,56.4)
for q in (6126,6127): W.done[q]=True
W.on[6128]=True; W.lines[6128]=2; root(2); lua.execute('NS.db.sold={[2449]=time()}'); ns.db.pos=next(i for i,s in ns.steps.items() if s.cond=='!p182 s2449 !m2449:5')
a=rows('at the auctioneer'); assert a.who=='Auction House'
win('Someone has come online.'); win('You won an auction for Peacebloom (x3)'); assert rows('something else').who=='Auction House'
win('You won an auction for Earthroot (x1)'); assert rows('one of three').who=='Auction House'
win('You won an auction for Earthroot (x2)'); a=rows('all three'); assert a.who=='Mailbox' and a.mapf.startswith('1456')
root(3); assert rows('one taken out').who=='Mailbox'
W.x,W.y=bw(51.4,30.2); a=rows('flown back first'); assert a.mapf.startswith('1413'); W.x,W.y=tb(45,59); rows('')
root(5); W.prog[6128]='all'; assert rows('all in the bags').k=='T'
# bought at the very start, in Thunder Bluff
horn=[0]; lua,g,W,ns=start('DRUID','Tauren',16); ns.db.paths=False; ns.db.hearth=False; ns.Open('class/druid/cure-poison'); W.c=1; W.x,W.y=tb(76,27); W.on[6126]=True; W.lines[6126]=0; W.prog[6126]='all'
assert rows('start').who=='Auction House'; win('You won an auction for Earthroot (x5)'); assert rows('won five').who=='Mailbox'; g.BAG[2449]=5; assert rows('taken out').k=='T'
print('herb ok')
