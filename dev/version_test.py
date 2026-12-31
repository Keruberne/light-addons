from test import *
import re
lua,g,W,ns=new('DRUID','Tauren',13); g.fire('PLAYER_LOGIN'); g.flush()
ver=re.search(r'Version: (\S+)',open('Pathlight/Pathlight.toc').read())[1]; assert ns.VERSION==ver
def shown():
    ns.ToggleOptions()
    r=lua.eval('(function() for i=1,60 do local n,v=debug.getupvalue(NS.ToggleOptions,i) if n=="memory" then return v.text end end end)()'); ns.ToggleOptions(); return r
lua.execute('UpdateAddOnMemoryUsage=nil'); print(shown()); 
lua.execute('function UpdateAddOnMemoryUsage() end function GetAddOnMemoryUsage() return 1945 end'); t=shown(); print(t); assert ver in t and '1.9 MB' in t
print('version ok')
