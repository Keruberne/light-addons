import re
s=open('Professionlight/Data.lua',encoding='utf8').read()
import lupa.lua51 as L, test
lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute(test.MOCK); g=lua.globals(); ns=lua.table(); g.NS=ns; g.W.level=25; g.W['class']='HUNTER'
for f in re.findall(r'^(\w+)\.lua',open('Professionlight/Professionlight.toc').read(),re.M): lua.eval('function(s,n) local f,e=loadstring(s,n) assert(f,e) f("Professionlight",NS) end')(open(f'Professionlight/{f}.lua',encoding='utf8').read(),'@'+f)
t=lambda: [e.title for e in ns.Quests(185).values()]
g.W.c=1; assert 'Crab Season' not in t(); g.W.on[93317]=True; assert 'Crab Season' in t(); g.W.on[93317]=None
g.W.c=2991; assert 'Crab Season' in t(); print('isle ok',t())
