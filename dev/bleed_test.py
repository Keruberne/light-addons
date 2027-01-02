"""Rake and Rip: a picture when one is missing or nearly over, counted from the own claw. And the quests of a dungeon for the journal."""
import re
exec(open('combo_test.py').read().split("for cls in('MAGE'")[0])
lua,g,ns=new('DRUID',1)
lua.execute('''NOW=100 GetTime=function() return NOW end FIGHT=false UnitAffectingCombat=function() return FIGHT end GUID="A" function UnitGUID() return GUID end function UnitCreatureType() return KIND end KNOW={[1822]=true,[1079]=true} function IsPlayerSpell(i) return KNOW[i] or false end
C_Spell={GetSpellName=function(i) return (i==1822 or i==1823) and "Rake" or i==1079 and "Rip" or "x" end,GetSpellTexture=function() return 1 end,GetSpellDescription=function(i) return "Rake the target for 18 damage over 9 sec." end} C_Timer.NewTicker=function(s,f) TICK=f return {Cancel=function() TICK=nil end} end''')
rake,rip=g.CombolightRake,g.CombolightRip; g.TARGET=1
hit=lua.eval('function(i) for _,f in ipairs(frames) do if f.ev and f.ev.UNIT_SPELLCAST_SUCCEEDED then f.onOnEvent(f,"UNIT_SPELLCAST_SUCCEEDED","player","x",i) end end end')
g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown and not g.TICK # no fight yet
g.FIGHT=True; g.fire('PLAYER_REGEN_DISABLED'); assert rake.shown and g.TICK
hit(1823); assert not rake.shown and rip.shown and rip.v==0 and rip.lo==4
g.CP=5; g.TICK(); assert rip.v==5
g.NOW=107; g.TICK(); assert rake.shown # two seconds left
hit(1823); assert not rake.shown; g.GUID='B'; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown; g.GUID='A'; g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown
g.GUID=g.SECRET; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown; hit(1822); assert not rake.shown; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown # unknown who: somebody new
g.CP=g.SECRET; g.TICK()
g.KIND='Elemental'; g.fire('PLAYER_TARGET_CHANGED'); assert not rake.shown; g.KIND='Beast'; g.fire('PLAYER_TARGET_CHANGED'); assert rake.shown
g.FORM=5; g.fire('UPDATE_SHAPESHIFT_FORM'); assert not rake.shown; g.FORM=1; ns.db.bleeds=False; ns.Refresh(); assert not rake.shown and not g.TICK
import test
lua,g,W,ns=test.start('DRUID','Tauren',24); W.done[914]=True; W.on[1486]=True; W.prog[1486]='all'; W.on[6981]=True; W.prog[6981]=lua.table()
l=[dict(x.items()) for x in g.PathlightDungeon('Wailing Caverns').values()]; print(l[:4]); S={x['title']:x['state'] for x in l}; assert S['Deviate Hides']=='ready' and S['Leaders of the Fang']=='done' and len(l)>=8
assert g.PathlightDungeon('Scarlet Monastery: Library') and g.PathlightDungeon('Lower Blackrock Spire') and g.PathlightDungeon('Nowhere') is None
g.PathlightDungeon('Wailing Caverns',True); assert ns.db.id=='dungeon/wailing-caverns'
print('bleed ok')
