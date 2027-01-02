"""Rake and Rip: a picture when one is missing or nearly over, counted from the own claw. And the quests of a dungeon for the journal."""
import re
exec(open('combo_test.py').read().split("for cls in('MAGE'")[0])
lua,g,ns=new('DRUID',1)
lua.execute('''NOW=100 GetTime=function() return NOW end FIGHT=false UnitAffectingCombat=function() return FIGHT end GUID="A" function UnitGUID() return GUID end function UnitCreatureType() return KIND end KNOW={[1822]=true,[1079]=true} function IsPlayerSpell(i) return KNOW[i] or false end
C_Spell={GetSpellName=function(i) return (i==1822 or i==1823) and "Rake" or i==1079 and "Rip" or "x" end,GetSpellTexture=function() return 1 end,GetSpellDescription=function(i) return "Rake the target for 18 damage over 9 sec." end} C_Timer.NewTicker=function(s,f) TICK=f return {Cancel=function() TICK=nil end} end''')
lua.execute("""CUR={} AFTER={} C_Timer.After=function(t,f) AFTER[#AFTER+1]=f end function LATER() local l=AFTER AFTER={} for _,f in ipairs(l) do f() end end
HP=1 CLASSI="normal" Enum=Enum or {} Enum.LuaCurveType={Step=1} function UnitClassification() return CLASSI end
C_CurveUtil={CreateCurve=function() local p={} return {SetType=function() end,AddPoint=function(_,x,y) p[#p+1]={x,y} end,At=function(_,x) local r=p[1][2] for _,q in ipairs(p) do if x>=q[1] then r=q[2] end end return r end} end}
function UnitHealthPercent(u,p,c) assert(u=="target") return c:At(HP) end PT=0 function UnitPowerPercent(u,k,m,c) if k==4 then return c:At(PT) end return 0 end PINGS=0 function PlaySound() PINGS=PINGS+1 end
for _,n in ipairs({"CombolightRipNow","CombolightBite","CombolightRakeBar","CombolightRipBar"}) do local f=_G[n] rawset(f,"SetAlpha",function(s,v) s.alpha=v end) end
for _,n in ipairs({"CombolightRipNow","CombolightBite"}) do local f=_G[n] f.says.tx="" end""")
rake,rip,now,bite,bar,rbar=g.CombolightRake,g.CombolightRip,g.CombolightRipNow,g.CombolightBite,g.CombolightRakeBar,g.CombolightRipBar; g.TARGET=1
def hit(i,res='WOUND'):
    lua.eval('function(i,r) for _,f in ipairs(frames) do if f.ev and f.ev.UNIT_SPELLCAST_SUCCEEDED then if r then f.onOnEvent(f,"UNIT_COMBAT","target",r,"",5,1) end f.onOnEvent(f,"UNIT_SPELLCAST_SUCCEEDED","player","x",i) end end end')(i,res); g.LATER()
g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown and not g.TICK and not bar.shown # no fight yet
g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); assert rake.shown and g.TICK and not bar.shown and g.CombolightRakeNow.word.text=='Apply Rake'
hit(1823); assert not rake.shown and bar.shown and bar.v==9 and rip.shown and now.art.v==0 and now.says.v==0 and now.says.lo==4 and not rbar.shown
g.CP=1; g.TICK(); assert now.says.v==1 and now.says.lo==4 # one point: the bar with the word stays empty
g.CP=5; g.TICK(); assert now.art.v==5 and now.says.v==5 and now.says.tx.endswith('word-apply')
g.CP=g.SECRET; g.TICK(); assert lua.eval('rawequal(CombolightRipNow.says.v,SECRET)'); g.CP=5 # hidden: only handed on
g.NOW=107; g.TICK(); assert rake.shown and bar.shown and g.CombolightRakeNow.word.text=='Refresh Rake' # two seconds left
hit(1823); assert not rake.shown; g.GUID='B'; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown and not bar.shown; g.GUID='A'; g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown and bar.shown
hit(1079); assert rbar.shown and not rip.shown
# a miss: nothing bleeds; a miss over a running one leaves that; a hit and a stranger's miss at once count as a hit; nothing told: a hit
g.GUID='C'; g.fire('PLAYER_TARGET_CHANGED'); hit(1822,'DODGE'); assert not bar.shown and rake.shown
hit(1822); assert bar.shown; g.NOW+=4; hit(1822,'MISS'); g.TICK(); assert bar.shown and bar.v==5; g.NOW+=1; hit(1822,None); assert bar.v==9
lua.execute('for _,f in ipairs(frames) do if f.ev and f.ev.UNIT_SPELLCAST_SUCCEEDED then f.onOnEvent(f,"UNIT_COMBAT","target","PARRY","",0,1) end end'); hit(1822); assert bar.v==9 and bar.shown
# little health left: no Rip, but the bite where it is known; less of it for an elite
g.GUID='D'; g.fire('PLAYER_TARGET_CHANGED'); assert now.alpha==1 and not bite.shown; g.HP=.3; g.TICK(); assert now.alpha==0; g.CLASSI='elite'; g.TICK(); assert now.alpha==1; g.CLASSI='normal'
g.KNOW[22568]=True; g.TICK(); assert bite.shown and bite.alpha==1 and bite.art.v==5; g.HP=.9; g.TICK(); assert bite.alpha==0 and now.alpha==1
# the sound: off at first; once each time
n=g.PINGS; hit(1822); g.NOW+=8; g.TICK(); assert g.PINGS==n; ns.db.bleedSound=True; hit(1822); hit(1079); g.NOW+=8; g.TICK(); g.TICK(); assert g.PINGS==n+2,(g.PINGS,n); ns.db.bleedSound=False
g.GUID=g.SECRET; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown; hit(1822); assert not rake.shown; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown # unknown who: somebody new
g.KIND='Elemental'; g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown; g.KIND='Beast'; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown
g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); assert not rake.shown; g.FORM=1; ns.db.bleeds=False; ns.Refresh(); assert not rake.shown and g.TICK; hit(1822); assert bar.shown and not rake.shown; ns.db.bleedBars=False; ns.Refresh(); assert not bar.shown and not g.TICK
# no way out of the form without mana, only in a fight, and the setting is put back
lua.execute('CV={autoUnshift="1"} C_CVar={GetCVar=function(k) return CV[k] end,SetCVar=function(k,v) CV[k]=v return true end} SHORT=false C_Spell.IsSpellUsable=function(i) return not SHORT,SHORT end KNOW[768]=true KNOW[5487]=true')
V=lambda: g.CV.autoUnshift
ns.Refresh(); assert V()=='1'; g.SHORT=True; g.fire('UNIT_POWER_UPDATE','player'); assert V()=='0' and ns.db.unshift=='1'; g.SHORT=False; g.fire('UNIT_POWER_UPDATE','player'); assert V()=='1' and ns.db.unshift is None
g.SHORT=True; ns.Refresh(); assert V()=='0'; g.FORM=None; g.fire('UPDATE_SHAPESHIFT_FORM'); assert V()=='1'; g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); assert V()=='0'; g.FIGHT=False; g.fire('PLAYER_REGEN_ENABLED'); assert V()=='1'
g.FIGHT=True; ns.Refresh(); assert V()=='0'; g.fire('PLAYER_LOGOUT'); assert V()=='1'; g.SHORT=g.SECRET; ns.Refresh(); assert V()=='1'; g.SHORT=True; ns.db.stay=False; ns.Refresh(); assert V()=='1'
ns.db.stay=True; g.CV.autoUnshift='0'; ns.Refresh(); g.SHORT=False; ns.Refresh(); assert V()=='0' # his own choice stays
ns.ShowHelp(); assert g.CombolightHelpWindow.shown; ns.ShowHelp(); assert not g.CombolightHelpWindow.shown
import test
lua,g,W,ns=test.start('DRUID','Tauren',24); W.done[914]=True; W.on[1486]=True; W.prog[1486]='all'; W.on[6981]=True; W.prog[6981]=lua.table()
l=[dict(x.items()) for x in g.PathlightDungeon('Wailing Caverns').values()]; print(l[:4]); S={x['title']:x['state'] for x in l}; assert S['Deviate Hides']=='ready' and S['Leaders of the Fang']=='done' and len(l)>=8
assert g.PathlightDungeon('Scarlet Monastery: Library') and g.PathlightDungeon('Lower Blackrock Spire') and g.PathlightDungeon('Nowhere') is None
g.PathlightDungeon('Wailing Caverns',True); assert ns.db.id=='dungeon/wailing-caverns'
print('bleed ok')
