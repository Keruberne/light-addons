# when bosses cast: noted in a fight only, short, kept, light
s=open('tank_test.py').read().split("mk(); n=len(ns.All)")[0]; exec(s)
mk(inst=('Wailing Caverns',43)); ns.db.kick=False; ns.Listen(); lua.execute('T0=1000 GetTime=function() return T0 end SECRET=setmetatable({},{}) issecretvalue=function(v) return v==SECRET end')
R=lambda: lua.eval('function() local n=0 for _,f in ipairs(frames) do if f.ev and f.ev.UNIT_SPELLCAST_SUCCEEDED then n=n+1 end end return n end')()
def at(t,*a): g.T0=1000+t; fire(*a)
assert R()==0 and ns.db.record is True
at(0,'UNIT_SPELLCAST_START','boss1','x',8040); assert g.EncounterlightTimes is None
at(0,'ENCOUNTER_START',585,'Lady Anacondra',1,5); assert R()==2
at(4.2,'UNIT_SPELLCAST_START','boss1','x',8040); at(6.2,'UNIT_SPELLCAST_SUCCEEDED','boss1','x',8040) # one cast, one note
at(9,'UNIT_SPELLCAST_SUCCEEDED','boss1','x',700); at(9.1,'UNIT_SPELLCAST_SUCCEEDED','boss1','x',700)
at(12.34,'UNIT_SPELLCAST_CHANNEL_START','boss2','x',g.SECRET)
at(60,'ENCOUNTER_END',585,'Lady Anacondra',1,5,1); assert R()==0
b=g.EncounterlightTimes[585]; print(b[1]); assert b.name=='Lady Anacondra' and b[1]=='won 60 4.2s1:8040 9.0i1:700 12.3c2:?'
for k in range(9): at(100*k,'ENCOUNTER_START',585,'x',1,5); at(100*k+k+1,'UNIT_SPELLCAST_START','boss1','x',1); at(100*k+50,'ENCOUNTER_END',585,'x',1,5,0)
assert len(b)==6 and b[6]=='lost 50 9.0s1:1'
at(0,'ENCOUNTER_START',585,'x',1,5); [at(i,'UNIT_SPELLCAST_START','boss1','x',i) for i in range(1,500)]; at(600,'ENCOUNTER_END',585,'x',1,5,0); assert b[6].count(':')==200
import time; at(0,'ENCOUNTER_START',9,'y',1,5); lua.execute('local f for _,x in ipairs(frames) do if x.ev and x.ev.UNIT_SPELLCAST_START and x.units and x.units.boss1 then f=x end end local t=os.clock() for i=1,100000 do f:onOnEvent("UNIT_SPELLCAST_SUCCEEDED","boss1","x",5) end MS=(os.clock()-t)*1000/100000'); print('one cast %.5f ms'%g.MS); assert g.MS<.05
at(5,'ENCOUNTER_START',10,'z',1,5); at(9,'ENCOUNTER_END',10,'z',1,5,1); assert g.EncounterlightTimes[10] is None # nothing seen, nothing kept
s,n=ns.Times(); assert n==6 and s.startswith('# 585 Lady Anacondra'); ns.ShowTimes(); ns.ToggleOptions()
ns.db.record=False; at(0,'ENCOUNTER_START',585,'x',1,5); assert R()==0
print('record ok')
