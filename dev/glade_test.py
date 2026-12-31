import re
src=open('fly_test.py').read(); exec(src.split("lua,g,W,ns=start(")[0])
def at(x,y): W.c,W.x,W.y=1,x,y
def pos(m,px,py):
    from frames import LV; b=LV[m]; return b['top']+(b['bottom']-b['top'])*py/100, b['left']+(b['right']-b['left'])*px/100
def mk(cls='DRUID',race='Tauren',lvl=10,done=(5926,5922,5930),on=(5932,)):
    global lua,g,W,ns
    lua,g,W,ns=start(cls,race,lvl); lua.execute('SP=true function IsPlayerSpell(i) return i==18960 and SP end')
    for q in done: W.done[q]=True
    for q in on: W.on[q]=True; W.prog[q]='all'
    ns.Open('class/druid/bear-form')
mk(); at(*pos(1450,56.07,30.38)); r=look(); print('after the spirit:',r); assert 'Bunthen' in r[0] and 'free' in r[2]
g.LEARN(25,22,69); at(*pos(1450,56.07,30.38)); r=look(); print('with other flights known:',r); assert 'Bunthen' in r[0]
g.BAG[6948]=1; g.GetBindLocation=lambda:'Bloodhoof Village'; r=look(); print('hearth ready:',r); assert 'Bunthen' in r[0]
ns.db.fly=False; g.BAG[6948]=0; r=look(); assert 'Bunthen' not in r[0]; ns.db.fly=True
lua.execute('AT(22)'); r=look(); print('landed:',r); assert r[0].startswith('Back to') or 'Turak' in r[0]; assert not r[2]
mk(done=(5926,5922),on=(5930,)); at(*pos(1450,39.1,27.5)); r=look(); print('hand-in still in Moonglade:',r); assert 'Bunthen' not in r[0]
mk(done=(5926,),on=(5922,)); ns.db.paths=False; lua.execute('AT(22)'); r=look(); print('going there:',r); assert r[2]=='Cast Teleport: Moonglade.'
lua.execute('SP=false'); r=look(); print('teleport not learned:',r); assert not r[2] or 'Teleport' not in r[2]
# the time of that flight, and the countdown in the air
mk(); at(*pos(1450,56.07,30.38)); r=look(); print('before:',r[0]); assert re.search(r'Thunder Bluff, about 9:0\d',r[0])
at(7770,-2404); lua.execute('TAXI=true'); W.now+=1; r=look(); print('taken off:',r[:2]); assert 'Flying to Thunder Bluff' in r[0] and re.match('Landing in about [89]:',r[1])
t0=W.now; W.now+=300; at(3000,-1000); W.tick(); r=look(); print('half way:',r[:2]); assert re.match('Landing in about 4:',r[1])
W.now=t0+520; lua.execute('TAXI=false AT(22)'); W.tick(); assert W.tick is None and ns.db.flown['63>22']==520; r=look(); assert 'Flying' not in r[0]
at(*pos(1450,56.07,30.38)); r=look(); print('next time:',r[0]); assert 'Bluff, 8:40' in r[0]
# after a /reload in mid-air the same flight goes on
mk(); lua.execute('function GetServerTime() return 1798000000+math.floor(W.now) end'); at(7770,-2404); lua.execute('TAXI=true'); W.now+=1; look(); air=ns.db.air; assert air.to==22; keep=(air['from'],air.to,air.begun); t=W.now
mk(); lua.execute('function GetServerTime() return 1798000000+math.floor(W.now) end'); W.now=t+200; ns.db.air=lua.table_from({'from':keep[0],'to':keep[1],'begun':keep[2]}); at(3000,-1000); lua.execute('TAXI=true'); look(); r=look(); print('reloaded on the way:',r[:2]); assert 'Flying to Thunder Bluff' in r[0] and re.match('Landing in about 5:4',r[1])
W.now=t+530; lua.execute('TAXI=false AT(22)'); W.tick(); assert ns.db.air is None and 528<=ns.db.flown['63>22']<=532
# after a /reload in mid-air it does not guess
mk(); at(3000,-1000); lua.execute('TAXI=true'); r=look(); print('reloaded in the air:',r[:2]); assert ns.flying is None and r[1].endswith(' m')
# the goal over the sea: Hammerfall, for the sleeping bag
mk(); W.on={} if False else W.on
for q in (79007,79192,79980): W.done[q]=True
W.on[79974]=True; W.prog[79974]='all'; ns.Open('miscellaneous/cozy-sleeping-bag'); g.BAG[2459]=3; at(*pos(1450,56.4,32.3)); r=look(); print('his screenshot:',ns.steps[ns.cur].title,r); assert 'Bunthen' in r[0]
g.LEARN(25,22,23); at(*pos(1450,56.4,32.3)); r=look(); assert 'Bunthen' in r[0]
W.x,W.y=ns.Taxi[22][2],ns.Taxi[22][3]; r=look(); print('landed in Thunder Bluff:',r); assert 'Orgrimmar' in r[0]
print('glade ok')
