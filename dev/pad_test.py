"""With the game's controller interface on, the addons keep to their own frames."""
import test
from test import *
PAD='Enum=Enum or {} Enum.InputDeviceInterfaceType={MouseAndKeyboard=0,Gamepad=1} C_InputInterfaceStyle={GetCurrentStyle=function() return STYLE end} UISpecialFrames={} MAPS=0 C_Map.OpenWorldMap=function() MAPS=MAPS+1 end SENT={} function EditMacro(i,n,ic,b) MAC[n]=b return i end MAC={} function GetMacroIndexByName(n) return MAC[n] and 5 or 0 end function CreateMacro(n,i,b) MAC[n]=b return 1 end\n'
base=test.MOCK
def path(style):
    test.MOCK=base.replace('NS=','NS=',1)+PAD+'STYLE=%d\n'%style
    lua,g,W,ns=start('SHAMAN','Orc',20); return lua,g,W,ns
for style in (0,1):
    lua,g,W,ns=path(style); print('Pathlight, style',style,'pad:',ns.Pad,'command:',g.SLASH_PATHLIGHT1); assert bool(ns.Pad)==(style==1) and (g.SLASH_PATHLIGHT1 is None)==(style==1) and (g.SlashCmdList.PATHLIGHT is None)==(style==1)
    ns.OpenMap(); assert g.MAPS==(1-style)
    s=ns.db.shown; g.Pathlight_OnCompartment(); assert ns.db.shown!=s; g.Pathlight_OnCompartment()
    ns.ToggleOptions(); T=[f.text for f in g.frames.values() if lua.eval('function(f) return type(rawget(f,"text"))=="string" end')(f)]; assert ('Make action bar macros' in T)==(style==1) and ('Abandon grey quests...' in T)==(style==0)
    ns.MakeMacros(); ns.MakeMacros(); m=dict(g.MAC.items()); assert '/click PathlightFindButton LeftButton 1' in m['PathTarget'] and 'PathlightItemButton' in m['PathUse']; print('  ',W.said)
# a client without any of it, and one that answers with an error
test.MOCK=base; lua,g,W,ns=start('SHAMAN','Orc',20); assert ns.Pad is False and g.SLASH_PATHLIGHT1=='/path'
test.MOCK=base+PAD+'C_InputInterfaceStyle.GetCurrentStyle=function() error("x") end\n'; lua,g,W,ns=start('SHAMAN','Orc',20); assert ns.Pad is False
# the other two
import re
for a,first,slash in (('Lootlight','Score','SLASH_LOOTLIGHT1'),('Talentlight','Core','SLASH_TALENTLIGHT1'),('Professionlight','Core','SLASH_PROFESSIONLIGHT1')):
    for style in (0,1):
        lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(base+PAD+'STYLE=%d\nC_ClassTalents={} C_Traits={} C_Item=C_Item or {} GetInventoryItemLink=function() end GameTooltip={} function InCombatLockdown() return false end TooltipDataProcessor={AddTooltipPostCall=function() end}'%style); g=lua.globals(); ns=lua.table(); g.NS=ns
        for f in re.findall(r'^(\w+)\.lua',open(f'{a}/{a}.toc').read(),re.M): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("%s",NS) end'%a)(open(f'{a}/{f}.lua').read(),'@'+f)
        g.W['class']='SHAMAN'; g.W.level=20
        lua.execute('for _,f in ipairs(frames) do if f.ev and f.ev.PLAYER_LOGIN then pcall(f.onOnEvent,f,"PLAYER_LOGIN") end end')
        print(a,style,g[slash]); assert (g[slash] is None)==(style==1)
        g[a+'_OnCompartment'](); assert len(g.UISpecialFrames)==(1-style if a!='Professionlight' else 0),len(g.UISpecialFrames)
print('pad ok')
