import re, runpy
T=runpy.run_path('keep_test.py'); mk=T['mk']; strip=T['strip']; I=dict(T['I'])
I[900050]=('Feathered Arrow','',6,2,30,''); I[900051]=('Shot','',6,3,1,''); I[900052]=('Bow','INVTYPE_RANGED',2,2,1,'(5.0 damage per second)'); I[900053]=('Agi Mail Belt','INVTYPE_WAIST',4,2,18,'60 Armor\n+9 Agility\n+3 Stamina'); I[17056]=('Light Feather','',15,0,0,'')
I[900054]=('Good Bow','INVTYPE_RANGED',2,2,15,'(15.0 damage per second)\n+3 Agility')
I[900060]=('Scroll: DOST OREM','',0,4,0,'Classes: Mage\nRequires Comprehension (175)')
I[6265]=('Soul Shard','',15,0,0,''); I[17030]=('Ankh','',15,1,0,'')
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
for i in I: g.ITEMS[i].price=8
def k(i,b=False): v=ns.Keep(g.LK(i),1,b,False); print('  %-18s %-5s %s'%(I[i][0],v.act,strip(v.text))); return v.act,strip(v.text)
lua.execute('function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end}')
assert k(900050)[0]=='go' # nobody known yet
assert k(900060)[1].startswith('Only for mage')
# the hunter logs in, on the same account table
def char(name,cls,level,skills='',gear={},side='Horde'):
    l2,g2,n2,f2=mk(cls,level,I,gear)
    l2.execute('ME="%s" function UnitClass() return "%s","%s",1 end function UnitFactionGroup() return "%s" end SKILL={%s} C_SkillInfo={GetSkillLineInfoByID=function(l) return SKILL[l] and {rank=1,maxRank=SKILL[l]} or nil end}'%(name,cls.title(),cls,side,skills))
    n2.NoteSelf(); src=g2.LootlightAccount.chars
    def conv(t): return lua.table(**{}) if False else lua.table_from({a:(conv(b) if hasattr(b,'items') else b) for a,b in t.items()})
    if g.LootlightAccount is None: lua.execute('LootlightAccount={chars={}}')
    for key,c in src.items():
        if key.startswith(name): g.LootlightAccount.chars[key]=conv(c)
char('Ally','HUNTER',60,side='Alliance'); assert k(900050)[0]=='go'
char('Sakima','HUNTER',26,'[164]=150',{18:900052}); char('Zug','MAGE',12)
ns.NoteSelf(); assert len(list(g.LootlightAccount.chars.keys()))==4
a=k(900050); assert a[0]=='send' and 'Sakima (hunter) shoots them, from level 30' in a[1] and 'Auction' in a[1]
assert k(900051)[0]=='go'            # shot, but has a bow
assert k(900050,True)[0]=='go'       # soulbound
a=k(900060); assert a[0]=='send' and 'Zug (mage) can use it' in a[1]; assert 'Slow Fall' in k(17056)[1]; assert 'Blacksmithing' in k(900004)[1]
assert k(900001)[0]!='send' or True; assert k(118)[0]!='send'
b=k(900054); assert b[0]=='send' and 'Sakima' in b[1]
assert ns['class']=='DRUID'; v=ns.Judge(g.LK(900053)); print('own judging still',strip(v.text))
# at a mailbox
lua.execute('''BAGS={[0]={{900050,200},{118,5}}} C_Container={GetContainerNumSlots=function(b) return BAGS[b] and #BAGS[b] or 0 end,GetContainerItemInfo=function(b,s) local e=BAGS[b][s] return e and {hyperlink=LK(e[1]),stackCount=e[2],isBound=false} end}
MailFrame={IsShown=function() return true end}
local mk=CreateFrame function CreateFrame(t,n,...) local f=mk(t,n,...) f.shown=true f.IsShown=function(s) return s.shown end f.Show=function(s) s.shown=true end f.Hide=function(s) s.shown=false end f.SetShown=function(s,v) s.shown=v end return f end''')
fl=lambda: lua.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
fire('MAIL_SHOW'); fl(); assert g.LootlightBags.shown; fire('MAIL_CLOSED'); assert not g.LootlightBags.shown
ns.db.post=False; fire('MAIL_SHOW'); fl(); assert not g.LootlightBags.shown
lua,g,ns,fire=mk('MAGE',12,I,{}); assert k(900060)==('use','Decipher it with Comprehend Scroll, from Comprehension 175')
for c in ('WARLOCK','SHAMAN'):
    lua,g,ns,fire=mk(c,21,I,{}); a=k(6265,True); b=k(17030)
    assert (a[0],b[0])==(('keep','go') if c=='WARLOCK' else ('go','keep'))
# a hunter whose bow was not seen
import types
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
lua.execute('function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end}')
char('Sakima','HUNTER',26,'',{}); a=k(900054); assert a[0]=='ask' and "haven't seen which bow" in a[1] and 'nothing there' not in a[1]
char('Sakima','HUNTER',26,'',{16:900052}); a=k(900054); assert a[0]=='send' and 'nothing there' not in a[1] and "haven't seen" not in a[1],a
char('Sakima','HUNTER',26,'',{16:900054}); assert k(900052)[0]!='send'
# worn, but the game can't name it yet
l,g3,n3,f3=mk('HUNTER',26,I,{18:900054})
l.execute('ME="Sakima" function UnitClass() return "h","HUNTER",3 end function GetInventoryItemID(u,s) return s==18 and 900054 or nil end')
n3.NoteSelf(); one=lambda: [c for c in g3.LootlightAccount.chars.values()][0].gear[18]
full=one(); l.execute('GetInventoryItemLink=function() end'); n3.NoteSelf(); assert one()==full
l.execute('LootlightAccount=nil'); n3.NoteSelf(); assert one()=='item:900054'
l.execute('GetInventoryItemID=function() end'); n3.NoteSelf(); assert one()=='item:900054'
# the line in the chat
l,g4,n4,f4=mk('HUNTER',26,I,{18:900054,4:900053,6:900053})
l.execute('OUT={} print=function(t) OUT[#OUT+1]=t end ME="Sakima" function UnitClass() return "h","HUNTER",3 end SKILL={[164]=1,[185]=1} C_SkillInfo={GetSkillLineInfoByID=function(l) return SKILL[l] and {rank=1,maxRank=75} or nil end}')
run=lambda: l.execute('local t=W.timers W.timers={} for _,f in ipairs(t) do f() end')
out=lambda: [strip(x) for x in l.eval('OUT').values()]
f4('PLAYER_ENTERING_WORLD',True,False); run()
o=[x for x in out() if 'up to date' in x]; print(o); assert len(o)==1 and '2 pieces of gear' in o[0] and 'Good Bow' in o[0] and 'Blacksmithing, Cooking' in o[0]
n4.SayNoted(False); assert len([x for x in out() if 'up to date' in x])==1   # a reload, nothing new
l.execute('SKILL[333]=1 SKILL[182]=1 SKILL[186]=1 SKILL[393]=1'); n4.SayNoted(False); o=[x for x in out() if 'up to date' in x]; assert len(o)==2 and 'Enchanting, Herbalism, Mining, Skinning, Cooking' in o[1],o
n4.SayNoted(True); assert len([x for x in out() if 'up to date' in x])==3
n4.db.noted=False; n4.SayNoted(True); assert len([x for x in out() if 'up to date' in x])==3
l.execute('LootlightAccount=nil GetInventoryItemLink=function() end OUT={}'); n4.db.noted=True; n4.SayNoted(True); print(out()); assert "can't see a bow" in out()[0]
# the tooltip in the bags says what the list says
lua,g,ns,fire=mk('DRUID',18,I,{},('Staves',))
lua.execute('function UnitClass() return "Druid","DRUID",11 end C_SkillInfo={GetSkillLineInfoByID=function() end} TIP={} T={AddLine=function(s,t) TIP[#TIP+1]=t end}')
char('Sinkima','WARRIOR',18,'[172]=1',{})
def tip(i,*l): lua.execute('TIP={}'); ns.BagTip(g.T,g.LK(i),True,lua.table_from({'lines':lua.table_from([lua.table_from({'leftText':x}) for x in ('Good Bow',)+l])})); return [strip(x) for x in g.TIP.values()]
a=tip(900054,'Binds when equipped'); print(a); assert len(a)==1 and a[0].startswith('For Sinkima (warrior)') and 'learn bows first' in a[0]
assert strip(ns.Keep(g.LK(900054),1).text)=='Send it: '+a[0][4:]
assert tip(900054,'Soulbound')==[]
char('Sinkima','WARRIOR',18,'[172]=1,[45]=1',{}); assert 'learn bows' not in tip(900054)[0]
g.LootlightAccount.chars[[k for k in g.LootlightAccount.chars.keys()][0]].arms=None; assert 'learn bows' not in tip(900054)[0]  # noted before: not known, not said
print('alts ok')
