exec(open('fly_test.py').read().split("lua,g,W,ns=start")[0])
lua,g,W,ns=start('DRUID','Tauren',21)
lua.execute('''OUT={} NS.Alert=function(m) OUT[#OUT+1]=m end NOW=1000 GetTime=function() return NOW end FIGHT=false InCombatLockdown=function() return FIGHT end
AURA=nil C_UnitAuras={GetPlayerAuraBySpellID=function(i) return i==429959 and AURA or nil end} HAVE=1 CD={0,0}
C_Item=C_Item or {} C_Item.GetItemCount=function(i) return i==211527 and HAVE or 0 end C_Container=C_Container or {} C_Container.GetItemCooldown=function() return CD[1],CD[2],1 end
TQ={} C_Timer.After=function(d,f) TQ[#TQ+1]={NOW+d,f} end
function GO(s) local to=NOW+s while true do local b for i,t in ipairs(TQ) do if t[1]<=to and (not b or t[1]<TQ[b][1]) then b=i end end if not b then break end local t=table.remove(TQ,b) if t[1]>NOW then NOW=t[1] end t[2]() end NOW=to end
function AU(u) for _,f in ipairs(frames) do if f.ev and f.ev.UNIT_AURA then f:onOnEvent("UNIT_AURA",u) end end end''')
n=lambda: len(g.OUT)
def sleep(sec=7200): lua.execute('AURA={expirationTime=NOW+%d}'%sec); g.AU('player')
sleep(); g.GO(6890); assert n()==0; g.GO(20); print(g.OUT[1]); assert n()==1 and 'ends in 5 min' in g.OUT[1] and 'Lie down' in g.OUT[1]
g.AU('player'); g.GO(100); assert n()==1
# slept again: the old one is forgotten; stacks move the end
sleep(); g.GO(60); sleep(); g.GO(60); sleep(); g.GO(6850); assert n()==1; g.GO(60); assert n()==2
# cooldown, a fight, taken off, no bag, switched off
sleep(); lua.execute('CD={NOW+5400,3600}'); g.GO(6890); g.FIGHT=True; g.GO(60); assert n()==2; g.FIGHT=False; g.GO(6); print(g.OUT[3]); assert n()==3 and 'ready again' in g.OUT[3] and 'ends in 4 min' in g.OUT[3]
sleep(); g.GO(100); g.AURA=None; g.AU('player'); g.GO(8000); assert n()==3
g.HAVE=0; sleep(); g.GO(8000); assert n()==3; g.HAVE=1; ns.db.rested=False; sleep(); g.GO(8000); assert n()==3
ns.db.rested=True; g.TQ=lua.table(); g.AU('target'); assert len(g.TQ)==0
print('rested ok')
