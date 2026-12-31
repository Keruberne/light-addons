"""A strong named enemy close to the step is named in the window, once, and only when he is strong."""
import re,test
from test import *
strip=lambda t: re.sub(r'\|c........|\|r','',t or '')
def go(level,**k):
    global lua,g,W,ns
    lua,g,W,ns=start('DRUID','Tauren',level); W.c=1; W.x,W.y=2166,-660
    for key,v in k.items(): ns.db[key]=v
    i=next(i for i in ns.G if '98251' in ns.G[i].q and ns.G[i].cat=='Leveling'); ns.Open(i)
    for n in range(80):
        if ns.cur and ns.steps[ns.cur].title=="Va'xug Firefure": break
        ns.Skip()
    lua.execute('NS.DrawText() for i=1,60 do local n,v=debug.getupvalue(NS.DrawText,i) if n=="body" then BODY=v end end'); return strip(g.BODY.text)
t=go(22); print(t); assert t.count('Watch out: Ursangous (25) walks around here.')==1 and t.count('Watch out')<=2
t=go(24); assert 'Ursangous' not in t # one level above is no danger
t=go(22,strong=False); assert 'Watch out' not in t
ns.db.strong=True; ns.DrawText(); lua.eval('function(s,n) assert(loadstring(s,n))("Pathlight",NS) end')(open('Pathlight/Svenska.lua',encoding='utf8').read(),'@sv'); g.LightMenu.Speak(True); ns.DrawText(); s=ns.T('Watch out: Ursangous (25) walks around here.'); print(s); assert s=='Se upp: Ursangous (25) går omkring här.'; g.LightMenu.Speak(False)
# how often it speaks up on the whole path, and what a look costs
n=m=0; seen=set()
for i in list(ns.G):
    if ns.G[i].cat!='Leveling' or ns.G[i].a>30: continue
    ns.level=int((ns.G[i].a+ns.G[i].b)/2); ns.Open(i); last=None
    for _ in range(60):
        if not ns.cur or ns.cur==last: break
        last=ns.cur; n+=1; ns.DrawText(); t=strip(g.BODY.text); w=re.findall('Watch out: (.*)',t); m+=bool(w); seen|=set(w); ns.Skip()
print(n,'steps,',m,'with a warning:',sorted(seen)[:40])
print('strong ok')
