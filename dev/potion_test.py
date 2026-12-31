"""Spare Swiftness Potions before the zeppelin, for classes without a pet or stealth."""
from test import *
def pct(m,px,py):
    F=lua.eval('NS.F[%d]'%m); return F[1],F[4]+(F[5]-F[4])*py/100, F[2]+(F[3]-F[2])*px/100
def mk(cls,race,lvl,on=79007,done=()):
    global lua,g,W,ns
    lua,g,W,ns=start(cls,race,lvl); ns.db.paths=False; ns.db.hearth=False; ns.Open(next(k for k in ns.G if 'cozy' in k))
    for q in done: W.done[q]=True
    W.on[on]=True; W.prog[on]='all'; W.c,W.x,W.y=pct(1454,50,60)
def first(h):
    ns.Refresh(); r=[r.goal for r in ns.rows.values() if r.state=='open'][0]; print('%-30s %s | %s (%s) %s'%(h,ns.steps[ns.cur].title,r.text,r.who,r.mapf)); return r
won=lambda n:(g.fire('CHAT_MSG_SYSTEM','You won an auction for Swiftness Potion (x%d)'%n),g.flush())
mk('DRUID','Tauren',16); a=first('druid, no prowl'); assert a.who=='Auction House' and a.min==2 and 'Mainly for the guard' in ns.steps[ns.cur].note
won(1); assert first('one won').who=='Auction House'; won(1); assert first('two won').who=='Mailbox'
g.BAG[287975]=2; assert first('in the bags').k in 'TW'
mk('DRUID','Tauren',16); first('again'); ns.Skip(); assert first('skipped').k in 'TW'
mk('DRUID','Tauren',16); W.x,W.y=W.x-3000,W.y; assert first('far from the city').k in 'TW'
mk('DRUID','Tauren',22); lua.execute('function IsPlayerSpell(i) return i==5215 end'); assert first('druid with prowl').k in 'TW'
mk('ROGUE','Undead',20); assert first('ROGUE').k in 'TW'
for c,r in (('WARLOCK','Orc'),('HUNTER','Troll')): mk(c,r,20); a=first(c); assert a.min==1 and 'Not a must' in ns.steps[ns.cur].note; won(1); assert first('  won').who=='Mailbox'; g.BAG[2459]=1; assert first('  has it').k in 'TW'
for c,r in (('MAGE','Undead'),('SHAMAN','Orc'),('WARRIOR','Tauren'),('PRIEST','Troll')): mk(c,r,20); assert first(c).who=='Auction House'
mk('PRIEST','Undead',20); W.c,W.x,W.y=pct(1458,65,48); assert first('in the Undercity').mapf=='1458'
mk('MAGE','Undead',20,79974,(79007,79192,79980)); a=first('before the dam'); assert a.who=='Auction House'; g.BAG[2459]=1; g.BAG[288898]=1; assert first('has two').who!='Auction House'
# as it is played: the quest is taken in the Barrens, then the flight to Orgrimmar
mk('DRUID','Tauren',16); W.c,W.x,W.y=pct(1413,46.3,73.9); a=first('at the campfire'); assert a.k in 'TW'; W.x,W.y=pct(1454,50,60)[1:]
g.fire('ZONE_CHANGED_NEW_AREA'); W.now+=5; g.flush(); r=[r.goal for r in ns.rows.values() if r.state=='open'][0]; print('   landed:',r.text,r.who); assert r.who=='Auction House'
ns.Skip(); assert first('skipped there').k in 'TW'; g.fire('ZONE_CHANGED_NEW_AREA'); g.flush(); assert first('and stays skipped').k in 'TW'
mk('DRUID','Tauren',16); g.BAG[2459]=2; assert first('has them already').k in 'TW'
print('potion ok')
