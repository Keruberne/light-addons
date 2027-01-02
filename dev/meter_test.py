"""The threat meter: who is how close, sorted; also with numbers the game hides; only in a fight, in a group."""
exec(open('threat_test.py').read().split("assert open('Threatlight/Plates.lua')")[0])
def go(**k):
    lua,g,ns=new('DRUID',1,**k); lua.execute('''EX={player=true,party1=true,party2=true,target=true} T={} ATT={target=true} function UnitExists(u) return EX[u] or false end function UnitCanAttack(a,u) return ATT[u] or false end function UnitIsDead() return false end
    function UnitDetailedThreatSituation(u,f) local t=T[u] if t then return t[1],t[1] and 3 or 0,t[2],t[2],1 end end RAID=false function IsInRaid() return RAID end function UnitIsUnit(a,b) return a==b end function UnitName(u) return ({player="Me Longfield",party1="Tank Short",party2="Mage Far",target="Boar"})[u] end
    UIErrorsFrame={AddMessage=function(s,t) ERR=(ERR or 0)+1 end}''')
    lua.eval('function(s) assert(loadstring(s,"Meter"))("Threatlight",NS) end')(open('Threatlight/Meter.lua').read()); return lua,g,ns
lua,g,ns=go(group=True); up=lambda n: lua.eval('function(n) for i=1,60 do local k,v=debug.getupvalue(NS.DrawMeter,i) if k==n then return v end end end')(n)
g.T.player=lua.table(False,40); g.T.party1=lua.table(True,100); g.T.party2=lua.table(False,70)
ns.Meter(); assert not g.ThreatlightMeter # off as a whole
ns.Switch(True); assert not g.ThreatlightMeter # no fight
g.FIGHT.player=True; g.fire('PLAYER_REGEN_DISABLED'); g.flush(); w=g.ThreatlightMeter; assert w and w.shown
R=up('rows'); see=lambda:[(r.name.str,r.v if False else r.part.fmt) for r in R.values() if r.shown]; print(w.title.fmt,see()); assert w.title.fmt=='Boar' and see()==[('Tank',100),('Mage',70),('Me',40)] and R[3].me.on and not R[1].me.on
def set(p): g.T.player=lua.table(False,p); g.fire('UNIT_THREAT_LIST_UPDATE','target'); g.flush()
set(85); assert see()[1]==('Me',85) and not g.ERR; set(93); set(97); assert g.ERR==1; set(60); set(95); assert g.ERR==2
ns.db.meterSay=False; set(10); set(99); assert g.ERR==2; ns.db.meterSay=True
g.FORM=5; set(10); set(99); assert g.ERR==2; g.FORM=1 # a tank wants it
# hidden numbers: group order, handed on, nothing compared
for u in('player','party1','party2'): g.T[u]=lua.table(g.SECRET,g.SECRET)
g.fire('UNIT_THREAT_LIST_UPDATE','target'); g.flush(); print([a for a,_ in see()]); assert [a for a,_ in see()]==['Me','Tank','Mage']; lua.execute('function UnitName() return SECRET end'); g.fire('PLAYER_TARGET_CHANGED'); g.flush(); assert w.shown
# a healer looks at the tank: the tank's enemy
g.ATT.target=False; g.ATT.targettarget=True; g.EX.targettarget=True; g.fire('PLAYER_TARGET_CHANGED'); g.flush(); assert w.shown; g.ATT.targettarget=False; g.fire('PLAYER_TARGET_CHANGED'); g.flush(); assert not w.shown
g.ATT.target=True; g.FIGHT.player=False; g.fire('PLAYER_REGEN_ENABLED'); g.flush(); assert not w.shown
ns.ToggleOptions(); o=g.ThreatlightOptions; lua.execute('ThreatlightOptions.IsShown=function(s) return s.shown end'); o.onOnShow(o); assert w.shown and see()[0]==('Tank',100) # to look at and to place
ns.db.meter=False; ns.Refresh(); assert not w.shown; ns.db.meter=True; ns.Refresh(); o.shown=False; o.onOnHide(o); assert not w.shown
g.FIGHT.player=True; g.GROUP=False; g.fire('PLAYER_REGEN_DISABLED'); g.flush(); assert not w.shown; g.EX.pet=True; g.fire('PLAYER_TARGET_CHANGED'); g.flush(); assert w.shown # with a pet there is somebody to lose it to
# opened by hand: alone, without a fight, even with Threatlight off; its cross closes it
g.EX.pet=False; g.FIGHT.player=False; g.fire('PLAYER_REGEN_ENABLED'); g.flush(); assert not w.shown; ns.OpenMeter(); assert w.shown and see()==[] and w.none.on is not False
g.FIGHT.player=True; lua.execute('T.player={true,100}'); g.fire('PLAYER_REGEN_DISABLED'); g.flush(); assert see()[0][1]==100; ns.Switch(True); g.flush(); assert w.shown; ns.OpenMeter(); assert not w.shown; ns.Switch(True); g.EX.pet=True
g.RAID=True; g.GROUP=True
for i in range(1,11): g.EX['raid%d'%i]=True; g.T['raid%d'%i]=lua.table(i==9,100-i if i!=9 else 100)
lua.execute('function GetNumGroupMembers() return 10 end function UnitIsUnit(a,b) return a=="raid10" and b=="player" end function UnitName(u) return u end'); g.fire('PLAYER_TARGET_CHANGED'); g.flush(); print(see()); assert len(see())==6 and see()[0][0]=='raid9' and see()[5][0]=='raid10'
print('meter ok')
