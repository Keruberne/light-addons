import re,csv
from talent_test import new
strip=lambda t:re.sub(r'\|c........|\|r','',t or '')
N={99:'Demoralizing Roar',1735:'Demoralizing Roar',339:'Entangling Roots',1062:'Entangling Roots',770:'Faerie Fire',2637:'Hibernate',6807:'Maul',6808:'Maul',8936:'Regrowth',8938:'Regrowth',16689:"Nature's Grasp",16810:"Nature's Grasp",5188:'Healing Touch',5187:'Healing Touch',2912:'Starfire',20484:'Rebirth',779:'Swipe'}
def go(cls='DRUID',level=18,known=(),pos=(-950,-3700,1),db=None,money=100000,before=''):
    lua,g,ns,_,_=new(cls,1,{'talents':False,'legacy':False,'train':False}); 
    lua.execute('KN={} NAMES={} MONEY=0 C_SpellBook={IsSpellKnown=function(i) return KN[i] or false end} C_Spell={GetSpellName=function(i) return NAMES[i] or "Spell"..i end} function GetMoney() return MONEY end SV={} function UnitGUID() return GUID end')
    for k,v in N.items(): g.NAMES[k]=v
    for k in known: g.KN[k]=True
    g.MONEY=money; g.W.level=level; g.W.x,g.W.y,g.W.c=pos; ns.db.train=True
    for k,v in (db or {}).items(): ns.db[k]=v
    ns.Refresh(); return lua,g,ns
def body(lua): 
    t=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="remind" then for j=1,60 do local m,b=debug.getupvalue(v,j) if m=="body" then return b.text end end end end end)()'); return strip(t)
low=[5185,1126,5176,774,8921,467,5177,339,5186,99,5232,8924,16689,1058,5229,8936,437138,5211,5187,782,5178,6807,779,1430,8925]
lua,g,ns=go(known=low); F=g.TalentlightFrame; print(body(lua)); assert F.shown
b=body(lua); assert b.startswith('6 to learn at your trainer (90s)') and 'Faerie Fire, Hibernate, ' in b and 'and 1 more' in b and 'Turak Runetotem, Thunder Bluff' in b and 'You have' not in b
assert [s.level for s in ns.train.soon.values()]==[20,22]
g.MONEY=4000; ns.Refresh(); assert 'You have 40s: not enough' in body(lua); g.KN[18960]=True; ns.Refresh(); assert 'Or use Teleport: Moonglade' in body(lua)
g.W.c=530; ns.Refresh(); assert 'Teleport: Moonglade takes you' in body(lua); g.W.c=1
# the X: quiet until near a trainer or a new level
x='for _,f in ipairs(frames) do if f.onOnClick and not f.text then X=X or f end end X.onOnClick(X)'
lua.execute(x); assert not F.shown; ns.Refresh(); assert not F.shown
g.W.x,g.W.y=-1045,-280; g.fire('ZONE_CHANGED'); assert F.shown; print('near:',body(lua).split('\n')[2:])
g.W.x=-3000; g.fire('ZONE_CHANGED'); assert not F.shown; g.W.x=-1045; g.fire('ZONE_CHANGED'); assert F.shown
lua.execute(x); assert not F.shown; g.W.x=-3000; g.fire('ZONE_CHANGED'); g.W.x=-1045; g.fire('ZONE_CHANGED'); assert not F.shown  # closed there too
g.W.x=-3000; g.fire('ZONE_CHANGED'); g.W.level=19; g.fire('PLAYER_LEVEL_UP'); g.flush(); assert not F.shown
g.W.level=20; g.fire('PLAYER_LEVEL_UP'); g.flush(); assert F.shown; print(body(lua))
# learning them one by one
g.W.level=18; ns.Refresh(); 
for i in (770,1062,2637,6808,8938): g.KN[i]=True
g.fire('LEARNED_SPELL_IN_SKILL_LINE'); g.flush(); assert len(ns.train.now)==1
# at the trainer: Turak does not offer the last one; another price; one we did not know of
lua.execute('''GUID="Creature-0-1-1-1-3033-0" SVC={{"A","unavailable",20,2912,2300},{"New","unavailable",20,999001,50},{"K","used",1,774,0}}
function GetNumTrainerServices() return #SVC end function GetTrainerServiceInfo(i) local s=SVC[i] return s[1],s[2],1,s[3] end function GetTrainerServiceCost(i) return SVC[i][5] end C_TooltipInfo=C_TooltipInfo or {} C_TooltipInfo.GetTrainerService=function(i) return {id=SVC[i][4]} end''')
g.fire('TRAINER_SHOW'); g.flush(); assert len(ns.train.now)==0 and not F.shown
s=ns.train.soon[1]; ids={e.id:e.cost for e in s.values() if hasattr(e,'id')} if False else {s[i].id:s[i].cost for i in range(1,len(list(s.keys())))  if s[i]}; assert ids[2912]==2300 and ids[999001]==50
g.W.level=20; ns.Refresh(); assert 16810 in [e.id for e in ns.train.now.values()] # offered again at the next level
# an unknown person, a weapon master: nothing changes
lua,g,ns=go(known=low); lua.execute('GUID="Creature-0-1-1-1-11868-0" function GetNumTrainerServices() return 1 end function GetTrainerServiceInfo() return "Staves","available",1,1 end C_TooltipInfo={GetTrainerService=function() return {id=227} end}'); g.fire('TRAINER_SHOW'); g.flush(); assert len(ns.train.now)==6
# the filter "available" off
lua.execute('GUID="Creature-0-1-1-1-3033-0" function GetTrainerServiceTypeFilter() return false end'); g.fire('TRAINER_SHOW'); g.flush(); assert len(ns.train.now)>=6
# a talent's ranks need the talent
lua,g,ns=go(level=60,known=low); a=[e.id for e in ns.train.now.values()]; assert 24974 not in a; g.KN[5570]=True; ns.Refresh(); assert 24974 in [e.id for e in ns.train.now.values()]
# a higher rank stands for the lower
lua,g,ns=go(known=[8925]); assert 8921 not in [e.id for e in ns.train.now.values()] and 8924 not in [e.id for e in ns.train.now.values()]
# off, the window, every class at every level
lua,g,ns=go(known=low); ns.db.train=False; ns.Refresh(); assert not g.TalentlightFrame.shown; ns.db.train=True
g.SlashCmdList.TALENTLIGHT(); t=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="fill" then for j=1,60 do local m,t=debug.getupvalue(v,j) if m=="third" then return t.text end end end end end)()'); print(strip(t))
L=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.Refresh,i) if n=="fill" then for j=1,60 do local m,t=debug.getupvalue(v,j) if m=="lessons" then return t end end end end end)()')
for r in L.values(): print('  ',strip(r.name.text),'|',strip(r.price.text))
T=[strip(r.name.text) for r in L.values()]; assert T[0]=='You can learn now' and [x for x in T if x.startswith('From level')]==['From level 20','From level 22'] and 'Maul 2' in T
for c in ('DRUID','HUNTER','MAGE','PALADIN','PRIEST','ROGUE','SHAMAN','WARLOCK','WARRIOR'):
    lua,g,ns=go(cls=c,pos=(1500,-4400,1)); n=[]
    for l in range(1,61):
        g.W.level=l; ns.Refresh(); now=list(ns.train.now.values()); n.append(len(now))
        for e in now: assert e.level<=l
    print(c,n[0],n[9],n[19],n[59],strip(ns.WhereText())); assert len(ns.train.soon)==0
import time; t=time.time(); [ns.ReadTrain() for _ in range(200)]; print('%.2f ms'%((time.time()-t)*5))
lua,g,ns=go(known=low); said=lambda:[strip(x) for x in g.SAY.values() if 'learn at' in x or 'point' in x or 'Nearest' in x]
s=said(); print(s); assert len(s)==2 and s[0].startswith('Talentlight: 6 to learn')
for i in range(4): ns.Refresh(); g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); g.flush()
assert len(said())==2
g.W.x,g.W.y=-1045,-280; g.fire('ZONE_CHANGED'); g.W.x=-3000; g.fire('ZONE_CHANGED'); g.W.x=-1045; g.fire('ZONE_CHANGED'); assert len(said()) in (2,4),said()
n=len(said()); g.KN[770]=True; ns.Refresh(); assert len(said())==n
g.W.level=20; ns.Refresh(); assert len(said())==n+2
ns.db.talents=True; g.FREE=1; ns.Refresh(); assert '1 talent point: take' in said()[-1]; n=len(said()); ns.Refresh(); assert len(said())==n; g.FREE=0; ns.Refresh(); g.FREE=1; ns.Refresh(); assert len(said())==n+1
ns.db.chat=False; g.W.level=22; ns.Refresh(); assert len(said())==n+1
ns.db.chat=True; ns.db.train=False; g.FREE=0; ns.Refresh(); n=len(said()); g.FREE=1; ns.Refresh(); assert len(said())==n+1; g.FREE=0; ns.Refresh(); g.FREE=1; ns.Refresh(); assert len(said())==n+2
print('train ok')
# the game's links carry the rank already in Forever: not said twice
for with_rank in (True,False):
    lua,g,ns=go(known=low); g.WR=with_rank
    lua.execute('C_Spell.GetSpellLink=function(i) return "|cff71d5ff|Hspell:"..i.."|h["..C_Spell.GetSpellName(i)..(WR and " (Rank 2)" or "").."]|h|r" end SAY={} local p=print print=function(...) SAY[#SAY+1]=table.concat({...}," ") end')
    ns.db.chat=True; g.W.level=20; g.fire('PLAYER_LEVEL_UP'); g.flush()
    t=' '.join(strip(x) for x in g.SAY.values()); print(t[:200]); assert 'learn at' in t and not re.search(r'Rank 2\)\]\|h \d',t.replace('|r','')) and (with_rank or re.search(r'\]\|h \d',t))
print('rank ok')
