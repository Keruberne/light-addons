"""What her three characters see in their sections: every title, goal and note that stays English."""
import sys,re,json; sys.path.insert(0,'/home/claude/build/sv'); import lupa.lua51 as L
from notes import *
lua=L.LuaRuntime(unpack_returned_tuples=True); lua.execute('CreateFrame=function() local o={} return setmetatable(o,{__index=function() return function() return o end end}) end NS={}')
for f in ('Menu','Svenska'): lua.eval('function(s) assert(loadstring(s))("P",NS) end')(open('/home/claude/build/Pathlight/%s.lua'%f).read())
lua.execute('LightMenu.sv=true'); T=lua.eval('NS.T')
if __name__=='__main__':
    N={x.lower() for x in json.load(open('/tmp/names.json'))}
    sec=None; seen=set()
    KEY=['horde/02-the-barrens','horde/03-silverpine-forest','horde/05-stonetalon-mountains','horde/06-hillsbrad-foothills','horde/04-the-barrens','horde/07-ashenvale','horde/troll/01-durotar','horde/tauren/01-mulgore','class/hunter/taming-the-beast-horde','class/druid/bear-form','class/druid/cure-poison','class/druid/cat-form','class/druid/aquatic-form','miscellaneous/cozy-sleeping-bag','miscellaneous/stalk-with-the-earthmother','events/winter-veil']
    for l in open(ROUTES,encoding='utf8'):
        m=re.match(r'G\["([^"]+)"\]',l)
        if m: sec=m[1]
        elif l.startswith(']==]'): sec=None
        if sec not in KEY: continue
        f=l.rstrip('\n').split('\t'); f+=['']*(14-len(f))
        for t in ([f[5]] if f[0]=='S' else [f[11].split('|')[0]] if f[0] in 'ON' else []):
            if t and t not in seen and T(t)==t and t.lower() not in N: seen.add(t); print(f[0],t)
    for s,t,n,f in notes({'MAGE'},{'Troll'})+notes({'HUNTER','DRUID'},{'Tauren'}):
        if s[0] in KEY and n and T(n)==n and n not in seen: seen.add(n); print('NOTE',s[0],n)
